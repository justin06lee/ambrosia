#include "previews.h"

#include <KArchiveDirectory>
#include <KArchiveFile>
#include <KZip>

#include <QBuffer>
#include <QDir>
#include <QFile>
#include <QFontDatabase>
#include <QHash>
#include <QImageReader>
#include <QLinearGradient>
#include <QPainter>
#include <QPainterPath>
#include <QRegularExpression>
#include <QSet>
#include <QStandardPaths>
#include <QStringDecoder>
#include <QTextLayout>
#include <QXmlStreamReader>
#include <QtMath>

#include <ft2build.h>
#include FT_FREETYPE_H
#include FT_MULTIPLE_MASTERS_H
#include FT_OUTLINE_H

#include <taglib/fileref.h>
#include <taglib/tfilestream.h>
#include <taglib/tvariant.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <memory>
#include <type_traits>
#include <vector>

#include <cerrno>
#include <csignal>
#include <fcntl.h>
#include <poll.h>
#include <spawn.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

using namespace Qt::StringLiterals;

namespace {

QImage fit(const QImage &image, int box)
{
    if (image.isNull() || (image.width() <= box && image.height() <= box))
        return image;
    return image.scaled(box, box, Qt::KeepAspectRatio, Qt::SmoothTransformation);
}

// A picture from bytes, decoded at the size wanted (JPEG covers decode an
// eighth of the work that way).
QImage decode(const QByteArray &bytes, int box)
{
    QBuffer buffer;
    buffer.setData(bytes);
    buffer.open(QIODevice::ReadOnly);
    QImageReader reader(&buffer);
    reader.setAutoTransform(true);
    const QSize size = reader.size();
    if (size.isValid() && (size.width() > box || size.height() > box))
        reader.setScaledSize(size.scaled(box, box, Qt::KeepAspectRatio));
    return fit(reader.read(), box);
}

// ---- Video ----------------------------------------------------------------

// Runs a program with the file on its standard input and returns what it
// wrote, or nothing if it failed or ran past the time given. It is spawned
// from the calling thread, so it shares its nice value and idle I/O class.
QByteArray run(const QByteArray &program, const QList<QByteArray> &args, int input, std::chrono::milliseconds limit)
{
    int out[2];
    if (::pipe2(out, O_CLOEXEC) != 0)
        return {};
    posix_spawn_file_actions_t actions;
    posix_spawn_file_actions_init(&actions);
    posix_spawn_file_actions_adddup2(&actions, input, STDIN_FILENO);
    posix_spawn_file_actions_adddup2(&actions, out[1], STDOUT_FILENO);
    posix_spawn_file_actions_addopen(&actions, STDERR_FILENO, "/dev/null", O_WRONLY, 0);
    std::vector<char *> argv;
    argv.push_back(const_cast<char *>(program.constData()));
    for (const QByteArray &arg : args)
        argv.push_back(const_cast<char *>(arg.constData()));
    argv.push_back(nullptr);
    pid_t pid = 0;
    const int spawned = posix_spawn(&pid, program.constData(), &actions, nullptr, argv.data(), environ);
    posix_spawn_file_actions_destroy(&actions);
    ::close(out[1]);
    if (spawned != 0) {
        ::close(out[0]);
        return {};
    }
    QByteArray data;
    bool killed = false;
    const auto deadline = std::chrono::steady_clock::now() + limit;
    for (;;) {
        const auto left = std::chrono::duration_cast<std::chrono::milliseconds>(deadline - std::chrono::steady_clock::now()).count();
        pollfd p{out[0], POLLIN, 0};
        const int ready = left > 0 ? ::poll(&p, 1, int(left)) : 0;
        if (ready < 0 && errno == EINTR)
            continue;
        if (ready <= 0 || data.size() > (32 << 20)) {
            ::kill(pid, SIGKILL);
            killed = true;
            break;
        }
        char buffer[64 << 10];
        const ssize_t n = ::read(out[0], buffer, sizeof buffer);
        if (n > 0)
            data.append(buffer, n);
        else if (n == 0 || (errno != EINTR && errno != EAGAIN))
            break;
    }
    ::close(out[0]);
    int status = 0;
    while (::waitpid(pid, &status, 0) < 0 && errno == EINTR) {
    }
    return !killed && WIFEXITED(status) && WEXITSTATUS(status) == 0 ? data : QByteArray();
}

const QByteArray &ffmpeg()
{
    static const QByteArray path = QFile::encodeName(QStandardPaths::findExecutable(QStringLiteral("ffmpeg")));
    return path;
}

// ---- Office ---------------------------------------------------------------

QByteArray entry(const KArchiveDirectory *root, const QString &path)
{
    const KArchiveEntry *e = root->entry(path);
    if (!e || !e->isFile())
        return {};
    const auto *file = static_cast<const KArchiveFile *>(e);
    return file->size() > (48 << 20) ? QByteArray() : file->data();
}

QString attr(const QXmlStreamReader &xml, QStringView name)
{
    for (const QXmlStreamAttribute &a : xml.attributes())
        if (a.name() == name)
            return a.value().toString();
    return {};
}

// An attribute in a namespace (r:id, r:embed beside a plain id).
QString nsAttr(const QXmlStreamReader &xml, QStringView name)
{
    for (const QXmlStreamAttribute &a : xml.attributes())
        if (a.name() == name && !a.namespaceUri().isEmpty())
            return a.value().toString();
    return {};
}

double number(const QString &text, double fallback = 0)
{
    bool ok = false;
    const double value = text.toDouble(&ok);
    return ok ? value : fallback;
}

// Calls at() at each element under the current one; at() returns true when
// it read the element through its end.
template<typename F>
void within(QXmlStreamReader &xml, F at)
{
    for (int depth = 1; depth > 0 && !xml.atEnd() && !xml.hasError();) {
        const auto token = xml.readNext();
        if (token == QXmlStreamReader::StartElement) {
            if (!at())
                ++depth;
        } else if (token == QXmlStreamReader::EndElement) {
            --depth;
        }
    }
}

// A part's relationships, by id and by type ("thumbnail", "slide"…), with
// their targets made paths in the package.
struct Rels {
    QHash<QString, QString> byId;
    QHash<QString, QString> byType;
};

Rels relsOf(const KArchiveDirectory *root, const QString &part)
{
    const qsizetype slash = part.lastIndexOf(QLatin1Char('/'));
    const QString base = part.left(slash + 1);
    Rels rels;
    QXmlStreamReader xml(entry(root, base + QStringLiteral("_rels/") + part.mid(slash + 1) + QStringLiteral(".rels")));
    while (!xml.atEnd() && !xml.hasError()) {
        if (xml.readNext() != QXmlStreamReader::StartElement || xml.name() != u"Relationship" || attr(xml, u"TargetMode") == u"External")
            continue;
        const QString target = attr(xml, u"Target");
        const QString path = target.startsWith(QLatin1Char('/')) ? target.mid(1) : QDir::cleanPath(base + target);
        const QString type = attr(xml, u"Type").section(QLatin1Char('/'), -1);
        rels.byId.insert(attr(xml, u"Id"), path);
        if (!rels.byType.contains(type))
            rels.byType.insert(type, path);
    }
    return rels;
}

QColor hex(const QString &value)
{
    // Excel's are ARGB (FF2A6DF4), the others RGB.
    const QString rgb = value.size() == 8 ? value.mid(2) : value;
    return rgb.size() == 6 ? QColor::fromString(QString(QLatin1Char('#') + rgb)) : QColor();
}

QFont sans(qreal px, bool bold)
{
    QFont font = QFontDatabase::systemFont(QFontDatabase::GeneralFont);
    font.setPixelSize(std::max(1, qRound(px)));
    font.setBold(bold);
    return font;
}

struct Run {
    QString text;
    qreal pt = -1;  // unset
    int bold = -1;  // unset, 0 or 1
    QColor color;   // invalid: unset
    int italic = -1, underline = -1, strike = -1;
    int script = 0; // 1: raised and smaller, -1: lowered (2 unsets it)
    QString family; // none: unset
    int hint = 0;   // the face to fall back on: 1 sans, 2 serif, 3 fixed
    QColor back;    // a highlight
    // A picture that stands in the line (an .rtfd's), or with no picture a
    // file's sheet: its size, twips.
    QImage picture;
    QSizeF size;
};

// What one run says over another's.
void over(Run &into, const Run &from)
{
    if (from.pt > 0)
        into.pt = from.pt;
    if (from.bold >= 0)
        into.bold = from.bold;
    if (from.color.isValid())
        into.color = from.color;
    if (from.italic >= 0)
        into.italic = from.italic;
    if (from.underline >= 0)
        into.underline = from.underline;
    if (from.strike >= 0)
        into.strike = from.strike;
    if (from.script != 0)
        into.script = from.script == 2 ? 0 : from.script;
    if (!from.family.isEmpty() || from.hint > 0) {
        into.family = from.family;
        into.hint = from.hint;
    }
    if (from.back.isValid())
        into.back = from.back;
}

bool sameLook(const Run &a, const Run &b)
{
    return a.pt == b.pt && a.bold == b.bold && a.color == b.color && a.italic == b.italic && a.underline == b.underline && a.strike == b.strike && a.script == b.script
        && a.family == b.family && a.hint == b.hint && a.back == b.back && !a.size.isValid() && !b.size.isValid();
}

struct Para {
    QList<Run> runs;
    int align = -1; // unset, else Qt::Alignment
    qreal before = -1, after = -1; // twips (Word)
    qreal endPt = -1;
    QString style;
    qreal first = 0;    // the first line's indent, twips
    QList<qreal> tabs;  // tab stops from the paragraph's left, twips
    qreal tabEvery = 0; // and one every so far past them
};

// The kind of face a font's name stands for, where the font is missing.
int hintOf(const QString &family)
{
    static const QRegularExpression fixed(QStringLiteral("mono|courier|consol|menlo|monaco|typewriter|fixed|terminal"),
                                          QRegularExpression::CaseInsensitiveOption);
    static const QRegularExpression serif(QStringLiteral("times|georgia|garamond|palatino|baskerville|cambria|bookman|century|didot|bodoni|charter|minion"
                                                         "|caslon|serif|roman|antiqua|cochin|hoefler|constantia|libertine|playfair|merriweather|mincho|song"),
                                          QRegularExpression::CaseInsensitiveOption);
    if (family.contains(fixed))
        return 3;
    if (family.contains(QLatin1String("sans"), Qt::CaseInsensitive))
        return 1;
    return family.contains(serif) ? 2 : 1;
}

// A run's font: the family it names (what fontconfig gives for it, as in
// TextEdit; a face of its kind where there is none), else the system's.
QFont fontOf(const Run &run, const Run &base, qreal px)
{
    QFont font = sans(px, run.bold >= 0 ? run.bold == 1 : base.bold == 1);
    const Run &named = run.family.isEmpty() && run.hint == 0 ? base : run;
    const int hint = named.hint > 0 ? named.hint : named.family.isEmpty() ? 0 : hintOf(named.family);
    if (hint > 0) {
        font.setFamilies({named.family.isEmpty() ? QString::fromLatin1(hint == 3 ? "monospace" : hint == 2 ? "serif" : "sans-serif") : named.family});
        font.setStyleHint(hint == 3 ? QFont::Monospace : hint == 2 ? QFont::Serif : QFont::SansSerif);
    }
    font.setItalic(run.italic >= 0 ? run.italic == 1 : base.italic == 1);
    font.setUnderline(run.underline >= 0 ? run.underline == 1 : base.underline == 1);
    font.setStrikeOut(run.strike >= 0 ? run.strike == 1 : base.strike == 1);
    return font;
}

// A file kept in a document that is no picture: a sheet, its corner folded.
void fileSheet(QPainter *painter, const QRectF &box)
{
    const qreal h = box.height() * 0.94, w = h * 0.76, fold = w * 0.32;
    const QRectF page(box.center().x() - w / 2, box.bottom() - h, w, h);
    QPainterPath sheet;
    sheet.moveTo(page.topLeft());
    sheet.lineTo(page.right() - fold, page.top());
    sheet.lineTo(page.right(), page.top() + fold);
    sheet.lineTo(page.bottomRight());
    sheet.lineTo(page.bottomLeft());
    sheet.closeSubpath();
    painter->save();
    painter->setPen(QPen(QColor(0xc2, 0xc2, 0xc6), std::max(1.0, h / 36)));
    painter->setBrush(QColor(0xfb, 0xfb, 0xfb));
    painter->drawPath(sheet);
    painter->setBrush(QColor(0xe2, 0xe2, 0xe6));
    painter->drawPolygon(QPolygonF({QPointF(page.right() - fold, page.top()), QPointF(page.right() - fold, page.top() + fold),
                                    QPointF(page.right(), page.top() + fold)}));
    painter->restore();
}

// Lays out a paragraph's runs in width px from y, wrapped; draws it if a
// painter is given. Returns its height. pxPerPt turns a run's points into
// pixels; leading scales the lines (Word's 1.08). A picture among the runs
// stands on the line's baseline, as a letter would, and makes the line as
// tall as it needs.
qreal layOut(QPainter *painter, const Para &para, qreal x, qreal y, qreal width, qreal pxPerPt, const Run &base, qreal leading, bool wrap = true)
{
    struct Placed {
        int at;
        QSizeF px;
        const Run *run;
    };
    QList<Placed> placed;
    QString text;
    QList<QTextLayout::FormatRange> ranges;
    qreal biggest = 0;
    for (const Run &run : para.runs) {
        QTextLayout::FormatRange range;
        range.start = int(text.size());
        if (run.size.isValid()) {
            // A letter nobody sees, as wide as the picture (QTextLayout
            // gives an object no room without a document).
            QSizeF px = run.size * pxPerPt / 20;
            if (px.width() > width)
                px *= width / px.width();
            QFont font = sans(1, false);
            font.setLetterSpacing(QFont::AbsoluteSpacing, std::max<qreal>(0, px.width() - QFontMetricsF(font).horizontalAdvance(QLatin1Char('x'))));
            range.length = 1;
            range.format.setFont(font);
            range.format.setForeground(QColor(Qt::transparent));
            ranges.append(range);
            placed.append({range.start, px, &run});
            text += QLatin1Char('x');
            continue;
        }
        const qreal pt = run.pt > 0 ? run.pt : base.pt;
        biggest = std::max(biggest, pt);
        range.length = int(run.text.size());
        range.format.setFont(fontOf(run, base, pt * pxPerPt));
        // (Qt sets raised and lowered letters at two thirds of their size.)
        if (run.script == 1 || run.script == -1)
            range.format.setVerticalAlignment(run.script == 1 ? QTextCharFormat::AlignSuperScript : QTextCharFormat::AlignSubScript);
        range.format.setForeground(run.color.isValid() ? run.color : base.color.isValid() ? base.color : QColor(Qt::black));
        if (run.back.isValid())
            range.format.setBackground(run.back);
        ranges.append(range);
        text += run.text;
    }
    const qreal emptyPt = para.endPt > 0 ? para.endPt : base.pt;
    if (text.isEmpty())
        return QFontMetricsF(fontOf(base, base, emptyPt * pxPerPt)).height() * leading;
    QTextLayout layout(text.replace(QLatin1Char('\n'), QChar::LineSeparator), sans((biggest > 0 ? biggest : emptyPt) * pxPerPt, false));
    layout.setFormats(ranges);
    QTextOption option;
    option.setWrapMode(wrap ? QTextOption::WordWrap : QTextOption::NoWrap);
    option.setAlignment(para.align >= 0 ? Qt::Alignment(para.align) : Qt::AlignLeft);
    if (!para.tabs.isEmpty()) {
        QList<QTextOption::Tab> stops;
        for (const qreal stop : para.tabs)
            stops.append(QTextOption::Tab(stop * pxPerPt / 20, QTextOption::LeftTab));
        option.setTabs(stops);
    }
    if (para.tabEvery > 0)
        option.setTabStopDistance(para.tabEvery * pxPerPt / 20);
    layout.setTextOption(option);
    const qreal first = wrap ? para.first * pxPerPt / 20 : 0;
    qreal height = 0;
    layout.beginLayout();
    for (QTextLine line = layout.createLine(); line.isValid(); line = layout.createLine()) {
        const qreal lx = line.lineNumber() == 0 ? first : 0;
        line.setLineWidth(std::max<qreal>(width - lx, 8));
        qreal tall = 0;
        for (const Placed &p : std::as_const(placed))
            if (p.at >= line.textStart() && p.at < line.textStart() + line.textLength())
                tall = std::max(tall, p.px.height());
        const qreal more = std::max<qreal>(0, tall - line.ascent());
        line.setPosition(QPointF(lx, height + more));
        height += more + line.height() * leading;
    }
    layout.endLayout();
    if (painter) {
        layout.draw(painter, QPointF(x, y));
        for (const Placed &p : std::as_const(placed)) {
            const QTextLine line = layout.lineForTextPosition(p.at);
            if (!line.isValid())
                continue;
            const QRectF box(x + line.cursorToX(p.at), y + line.y() + line.ascent() - p.px.height(), p.px.width(), p.px.height());
            if (p.run->picture.isNull()) {
                fileSheet(painter, box);
            } else {
                painter->setRenderHint(QPainter::SmoothPixmapTransform);
                painter->drawImage(box, p.run->picture);
            }
        }
    }
    return height;
}

int alignOf(const QString &value)
{
    if (value == u"center" || value == u"ctr")
        return Qt::AlignHCenter;
    if (value == u"right" || value == u"r" || value == u"end")
        return Qt::AlignRight;
    if (value == u"both" || value == u"just" || value == u"distribute")
        return Qt::AlignJustify;
    return Qt::AlignLeft;
}

int boolOf(const QXmlStreamReader &xml)
{
    const QString v = attr(xml, u"val");
    return v.isEmpty() || v == u"1" || v == u"true" || v == u"on" ? 1 : 0;
}

// -- What the readers below make of a document: paragraphs, pictures and
// tables one under another, drawn down a page.

// How a table's cell looks.
struct CellLook {
    qreal pad = -1, padY = -1; // twips, beside its words and over them; unset: 55, and as beside
    QColor fill;
    int edges = 0;   // 1 top, 2 left, 4 bottom, 8 right
    QColor lines[4];
    int upright = 0; // its words at the top; 1 in the middle, 2 at the bottom
};

struct Grid;

struct Block {
    Para para;
    Run base;
    qreal left = 0, leading = 1;
    QString marker;
    qreal markerLeft = 0;
    bool framed = false; // it held a picture or a box
    QImage picture;
    QSizeF size; // the picture's, twips
    std::shared_ptr<Grid> table;
};

struct GridCell {
    QList<Block> paras;
    int span = 1, rows = 1;
    bool covered = false;
    CellLook look;
    int joins = 0; // 1: the cells under it that say 2 are part of it
};

struct Grid {
    QList<qreal> widths; // twips; -1 where none is said
    QList<QList<GridCell>> rows;
};

qreal drawGrid(QPainter *painter, const Grid &table, qreal x, qreal y, qreal width, double k, qreal end);

// A paragraph, a picture or a table at y in width px; drawn if a painter
// is given. Returns its height. below: something stands over it (its space
// before counts then); a table stops past end.
qreal drawBlock(QPainter *painter, const Block &para, qreal x, const qreal top, bool below, qreal width, double k, qreal end)
{
    qreal y = top;
    if (para.table)
        return drawGrid(painter, *para.table, x, y, width, k, end);
    if (!para.picture.isNull()) {
        QSizeF size = para.size * k;
        if (size.width() > width)
            size *= width / size.width();
        const qreal px = para.para.align == Qt::AlignHCenter ? x + (width - size.width()) / 2 : para.para.align == Qt::AlignRight ? x + width - size.width() : x;
        if (painter) {
            painter->setRenderHint(QPainter::SmoothPixmapTransform);
            painter->drawImage(QRectF(px, y, size.width(), size.height()), para.picture);
        }
        return size.height();
    }
    Para shown = para.para;
    shown.endPt = para.base.pt;
    if (shown.before > 0 && below)
        y += shown.before * k;
    qreal left = std::min(para.left * k, width / 2);
    if (!para.marker.isEmpty()) {
        Para marker;
        Run mark = para.base;
        mark.text = para.marker;
        if (!shown.runs.isEmpty()) {
            if (shown.runs.first().pt > 0)
                mark.pt = shown.runs.first().pt;
            mark.color = shown.runs.first().color;
        }
        mark.bold = 0;
        marker.runs.append(mark);
        const QFontMetricsF metrics(sans(mark.pt * 20 * k, false));
        const qreal at = std::min(para.markerLeft * k, width / 2);
        layOut(painter, marker, x + at, y, width, 20 * k, para.base, para.leading, false);
        // A marker wider than its room pushes the text, as a tab would.
        left = std::max(left, at + metrics.horizontalAdvance(para.marker) + metrics.horizontalAdvance(QLatin1Char(' ')));
    }
    shown.first = std::max(shown.first, -left / k);
    y += layOut(painter, shown, x + left, y, std::max<qreal>(width - left, 8), 20 * k, para.base, para.leading);
    y += std::max<qreal>(shown.after, 0) * k;
    return y - top;
}

// Paragraphs, pictures and tables down from y in width px; drawn if a
// painter is given. Returns their height; stops past end.
qreal drawBlocks(QPainter *painter, const QList<Block> &paras, qreal x, const qreal top, qreal width, double k, qreal end)
{
    qreal y = top;
    for (const Block &para : paras) {
        if (y > end)
            break;
        y += drawBlock(painter, para, x, y, y > top, width, k, end);
    }
    return y - top;
}

// What a reader made of a document: its paragraphs, pictures and tables,
// and the page they go on (twips). whole: all of it was asked for, not the
// first page's worth.
struct Text {
    QList<Block> blocks;
    double pageW = 12240, pageH = 15840;
    double left = 1440, top = 1440, right = 1440, bottom = 1440;
    double view = 0; // rich text: the window it was saved in, across
    bool read = false;
};

// As many paragraphs as a first page could hold, or as a document read
// whole may have.
int most(bool whole)
{
    return whole ? 40000 : 300;
}

qreal drawGrid(QPainter *painter, const Grid &table, qreal x, const qreal top, qreal width, double k, qreal end)
{
    qsizetype columns = 0;
    for (const QList<GridCell> &row : table.rows)
        columns = std::max(columns, row.size());
    if (columns == 0)
        return 0;
    // The columns as wide as said, narrowed together to fit; those with no
    // width share what the others leave; else alike.
    QList<qreal> widths;
    qreal total = 0;
    qsizetype unsaid = 0;
    for (qsizetype i = 0; i < columns; ++i) {
        const qreal said = i < table.widths.size() ? table.widths.at(i) * k : -1;
        widths.append(said > 0 ? said : -1);
        total += std::max<qreal>(said, 0);
        unsaid += said > 0 ? 0 : 1;
    }
    const bool shared = unsaid > 0 && unsaid < columns && total < width - 8 * unsaid;
    for (qsizetype i = 0; i < columns; ++i) {
        if (unsaid == 0)
            widths[i] *= std::min<qreal>(1, width / total);
        else if (!shared)
            widths[i] = width / columns;
        else if (widths.at(i) < 0)
            widths[i] = (width - total) / unsaid;
    }
    const qreal hair = std::max(1.0, std::round(k * 15));
    auto padOf = [&](const GridCell &cell) { return (cell.look.pad >= 0 ? cell.look.pad : 55) * k; };
    auto padOver = [&](const GridCell &cell) { return cell.look.padY >= 0 ? cell.look.padY * k : padOf(cell); };
    auto wide = [&](const QList<GridCell> &row, qsizetype c) {
        qreal w = 0;
        for (qsizetype j = c; j < std::min<qsizetype>(c + row.at(c).span, columns); ++j)
            w += widths.at(j);
        return w;
    };
    // Each row as tall as its tallest cell (one that reaches into rows below
    // counts in its last), then the cells over the rows they span.
    QList<qreal> tall(table.rows.size(), 0);
    qreal y = top;
    for (qsizetype r = 0; r < table.rows.size() && y <= end; ++r) {
        const QList<GridCell> &row = table.rows.at(r);
        for (qsizetype c = 0; c < row.size(); ++c) {
            const GridCell &cell = row.at(c);
            if (cell.covered || cell.rows > 1)
                continue;
            tall[r] = std::max(tall.at(r), drawBlocks(nullptr, cell.paras, 0, 0, std::max<qreal>(wide(row, c) - 2 * padOf(cell), 8), k, 1e9)
                                               + 2 * padOver(cell));
        }
        if (tall.at(r) <= 0)
            tall[r] = QFontMetricsF(sans(12 * 20 * k, false)).height() + 110 * k;
        y += tall.at(r);
    }
    y = top;
    for (qsizetype r = 0; r < table.rows.size() && y <= end; ++r) {
        const QList<GridCell> &row = table.rows.at(r);
        qreal cx = x;
        for (qsizetype c = 0; c < row.size(); cx += widths.at(c), ++c) {
            const GridCell &cell = row.at(c);
            if (cell.covered || !painter)
                continue;
            qreal h = 0;
            for (qsizetype j = r; j < std::min<qsizetype>(r + cell.rows, table.rows.size()); ++j)
                h += tall.at(j);
            const qreal pad = padOf(cell), over = padOver(cell), w = wide(row, c), inner = std::max<qreal>(w - 2 * pad, 8);
            const QRectF box(std::round(cx), std::round(y), std::round(cx + w) - std::round(cx), std::round(y + h) - std::round(y));
            if (cell.look.fill.isValid())
                painter->fillRect(box, cell.look.fill);
            // Its words where the cell stands them: at the top, in the middle or at the bottom.
            const qreal spare = cell.look.upright == 0 ? 0 : std::max<qreal>(0, h - 2 * over - drawBlocks(nullptr, cell.paras, 0, 0, inner, k, 1e9));
            drawBlocks(painter, cell.paras, cx + pad, y + over + (cell.look.upright == 1 ? spare / 2 : spare), inner, k, 1e9);
            const QRectF edges[] = {QRectF(box.x(), box.y(), box.width() + hair, hair), QRectF(box.x(), box.y(), hair, box.height() + hair),
                                    QRectF(box.x(), box.bottom(), box.width() + hair, hair), QRectF(box.right(), box.y(), hair, box.height() + hair)};
            for (int i = 0; i < 4; ++i)
                if (cell.look.edges & (1 << i))
                    painter->fillRect(edges[i], cell.look.lines[i]);
        }
        y += tall.at(r);
    }
    return y - top;
}

// Cells that say they go on under one above (Word's and RTF's way) become
// that one, grown; a cell over several columns has covered ones after it.
void joinDown(Grid &grid)
{
    QList<QPair<qsizetype, qsizetype>> above; // by column: the row and the place of the cell that began
    for (qsizetype r = 0; r < grid.rows.size(); ++r) {
        QList<GridCell> &row = grid.rows[r];
        if (above.size() < row.size())
            above.resize(row.size(), {-1, -1});
        for (qsizetype c = 0; c < above.size(); ++c) {
            if (c >= row.size()) {
                above[c] = {-1, -1};
                continue;
            }
            GridCell &cell = row[c];
            if (cell.joins == 2 && above.at(c).first >= 0) {
                cell.covered = true;
                grid.rows[above.at(c).first][above.at(c).second].rows = int(r - above.at(c).first + 1);
            } else {
                above[c] = cell.joins == 1 && !cell.covered ? QPair<qsizetype, qsizetype>(r, c) : QPair<qsizetype, qsizetype>(-1, -1);
            }
        }
    }
}

// A white page in the shape given, drawn 512 to 1024 px tall by draw
// (painter, width, height) and fitted in box.
template<typename F>
QImage paper(double pageW, double pageH, int box, F draw)
{
    if (pageW < 1000 || pageH < 1000 || pageW > 8 * pageH || pageH > 8 * pageW)
        return {};
    const int height = std::max(512, std::min(2 * box, 1024)), width = qRound(height * pageW / pageH);
    QImage page(width, height, QImage::Format_ARGB32_Premultiplied);
    page.fill(Qt::white);
    QPainter painter(&page);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setRenderHint(QPainter::TextAntialiasing);
    draw(painter, width, height);
    painter.end();
    return fit(page, box);
}

// -- Word: the first page's paragraphs and tables, in their sizes, faces,
// weights and colors.

struct WordStyle {
    Run run;
    qreal after = -1;
    int align = -1;
    QString basedOn;
    // A paragraph style's indent (twips; left unset: -1) and the list it puts its paragraphs in.
    qreal left = -1, first = 0;
    QString list;
    int level = -1;
    // A table style's lines: top, left, bottom, right, between rows, between columns.
    int sides = 0;
    QColor lines[6];
};

QColor wordHighlight(const QString &name)
{
    static const QHash<QString, QColor> colors = {
        {QStringLiteral("yellow"), QColor(0xff, 0xff, 0x00)},   {QStringLiteral("green"), QColor(0x00, 0xff, 0x00)},
        {QStringLiteral("cyan"), QColor(0x00, 0xff, 0xff)},     {QStringLiteral("magenta"), QColor(0xff, 0x00, 0xff)},
        {QStringLiteral("blue"), QColor(0x00, 0x00, 0xff)},     {QStringLiteral("red"), QColor(0xff, 0x00, 0x00)},
        {QStringLiteral("darkBlue"), QColor(0x00, 0x00, 0x80)}, {QStringLiteral("darkCyan"), QColor(0x00, 0x80, 0x80)},
        {QStringLiteral("darkGreen"), QColor(0x00, 0x80, 0x00)}, {QStringLiteral("darkMagenta"), QColor(0x80, 0x00, 0x80)},
        {QStringLiteral("darkRed"), QColor(0x80, 0x00, 0x00)},  {QStringLiteral("darkYellow"), QColor(0x80, 0x80, 0x00)},
        {QStringLiteral("darkGray"), QColor(0x80, 0x80, 0x80)}, {QStringLiteral("lightGray"), QColor(0xc0, 0xc0, 0xc0)},
    };
    return colors.value(name);
}

void readWordRun(QXmlStreamReader &xml, Run &run)
{
    within(xml, [&] {
        const auto n = xml.name();
        if (n == u"b")
            run.bold = boolOf(xml);
        else if (n == u"i")
            run.italic = boolOf(xml);
        else if (n == u"strike")
            run.strike = boolOf(xml);
        else if (n == u"u")
            run.underline = attr(xml, u"val") == u"none" ? 0 : 1;
        else if (n == u"sz")
            run.pt = number(attr(xml, u"val"), -2) / 2;
        else if (n == u"color" && attr(xml, u"val") != u"auto")
            run.color = hex(attr(xml, u"val"));
        else if (n == u"highlight")
            run.back = wordHighlight(attr(xml, u"val"));
        else if (n == u"vertAlign")
            run.script = attr(xml, u"val") == u"superscript" ? 1 : attr(xml, u"val") == u"subscript" ? -1 : 2;
        else if (n == u"rFonts" && !attr(xml, u"ascii").isEmpty()) {
            run.family = attr(xml, u"ascii");
            run.hint = 0;
        }
        return false;
    });
}

// The sides spoken of under w:tblBorders or w:tcBorders: bit i of sides
// where side i (of count) has a line, its color in lines; said, the sides
// spoken of at all.
void wordBorders(QXmlStreamReader &xml, int count, int *sides, int *said, QColor *lines)
{
    within(xml, [&] {
        const auto n = xml.name();
        const int i = n == u"top" ? 0 : n == u"left" || n == u"start" ? 1 : n == u"bottom" ? 2 : n == u"right" || n == u"end" ? 3
            : n == u"insideH" ? 4 : n == u"insideV" ? 5 : -1;
        if (i < 0 || i >= count)
            return false;
        if (said)
            *said |= 1 << i;
        const QString val = attr(xml, u"val"), color = attr(xml, u"color");
        if (val.isEmpty() || val == u"nil" || val == u"none") {
            *sides &= ~(1 << i);
        } else {
            *sides |= 1 << i;
            lines[i] = color.isEmpty() || color == u"auto" ? QColor(Qt::black) : hex(color);
        }
        return false;
    });
}

QHash<QString, WordStyle> wordStyles(const QByteArray &bytes, WordStyle *defaults, QString *normal)
{
    QHash<QString, WordStyle> styles;
    QXmlStreamReader xml(bytes);
    while (!xml.atEnd() && !xml.hasError()) {
        if (xml.readNext() != QXmlStreamReader::StartElement)
            continue;
        const QString type = xml.name() == u"style" ? attr(xml, u"type") : QString();
        if (xml.name() == u"docDefaults") {
            within(xml, [&] {
                if (xml.name() == u"rPr") {
                    readWordRun(xml, defaults->run);
                    return true;
                }
                if (xml.name() == u"spacing")
                    defaults->after = number(attr(xml, u"after"), -1);
                return false;
            });
        } else if (type == u"paragraph" || type == u"table") {
            // (A table's style is kept under "table:", its name may be a paragraph style's too.)
            const QString id = (type == u"table" ? QStringLiteral("table:") : QString()) + attr(xml, u"styleId");
            if (attr(xml, u"default") == u"1" && type == u"paragraph")
                *normal = id;
            WordStyle style;
            within(xml, [&] {
                const auto n = xml.name();
                if (n == u"rPr") {
                    readWordRun(xml, style.run);
                    return true;
                }
                if (n == u"tblBorders") {
                    wordBorders(xml, 6, &style.sides, nullptr, style.lines);
                    return true;
                }
                if (n == u"tblStylePr") { // what its first row, its bands… have of their own
                    xml.skipCurrentElement();
                    return true;
                }
                if (n == u"basedOn")
                    style.basedOn = (type == u"table" ? QStringLiteral("table:") : QString()) + attr(xml, u"val");
                else if (n == u"spacing")
                    style.after = number(attr(xml, u"after"), -1);
                else if (n == u"jc" && type == u"paragraph")
                    style.align = alignOf(attr(xml, u"val"));
                else if (n == u"ind" && type == u"paragraph") {
                    const QString from = attr(xml, u"left").isEmpty() ? attr(xml, u"start") : attr(xml, u"left");
                    style.left = std::max<qreal>(0, number(from));
                    style.first = attr(xml, u"hanging").isEmpty() ? number(attr(xml, u"firstLine")) : -number(attr(xml, u"hanging"));
                } else if (n == u"numId" && type == u"paragraph")
                    style.list = attr(xml, u"val");
                else if (n == u"ilvl" && type == u"paragraph")
                    style.level = attr(xml, u"val").toInt();
                return false;
            });
            styles.insert(id, style);
        }
    }
    return styles;
}

// A list's level, as the numbering part sets it out.
struct WordLevel {
    QString format = QStringLiteral("decimal"), text;
    int start = 1;
    qreal left = -1, first = 0; // twips, as a paragraph's
};

QString roman(int n);

// The lists by their ids (w:num), each level by its depth: the levels of
// what the list is made from (w:abstractNum), then what it says over them.
QHash<QString, QHash<int, WordLevel>> wordLists(const QByteArray &bytes)
{
    QHash<QString, QHash<int, WordLevel>> abstracts, lists;
    auto readLevel = [](QXmlStreamReader &xml, WordLevel &level) {
        within(xml, [&] {
            const auto n = xml.name();
            if (n == u"start")
                level.start = attr(xml, u"val").toInt();
            else if (n == u"numFmt")
                level.format = attr(xml, u"val");
            else if (n == u"lvlText")
                level.text = attr(xml, u"val");
            else if (n == u"ind") {
                const QString from = attr(xml, u"left").isEmpty() ? attr(xml, u"start") : attr(xml, u"left");
                level.left = std::max<qreal>(0, number(from));
                level.first = attr(xml, u"hanging").isEmpty() ? number(attr(xml, u"firstLine")) : -number(attr(xml, u"hanging"));
            } else if (n == u"rPr") { // (its marker's own look)
                xml.skipCurrentElement();
                return true;
            }
            return false;
        });
    };
    QXmlStreamReader xml(bytes);
    while (!xml.atEnd() && !xml.hasError()) {
        if (xml.readNext() != QXmlStreamReader::StartElement)
            continue;
        if (xml.name() == u"abstractNum") {
            QHash<int, WordLevel> &levels = abstracts[attr(xml, u"abstractNumId")];
            within(xml, [&] {
                if (xml.name() != u"lvl")
                    return false;
                readLevel(xml, levels[attr(xml, u"ilvl").toInt()]);
                return true;
            });
        } else if (xml.name() == u"num") {
            QHash<int, WordLevel> &levels = lists[attr(xml, u"numId")];
            int depth = 0;
            within(xml, [&] {
                const auto n = xml.name();
                if (n == u"abstractNumId") {
                    levels = abstracts.value(attr(xml, u"val"));
                } else if (n == u"lvlOverride") {
                    depth = attr(xml, u"ilvl").toInt();
                } else if (n == u"startOverride") {
                    levels[depth].start = attr(xml, u"val").toInt();
                } else if (n == u"lvl") {
                    WordLevel level;
                    readLevel(xml, level);
                    levels[depth] = level;
                    return true;
                }
                return false;
            });
        }
    }
    return lists;
}

// A number as a level writes numbers.
QString wordNumber(const QString &format, int n)
{
    if (format == u"lowerLetter" || format == u"upperLetter") {
        const QString letters = QString(QChar(u'a' + (std::max(n, 1) - 1) % 26)).repeated(std::min((std::max(n, 1) - 1) / 26 + 1, 8));
        return format.startsWith(u'u') ? letters.toUpper() : letters;
    }
    if (format == u"lowerRoman")
        return roman(n);
    if (format == u"upperRoman")
        return roman(n).toUpper();
    if (format == u"decimalZero")
        return QStringLiteral("%1").arg(n, 2, 10, QLatin1Char('0'));
    return QString::number(n);
}

// A bullet as it shows: Word's are letters of Symbol and Wingdings, kept
// where no other font has any.
QString wordBullet(const QString &text)
{
    if (text.isEmpty())
        return QString(QChar(0x2022));
    const char16_t c = text.at(0).unicode();
    if (c == 0xf0a7 || c == 0xa7)
        return QString(QChar(0x25aa)); // Wingdings' small square
    if (c == u'o')
        return QString(QChar(0x25e6)); // Courier New's o: a ring
    if (c == 0xf0d8)
        return QString(QChar(0x27a2)); // an arrowhead
    if (c == 0xf0fc)
        return QString(QChar(0x2713)); // a check
    if (c == 0xf0b7 || c == 0xb7 || text.at(0).category() == QChar::Other_PrivateUse)
        return QString(QChar(0x2022));
    return text;
}

Text wordText(const KArchiveDirectory *root, const QString &main, bool whole)
{
    const QByteArray document = entry(root, main);
    if (document.isEmpty())
        return {};
    WordStyle defaults;
    defaults.run.pt = 10; // the spec's, without docDefaults
    defaults.run.bold = 0;
    QString normal;
    const Rels rels = relsOf(root, main);
    const QHash<QString, WordStyle> styles = wordStyles(entry(root, rels.byType.value(QStringLiteral("styles"))), &defaults, &normal);
    const QHash<QString, QHash<int, WordLevel>> lists = wordLists(entry(root, rels.byType.value(QStringLiteral("numbering"))));
    // Where each list's counting is, level by level (0: not begun).
    QHash<QString, QList<int>> counted;
    // What the paragraph being read says of itself: an indent, a list.
    bool saidIndent = false;
    QString listed;
    int depth = -1, pictures = 0;

    // The page and its margins (twips), from the last section's properties.
    auto sectionValue = [&](const char *element, const char *name, double fallback) {
        const qsizetype at = document.lastIndexOf(element);
        if (at < 0)
            return fallback;
        const QByteArray tag = document.mid(at, document.indexOf('>', at) - at);
        const QRegularExpression re(QStringLiteral("\\b(?:w:)?%1=\"(\\d+)\"").arg(QLatin1String(name)));
        const auto match = re.match(QString::fromLatin1(tag));
        return match.hasMatch() ? match.captured(1).toDouble() : fallback;
    };
    const double pageW = sectionValue("<w:pgSz", "w", 12240), pageH = sectionValue("<w:pgSz", "h", 15840);
    const double top = sectionValue("<w:pgMar", "top", 1440), bottom = sectionValue("<w:pgMar", "bottom", 1440);
    const double left = sectionValue("<w:pgMar", "left", 1440), right = sectionValue("<w:pgMar", "right", 1440);

    // A table being read: where it goes when it ends, its lines (its
    // style's, then its own) and the sides each cell spoke of itself.
    struct Open {
        std::shared_ptr<Grid> grid;
        QList<Block> *outer;
        WordStyle look;
        QList<QList<int>> said;
    };
    QList<Block> blocks;
    QList<Block> *sink = &blocks;
    std::vector<Open> open;

    // A paragraph's style's run and spacing, through what each is based
    // on; Word's own for the usual headings when there are no styles.
    auto finish = [&](Block &out) {
        const QString named = out.para.style;
        WordStyle style = defaults;
        if (!open.empty() && open.back().look.after >= 0)
            style.after = open.back().look.after;
        QStringList chain;
        for (QString id = named.isEmpty() ? normal : named; !id.isEmpty() && chain.size() < 8 && !chain.contains(id);) {
            chain.prepend(id);
            id = styles.value(id).basedOn;
        }
        for (const QString &id : std::as_const(chain)) {
            const WordStyle s = styles.value(id);
            over(style.run, s.run);
            if (s.after >= 0)
                style.after = s.after;
            if (s.align >= 0)
                style.align = s.align;
            if (s.left >= 0) {
                style.left = s.left;
                style.first = s.first;
            }
            if (!s.list.isEmpty())
                style.list = s.list;
            if (s.level >= 0)
                style.level = s.level;
        }
        if (!styles.contains(named)) {
            if (named == u"Title")
                style.run.pt = 28;
            else if (named == u"Heading1") {
                style.run = Run{};
                style.run.pt = 16;
                style.run.color = QColor(0x2f, 0x54, 0x96);
            } else if (named == u"Heading2") {
                style.run = Run{};
                style.run.pt = 13;
                style.run.color = QColor(0x2f, 0x54, 0x96);
            }
        }
        out.base = style.run;
        out.leading = 1.08;
        // Its indent: its own, else its list's level's, else its style's.
        // In a list its marker stands where the first line would begin,
        // and its words at the indent.
        const QString list = listed.isEmpty() ? style.list : listed;
        const int level = std::clamp(depth >= 0 ? depth : style.level, 0, 8);
        if (!saidIndent && style.left >= 0) {
            out.left = style.left;
            out.para.first = style.first;
        }
        if (!list.isEmpty() && list != u"0" && lists.contains(list)) {
            const QHash<int, WordLevel> levels = lists.value(list);
            const WordLevel here = levels.value(level);
            if (!saidIndent && here.left >= 0) {
                out.left = here.left;
                out.para.first = here.first;
            }
            QList<int> &counts = counted[list];
            counts.resize(9, 0);
            counts[level] = counts.at(level) > 0 ? counts.at(level) + 1 : std::max(here.start, 0);
            for (int deeper = level + 1; deeper < 9; ++deeper)
                counts[deeper] = 0;
            if (here.format == u"bullet") {
                out.marker = wordBullet(here.text);
            } else if (here.format != u"none") {
                out.marker = here.text;
                for (int one = 0; one < 9; ++one) {
                    const WordLevel that = levels.value(one);
                    out.marker.replace(QLatin1Char('%') + QString::number(one + 1),
                                       wordNumber(that.format, counts.at(one) > 0 ? counts.at(one) : std::max(that.start, 1)));
                }
            }
            if (!out.marker.isEmpty()) {
                out.markerLeft = std::max<qreal>(0, out.left + std::min<qreal>(out.para.first, 0));
                out.para.first = std::max<qreal>(out.para.first, 0);
            }
        }
        if (out.para.align < 0)
            out.para.align = style.align;
        if (out.para.after < 0)
            out.para.after = std::max<qreal>(style.after, 0);
    };
    // A table ends: cells joined to those above, and each cell's sides it
    // didn't speak of from the table's, by where in the table it is.
    auto close = [&] {
        Open table = std::move(open.back());
        open.pop_back();
        Grid &grid = *table.grid;
        joinDown(grid);
        qsizetype columns = 0;
        for (const QList<GridCell> &row : std::as_const(grid.rows))
            columns = std::max(columns, row.size());
        for (qsizetype r = 0; r < grid.rows.size(); ++r)
            for (qsizetype c = 0; c < grid.rows.at(r).size(); ++c) {
                GridCell &cell = grid.rows[r][c];
                const int said = table.said.value(r).value(c);
                const bool outer[4] = {r == 0, c == 0, r + cell.rows >= grid.rows.size(), c + cell.span >= columns};
                for (int i = 0; i < 4; ++i) {
                    const int from = outer[i] ? i : i % 2 == 0 ? 4 : 5;
                    if (!(said & (1 << i)) && (table.look.sides & (1 << from))) {
                        cell.look.edges |= 1 << i;
                        cell.look.lines[i] = table.look.lines[from];
                    }
                }
            }
        Block out;
        out.table = table.grid;
        table.outer->append(out);
        sink = table.outer;
    };

    // Its paragraphs and tables, as many as could fill a page.
    QXmlStreamReader xml(document);
    bool inPara = false, done = false, next = false; // (next: this paragraph begins the next page)
    int count = 0;
    Block block;
    Run run;
    while (!xml.atEnd() && !xml.hasError() && count < most(whole) && !(done && !inPara)) {
        const auto token = xml.readNext();
        const auto n = xml.name();
        if (token == QXmlStreamReader::EndElement) {
            if (n == u"p" && inPara) {
                inPara = false;
                if (next)
                    break;
                finish(block);
                sink->append(block);
                ++count;
            } else if (n == u"tc" && !open.empty() && !open.back().grid->rows.isEmpty() && !open.back().grid->rows.last().isEmpty()) {
                // (One over several columns has covered cells after it.)
                QList<GridCell> &row = open.back().grid->rows.last();
                GridCell covered;
                covered.covered = true;
                covered.joins = row.last().joins;
                for (int i = row.last().span; i > 1 && row.size() < 64; --i) {
                    row.append(covered);
                    open.back().said.last().append(0);
                }
                sink = open.back().outer;
            } else if (n == u"tbl" && !open.empty()) {
                close();
            }
            continue;
        }
        if (token != QXmlStreamReader::StartElement)
            continue;
        if (n == u"tbl" && !inPara) {
            open.push_back({std::make_shared<Grid>(), sink, WordStyle(), {}});
        } else if (n == u"tblPr" && !open.empty() && !inPara) {
            WordStyle &look = open.back().look;
            within(xml, [&] {
                if (xml.name() == u"tblStyle") {
                    QStringList chain;
                    for (QString id = QStringLiteral("table:") + attr(xml, u"val"); styles.contains(id) && chain.size() < 8 && !chain.contains(id);) {
                        chain.prepend(id);
                        id = styles.value(id).basedOn;
                    }
                    for (const QString &id : std::as_const(chain)) {
                        const WordStyle s = styles.value(id);
                        if (s.sides != 0) {
                            look.sides = s.sides;
                            std::copy(std::begin(s.lines), std::end(s.lines), std::begin(look.lines));
                        }
                        if (s.after >= 0)
                            look.after = s.after;
                    }
                } else if (xml.name() == u"tblBorders") {
                    wordBorders(xml, 6, &look.sides, nullptr, look.lines);
                    return true;
                }
                return false;
            });
        } else if (n == u"gridCol" && !open.empty() && !inPara) {
            if (open.back().grid->widths.size() < 64)
                open.back().grid->widths.append(number(attr(xml, u"w"), -1));
        } else if (n == u"tr" && !open.empty() && !inPara) {
            open.back().grid->rows.append(QList<GridCell>());
            open.back().said.append(QList<int>());
        } else if (n == u"tc" && !open.empty() && !inPara && !open.back().grid->rows.isEmpty()) {
            GridCell cell;
            cell.look.pad = 108; // Word's, beside the words; none over them
            cell.look.padY = 0;
            open.back().grid->rows.last().append(cell);
            open.back().said.last().append(0);
            sink = &open.back().grid->rows.last().last().paras;
        } else if (n == u"tcPr" && !open.empty() && !inPara && !open.back().grid->rows.isEmpty() && !open.back().grid->rows.last().isEmpty()) {
            GridCell &cell = open.back().grid->rows.last().last();
            int &said = open.back().said.last().last();
            within(xml, [&] {
                const auto m = xml.name();
                const QString val = attr(xml, u"val");
                if (m == u"gridSpan") {
                    cell.span = std::clamp(val.toInt(), 1, 64);
                } else if (m == u"vMerge") {
                    cell.joins = val == u"restart" ? 1 : 2;
                } else if (m == u"shd") {
                    const QString fill = attr(xml, u"fill");
                    if (!fill.isEmpty() && fill != u"auto")
                        cell.look.fill = hex(fill);
                } else if (m == u"vAlign") {
                    cell.look.upright = val == u"center" ? 1 : val == u"bottom" ? 2 : 0;
                } else if (m == u"tcBorders") {
                    wordBorders(xml, 4, &cell.look.edges, &said, cell.look.lines);
                    return true;
                }
                return false;
            });
        } else if (n == u"p") {
            block = Block();
            inPara = true;
            saidIndent = false;
            listed.clear();
            depth = -1;
        } else if (!inPara) {
            continue;
        } else if (n == u"pPr") {
            Para &para = block.para;
            within(xml, [&] {
                const auto m = xml.name();
                if (m == u"pStyle")
                    para.style = attr(xml, u"val");
                else if (m == u"spacing") {
                    para.after = number(attr(xml, u"after"), -1);
                    para.before = number(attr(xml, u"before"), -1);
                } else if (m == u"jc")
                    para.align = alignOf(attr(xml, u"val"));
                else if (m == u"ind") {
                    const QString from = attr(xml, u"left").isEmpty() ? attr(xml, u"start") : attr(xml, u"left");
                    block.left = std::max<qreal>(0, number(from));
                    para.first = attr(xml, u"hanging").isEmpty() ? number(attr(xml, u"firstLine")) : -number(attr(xml, u"hanging"));
                    saidIndent = true;
                } else if (m == u"numId")
                    listed = attr(xml, u"val");
                else if (m == u"ilvl")
                    depth = attr(xml, u"val").toInt();
                else if (m == u"rPr") {
                    xml.skipCurrentElement();
                    return true;
                }
                return false;
            });
        } else if (n == u"r") {
            run = {};
        } else if (n == u"rPr") {
            readWordRun(xml, run);
        } else if (n == u"t") {
            Run piece = run;
            piece.text = xml.readElementText();
            block.para.runs.append(piece);
        } else if (n == u"tab") {
            Run piece = run;
            piece.text = QStringLiteral("    ");
            block.para.runs.append(piece);
        } else if (n == u"br" || n == u"cr") {
            // A page ends here by the writer's word, or where Word last laid it out.
            if (attr(xml, u"type") == u"page") {
                done = !whole && (count > 0 || !block.para.runs.isEmpty());
                next = done && block.para.runs.isEmpty();
                continue;
            }
            Run piece = run;
            piece.text = QStringLiteral("\n");
            block.para.runs.append(piece);
        } else if (n == u"lastRenderedPageBreak") {
            done = !whole && (count > 0 || !block.para.runs.isEmpty());
            next = done && block.para.runs.isEmpty();
        } else if (n == u"drawing" || n == u"pict") {
            // A picture, in its line: as large as the document says (EMU,
            // or an older one's points), else a pixel to 1/96 inch.
            QString id;
            QSizeF size;
            within(xml, [&] {
                const auto m = xml.name();
                if (m == u"extent" && !size.isValid())
                    size = QSizeF(number(attr(xml, u"cx")), number(attr(xml, u"cy"))) / 635;
                else if (m == u"blip" && id.isEmpty())
                    id = attr(xml, u"embed");
                else if (m == u"imagedata" && id.isEmpty())
                    id = nsAttr(xml, u"id");
                else if (m == u"shape" && !size.isValid()) {
                    static const QRegularExpression wide(QStringLiteral("(?:^|;)\\s*width:\\s*([0-9.]+)pt")), tall(QStringLiteral("(?:^|;)\\s*height:\\s*([0-9.]+)pt"));
                    const QString style = attr(xml, u"style");
                    const auto w = wide.match(style), h = tall.match(style);
                    if (w.hasMatch() && h.hasMatch())
                        size = QSizeF(w.captured(1).toDouble(), h.captured(1).toDouble()) * 20;
                }
                return false;
            });
            Run piece = run;
            if (pictures < (whole ? 48 : 8) && rels.byId.contains(id))
                piece.picture = decode(entry(root, rels.byId.value(id)), 1024);
            if (!piece.picture.isNull()) {
                ++pictures;
                piece.size = size.width() > 0 && size.height() > 0 ? size : QSizeF(piece.picture.size()) * 15;
                block.para.runs.append(piece);
            }
        } else if (n == u"instrText" || n == u"delText" || n == u"footnoteReference") {
            xml.skipCurrentElement();
        }
    }
    while (!open.empty())
        close();
    return {blocks, pageW, pageH, left, top, right, bottom, 0, true};
}

// A document's first page on its paper, inside its margins.
QImage firstPage(const Text &text, int box)
{
    if (!text.read)
        return {};
    return paper(text.pageW, text.pageH, box, [&](QPainter &painter, int width, int height) {
        const double k = height / text.pageH; // px a twip
        painter.setClipRect(QRectF(0, 0, width, height - text.bottom * k / 2));
        drawBlocks(&painter, text.blocks, text.left * k, text.top * k, (text.pageW - text.left - text.right) * k, k, height - text.bottom * k);
    });
}

// -- OpenDocument text: the first page as LibreOffice lays it, from the
// styles (styles.xml's and the content's own), the paragraphs, the tables
// and the pictures.

// A length ("0.5in", "1.27cm", "12pt") in twips; -1 for none.
qreal twipsOf(const QString &length)
{
    static const QRegularExpression re(QStringLiteral("^(-?[0-9.]+)(in|cm|mm|pt|pc|px)$"));
    const auto match = re.match(length);
    if (!match.hasMatch())
        return -1;
    const double value = match.captured(1).toDouble();
    const QString unit = match.captured(2);
    return value * (unit == u"in" ? 1440 : unit == u"cm" ? 1440 / 2.54 : unit == u"mm" ? 1440 / 25.4 : unit == u"pc" ? 240 : unit == u"px" ? 15 : 20);
}

struct OdfStyle : CellLook {
    Run run;
    qreal scale = -1;              // a size in percent of what it comes from
    qreal before = -1, after = -1; // twips
    qreal left = -1;
    qreal leading = -1;
    int align = -1;
    int breaks = 0; // 1: a page begins before it, 2: after it
    bool hidden = false;
    QString parent;
    qreal width = -1; // a table's column
};

struct OdfLevel {
    QString kind; // "bullet", "number"
    QString text, before, after;
    int start = 1;
    qreal left = -1, indent = 0; // twips: the text's edge, and the marker's from it
};

struct Odf {
    const KArchiveDirectory *root = nullptr;
    QHash<QString, OdfStyle> styles; // "paragraph:Name", "text:Name"…; a family alone is its default
    QHash<QString, QHash<int, OdfLevel>> lists;
    QHash<QString, QRectF> layouts; // a page layout's margins as a rectangle's edges; "Name\nsize" its size
    QHash<QString, Run> faces;      // a font as the file names it: its family and kind
    QString layout;
    QList<Block> paras;
    QList<Block> *sink = &paras;
    int count = 0, pictures = 0;
    bool done = false; // the first page's end was met
    bool whole = false; // (never, then: the whole text is wanted)

    OdfStyle resolved(const QString &family, const QString &name) const
    {
        OdfStyle out = family == u"paragraph" ? styles.value(family) : OdfStyle();
        QStringList chain;
        for (QString id = name; !id.isEmpty() && chain.size() < 12 && !chain.contains(id); id = styles.value(family + QLatin1Char(':') + id).parent)
            chain.prepend(id);
        for (const QString &id : std::as_const(chain)) {
            const OdfStyle s = styles.value(family + QLatin1Char(':') + id);
            if (s.run.pt <= 0 && s.scale > 0 && out.run.pt > 0)
                out.run.pt *= s.scale;
            else if (s.run.pt <= 0 && s.scale > 0)
                out.scale = (out.scale > 0 ? out.scale : 1) * s.scale;
            over(out.run, s.run);
            if (s.before >= 0)
                out.before = s.before;
            if (s.after >= 0)
                out.after = s.after;
            if (s.left >= 0)
                out.left = s.left;
            if (s.leading > 0)
                out.leading = s.leading;
            if (s.align >= 0)
                out.align = s.align;
            out.hidden = out.hidden || s.hidden;
            out.breaks = s.breaks;
        }
        return out;
    }
};

// The styles of styles.xml or of content.xml, to its body (styles.xml's
// automatic ones belong to headers and footers: only its pages are taken).
void readOdfStyles(QXmlStreamReader &xml, Odf &odf, bool named)
{
    bool automatic = false;
    while (!xml.atEnd() && !xml.hasError()) {
        const auto token = xml.readNext();
        if (token == QXmlStreamReader::EndElement && xml.name() == u"automatic-styles")
            automatic = false;
        if (token != QXmlStreamReader::StartElement)
            continue;
        const auto n = xml.name();
        if (n == u"body")
            return;
        if (n == u"automatic-styles") {
            automatic = true;
        } else if (n == u"font-face") {
            QString family = attr(xml, u"font-family");
            if (family.size() > 1 && family.startsWith(QLatin1Char('\'')) && family.endsWith(QLatin1Char('\'')))
                family = family.mid(1, family.size() - 2);
            const QString kind = attr(xml, u"font-family-generic");
            Run face;
            face.family = family;
            face.hint = kind == u"roman" ? 2 : kind == u"modern" ? 3 : kind == u"swiss" ? 1 : 0;
            odf.faces.insert(attr(xml, u"name"), face);
        } else if (n == u"style" || n == u"default-style") {
            const QString family = attr(xml, u"family");
            if ((family != u"paragraph" && family != u"text" && family != u"table-column" && family != u"table-cell") || (named && automatic)) {
                xml.skipCurrentElement();
                continue;
            }
            OdfStyle style;
            style.parent = attr(xml, u"parent-style-name");
            if (!attr(xml, u"master-page-name").isEmpty())
                style.breaks = 1;
            const QString key = n == u"style" ? family + QLatin1Char(':') + attr(xml, u"name") : family;
            within(xml, [&] {
                const auto m = xml.name();
                if (m == u"text-properties") {
                    const QString size = attr(xml, u"font-size"), weight = attr(xml, u"font-weight"), color = attr(xml, u"color");
                    if (size.endsWith(QLatin1Char('%')))
                        style.scale = number(size.chopped(1), 100) / 100;
                    else if (!size.isEmpty())
                        style.run.pt = twipsOf(size) / 20;
                    if (!weight.isEmpty())
                        style.run.bold = weight == u"bold" || weight.toInt() >= 600 ? 1 : 0;
                    if (color.startsWith(QLatin1Char('#')))
                        style.run.color = hex(color.mid(1));
                    const QString slant = attr(xml, u"font-style"), under = attr(xml, u"text-underline-style"),
                                  through = attr(xml, u"text-line-through-style"), back = attr(xml, u"background-color"),
                                  face = attr(xml, u"font-name");
                    if (!slant.isEmpty())
                        style.run.italic = slant == u"normal" ? 0 : 1;
                    if (!under.isEmpty())
                        style.run.underline = under == u"none" ? 0 : 1;
                    if (!through.isEmpty())
                        style.run.strike = through == u"none" ? 0 : 1;
                    if (back.startsWith(QLatin1Char('#')))
                        style.run.back = hex(back.mid(1));
                    const QString raised = attr(xml, u"text-position");
                    if (!raised.isEmpty())
                        style.run.script = raised.startsWith(QLatin1String("super")) ? 1 : raised.startsWith(QLatin1String("sub")) ? -1
                            : raised.startsWith(QLatin1Char('-')) ? -1 : raised.startsWith(QLatin1String("0%")) ? 2 : 1;
                    if (odf.faces.contains(face)) {
                        style.run.family = odf.faces.value(face).family;
                        style.run.hint = odf.faces.value(face).hint;
                    }
                    style.hidden = attr(xml, u"display") == u"none";
                } else if (m == u"paragraph-properties") {
                    const QString align = attr(xml, u"text-align"), line = attr(xml, u"line-height");
                    if (!align.isEmpty())
                        style.align = align == u"start" ? int(Qt::AlignLeft) : align == u"justify" ? int(Qt::AlignJustify) : alignOf(align);
                    style.before = twipsOf(attr(xml, u"margin-top"));
                    style.after = twipsOf(attr(xml, u"margin-bottom"));
                    style.left = twipsOf(attr(xml, u"margin-left"));
                    if (line.endsWith(QLatin1Char('%')))
                        style.leading = number(line.chopped(1), 100) / 100;
                    if (attr(xml, u"break-before") == u"page")
                        style.breaks = 1;
                    else if (attr(xml, u"break-after") == u"page")
                        style.breaks = 2;
                } else if (m == u"table-column-properties") {
                    style.width = twipsOf(attr(xml, u"column-width"));
                } else if (m == u"table-cell-properties") {
                    const QString fill = attr(xml, u"background-color");
                    if (fill.startsWith(QLatin1Char('#')))
                        style.fill = hex(fill.mid(1));
                    style.pad = twipsOf(attr(xml, u"padding"));
                    const QString upright = attr(xml, u"vertical-align");
                    style.upright = upright == u"middle" ? 1 : upright == u"bottom" ? 2 : 0;
                    // "0.5pt solid #000000", or none; one for all sides, or each its own
                    static const QStringView sides[] = {u"border-top", u"border-left", u"border-bottom", u"border-right"};
                    const QString all = attr(xml, u"border");
                    for (int i = 0; i < 4; ++i) {
                        const QString own = attr(xml, sides[i]);
                        const QString line = own.isEmpty() ? all : own;
                        if (line.isEmpty() || line == u"none" || line == u"hidden")
                            continue;
                        style.edges |= 1 << i;
                        const QString color = line.section(QLatin1Char(' '), -1);
                        style.lines[i] = color.startsWith(QLatin1Char('#')) ? hex(color.mid(1)) : QColor(Qt::black);
                    }
                }
                return false;
            });
            odf.styles.insert(key, style);
        } else if (n == u"list-style") {
            const QString name = attr(xml, u"name");
            QHash<int, OdfLevel> levels;
            within(xml, [&] {
                const auto m = xml.name();
                if (m != u"list-level-style-bullet" && m != u"list-level-style-number")
                    return false;
                OdfLevel level;
                const int at = attr(xml, u"level").toInt();
                level.kind = m == u"list-level-style-bullet" ? QStringLiteral("bullet") : QStringLiteral("number");
                level.text = attr(xml, level.kind == u"bullet" ? u"bullet-char" : u"num-format");
                level.before = attr(xml, u"num-prefix");
                level.after = attr(xml, u"num-suffix");
                level.start = std::max(1, attr(xml, u"start-value").toInt());
                within(xml, [&] {
                    if (xml.name() == u"list-level-label-alignment") {
                        level.left = twipsOf(attr(xml, u"margin-left"));
                        const QString indent = attr(xml, u"text-indent");
                        level.indent = indent.isEmpty() ? 0 : twipsOf(indent);
                    } else if (xml.name() == u"list-level-properties" && !attr(xml, u"min-label-width").isEmpty()) {
                        const qreal space = std::max<qreal>(0, twipsOf(attr(xml, u"space-before")));
                        level.indent = -std::max<qreal>(0, twipsOf(attr(xml, u"min-label-width")));
                        level.left = space - level.indent;
                    }
                    return false;
                });
                levels.insert(at, level);
                return true;
            });
            if (!named || !automatic)
                odf.lists.insert(name, levels);
        } else if (n == u"page-layout" && named) {
            const QString name = attr(xml, u"name");
            within(xml, [&] {
                if (xml.name() != u"page-layout-properties")
                    return false;
                const qreal all = twipsOf(attr(xml, u"margin"));
                auto margin = [&](QStringView side) {
                    const qreal own = twipsOf(attr(xml, side));
                    return own >= 0 ? own : all >= 0 ? all : 1134.0;
                };
                const qreal w = twipsOf(attr(xml, u"page-width")), h = twipsOf(attr(xml, u"page-height"));
                if (w > 1000 && h > 1000) {
                    odf.layouts.insert(name, QRectF(margin(u"margin-left"), margin(u"margin-top"), margin(u"margin-right"), margin(u"margin-bottom")));
                    odf.layouts.insert(name + QStringLiteral("\nsize"), QRectF(0, 0, w, h));
                }
                return false;
            });
        } else if (n == u"master-page" && named && odf.layout.isEmpty()) {
            odf.layout = attr(xml, u"page-layout-name");
        }
    }
}

QString roman(int n)
{
    static const std::pair<int, const char *> parts[] = {{1000, "m"}, {900, "cm"}, {500, "d"}, {400, "cd"}, {100, "c"}, {90, "xc"}, {50, "l"},
                                                         {40, "xl"}, {10, "x"}, {9, "ix"}, {5, "v"}, {4, "iv"}, {1, "i"}};
    QString out;
    for (const auto &[value, letters] : parts)
        for (; n >= value && out.size() < 20; n -= value)
            out += QLatin1String(letters);
    return out;
}

// What stands before a list item: its bullet, or its number as the level
// writes numbers.
QString odfMarker(const OdfLevel &level, int n)
{
    if (level.kind != u"number") {
        // LibreOffice's symbol fonts keep their bullets where no other font has any.
        const QString text = level.kind.isEmpty() ? QString(QChar(0x2022)) : level.text;
        return !text.isEmpty() && text.at(0).category() == QChar::Other_PrivateUse ? QString(QChar(0x2022)) : text;
    }
    QString number;
    if (level.text == u"1")
        number = QString::number(n);
    else if (level.text == u"a" || level.text == u"A")
        number = QString(QChar(u'a' + (n - 1) % 26)).repeated((n - 1) / 26 + 1);
    else if (level.text == u"i" || level.text == u"I")
        number = roman(n);
    else
        return {};
    return level.before + (level.text.at(0).isUpper() ? number.toUpper() : number) + level.after;
}

void odfBlocks(QXmlStreamReader &xml, Odf &odf, int level, const QString &list, QString *marker);

void odfText(Para &para, const Run &look, const QString &text)
{
    if (text.isEmpty())
        return;
    if (!para.runs.isEmpty() && sameLook(para.runs.last(), look)) {
        para.runs.last().text += text;
        return;
    }
    Run piece = look;
    piece.text = text;
    para.runs.append(piece);
}

// A paragraph's words, from a p, an h, a span or a link, to its end.
void odfInline(QXmlStreamReader &xml, Odf &odf, Block &out, const Run &look)
{
    Para &para = out.para;
    while (!xml.atEnd() && !xml.hasError()) {
        const auto token = xml.readNext();
        if (token == QXmlStreamReader::EndElement)
            return;
        if (token == QXmlStreamReader::Characters) {
            // White space is one space, and none where a paragraph begins.
            static const QRegularExpression spaces(QStringLiteral("[ \\t\\r\\n]+"));
            QString text = xml.text().toString().replace(spaces, QStringLiteral(" "));
            const bool opens = para.runs.isEmpty() || para.runs.last().text.endsWith(QLatin1Char('\n')) || para.runs.last().text.endsWith(QLatin1Char(' '));
            if (opens && text.startsWith(QLatin1Char(' ')))
                text.remove(0, 1);
            odfText(para, look, text);
            continue;
        }
        if (token != QXmlStreamReader::StartElement)
            continue;
        const auto n = xml.name();
        if (n == u"span") {
            const OdfStyle style = odf.resolved(QStringLiteral("text"), attr(xml, u"style-name"));
            if (style.hidden) {
                xml.skipCurrentElement();
                continue;
            }
            Run inner = look;
            over(inner, style.run);
            if (style.run.pt <= 0 && style.scale > 0 && look.pt > 0)
                inner.pt = look.pt * style.scale;
            odfInline(xml, odf, out, inner);
        } else if (n == u"s") {
            odfText(para, look, QString(std::clamp(attr(xml, u"c").toInt(), 1, 200), QChar(0xa0)));
            xml.skipCurrentElement();
        } else if (n == u"tab") {
            odfText(para, look, QString(4, QChar(0xa0)));
            xml.skipCurrentElement();
        } else if (n == u"line-break") {
            odfText(para, look, QStringLiteral("\n"));
            xml.skipCurrentElement();
        } else if (n == u"soft-page-break") {
            odf.done = !odf.whole;
            xml.skipCurrentElement();
        } else if (n == u"frame") {
            // A picture, or a box of paragraphs (a caption's): each comes
            // before the paragraph it hangs on.
            out.framed = true;
            QSizeF size(twipsOf(attr(xml, u"width")), twipsOf(attr(xml, u"height")));
            within(xml, [&] {
                if (xml.name() == u"image") {
                    QString path = attr(xml, u"href");
                    if (path.startsWith(QLatin1String("./")))
                        path.remove(0, 2);
                    Block picture;
                    if (odf.pictures < (odf.whole ? 48 : 8) && !path.isEmpty())
                        picture.picture = decode(entry(odf.root, path), 1024);
                    if (!picture.picture.isNull()) {
                        ++odf.pictures;
                        if (size.width() <= 0 || size.height() <= 0)
                            size = QSizeF(picture.picture.size()) * 15;
                        picture.size = size;
                        picture.para.align = para.align;
                        odf.sink->append(picture);
                    }
                    xml.skipCurrentElement();
                    return true;
                }
                if (xml.name() == u"text-box") {
                    odfBlocks(xml, odf, 0, QString(), nullptr);
                    return true;
                }
                return false;
            });
        } else if (n == u"note" || n == u"annotation" || n == u"ruby-text" || n == u"custom-shape" || n == u"changed-region" || n == u"desc"
                   || n == u"title" || n == u"control" || n == u"g" || n == u"line" || n == u"rect") {
            xml.skipCurrentElement();
        } else {
            odfInline(xml, odf, out, look); // a link, a field: the words it holds
        }
    }
}

void odfList(QXmlStreamReader &xml, Odf &odf, int level, const QString &list)
{
    const OdfLevel style = odf.lists.value(list).value(level);
    int number = style.start;
    within(xml, [&] {
        const auto n = xml.name();
        if (n != u"list-item" && n != u"list-header")
            return false;
        const int from = attr(xml, u"start-value").toInt();
        if (from > 0)
            number = from;
        // "\n": an item with nothing before it (a level with no marker)
        const QString marker = n == u"list-item" ? odfMarker(style, number) : QString();
        QString mark = n == u"list-header" ? QString() : marker.isEmpty() ? QStringLiteral("\n") : marker;
        const bool given = !mark.isEmpty();
        odfBlocks(xml, odf, level, list, &mark);
        if (given && mark.isEmpty())
            ++number; // a paragraph took it
        return true;
    });
}

void odfTable(QXmlStreamReader &xml, Odf &odf)
{
    auto table = std::make_shared<Grid>();
    QList<Block> *outer = odf.sink;
    within(xml, [&] {
        const auto n = xml.name();
        if (n == u"table-column") {
            const qreal width = odf.styles.value(QStringLiteral("table-column:") + attr(xml, u"style-name")).width;
            for (int i = std::clamp(attr(xml, u"number-columns-repeated").toInt(), 1, 64); i > 0 && table->widths.size() < 64; --i)
                table->widths.append(width);
        } else if (n == u"table-row") {
            table->rows.append(QList<GridCell>());
        } else if ((n == u"table-cell" || n == u"covered-table-cell") && !table->rows.isEmpty()) {
            GridCell cell;
            cell.covered = n != u"table-cell";
            cell.span = std::clamp(attr(xml, u"number-columns-spanned").toInt(), 1, 64);
            cell.rows = std::clamp(attr(xml, u"number-rows-spanned").toInt(), 1, 64);
            cell.look = odf.styles.value(QStringLiteral("table-cell:") + attr(xml, u"style-name"));
            odf.sink = &cell.paras;
            odfBlocks(xml, odf, 0, QString(), nullptr);
            odf.sink = outer;
            if (table->rows.last().size() < 64)
                table->rows.last().append(cell);
            return true;
        }
        return false;
    });
    Block out;
    out.table = table;
    outer->append(out);
}

// What holds paragraphs (the text, a section, a list item, a cell), to its
// end. marker is what the first paragraph begins with, emptied by it.
void odfBlocks(QXmlStreamReader &xml, Odf &odf, int level, const QString &list, QString *marker)
{
    within(xml, [&] {
        if (odf.done || odf.count >= most(odf.whole)) {
            xml.skipCurrentElement();
            return true;
        }
        const auto n = xml.name();
        if (n == u"p" || n == u"h") {
            const OdfStyle style = odf.resolved(QStringLiteral("paragraph"), attr(xml, u"style-name"));
            if (style.breaks == 1 && odf.count > 0)
                odf.done = !odf.whole;
            if (odf.done || style.hidden) {
                xml.skipCurrentElement();
                return true;
            }
            Block out;
            out.base = style.run;
            if (out.base.pt <= 0)
                out.base.pt = 12 * (style.scale > 0 ? style.scale : 1);
            out.para.align = style.align;
            out.para.before = style.before;
            out.para.after = style.after;
            out.left = std::max<qreal>(style.left, 0);
            out.leading = style.leading > 0 ? style.leading : 1;
            if (level > 0) {
                const OdfLevel at = odf.lists.value(list).value(level);
                out.left = at.left >= 0 ? at.left : 360.0 * (level + 1);
                out.markerLeft = at.left >= 0 ? std::max<qreal>(at.left + at.indent, 0) : 360.0 * level;
                if (marker && !marker->isEmpty()) {
                    out.marker = *marker == u"\n" ? QString() : *marker;
                    marker->clear();
                }
            }
            odfInline(xml, odf, out, out.base);
            ++odf.count;
            if (!out.framed || !out.para.runs.isEmpty() || !out.marker.isEmpty())
                odf.sink->append(out);
            if (style.breaks == 2)
                odf.done = !odf.whole;
            return true;
        }
        if (n == u"list") {
            const QString own = attr(xml, u"style-name");
            odfList(xml, odf, level + 1, own.isEmpty() ? list : own);
            return true;
        }
        if (n == u"table") {
            odfTable(xml, odf);
            return true;
        }
        if (n == u"soft-page-break") {
            odf.done = !odf.whole && odf.count > 0;
            return false;
        }
        if (n == u"tracked-changes" || n == u"forms" || n == u"annotation" || n == u"table-of-content-source" || n == u"index-title-template") {
            xml.skipCurrentElement();
            return true;
        }
        return false;
    });
}

Text odfText(const KArchiveDirectory *root, bool whole)
{
    const QByteArray content = entry(root, QStringLiteral("content.xml"));
    if (content.isEmpty())
        return {};
    Odf odf;
    odf.root = root;
    odf.whole = whole;
    {
        QXmlStreamReader styles(entry(root, QStringLiteral("styles.xml")));
        readOdfStyles(styles, odf, true);
    }
    QXmlStreamReader xml(content);
    readOdfStyles(xml, odf, false); // to the body
    bool text = false;
    while (!xml.atEnd() && !xml.hasError())
        if (xml.readNext() == QXmlStreamReader::StartElement) {
            text = xml.name() == u"text";
            break;
        }
    if (!text)
        return {}; // a drawing, a sheet: not ours to lay out
    odfBlocks(xml, odf, 0, QString(), nullptr); // none at all is an empty page

    // The page: the first master page's layout, else LibreOffice's Letter.
    if (!odf.layouts.contains(odf.layout))
        for (auto it = odf.layouts.cbegin(); it != odf.layouts.cend(); ++it)
            if (!it.key().contains(QLatin1Char('\n'))) {
                odf.layout = it.key();
                break;
            }
    const QRectF size = odf.layouts.value(odf.layout + QStringLiteral("\nsize"), QRectF(0, 0, 12240, 15840));
    const QRectF margins = odf.layouts.value(odf.layout, QRectF(1134, 1134, 1134, 1134));
    return {odf.paras, size.width(), size.height(), margins.x(), margins.y(), margins.width(), margins.height(), 0, true};
}

// -- Rich text (RTF, and an .rtfd's TXT.rtf with the files beside it): the
// first page as a Mac's thumbnail has it (measured, macOS 27): a page of
// the paper's shape, the text as wide as the window it was saved in, 50
// of 1024 px around it. Read as TextEdit reads it (textedit/qml/rtf.mjs),
// tables drawn as TextEdit draws them.

struct RtfFont {
    QString family;
    int hint = 0;
    bool bold = false, italic = false;
    int charset = 0;
};

// A font's name as a family and what the name says of its style: Cocoa
// writes PostScript names ("Helvetica-BoldOblique", "TimesNewRomanPSMT").
void rtfName(const QString &name, RtfFont &font)
{
    static const QRegularExpression styled(
        QStringLiteral("^((Ultra|Extra|Semi|Demi)?(Regular|Roman|Book|Medium|Light|Thin|Bold|Heavy|Black)?(Italic|Oblique|It|Obl)?(MT)?|W\\d)$"),
        QRegularExpression::CaseInsensitiveOption);
    static const QRegularExpression heavy(QStringLiteral("bold|heavy|black"), QRegularExpression::CaseInsensitiveOption);
    static const QRegularExpression slanted(QStringLiteral("italic|oblique|it$|obl$|itmt$"), QRegularExpression::CaseInsensitiveOption);
    static const QRegularExpression ending(QStringLiteral("(PSMT|PS|MT)$"));
    static const QRegularExpression joined(QStringLiteral("([a-z])([A-Z])"));
    QString family = name.trimmed();
    const qsizetype dash = family.lastIndexOf(QLatin1Char('-'));
    if (dash > 0 && !family.contains(QLatin1Char(' '))) {
        const QString style = family.mid(dash + 1);
        if (styled.match(style).hasMatch()) {
            family.truncate(dash);
            font.bold = style.contains(heavy);
            font.italic = style.contains(slanted);
        }
    }
    if (!family.contains(QLatin1Char(' '))) {
        QString bare = family;
        bare.remove(ending);
        if (!bare.isEmpty())
            family = bare;
        family.replace(joined, QStringLiteral("\\1 \\2")); // HelveticaNeue is Helvetica Neue
    }
    font.family = family;
}

struct RtfChar {
    int f = -1;
    qreal pt = 12;
    bool b = false, i = false, ul = false, strike = false, hidden = false;
    int cf = 0, cb = 0, script = 0;
};

struct RtfPara {
    int align = Qt::AlignLeft;
    qreal li = 0, fi = 0, sb = 0, sa = 0, sl = 0, tabEvery = 0;
    int slmult = 0;
    QList<qreal> tabs;
    bool intbl = false, breaks = false;
};

// A cell as its row sets it out.
struct RtfCell {
    CellLook look;
    qreal w = 0, x = 0;
    int fts = 0;
    bool mgf = false, mrg = false, vmgf = false, vmrg = false;
};

enum class RtfDest { Text, Skip, Fonts, Colors, Expanded, Marker, Graphic, Instruction };

struct RtfState {
    RtfDest dest = RtfDest::Text;
    RtfChar ch;
    RtfPara para;
    int uc = 1;
    bool field = false, link = false;
};

struct Rtf {
    QString folder; // an .rtfd's, where its files are
    bool whole = false; // all of it is wanted, not the first page
    QList<Block> blocks;
    double paperW = 12240, paperH = 15840, view = 0;

    void read(const QByteArray &source)
    {
        const char *d = source.constData();
        const qsizetype n = source.size();
        auto letter = [](char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); };
        qsizetype i = 0;
        while (i < n && !finished && !done) {
            const uchar ch = uchar(d[i]);
            if (ch == '{') {
                flush();
                skip = 0;
                if (stack.size() > 400)
                    break;
                stack.push_back(state);
                first = true;
                starred = false;
                ++i;
            } else if (ch == '}') {
                flush();
                skip = 0;
                first = false;
                if (graphicOpen && state.dest == RtfDest::Graphic)
                    endGraphic();
                // The outermost brace ends the document.
                if (stack.size() <= 1)
                    finish();
                if (!stack.empty()) {
                    state = stack.back();
                    stack.pop_back();
                }
                ++i;
            } else if (ch == '\\') {
                const char next = i + 1 < n ? d[i + 1] : '\0';
                if (letter(next)) {
                    qsizetype j = i + 1;
                    while (j < n && letter(d[j]))
                        ++j;
                    const QLatin1StringView name(d + i + 1, j - i - 1);
                    qsizetype k = j;
                    if (k < n && d[k] == '-')
                        ++k;
                    while (k < n && d[k] >= '0' && d[k] <= '9' && k - j < 12)
                        ++k;
                    const bool given = k > j && !(k == j + 1 && d[j] == '-');
                    const int value = given ? QByteArray::fromRawData(d + j, k - j).toInt() : 0;
                    i = given ? k : j;
                    if (i < n && d[i] == ' ')
                        ++i;
                    flush();
                    skip = 0;
                    if (name == "bin"_L1 && value > 0) { // bytes as they are, braces and all
                        i += value;
                        continue;
                    }
                    word(name, value, given);
                } else if (next == '\'') {
                    bool ok = false;
                    const int value = i + 3 < n ? QByteArray::fromRawData(d + i + 2, 2).toInt(&ok, 16) : 0;
                    i += 4;
                    first = false;
                    if (skip > 0)
                        --skip;
                    else if (ok && state.dest != RtfDest::Skip)
                        byte(value);
                } else {
                    i += 2;
                    if (next == '*') {
                        starred = true;
                        continue;
                    }
                    first = false;
                    flush();
                    if (next == '\n' || next == '\r') {
                        if (state.dest == RtfDest::Text)
                            endParagraph();
                    } else if (next == '~') {
                        put(QString(QChar(0xa0)));
                    } else if (next == '_') {
                        put(QString(QChar(0x2011)));
                    } else if (next == '\\' || next == '{' || next == '}') {
                        put(QString(QLatin1Char(next)));
                    }
                }
            } else if (ch == '\n' || ch == '\r') {
                ++i;
            } else if (state.dest == RtfDest::Skip) {
                // (A picture's bytes as letters, megabytes of them.)
                while (i < n && d[i] != '{' && d[i] != '}' && d[i] != '\\')
                    ++i;
                first = false;
            } else {
                first = false;
                if (skip > 0) {
                    --skip;
                    ++i;
                } else if (ch >= 0x80) {
                    byte(ch);
                    ++i;
                } else {
                    qsizetype j = i + 1;
                    while (j < n && uchar(d[j]) >= 0x20 && uchar(d[j]) < 0x80 && d[j] != '{' && d[j] != '}' && d[j] != '\\')
                        ++j;
                    flush();
                    put(QString::fromLatin1(d + i, j - i));
                    i = j;
                }
            }
        }
        finish();
    }

private:
    QHash<int, RtfFont> fonts;
    QList<QColor> colors;
    int codepage = 1252, defaultFont = -1;
    bool cocoa = false;
    qreal tabEvery = 720;
    RtfState state;
    std::vector<RtfState> stack;
    QList<Run> runs;
    QByteArray bytes;
    int bytesPage = 0, skip = 0;
    bool first = false, starred = false, finished = false, done = false; // done: the first page's end was met
    int count = 0, pictures = 0;
    // The tables as they are read.
    int fontIndex = 0;
    RtfFont font;
    QString fontName;
    int red = 0, green = 0, blue = 0;
    bool anyColor = false;
    int expandedIndex = 0;
    bool expandedAny = false;
    // What stands before a list's paragraph, as the file spells it out.
    QString marker;
    bool marked = false;
    QString instruction; // a field's
    // A file beside the text, as it is read, and whether one has just
    // ended: Cocoa writes a mark (byte 0xac) after it, which is no text.
    QString graphicName;
    bool graphicOpen = false, graphicNamed = false, graphicEnded = false;
    // A table as it is read: a row's cells as they are set out before or
    // after its text (\trowd … \cellx), the cell being set out and which
    // of its sides; the paragraphs of the cell being read, the cells of
    // the row, the rows so far.
    struct Row {
        QList<RtfCell> defs;
        qreal left = 0;
        QList<QList<Block>> cells;
    };
    QList<RtfCell> rowDefs;
    qreal rowLeft = 0;
    RtfCell cellDef;
    int edge = -1;
    QList<Block> cellParas;
    QList<QList<Block>> rowCells;
    QList<Row> tableRows;

    bool inTable() const { return !tableRows.isEmpty() || !rowCells.isEmpty() || !cellParas.isEmpty(); }

    // The code page a byte is in: its font's, else the document's; -2 for
    // a font of symbols.
    int page() const
    {
        if (state.dest != RtfDest::Text && state.dest != RtfDest::Marker)
            return codepage;
        static const QHash<int, int> charsets = {{2, -2},     {77, 10000}, {128, 932},  {129, 949},  {130, 1361}, {134, 936},
                                                 {136, 950},  {161, 1253}, {162, 1254}, {163, 1258}, {177, 1255}, {178, 1256},
                                                 {186, 1257}, {204, 1251}, {222, 874},  {238, 1250}};
        return charsets.value(fonts.value(state.ch.f >= 0 ? state.ch.f : defaultFont).charset, codepage);
    }

    static QString decoded(const QByteArray &bytes, int from)
    {
        // Bytes 0x80 to 0x9f of Windows-1252; the rest are Latin-1.
        static const char16_t cp1252[] = {0x20ac, 0x81,   0x201a, 0x192,  0x201e, 0x2026, 0x2020, 0x2021, 0x2c6,  0x2030, 0x160,
                                          0x2039, 0x152,  0x8d,   0x17d,  0x8f,   0x90,   0x2018, 0x2019, 0x201c, 0x201d, 0x2022,
                                          0x2013, 0x2014, 0x2dc,  0x2122, 0x161,  0x203a, 0x153,  0x9d,   0x17e,  0x178};
        QString text;
        if (from == 1252 || from == -2) {
            for (const char c : bytes) {
                const uchar b = uchar(c);
                // (Symbol's and Wingdings' usual list marks.)
                const char16_t mark = from != -2 ? 0 : b == 0xb7 ? 0x2022 : b == 0xa7 ? 0x25aa : b == 0x6c ? 0x25cf : b == 0x6e ? 0x25a0
                    : b == 0x76 ? 0x2756 : b == 0xd8 ? 0x27a2 : b == 0xfc ? 0x2713 : 0;
                text += QChar(mark ? mark : b >= 0x80 && b <= 0x9f ? cp1252[b - 0x80] : char16_t(b));
            }
            return text;
        }
        const QByteArray name = from == 10000 ? QByteArray("macintosh") : from == 932 ? QByteArray("Shift_JIS") : from == 936 ? QByteArray("GBK")
            : from == 949 ? QByteArray("windows-949") : from == 950 ? QByteArray("Big5") : from == 65001 ? QByteArray("UTF-8")
            : from == 437 || from == 850 ? "IBM" + QByteArray::number(from) : "windows-" + QByteArray::number(from);
        QStringDecoder decoder(name.constData());
        return decoder.isValid() ? QString(decoder(bytes)) : QString::fromLatin1(bytes);
    }

    void flush()
    {
        if (bytes.isEmpty())
            return;
        const QString text = decoded(bytes, bytesPage);
        bytes.clear();
        put(text);
    }

    void byte(int value)
    {
        if (graphicEnded && value == 0xac && state.dest == RtfDest::Text) {
            graphicEnded = false;
            return;
        }
        const int from = page();
        if (!bytes.isEmpty() && from != bytesPage)
            flush();
        bytesPage = from;
        bytes.append(char(value));
    }

    // The look of what is being read.
    Run look() const
    {
        const RtfChar &c = state.ch;
        const RtfFont face = fonts.value(c.f >= 0 ? c.f : defaultFont);
        Run run;
        run.family = face.family;
        run.hint = face.hint;
        run.pt = c.pt > 0 ? c.pt : 12;
        run.bold = c.b || face.bold ? 1 : 0;
        run.italic = c.i || face.italic ? 1 : 0;
        run.underline = c.ul || state.link ? 1 : 0;
        run.strike = c.strike ? 1 : 0;
        // (Cocoa writes raised letters' own smaller size, Word leaves that to the reader.)
        run.script = c.script;
        if (c.script != 0 && cocoa)
            run.pt *= 1.5;
        // (A link in the color and underline TextEdit gives one.)
        run.color = state.link ? QColor(0, 104, 218) : colors.value(c.cf);
        run.back = c.cb > 0 ? colors.value(c.cb) : QColor();
        return run;
    }

    void put(const QString &text)
    {
        switch (state.dest) {
        case RtfDest::Text: {
            graphicEnded = false;
            if (state.ch.hidden || done)
                break;
            Run now = look();
            if (!runs.isEmpty() && sameLook(runs.last(), now)) {
                runs.last().text += text;
            } else {
                now.text = text;
                runs.append(now);
            }
            break;
        }
        case RtfDest::Fonts:
            for (const QChar ch : text) {
                if (ch == QLatin1Char(';')) {
                    rtfName(fontName, font);
                    fonts.insert(fontIndex, font);
                    if (defaultFont < 0)
                        defaultFont = fontIndex;
                    font = RtfFont();
                    fontName.clear();
                } else {
                    fontName += ch;
                }
            }
            break;
        case RtfDest::Colors:
            for (const QChar ch : text)
                if (ch == QLatin1Char(';')) {
                    colors.append(anyColor ? QColor(std::clamp(red, 0, 255), std::clamp(green, 0, 255), std::clamp(blue, 0, 255)) : QColor());
                    red = green = blue = 0;
                    anyColor = false;
                }
            break;
        case RtfDest::Expanded:
            // Cocoa's own table beside the plain one: an entry left empty
            // there is no color at all (its \cb1 after a highlight).
            for (const QChar ch : text)
                if (ch == QLatin1Char(';')) {
                    if (!expandedAny && expandedIndex < colors.size())
                        colors[expandedIndex] = QColor();
                    ++expandedIndex;
                    expandedAny = false;
                }
            break;
        case RtfDest::Marker:
            marker += text;
            break;
        case RtfDest::Graphic:
            if (!graphicNamed) // the file's name, up to the first word after it
                graphicName += text;
            break;
        case RtfDest::Instruction:
            instruction += text;
            break;
        case RtfDest::Skip:
            break;
        }
    }

    void endGraphic()
    {
        graphicOpen = false;
        const QString name = graphicName.trimmed();
        if (name.isEmpty() || name.contains(QLatin1Char('/')) || name.contains(QLatin1Char('\\'))
            || name == QLatin1String(".") || name == QLatin1String("..") || done)
            return;
        Run made = look();
        made.script = 0;
        made.size = QSizeF(640, 640); // any other file: its sheet, as big as a Mac's icon of it
        if (!folder.isEmpty() && pictures < (whole ? 48 : 8)) {
            constexpr qint64 maxGraphicBytes = 48ll << 20;
            const QString graphicPath = folder + QLatin1Char('/') + name;
            const QFileInfo gfi(graphicPath);
            QFile file(graphicPath);
            QByteArray data;
            if (gfi.isFile() && !gfi.isSymLink() && gfi.size() <= maxGraphicBytes && file.open(QIODevice::ReadOnly)) {
                data = file.read(maxGraphicBytes + 1);
                if (data.size() > maxGraphicBytes)
                    data.clear();
            }
            QBuffer buffer;
            buffer.setData(data);
            buffer.open(QIODevice::ReadOnly);
            const QSize whole = QImageReader(&buffer).size();
            made.picture = decode(data, 1024);
            if (!made.picture.isNull()) {
                // Its size goes by the file, as in TextEdit: a point to a
                // pixel, unless it says how many pixels there are to the inch.
                ++pictures;
                static const int unsaid = QImage(1, 1, QImage::Format_RGB32).dotsPerMeterX();
                const qreal perInch = made.picture.dotsPerMeterX() * 0.0254;
                const qreal longest = std::max({whole.width(), whole.height(), made.picture.width(), made.picture.height()});
                qreal points = longest / std::max(made.picture.width(), made.picture.height());
                if (made.picture.dotsPerMeterX() > 0 && made.picture.dotsPerMeterX() != unsaid && (perInch < 71 || perInch > 73))
                    points *= 72 / perInch;
                made.size = QSizeF(made.picture.size()) * points * 20;
            }
        }
        runs.append(made);
        graphicEnded = true;
    }

    void endRow()
    {
        if (rowCells.isEmpty())
            return;
        tableRows.append({rowDefs, rowLeft, rowCells});
        rowCells.clear();
    }

    // The rows read so far are a table. A cell merged into the one before
    // it (\clmrg) or above it (\clvmrg) is that one grown.
    void endTable()
    {
        if (!rowCells.isEmpty())
            endRow();
        const QList<Row> rows = tableRows;
        const QList<Block> stray = cellParas;
        tableRows.clear();
        cellParas.clear();
        if (!rows.isEmpty()) {
            auto grid = std::make_shared<Grid>();
            const Row *widest = &rows.first();
            for (const Row &row : rows) {
                if (row.cells.size() > widest->cells.size())
                    widest = &row;
                QList<GridCell> cells;
                qsizetype last = -1; // the cell the next merged ones are part of
                for (qsizetype c = 0; c < row.cells.size() && c < 64; ++c) {
                    const RtfCell def = row.defs.value(c);
                    GridCell cell;
                    cell.look = def.look;
                    cell.look.pad = 100; // Cocoa's 5 points beside the words
                    cell.look.padY = 20;
                    cell.joins = def.vmgf ? 1 : def.vmrg ? 2 : 0;
                    if (def.mrg && last >= 0) {
                        cell.covered = true;
                        ++cells[last].span;
                        for (const Block &para : row.cells.at(c))
                            if (!para.para.runs.isEmpty())
                                cells[last].paras.append(para);
                    } else {
                        cell.paras = row.cells.at(c);
                        last = def.mgf ? c : -1;
                    }
                    cells.append(cell);
                    // Its width: Cocoa says its text's, or leaves it to be
                    // shared out; anyone else's cells end where \cellx says.
                    while (grid->widths.size() <= c)
                        grid->widths.append(-1);
                    if (cocoa && def.fts == 3 && def.w > 0 && !def.mgf && !def.mrg)
                        grid->widths[c] = def.w + 200;
                }
                grid->rows.append(cells);
            }
            if (!cocoa) {
                qreal from = widest->left;
                for (qsizetype c = 0; c < widest->defs.size() && c < grid->widths.size(); ++c) {
                    const qreal x = widest->defs.at(c).x;
                    grid->widths[c] = x > from ? x - from : -1;
                    from = std::max(from, x);
                }
            }
            joinDown(*grid);
            Block out;
            out.table = grid;
            blocks.append(out);
        }
        // (Text said to be in a table that no cell ended.)
        for (const Block &para : stray)
            if (!para.para.runs.isEmpty())
                blocks.append(para);
    }

    void endParagraph()
    {
        flush();
        const RtfPara &p = state.para;
        if (p.breaks && count > 0 && !p.intbl && !runs.isEmpty())
            done = !whole; // it begins the next page
        if (done) {
            runs.clear();
            marker.clear();
            marked = false;
            return;
        }
        Block out;
        out.base = look();
        out.base.underline = state.ch.ul ? 1 : 0;
        out.base.color = colors.value(state.ch.cf);
        out.base.back = QColor();
        out.para.runs = runs;
        runs.clear();
        out.para.align = p.align;
        out.para.before = p.sb;
        out.para.after = p.sa;
        out.para.tabEvery = p.tabEvery > 0 ? p.tabEvery : tabEvery;
        out.leading = p.slmult == 1 && p.sl != 0 ? std::clamp(std::abs(p.sl) / 240, 0.5, 4.0) : 1;
        out.left = std::max<qreal>(p.li, 0);
        if (marked) {
            // A list's paragraph: its mark where the first line begins (after
            // the first tab stop when the mark begins with a tab, as Cocoa
            // writes it), its words at the paragraph's left.
            const qreal hang = std::max<qreal>(p.li + p.fi, 0);
            const bool tabbed = marker.startsWith(QLatin1Char('\t')) && !p.tabs.isEmpty() && p.tabs.first() > hang && p.tabs.first() < p.li;
            out.marker = marker.remove(QLatin1Char('\t')).trimmed();
            out.markerLeft = tabbed ? p.tabs.first() : hang;
            if (out.marker.isEmpty())
                out.para.first = p.fi;
        } else {
            out.para.first = p.fi;
        }
        for (const qreal stop : p.tabs)
            if (stop > out.left)
                out.para.tabs.append(stop - out.left);
        marker.clear();
        marked = false;
        if (++count >= most(whole))
            done = true;
        if (p.intbl) {
            cellParas.append(out);
            return;
        }
        endTable();
        blocks.append(out);
    }

    // A word that sets out a row's cells; false for any other.
    bool tableWord(QLatin1StringView name, int value)
    {
        RtfCell &def = cellDef;
        if (name == "trowd"_L1) {
            rowDefs.clear();
            rowLeft = 0;
            cellDef = RtfCell();
            edge = -1;
        } else if (name == "trleft"_L1) {
            rowLeft = value;
        } else if (name == "clvertalt"_L1 || name == "clvertalbase"_L1) {
            def.look.upright = 0;
        } else if (name == "clvertalc"_L1) {
            def.look.upright = 1;
        } else if (name == "clvertalb"_L1) {
            def.look.upright = 2;
        } else if (name == "clcbpat"_L1) {
            def.look.fill = colors.value(value);
        } else if (name == "clshdrawnil"_L1) {
            def.look.fill = QColor();
        } else if (name == "clwWidth"_L1) {
            def.w = value;
        } else if (name == "clftsWidth"_L1) {
            def.fts = value;
        } else if (name == "clmgf"_L1) {
            def.mgf = true;
        } else if (name == "clmrg"_L1) {
            def.mrg = true;
        } else if (name == "clvmgf"_L1) {
            def.vmgf = true;
        } else if (name == "clvmrg"_L1) {
            def.vmrg = true;
        } else if (name == "clbrdrt"_L1 || name == "clbrdrl"_L1 || name == "clbrdrb"_L1 || name == "clbrdrr"_L1) {
            edge = name == "clbrdrt"_L1 ? 0 : name == "clbrdrl"_L1 ? 1 : name == "clbrdrb"_L1 ? 2 : 3;
            def.look.edges &= ~(1 << edge);
            def.look.lines[edge] = QColor(Qt::black);
        } else if (name.startsWith("trbrdr"_L1) || name == "brdrt"_L1 || name == "brdrl"_L1 || name == "brdrb"_L1 || name == "brdrr"_L1
                   || name == "brdrbtw"_L1 || name == "box"_L1) {
            edge = -1; // a row's own sides, a paragraph's: not a cell's
        } else if (name == "brdrw"_L1) {
            if (edge >= 0 && value > 0)
                def.look.edges |= 1 << edge;
        } else if (name == "brdrcf"_L1) {
            if (edge >= 0 && colors.value(value).isValid())
                def.look.lines[edge] = colors.value(value);
        } else if (name == "brdrnil"_L1 || name == "brdrnone"_L1) {
            if (edge >= 0)
                def.look.edges &= ~(1 << edge);
        } else if (name == "cellx"_L1) {
            def.x = value;
            if (rowDefs.size() < 64)
                rowDefs.append(def);
            cellDef = RtfCell();
            edge = -1;
        } else {
            return false;
        }
        return true;
    }

    void word(QLatin1StringView name, int value, bool given)
    {
        // Groups whose contents are not the document's text.
        static const QSet<QLatin1StringView> skipped = {
            "stylesheet"_L1, "info"_L1,      "pict"_L1,      "object"_L1,    "header"_L1,    "headerl"_L1,    "headerr"_L1,   "headerf"_L1,
            "footer"_L1,     "footerl"_L1,   "footerr"_L1,   "footerf"_L1,   "footnote"_L1,  "annotation"_L1, "datafield"_L1, "themedata"_L1,
            "colorschememapping"_L1, "latentstyles"_L1, "datastore"_L1, "generator"_L1, "xmlnstbl"_L1, "listtable"_L1, "listoverridetable"_L1,
            "nonshppict"_L1, "filetbl"_L1,   "revtbl"_L1,    "rsidtbl"_L1,   "mmathPr"_L1,   "bkmkstart"_L1,  "bkmkend"_L1,   "template"_L1,
            "operator"_L1,   "author"_L1,    "title"_L1,     "subject"_L1,   "keywords"_L1,  "comment"_L1,    "doccomm"_L1,   "company"_L1,
            "listpicture"_L1, "pgdsctbl"_L1, "pntxta"_L1,    "pntxtb"_L1,    "atnid"_L1,     "atnauthor"_L1,  "ftnsep"_L1,    "ftnsepc"_L1,
            "aftnsep"_L1,    "aftnsepc"_L1,  "wgrffmtfilter"_L1, "shppict"_L1, "shp"_L1,     "falt"_L1,       "panose"_L1};
        const RtfDest dest = state.dest;
        if (first) {
            // The first word after a brace says what the group is.
            first = false;
            const bool star = starred;
            starred = false;
            if (dest == RtfDest::Skip)
                return;
            if (name == "fonttbl"_L1) {
                state.dest = RtfDest::Fonts;
                return;
            }
            if (name == "colortbl"_L1) {
                state.dest = RtfDest::Colors;
                return;
            }
            if (name == "expandedcolortbl"_L1) {
                state.dest = RtfDest::Expanded;
                return;
            }
            if ((name == "listtext"_L1 || name == "pntext"_L1) && dest == RtfDest::Text) {
                state.dest = RtfDest::Marker;
                marker.clear();
                marked = true;
                return;
            }
            // A field: what it is (HYPERLINK "address", for a link), then
            // its result, the text.
            if (name == "field"_L1 && dest == RtfDest::Text) {
                state.field = true;
                instruction.clear();
                return;
            }
            if (name == "fldinst"_L1 && dest == RtfDest::Text && state.field) {
                state.dest = RtfDest::Instruction;
                return;
            }
            if (name == "fldrslt"_L1 && dest == RtfDest::Text && state.field) {
                static const QRegularExpression link(QStringLiteral("^\\s*HYPERLINK\\s+(\"[^\"]+\"|[^\\s\"\\\\])"), QRegularExpression::CaseInsensitiveOption);
                state.link = link.match(instruction).hasMatch();
                return;
            }
            if (name == "NeXTGraphic"_L1 && dest == RtfDest::Text) {
                state.dest = RtfDest::Graphic;
                graphicOpen = true;
                graphicNamed = false;
                graphicName.clear();
                return;
            }
            if (skipped.contains(name) || star) {
                state.dest = RtfDest::Skip;
                return;
            }
        }
        const bool on = !given || value != 0;
        const QChar unit(char16_t(value < 0 ? value + 65536 : value));
        switch (dest) {
        case RtfDest::Skip:
            return;
        case RtfDest::Instruction:
            if (name == "u"_L1) {
                instruction += unit;
                skip = state.uc;
            }
            return;
        case RtfDest::Graphic:
            // (A name's letters past ASCII come as \u words.)
            if (name == "u"_L1 && !graphicNamed) {
                graphicName += unit;
                skip = state.uc;
            } else {
                graphicNamed = true;
            }
            return;
        case RtfDest::Fonts:
            if (name == "f"_L1)
                fontIndex = value;
            else if (name == "fcharset"_L1)
                font.charset = value;
            else if (name == "froman"_L1)
                font.hint = 2;
            else if (name == "fmodern"_L1)
                font.hint = 3;
            else if (name == "fswiss"_L1)
                font.hint = 1;
            else if (name == "u"_L1) {
                fontName += unit;
                skip = state.uc;
            }
            return;
        case RtfDest::Colors:
            if (name == "red"_L1 || name == "green"_L1 || name == "blue"_L1) {
                (name == "red"_L1 ? red : name == "green"_L1 ? green : blue) = value;
                anyColor = true;
            }
            return;
        case RtfDest::Expanded:
            expandedAny = true;
            return;
        case RtfDest::Text:
        case RtfDest::Marker:
            break;
        }

        RtfChar &c = state.ch;
        RtfPara &p = state.para;
        const bool text = dest == RtfDest::Text;
        if (text && tableWord(name, value))
            return;
        static const QHash<QLatin1StringView, char16_t> symbols = {
            {"tab"_L1, u'\t'},        {"line"_L1, 0x2028},      {"emdash"_L1, 0x2014},    {"endash"_L1, 0x2013},    {"emspace"_L1, 0x2003},
            {"enspace"_L1, 0x2002},   {"qmspace"_L1, 0x2005},   {"bullet"_L1, 0x2022},    {"lquote"_L1, 0x2018},    {"rquote"_L1, 0x2019},
            {"ldblquote"_L1, 0x201c}, {"rdblquote"_L1, 0x201d}, {"nestcell"_L1, u'\t'}};
        if (name == "u"_L1) {
            put(QString(unit));
            skip = state.uc;
        } else if (const char16_t symbol = symbols.value(name)) {
            put(QString(QChar(symbol)));
        } else if (name == "f"_L1) {
            c.f = value;
        } else if (name == "fs"_L1) {
            c.pt = value / 2.0;
        } else if (name == "fsmilli"_L1) {
            if (value > 0)
                c.pt = value / 1000.0;
        } else if (name == "b"_L1) {
            c.b = on;
        } else if (name == "i"_L1) {
            c.i = on;
        } else if (name == "ulnone"_L1) {
            c.ul = false;
        } else if (name == "ul"_L1 || name == "uld"_L1 || name == "uldb"_L1 || name == "ulw"_L1 || name == "ulth"_L1 || name == "uldash"_L1
                   || name == "ulwave"_L1) {
            c.ul = on;
        } else if (name == "strike"_L1 || name == "striked"_L1) {
            c.strike = on;
        } else if (name == "v"_L1) {
            c.hidden = on;
        } else if (name == "super"_L1 || name == "up"_L1) {
            c.script = on ? 1 : 0;
        } else if (name == "sub"_L1 || name == "dn"_L1) {
            c.script = on ? -1 : 0;
        } else if (name == "nosupersub"_L1) {
            c.script = 0;
        } else if (name == "cf"_L1) {
            c.cf = value;
        } else if (name == "cb"_L1 || name == "highlight"_L1 || name == "chcbpat"_L1) {
            c.cb = value;
        } else if (name == "plain"_L1) {
            const int f = c.f;
            c = RtfChar();
            c.f = f;
        } else if (name == "uc"_L1) {
            state.uc = std::clamp(value, 0, 8);
        } else if (!text) {
            // (a list's mark takes no more than its letters and their look)
        } else if (name == "par"_L1 || name == "sect"_L1 || name == "nestrow"_L1) {
            endParagraph();
        } else if (name == "page"_L1) {
            endParagraph();
            done = done || (count > 0 && !whole);
        } else if (name == "cell"_L1) {
            // A cell ends, with its last paragraph.
            if (!p.intbl && !inTable()) {
                put(QStringLiteral("\t"));
            } else {
                p.intbl = true;
                endParagraph();
                rowCells.append(cellParas);
                cellParas.clear();
            }
        } else if (name == "row"_L1) {
            if (!runs.isEmpty())
                endParagraph();
            endRow();
        } else if (name == "intbl"_L1) {
            p.intbl = true;
        } else if (name == "pard"_L1) {
            p = RtfPara();
        } else if (name == "pagebb"_L1) {
            p.breaks = on;
        } else if (name == "ql"_L1) {
            p.align = Qt::AlignLeft;
        } else if (name == "qc"_L1) {
            p.align = Qt::AlignHCenter;
        } else if (name == "qr"_L1) {
            p.align = Qt::AlignRight;
        } else if (name == "qj"_L1 || name == "qd"_L1) {
            p.align = Qt::AlignJustify;
        } else if (name == "li"_L1) {
            p.li = value;
        } else if (name == "fi"_L1) {
            p.fi = value;
        } else if (name == "sb"_L1) {
            p.sb = value;
        } else if (name == "sa"_L1) {
            p.sa = value;
        } else if (name == "sl"_L1) {
            p.sl = value;
        } else if (name == "slmult"_L1) {
            p.slmult = value;
        } else if (name == "tx"_L1) {
            if (p.tabs.size() < 64)
                p.tabs.append(value);
        } else if (name == "pardeftab"_L1) {
            p.tabEvery = value;
        } else if (name == "deftab"_L1) {
            if (value > 0)
                tabEvery = value;
        } else if (name == "cocoartf"_L1) {
            cocoa = true;
        } else if (name == "ansicpg"_L1) {
            codepage = value;
        } else if (name == "mac"_L1) {
            codepage = 10000;
        } else if (name == "pc"_L1) {
            codepage = 437;
        } else if (name == "pca"_L1) {
            codepage = 850;
        } else if (name == "deff"_L1) {
            defaultFont = value;
        } else if (name == "paperw"_L1) {
            if (value >= 1000)
                paperW = value;
        } else if (name == "paperh"_L1) {
            if (value >= 1000)
                paperH = value;
        } else if (name == "vieww"_L1) {
            if (value >= 1000)
                view = value;
        }
    }

    // What is left when the text ends is the last paragraph.
    void finish()
    {
        if (finished)
            return;
        finished = true;
        flush();
        if (!runs.isEmpty())
            endParagraph();
        endTable();
    }
};

Text richText(const QByteArray &source, const QString &folder, bool whole)
{
    if (!source.startsWith("{\\rtf"))
        return {};
    Rtf rtf;
    rtf.folder = folder;
    rtf.whole = whole;
    rtf.read(source);
    return {rtf.blocks, rtf.paperW, rtf.paperH, 0, 0, 0, 0, rtf.view, true};
}

QImage rich(const QByteArray &source, const QString &folder, int box)
{
    const Text rtf = richText(source, folder, false);
    if (!rtf.read)
        return {};
    return paper(rtf.pageW, rtf.pageH, box, [&](QPainter &painter, int width, int height) {
        // The window it was saved in (780 points wide where none is said)
        // across the page, never more than twice its size; the 5 points
        // Cocoa leaves beside every line are inside the 50.
        const qreal unit = height / 1024.0, margin = 50 * unit;
        const qreal s = std::min(width / ((rtf.view > 0 ? rtf.view / 20 : 780) + 10), 2 * unit); // px a point
        const qreal x = margin + 5 * s;
        painter.setClipRect(QRectF(0, 0, width, height - margin / 2));
        drawBlocks(&painter, rtf.blocks, x, margin, width - 2 * x, s / 20, height - margin);
    });
}

// -- Excel: the first sheet's top-left cells on a page, as it would print.

QImage excel(const KArchiveDirectory *root, const QString &main, int box)
{
    const Rels workbookRels = relsOf(root, main);
    QString sheetPath;
    {
        QXmlStreamReader xml(entry(root, main));
        while (!xml.atEnd() && !xml.hasError() && sheetPath.isEmpty())
            if (xml.readNext() == QXmlStreamReader::StartElement && xml.name() == u"sheet")
                sheetPath = workbookRels.byId.value(nsAttr(xml, u"id"));
    }
    const QByteArray sheet = entry(root, sheetPath);
    if (sheet.isEmpty())
        return {};

    QStringList strings;
    {
        QXmlStreamReader xml(entry(root, workbookRels.byType.value(QStringLiteral("sharedStrings"))));
        while (!xml.atEnd() && !xml.hasError() && strings.size() < 100000) {
            if (xml.readNext() != QXmlStreamReader::StartElement || xml.name() != u"si")
                continue;
            QString text;
            within(xml, [&] {
                if (xml.name() == u"t") {
                    text += xml.readElementText();
                    return true;
                }
                if (xml.name() == u"rPh") { // phonetic runs
                    xml.skipCurrentElement();
                    return true;
                }
                return false;
            });
            strings.append(text);
        }
    }

    // The bold and the color of each cell format's font.
    QList<Run> fonts, formats;
    {
        QXmlStreamReader xml(entry(root, workbookRels.byType.value(QStringLiteral("styles"))));
        while (!xml.atEnd() && !xml.hasError()) {
            if (xml.readNext() != QXmlStreamReader::StartElement)
                continue;
            if (xml.name() == u"fonts") {
                within(xml, [&] {
                    if (xml.name() != u"font")
                        return false;
                    Run font;
                    font.bold = 0;
                    within(xml, [&] {
                        if (xml.name() == u"b")
                            font.bold = boolOf(xml);
                        else if (xml.name() == u"sz")
                            font.pt = number(attr(xml, u"val"), -1);
                        else if (xml.name() == u"color" && !attr(xml, u"rgb").isEmpty())
                            font.color = hex(attr(xml, u"rgb"));
                        return false;
                    });
                    fonts.append(font);
                    return true;
                });
            } else if (xml.name() == u"cellXfs") {
                within(xml, [&] {
                    if (xml.name() == u"xf")
                        formats.append(fonts.value(attr(xml, u"fontId").toInt()));
                    return false;
                });
            }
        }
    }

    // The cells, by row and column, with the columns' widths (characters)
    // and the rows' heights (points).
    struct Cell {
        int row, column;
        QString text;
        bool numeric;
        Run font;
    };
    QList<Cell> cells;
    QHash<int, double> widths, heights;
    double defaultWidth = 8.43, defaultHeight = 15;
    auto columnOf = [](QStringView ref) {
        int column = 0;
        for (QChar c : ref) {
            if (!c.isLetter())
                break;
            column = column * 26 + (c.toUpper().unicode() - 'A' + 1);
        }
        return column - 1;
    };
    {
        QXmlStreamReader xml(sheet);
        int row = 0;
        while (!xml.atEnd() && !xml.hasError() && row < 80 && cells.size() < 2000) {
            if (xml.readNext() != QXmlStreamReader::StartElement)
                continue;
            const auto n = xml.name();
            if (n == u"sheetFormatPr") {
                defaultHeight = number(attr(xml, u"defaultRowHeight"), 15);
                defaultWidth = number(attr(xml, u"defaultColWidth"), number(attr(xml, u"baseColWidth"), 8) + 0.43);
            } else if (n == u"col") {
                for (int c = attr(xml, u"min").toInt(); c <= std::min(attr(xml, u"max").toInt(), 64); ++c)
                    widths.insert(c - 1, number(attr(xml, u"width"), defaultWidth));
            } else if (n == u"row") {
                row = attr(xml, u"r").toInt();
                if (!attr(xml, u"ht").isEmpty())
                    heights.insert(row - 1, number(attr(xml, u"ht"), defaultHeight));
            } else if (n == u"c") {
                Cell cell{row - 1, columnOf(attr(xml, u"r")), {}, false, formats.value(attr(xml, u"s").toInt())};
                const QString type = attr(xml, u"t");
                within(xml, [&] {
                    if (xml.name() == u"v" || xml.name() == u"t") {
                        cell.text += xml.readElementText();
                        return true;
                    }
                    return false;
                });
                if (type == u"s")
                    cell.text = strings.value(cell.text.toInt());
                else if (type == u"b")
                    cell.text = cell.text == u"1" ? QStringLiteral("TRUE") : QStringLiteral("FALSE");
                else if (type.isEmpty() || type == u"n") {
                    bool ok = false;
                    const double value = cell.text.toDouble(&ok);
                    cell.numeric = ok;
                    if (ok)
                        cell.text = QString::number(value, 'g', 10);
                }
                if (cell.row >= 0 && cell.column >= 0 && cell.column < 64 && !cell.text.isEmpty())
                    cells.append(cell);
            }
        }
    }
    if (cells.isEmpty())
        return {};

    // Quick Look's sheet: the cells used, in Excel's widths (px at 96 dpi)
    // and rows a quarter shorter (as tall as their text), across a portrait
    // page with 5% margins, without gridlines.
    int lastRow = 0, lastColumn = 0;
    for (const Cell &cell : cells) {
        lastRow = std::max(lastRow, cell.row);
        lastColumn = std::max(lastColumn, cell.column);
    }
    auto columnWidth = [&](int column) { return widths.value(column, defaultWidth) * 7 + 5; };
    auto rowHeight = [&](int row) { return heights.value(row, defaultHeight) * 96 / 72 * 0.75; };
    double tableWidth = 0;
    for (int c = 0; c <= lastColumn; ++c)
        tableWidth += columnWidth(c);
    const double pageWidth = std::max(320.0, tableWidth / 0.9);
    const int height = std::max(512, std::min(2 * box, 1024)), width = qRound(height * 8.5 / 11);
    const double k = width / pageWidth;
    QImage page(width, height, QImage::Format_ARGB32_Premultiplied);
    page.fill(Qt::white);
    QPainter painter(&page);
    painter.setRenderHint(QPainter::TextAntialiasing);
    const double x0 = pageWidth * 0.05 * k, y0 = pageWidth * 0.035 * k, right = width - x0, bottom = height - y0;
    auto columnX = [&](int column) {
        double x = x0;
        for (int c = 0; c < column; ++c)
            x += columnWidth(c) * k;
        return x;
    };
    auto rowY = [&](int row) {
        double y = y0;
        for (int r = 0; r < row; ++r)
            y += rowHeight(r) * k;
        return y;
    };
    for (const Cell &cell : cells) {
        const QRectF rect(columnX(cell.column), rowY(cell.row), columnWidth(cell.column) * k, rowHeight(cell.row) * k);
        if (rect.left() >= right || rect.top() >= bottom)
            continue;
        painter.setFont(sans((cell.font.pt > 0 ? cell.font.pt : 11) * 96 / 72 * k, cell.font.bold == 1));
        painter.setPen(cell.font.color.isValid() ? cell.font.color : QColor(Qt::black));
        painter.drawText(rect.adjusted(3 * k, 0, -3 * k, 0), Qt::AlignVCenter | (cell.numeric ? Qt::AlignRight : Qt::AlignLeft), cell.text);
    }
    painter.end();
    return fit(page, box);
}

// -- PowerPoint: the first slide, its background and shapes, with what the
// layout and master underneath give it.

struct Deck {
    QHash<QString, QColor> scheme; // dk1, lt1, accent1…
    QHash<QString, QString> map;   // bg1 → lt1, tx1 → dk1…

    // A scheme color by its name or its role (the master's color map comes
    // after its shapes; until then, the usual one).
    QColor scheme_(const QString &name) const
    {
        QString mapped = map.value(name);
        if (mapped.isEmpty())
            mapped = name == u"bg1" ? QStringLiteral("lt1") : name == u"tx1" ? QStringLiteral("dk1")
                : name == u"bg2" ? QStringLiteral("lt2") : name == u"tx2" ? QStringLiteral("dk2") : name;
        return scheme.value(mapped);
    }
};

// A color element's color (srgbClr, schemeClr, sysClr, prstClr) with its
// luminance and alpha changes; xml is at the element holding it.
QColor readColor(QXmlStreamReader &xml, const Deck &deck)
{
    QColor color;
    within(xml, [&] {
        const auto n = xml.name();
        if (n == u"srgbClr")
            color = hex(attr(xml, u"val"));
        else if (n == u"schemeClr")
            color = deck.scheme_(attr(xml, u"val"));
        else if (n == u"sysClr")
            color = hex(attr(xml, u"lastClr"));
        else if (n == u"prstClr")
            color = QColor::fromString(attr(xml, u"val"));
        else if (color.isValid() && (n == u"lumMod" || n == u"lumOff" || n == u"alpha" || n == u"shade" || n == u"tint")) {
            const double v = number(attr(xml, u"val")) / 100000;
            float h, s, l, a;
            color.getHslF(&h, &s, &l, &a);
            if (n == u"lumMod")
                l *= v;
            else if (n == u"lumOff")
                l += v;
            else if (n == u"alpha")
                a = v;
            else if (n == u"shade")
                l *= v;
            else
                l = l + (1 - l) * (1 - v);
            color = QColor::fromHslF(h, s, std::clamp<float>(l, 0, 1), std::clamp<float>(a, 0, 1));
        }
        return false;
    });
    return color;
}

struct Fill {
    QColor color;
    QGradientStops stops;
    double angle = 90; // degrees, as DrawingML's lin
    QString image;     // a blip's relationship id
    bool none = false;
    bool set() const { return none || color.isValid() || !stops.isEmpty() || !image.isEmpty(); }
};

// A fill element (solidFill, gradFill, blipFill, noFill); xml is at it.
Fill readFill(QXmlStreamReader &xml, const Deck &deck)
{
    Fill fill;
    const auto n = xml.name();
    if (n == u"noFill") {
        fill.none = true;
        xml.skipCurrentElement();
    } else if (n == u"solidFill") {
        fill.color = readColor(xml, deck);
    } else if (n == u"gradFill") {
        within(xml, [&] {
            if (xml.name() == u"gs") {
                const double at = number(attr(xml, u"pos")) / 100000;
                fill.stops.append(QGradientStop(at, readColor(xml, deck)));
                return true;
            }
            if (xml.name() == u"lin")
                fill.angle = number(attr(xml, u"ang")) / 60000;
            return false;
        });
        std::sort(fill.stops.begin(), fill.stops.end(), [](const auto &a, const auto &b) { return a.first < b.first; });
    } else if (n == u"blipFill") {
        within(xml, [&] {
            if (xml.name() == u"blip")
                fill.image = nsAttr(xml, u"embed");
            return false;
        });
    } else {
        xml.skipCurrentElement();
    }
    return fill;
}

bool isFill(QStringView n)
{
    return n == u"noFill" || n == u"solidFill" || n == u"gradFill" || n == u"blipFill";
}

// Text defaults: a list style's first level, or the master's text styles.
struct TextDefaults {
    qreal pt = -1;
    int bold = -1;
    QColor color;
    int align = -1;
};

TextDefaults readLevel1(QXmlStreamReader &xml, const Deck &deck)
{
    TextDefaults d;
    within(xml, [&] {
        if (xml.name() != u"lvl1pPr") {
            if (xml.name().startsWith(u"lvl")) {
                xml.skipCurrentElement();
                return true;
            }
            return false;
        }
        if (!attr(xml, u"algn").isEmpty())
            d.align = alignOf(attr(xml, u"algn"));
        within(xml, [&] {
            if (xml.name() == u"defRPr") {
                if (!attr(xml, u"sz").isEmpty())
                    d.pt = number(attr(xml, u"sz")) / 100;
                if (!attr(xml, u"b").isEmpty())
                    d.bold = attr(xml, u"b") == u"1" || attr(xml, u"b") == u"true";
                within(xml, [&] {
                    if (xml.name() == u"solidFill") {
                        d.color = readColor(xml, deck);
                        return true;
                    }
                    return false;
                });
                return true;
            }
            return false;
        });
        return true;
    });
    return d;
}

struct Shape {
    bool placeholder = false;
    QString phType;
    QString phIdx;
    bool hasBox = false;
    QRectF box; // EMU
    Fill fill, line;
    QColor styleFill, styleText;
    QString geometry;
    bool picture = false;
    QString image;
    QString anchor;
    bool wrap = true;
    double fontScale = 1;
    double insets[4] = {91440, 45720, 91440, 45720}; // left, top, right, bottom
    TextDefaults defaults;
    QList<Para> paras;
};

// Maps a group's child coordinates to the slide's.
struct Transform {
    double ax = 1, bx = 0, ay = 1, by = 0;
    QRectF map(const QRectF &r) const { return QRectF(ax * r.x() + bx, ay * r.y() + by, ax * r.width(), ay * r.height()); }
};

void readXfrm(QXmlStreamReader &xml, QRectF *box, QRectF *child)
{
    QPointF off, chOff;
    QSizeF ext, chExt;
    while (xml.readNextStartElement()) {
        const auto n = xml.name();
        if (n == u"off")
            off = QPointF(number(attr(xml, u"x")), number(attr(xml, u"y")));
        else if (n == u"ext")
            ext = QSizeF(number(attr(xml, u"cx")), number(attr(xml, u"cy")));
        else if (n == u"chOff")
            chOff = QPointF(number(attr(xml, u"x")), number(attr(xml, u"y")));
        else if (n == u"chExt")
            chExt = QSizeF(number(attr(xml, u"cx")), number(attr(xml, u"cy")));
        xml.skipCurrentElement();
    }
    *box = QRectF(off, ext);
    if (child)
        *child = QRectF(chOff, chExt);
}

void readText(QXmlStreamReader &xml, Shape &shape, const Deck &deck)
{
    within(xml, [&] {
        const auto n = xml.name();
        if (n == u"bodyPr") {
            if (!attr(xml, u"anchor").isEmpty())
                shape.anchor = attr(xml, u"anchor");
            if (attr(xml, u"wrap") == u"none")
                shape.wrap = false;
            const char16_t *names[] = {u"lIns", u"tIns", u"rIns", u"bIns"};
            for (int i = 0; i < 4; ++i)
                if (!attr(xml, names[i]).isEmpty())
                    shape.insets[i] = number(attr(xml, names[i]));
            within(xml, [&] {
                if (xml.name() == u"normAutofit" && !attr(xml, u"fontScale").isEmpty())
                    shape.fontScale = number(attr(xml, u"fontScale"), 100000) / 100000;
                return false;
            });
            return true;
        }
        if (n == u"lstStyle") {
            shape.defaults = readLevel1(xml, deck);
            return true;
        }
        if (n != u"p")
            return false;
        Para para;
        within(xml, [&] {
            const auto m = xml.name();
            if (m == u"pPr") {
                if (!attr(xml, u"algn").isEmpty())
                    para.align = alignOf(attr(xml, u"algn"));
                xml.skipCurrentElement();
                return true;
            }
            if (m == u"endParaRPr") {
                para.endPt = number(attr(xml, u"sz"), -100) / 100;
                xml.skipCurrentElement();
                return true;
            }
            if (m == u"br") {
                Run run;
                run.text = QStringLiteral("\n");
                para.runs.append(run);
                xml.skipCurrentElement();
                return true;
            }
            if (m != u"r" && m != u"fld")
                return false;
            Run run;
            within(xml, [&] {
                if (xml.name() == u"rPr") {
                    if (!attr(xml, u"sz").isEmpty())
                        run.pt = number(attr(xml, u"sz")) / 100;
                    if (!attr(xml, u"b").isEmpty())
                        run.bold = attr(xml, u"b") == u"1" || attr(xml, u"b") == u"true";
                    within(xml, [&] {
                        if (xml.name() == u"solidFill") {
                            run.color = readColor(xml, deck);
                            return true;
                        }
                        if (xml.name() == u"ln" || xml.name() == u"effectLst" || xml.name() == u"highlight") {
                            xml.skipCurrentElement();
                            return true;
                        }
                        return false;
                    });
                    return true;
                }
                if (xml.name() == u"t") {
                    run.text += xml.readElementText();
                    return true;
                }
                return false;
            });
            para.runs.append(run);
            return true;
        });
        shape.paras.append(para);
        return true;
    });
}

Shape readShape(QXmlStreamReader &xml, bool picture, const Deck &deck)
{
    Shape shape;
    shape.picture = picture;
    while (xml.readNextStartElement()) {
        const auto n = xml.name();
        if (n == u"nvSpPr" || n == u"nvPicPr") {
            within(xml, [&] {
                if (xml.name() == u"ph") {
                    shape.placeholder = true;
                    shape.phType = attr(xml, u"type");
                    shape.phIdx = attr(xml, u"idx");
                }
                return false;
            });
        } else if (n == u"spPr") {
            within(xml, [&] {
                const auto m = xml.name();
                if (m == u"xfrm") {
                    readXfrm(xml, &shape.box, nullptr);
                    shape.hasBox = shape.box.width() > 0 && shape.box.height() > 0;
                    return true;
                }
                if (isFill(m)) {
                    shape.fill = readFill(xml, deck);
                    return true;
                }
                if (m == u"ln") {
                    within(xml, [&] {
                        if (isFill(xml.name())) {
                            shape.line = readFill(xml, deck);
                            return true;
                        }
                        return false;
                    });
                    return true;
                }
                if (m == u"prstGeom") {
                    shape.geometry = attr(xml, u"prst");
                    xml.skipCurrentElement();
                    return true;
                }
                if (m == u"extLst" || m == u"custGeom" || m == u"effectLst") {
                    xml.skipCurrentElement();
                    return true;
                }
                return false;
            });
        } else if (n == u"style") {
            within(xml, [&] {
                if (xml.name() == u"fillRef") {
                    const bool used = attr(xml, u"idx") != u"0";
                    const QColor color = readColor(xml, deck);
                    if (used)
                        shape.styleFill = color;
                    return true;
                }
                if (xml.name() == u"fontRef") {
                    shape.styleText = readColor(xml, deck);
                    return true;
                }
                if (xml.name() == u"lnRef" || xml.name() == u"effectRef") {
                    xml.skipCurrentElement();
                    return true;
                }
                return false;
            });
        } else if (n == u"txBody") {
            readText(xml, shape, deck);
        } else if (n == u"blipFill") {
            shape.image = readFill(xml, deck).image;
        } else {
            xml.skipCurrentElement();
        }
    }
    return shape;
}

void readTree(QXmlStreamReader &xml, QList<Shape> &shapes, const Transform &outer, const Deck &deck)
{
    Transform t = outer;
    while (xml.readNextStartElement()) {
        const auto n = xml.name();
        if (n == u"grpSpPr") {
            within(xml, [&] {
                if (xml.name() == u"xfrm") {
                    QRectF box, child;
                    readXfrm(xml, &box, &child);
                    if (child.width() > 0 && child.height() > 0) {
                        const double ax = box.width() / child.width(), ay = box.height() / child.height();
                        const double bx = box.x() - child.x() * ax, by = box.y() - child.y() * ay;
                        t = {outer.ax * ax, outer.ax * bx + outer.bx, outer.ay * ay, outer.ay * by + outer.by};
                    }
                    return true;
                }
                return false;
            });
        } else if (n == u"sp" || n == u"pic") {
            Shape shape = readShape(xml, n == u"pic", deck);
            if (shape.hasBox)
                shape.box = t.map(shape.box);
            shapes.append(shape);
            if (shapes.size() > 400)
                return;
        } else if (n == u"grpSp") {
            readTree(xml, shapes, t, deck);
        } else {
            xml.skipCurrentElement();
        }
    }
}

// A slide, layout or master: its background, shapes, and (for a master)
// its text styles and color map.
struct Sheet {
    QString path;
    Rels rels;
    Fill background;
    QList<Shape> shapes;
    bool showMaster = true;
    TextDefaults title, body, other;
};

Sheet readSheet(const KArchiveDirectory *root, const QString &path, Deck &deck, bool master)
{
    Sheet sheet;
    sheet.path = path;
    sheet.rels = relsOf(root, path);
    QXmlStreamReader xml(entry(root, path));
    while (!xml.atEnd() && !xml.hasError()) {
        if (xml.readNext() != QXmlStreamReader::StartElement)
            continue;
        const auto n = xml.name();
        if (n == u"sld" || n == u"sldLayout")
            sheet.showMaster = attr(xml, u"showMasterSp") != u"0";
        else if (n == u"clrMap" && master)
            for (const QXmlStreamAttribute &a : xml.attributes())
                deck.map.insert(a.name().toString(), a.value().toString());
        else if (n == u"bg") {
            within(xml, [&] {
                if (isFill(xml.name())) {
                    sheet.background = readFill(xml, deck);
                    return true;
                }
                if (xml.name() == u"bgRef") {
                    sheet.background.color = readColor(xml, deck);
                    return true;
                }
                return false;
            });
        } else if (n == u"spTree") {
            readTree(xml, sheet.shapes, {}, deck);
        } else if (n == u"txStyles") {
            within(xml, [&] {
                const auto m = xml.name();
                if (m == u"titleStyle" || m == u"bodyStyle" || m == u"otherStyle") {
                    (m == u"titleStyle" ? sheet.title : m == u"bodyStyle" ? sheet.body : sheet.other) = readLevel1(xml, deck);
                    return true;
                }
                return false;
            });
        }
    }
    return sheet;
}

void readTheme(const QByteArray &bytes, Deck &deck)
{
    QXmlStreamReader xml(bytes);
    while (!xml.atEnd() && !xml.hasError()) {
        if (xml.readNext() != QXmlStreamReader::StartElement || xml.name() != u"clrScheme")
            continue;
        while (xml.readNextStartElement()) {
            const QString name = xml.name().toString();
            Deck none;
            deck.scheme.insert(name, readColor(xml, none));
        }
        return;
    }
}

QString baseType(const QString &type)
{
    if (type == u"ctrTitle")
        return QStringLiteral("title");
    if (type.isEmpty() || type == u"subTitle" || type == u"obj")
        return QStringLiteral("body");
    return type;
}

const Shape *matching(const Sheet &sheet, const Shape &shape)
{
    if (!shape.phIdx.isEmpty())
        for (const Shape &s : sheet.shapes)
            if (s.placeholder && s.phIdx == shape.phIdx)
                return &s;
    for (const Shape &s : sheet.shapes)
        if (s.placeholder && s.phType == shape.phType)
            return &s;
    for (const Shape &s : sheet.shapes)
        if (s.placeholder && baseType(s.phType) == baseType(shape.phType))
            return &s;
    return nullptr;
}

QImage slides(const KArchiveDirectory *root, const QString &main, int box)
{
    const Rels presentationRels = relsOf(root, main);
    QString slidePath;
    QSizeF size(9144000, 6858000);
    {
        QXmlStreamReader xml(entry(root, main));
        while (!xml.atEnd() && !xml.hasError()) {
            if (xml.readNext() != QXmlStreamReader::StartElement)
                continue;
            if (xml.name() == u"sldId" && slidePath.isEmpty())
                slidePath = presentationRels.byId.value(nsAttr(xml, u"id"));
            else if (xml.name() == u"sldSz")
                size = QSizeF(number(attr(xml, u"cx"), 9144000), number(attr(xml, u"cy"), 6858000));
        }
    }
    if (slidePath.isEmpty() || size.width() <= 0 || size.height() <= 0)
        return {};
    Deck deck;
    const Rels slideRels = relsOf(root, slidePath);
    const QString layoutPath = slideRels.byType.value(QStringLiteral("slideLayout"));
    const QString masterPath = relsOf(root, layoutPath).byType.value(QStringLiteral("slideMaster"));
    readTheme(entry(root, relsOf(root, masterPath).byType.value(QStringLiteral("theme"))), deck);
    const Sheet master = readSheet(root, masterPath, deck, true);
    const Sheet layout = readSheet(root, layoutPath, deck, false);
    const Sheet slide = readSheet(root, slidePath, deck, false);

    const int width = std::max(512, std::min(2 * box, 1024));
    const int height = std::clamp(qRound(width * size.height() / size.width()), 1, 2048);
    const double k = width / size.width(); // px an EMU
    QImage image(width, height, QImage::Format_ARGB32_Premultiplied);
    image.fill(Qt::white);
    QPainter painter(&image);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setRenderHint(QPainter::SmoothPixmapTransform);
    painter.setRenderHint(QPainter::TextAntialiasing);

    auto picture = [&](const Sheet &sheet, const QString &id) {
        QImage picture;
        const QByteArray bytes = entry(root, sheet.rels.byId.value(id));
        if (!bytes.isEmpty())
            picture = decode(bytes, width);
        return picture;
    };
    auto brush = [&](const Fill &fill, const QRectF &rect) -> QBrush {
        if (!fill.stops.isEmpty()) {
            const double a = qDegreesToRadians(fill.angle);
            const QPointF c = rect.center(), d(std::cos(a) * rect.width() / 2, std::sin(a) * rect.height() / 2);
            QLinearGradient gradient(c - d, c + d);
            gradient.setStops(fill.stops);
            return gradient;
        }
        return fill.color;
    };
    auto paintFill = [&](const Sheet &sheet, const Fill &fill, const QRectF &rect, const QString &geometry) {
        if (!fill.image.isEmpty()) {
            const QImage p = picture(sheet, fill.image);
            if (!p.isNull())
                painter.drawImage(rect, p);
            return;
        }
        painter.setPen(Qt::NoPen);
        painter.setBrush(brush(fill, rect));
        if (geometry == u"ellipse")
            painter.drawEllipse(rect);
        else if (geometry == u"roundRect")
            painter.drawRoundedRect(rect, std::min(rect.width(), rect.height()) / 6, std::min(rect.width(), rect.height()) / 6);
        else
            painter.drawRect(rect);
    };

    // The background: the slide's, else its layout's, else the master's.
    const Sheet *withBackground = slide.background.set() ? &slide : layout.background.set() ? &layout : master.background.set() ? &master : nullptr;
    if (withBackground && !withBackground->background.none)
        paintFill(*withBackground, withBackground->background, QRectF(0, 0, width, height), {});

    auto draw = [&](const Sheet &sheet, const Shape &shape, bool placeholders) {
        if (shape.placeholder && !placeholders)
            return;
        // A placeholder's box, anchor and text defaults come from the
        // layout's like it, then the master's.
        const Shape *fromLayout = shape.placeholder && &sheet == &slide ? matching(layout, shape) : nullptr;
        const Shape *fromMaster = shape.placeholder ? matching(master, fromLayout ? *fromLayout : shape) : nullptr;
        QRectF rect = shape.box;
        if (!shape.hasBox)
            rect = fromLayout && fromLayout->hasBox ? fromLayout->box : fromMaster && fromMaster->hasBox ? fromMaster->box : QRectF();
        if (rect.isEmpty())
            return;
        const QRectF px(rect.x() * k, rect.y() * k, rect.width() * k, rect.height() * k);
        if (shape.picture) {
            const QImage p = picture(sheet, shape.image);
            if (!p.isNull())
                painter.drawImage(px, p);
            return;
        }
        if (shape.fill.set() && !shape.fill.none)
            paintFill(sheet, shape.fill, px, shape.geometry);
        else if (!shape.fill.set() && shape.styleFill.isValid()) {
            Fill fallback;
            fallback.color = shape.styleFill;
            paintFill(sheet, fallback, px, shape.geometry);
        }
        if (shape.line.color.isValid()) {
            painter.setPen(QPen(shape.line.color, std::max(1.0, 12700 * k)));
            painter.setBrush(Qt::NoBrush);
            painter.drawRect(px);
        }
        if (shape.paras.isEmpty())
            return;
        // The text's defaults, the nearest first.
        const QString type = baseType(shape.phType);
        const TextDefaults &styled = !shape.placeholder ? master.other : type == u"title" ? master.title : master.body;
        Run base;
        base.pt = 18;
        base.bold = 0;
        base.color = shape.styleText.isValid() ? shape.styleText : deck.scheme_(QStringLiteral("tx1"));
        int align = -1;
        QString anchor = type == u"title" ? QStringLiteral("ctr") : QStringLiteral("t");
        for (const TextDefaults *d : {&styled, fromMaster ? &fromMaster->defaults : nullptr, fromLayout ? &fromLayout->defaults : nullptr, &shape.defaults}) {
            if (!d)
                continue;
            if (d->pt > 0)
                base.pt = d->pt;
            if (d->bold >= 0)
                base.bold = d->bold;
            if (d->color.isValid())
                base.color = d->color;
            if (d->align >= 0)
                align = d->align;
        }
        for (const Shape *s : {fromMaster, fromLayout, &shape})
            if (s && !s->anchor.isEmpty())
                anchor = s->anchor;
        if (!base.color.isValid())
            base.color = Qt::black;
        base.pt *= shape.fontScale;
        const QRectF inner = px.adjusted(shape.insets[0] * k, shape.insets[1] * k, -shape.insets[2] * k, -shape.insets[3] * k);
        QList<Para> paras = shape.paras;
        for (Para &para : paras) {
            if (para.align < 0)
                para.align = align;
            for (Run &run : para.runs)
                if (run.pt > 0)
                    run.pt *= shape.fontScale;
        }
        const qreal pxPerPt = 12700 * k;
        qreal total = 0;
        for (const Para &para : paras)
            total += layOut(nullptr, para, 0, 0, inner.width(), pxPerPt, base, 1.0, shape.wrap);
        qreal y = anchor == u"ctr" ? inner.top() + (inner.height() - total) / 2 : anchor == u"b" ? inner.bottom() - total : inner.top();
        for (const Para &para : paras)
            y += layOut(&painter, para, inner.left(), y, inner.width(), pxPerPt, base, 1.0, shape.wrap);
    };
    if (slide.showMaster && layout.showMaster)
        for (const Shape &shape : master.shapes)
            draw(master, shape, false);
    for (const Shape &shape : layout.shapes)
        draw(layout, shape, false);
    for (const Shape &shape : slide.shapes)
        draw(slide, shape, true);
    painter.end();
    return fit(image, box);
}

} // namespace

QImage Previews::video(QFile &file, int box)
{
    if (ffmpeg().isEmpty())
        return {};
    const QByteArray filter = QStringLiteral("thumbnail=24,scale=%1:%1:force_original_aspect_ratio=decrease").arg(box).toLatin1();
    // From a second in; a clip shorter than that, from its start.
    for (const char *at : {"1", "0"}) {
        ::lseek(file.handle(), 0, SEEK_SET);
        const QByteArray png = run(ffmpeg(),
                                   {"-nostdin", "-v", "error", "-threads", "1", "-ss", at, "-i", "fd:", "-an", "-sn", "-vf", filter,
                                    "-frames:v", "1", "-f", "image2pipe", "-c:v", "png", "-"},
                                   file.handle(), std::chrono::seconds(10));
        if (!png.isEmpty())
            return fit(QImage::fromData(png, "PNG"), box);
    }
    return {};
}

QImage Previews::font(QFile &file, int box)
{
    constexpr qint64 maxFontBytes = 64ll << 20;
    if (file.size() > maxFontBytes)
        return {};
    const QByteArray data = file.read(maxFontBytes + 1);
    if (data.isEmpty() || data.size() > maxFontBytes)
        return {};
    FT_Library library = nullptr;
    if (FT_Init_FreeType(&library) != 0)
        return {};
    const std::unique_ptr<std::remove_pointer_t<FT_Library>, decltype(&FT_Done_FreeType)> done(library, &FT_Done_FreeType);
    FT_Face face = nullptr; // freed with the library
    if (FT_New_Memory_Face(library, reinterpret_cast<const FT_Byte *>(data.constData()), FT_Long(data.size()), 0, &face) != 0)
        return {};
    // A variable font as its Regular, the named instance nearest weight
    // 400, as Finder shows it (Inter's default instance is its Thin).
    FT_MM_Var *axes = nullptr;
    if (FT_HAS_MULTIPLE_MASTERS(face) && FT_Get_MM_Var(face, &axes) == 0) {
        int weight = -1;
        for (FT_UInt a = 0; a < axes->num_axis; ++a)
            if (axes->axis[a].tag == FT_MAKE_TAG('w', 'g', 'h', 't'))
                weight = int(a);
        FT_UInt best = 0;
        double nearest = 1e9;
        for (FT_UInt i = 0; weight >= 0 && i < axes->num_namedstyles; ++i) {
            const double distance = std::abs(axes->namedstyle[i].coords[weight] / 65536.0 - 400);
            if (distance < nearest) {
                nearest = distance;
                best = i + 1;
            }
        }
        if (best)
            FT_Set_Named_Instance(face, best);
        FT_Done_MM_Var(library, axes);
    }
    if (FT_Set_Char_Size(face, 0, 1000 * 64, 72, 72) != 0)
        return {};
    // A character's outline at 1000 px, the baseline at 0 and up negative,
    // as Qt draws.
    auto outline = [face](FT_ULong code, qreal *advance) {
        QPainterPath path;
        if (FT_Get_Char_Index(face, code) == 0 || FT_Load_Char(face, code, FT_LOAD_NO_HINTING | FT_LOAD_NO_BITMAP) != 0
            || face->glyph->format != FT_GLYPH_FORMAT_OUTLINE)
            return path;
        FT_Outline_Funcs funcs{};
        funcs.move_to = [](const FT_Vector *to, void *user) {
            auto *p = static_cast<QPainterPath *>(user);
            p->closeSubpath();
            p->moveTo(to->x / 64.0, -to->y / 64.0);
            return 0;
        };
        funcs.line_to = [](const FT_Vector *to, void *user) {
            static_cast<QPainterPath *>(user)->lineTo(to->x / 64.0, -to->y / 64.0);
            return 0;
        };
        funcs.conic_to = [](const FT_Vector *c, const FT_Vector *to, void *user) {
            static_cast<QPainterPath *>(user)->quadTo(c->x / 64.0, -c->y / 64.0, to->x / 64.0, -to->y / 64.0);
            return 0;
        };
        funcs.cubic_to = [](const FT_Vector *c1, const FT_Vector *c2, const FT_Vector *to, void *user) {
            static_cast<QPainterPath *>(user)->cubicTo(c1->x / 64.0, -c1->y / 64.0, c2->x / 64.0, -c2->y / 64.0, to->x / 64.0, -to->y / 64.0);
            return 0;
        };
        FT_Outline_Decompose(&face->glyph->outline, &funcs, &path);
        path.closeSubpath();
        path.setFillRule(Qt::WindingFill); // TrueType's: overlapping contours stay filled
        if (advance)
            *advance = face->glyph->advance.x / 64.0;
        return path;
    };
    qreal advance = 0;
    QPainterPath ink = outline('A', &advance);
    const QPainterPath a = outline('a', nullptr);
    if (ink.isEmpty() || a.isEmpty())
        return {};
    ink.addPath(a.translated(advance, 0));
    const QRectF bounds = ink.boundingRect();
    if (bounds.width() <= 0 || bounds.top() >= 0)
        return {};
    const QPainterPath x = outline('x', nullptr);
    const qreal xHeight = x.isEmpty() ? -bounds.top() * 0.7 : -x.boundingRect().top();
    // Finder's, measured on a 112-px tile: the letters 95 px across,
    // centred, their tops 9 px under the tile's top, the baseline 8 px over
    // its bottom; so the tile is as tall as the font's capitals make it.
    const qreal width = std::max(box, 256);
    const qreal scale = width * 95 / 112 / bounds.width();
    const qreal baseline = width * 9 / 112 - bounds.top() * scale;
    const int height = std::clamp(qRound(baseline + width * 8 / 112), 1, int(width * 4));
    QImage tile(int(width), height, QImage::Format_ARGB32_Premultiplied);
    if (tile.isNull())
        return {};
    tile.fill(Qt::white);
    QPainter painter(&tile);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.save();
    painter.translate((width - bounds.width() * scale) / 2 - bounds.left() * scale, baseline);
    painter.scale(scale, scale);
    painter.fillPath(ink, Qt::black);
    painter.restore();
    // The guide lines, a hairline each at Finder's 2x.
    const qreal line = width / 112;
    painter.fillRect(QRectF(0, baseline - xHeight * scale - line, width, line), Qt::black);
    painter.fillRect(QRectF(0, baseline - line, width, line), Qt::black);
    painter.end();
    return fit(tile, box);
}

QImage Previews::audioCover(QFile &file, int box)
{
    const int fd = ::fcntl(file.handle(), F_DUPFD_CLOEXEC, 0);
    if (fd < 0)
        return {};
    ::lseek(fd, 0, SEEK_SET);
    TagLib::FileStream stream(fd, true); // closes it
    if (!stream.isOpen()) {
        ::close(fd);
        return {};
    }
    const TagLib::FileRef ref(&stream, false);
    if (ref.isNull())
        return {};
    const TagLib::List<TagLib::VariantMap> pictures = ref.complexProperties("PICTURE");
    if (pictures.isEmpty())
        return {};
    // The front cover, else the first picture.
    TagLib::VariantMap chosen = pictures.front();
    for (const TagLib::VariantMap &picture : pictures)
        if (picture.value("pictureType").toString() == "Front Cover") {
            chosen = picture;
            break;
        }
    const TagLib::ByteVector bytes = chosen.value("data").toByteVector();
    if (bytes.isEmpty() || bytes.size() > (32 << 20))
        return {};
    return decode(QByteArray(bytes.data(), int(bytes.size())), box);
}

// -- A document whole, for Quick Look.

namespace {

// The ink of every word that names no color of its own, tables' too.
void inked(QList<Block> &blocks, const QColor &ink, int depth = 0)
{
    if (depth > 16)
        return;
    for (Block &block : blocks) {
        if (!block.base.color.isValid())
            block.base.color = ink;
        if (block.table)
            for (QList<GridCell> &row : block.table->rows)
                for (GridCell &cell : row)
                    inked(cell.paras, ink, depth + 1);
    }
}

} // namespace

struct Previews::Flow::Laid {
    Text text;
    QList<qreal> tops; // each block's, and the end of the last
    qreal x = 0, across = 0; // the words' column
    qreal width = 0, height = 0, page = 0;
    bool sheet = false;
};

Previews::Flow::Flow() : d(new Laid) {}
Previews::Flow::~Flow() = default;

qreal Previews::Flow::width() const
{
    return d->width;
}

qreal Previews::Flow::height() const
{
    return d->height;
}

qreal Previews::Flow::page() const
{
    return d->page;
}

bool Previews::Flow::sheet() const
{
    return d->sheet;
}

std::shared_ptr<const Previews::Flow> Previews::Flow::read(QFile &file, const QString &suffix, const QString &package, const QColor &ink)
{
    Text text;
    bool sheet = false;
    if (suffix == u"rtf" || suffix == u"rtfd") {
        text = richText(file.read(64 << 20), package, true);
    } else {
        KZip zip(&file);
        if (!zip.open(QIODevice::ReadOnly) || !zip.directory())
            return {};
        const KArchiveDirectory *root = zip.directory();
        if (suffix.startsWith(QLatin1Char('o'))) {
            if (entry(root, QStringLiteral("mimetype")).trimmed().endsWith("text") || suffix == u"odt" || suffix == u"ott")
                text = odfText(root, true);
        } else {
            const QString main = relsOf(root, QString()).byType.value(QStringLiteral("officeDocument"));
            if (main.section(QLatin1Char('/'), 0, 0) == u"word")
                text = wordText(root, main, true);
            sheet = true;
        }
    }
    if (!text.read)
        return {};
    std::shared_ptr<Flow> flow(new Flow);
    Laid &d = *flow->d;
    d.sheet = sheet;
    qreal top = 3, bottom = 3;
    if (sheet) {
        d.width = std::clamp<qreal>(text.pageW / 20 + 25, 100, 4096);
        d.page = std::clamp<qreal>(text.pageH / 20, 100, 8192);
        d.x = std::clamp<qreal>(text.left / 20, 0, d.width / 2);
        d.across = (text.pageW - text.left - text.right) / 20;
        top = std::max<qreal>(0, text.top / 20);
        bottom = std::max<qreal>(0, text.bottom / 20);
    } else {
        // (The 33: a scroller's 17, the view's 3 and Cocoa's 5 on each side.)
        d.width = std::clamp<qreal>(text.view > 0 ? text.view / 20 + 16 : 806, 100, 4096);
        d.page = text.view > 0 ? 800 : 806;
        d.x = 8;
        d.across = d.width - 33;
        inked(text.blocks, ink);
    }
    d.across = std::max<qreal>(d.across, 40);
    qreal y = top;
    d.tops.reserve(text.blocks.size() + 1);
    for (const Block &block : std::as_const(text.blocks)) {
        d.tops.append(y);
        y += drawBlock(nullptr, block, d.x, y, y > top, d.across, 1.0 / 20, 1e12);
    }
    d.tops.append(y);
    d.height = std::ceil(y + bottom);
    d.text = std::move(text);
    return flow;
}

QImage Previews::Flow::strip(qreal from, qreal tall, qreal scale) const
{
    if (!std::isfinite(from) || !std::isfinite(tall) || !std::isfinite(scale) || scale <= 0)
        return {};
    tall = std::min(tall, d->height - from);
    if (tall <= 0)
        return {};
    const int imgW = std::clamp(qCeil(d->width * scale), 1, 8192);
    const int imgH = std::clamp(qCeil(tall * scale), 1, 8192);
    QImage image(imgW, imgH, QImage::Format_ARGB32_Premultiplied);
    if (image.isNull())
        return {};
    image.fill(Qt::transparent);
    QPainter painter(&image);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setRenderHint(QPainter::TextAntialiasing);
    painter.scale(scale, scale);
    painter.translate(0, -from);
    painter.setClipRect(QRectF(0, from, d->width, tall));
    const QList<Block> &blocks = d->text.blocks;
    // From the last block that begins at or over the strip's top.
    qsizetype i = std::upper_bound(d->tops.cbegin(), d->tops.cend(), from) - d->tops.cbegin() - 1;
    for (i = std::max<qsizetype>(i, 0); i < blocks.size() && d->tops.at(i) < from + tall; ++i)
        drawBlock(&painter, blocks.at(i), d->x, d->tops.at(i), i > 0, d->across, 1.0 / 20, from + tall);
    painter.end();
    return image;
}

QString Previews::Flow::plainText() const
{
    static constexpr qsizetype kMaxPlainChars = 32 << 20;
    QStringList lines;
    qsizetype chars = 0;
    auto blockText = [](const Block &b) {
        QString s;
        if (!b.marker.isEmpty())
            s += b.marker + QLatin1Char(' ');
        for (const Run &r : b.para.runs)
            s += r.text;
        return s;
    };
    for (const Block &b : std::as_const(d->text.blocks)) {
        if (chars >= kMaxPlainChars)
            break;
        if (b.table) {
            for (const auto &row : std::as_const(b.table->rows)) {
                if (chars >= kMaxPlainChars)
                    break;
                QStringList cols;
                for (const GridCell &cell : row) {
                    if (cell.covered)
                        continue;
                    QStringList cellLines;
                    for (const Block &cb : cell.paras)
                        cellLines << blockText(cb);
                    cols << cellLines.join(QLatin1Char(' ')).trimmed();
                }
                const QString joined = cols.join(QLatin1Char('\t'));
                chars += joined.size() + 1;
                lines << joined;
            }
        } else {
            const QString line = blockText(b);
            chars += line.size() + 1;
            lines << line;
        }
    }
    return lines.join(QLatin1Char('\n'));
}

QImage Previews::office(QFile &file, const QString &suffix, int box, QString *how, const QString &folder)
{
    if (suffix == u"rtf" || suffix == u"rtfd") {
        // (Its first megabytes hold the first page, whatever it goes on to.)
        if (how)
            *how = QStringLiteral("rtf");
        return rich(file.read(4 << 20), folder, box);
    }
    KZip zip(&file);
    if (!zip.open(QIODevice::ReadOnly))
        return {};
    const KArchiveDirectory *root = zip.directory();
    if (!root)
        return {};
    // The preview saved in it: OpenDocument's Thumbnails/thumbnail.png,
    // Office's docProps/thumbnail.* (a JPEG or PNG; WMF and EMF aren't read).
    const bool odf = suffix.startsWith(QLatin1Char('o')); // odt, ods, odp, ott…
    const Rels package = odf ? Rels() : relsOf(root, QString());
    const QByteArray saved = entry(root, odf ? QStringLiteral("Thumbnails/thumbnail.png") : package.byType.value(QStringLiteral("thumbnail")));
    if (!saved.isEmpty()) {
        const QImage image = decode(saved, box);
        if (!image.isNull()) {
            if (how)
                *how = QStringLiteral("saved");
            return image;
        }
    }
    if (odf) {
        // One that carries no picture of itself (TextEdit's, a Mac's): a text's first page.
        if (how)
            *how = QStringLiteral("odf");
        return entry(root, QStringLiteral("mimetype")).trimmed().endsWith("text") || suffix == u"odt" || suffix == u"ott" ? firstPage(odfText(root, false), box) : QImage();
    }
    const QString main = package.byType.value(QStringLiteral("officeDocument"));
    const QString part = main.section(QLatin1Char('/'), 0, 0);
    if (how)
        *how = part == u"word" ? QStringLiteral("word") : part == u"xl" ? QStringLiteral("excel") : QStringLiteral("slides");
    if (part == u"word")
        return firstPage(wordText(root, main, false), box);
    if (part == u"xl")
        return excel(root, main, box);
    if (part == u"ppt")
        return slides(root, main, box);
    return {};
}
