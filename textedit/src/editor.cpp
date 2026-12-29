#include "editor.h"
#include "attachments.h"
#include "ruler_marker.h"
#include "style_match.h"
#include "tables.h"
#include "../../kit/tableredraw.h"

#include <QAbstractTextDocumentLayout>
#include <QClipboard>
#include <QFile>
#include <QFont>
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QLocale>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPen>
#include <QRegularExpression>
#include <QPdfWriter>
#include <QScreen>
#include <QTextBlock>
#include <QTextCursor>
#include <QTextDocument>
#include <QTextFrame>
#include <QTextList>
#include <QTextTable>
#include <QUuid>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <memory>

namespace
{
const struct {
    const char *name;
    QTextListFormat::Style style;
} listStyles[] = {
    {"disc", QTextListFormat::ListDisc},
    {"circle", QTextListFormat::ListCircle},
    {"square", QTextListFormat::ListSquare},
    {"decimal", QTextListFormat::ListDecimal},
    {"lower-alpha", QTextListFormat::ListLowerAlpha},
    {"upper-alpha", QTextListFormat::ListUpperAlpha},
    {"lower-roman", QTextListFormat::ListLowerRoman},
    {"upper-roman", QTextListFormat::ListUpperRoman},
};

// A list's marker beyond Qt's eight (a hyphen, a check, a diamond, a box:
// AppKit's), what is written round a marker, and whether the item it is
// under is written before it: kept on the list's format. Qt draws what
// is round a number (its prefix, which here also holds the marker of the
// item over it: Editor::numberLists) and the nearest mark it has for the
// others; what is round a bullet is kept for the file.
namespace Lists
{
enum Property {
    Name = QTextFormat::UserProperty + 0x50,
    // What is written before the marker, the list's own.
    Prefix,
    // After it, where that isn't the usual (a period after a number,
    // nothing after a bullet).
    Suffix,
    Prepend,
};
}

QTextListFormat::Style styleOf(const QString &marker)
{
    if (marker == QLatin1String("diamond") || marker == QLatin1String("box"))
        return QTextListFormat::ListSquare;
    for (const auto &entry : listStyles) {
        if (marker == QLatin1String(entry.name))
            return entry.style;
    }
    return QTextListFormat::ListDisc;
}

bool numbered(const QString &marker)
{
    return marker == QLatin1String("decimal") || marker.endsWith(QLatin1String("-alpha")) || marker.endsWith(QLatin1String("-roman"));
}

QString bulletOf(const QString &marker)
{
    static const struct { const char *name; char16_t mark; } bullets[] = {
        {"circle", u'\u25e6'}, {"square", u'\u25aa'}, {"hyphen", u'\u2043'}, {"check", u'\u2713'}, {"diamond", u'\u25c6'}, {"box", u'\u25ab'},
    };
    for (const auto &entry : bullets) {
        if (marker == QLatin1String(entry.name))
            return QString(QChar(entry.mark));
    }
    return QString(QChar(u'\u2022'));
}

QString markerOf(QTextListFormat::Style style);

// A list's marker by its name in rtf.mjs.
QString markerOf(const QTextListFormat &format)
{
    const QString named = format.stringProperty(Lists::Name);
    return named.isEmpty() ? markerOf(format.style()) : named;
}

// A list's format given its marker and what goes with it; `said`: the
// suffix is given (not the usual one).
void dressList(QTextListFormat &format, const QString &marker, const QString &prefix, bool said, const QString &suffix, bool prepend)
{
    format.setStyle(styleOf(marker));
    if (markerOf(format.style()) != marker)
        format.setProperty(Lists::Name, marker);
    else
        format.clearProperty(Lists::Name);
    if (prefix.isEmpty())
        format.clearProperty(Lists::Prefix);
    else
        format.setProperty(Lists::Prefix, prefix);
    const bool usual = !said || suffix == (numbered(marker) ? QStringLiteral(".") : QString());
    if (usual) {
        format.clearProperty(Lists::Suffix);
        format.clearProperty(QTextFormat::ListNumberSuffix);
    } else {
        format.setProperty(Lists::Suffix, suffix);
        format.setNumberSuffix(suffix);
    }
    if (prepend)
        format.setProperty(Lists::Prepend, true);
    else
        format.clearProperty(Lists::Prepend);
    format.setNumberPrefix(prefix);
}

// An item's marker as it reads: its number or mark with what is round it.
QString itemWords(const QTextList *list, const QTextBlock &block)
{
    const QTextListFormat format = list->format();
    const QString marker = markerOf(format);
    if (numbered(marker))
        return list->itemText(block);
    return format.numberPrefix() + bulletOf(marker) + format.stringProperty(Lists::Suffix);
}

QString markerOf(QTextListFormat::Style style)
{
    for (const auto &entry : listStyles) {
        if (style == entry.style)
            return QString::fromLatin1(entry.name);
    }
    return QStringLiteral("disc");
}

QString alignmentName(Qt::Alignment alignment)
{
    if (alignment & Qt::AlignHCenter)
        return QStringLiteral("center");
    if (alignment & Qt::AlignRight)
        return QStringLiteral("right");
    if (alignment & Qt::AlignJustify)
        return QStringLiteral("justify");
    return QStringLiteral("left");
}

Qt::Alignment alignmentOf(const QString &name)
{
    if (name == QLatin1String("center"))
        return Qt::AlignHCenter;
    if (name == QLatin1String("right"))
        return Qt::AlignRight | Qt::AlignAbsolute;
    if (name == QLatin1String("justify"))
        return Qt::AlignJustify;
    return Qt::AlignLeft | Qt::AlignAbsolute;
}

bool isBold(const QTextCharFormat &format)
{
    return format.fontWeight() >= QFont::DemiBold;
}

QString familyOf(const QTextCharFormat &format, const QTextDocument *document)
{
    const QStringList families = format.fontFamilies().toStringList();
    return families.isEmpty() ? document->defaultFont().family() : families.first();
}

qreal sizeOf(const QTextCharFormat &format, const QTextDocument *document)
{
    const qreal size = format.fontPointSize();
    return size > 0 ? size : document->defaultFont().pointSizeF();
}

// What a Mac's Format ▸ Font menu does to characters beyond their font,
// as AppKit's text view does it (asked of one, in no window): Kern's
// Tighten and Loosen change the room between letters by a 72nd of the
// size, Use None is no kerning at all; Ligatures; Baseline's Superscript
// and Subscript. Each is kept as a property of ours or Qt's, and `lay`
// turns them into what Qt draws. Short of a Mac, because Qt Quick draws a
// document's text its own way: super- and subscript are Qt's (smaller,
// where AppKit moves text half its size up or down and leaves its size
// alone, a level at a time: the levels past the first are kept for the
// file and drawn as one); a baseline raised or lowered by points (the
// menu's Raise and Lower, RTF's \up and \dn) is kept and drawn on paper
// but not in a window, so the menu has no rows for it; an outline is
// kept and not drawn.
namespace Type
{
enum Property {
    // Levels up (1, 2…) or down (-1…).
    Script = QTextFormat::UserProperty + 0x30,
    // The baseline moved, points up.
    Rise,
    // 0: no ligatures; 2: every one the font has. Not there: the font's.
    Ligature,
    Outline,
    // A highlighter's, by its color scheme (rtf.mjs's schemes): the words
    // show in the scheme's ink (Links::made, as a link shows in the link
    // color), and the window draws the fill under them (Editor::marks).
    Mark,
};

// The default scheme's ink: the accent color (Editor::setAccent).
QColor accentInk(0x00, 0x7a, 0xff);

bool isScheme(const QString &name)
{
    for (const char *scheme : {"default", "purple", "pink", "orange", "mint", "blue"}) {
        if (name == QLatin1String(scheme))
            return true;
    }
    return false;
}

// A highlight's colors, measured from AppKit's drawing of each scheme (in
// sRGB): the words' ink, and the fill on a white page or a dark one. The
// accent's own is its ink laid thin over the page, as the others are.
struct Marker {
    QColor ink, fill;
};
Marker marker(const QString &scheme, bool dark)
{
    static const struct { const char *name; QRgb ink, fill, inkDark, fillDark; } table[] = {
        {"purple", 0xffcb35e0, 0xfff8e2fa, 0xffdb3af2, 0xff431e48}, {"pink", 0xffff2d55, 0xffffe3e8, 0xffff365e, 0xff4b222b},
        {"orange", 0xffff8d29, 0xffffefe4, 0xffff912e, 0xff4b3422}, {"mint", 0xff02c8b3, 0xffe3f7f5, 0xff00dac3, 0xff1e433e},
        {"blue", 0xff0088ff, 0xffe2efff, 0xff0091ff, 0xff1c334b},
    };
    for (const auto &entry : table) {
        if (scheme == QLatin1String(entry.name))
            return {QColor(dark ? entry.inkDark : entry.ink), QColor(dark ? entry.fillDark : entry.fill)};
    }
    const QColor ink = accentInk;
    if (ink.rgb() == qRgb(0x00, 0x7a, 0xff))
        return {ink, dark ? QColor(0x1d, 0x2e, 0x4b) : QColor(0xe2, 0xec, 0xff)};
    const int page = dark ? 0x1e : 0xff;
    const qreal share = dark ? 0.19 : 0.115;
    const auto part = [&](int value) { return qRound(page + (value - page) * share); };
    return {ink, QColor(part(ink.red()), part(ink.green()), part(ink.blue()))};
}

int script(const QTextCharFormat &format)
{
    if (format.hasProperty(Script))
        return format.intProperty(Script);
    // (Qt's own, from what was pasted.)
    const auto upright = format.verticalAlignment();
    return upright == QTextCharFormat::AlignSuperScript ? 1 : upright == QTextCharFormat::AlignSubScript ? -1 : 0;
}

// The room between letters in points; `none`: no kerning at all; false
// when it is the font's own.
bool kern(const QTextCharFormat &format, qreal *by)
{
    if (format.hasProperty(QTextFormat::FontLetterSpacing) && format.fontLetterSpacingType() == QFont::AbsoluteSpacing
            && !qFuzzyIsNull(format.fontLetterSpacing())) {
        *by = format.fontLetterSpacing();
        return true;
    }
    if (format.hasProperty(QTextFormat::FontKerning) && !format.fontKerning()) {
        *by = 0;
        return true;
    }
    return false;
}

void setKern(QTextCharFormat &format, bool said, qreal by)
{
    format.clearProperty(QTextFormat::FontLetterSpacing);
    format.clearProperty(QTextFormat::FontLetterSpacingType);
    format.clearProperty(QTextFormat::FontKerning);
    if (!said)
        return;
    if (qFuzzyIsNull(by)) {
        format.setFontKerning(false);
    } else {
        format.setFontLetterSpacingType(QFont::AbsoluteSpacing);
        format.setFontLetterSpacing(by);
    }
}

// What Qt draws for them: the baseline's place is a share of the font's
// height there, so it is said anew whenever the font or its size changes.
void lay(QTextCharFormat &format, const QTextDocument *document)
{
    const int levels = script(format);
    if (levels)
        format.setVerticalAlignment(levels > 0 ? QTextCharFormat::AlignSuperScript : QTextCharFormat::AlignSubScript);
    else
        format.clearProperty(QTextFormat::TextVerticalAlignment);
    if (qAbs(levels) > 1)
        format.setProperty(Script, levels);
    else
        format.clearProperty(Script);
    const qreal by = format.doubleProperty(Rise);
    if (qFuzzyIsNull(by)) {
        format.clearProperty(QTextFormat::TextBaselineOffset);
    } else {
        QFont font = format.font();
        font.setFamilies({familyOf(format, document)});
        font.setPointSizeF(sizeOf(format, document));
        const QFontMetricsF metrics(font);
        format.setBaselineOffset(by / qMax(1.0, metrics.ascent() + metrics.descent()) * 100);
    }
    if (format.hasProperty(Ligature)) {
        QMap<QFont::Tag, quint32> features;
        if (format.intProperty(Ligature) == 0) {
            features.insert(QFont::Tag("liga"), 0);
            features.insert(QFont::Tag("clig"), 0);
        } else {
            features.insert(QFont::Tag("dlig"), 1);
            features.insert(QFont::Tag("hlig"), 1);
        }
        format.setFontFeatures(features);
    } else {
        format.clearProperty(QTextFormat::FontFeatures);
    }
}
}

QVariantMap runOf(const QString &text, const QTextCharFormat &format, const QTextDocument *document)
{
    const int script = Type::script(format);
    QVariantMap more;
    if (qAbs(script) > 1)
        more[QStringLiteral("level")] = qAbs(script);
    if (!qFuzzyIsNull(format.doubleProperty(Type::Rise)))
        more[QStringLiteral("rise")] = format.doubleProperty(Type::Rise);
    qreal kern = 0;
    if (Type::kern(format, &kern))
        more[QStringLiteral("kern")] = kern;
    if (format.hasProperty(Type::Ligature))
        more[QStringLiteral("ligature")] = format.intProperty(Type::Ligature);
    if (format.boolProperty(Type::Outline))
        more[QStringLiteral("outline")] = true;
    if (format.hasProperty(Type::Mark))
        more[QStringLiteral("highlight")] = format.stringProperty(Type::Mark);
    QVariantMap run{
        {QStringLiteral("text"), text},
        {QStringLiteral("family"), familyOf(format, document)},
        {QStringLiteral("size"), sizeOf(format, document)},
        {QStringLiteral("bold"), isBold(format)},
        {QStringLiteral("italic"), format.fontItalic()},
        {QStringLiteral("underline"), format.fontUnderline()},
        {QStringLiteral("strike"), format.fontStrikeOut()},
        {QStringLiteral("color"), format.hasProperty(QTextFormat::ForegroundBrush) ? format.foreground().color().name() : QString()},
        {QStringLiteral("background"), format.hasProperty(QTextFormat::BackgroundBrush) ? format.background().color().name() : QString()},
        {QStringLiteral("script"), script > 0 ? QStringLiteral("super") : script < 0 ? QStringLiteral("sub") : QString()},
    };
    run.insert(more);
    return run;
}

QTextCharFormat formatOf(const QVariantMap &run, const QTextDocument *document)
{
    QTextCharFormat format;
    const QString family = run.value(QStringLiteral("family")).toString();
    if (!family.isEmpty())
        format.setFontFamilies({family});
    const qreal size = run.value(QStringLiteral("size")).toDouble();
    if (std::isfinite(size) && size > 0)
        format.setFontPointSize(qBound(1.0, size, 2000.0));
    format.setFontWeight(run.value(QStringLiteral("bold")).toBool() ? QFont::Bold : QFont::Normal);
    format.setFontItalic(run.value(QStringLiteral("italic")).toBool());
    format.setFontUnderline(run.value(QStringLiteral("underline")).toBool());
    format.setFontStrikeOut(run.value(QStringLiteral("strike")).toBool());
    const QColor color(run.value(QStringLiteral("color")).toString());
    if (color.isValid())
        format.setForeground(color);
    const QColor background(run.value(QStringLiteral("background")).toString());
    if (background.isValid())
        format.setBackground(background);
    const QString script = run.value(QStringLiteral("script")).toString();
    const int level = qBound(1, run.value(QStringLiteral("level"), 1).toInt(), 9);
    if (script == QLatin1String("super"))
        format.setProperty(Type::Script, level);
    else if (script == QLatin1String("sub"))
        format.setProperty(Type::Script, -level);
    if (run.contains(QStringLiteral("rise"))) {
        const qreal r = run.value(QStringLiteral("rise")).toDouble();
        if (std::isfinite(r))
            format.setProperty(Type::Rise, qBound(-500.0, r, 500.0));
    }
    if (run.contains(QStringLiteral("kern"))) {
        const qreal k = run.value(QStringLiteral("kern")).toDouble();
        if (std::isfinite(k))
            Type::setKern(format, true, qBound(-200.0, k, 200.0));
    }
    if (run.contains(QStringLiteral("ligature")))
        format.setProperty(Type::Ligature, run.value(QStringLiteral("ligature")).toInt() == 0 ? 0 : 2);
    if (run.value(QStringLiteral("outline")).toBool())
        format.setProperty(Type::Outline, true);
    if (Type::isScheme(run.value(QStringLiteral("highlight")).toString()))
        format.setProperty(Type::Mark, run.value(QStringLiteral("highlight")).toString());
    Type::lay(format, document);
    return format;
}

QList<QTextOption::Tab> tabsOf(const QVariantList &positions)
{
    QList<QTextOption::Tab> tabs;
    for (const QVariant &position : positions)
        tabs.append(QTextOption::Tab(position.toDouble(), QTextOption::LeftTab));
    return tabs;
}

// A paragraph's lines as Format ▸ Text ▸ Spacing… has them, and AppKit's
// paragraph style: so many times a line's own height, at least and at
// most so many points (alike: that exactly), and room between lines. All
// are kept on the paragraph for the file. Qt has one of them at a time:
// it draws the exact height, or else the multiple, or else the least, or
// else the room between lines (a height "at most" alone draws nothing).
namespace Para
{
enum Property {
    Multiple = QTextFormat::UserProperty + 0x40,
    Least,
    Most,
    Leading,
};
struct Lines {
    qreal multiple = 1, least = 0, most = 0, leading = 0;
};

Lines linesOf(const QTextBlockFormat &format)
{
    Lines lines;
    if (format.hasProperty(Multiple))
        lines.multiple = format.doubleProperty(Multiple);
    else if (format.lineHeightType() == QTextBlockFormat::ProportionalHeight && format.lineHeight() > 0)
        lines.multiple = format.lineHeight() / 100;
    lines.least = format.doubleProperty(Least);
    lines.most = format.doubleProperty(Most);
    lines.leading = format.doubleProperty(Leading);
    return lines;
}

void setLines(QTextBlockFormat &format, const Lines &rawLines)
{
    Lines lines = rawLines;
    lines.multiple = std::isfinite(lines.multiple) ? qBound(0.1, lines.multiple, 20.0) : 1.0;
    lines.least = std::isfinite(lines.least) ? qBound(0.0, lines.least, 1000.0) : 0.0;
    lines.most = std::isfinite(lines.most) ? qBound(0.0, lines.most, 1000.0) : 0.0;
    lines.leading = std::isfinite(lines.leading) ? qBound(-500.0, lines.leading, 500.0) : 0.0;
    const bool times = qAbs(lines.multiple - 1) >= 0.005;
    const auto keep = [&format](int property, bool said, qreal value) {
        if (said)
            format.setProperty(property, value);
        else
            format.clearProperty(property);
    };
    keep(Multiple, times, lines.multiple);
    keep(Least, lines.least > 0, lines.least);
    keep(Most, lines.most > 0, lines.most);
    keep(Leading, !qFuzzyIsNull(lines.leading), lines.leading);
    if (lines.least > 0 && lines.most > 0 && lines.most <= lines.least)
        format.setLineHeight(lines.most, QTextBlockFormat::FixedHeight);
    else if (times)
        format.setLineHeight(lines.multiple * 100, QTextBlockFormat::ProportionalHeight);
    else if (lines.least > 0)
        format.setLineHeight(lines.least, QTextBlockFormat::MinimumHeight);
    else if (lines.leading > 0)
        format.setLineHeight(lines.leading, QTextBlockFormat::LineDistanceHeight);
    else
        format.setLineHeight(0, QTextBlockFormat::SingleHeight);
}
}

// A color with its lightness turned over and its hue kept.
QColor flipped(const QColor &color)
{
    float h, s, l, a;
    color.getHslF(&h, &s, &l, &a);
    return QColor::fromHslF(qMax(0.0f, h), s, 1 - l, a).toRgb();
}

// A link is an anchor (QTextCharFormat's own word for one). Its text
// shows in the link color and underlined whatever its characters' own
// color and underline, as a Mac's text view draws one; those are kept
// beside (the color as it would show: recolor turns it too) and are what
// the model, and so the file, gets.
namespace Links
{
enum Property {
    Color = QTextFormat::UserProperty + 0x10,
    Underline,
    // Dressed here; an anchor without it came from elsewhere (pasted).
    Dressed,
};

bool is(const QTextCharFormat &format)
{
    return format.isAnchor() && !format.anchorHref().isEmpty();
}

// A Mac's linkColor (its sRGB values in both).
QColor color(bool dark)
{
    return dark ? QColor(0x42, 0x9c, 0xff) : QColor(0x00, 0x68, 0xda);
}

// A link's characters as they are without it; a highlighter's words (which
// show in its ink the same way) in their own color, still highlighted.
QTextCharFormat own(QTextCharFormat format)
{
    const bool link = is(format);
    if (!link && !(format.hasProperty(Type::Mark) && format.boolProperty(Dressed)))
        return format;
    if (format.hasProperty(Color))
        format.setForeground(format.brushProperty(Color));
    else
        format.clearProperty(QTextFormat::ForegroundBrush);
    if (link)
        format.setFontUnderline(format.boolProperty(Underline));
    for (const int property : {int(Color), int(Underline), int(Dressed), int(QTextFormat::IsAnchor), int(QTextFormat::AnchorHref),
                               int(QTextFormat::AnchorName)})
        format.clearProperty(property);
    return format;
}

// Characters (as `own` gives them) made a link to `href` (none: no link),
// and shown in their highlighter's ink where they have one.
QTextCharFormat made(QTextCharFormat format, const QString &href, bool dark)
{
    const QString mark = format.stringProperty(Type::Mark);
    if (href.isEmpty() && mark.isEmpty())
        return format;
    if (format.hasProperty(QTextFormat::ForegroundBrush))
        format.setProperty(Color, format.foreground());
    format.setProperty(Dressed, true);
    if (!href.isEmpty()) {
        format.setProperty(Underline, format.fontUnderline());
        format.setAnchor(true);
        format.setAnchorHref(href);
        format.setFontUnderline(true);
    }
    format.setForeground(mark.isEmpty() ? color(dark) : Type::marker(mark, dark).ink);
    return format;
}

QString of(const QTextCharFormat &format)
{
    return is(format) ? format.anchorHref() : QString();
}
}
}

QColor Editor::shown(const QColor &stored)
{
    if (!m_dark || !stored.isValid())
        return stored;
    const QColor shown = flipped(stored);
    m_trueColors.insert(shown.rgb(), stored.rgb());
    return shown;
}

QColor Editor::stored(const QColor &shown) const
{
    if (!m_dark || !shown.isValid())
        return shown;
    const auto known = m_trueColors.constFind(shown.rgb());
    return known != m_trueColors.constEnd() ? QColor(*known) : flipped(shown);
}

QString Editor::storedName(const QColor &shown) const
{
    return shown.isValid() ? stored(shown).name() : QString();
}

// A format with the true colors, as it shows.
QTextCharFormat Editor::dressed(QTextCharFormat format)
{
    if (!m_dark)
        return format;
    if (format.hasProperty(QTextFormat::ForegroundBrush))
        format.setForeground(shown(format.foreground().color()));
    if (format.hasProperty(QTextFormat::BackgroundBrush))
        format.setBackground(shown(format.background().color()));
    return format;
}

void Editor::setDark(bool dark)
{
    if (m_dark == dark)
        return;
    if (text_() && !m_largeMode)
        recolor(dark);
    m_dark = dark;
    if (!m_dark)
        m_trueColors.clear();
    Q_EMIT darkChanged();
    m_changed.start();
}

// The appearance changed under an open document: every color in it is
// shown the other way. Not an edit: nothing to undo, and it is no more
// changed than it was.
void Editor::recolor(bool dark)
{
    QTextDocument *document = text_();
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    QHash<QRgb, QRgb> trueColors;
    const auto turn = [&](QTextCharFormat &format) {
        bool any = false;
        const bool link = Links::is(format);
        const QString mark = format.boolProperty(Links::Dressed) ? format.stringProperty(Type::Mark) : QString();
        for (const int property : {int(QTextFormat::ForegroundBrush), int(QTextFormat::BackgroundBrush), int(Links::Color)}) {
            if (!format.hasProperty(property))
                continue;
            // A link shows in the link color of the appearance (a
            // highlighter's words in its ink there); its characters'
            // own, kept beside, is turned like any other.
            if ((link || !mark.isEmpty()) && property == QTextFormat::ForegroundBrush) {
                format.setForeground(mark.isEmpty() ? Links::color(dark) : Type::marker(mark, dark).ink);
                any = true;
                continue;
            }
            const QColor was = format.brushProperty(property).color();
            const QColor real = stored(was);
            const QColor now = dark ? flipped(real) : real;
            if (dark)
                trueColors.insert(now.rgb(), real.rgb());
            format.setProperty(property, QBrush(now));
            any = true;
        }
        return any;
    };
    QList<QPair<QTextBlock, QTextCharFormat>> blocks;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        QTextCharFormat own = block.charFormat();
        if (turn(own))
            blocks.append({block, own});
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            QTextCharFormat format = fragment.charFormat();
            if (turn(format))
                pieces.append({fragment.position(), fragment.position() + fragment.length(), format});
        }
    }
    if (pieces.isEmpty() && blocks.isEmpty()) {
        m_trueColors = trueColors;
        return;
    }
    const bool modified = document->isModified();
    m_loading = true;
    document->setUndoRedoEnabled(false);
    QTextCursor cursor(document);
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
    for (const auto &[block, format] : std::as_const(blocks))
        QTextCursor(block).setBlockCharFormat(format);
    document->setUndoRedoEnabled(true);
    document->setModified(modified);
    m_loading = false;
    kitRedrawTables(document);
    m_trueColors = trueColors;
}

Editor::Editor(QObject *parent)
    : QObject(parent)
{
    // One word for a cursor that moved, a selection that changed and text
    // that did, however many of them came together.
    m_changed.setSingleShot(true);
    m_changed.setInterval(0);
    connect(&m_changed, &QTimer::timeout, this, &Editor::formatChanged);
    if (QClipboard *cb = QGuiApplication::clipboard())
        connect(cb, &QClipboard::dataChanged, this, &Editor::pasteableChanged);
}

QTextDocument *Editor::text_() const
{
    return m_document ? m_document->textDocument() : nullptr;
}

void Editor::setDocument(QQuickTextDocument *document)
{
    if (m_document == document)
        return;
    if (m_connected)
        m_connected->disconnect(this);
    if (m_textEdit)
        m_textEdit->disconnect(this);
    m_document = document;
    m_connected = text_();
    // (kit/tableredraw.h: whenever the TextEdit draws its selection.)
    m_textEdit = kitTextEditOf(document);
    if (m_textEdit) {
        connect(m_textEdit, SIGNAL(selectedTextChanged()), this, SLOT(selectionDrawn()));
        connect(m_textEdit, SIGNAL(cursorPositionChanged()), this, SLOT(selectionDrawn()));
    }
    m_pendingAt = -1;
    if (m_connected) {
        connect(m_connected, &QTextDocument::contentsChange, this, &Editor::contentsChanged);
        connect(m_connected, &QTextDocument::modificationChanged, this, &Editor::modifiedChanged);
        // The files it holds are ours to size and draw.
        m_connected->documentLayout()->registerHandler(Attachments::Object, this);
        // Text set anew starts a document without its page (Qt makes the
        // root frame again), and the TextEdit, given another width, lays
        // it out endless: looked at after every layout, put right a
        // moment later.
        connect(m_connected->documentLayout(), &QAbstractTextDocumentLayout::documentSizeChanged, this, [this] {
            if (m_pageHeight > 0)
                QMetaObject::invokeMethod(this, &Editor::page, Qt::QueuedConnection);
            layTables();
        });
        // Where the tables' cells are, and their text put where it
        // stands upright, after every layout (which this ends).
        connect(m_connected->documentLayout(), &QAbstractTextDocumentLayout::update, this, &Editor::layTables);
        page();
    }
    Q_EMIT documentChanged();
    Q_EMIT modifiedChanged();
    m_changed.start();
}

void Editor::setPaging(qreal height, qreal top, qreal bottom)
{
    m_pageHeight = std::isfinite(height) ? qMax(0.0, height) : 0.0;
    m_pageTop = std::isfinite(top) ? qMax(0.0, top) : 0.0;
    m_pageBottom = std::isfinite(bottom) ? qMax(0.0, bottom) : 0.0;
    page();
}

int Editor::pages() const
{
    const QTextDocument *document = text_();
    return document && m_pageHeight > 0 ? qMax(1, document->pageCount()) : 1;
}

void Editor::page()
{
    QTextDocument *document = text_();
    if (!document || m_paging || m_largeMode)
        return;
    m_paging = true;
    const bool paged = m_pageHeight > 0;
    const qreal top = paged ? m_pageTop : 0, bottom = paged ? m_pageBottom : 0;
    bool turned = false;
    QTextFrameFormat format = document->rootFrame()->frameFormat();
    if (!qFuzzyCompare(format.topMargin() + 1, top + 1) || !qFuzzyCompare(format.bottomMargin() + 1, bottom + 1)) {
        const bool modified = document->isModified();
        document->setUndoRedoEnabled(false);
        format.setTopMargin(top);
        format.setBottomMargin(bottom);
        document->rootFrame()->setFrameFormat(format);
        document->setUndoRedoEnabled(true);
        document->setModified(modified);
        turned = true;
    }
    const QSizeF size = document->pageSize();
    if (paged ? !qFuzzyCompare(size.height(), m_pageHeight) : size.height() > 0) {
        document->setPageSize(QSizeF(size.width(), paged ? m_pageHeight : -1));
        turned = true;
    }
    if (turned) {
        // A page size lays the document out again without a word to
        // whoever draws it: the TextEdit, which keeps what it drew of
        // each block, would go on showing the lines where they were (it
        // did whenever a frame fell between its own change of width and
        // this). It draws everything again when told the text changed,
        // which is said here with nothing changed in it.
        const bool loading = m_loading;
        m_loading = true;
        const int length = document->characterCount();
        Q_EMIT document->contentsChange(0, length, length);
        m_loading = loading;
    }
    m_paging = false;
    Q_EMIT pagesChanged();
}

void Editor::selectionDrawn()
{
    kitRedrawSelection(m_textEdit, text_(), &m_selected);
}

void Editor::moved()
{
    if (m_pendingAt >= 0 && (m_cursor != m_pendingAt || m_start != m_end))
        m_pendingAt = -1;
    leaveLink();
    Q_EMIT selectionChanged();
    m_changed.start();
}

// What is typed where a link ends, or before its first character, is not
// part of it, as on a Mac; Qt would give it the format of the character
// beside it, link and all. So the format typed there is chosen here: the
// link's characters' own.
void Editor::leaveLink()
{
    const QTextDocument *document = text_();
    if (!document || m_pendingAt >= 0 || m_start != m_end || m_cursor < 0 || m_cursor > document->characterCount() - 1)
        return;
    const QTextBlock block = document->findBlock(m_cursor);
    const int in = m_cursor - block.position(), length = block.length() - 1;
    if (length <= 0)
        return;
    const auto at = [&](int position) {
        QTextCursor cursor(block);
        cursor.setPosition(position + 1);
        return cursor.charFormat();
    };
    const QTextCharFormat before = in > 0 ? at(m_cursor - 1) : QTextCharFormat(), after = in < length ? at(m_cursor) : QTextCharFormat();
    // (Qt types in the format of the character before, or at a
    // paragraph's start the one after.)
    const QTextCharFormat typed = in > 0 ? before : after;
    if (!Links::is(typed) || (in > 0 && Links::of(before) == Links::of(after)))
        return;
    m_pending = Attachments::bare(Links::own(typed));
    m_pendingAt = m_cursor;
    m_pendingLink = Links::of(typed);
}

void Editor::setCursorPosition(int position)
{
    if (m_cursor == position)
        return;
    m_cursor = position;
    moved();
}

void Editor::setSelectionStart(int position)
{
    if (m_start == position)
        return;
    m_start = position;
    moved();
}

void Editor::setSelectionEnd(int position)
{
    if (m_end == position)
        return;
    m_end = position;
    moved();
}

bool Editor::modified() const
{
    if (m_largeMode)
        return m_largeModified;
    const QTextDocument *document = text_();
    return document && document->isModified();
}

void Editor::setModified(bool modified)
{
    if (m_largeMode) {
        if (!modified)
            m_largeCleanIndex = m_largeUndoIndex;
        else if (m_largeCleanIndex == m_largeUndoIndex)
            m_largeCleanIndex = -1;
        if (m_largeModified != modified) {
            m_largeModified = modified;
            Q_EMIT modifiedChanged();
        }
        return;
    }
    if (QTextDocument *document = text_())
        document->setModified(modified);
}

bool Editor::empty() const
{
    if (m_largeMode)
        return m_before.isEmpty() && m_windowShadow.isEmpty() && m_after.isEmpty();
    const QTextDocument *document = text_();
    return !document || document->isEmpty();
}

void Editor::contentsChanged(int position, int removed, int added)
{
    if (m_loading)
        return;
    if (m_largeMode) {
        QTextDocument *document = text_();
        if (!document)
            return;
        const int oldLen = int(m_windowShadow.size());
        const int pos = qBound(0, position, oldLen);
        const int rem = qBound(0, removed, oldLen - pos);
        const int maxDoc = qMax(0, document->characterCount() - 1);
        const int insEnd = qBound(pos, pos + qMax(0, added), maxDoc);
        QString inserted;
        if (insEnd > pos) {
            QTextCursor cur(document);
            cur.setPosition(pos);
            cur.setPosition(insEnd, QTextCursor::KeepAnchor);
            inserted = cur.selectedText();
            inserted.replace(QChar(0x2029), QLatin1Char('\n'));
        }
        const QString removedText = m_windowShadow.mid(pos, rem);
        if (removedText == inserted)
            return;
        m_windowShadow.replace(pos, rem, inserted);
        const int globalPos = int(m_before.size()) + pos;
        if (m_largeUndoIndex < m_largeUndo.size())
            m_largeUndo.resize(m_largeUndoIndex);
        if (m_largeCleanIndex > m_largeUndoIndex)
            m_largeCleanIndex = -1;
        bool coalesced = false;
        if (m_largeUndoIndex > 0) {
            LargeEdit &prev = m_largeUndo[m_largeUndoIndex - 1];
            // Coalesce consecutive non-whitespace single-character typing
            if (removedText.isEmpty() && inserted.size() == 1 && !inserted.at(0).isSpace()
                    && prev.removed.isEmpty() && !prev.inserted.isEmpty() && prev.inserted.size() < 256
                    && !prev.inserted.back().isSpace() && prev.pos + prev.inserted.size() == globalPos) {
                prev.inserted.append(inserted);
                coalesced = true;
            } else if (inserted.isEmpty() && removedText.size() == 1 && !removedText.at(0).isSpace()
                    && prev.inserted.isEmpty() && !prev.removed.isEmpty() && prev.removed.size() < 256
                    && !prev.removed.front().isSpace() && globalPos + 1 == prev.pos) {
                prev.pos = globalPos;
                prev.removed.prepend(removedText);
                coalesced = true;
            }
        }
        if (!coalesced) {
            m_largeUndo.append(LargeEdit{globalPos, removedText, inserted});
            m_largeUndoIndex = int(m_largeUndo.size());
            constexpr int kMaxUndoOps = 512;
            if (m_largeUndo.size() > kMaxUndoOps) {
                const int drop = int(m_largeUndo.size()) - kMaxUndoOps;
                m_largeUndo.erase(m_largeUndo.begin(), m_largeUndo.begin() + drop);
                m_largeUndoIndex -= drop;
                m_largeCleanIndex = (m_largeCleanIndex >= drop) ? (m_largeCleanIndex - drop) : -1;
            }
        }
        const bool nextMod = (m_largeUndoIndex != m_largeCleanIndex);
        if (m_largeModified != nextMod) {
            m_largeModified = nextMod;
            Q_EMIT modifiedChanged();
        }
        Q_EMIT largeUndoChanged();
        m_changed.start();
        return;
    }
    // (Where text was put in, as against a change of looks, which Qt
    // reports as so many characters taken out and put back.)
    if (added > removed) {
        m_grownFrom = m_grownFrom < 0 ? position : qMin(m_grownFrom, position);
        m_grownTo = qMax(m_grownTo, position + added);
    }
    kitRedrawTables(text_());
    if (m_pendingAt >= 0 && added > 0 && position == m_pendingAt) {
        m_typed = m_pending;
        m_typedAt = m_pendingAt;
        m_typedLink = m_pendingLink;
    }
    m_pendingAt = -1;
    m_touchedFrom = m_touchedFrom < 0 ? position : qMin(m_touchedFrom, position);
    m_touchedTo = qMax(m_touchedTo, position + added);
    if (!m_settling) {
        m_settling = true;
        QMetaObject::invokeMethod(this, &Editor::settle, Qt::QueuedConnection);
    }
    m_changed.start();
}

// After a change of the TextEdit's own, as one step with it for Undo:
// what was just typed takes the format chosen for it; and no paragraph
// keeps a highlight as its own character format, which Qt Quick would
// paint across the whole paragraph (Return typed in highlighted text
// leaves one).
void Editor::settle()
{
    m_settling = false;
    QTextDocument *document = text_();
    const int from = m_touchedFrom, to = m_touchedTo, typedAt = m_typedAt;
    const int grownFrom = m_grownFrom, grownTo = m_grownTo;
    m_touchedFrom = m_touchedTo = m_typedAt = m_grownFrom = m_grownTo = -1;
    if (!document || from < 0)
        return;
    m_loading = true;
    QTextCursor cursor(document);
    bool joined = false;
    const auto join = [&] {
        if (!joined)
            cursor.joinPreviousEditBlock();
        joined = true;
    };
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    if (typedAt >= 0 && m_cursor > typedAt && m_cursor <= document->characterCount() - 1) {
        if (m_typedLink.isEmpty()) {
            join();
            cursor.setPosition(typedAt);
            cursor.setPosition(m_cursor, QTextCursor::KeepAnchor);
            cursor.setCharFormat(m_typed);
        } else {
            // Beside a link (leaveLink): what took the link from the
            // character next to it, typed or pasted plain, lets go of
            // it; what came with a format of its own keeps that.
            for (QTextBlock block = document->findBlock(typedAt); block.isValid() && block.position() < m_cursor; block = block.next()) {
                for (auto it = block.begin(); !it.atEnd(); ++it) {
                    const QTextFragment fragment = it.fragment();
                    const int start = qMax(fragment.position(), typedAt), end = qMin(fragment.position() + fragment.length(), m_cursor);
                    if (start < end && Links::of(fragment.charFormat()) == m_typedLink)
                        pieces.append({start, end, Links::made(Links::own(fragment.charFormat()), QString(), m_dark)});
                }
            }
        }
    }
    for (QTextBlock block = document->findBlock(from); block.isValid() && block.position() <= to; block = block.next()) {
        // An anchor from elsewhere (pasted from a web page) is a link
        // like ours, and looks it.
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            const QTextCharFormat format = fragment.charFormat();
            if (Links::is(format) && !format.boolProperty(Links::Dressed) && fragment.position() + fragment.length() > from && fragment.position() < qMax(to, from + 1))
                pieces.append({fragment.position(), fragment.position() + fragment.length(),
                               Links::made(Links::own(format), format.anchorHref(), m_dark)});
        }
        // A paragraph begun here (Return typed) in one that begins a
        // page doesn't begin a page too: Qt gave it the other's format.
        if (grownFrom >= 0 && block.position() > grownFrom && block.position() <= grownTo
                && (block.blockFormat().pageBreakPolicy() & QTextFormat::PageBreak_AlwaysBefore)) {
            join();
            QTextBlockFormat plain = block.blockFormat();
            plain.clearProperty(QTextFormat::PageBreakPolicy);
            QTextCursor(block).setBlockFormat(plain);
        }
        // Nor is a paragraph a link by itself (Return typed in one).
        // (Nor highlighted.)
        QTextCharFormat format = block.charFormat();
        if (!format.hasProperty(QTextFormat::BackgroundBrush) && !Links::is(format) && !format.hasProperty(Type::Mark))
            continue;
        join();
        format = Links::own(format);
        format.clearProperty(QTextFormat::BackgroundBrush);
        format.clearProperty(Type::Mark);
        QTextCursor(block).setBlockCharFormat(format);
    }
    for (const Piece &piece : std::as_const(pieces)) {
        join();
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
    // An empty paragraph beside a table keeps its line (tables.cpp).
    tidyTables(join);
    // A list under an item, written with that item's marker first, has
    // the marker as it now is.
    numberLists(join);
    if (joined)
        cursor.endEditBlock();
    m_loading = false;
    if (joined)
        kitRedrawTables(document);
    layTables();
    // (What leaveLink chose while the typed character still had the
    // link's format is looked at again now that it has its own.)
    if (m_pendingAt >= 0 && typedAt >= 0) {
        m_pendingAt = -1;
        leaveLink();
    }
    m_changed.start();
}

QTextCharFormat Editor::charFormat() const
{
    QTextDocument *document = text_();
    if (!document)
        return {};
    if (m_pendingAt >= 0 && m_start == m_end && m_pendingAt == m_cursor)
        return m_pending;
    const int last = document->characterCount() - 1;
    QTextCursor cursor(document);
    // A cursor's format is that of the character before it: for a
    // selection, the first one in it. (An attachment's, without what
    // makes it one.)
    cursor.setPosition(qBound(0, m_start != m_end ? qMin(m_start + 1, m_end) : m_cursor, last));
    return Attachments::bare(cursor.charFormat());
}

QTextBlockFormat Editor::blockFormat() const
{
    QTextDocument *document = text_();
    if (!document)
        return {};
    return document->findBlock(m_start != m_end ? m_start : m_cursor).blockFormat();
}

bool Editor::bold() const { return isBold(charFormat()); }
bool Editor::italic() const { return charFormat().fontItalic(); }
bool Editor::underline() const { return Links::own(charFormat()).fontUnderline(); }
bool Editor::strike() const { return charFormat().fontStrikeOut(); }
int Editor::weight() const { return charFormat().fontWeight(); }

QString Editor::family() const
{
    const QTextDocument *document = text_();
    return document ? familyOf(charFormat(), document) : QString();
}

qreal Editor::size() const
{
    const QTextDocument *document = text_();
    return document ? sizeOf(charFormat(), document) : 0;
}

QColor Editor::color() const
{
    const QTextCharFormat format = Links::own(charFormat());
    return format.hasProperty(QTextFormat::ForegroundBrush) ? format.foreground().color() : QColor();
}

QColor Editor::highlight() const
{
    const QTextCharFormat format = charFormat();
    return format.hasProperty(QTextFormat::BackgroundBrush) ? format.background().color() : QColor();
}

QString Editor::alignment() const { return alignmentName(blockFormat().alignment()); }
qreal Editor::spacing() const { return Para::linesOf(blockFormat()).multiple; }
QString Editor::mark() const { return charFormat().stringProperty(Type::Mark); }
qreal Editor::leftIndent() const { return blockFormat().leftMargin(); }
qreal Editor::firstIndent() const { return blockFormat().textIndent(); }
qreal Editor::rightIndent() const { return blockFormat().rightMargin(); }

QString Editor::listMarker() const
{
    const QTextDocument *document = text_();
    if (!document)
        return {};
    const QTextList *list = document->findBlock(m_start != m_end ? m_start : m_cursor).textList();
    return list ? markerOf(list->format()) : QString();
}

QVariantList Editor::tabs() const
{
    QVariantList positions;
    const QList<QTextOption::Tab> tabs = blockFormat().tabPositions();
    for (const QTextOption::Tab &tab : tabs)
        positions << tab.position;
    return positions;
}

void Editor::changeChars(const std::function<void(QTextCharFormat &)> &change)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    // (A link's characters are changed as they are without it: its look
    // stays the link's.)
    const auto changed = [&](QTextCharFormat format) {
        const QString link = Links::of(format);
        format = Links::own(format);
        change(format);
        Type::lay(format, document);
        return Links::made(format, link, m_dark);
    };
    if (m_start == m_end) {
        const QTextCharFormat format = changed(charFormat());
        m_pendingLink.clear();
        m_pending = format;
        m_pendingAt = m_cursor;
        // An empty paragraph takes it as its own: what is typed there
        // gets its format from the paragraph.
        const QTextBlock block = document->findBlock(m_cursor);
        if (block.isValid() && block.length() <= 1) {
            QTextCharFormat own = Links::own(format);
            own.clearProperty(QTextFormat::BackgroundBrush);
            own.clearProperty(Type::Mark);
            m_loading = true;
            QTextCursor(block).setBlockCharFormat(own);
            m_loading = false;
            kitRedrawTables(document);
        }
        m_changed.start();
        return;
    }
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    QList<QTextBlock> bare;
    for (QTextBlock block = document->findBlock(m_start); block.isValid() && block.position() < m_end; block = block.next()) {
        if (block.length() <= 1)
            bare.append(block);
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            const int from = qMax(fragment.position(), m_start), to = qMin(fragment.position() + fragment.length(), m_end);
            if (from >= to)
                continue;
            pieces.append({from, to, changed(fragment.charFormat())});
        }
    }
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
    for (const QTextBlock &block : std::as_const(bare)) {
        QTextCharFormat format = Links::own(block.charFormat());
        change(format);
        Type::lay(format, document);
        format.clearProperty(QTextFormat::BackgroundBrush);
        format.clearProperty(Type::Mark);
        QTextCursor(block).setBlockCharFormat(format);
    }
    cursor.endEditBlock();
    m_changed.start();
}

void Editor::changeBlocks(const std::function<void(QTextBlockFormat &)> &change)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    const int from = m_start != m_end ? m_start : m_cursor;
    // A selection that ends where a paragraph begins doesn't take it in.
    const int to = m_start != m_end ? m_end - 1 : m_cursor;
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    for (QTextBlock block = document->findBlock(from); block.isValid() && block.position() <= to; block = block.next()) {
        QTextBlockFormat format = block.blockFormat();
        change(format);
        QTextCursor(block).setBlockFormat(format);
    }
    cursor.endEditBlock();
    m_changed.start();
}

void Editor::setBold(bool on)
{
    if (m_readOnly)
        return;
    changeChars([on](QTextCharFormat &format) { format.setFontWeight(on ? QFont::Bold : QFont::Normal); });
}

void Editor::setItalic(bool on)
{
    if (m_readOnly)
        return;
    changeChars([on](QTextCharFormat &format) { format.setFontItalic(on); });
}

void Editor::setUnderline(bool on)
{
    if (m_readOnly)
        return;
    changeChars([on](QTextCharFormat &format) { format.setFontUnderline(on); });
}

void Editor::setStrike(bool on)
{
    if (m_readOnly)
        return;
    changeChars([on](QTextCharFormat &format) { format.setFontStrikeOut(on); });
}

void Editor::setFamily(const QString &family)
{
    if (m_readOnly)
        return;
    changeChars([&family](QTextCharFormat &format) { format.setFontFamilies({family}); });
}

void Editor::setStyle(int weight, bool italic)
{
    if (m_readOnly)
        return;
    changeChars([weight, italic](QTextCharFormat &format) {
        format.setFontWeight(weight);
        format.setFontItalic(italic);
    });
}

void Editor::setSize(qreal size)
{
    if (m_readOnly)
        return;
    if (size < 1 || size > 2000)
        return;
    changeChars([size](QTextCharFormat &format) { format.setFontPointSize(size); });
}

void Editor::bigger(qreal by)
{
    if (m_readOnly || !std::isfinite(by))
        return;
    const QTextDocument *document = text_();
    if (!document)
        return;
    changeChars([by, document](QTextCharFormat &format) { format.setFontPointSize(qBound(1.0, sizeOf(format, document) + by, 2000.0)); });
}

void Editor::setColor(const QString &name)
{
    if (m_readOnly)
        return;
    const QColor color = shown(name.isEmpty() ? QColor() : QColor(name));
    changeChars([&color](QTextCharFormat &format) {
        if (color.isValid())
            format.setForeground(color);
        else
            format.clearProperty(QTextFormat::ForegroundBrush);
    });
}

void Editor::setHighlight(const QString &name)
{
    if (m_readOnly)
        return;
    const QColor color = shown(name.isEmpty() ? QColor() : QColor(name));
    changeChars([&color](QTextCharFormat &format) {
        if (color.isValid())
            format.setBackground(color);
        else
            format.clearProperty(QTextFormat::BackgroundBrush);
    });
}

void Editor::setAlignment(const QString &alignment)
{
    if (m_readOnly)
        return;
    changeBlocks([&alignment](QTextBlockFormat &format) { format.setAlignment(alignmentOf(alignment)); });
}

void Editor::setSpacing(qreal spacing)
{
    if (m_readOnly)
        return;
    if (spacing < 0.5 || spacing > 10)
        return;
    changeBlocks([spacing](QTextBlockFormat &format) {
        Para::Lines lines = Para::linesOf(format);
        lines.multiple = spacing;
        Para::setLines(format, lines);
    });
}

// Format ▸ Text ▸ Spacing…: the paragraph's lines (Para) and the room
// before and after it, in points.
QVariantMap Editor::lineOptions() const
{
    const QTextBlockFormat format = blockFormat();
    const Para::Lines lines = Para::linesOf(format);
    return {{QStringLiteral("multiple"), lines.multiple}, {QStringLiteral("least"), lines.least}, {QStringLiteral("most"), lines.most},
            {QStringLiteral("leading"), lines.leading}, {QStringLiteral("before"), format.topMargin()}, {QStringLiteral("after"), format.bottomMargin()}};
}

void Editor::setLineOptions(const QVariantMap &options)
{
    if (m_readOnly)
        return;
    Para::Lines lines;
    lines.multiple = qBound(0.5, options.value(QStringLiteral("multiple"), 1.0).toDouble(), 100.0);
    lines.least = qBound(0.0, options.value(QStringLiteral("least")).toDouble(), 1000.0);
    lines.most = qBound(0.0, options.value(QStringLiteral("most")).toDouble(), 1000.0);
    lines.leading = qBound(-1000.0, options.value(QStringLiteral("leading")).toDouble(), 1000.0);
    const qreal before = qBound(0.0, options.value(QStringLiteral("before")).toDouble(), 1000.0);
    const qreal after = qBound(0.0, options.value(QStringLiteral("after")).toDouble(), 1000.0);
    changeBlocks([&](QTextBlockFormat &format) {
        Para::setLines(format, lines);
        format.setTopMargin(before);
        format.setBottomMargin(after);
    });
}

// Format ▸ Font ▸ Highlight: a highlighter's color scheme on the
// selection (or on what is typed next); none takes it off.
void Editor::setMark(const QString &scheme)
{
    if (m_readOnly)
        return;
    const QString mark = Type::isScheme(scheme) ? scheme : QString();
    changeChars([&mark](QTextCharFormat &format) {
        if (mark.isEmpty())
            format.clearProperty(Type::Mark);
        else
            format.setProperty(Type::Mark, mark);
    });
}

QColor Editor::accent() const { return Type::accentInk; }

void Editor::setAccent(const QColor &accent)
{
    if (!accent.isValid() || accent.rgb() == Type::accentInk.rgb())
        return;
    Type::accentInk = QColor(accent.rgb());
    // (What is highlighted in the accent's scheme shows in the new one.)
    if (text_())
        recolor(m_dark);
    Q_EMIT formatChanged();
}

// Where the highlighter's fills go, for the stretch of the document
// between `top` and `bottom`: for each line's part of each highlighted
// run { x, y, width, height, color }, as AppKit draws one: the words' own
// box and 1.7 points more each side, the line's whole height.
QVariantList Editor::marks(qreal top, qreal bottom) const
{
    QVariantList out;
    const QTextDocument *document = text_();
    if (!document)
        return out;
    const QAbstractTextDocumentLayout *layout = document->documentLayout();
    const int first = layout->hitTest(QPointF(document->documentMargin() + 1, qMax(0.0, top)), Qt::FuzzyHit);
    for (QTextBlock block = document->findBlock(qMax(0, first)); block.isValid(); block = block.next()) {
        const QRectF bounds = layout->blockBoundingRect(block);
        if (bounds.top() > bottom && !QTextCursor(block).currentTable())
            break;
        const QTextLayout *lines = block.layout();
        if (!lines || lines->lineCount() == 0 || bounds.bottom() < top)
            continue;
        int from = -1, to = -1;
        QString scheme;
        const auto flush = [&] {
            for (int i = 0; from >= 0 && i < lines->lineCount(); ++i) {
                const QTextLine line = lines->lineAt(i);
                const int a = qMax(from, line.textStart()), b = qMin(to, line.textStart() + line.textLength());
                if (a >= b)
                    continue;
                const qreal x0 = line.cursorToX(a), x1 = line.cursorToX(b);
                out << QVariantMap{{QStringLiteral("x"), bounds.left() + qMin(x0, x1) - 1.7}, {QStringLiteral("y"), bounds.top() + line.y()},
                                   {QStringLiteral("width"), qAbs(x1 - x0) + 3.4}, {QStringLiteral("height"), line.height()},
                                   {QStringLiteral("color"), Type::marker(scheme, m_dark).fill}};
            }
            from = to = -1;
        };
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            if (!fragment.isValid())
                continue;
            const QString mark = fragment.charFormat().stringProperty(Type::Mark);
            const int start = fragment.position() - block.position();
            if (mark != scheme || start != to)
                flush();
            scheme = mark;
            if (mark.isEmpty())
                continue;
            if (from < 0)
                from = start;
            to = start + fragment.length();
        }
        flush();
    }
    return out;
}

void Editor::setIndents(qreal left, qreal first, qreal right)
{
    if (m_readOnly)
        return;
    changeBlocks([=](QTextBlockFormat &format) {
        format.setLeftMargin(qMax(0.0, left));
        format.setTextIndent(qMax(-qMax(0.0, left), first));
        format.setRightMargin(qMax(0.0, right));
    });
}

void Editor::setTabs(const QVariantList &tabs)
{
    if (m_readOnly)
        return;
    QVariantList sorted = tabs;
    std::sort(sorted.begin(), sorted.end(), [](const QVariant &a, const QVariant &b) { return a.toDouble() < b.toDouble(); });
    changeBlocks([&sorted](QTextBlockFormat &format) { format.setTabPositions(tabsOf(sorted)); });
}

// Format ▸ Font ▸ Baseline: Superscript (1), Subscript (-1), or Use
// Default (0), which takes any raising away too, as AppKit's does.
void Editor::script(int by)
{
    if (m_readOnly)
        return;
    changeChars([by](QTextCharFormat &format) {
        format.clearProperty(QTextFormat::TextVerticalAlignment);
        if (by == 0) {
            format.clearProperty(Type::Script);
            format.clearProperty(Type::Rise);
        } else {
            format.setProperty(Type::Script, by > 0 ? 1 : -1);
        }
    });
}

// Format ▸ Font ▸ Kern: "default" (the font's own), "none", "tighten"
// or "loosen": a 72nd of the size, to the hundredth of a point, as
// AppKit steps it. The room is after each letter: a selection's last
// letter is left as it was, as AppKit leaves it.
void Editor::kern(const QString &how)
{
    if (m_readOnly)
        return;
    const QTextDocument *document = text_();
    if (!document)
        return;
    const int end = m_end;
    const bool steps = how == QLatin1String("tighten") || how == QLatin1String("loosen");
    if (steps && m_end - m_start > 1)
        m_end -= 1;
    changeChars([&how, document](QTextCharFormat &format) {
        if (how == QLatin1String("default")) {
            Type::setKern(format, false, 0);
        } else if (how == QLatin1String("none")) {
            Type::setKern(format, true, 0);
        } else {
            qreal now = 0;
            Type::kern(format, &now);
            const qreal step = std::floor(sizeOf(format, document) * 100 / 72) / 100;
            now = std::round((now + (how == QLatin1String("tighten") ? -step : step)) * 100) / 100;
            Type::setKern(format, !qFuzzyIsNull(now), now);
        }
    });
    m_end = end;
}

// Format ▸ Font ▸ Ligatures: "default", "none" or "all".
void Editor::ligatures(const QString &how)
{
    if (m_readOnly)
        return;
    changeChars([&how](QTextCharFormat &format) {
        if (how == QLatin1String("default"))
            format.clearProperty(Type::Ligature);
        else
            format.setProperty(Type::Ligature, how == QLatin1String("none") ? 0 : 2);
    });
}

// Format ▸ Font ▸ Copy Style and Paste Style: the characters' whole
// format where the selection begins, kept for as long as the program
// runs and given to any window's selection; Format ▸ Text ▸ Copy Ruler
// and Paste Ruler: the paragraph's alignment, indents, tab stops, line
// height and direction.
namespace
{
QTextCharFormat copiedStyle;
bool styleCopied = false;
QTextBlockFormat copiedRuler;
bool rulerCopied = false;
const int rulerProperties[] = {QTextFormat::BlockAlignment, QTextFormat::BlockLeftMargin, QTextFormat::BlockRightMargin, QTextFormat::TextIndent,
                               QTextFormat::TabPositions, QTextFormat::LineHeight, QTextFormat::LineHeightType, QTextFormat::LayoutDirection,
                               QTextFormat::BlockTopMargin, QTextFormat::BlockBottomMargin,
                               Para::Multiple, Para::Least, Para::Most, Para::Leading};
}

void Editor::copyStyle()
{
    copiedStyle = Links::own(charFormat());
    // (As it is on paper: another window may show colors otherwise.)
    for (const int property : {int(QTextFormat::ForegroundBrush), int(QTextFormat::BackgroundBrush)}) {
        if (copiedStyle.hasProperty(property))
            copiedStyle.setProperty(property, QBrush(stored(copiedStyle.brushProperty(property).color())));
    }
    styleCopied = true;
}

void Editor::pasteStyle()
{
    if (m_readOnly)
        return;
    if (!styleCopied)
        return;
    QTextCharFormat style = copiedStyle;
    for (const int property : {int(QTextFormat::ForegroundBrush), int(QTextFormat::BackgroundBrush)}) {
        if (style.hasProperty(property))
            style.setProperty(property, QBrush(shown(style.brushProperty(property).color())));
    }
    changeChars([&style](QTextCharFormat &format) {
        // (What makes a character an attachment stays its own.)
        QTextCharFormat next = style;
        for (const int property : {int(Attachments::Id), int(Attachments::Name), int(QTextFormat::ObjectType)}) {
            if (format.hasProperty(property))
                next.setProperty(property, format.property(property));
        }
        format = next;
    });
}

void Editor::copyRuler()
{
    copiedRuler = blockFormat();
    rulerCopied = true;
}

void Editor::pasteRuler()
{
    if (m_readOnly)
        return;
    if (!rulerCopied)
        return;
    changeBlocks([](QTextBlockFormat &format) {
        for (const int property : rulerProperties) {
            if (copiedRuler.hasProperty(property))
                format.setProperty(property, copiedRuler.property(property));
            else
                format.clearProperty(property);
        }
    });
}

// Format ▸ Font ▸ Styles…
QVariantMap Editor::styleOf(const QTextCharFormat &format) const
{
    QVariantMap style = runOf(QString(), Links::own(format), text_());
    style.remove(QStringLiteral("text"));
    for (const QString &key : {QStringLiteral("color"), QStringLiteral("background")}) {
        const QString name = style.value(key).toString();
        if (m_dark && !name.isEmpty())
            style[key] = stored(QColor(name)).name();
    }
    return style;
}

QVariantList Editor::styles() const
{
    QVariantList all;
    const QTextDocument *document = text_();
    if (!document)
        return all;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            if (!fragment.isValid() || Attachments::is(fragment.charFormat()))
                continue;
            const QVariantMap style = styleOf(fragment.charFormat());
            if (!all.contains(QVariant(style)))
                all.append(style);
        }
    }
    if (all.isEmpty())
        all.append(styleOf(charFormat()));
    return all;
}

QVariantMap Editor::styleHere() const
{
    return styleOf(charFormat());
}

void Editor::applyStyle(const QVariantMap &style, bool whole, const QVariantMap &ruler)
{
    if (m_readOnly)
        return;
    QTextDocument *document = text_();
    if (!document)
        return;
    // (One step for Undo, which leaves the caret where this began.)
    QTextCursor both(document);
    both.setPosition(qBound(0, m_start, document->characterCount() - 1));
    both.beginEditBlock();
    changeChars([&](QTextCharFormat &format) {
        const QVariantMap own = styleOf(format);
        QVariantMap next = whole ? style : own;
        if (!whole)
            next.insert(style);
        for (const QString &key : {QStringLiteral("family"), QStringLiteral("size"), QStringLiteral("bold"), QStringLiteral("italic")}) {
            if (!next.contains(key))
                next[key] = own.value(key);
        }
        QTextCharFormat made = dressed(formatOf(next, document));
        // (What makes a character an attachment stays its own.)
        for (const int property : {int(Attachments::Id), int(Attachments::Name), int(QTextFormat::ObjectType)}) {
            if (format.hasProperty(property))
                made.setProperty(property, format.property(property));
        }
        format = made;
    });
    if (!ruler.isEmpty())
        applyRuler(ruler);
    both.endEditBlock();
}

QVariantMap Editor::nextInStyle(const QVariantMap &style, int from) const
{
    const QTextDocument *document = text_();
    if (!document)
        return {};
    // Every stretch in it, one after another where they touch.
    QList<QPair<int, int>> found;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            if (!fragment.isValid() || Attachments::is(fragment.charFormat()) || styleOf(fragment.charFormat()) != style)
                continue;
            const int start = fragment.position(), end = start + fragment.length();
            // (A paragraph's end between two of them is theirs too.)
            if (!found.isEmpty() && (found.last().second == start || (found.last().second + 1 == start && start == block.position())))
                found.last().second = end;
            else
                found.append({start, end});
        }
    }
    if (found.isEmpty())
        return {};
    // The first that begins at or after `from`; none: the first of all.
    QPair<int, int> hit = found.first();
    for (const QPair<int, int> &each : std::as_const(found)) {
        if (each.first >= from) {
            hit = each;
            break;
        }
    }
    return {{QStringLiteral("start"), hit.first}, {QStringLiteral("end"), hit.second}};
}

QVariantMap Editor::nextInStyleMatching(const QVariantMap &style, int from, const QVariantMap &options) const
{
    const QTextDocument *document = text_();
    if (!document)
        return {};
    const bool byFontFamily = options.value(QStringLiteral("byFontFamily"), true).toBool();
    const bool byFont = options.value(QStringLiteral("byFont"), true).toBool();
    const bool byStyle = options.value(QStringLiteral("byStyle"), true).toBool();
    const bool byRuler = options.value(QStringLiteral("byRuler"), false).toBool();
    if (!byFontFamily && !byFont && !byStyle && !byRuler)
        return {};

    const bool withinSel = options.value(QStringLiteral("withinSelection"), false).toBool();
    const int scopeStart = withinSel ? qMax(0, options.value(QStringLiteral("scopeStart"), 0).toInt()) : 0;
    const int scopeEnd = withinSel ? qMax(scopeStart, options.value(QStringLiteral("scopeEnd"), 0).toInt()) : document->characterCount();
    if (withinSel && scopeEnd <= scopeStart)
        return {};

    const QVariantMap targetRuler = options.value(QStringLiteral("ruler")).toMap();

    auto rulerForBlock = [](const QTextBlockFormat &format) -> QVariantMap {
        QVariantMap props;
        for (const int property : {int(QTextFormat::BlockAlignment), int(QTextFormat::LineHeightType), int(QTextFormat::LayoutDirection)}) {
            if (format.hasProperty(property))
                props[QString::number(property)] = format.intProperty(property);
        }
        for (const int property : {int(QTextFormat::BlockLeftMargin), int(QTextFormat::BlockRightMargin), int(QTextFormat::TextIndent), int(QTextFormat::LineHeight),
                                   int(QTextFormat::BlockTopMargin), int(QTextFormat::BlockBottomMargin), int(Para::Multiple), int(Para::Least), int(Para::Most), int(Para::Leading)}) {
            if (format.hasProperty(property))
                props[QString::number(property)] = format.doubleProperty(property);
        }
        QVariantList stops;
        const QList<QTextOption::Tab> tabs = format.tabPositions();
        for (const QTextOption::Tab &tab : tabs)
            stops.append(tab.position);
        return {{QStringLiteral("props"), props}, {QStringLiteral("tabs"), stops}};
    };

    QList<QPair<int, int>> found;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        const QVariantMap blockRuler = byRuler ? rulerForBlock(block.blockFormat()) : QVariantMap();
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            if (!fragment.isValid() || Attachments::is(fragment.charFormat()))
                continue;
            const int fStart = qMax(fragment.position(), scopeStart);
            const int fEnd = qMin(fragment.position() + fragment.length(), scopeEnd);
            if (fEnd <= fStart)
                continue;
            const QVariantMap candStyle = styleOf(fragment.charFormat());
            if (!ambrosia::textedit::styleMatchesCriteria(candStyle, style, blockRuler, targetRuler, byFontFamily, byFont, byStyle, byRuler))
                continue;
            if (!found.isEmpty() && (found.last().second == fStart || (found.last().second + 1 == fStart && fStart == block.position())))
                found.last().second = fEnd;
            else
                found.append({fStart, fEnd});
        }
    }
    if (found.isEmpty())
        return {};
    QPair<int, int> hit = found.first();
    for (const QPair<int, int> &each : std::as_const(found)) {
        if (each.first >= from) {
            hit = each;
            break;
        }
    }
    return {{QStringLiteral("start"), hit.first}, {QStringLiteral("end"), hit.second}};
}

QVariantMap Editor::parseRulerMarker(const QString &raw, bool isMetric, qreal maxPoints) const
{
    const auto res = ambrosia::textedit::parseRulerMarkerPosition(raw, isMetric, double(maxPoints));
    return {
        {QStringLiteral("ok"), res.ok},
        {QStringLiteral("points"), res.points},
        {QStringLiteral("error"), res.error},
    };
}

QString Editor::shownName(const QString &stored)
{
    const QColor color(stored);
    return color.isValid() ? shown(color).name() : QString();
}

namespace
{
const int rulerWhole[] = {QTextFormat::BlockAlignment, QTextFormat::LineHeightType, QTextFormat::LayoutDirection};
const int rulerMeasures[] = {QTextFormat::BlockLeftMargin, QTextFormat::BlockRightMargin, QTextFormat::TextIndent, QTextFormat::LineHeight,
                             QTextFormat::BlockTopMargin, QTextFormat::BlockBottomMargin, Para::Multiple, Para::Least, Para::Most, Para::Leading};
}

QVariantMap Editor::rulerHere() const
{
    const QTextBlockFormat format = blockFormat();
    QVariantMap props;
    for (const int property : rulerWhole) {
        if (format.hasProperty(property))
            props[QString::number(property)] = format.intProperty(property);
    }
    for (const int property : rulerMeasures) {
        if (format.hasProperty(property))
            props[QString::number(property)] = format.doubleProperty(property);
    }
    QVariantList stops;
    const QList<QTextOption::Tab> tabs = format.tabPositions();
    for (const QTextOption::Tab &tab : tabs)
        stops.append(tab.position);
    // As AppKit says a ruler: how it is aligned, and its line height in
    // times (none set: 0.0).
    const Qt::Alignment aligned = format.alignment() & Qt::AlignHorizontal_Mask;
    const QString said = (aligned & Qt::AlignHCenter ? QStringLiteral("Centered") : aligned & Qt::AlignRight ? QStringLiteral("Right aligned")
                          : aligned & Qt::AlignJustify ? QStringLiteral("Justified") : QStringLiteral("Left aligned"))
        + QStringLiteral(", Spacing ") + QString::number(format.doubleProperty(Para::Multiple), 'f', 1) + QStringLiteral("×");
    return {{QStringLiteral("props"), props}, {QStringLiteral("tabs"), stops}, {QStringLiteral("said"), said}};
}

void Editor::applyRuler(const QVariantMap &ruler)
{
    if (m_readOnly)
        return;
    const QVariantMap props = ruler.value(QStringLiteral("props")).toMap();
    const bool stops = ruler.contains(QStringLiteral("tabs"));
    const QList<QTextOption::Tab> tabs = tabsOf(ruler.value(QStringLiteral("tabs")).toList());
    changeBlocks([&](QTextBlockFormat &format) {
        for (const int property : rulerWhole) {
            const QVariant value = props.value(QString::number(property));
            if (value.isValid())
                format.setProperty(property, value.toInt());
            else
                format.clearProperty(property);
        }
        for (const int property : rulerMeasures) {
            const QVariant value = props.value(QString::number(property));
            if (value.isValid())
                format.setProperty(property, value.toDouble());
            else
                format.clearProperty(property);
        }
        if (stops)
            format.setTabPositions(tabs);
    });
}

// Edit ▸ Insert: a line's end inside the paragraph ("line"), a new
// paragraph, or one that begins a new page ("page": a Mac keeps a page
// break as a character; here it is the paragraph after it).
void Editor::insertBreak(const QString &kind)
{
    if (m_readOnly)
        return;
    QTextDocument *document = text_();
    if (!document)
        return;
    QTextCursor cursor(document);
    cursor.setPosition(m_start);
    cursor.setPosition(m_end, QTextCursor::KeepAnchor);
    if (kind == QLatin1String("line")) {
        cursor.insertText(QString(QChar(QChar::LineSeparator)));
        return;
    }
    // (Not settle()'s to undo: see there.)
    const bool loading = m_loading;
    m_loading = true;
    cursor.beginEditBlock();
    cursor.removeSelectedText();
    QTextBlockFormat format = cursor.blockFormat();
    const bool inTable = Tables::at(document, cursor.position()) != nullptr;
    if (kind == QLatin1String("page") && !inTable)
        format.setPageBreakPolicy(QTextFormat::PageBreak_AlwaysBefore);
    else
        format.clearProperty(QTextFormat::PageBreakPolicy);
    format.clearProperty(Tables::Helper);
    cursor.insertBlock(format);
    cursor.endEditBlock();
    m_loading = loading;
    kitRedrawTables(document);
    layTables();
    m_changed.start();
    Q_EMIT pagesChanged();
}

// Format ▸ Text ▸ Writing Direction. A paragraph's: "rtl", "ltr" or
// nothing for the text's own; one set right to left that stood at the
// left stands at the right, as AppKit moves it, and back.
QString Editor::direction() const
{
    const QTextBlockFormat format = blockFormat();
    if (!format.hasProperty(QTextFormat::LayoutDirection) || format.layoutDirection() == Qt::LayoutDirectionAuto)
        return {};
    return format.layoutDirection() == Qt::RightToLeft ? QStringLiteral("rtl") : QStringLiteral("ltr");
}

void Editor::setDirection(const QString &direction)
{
    if (m_readOnly)
        return;
    changeBlocks([&direction](QTextBlockFormat &format) {
        const bool was = format.layoutDirection() == Qt::RightToLeft, rtl = direction == QLatin1String("rtl");
        if (direction.isEmpty())
            format.clearProperty(QTextFormat::LayoutDirection);
        else
            format.setLayoutDirection(rtl ? Qt::RightToLeft : Qt::LeftToRight);
        const QString side = alignmentName(format.alignment());
        if (rtl && !was && side == QLatin1String("left"))
            format.setAlignment(alignmentOf(QStringLiteral("right")));
        else if (!rtl && was && side == QLatin1String("right"))
            format.setAlignment(alignmentOf(QStringLiteral("left")));
    });
}

// The selection's: the marks Unicode has for it put round the selection
// (which is how a Mac's RTF keeps it too); nothing takes them away.
namespace
{
bool isEmbedding(QChar ch)
{
    return ch.unicode() >= 0x202a && ch.unicode() <= 0x202e;
}
}

QString Editor::textDirection() const
{
    const QTextDocument *document = text_();
    if (!document || m_start <= 0)
        return {};
    const QChar before = document->characterAt(m_start - 1), first = document->characterAt(m_start);
    const QChar mark = isEmbedding(first) ? first : before;
    return mark.unicode() == 0x202b ? QStringLiteral("rtl") : mark.unicode() == 0x202a ? QStringLiteral("ltr") : QString();
}

QVariantMap Editor::setTextDirection(const QString &direction)
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    if (!document || m_start == m_end)
        return {};
    // The selection, and the marks standing right at its ends.
    int from = m_start, to = m_end;
    while (from > 0 && (document->characterAt(from - 1).unicode() == 0x202a || document->characterAt(from - 1).unicode() == 0x202b))
        --from;
    while (to < document->characterCount() - 1 && document->characterAt(to).unicode() == 0x202c)
        ++to;
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    int length = 0;
    for (int at = to - 1; at >= from; --at) {
        if (isEmbedding(document->characterAt(at))) {
            cursor.setPosition(at);
            cursor.deleteChar();
        } else {
            ++length;
        }
    }
    int start = from;
    if (!direction.isEmpty()) {
        cursor.setPosition(from + length);
        QTextCharFormat format = cursor.charFormat();
        cursor.insertText(QString(QChar(0x202c)), format);
        cursor.setPosition(from);
        cursor.setPosition(from + 1, QTextCursor::KeepAnchor);
        format = cursor.charFormat();
        cursor.setPosition(from);
        cursor.insertText(QString(QChar(direction == QLatin1String("rtl") ? 0x202b : 0x202a)), format);
        start = from + 1;
    }
    cursor.endEditBlock();
    return {{QStringLiteral("start"), start}, {QStringLiteral("end"), start + length}};
}

// Edit ▸ Find ▸ Select Line…: "12", "3-5", or "+2" and "-2" from where
// the cursor is, a line being a paragraph, as a Mac's TextEdit counts
// them; the lines with what ends them: { start, end }, or nothing when
// there is no such line.
QVariantMap Editor::lineRange(const QString &said) const
{
    const QTextDocument *document = text_();
    static const QRegularExpression pattern(QStringLiteral("^\\s*([+-]?)\\s*(\\d+)\\s*(?:-\\s*(\\d+))?\\s*$"));
    const QRegularExpressionMatch match = pattern.match(said);
    if (!document || !match.hasMatch())
        return {};
    if (m_largeMode) {
        const QString full = m_before + m_windowShadow + m_after;
        QList<int> starts;
        starts.append(0);
        const int len = int(full.size());
        for (int i = 0; i < len; ++i) {
            if (full.at(i) == QLatin1Char('\n'))
                starts.append(i + 1);
        }
        const int globalStart = int(m_before.size()) + m_start;
        auto it = std::upper_bound(starts.cbegin(), starts.cend(), globalStart);
        const int here = qMax(0, int(it - starts.cbegin()) - 1);
        const QString sign = match.captured(1);
        qint64 first = match.captured(2).toLongLong(), last = match.captured(3).isEmpty() ? -1 : match.captured(3).toLongLong();
        if (sign == QLatin1String("+"))
            first = here + 1 + first;
        else if (sign == QLatin1String("-"))
            first = here + 1 - first;
        if (last < 0 || !sign.isEmpty())
            last = first;
        if (first < 1 || last < first || last > starts.size())
            return {};
        const int sPos = starts.at(int(first - 1));
        const int ePos = (last < starts.size()) ? starts.at(int(last)) : len;
        return {{QStringLiteral("start"), sPos}, {QStringLiteral("end"), ePos}};
    }
    QList<QTextBlock> lines;
    int here = 0;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        if (Tables::isHelper(block))
            continue;
        if (block.contains(m_start))
            here = lines.size();
        lines.append(block);
    }
    const QString sign = match.captured(1);
    qint64 first = match.captured(2).toLongLong(), last = match.captured(3).isEmpty() ? -1 : match.captured(3).toLongLong();
    if (sign == QLatin1String("+"))
        first = here + 1 + first;
    else if (sign == QLatin1String("-"))
        first = here + 1 - first;
    if (last < 0 || !sign.isEmpty())
        last = first;
    if (first < 1 || last < first || last > lines.size())
        return {};
    const QTextBlock from = lines.at(first - 1), to = lines.at(last - 1);
    return {{QStringLiteral("start"), from.position()},
            {QStringLiteral("end"), qMin(to.position() + to.length(), document->characterCount() - 1)}};
}

void Editor::setList(const QString &marker)
{
    if (m_readOnly)
        return;
    QTextDocument *document = text_();
    if (!document)
        return;
    const int from = m_start != m_end ? m_start : m_cursor;
    const int to = m_start != m_end ? m_end - 1 : m_cursor;
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    if (marker.isEmpty()) {
        for (QTextBlock block = document->findBlock(from); block.isValid() && block.position() <= to; block = block.next()) {
            if (QTextList *list = block.textList()) {
                list->remove(block);
                QTextBlockFormat format = block.blockFormat();
                format.setIndent(0);
                QTextCursor(block).setBlockFormat(format);
            }
        }
    } else if (QTextList *list = document->findBlock(from).textList()) {
        // In a list already: the whole list changes its marker (and
        // keeps what is written round it, where it said).
        QTextListFormat format = list->format();
        dressList(format, marker, format.stringProperty(Lists::Prefix), format.hasProperty(Lists::Suffix), format.stringProperty(Lists::Suffix),
                  format.boolProperty(Lists::Prepend));
        list->setFormat(format);
    } else {
        QTextListFormat format;
        dressList(format, marker, QString(), false, QString(), false);
        format.setIndent(1);
        cursor.setPosition(from);
        cursor.setPosition(to, QTextCursor::KeepAnchor);
        // The list's own inset stands in for the paragraphs' indents.
        QTextBlockFormat flat;
        flat.setLeftMargin(0);
        flat.setTextIndent(0);
        cursor.mergeBlockFormat(flat);
        cursor.createList(format);
    }
    numberLists([] {});
    cursor.endEditBlock();
    m_changed.start();
}

// Format ▸ List…: the list the selection begins in: { marker ("": no
// list), prefix, suffix, start, prepend, level (from 0) }.
QVariantMap Editor::listOptions() const
{
    const QTextDocument *document = text_();
    const QTextList *list = document ? document->findBlock(m_start != m_end ? m_start : m_cursor).textList() : nullptr;
    if (!list)
        return {{QStringLiteral("marker"), QString()}, {QStringLiteral("prefix"), QString()}, {QStringLiteral("suffix"), QString()},
                {QStringLiteral("start"), 1}, {QStringLiteral("prepend"), false}, {QStringLiteral("level"), 0}};
    const QTextListFormat format = list->format();
    const QString marker = markerOf(format);
    return {{QStringLiteral("marker"), marker}, {QStringLiteral("prefix"), format.stringProperty(Lists::Prefix)},
            {QStringLiteral("suffix"), format.hasProperty(Lists::Suffix) ? format.stringProperty(Lists::Suffix)
                                                                         : numbered(marker) ? QStringLiteral(".") : QString()},
            {QStringLiteral("start"), format.start()}, {QStringLiteral("prepend"), format.boolProperty(Lists::Prepend)},
            {QStringLiteral("level"), qMax(0, format.indent() - 1)}};
}

// The same given: the selection's paragraphs made a list so (the whole
// list, where the selection begins in one); no marker: no list.
void Editor::setListOptions(const QVariantMap &options)
{
    if (m_readOnly)
        return;
    QTextDocument *document = text_();
    if (!document)
        return;
    const QString marker = options.value(QStringLiteral("marker")).toString();
    if (marker.isEmpty()) {
        setList(QString());
        return;
    }
    const int from = m_start != m_end ? m_start : m_cursor;
    const int to = m_start != m_end ? m_end - 1 : m_cursor;
    const auto dress = [&](QTextListFormat &format) {
        dressList(format, marker, options.value(QStringLiteral("prefix")).toString(), true, options.value(QStringLiteral("suffix")).toString(),
                  options.value(QStringLiteral("prepend")).toBool());
        format.setStart(qBound(1, options.value(QStringLiteral("start"), 1).toInt(), 10000));
        if (format.boolProperty(Lists::Prepend))
            m_prepends = true;
    };
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    if (QTextList *list = document->findBlock(from).textList()) {
        QTextListFormat format = list->format();
        dress(format);
        list->setFormat(format);
    } else {
        QTextListFormat format;
        dress(format);
        format.setIndent(1);
        cursor.setPosition(from);
        cursor.setPosition(to, QTextCursor::KeepAnchor);
        QTextBlockFormat flat;
        flat.setLeftMargin(0);
        flat.setTextIndent(0);
        cursor.mergeBlockFormat(flat);
        cursor.createList(format);
    }
    numberLists([] {});
    cursor.endEditBlock();
    m_changed.start();
}

// A list whose items are written with the marker of the item they are
// under first ("Prepend enclosing list marker": 2.1, 2.2 under 2.) has
// that marker as its numbers' prefix, which Qt draws; said anew whenever
// the lists may have changed. `before`: called before any change.
void Editor::numberLists(const std::function<void()> &before)
{
    QTextDocument *document = text_();
    if (!document || !m_prepends)
        return;
    // The marker of the item last seen at each depth.
    QHash<int, QString> over;
    QSet<QTextList *> seen;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        QTextList *list = block.textList();
        if (!list)
            continue;
        QTextListFormat format = list->format();
        const int depth = format.indent();
        if (!seen.contains(list)) {
            seen.insert(list);
            const QString prefix = (format.boolProperty(Lists::Prepend) ? over.value(depth - 1) : QString()) + format.stringProperty(Lists::Prefix);
            if (format.numberPrefix() != prefix) {
                before();
                format.setNumberPrefix(prefix);
                list->setFormat(format);
            }
        }
        over[depth] = itemWords(list, block);
        for (auto it = over.begin(); it != over.end();)
            it = it.key() > depth ? over.erase(it) : std::next(it);
    }
}

bool Editor::returnInList()
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    if (!document || m_start != m_end)
        return false;
    const QTextBlock block = document->findBlock(m_cursor);
    QTextList *list = block.textList();
    if (!list || block.length() > 1)
        return false;
    QTextCursor cursor(block);
    cursor.beginEditBlock();
    list->remove(block);
    QTextBlockFormat format = block.blockFormat();
    format.setIndent(0);
    cursor.setBlockFormat(format);
    cursor.endEditBlock();
    m_changed.start();
    return true;
}

bool Editor::indentList(int by)
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    if (!document)
        return false;
    const int from = m_start != m_end ? m_start : m_cursor;
    const int to = m_start != m_end ? m_end - 1 : m_cursor;
    if (!document->findBlock(from).textList())
        return false;
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    for (QTextBlock block = document->findBlock(from); block.isValid() && block.position() <= to; block = block.next()) {
        QTextList *list = block.textList();
        if (!list)
            continue;
        const int level = list->format().indent() + by;
        if (level < 1 || level > 9)
            continue;
        // Into the list at that level next to it, if there is one.
        QTextList *beside = nullptr;
        for (const QTextBlock &near : {block.previous(), block.next()}) {
            QTextList *other = near.isValid() ? near.textList() : nullptr;
            if (other && other != list && other->format().indent() == level) {
                beside = other;
                break;
            }
        }
        if (beside) {
            beside->add(block);
        } else {
            QTextListFormat format = list->format();
            format.setIndent(level);
            QTextCursor(block).createList(format);
        }
    }
    numberLists([] {});
    cursor.endEditBlock();
    m_changed.start();
    return true;
}

// The link a place is in: the stretch of text with one address around the
// character there.
QVariantMap Editor::linkAt(int position) const
{
    const QTextDocument *document = text_();
    if (!document || position < 0 || position >= document->characterCount() - 1)
        return {};
    const QTextBlock block = document->findBlock(position);
    QString link;
    int start = -1, end = -1;
    for (auto it = block.begin(); !it.atEnd(); ++it) {
        const QTextFragment fragment = it.fragment();
        const QString here = Links::of(fragment.charFormat());
        const int from = fragment.position(), to = from + fragment.length();
        if (!here.isEmpty() && here == link && from == end) {
            end = to;
        } else {
            if (start >= 0 && position >= start && position < end)
                break;
            link = here;
            start = here.isEmpty() ? -1 : from;
            end = here.isEmpty() ? -1 : to;
        }
    }
    if (start < 0 || position < start || position >= end)
        return {};
    return {{QStringLiteral("link"), link}, {QStringLiteral("start"), start}, {QStringLiteral("end"), end}};
}

// What Edit ▸ Link… is about: the selection, or with none the link the
// cursor is inside.
QVariantMap Editor::linkHere() const
{
    if (m_start != m_end) {
        // The first link in the selection, if it has one.
        const QTextDocument *document = text_();
        QString link;
        for (QTextBlock block = document ? document->findBlock(m_start) : QTextBlock(); link.isEmpty() && block.isValid() && block.position() < m_end;
             block = block.next()) {
            for (auto it = block.begin(); link.isEmpty() && !it.atEnd(); ++it) {
                const QTextFragment fragment = it.fragment();
                if (fragment.position() < m_end && fragment.position() + fragment.length() > m_start)
                    link = Links::of(fragment.charFormat());
            }
        }
        return {{QStringLiteral("link"), link}, {QStringLiteral("start"), m_start}, {QStringLiteral("end"), m_end}};
    }
    // (Inside: a character of it on both sides.)
    const QVariantMap before = linkAt(m_cursor - 1), after = linkAt(m_cursor);
    if (!after.isEmpty() && before.value(QStringLiteral("start")) == after.value(QStringLiteral("start")))
        return after;
    return {{QStringLiteral("link"), QString()}, {QStringLiteral("start"), m_cursor}, {QStringLiteral("end"), m_cursor}};
}

void Editor::setLink(int start, int end, const QString &link)
{
    if (m_readOnly)
        return;
    QTextDocument *document = text_();
    if (!document)
        return;
    start = qBound(0, start, document->characterCount() - 1);
    end = qBound(start, end, document->characterCount() - 1);
    QTextCursor cursor(document);
    if (start == end) {
        // Nowhere to hang it: the address itself goes in as its text.
        if (link.isEmpty())
            return;
        cursor.setPosition(start);
        const QTextCharFormat format = Attachments::bare(Links::own(charFormat()));
        m_pendingAt = -1;
        cursor.beginEditBlock();
        cursor.insertText(link, Links::made(format, link, m_dark));
        cursor.endEditBlock();
        m_changed.start();
        return;
    }
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    for (QTextBlock block = document->findBlock(start); block.isValid() && block.position() < end; block = block.next()) {
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            const int from = qMax(fragment.position(), start), to = qMin(fragment.position() + fragment.length(), end);
            if (from < to)
                pieces.append({from, to, Links::made(Links::own(fragment.charFormat()), link, m_dark)});
        }
    }
    cursor.beginEditBlock();
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
    cursor.endEditBlock();
    m_changed.start();
}

QVariantMap Editor::model() const
{
    const QTextDocument *document = text_();
    QVariantList paragraphs;
    if (!document)
        return {};
    QHash<const QTextList *, int> ids;
    int lastId = 0, nextId = 1;
    const QHash<QString, QString> named = names();
    // A run with the colors the file is to hold, not the ones shown.
    const auto trueRun = [this](QVariantMap run) {
        for (const QString &key : {QStringLiteral("color"), QStringLiteral("background")}) {
            const QString name = run.value(key).toString();
            if (m_dark && !name.isEmpty())
                run[key] = stored(QColor(name)).name();
        }
        return run;
    };
    QHash<const QTextTable *, int> tables;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        const QTextBlockFormat format = block.blockFormat();
        // (Not the empty paragraphs Qt keeps beside a table.)
        if (Tables::isHelper(block))
            continue;
        QVariantMap paragraph{
            {QStringLiteral("align"), alignmentName(format.alignment())},
            {QStringLiteral("left"), format.leftMargin()},
            {QStringLiteral("first"), format.textIndent()},
            {QStringLiteral("right"), format.rightMargin()},
            {QStringLiteral("before"), format.topMargin()},
            {QStringLiteral("after"), format.bottomMargin()},
            {QStringLiteral("spacing"), Para::linesOf(format).multiple},
        };
        const Para::Lines lines = Para::linesOf(format);
        if (lines.least > 0)
            paragraph[QStringLiteral("lineMin")] = lines.least;
        if (lines.most > 0)
            paragraph[QStringLiteral("lineMax")] = lines.most;
        if (!qFuzzyIsNull(lines.leading))
            paragraph[QStringLiteral("leading")] = lines.leading;
        if (format.pageBreakPolicy() & QTextFormat::PageBreak_AlwaysBefore)
            paragraph[QStringLiteral("page")] = true;
        if (format.hasProperty(QTextFormat::LayoutDirection) && format.layoutDirection() != Qt::LayoutDirectionAuto)
            paragraph[QStringLiteral("direction")] = format.layoutDirection() == Qt::RightToLeft ? QStringLiteral("rtl") : QStringLiteral("ltr");
        QVariantList tabs;
        const QList<QTextOption::Tab> positions = format.tabPositions();
        for (const QTextOption::Tab &tab : positions)
            tabs << tab.position;
        if (const QTextList *list = block.textList()) {
            const int level = qMax(0, list->format().indent() - 1);
            // A list nested in another is one more level of the same
            // list in RTF; here each level is a list of its own.
            if (!ids.contains(list))
                ids.insert(list, level > 0 && lastId > 0 ? lastId : nextId++);
            lastId = ids.value(list);
            QVariantMap item{{QStringLiteral("marker"), markerOf(list->format())},
                             {QStringLiteral("level"), level}, {QStringLiteral("id"), lastId}};
            // (What is written round its marker, where it isn't the
            // usual, and whether the item it is under comes first.)
            if (list->format().hasProperty(Lists::Prefix))
                item[QStringLiteral("prefix")] = list->format().stringProperty(Lists::Prefix);
            if (list->format().hasProperty(Lists::Suffix))
                item[QStringLiteral("suffix")] = list->format().stringProperty(Lists::Suffix);
            if (list->format().boolProperty(Lists::Prepend) && level > 0)
                item[QStringLiteral("prepend")] = true;
            // (Its first number, where that isn't 1: a Word document's
            // list that goes on from another's count.)
            if (list->format().start() != 1)
                item[QStringLiteral("start")] = list->format().start();
            paragraph[QStringLiteral("list")] = item;
            paragraph[QStringLiteral("left")] = 0;
            paragraph[QStringLiteral("first")] = 0;
            tabs.clear();
        } else {
            paragraph[QStringLiteral("list")] = QVariant::fromValue(nullptr);
            lastId = 0;
        }
        paragraph[QStringLiteral("tabs")] = tabs;
        QVariantList runs;
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            if (!fragment.isValid())
                continue;
            // An attachment: a run for each, with its name in the folder
            // and its size as its file says.
            // (A link's characters as they are without it, and where it
            // leads.)
            const QString link = Links::of(fragment.charFormat());
            const QTextCharFormat own = Links::own(fragment.charFormat());
            if (Attachments::is(fragment.charFormat())) {
                const QString id = Attachments::idOf(fragment.charFormat());
                const Attachments::Kept *kept = Attachments::kept(id);
                QVariantMap run = trueRun(runOf(QString(QChar::ObjectReplacementCharacter), own, document));
                if (!link.isEmpty())
                    run[QStringLiteral("link")] = link;
                run[QStringLiteral("attachment")] = named.value(id);
                run[QStringLiteral("kept")] = id;
                run[QStringLiteral("width")] = kept && kept->picture ? kept->points.width() : 32;
                run[QStringLiteral("height")] = kept && kept->picture ? kept->points.height() : 32;
                for (int i = 0; kept && i < fragment.length(); ++i)
                    runs << run;
                continue;
            }
            // Not the marks other things stand on: they aren't kept.
            QString text = fragment.text();
            text.remove(QChar::ObjectReplacementCharacter);
            if (!text.isEmpty()) {
                QVariantMap run = trueRun(runOf(text, own, document));
                if (!link.isEmpty())
                    run[QStringLiteral("link")] = link;
                runs << run;
            }
        }
        if (runs.isEmpty())
            runs << trueRun(runOf(QString(), Links::own(block.charFormat()), document));
        paragraph[QStringLiteral("runs")] = runs;
        // In a table: which, and its cell's place and looks.
        if (const QTextTable *table = Tables::at(document, block.position())) {
            const QTextTableCell cell = table->cellAt(block.position());
            const QTextCharFormat own = cell.format();
            if (!tables.contains(table))
                tables.insert(table, tables.size() + 1);
            QVariantMap its{
                {QStringLiteral("table"), tables.value(table)},
                {QStringLiteral("row"), cell.row()}, {QStringLiteral("column"), cell.column()},
                {QStringLiteral("rows"), cell.rowSpan()}, {QStringLiteral("columns"), cell.columnSpan()},
                {QStringLiteral("width"), own.doubleProperty(Tables::Width)},
                {QStringLiteral("border"), own.doubleProperty(Tables::Border)},
                {QStringLiteral("borderColor"), own.colorProperty(Tables::BorderColor).name()},
                {QStringLiteral("fill"), own.hasProperty(Tables::Fill) ? own.colorProperty(Tables::Fill).name() : QString()},
                {QStringLiteral("valign"), Tables::uprightName(own.intProperty(Tables::Valign))},
            };
            // (Its four sides, only where they aren't alike.)
            if (own.hasProperty(Tables::Edges))
                its[QStringLiteral("edges")] = Tables::edgesList(own.stringProperty(Tables::Edges));
            paragraph[QStringLiteral("cell")] = its;
        }
        paragraphs << paragraph;
    }
    return {{QStringLiteral("paragraphs"), paragraphs}};
}

void Editor::setModel(const QVariantMap &model, const QUrl &package)
{
    exitLargeMode();
    const QString folder = package.toLocalFile();
    QTextDocument *document = text_();
    if (!document)
        return;
    m_loading = true;
    m_pendingAt = -1;
    m_trueColors.clear();
    m_prepends = false;
    document->setUndoRedoEnabled(false);
    document->clear();
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    QHash<QPair<int, int>, QPointer<QTextList>> lists;
    // A paragraph put where a cursor is: in the paragraph it is in
    // (`fresh`), or in a new one after it.
    // (`cell`: it is a table cell's first, whose character format is the
    // cell's own: tables.h.)
    const auto put = [&](QTextCursor &cursor, const QVariantMap &paragraph, bool fresh, QTextTableCell *cell = nullptr) {
        QTextBlockFormat format;
        format.setAlignment(alignmentOf(paragraph.value(QStringLiteral("align")).toString()));
        format.setLeftMargin(paragraph.value(QStringLiteral("left")).toDouble());
        format.setTextIndent(paragraph.value(QStringLiteral("first")).toDouble());
        format.setRightMargin(paragraph.value(QStringLiteral("right")).toDouble());
        format.setTopMargin(paragraph.value(QStringLiteral("before")).toDouble());
        format.setBottomMargin(paragraph.value(QStringLiteral("after")).toDouble());
        Para::Lines lines;
        lines.multiple = paragraph.value(QStringLiteral("spacing"), 1.0).toDouble();
        lines.least = paragraph.value(QStringLiteral("lineMin")).toDouble();
        lines.most = paragraph.value(QStringLiteral("lineMax")).toDouble();
        lines.leading = paragraph.value(QStringLiteral("leading")).toDouble();
        Para::setLines(format, lines);
        format.setTabPositions(tabsOf(paragraph.value(QStringLiteral("tabs")).toList()));
        if (paragraph.value(QStringLiteral("page")).toBool() && !paragraph.contains(QStringLiteral("cell")))
            format.setPageBreakPolicy(QTextFormat::PageBreak_AlwaysBefore);
        const QString direction = paragraph.value(QStringLiteral("direction")).toString();
        if (!direction.isEmpty())
            format.setLayoutDirection(direction == QLatin1String("rtl") ? Qt::RightToLeft : Qt::LeftToRight);
        const QVariantList runs = paragraph.value(QStringLiteral("runs")).toList();
        // (A paragraph's own character format without the highlight:
        // see settle().)
        QTextCharFormat opening = runs.isEmpty() ? QTextCharFormat() : dressed(formatOf(runs.first().toMap(), document));
        opening.clearProperty(QTextFormat::BackgroundBrush);
        opening.clearProperty(Type::Mark);
        if (cell) {
            cursor.setBlockFormat(format);
            QTextCharFormat both = cell->format();
            both.merge(opening);
            cell->setFormat(both);
        } else if (fresh) {
            cursor.setBlockFormat(format);
            cursor.setBlockCharFormat(opening);
        } else {
            cursor.insertBlock(format, opening);
        }
        for (const QVariant &item : runs) {
            const QVariantMap run = item.toMap();
            const QTextCharFormat shown = Links::made(dressed(formatOf(run, document)), run.value(QStringLiteral("link")).toString(), m_dark);
            const QString attachment = run.value(QStringLiteral("attachment")).toString();
            if (!attachment.isEmpty()) {
                const QString had = run.value(QStringLiteral("kept")).toString();
                const QString id = !had.isEmpty() && Attachments::kept(had) ? had
                    : folder.isEmpty() ? QString() : Attachments::read(folder + QLatin1Char('/') + attachment);
                if (!id.isEmpty())
                    cursor.insertText(QString(QChar::ObjectReplacementCharacter), Attachments::format(shown, id, attachment));
                continue;
            }
            const QString text = run.value(QStringLiteral("text")).toString().remove(QChar::ObjectReplacementCharacter);
            if (!text.isEmpty())
                cursor.insertText(text, shown);
        }
        const QVariantMap list = paragraph.value(QStringLiteral("list")).toMap();
        if (!list.isEmpty()) {
            const int id = list.value(QStringLiteral("id")).toInt(), level = list.value(QStringLiteral("level")).toInt();
            // An item ends the lists nested deeper than it: the next
            // nest begins its numbers again.
            for (auto it = lists.begin(); it != lists.end();) {
                if (it.key().first == id && it.key().second > level)
                    it = lists.erase(it);
                else
                    ++it;
            }
            QPointer<QTextList> &into = lists[{id, level}];
            if (into) {
                into->add(cursor.block());
            } else {
                QTextListFormat listFormat;
                dressList(listFormat, list.value(QStringLiteral("marker")).toString(), list.value(QStringLiteral("prefix")).toString(),
                          list.contains(QStringLiteral("suffix")), list.value(QStringLiteral("suffix")).toString(),
                          list.value(QStringLiteral("prepend")).toBool());
                if (listFormat.boolProperty(Lists::Prepend))
                    m_prepends = true;
                listFormat.setIndent(level + 1);
                if (list.contains(QStringLiteral("start")))
                    listFormat.setStart(list.value(QStringLiteral("start")).toInt());
                into = cursor.createList(listFormat);
            }
        }
    };
    const auto helper = [](QTextCursor at) {
        QTextBlockFormat format = at.blockFormat();
        format.setProperty(Tables::Helper, true);
        at.setBlockFormat(format);
    };
    // `first`: the paragraph the cursor is in is still to be used (the
    // document's first, or the one Qt keeps after a table).
    bool first = true;
    const QVariantList paragraphs = model.value(QStringLiteral("paragraphs")).toList();
    for (int index = 0; index < paragraphs.size();) {
        const QVariantMap paragraph = paragraphs.at(index).toMap();
        const QVariantMap cell = paragraph.value(QStringLiteral("cell")).toMap();
        if (cell.isEmpty()) {
            put(cursor, paragraph, first);
            first = false;
            ++index;
            continue;
        }
        // A table: its paragraphs are the ones next to each other that
        // say the same table. It goes after the paragraph before it; the
        // one Qt has before a table that begins the text, or between two
        // tables, isn't the text's.
        int end = index, rows = 1, columns = 1;
        for (; end < paragraphs.size(); ++end) {
            const QVariantMap in = paragraphs.at(end).toMap().value(QStringLiteral("cell")).toMap();
            if (in.isEmpty() || in.value(QStringLiteral("table")) != cell.value(QStringLiteral("table")))
                break;
            const int rAt = qBound(0, in.value(QStringLiteral("row")).toInt(), 1000);
            const int rSpan = qBound(1, in.value(QStringLiteral("rows")).toInt(), 1000);
            const int cAt = qBound(0, in.value(QStringLiteral("column")).toInt(), 60);
            const int cSpan = qBound(1, in.value(QStringLiteral("columns")).toInt(), 60);
            rows = qMax(rows, rAt + rSpan);
            columns = qMax(columns, cAt + cSpan);
        }
        if (first)
            helper(cursor);
        rows = qMin(rows, 1000);
        columns = qMin(columns, 60);
        QTextTable *table = cursor.insertTable(rows, columns);
        for (int r = 0; r < rows; ++r) {
            for (int c = 0; c < columns; ++c)
                table->cellAt(r, c).setFormat(Tables::dressed(table->cellAt(r, c).format(), 0, QColor(), QColor(), Tables::Top, 0));
        }
        QTextTableCell into;
        QTextCursor in(document);
        for (; index < end; ++index) {
            const QVariantMap one = paragraphs.at(index).toMap();
            const QVariantMap its = one.value(QStringLiteral("cell")).toMap();
            const int r = its.value(QStringLiteral("row")).toInt(), c = its.value(QStringLiteral("column")).toInt();
            if (r < 0 || c < 0 || r >= rows || c >= columns)
                continue;
            const QTextTableCell at = table->cellAt(r, c);
            const bool opens = at != into;
            if (opens) {
                const int tall = qBound(1, its.value(QStringLiteral("rows")).toInt(), rows - r);
                const int wide = qBound(1, its.value(QStringLiteral("columns")).toInt(), columns - c);
                if (tall > 1 || wide > 1)
                    table->mergeCells(r, c, tall, wide);
                into = table->cellAt(r, c);
                const QString fill = its.value(QStringLiteral("fill")).toString();
                into.setFormat(Tables::dressed(into.format(), its.value(QStringLiteral("border")).toDouble(), QColor(its.value(QStringLiteral("borderColor")).toString()),
                                               fill.isEmpty() ? QColor() : QColor(fill), Tables::uprightOf(its.value(QStringLiteral("valign")).toString()),
                                               its.value(QStringLiteral("width")).toDouble(), Tables::edgesText(its.value(QStringLiteral("edges")).toList())));
                in = into.firstCursorPosition();
            }
            put(in, one, opens, opens ? &into : nullptr);
        }
        Tables::shape(table, Tables::room(document));
        cursor.setPosition(table->lastPosition() + 1);
        first = true;
    }
    // (The paragraph Qt keeps after a table the text ends with.)
    if (first && !paragraphs.isEmpty())
        helper(cursor);
    cursor.endEditBlock();
    // (Once the edit is over: until then Qt doesn't list the tables just
    // put in, and an empty paragraph beside one would get no line.)
    tidyTables([] {});
    numberLists([] {});
    document->setUndoRedoEnabled(true);
    document->setModified(false);
    m_loading = false;
    layTables();
    m_changed.start();
}

Editor::SegmentStats Editor::scanSegment(QStringView text, int cols, bool skipLeadingLine, bool skipTrailingEmpty)
{
    SegmentStats st;
    const qsizetype n = text.size();
    st.chars = int(n);
    if (n == 0)
        return st;
    const int safeCols = qMax(16, cols);
    const QChar *data = text.data();
    st.startsWord = !data[0].isSpace();
    st.endsWord = !data[n - 1].isSpace();
    bool inWord = false;
    int lineLen = 0;
    bool firstLine = true;
    for (qsizetype i = 0; i < n; ++i) {
        const QChar ch = data[i];
        if (ch == QLatin1Char('\n') || ch == QChar(0x2028) || ch == QChar(0x2029)) {
            ++st.newlines;
            if (!firstLine || !skipLeadingLine)
                st.visualRows += qMax(1, (lineLen + safeCols - 1) / safeCols);
            firstLine = false;
            lineLen = 0;
            inWord = false;
        } else {
            ++lineLen;
            if (ch.isSpace()) {
                inWord = false;
            } else if (!inWord) {
                inWord = true;
                ++st.words;
            }
        }
    }
    if (lineLen > 0 || !skipTrailingEmpty)
        st.visualRows += qMax(1, (lineLen + safeCols - 1) / safeCols);
    return st;
}

int Editor::largeCols() const
{
    return qMax(20, int(m_largeTextWidth / qMax(4.0, m_avgCharWidth)));
}

void Editor::exitLargeMode()
{
    const bool was = m_largeMode;
    m_largeMode = false;
    m_largeModified = false;
    m_before.clear();
    m_windowShadow.clear();
    m_after.clear();
    m_beforeStats = {};
    m_afterStats = {};
    m_largeUndo.clear();
    m_largeUndoIndex = 0;
    m_largeCleanIndex = 0;
    m_windowY = 0.0;
    m_windowActualHeight = 0.0;
    m_largeContentHeight = 0.0;
    if (was) {
        Q_EMIT largeModeChanged();
        Q_EMIT largeLayoutChanged();
        Q_EMIT largeUndoChanged();
    }
}

void Editor::updateLargeLayout()
{
    if (!m_largeMode)
        return;
    const int cols = largeCols();
    const SegmentStats winSt = scanSegment(m_windowShadow, cols, false);
    const qreal estWinH = qMax(1, winSt.visualRows) * m_lineHeight;
    const qreal winH = (m_windowActualHeight > 0.0) ? m_windowActualHeight : estWinH;
    const qreal nextY = m_beforeStats.visualRows * m_lineHeight;
    const qreal nextH = nextY + winH + m_afterStats.visualRows * m_lineHeight;
    if (!qFuzzyCompare(m_windowY + 1.0, nextY + 1.0) || !qFuzzyCompare(m_largeContentHeight + 1.0, nextH + 1.0)) {
        m_windowY = nextY;
        m_largeContentHeight = nextH;
        Q_EMIT largeLayoutChanged();
    }
}

void Editor::loadLargeWindow(const QString &full, int targetChar, int ensureEndChar)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    constexpr int kHalfLines = 180;
    constexpr int kHalfChars = 32 * 1024;
    const int len = int(full.size());
    const int center = qBound(0, targetChar, len);
    const int reqEnd = ensureEndChar >= 0 ? qBound(center, ensureEndChar, len) : center;

    int winStart = center;
    int linesBack = 0;
    const int minStart = qMax(0, center - kHalfChars);
    while (winStart > minStart && linesBack < kHalfLines) {
        --winStart;
        if (full.at(winStart) == QLatin1Char('\n'))
            ++linesBack;
    }
    if (winStart > 0) {
        // Align to the start of a line (right after '\n') when a newline exists before center.
        const qsizetype nl = full.indexOf(QLatin1Char('\n'), winStart);
        if (nl >= 0 && nl < center)
            winStart = int(nl + 1);
    }

    int winEnd = reqEnd;
    int linesFwd = 0;
    const int maxEnd = qMin(len, qMax(reqEnd + 2048, center + kHalfChars));
    while (winEnd < maxEnd && linesFwd < kHalfLines) {
        if (full.at(winEnd) == QLatin1Char('\n'))
            ++linesFwd;
        ++winEnd;
    }
    if (winEnd < len) {
        // Align right before '\n' so m_after starts with '\n' and no double newline appears.
        const qsizetype nl = full.lastIndexOf(QLatin1Char('\n'), winEnd - 1);
        if (nl >= reqEnd && nl >= winStart)
            winEnd = int(nl);
    }

    m_before = full.left(winStart);
    m_windowShadow = full.mid(winStart, winEnd - winStart);
    m_after = full.mid(winEnd);

    const QFontMetricsF fm(document->defaultFont());
    m_lineHeight = qMax(12.0, fm.lineSpacing());
    m_avgCharWidth = qMax(4.0, fm.horizontalAdvance(QLatin1Char('M')));
    const int cols = largeCols();
    m_beforeStats = scanSegment(m_before, cols, false, m_before.endsWith(QLatin1Char('\n')));
    m_afterStats = scanSegment(m_after, cols, m_after.startsWith(QLatin1Char('\n')), false);

    m_loading = true;
    m_pendingAt = -1;
    document->setUndoRedoEnabled(false);
    document->setPlainText(m_windowShadow);
    document->setModified(false);
    m_loading = false;

    m_windowActualHeight = 0.0;
    updateLargeLayout();
}

void Editor::syncViewport(qreal viewTop, qreal viewHeight, qreal textWidth)
{
    if (!m_largeMode || m_loading)
        return;
    if (std::isfinite(textWidth) && textWidth >= 80.0 && qAbs(textWidth - m_largeTextWidth) > 12.0) {
        m_largeTextWidth = textWidth;
        const int cols = largeCols();
        m_beforeStats = scanSegment(m_before, cols, false, m_before.endsWith(QLatin1Char('\n')));
        m_afterStats = scanSegment(m_after, cols, m_after.startsWith(QLatin1Char('\n')), false);
        updateLargeLayout();
    }
    const qreal winH = m_windowActualHeight > 0.0 ? m_windowActualHeight
        : qMax(1, scanSegment(m_windowShadow, largeCols(), false).visualRows) * m_lineHeight;
    const qreal margin = qMin(winH * 0.25, qMax(360.0, viewHeight));
    const bool needUp = !m_before.isEmpty() && viewTop < m_windowY + margin;
    const bool needDown = !m_after.isEmpty() && (viewTop + viewHeight) > (m_windowY + winH - margin);
    if (!needUp && !needDown)
        return;

    const qreal targetY = qMax(0.0, viewTop + viewHeight * 0.5);
    const int targetRow = qMax(0, int(targetY / qMax(12.0, m_lineHeight)));
    const QString full = m_before + m_windowShadow + m_after;
    const int cols = largeCols();
    int curRow = 0;
    int lineLen = 0;
    int targetChar = int(full.size());
    const int n = int(full.size());
    const QChar *data = full.constData();
    for (int i = 0; i < n; ++i) {
        if (curRow >= targetRow) {
            targetChar = i;
            break;
        }
        const QChar ch = data[i];
        if (ch == QLatin1Char('\n') || ch == QChar(0x2028) || ch == QChar(0x2029)) {
            curRow += qMax(1, (lineLen + cols - 1) / cols);
            lineLen = 0;
        } else {
            ++lineLen;
            if (lineLen >= cols) {
                ++curRow;
                lineLen = 0;
            }
        }
    }
    loadLargeWindow(full, targetChar);
}

void Editor::setLargeMetrics(qreal actualWindowHeight, qreal textWidth)
{
    if (!m_largeMode)
        return;
    if (std::isfinite(textWidth) && textWidth >= 80.0)
        m_largeTextWidth = textWidth;
    if (std::isfinite(actualWindowHeight) && actualWindowHeight > 0.0)
        m_windowActualHeight = actualWindowHeight;
    updateLargeLayout();
}

QVariantMap Editor::revealRange(int globalStart, int globalEnd)
{
    if (!m_largeMode)
        return {{QStringLiteral("localStart"), globalStart}, {QStringLiteral("localEnd"), globalEnd}, {QStringLiteral("windowY"), 0.0}};
    const int total = int(m_before.size() + m_windowShadow.size() + m_after.size());
    const int s = qBound(0, globalStart, total);
    const int e = qBound(s, globalEnd, total);
    const int wStart = int(m_before.size());
    const int wEnd = wStart + int(m_windowShadow.size());
    if (s < wStart || e > wEnd) {
        const QString full = m_before + m_windowShadow + m_after;
        loadLargeWindow(full, s, e);
    }
    const int newStart = int(m_before.size());
    const int localStart = qBound(0, s - newStart, int(m_windowShadow.size()));
    const int localEnd = qBound(localStart, e - newStart, int(m_windowShadow.size()));
    return {{QStringLiteral("localStart"), localStart}, {QStringLiteral("localEnd"), localEnd}, {QStringLiteral("windowY"), m_windowY}};
}

QVariantMap Editor::applyLargeUndoRedo(bool isUndo)
{
    if (!m_largeMode || m_readOnly)
        return {};
    if (isUndo ? m_largeUndoIndex <= 0 : m_largeUndoIndex >= m_largeUndo.size())
        return {};
    QTextDocument *document = text_();
    if (!document)
        return {};

    const LargeEdit op = isUndo ? m_largeUndo[m_largeUndoIndex - 1] : m_largeUndo[m_largeUndoIndex];
    const QString &oldText = isUndo ? op.inserted : op.removed;
    const QString &newText = isUndo ? op.removed : op.inserted;
    const int gStart = op.pos;
    const int gEnd = gStart + int(oldText.size());

    const int wStart = int(m_before.size());
    const int wEnd = wStart + int(m_windowShadow.size());
    const bool insideWindow = (gStart >= wStart && gEnd <= wEnd && newText.size() <= 64 * 1024);

    if (insideWindow) {
        const int localPos = gStart - wStart;
        m_loading = true;
        QTextCursor cur(document);
        cur.setPosition(localPos);
        cur.setPosition(localPos + int(oldText.size()), QTextCursor::KeepAnchor);
        cur.insertText(newText);
        m_loading = false;
        m_windowShadow.replace(localPos, int(oldText.size()), newText);
    } else {
        QString full = m_before + m_windowShadow + m_after;
        const int clampedStart = qBound(0, gStart, int(full.size()));
        const int clampedLen = qBound(0, int(oldText.size()), int(full.size()) - clampedStart);
        full.replace(clampedStart, clampedLen, newText);
        loadLargeWindow(full, clampedStart, clampedStart + int(newText.size()));
    }

    m_largeUndoIndex += isUndo ? -1 : 1;
    const bool nextMod = (m_largeUndoIndex != m_largeCleanIndex);
    if (m_largeModified != nextMod) {
        m_largeModified = nextMod;
        Q_EMIT modifiedChanged();
    }
    Q_EMIT largeUndoChanged();
    m_changed.start();

    const int localCursor = qBound(0, (gStart + int(newText.size())) - int(m_before.size()), int(m_windowShadow.size()));
    return {{QStringLiteral("ok"), true}, {QStringLiteral("localCursor"), localCursor}, {QStringLiteral("windowY"), m_windowY}};
}

QVariantMap Editor::undoLarge()
{
    return applyLargeUndoRedo(true);
}

QVariantMap Editor::redoLarge()
{
    return applyLargeUndoRedo(false);
}

QVariantMap Editor::findInLarge(const QString &what, int from, bool backward) const
{
    if (what.isEmpty())
        return {};
    QString needle = what;
    needle.replace(QLatin1String("\r\n"), QLatin1String("\n"));
    needle.replace(QLatin1Char('\r'), QLatin1Char('\n'));
    needle.replace(QChar(0x2029), QLatin1Char('\n'));
    const int nLen = int(needle.size());
    const int bLen = int(m_before.size());
    const int wLen = int(m_windowShadow.size());
    const int aLen = int(m_after.size());
    const int total = bLen + wLen + aLen;
    if (total < nLen)
        return {};

    // Helper: search a seam between two adjacent segments if needle.size() > 1
    auto searchSeamFwd = [&](const QString &left, const QString &right, int seamGlobal, int minPos) -> int {
        if (nLen <= 1 || left.isEmpty() || right.isEmpty())
            return -1;
        const int takeL = qMin(int(left.size()), nLen - 1);
        const int takeR = qMin(int(right.size()), nLen - 1);
        const int startG = seamGlobal - takeL;
        if (startG + takeL + takeR < minPos + nLen)
            return -1;
        const QString bridge = left.right(takeL) + right.left(takeR);
        const int localMin = qMax(0, minPos - startG);
        const qsizetype hit = bridge.indexOf(needle, localMin, Qt::CaseInsensitive);
        return hit >= 0 ? startG + int(hit) : -1;
    };
    auto searchSeamBack = [&](const QString &left, const QString &right, int seamGlobal, int maxEnd) -> int {
        if (nLen <= 1 || left.isEmpty() || right.isEmpty())
            return -1;
        const int takeL = qMin(int(left.size()), nLen - 1);
        const int takeR = qMin(int(right.size()), nLen - 1);
        const int startG = seamGlobal - takeL;
        if (startG + nLen > maxEnd)
            return -1;
        const QString bridge = left.right(takeL) + right.left(takeR);
        const int maxLocalStart = qMin(int(bridge.size()) - nLen, maxEnd - startG - nLen);
        if (maxLocalStart < 0)
            return -1;
        const qsizetype hit = bridge.lastIndexOf(needle, maxLocalStart, Qt::CaseInsensitive);
        return hit >= 0 ? startG + int(hit) : -1;
    };

    auto searchForwardFrom = [&](int startPos) -> int {
        const int p = qBound(0, startPos, total);
        if (p < bLen) {
            const qsizetype hit = m_before.indexOf(needle, p, Qt::CaseInsensitive);
            if (hit >= 0)
                return int(hit);
        }
        int seam = searchSeamFwd(m_before, m_windowShadow, bLen, p);
        if (seam >= 0)
            return seam;
        if (p < bLen + wLen) {
            const qsizetype hit = m_windowShadow.indexOf(needle, qMax(0, p - bLen), Qt::CaseInsensitive);
            if (hit >= 0)
                return bLen + int(hit);
        }
        seam = searchSeamFwd(m_windowShadow, m_after, bLen + wLen, p);
        if (seam >= 0)
            return seam;
        if (wLen == 0) {
            seam = searchSeamFwd(m_before, m_after, bLen, p);
            if (seam >= 0)
                return seam;
        }
        const qsizetype hit = m_after.indexOf(needle, qMax(0, p - bLen - wLen), Qt::CaseInsensitive);
        return hit >= 0 ? bLen + wLen + int(hit) : -1;
    };

    auto searchBackwardBefore = [&](int endPos) -> int {
        const int limit = qBound(0, endPos, total);
        if (limit < nLen)
            return -1;
        // m_after
        if (limit > bLen + wLen) {
            const int maxLocal = qMin(aLen - nLen, limit - (bLen + wLen) - nLen);
            if (maxLocal >= 0) {
                const qsizetype hit = m_after.lastIndexOf(needle, maxLocal, Qt::CaseInsensitive);
                if (hit >= 0)
                    return bLen + wLen + int(hit);
            }
        }
        int seam = searchSeamBack(m_windowShadow, m_after, bLen + wLen, limit);
        if (seam >= 0)
            return seam;
        // m_windowShadow
        if (limit > bLen) {
            const int maxLocal = qMin(wLen - nLen, limit - bLen - nLen);
            if (maxLocal >= 0) {
                const qsizetype hit = m_windowShadow.lastIndexOf(needle, maxLocal, Qt::CaseInsensitive);
                if (hit >= 0)
                    return bLen + int(hit);
            }
        }
        seam = searchSeamBack(m_before, m_windowShadow, bLen, limit);
        if (seam >= 0)
            return seam;
        if (wLen == 0) {
            seam = searchSeamBack(m_before, m_after, bLen, limit);
            if (seam >= 0)
                return seam;
        }
        const int maxLocal = qMin(bLen - nLen, limit - nLen);
        if (maxLocal >= 0) {
            const qsizetype hit = m_before.lastIndexOf(needle, maxLocal, Qt::CaseInsensitive);
            if (hit >= 0)
                return int(hit);
        }
        return -1;
    };

    int hit = -1;
    if (!backward) {
        hit = searchForwardFrom(from);
        if (hit < 0 && from > 0)
            hit = searchForwardFrom(0);
    } else {
        hit = searchBackwardBefore(from);
        if (hit < 0 && from < total)
            hit = searchBackwardBefore(total);
    }
    if (hit < 0)
        return {};
    return {{QStringLiteral("start"), hit}, {QStringLiteral("end"), hit + nLen}};
}

int Editor::countInLarge(const QString &what) const
{
    if (what.isEmpty())
        return 0;
    constexpr int kMaxMatches = 10001;
    QString needle = what;
    needle.replace(QLatin1String("\r\n"), QLatin1String("\n"));
    needle.replace(QLatin1Char('\r'), QLatin1Char('\n'));
    needle.replace(QChar(0x2029), QLatin1Char('\n'));
    const qsizetype step = qMax<qsizetype>(1, needle.size());
    int total = 0;
    auto scan = [&](const QString &seg) {
        qsizetype pos = 0;
        while (total < kMaxMatches && (pos = seg.indexOf(needle, pos, Qt::CaseInsensitive)) >= 0) {
            ++total;
            pos += step;
        }
    };
    auto scanSeam = [&](const QString &left, const QString &right) {
        if (total >= kMaxMatches || needle.size() <= 1 || left.isEmpty() || right.isEmpty())
            return;
        const qsizetype takeL = qMin(left.size(), needle.size() - 1);
        const qsizetype takeR = qMin(right.size(), needle.size() - 1);
        const QString bridge = left.right(takeL) + right.left(takeR);
        qsizetype pos = 0;
        while (total < kMaxMatches && (pos = bridge.indexOf(needle, pos, Qt::CaseInsensitive)) >= 0) {
            if (pos < takeL && pos + needle.size() > takeL)
                ++total;
            pos += step;
        }
    };
    scan(m_before);
    scanSeam(m_before, m_windowShadow);
    scan(m_windowShadow);
    scanSeam(m_windowShadow, m_after);
    if (m_windowShadow.isEmpty())
        scanSeam(m_before, m_after);
    scan(m_after);
    return total;
}

QVariantMap Editor::statsInLarge(int start, int end) const
{
    const int bLen = int(m_before.size());
    const int wLen = int(m_windowShadow.size());
    const int aLen = int(m_after.size());
    const int total = bLen + wLen + aLen;
    if (total == 0)
        return {{QStringLiteral("chars"), 0}, {QStringLiteral("words"), 0}, {QStringLiteral("lines"), 0}};

    const bool hasSelection = start >= 0 && end > start;
    if (!hasSelection) {
        const SegmentStats winSt = scanSegment(m_windowShadow, largeCols(), false);
        int words = m_beforeStats.words + winSt.words + m_afterStats.words;
        if (m_beforeStats.chars > 0 && winSt.chars > 0 && m_beforeStats.endsWord && winSt.startsWord)
            --words;
        const bool leftEndsWord = winSt.chars > 0 ? winSt.endsWord : (m_beforeStats.chars > 0 && m_beforeStats.endsWord);
        if (leftEndsWord && m_afterStats.chars > 0 && m_afterStats.startsWord)
            --words;
        const int newlines = m_beforeStats.newlines + winSt.newlines + m_afterStats.newlines;
        return {{QStringLiteral("chars"), total}, {QStringLiteral("words"), words}, {QStringLiteral("lines"), newlines + 1}};
    }

    const int from = qBound(0, start, total);
    const int to = qBound(from, end, total);
    if (to <= from)
        return {{QStringLiteral("chars"), 0}, {QStringLiteral("words"), 0}, {QStringLiteral("lines"), 0}};

    int chars = 0;
    int words = 0;
    int newlines = 0;
    bool inWord = false;
    auto visit = [&](const QString &seg, int segStart) {
        const int segEnd = segStart + int(seg.size());
        const int lo = qMax(from, segStart);
        const int hi = qMin(to, segEnd);
        if (hi <= lo)
            return;
        const QChar *data = seg.constData();
        for (int i = lo - segStart; i < hi - segStart; ++i) {
            const QChar ch = data[i];
            ++chars;
            if (ch == QLatin1Char('\n') || ch == QChar(0x2028) || ch == QChar(0x2029)) {
                ++newlines;
                inWord = false;
            } else if (ch.isSpace()) {
                inWord = false;
            } else if (!inWord) {
                inWord = true;
                ++words;
            }
        }
    };
    visit(m_before, 0);
    visit(m_windowShadow, bLen);
    visit(m_after, bLen + wLen);
    return {{QStringLiteral("chars"), chars}, {QStringLiteral("words"), words}, {QStringLiteral("lines"), newlines + 1}};
}

QString Editor::text() const
{
    if (m_largeMode)
        return m_before + m_windowShadow + m_after;
    const QTextDocument *document = text_();
    return document ? document->toPlainText().remove(QChar::ObjectReplacementCharacter) : QString();
}

void Editor::setText(const QString &text)
{
    QTextDocument *document = text_();
    if (!document)
        return;

    constexpr qsizetype kLargeThresholdChars = 256 * 1024;
    constexpr int kLargeThresholdLines = 4000;
    bool useLarge = text.size() >= kLargeThresholdChars;
    if (!useLarge) {
        int nl = 0;
        const QChar *d = text.constData();
        for (qsizetype i = 0; i < text.size(); ++i) {
            if (d[i] == QLatin1Char('\n') && ++nl >= kLargeThresholdLines) {
                useLarge = true;
                break;
            }
        }
    }

    if (useLarge) {
        QString normalized = text;
        if (normalized.contains(QLatin1Char('\r'))) {
            normalized.replace(QLatin1String("\r\n"), QLatin1String("\n"));
            normalized.replace(QLatin1Char('\r'), QLatin1Char('\n'));
        }
        const bool wasLarge = m_largeMode;
        m_largeMode = true;
        m_largeUndo.clear();
        m_largeUndoIndex = 0;
        m_largeCleanIndex = 0;
        m_largeModified = false;
        loadLargeWindow(normalized, 0);
        if (!wasLarge)
            Q_EMIT largeModeChanged();
        Q_EMIT largeUndoChanged();
        Q_EMIT modifiedChanged();
        m_changed.start();
        return;
    }

    exitLargeMode();
    m_loading = true;
    m_pendingAt = -1;
    document->setUndoRedoEnabled(false);
    document->setPlainText(text);
    document->setUndoRedoEnabled(true);
    document->setModified(false);
    m_loading = false;
    m_changed.start();
}

void Editor::startRich()
{
    exitLargeMode();
    QTextDocument *document = text_();
    if (!document)
        return;
    m_loading = true;
    document->setUndoRedoEnabled(false);
    document->clear();
    QTextBlockFormat format;
    QList<QTextOption::Tab> tabs;
    for (int i = 1; i <= 12; ++i)
        tabs.append(QTextOption::Tab(28.0 * i, QTextOption::LeftTab));
    format.setTabPositions(tabs);
    QTextCursor(document).setBlockFormat(format);
    document->setUndoRedoEnabled(true);
    document->setModified(false);
    m_loading = false;
    m_changed.start();
}

QVariantMap Editor::find(const QString &what, int from, bool backward) const
{
    if (m_largeMode)
        return findInLarge(what, from, backward);
    QTextDocument *document = text_();
    if (!document || what.isEmpty())
        return {};
    const QTextDocument::FindFlags flags = backward ? QTextDocument::FindBackward : QTextDocument::FindFlags();
    QTextCursor found = document->find(what, from, flags);
    if (found.isNull())
        found = document->find(what, backward ? document->characterCount() - 1 : 0, flags);
    if (found.isNull())
        return {};
    return {{QStringLiteral("start"), found.selectionStart()}, {QStringLiteral("end"), found.selectionEnd()}};
}

int Editor::count(const QString &what) const
{
    if (m_largeMode)
        return countInLarge(what);
    QTextDocument *document = text_();
    if (!document || what.isEmpty())
        return 0;
    constexpr int kMaxMatches = 10001;
    const bool multiLine = what.contains(QLatin1Char('\n')) || what.contains(QLatin1Char('\r')) || what.contains(QChar(0x2029));
    int total = 0;
    if (!multiLine) {
        const qsizetype step = qMax<qsizetype>(1, what.size());
        for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
            const QString line = block.text();
            if (line.size() < what.size())
                continue;
            qsizetype pos = 0;
            while ((pos = line.indexOf(what, pos, Qt::CaseInsensitive)) >= 0) {
                if (++total >= kMaxMatches)
                    return kMaxMatches;
                pos += step;
            }
        }
        return total;
    }
    QString multiNeedle = what;
    multiNeedle.replace(QLatin1String("\r\n"), QLatin1String("\n"));
    multiNeedle.replace(QLatin1Char('\r'), QLatin1Char('\n'));
    multiNeedle.replace(QChar(0x2029), QLatin1Char('\n'));
    const QString whole = document->toPlainText();
    const qsizetype step = qMax<qsizetype>(1, multiNeedle.size());
    qsizetype pos = 0;
    while ((pos = whole.indexOf(multiNeedle, pos, Qt::CaseInsensitive)) >= 0) {
        if (++total >= kMaxMatches)
            return kMaxMatches;
        pos += step;
    }
    return total;
}

QVariantMap Editor::stats(int start, int end) const
{
    if (m_largeMode)
        return statsInLarge(start, end);
    QTextDocument *document = text_();
    if (!document)
        return {{QStringLiteral("chars"), 0}, {QStringLiteral("words"), 0}, {QStringLiteral("lines"), 0}};
    const int docLen = qMax(0, document->characterCount() - 1);
    const bool hasSelection = start >= 0 && end > start;
    const int from = hasSelection ? qBound(0, start, docLen) : 0;
    const int to = hasSelection ? qBound(from, end, docLen) : docLen;
    if (to <= from)
        return {{QStringLiteral("chars"), 0}, {QStringLiteral("words"), 0}, {QStringLiteral("lines"), 0}};

    int chars = 0;
    int words = 0;
    int lines = 0;
    bool inWord = false;
    QTextBlock block = hasSelection ? document->findBlock(from) : document->begin();
    bool firstBlock = true;
    while (block.isValid() && (block.position() < to || (!firstBlock && block.position() == to))) {
        if (!firstBlock) {
            ++chars; // paragraph separator counted as 1 char
            inWord = false;
        }
        firstBlock = false;
        ++lines;
        const int blockPos = block.position();
        const QString text = block.text();
        const int sliceStart = qMax(0, from - blockPos);
        const int sliceEnd = qMin(int(text.size()), to - blockPos);
        for (int i = sliceStart; i < sliceEnd; ++i) {
            const QChar ch = text.at(i);
            ++chars;
            if (ch == QChar(0x2028) || ch == QChar(0x2029) || ch == QLatin1Char('\n')) {
                ++lines;
                inWord = false;
            } else if (ch.isSpace()) {
                inWord = false;
            } else if (!inWord) {
                inWord = true;
                ++words;
            }
        }
        block = block.next();
    }
    return {{QStringLiteral("chars"), chars}, {QStringLiteral("words"), words}, {QStringLiteral("lines"), lines}};
}

void Editor::replace(int start, int end, const QString &with)
{
    if (m_readOnly)
        return;
    QTextDocument *document = text_();
    if (!document)
        return;
    if (m_largeMode) {
        const int total = int(m_before.size() + m_windowShadow.size() + m_after.size());
        const int s = qBound(0, start, total);
        const int e = qBound(s, end, total);
        revealRange(s, e);
        const int localStart = qBound(0, s - int(m_before.size()), int(m_windowShadow.size()));
        const int localEnd = qBound(localStart, e - int(m_before.size()), int(m_windowShadow.size()));
        QTextCursor cur(document);
        cur.setPosition(localStart);
        cur.setPosition(localEnd, QTextCursor::KeepAnchor);
        cur.insertText(with);
        return;
    }
    const int maxPos = qMax(0, document->characterCount() - 1);
    start = qBound(0, start, maxPos);
    end = qBound(start, end, maxPos);
    QTextCursor cursor(document);
    cursor.setPosition(start);
    cursor.setPosition(end, QTextCursor::KeepAnchor);
    cursor.insertText(with);
}

int Editor::replaceAll(const QString &what, const QString &with)
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    if (!document || what.isEmpty())
        return 0;
    if (m_largeMode) {
        const QString full = m_before + m_windowShadow + m_after;
        QString out;
        out.reserve(full.size());
        int count = 0;
        qsizetype pos = 0;
        qsizetype hit = 0;
        const qsizetype step = qMax<qsizetype>(1, what.size());
        while ((hit = full.indexOf(what, pos, Qt::CaseInsensitive)) >= 0) {
            out.append(QStringView(full).mid(pos, hit - pos));
            out.append(with);
            pos = hit + step;
            ++count;
        }
        if (count == 0)
            return 0;
        out.append(QStringView(full).mid(pos));
        if (m_largeUndoIndex < m_largeUndo.size())
            m_largeUndo.resize(m_largeUndoIndex);
        if (m_largeCleanIndex > m_largeUndoIndex)
            m_largeCleanIndex = -1;
        m_largeUndo.append(LargeEdit{0, full, out});
        m_largeUndoIndex = int(m_largeUndo.size());
        const int curGlobal = qBound(0, int(m_before.size()) + m_cursor, int(out.size()));
        loadLargeWindow(out, curGlobal);
        const bool nextMod = (m_largeUndoIndex != m_largeCleanIndex);
        if (m_largeModified != nextMod) {
            m_largeModified = nextMod;
            Q_EMIT modifiedChanged();
        }
        Q_EMIT largeUndoChanged();
        m_changed.start();
        return count;
    }
    int count = 0;
    QTextCursor all(document);
    all.beginEditBlock();
    for (QTextCursor found = document->find(what, 0); !found.isNull(); found = document->find(what, found)) {
        found.insertText(with);
        ++count;
    }
    all.endEditBlock();
    return count;
}

// Paper is white whatever the window is: a copy of the document for it
// gets the true colors in place of the ones Dark shows, and its links a
// Mac's link color on white.
void Editor::truly(QTextDocument *copy) const
{
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    for (QTextBlock block = copy->begin(); block.isValid(); block = block.next()) {
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            QTextCharFormat format = fragment.charFormat();
            bool any = false;
            for (const int property : {int(QTextFormat::ForegroundBrush), int(QTextFormat::BackgroundBrush)}) {
                if (!m_dark || !format.hasProperty(property))
                    continue;
                const bool link = property == QTextFormat::ForegroundBrush && Links::is(format);
                format.setProperty(property, QBrush(link ? Links::color(false) : stored(format.brushProperty(property).color())));
                any = true;
            }
            // A highlighter's: its ink on white, and its fill, which in a
            // window is drawn under the text, as the words' own ground.
            if (format.hasProperty(Type::Mark) && format.boolProperty(Links::Dressed)) {
                const Type::Marker marker = Type::marker(format.stringProperty(Type::Mark), false);
                format.setForeground(marker.ink);
                if (!format.hasProperty(QTextFormat::BackgroundBrush))
                    format.setBackground(marker.fill);
                any = true;
            }
            if (any)
                pieces.append({fragment.position(), fragment.position() + fragment.length(), format});
        }
    }
    QTextCursor cursor(copy);
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
}

bool Editor::exportPdf(const QUrl &file, const QString &title, const QSizeF &paper, int scale) const
{
    const QTextDocument *document = text_();
    const QString dest = file.toLocalFile();
    if (!document || dest.isEmpty())
        return false;
    const QString tmpDest = dest + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    {
    QPdfWriter writer(tmpDest);
    writer.setTitle(title);
    writer.setCreator(QStringLiteral("TextEdit"));
    const bool validPaper = !paper.isEmpty()
        && std::isfinite(paper.width()) && std::isfinite(paper.height())
        && paper.width() <= 14400 && paper.height() <= 14400;
    if (!validPaper)
        writer.setPageSize(QPageSize(QLocale().measurementSystem() == QLocale::MetricSystem ? QPageSize::A4 : QPageSize::Letter));
    else
        writer.setPageSize(QPageSize(paper.width() > paper.height() ? paper.transposed() : paper, QPageSize::Point, QString(), QPageSize::ExactMatch));
    writer.setPageOrientation(validPaper && paper.width() > paper.height() ? QPageLayout::Landscape : QPageLayout::Portrait);
    // An inch all round, as a Mac's TextEdit prints (less on a paper too
    // small for that, as the window's pages have it). Page Setup's scale:
    // the page is laid out on a paper that much larger or smaller, margins
    // and all, and drawn down or up onto this one, which the painter's own
    // fitting of the laid-out page to the paper's does.
    const qreal by = qBound(10, scale, 1000) / 100.0;
    const QSizeF whole = writer.pageLayout().fullRect(QPageLayout::Point).size() / by;
    const qreal margin = qMin(72.0, qMin(whole.width(), whole.height()) / 4) * by;
    writer.setPageMargins(QMarginsF(margin, margin, margin, margin), QPageLayout::Point);
    // Laid out for the page here, in the screen's dots (print() turns them
    // into the paper's): left to lay it out itself, print() numbers the
    // pages, and a Mac's are bare.
    const QScreen *screen = QGuiApplication::primaryScreen();
    const qreal dots = screen ? qRound(screen->logicalDotsPerInchX()) : 96;
    // The files it holds, sized and drawn for paper.
    Editor printed;
    printed.m_scale = dots / 72;
    printed.m_paper = true;
    const std::unique_ptr<QTextDocument> copy(m_largeMode ? new QTextDocument() : document->clone());
    if (m_largeMode) {
        copy->setDefaultFont(document->defaultFont());
        copy->setPlainText(text());
    }
    truly(copy.get());
    copy->documentLayout()->registerHandler(Attachments::Object, &printed);
    // The window's own page margins (setPaging) are not the paper's.
    QTextFrameFormat frame = copy->rootFrame()->frameFormat();
    frame.setTopMargin(0);
    frame.setBottomMargin(0);
    copy->rootFrame()->setFrameFormat(frame);
    copy->setPageSize(writer.pageLayout().paintRect(QPageLayout::Point).size() / by * dots / 72);
    // (Columns that share what the others leave share the paper's width,
    // not the window's.)
    const QList<QTextTable *> tables = Tables::all(copy.get());
    for (QTextTable *table : tables)
        Tables::shape(table, Tables::room(copy.get()));
    // Page by page, as QTextDocument::print does for a document that has
    // its page already, with what Qt doesn't draw of a table: each cell's
    // fill under the text and its border over it.
    QPainter painter(&writer);
    if (!painter.isActive()) {
        QFile::remove(tmpDest);
        return false;
    }
    const QSizeF page = copy->pageSize();
    if (page.width() <= 0 || page.height() <= 0) {
        painter.end();
        QFile::remove(tmpDest);
        return false;
    }
    painter.scale(writer.width() / page.width(), writer.height() / page.height());
    const int pages = qMax(1, copy->pageCount());
    const QList<Tables::Box> boxes = Tables::lay(copy.get(), nullptr);
    for (int at = 0; at < pages; ++at) {
        if (at > 0 && !writer.newPage()) {
            painter.end();
            QFile::remove(tmpDest);
            return false;
        }
        painter.save();
        painter.translate(0, -at * page.height());
        const QRectF view(0, at * page.height(), page.width(), page.height());
        painter.setClipRect(view);
        for (const Tables::Box &box : boxes) {
            if (box.fill.isValid() && box.rect.intersects(view))
                painter.fillRect(box.rect, box.fill);
        }
        QAbstractTextDocumentLayout::PaintContext context;
        context.clip = view;
        context.palette.setColor(QPalette::Text, Qt::black);
        copy->documentLayout()->draw(&painter, context);
        // (Thin borders first: a thicker one beside lies over them.)
        QList<Tables::Box> edged = boxes;
        std::stable_sort(edged.begin(), edged.end(), [](const Tables::Box &a, const Tables::Box &b) { return a.border < b.border; });
        for (const Tables::Box &box : std::as_const(edged)) {
            if (box.border <= 0 || !box.rect.adjusted(-box.border, -box.border, box.border, box.border).intersects(view))
                continue;
            // (No line thinner than a quarter of a point: a word
            // processor's hairlines are a twentieth, which no printer
            // shows.)
            if (box.edged) {
                // Its sides each their own.
                Tables::Box drawn = box;
                for (int i = 0; i < 4; ++i) {
                    drawn.edges[i].w = qMax(0.25, box.edges[i].w);
                    if (box.edges[i].w > 0)
                        painter.fillRect(drawn.line(i), box.edges[i].color);
                }
                continue;
            }
            painter.setPen(QPen(box.borderColor, qMax(0.25, box.border), Qt::SolidLine, Qt::SquareCap, Qt::MiterJoin));
            painter.setBrush(Qt::NoBrush);
            painter.drawRect(box.rect);
        }
        painter.restore();
    }
    painter.end();
    }
    if (std::rename(QFile::encodeName(tmpDest).constData(), QFile::encodeName(dest).constData()) != 0) {
        QFile::remove(tmpDest);
        return false;
    }
    return true;
}
