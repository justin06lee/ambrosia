#include "editor.h"
#include "../../kit/tableredraw.h"

#include <QAbstractTextDocumentLayout>
#include <QBuffer>
#include <QClipboard>
#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFont>
#include <QGuiApplication>
#include <QImageReader>
#include <QImageWriter>
#include <QJsonArray>
#include <QJsonDocument>
#include <QLocale>
#include <QMimeData>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPainterPath>
#if __has_include(<QPdfDocument>)
#include <QPdfDocument>
#define AMBROSIA_HAS_QPDFDOCUMENT 1
#else
#define AMBROSIA_HAS_QPDFDOCUMENT 0
#endif
#include <QPdfWriter>
#include <QRegularExpression>
#include <QSaveFile>
#include <QScreen>
#include <QTextCursor>
#include <QTextDocument>
#include <QTextFrame>
#include <QTextList>
#include <QTextTable>
#include <QUuid>

#include <cmath>
#include <cstdio>
#include <memory>

namespace
{
// What a paragraph's format holds beyond Qt's own: its kind, a list item's
// level, a checklist item's mark, whether it is quoted. And a character's:
// bold by choice (a heading's weight is its kind's, not this), underlined
// by choice (a link is underlined whatever was chosen).
enum Property {
    KindProperty = QTextFormat::UserProperty + 1,
    LevelProperty,
    CheckedProperty,
    QuoteProperty,
    BoldProperty,
    UnderlineProperty,
    // A picture's character: its file's name among the attachments.
    PictureProperty,
    // Highlight color name: "purple", "pink", "orange", "mint", "blue", or empty.
    HighlightProperty,
};
// The kind of text object a picture is.
const int PictureObject = QTextFormat::UserObject + 1;
enum Kind { Body, Title, Heading, Subheading, Mono, Bullet, Dash, Number, Check };
const char *const kindNames[] = {"body", "title", "heading", "subheading", "mono", "bullet", "dash", "number", "check"};
const int kindCount = 9;
const int deepest = 8;
// Where a list item's text begins after its mark, how much further each
// level in, and a quoted paragraph's after its bar.
const qreal listInset = 23, checkInset = 28, levelInset = 30, quoteInset = 14;
// A table: the room round a cell's text, over the table (where the
// window's handle for a column goes) and under it, and how many columns
// one may have (they share the note's width).
const qreal cellPad = 7, tableAbove = 16, tableBelow = 8;
const int mostColumns = 12;
const QString ourMime = QStringLiteral("application/x-ambrosia-notes");
// What stands in the text where a picture is.
const QChar pictureChar(0xfffc);
// A picture is never kept larger than this across or down, nor read from
// a file larger than this.
const int largestSide = 2400;
const qint64 largestFile = 64 * 1024 * 1024;

int kindNamed(const QString &name)
{
    for (int kind = 0; kind < kindCount; ++kind) {
        if (name == QLatin1String(kindNames[kind]))
            return kind;
    }
    return Body;
}

QString nameOf(int kind)
{
    return QString::fromLatin1(kindNames[qBound(0, kind, kindCount - 1)]);
}

bool isList(int kind)
{
    return kind >= Bullet;
}

bool headed(int kind)
{
    return kind == Title || kind == Heading || kind == Subheading;
}

int sizeOf(int kind)
{
    return kind == Title ? 22 : kind == Heading ? 17 : kind == Subheading ? 15 : 13;
}

int kindOf(const QTextBlockFormat &format)
{
    return qBound(0, format.intProperty(KindProperty), kindCount - 1);
}

int levelOf(const QTextBlockFormat &format)
{
    return qBound(0, format.intProperty(LevelProperty), deepest);
}

QVariantMap runOf(const QString &text, const Marks &marks)
{
    QVariantMap run{
        {QStringLiteral("text"), text},
        {QStringLiteral("bold"), marks.bold},
        {QStringLiteral("italic"), marks.italic},
        {QStringLiteral("underline"), marks.underline},
        {QStringLiteral("strike"), marks.strike},
    };
    if (!marks.link.isEmpty())
        run.insert(QStringLiteral("link"), marks.link);
    if (!marks.highlight.isEmpty())
        run.insert(QStringLiteral("highlight"), marks.highlight);
    return run;
}

Marks marksOf(const QVariantMap &run)
{
    return {run.value(QStringLiteral("bold")).toBool(), run.value(QStringLiteral("italic")).toBool(), run.value(QStringLiteral("underline")).toBool(),
            run.value(QStringLiteral("strike")).toBool(), run.value(QStringLiteral("link")).toString(), run.value(QStringLiteral("highlight")).toString()};
}

Marks marksIn(const QTextCharFormat &format)
{
    Marks marks;
    marks.bold = format.boolProperty(BoldProperty);
    marks.italic = format.fontItalic();
    marks.underline = format.hasProperty(UnderlineProperty) ? format.boolProperty(UnderlineProperty) : format.fontUnderline();
    marks.strike = format.fontStrikeOut();
    if (format.isAnchor())
        marks.link = format.anchorHref();
    marks.highlight = format.stringProperty(HighlightProperty);
    return marks;
}

struct HighlightSwatch {
    QColor bg;
    QColor fg;
};

HighlightSwatch highlightSwatch(const QString &name, bool dark)
{
    const QString k = name.trimmed().toLower();
    if (k == QLatin1String("purple"))
        return dark ? HighlightSwatch{QColor(0x3d, 0x28, 0x59), QColor(0xd2, 0x8c, 0xff)}
                    : HighlightSwatch{QColor(0xf0, 0xd8, 0xff), QColor(0x8f, 0x38, 0xd4)};
    if (k == QLatin1String("pink"))
        return dark ? HighlightSwatch{QColor(0x54, 0x24, 0x3c), QColor(0xff, 0x7e, 0xb6)}
                    : HighlightSwatch{QColor(0xff, 0xd9, 0xea), QColor(0xd9, 0x26, 0x72)};
    if (k == QLatin1String("orange"))
        return dark ? HighlightSwatch{QColor(0x54, 0x32, 0x1c), QColor(0xff, 0x9f, 0x45)}
                    : HighlightSwatch{QColor(0xff, 0xe4, 0xcc), QColor(0xcc, 0x5c, 0x00)};
    if (k == QLatin1String("mint"))
        return dark ? HighlightSwatch{QColor(0x1c, 0x4a, 0x3e), QColor(0x52, 0xe3, 0xb6)}
                    : HighlightSwatch{QColor(0xd1, 0xf7, 0xec), QColor(0x00, 0x8a, 0x64)};
    if (k == QLatin1String("blue"))
        return dark ? HighlightSwatch{QColor(0x1c, 0x39, 0x59), QColor(0x5c, 0xb8, 0xff)}
                    : HighlightSwatch{QColor(0xd6, 0xec, 0xff), QColor(0x00, 0x68, 0xcc)};
    return {};
}

// A web address, whole: what is typed and then left becomes a link.
bool isAddress(const QString &word)
{
    static const QRegularExpression address(QStringLiteral(R"(^(?:https?://[^\s<>/][^\s<>]*|www\.[^\s<>.]+\.[^\s<>]+)$)"), QRegularExpression::CaseInsensitiveOption);
    return address.match(word).hasMatch();
}

// How much of a word is the address: less what closes a sentence after it.
int addressLength(const QString &word)
{
    int length = word.size();
    while (length > 0) {
        const QChar last = word.at(length - 1);
        if (QStringLiteral(".,;:!?*_~'\"").contains(last) || (last == QLatin1Char(')') && !word.left(length).contains(QLatin1Char('('))))
            --length;
        else
            break;
    }
    return length;
}

bool isPicture(const QTextFormat &format)
{
    return format.objectType() == PictureObject;
}

QString pictureName(const QTextFormat &format)
{
    return isPicture(format) ? format.stringProperty(PictureProperty) : QString();
}

QString textOf(const QVariantMap &paragraph)
{
    QString text;
    const QVariantList runs = paragraph.value(QStringLiteral("runs")).toList();
    for (const QVariant &run : runs)
        text += run.toMap().value(QStringLiteral("text")).toString();
    return text;
}
}

Editor::Editor(QObject *parent)
    : QObject(parent)
{
    // One word for a cursor that moved, a selection that changed and text
    // that did, however many of them came together.
    m_changed.setSingleShot(true);
    m_changed.setInterval(0);
    connect(&m_changed, &QTimer::timeout, this, &Editor::formatChanged);
    m_told.setSingleShot(true);
    m_told.setInterval(0);
    connect(&m_told, &QTimer::timeout, this, &Editor::edited);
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
        // Pictures in it are ours to size and draw.
        if (auto *layout = m_connected->documentLayout())
            layout->registerHandler(PictureObject, this);
    }
    Q_EMIT documentChanged();
    remark();
    m_changed.start();
}

void Editor::setMonoFamily(const QString &family)
{
    if (m_mono == family || family.isEmpty())
        return;
    m_mono = family;
    Q_EMIT monoFamilyChanged();
}

void Editor::setLinkColor(const QColor &color)
{
    if (m_linkColor == color || !color.isValid())
        return;
    m_linkColor = color;
    Q_EMIT linkColorChanged();
    // The links there are take it (which Undo is not to know of).
    QTextDocument *document = text_();
    if (!document)
        return;
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            const Marks marks = marksIn(fragment.charFormat());
            if (!marks.link.isEmpty() && !isPicture(fragment.charFormat()))
                pieces.append({fragment.position(), fragment.position() + fragment.length(), dress(kindOf(block.blockFormat()), marks)});
        }
    }
    if (pieces.isEmpty())
        return;
    m_loading = true;
    const bool modified = document->isModified();
    document->setUndoRedoEnabled(false);
    QTextCursor cursor(document);
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
    document->setUndoRedoEnabled(true);
    document->setModified(modified);
    m_loading = false;
    kitRedrawTables(document);
}

void Editor::setDark(bool dark)
{
    if (m_dark == dark)
        return;
    m_dark = dark;
    Q_EMIT darkChanged();
    QTextDocument *document = text_();
    if (!document)
        return;
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            const Marks marks = marksIn(fragment.charFormat());
            if (!marks.highlight.isEmpty() && !isPicture(fragment.charFormat()))
                pieces.append({fragment.position(), fragment.position() + fragment.length(), dress(kindOf(block.blockFormat()), marks)});
        }
    }
    if (pieces.isEmpty())
        return;
    m_loading = true;
    const bool modified = document->isModified();
    document->setUndoRedoEnabled(false);
    QTextCursor cursor(document);
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
    document->setUndoRedoEnabled(true);
    document->setModified(modified);
    m_loading = false;
    kitRedrawTables(document);
}

void Editor::setTextScale(qreal scale)
{
    if (!std::isfinite(scale))
        return;
    const qreal clamped = qBound<qreal>(0.75, scale, 1.8);
    if (qFuzzyCompare(m_textScale, clamped))
        return;
    m_textScale = clamped;
    Q_EMIT textScaleChanged();
    QTextDocument *document = text_();
    if (!document)
        return;
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        const int kind = kindOf(block.blockFormat());
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            if (!isPicture(fragment.charFormat()))
                pieces.append({fragment.position(), fragment.position() + fragment.length(), dress(kind, marksIn(fragment.charFormat()))});
        }
    }
    if (pieces.isEmpty())
        return;
    m_loading = true;
    const bool modified = document->isModified();
    document->setUndoRedoEnabled(false);
    QTextCursor cursor(document);
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
    document->setUndoRedoEnabled(true);
    document->setModified(modified);
    m_loading = false;
    kitRedrawTables(document);
}

void Editor::setSortCheckedItems(bool on)
{
    if (m_sortCheckedItems == on)
        return;
    m_sortCheckedItems = on;
    Q_EMIT sortCheckedItemsChanged();
}

void Editor::setAttachments(const QString &directory)
{
    if (m_attachments == directory)
        return;
    m_attachments = directory;
    Q_EMIT attachmentsChanged();
}

void Editor::selectionDrawn()
{
    kitRedrawSelection(m_textEdit, text_(), &m_selected);
}

void Editor::moved()
{
    if (m_pendingAt >= 0 && (m_cursor != m_pendingAt || m_start != m_end))
        m_pendingAt = -1;
    Q_EMIT selectionChanged();
    m_changed.start();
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

// A kind's characters: its size and weight, the marks chosen for them, a
// link's color and line, and for monostyled text its family.
QTextCharFormat Editor::dress(int kind, const Marks &marks) const
{
    QTextCharFormat format;
    format.setProperty(QTextFormat::FontPixelSize, qMax(9, qRound(sizeOf(kind) * m_textScale)));
    format.setFontWeight(headed(kind) || marks.bold ? QFont::Bold : QFont::Normal);
    format.setProperty(BoldProperty, marks.bold);
    format.setFontItalic(marks.italic);
    format.setFontUnderline(marks.underline || !marks.link.isEmpty());
    format.setProperty(UnderlineProperty, marks.underline);
    format.setFontStrikeOut(marks.strike);
    if (kind == Mono) {
        format.setFontFamilies({m_mono});
        format.setFontFixedPitch(true);
    }
    if (!marks.highlight.isEmpty()) {
        const HighlightSwatch sw = highlightSwatch(marks.highlight, m_dark);
        if (sw.bg.isValid()) {
            format.setProperty(HighlightProperty, marks.highlight.toLower());
            format.setBackground(sw.bg);
            if (marks.link.isEmpty())
                format.setForeground(sw.fg);
        }
    }
    if (!marks.link.isEmpty()) {
        format.setAnchor(true);
        format.setAnchorHref(marks.link);
        format.setForeground(m_linkColor);
    }
    return format;
}

// A paragraph's format: what it is, and the inset that leaves room for
// what is drawn before it.
QTextBlockFormat Editor::shape(int kind, int level, bool checked, bool quote) const
{
    QTextBlockFormat format;
    const int depth = isList(kind) ? qBound(0, level, deepest) : 0;
    format.setProperty(KindProperty, kind);
    format.setProperty(LevelProperty, depth);
    format.setProperty(CheckedProperty, kind == Check && checked);
    format.setProperty(QuoteProperty, quote);
    qreal left = quote ? quoteInset : 0;
    if (isList(kind))
        left += (kind == Check ? checkInset : listInset) + depth * levelInset;
    format.setLeftMargin(left);
    // A line more between lines than the type's own, as Notes sets them.
    format.setLineHeight(1, QTextBlockFormat::LineDistanceHeight);
    return format;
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
    // selection, the first one in it.
    cursor.setPosition(qBound(0, m_start != m_end ? qMin(m_start + 1, m_end) : m_cursor, last));
    return cursor.charFormat();
}

QTextBlock Editor::block_() const
{
    const QTextDocument *document = text_();
    return document ? document->findBlock(m_start != m_end ? m_start : m_cursor) : QTextBlock();
}

bool Editor::bold() const { return charFormat().boolProperty(BoldProperty); }
bool Editor::italic() const { return charFormat().fontItalic(); }
bool Editor::underline() const { return marksIn(charFormat()).underline; }
bool Editor::strike() const { return charFormat().fontStrikeOut(); }
QString Editor::highlight() const { return charFormat().stringProperty(HighlightProperty); }
QString Editor::kind() const { return nameOf(kindOf(block_().blockFormat())); }
bool Editor::quote() const { return block_().blockFormat().boolProperty(QuoteProperty); }
bool Editor::checked() const { return block_().blockFormat().boolProperty(CheckedProperty); }

QString Editor::link() const
{
    const int at = m_start != m_end ? m_start : m_cursor;
    QVariantMap found = linkAt(at);
    // (An insertion point after a link's last letter is still at it.)
    if (found.isEmpty() && m_start == m_end && at > 0)
        found = linkAt(at - 1);
    return found.value(QStringLiteral("link")).toString();
}

void Editor::contentsChanged(int position, int removed, int added)
{
    if (m_loading)
        return;
    kitRedrawTables(text_());
    if (m_pendingAt >= 0 && added > 0 && position == m_pendingAt) {
        m_typed = m_pending;
        m_typedAt = m_pendingAt;
    }
    m_pendingAt = -1;
    m_touchedFrom = m_touchedFrom < 0 ? position : qMin(m_touchedFrom, position);
    m_touchedTo = qMax(m_touchedTo, position + added);
    m_added = removed == 0 ? added : 0;
    if (!m_settling) {
        m_settling = true;
        QMetaObject::invokeMethod(this, &Editor::settle, Qt::QueuedConnection);
    }
    m_changed.start();
}

// A paragraph as its kind has it: its inset, and every character in the
// kind's size and weight with only its marks kept. True when it wasn't.
bool Editor::tidy(const QTextBlock &block)
{
    bool changed = false;
    const QTextBlockFormat have = block.blockFormat();
    int kind = kindOf(have);
    // A list of Qt's own (pasted or dropped in): ours of the like kind.
    if (QTextList *list = block.textList()) {
        if (kind == Body)
            kind = list->format().style() <= QTextListFormat::ListDecimal ? Number : Bullet;
        list->remove(block);
        changed = true;
    }
    const QTextBlockFormat want = shape(kind, levelOf(have), have.boolProperty(CheckedProperty), have.boolProperty(QuoteProperty));
    if (changed || have != want) {
        QTextCursor(block).setBlockFormat(want);
        changed = true;
    }
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    for (auto it = block.begin(); !it.atEnd(); ++it) {
        const QTextFragment fragment = it.fragment();
        // (A picture is as it was put in.)
        if (isPicture(fragment.charFormat()))
            continue;
        const QTextCharFormat format = dress(kind, marksIn(fragment.charFormat()));
        if (fragment.charFormat() != format)
            pieces.append({fragment.position(), fragment.position() + fragment.length(), format});
    }
    QTextCursor cursor(block);
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
        changed = true;
    }
    // (What a paragraph begins with is no link: Return after one makes a
    // paragraph of plain text.)
    Marks own = marksIn(block.charFormat());
    own.link.clear();
    const QTextCharFormat format = dress(kind, own);
    if (block.charFormat() != format) {
        QTextCursor(block).setBlockCharFormat(format);
        changed = true;
    }
    return changed;
}

// After a change of the TextEdit's own, as one step with it for Undo: what
// was just typed takes the marks chosen for it; every paragraph the change
// touched is dressed as its kind; and "* ", "- " or "1. " typed where a
// paragraph of body text begins makes it a list's item.
void Editor::settle()
{
    m_settling = false;
    QTextDocument *document = text_();
    const int from = m_touchedFrom, to = m_touchedTo, typedAt = m_typedAt, added = m_added;
    const bool keyed = m_keyed;
    m_touchedFrom = m_touchedTo = m_typedAt = -1;
    m_added = 0;
    m_keyed = false;
    if (!document || from < 0)
        return;
    m_loading = true;
    const int last = document->characterCount() - 1;
    // Looked at first, changed after: an edit block that changes nothing
    // would still close the step before it.
    const bool typed = typedAt >= 0 && m_cursor > typedAt && m_cursor <= last;
    int list = -1;
    QTextBlock at = document->findBlock(qBound(0, m_cursor, last));
    if (added == 1 && m_start == m_end && at.isValid() && kindOf(at.blockFormat()) == Body && m_cursor == at.position() + at.length() - 1
        && !tableAt(at.position())) {
        const QString text = at.text();
        list = text == QLatin1String("* ") ? Bullet : text == QLatin1String("- ") ? Dash : text == QLatin1String("1. ") ? Number : -1;
    }
    // What is typed after a link's last letter is not the link's. (Typed:
    // what Undo brings back is as it was.)
    const auto hrefAt = [document](int place) {
        QTextCursor look(document);
        look.setPosition(place + 1);
        const QTextCharFormat format = look.charFormat();
        return format.isAnchor() && !isPicture(format) ? format.anchorHref() : QString();
    };
    bool beyond = false;
    if (keyed && added > 0 && from > 0 && to == from + added && to <= last && document->findBlock(from) == document->findBlock(to - 1)
        && document->findBlock(from - 1) == document->findBlock(from)) {
        const QString before = hrefAt(from - 1);
        beyond = !before.isEmpty() && (typed ? m_typed.anchorHref() == before : true);
        for (int place = from; place < to && beyond && !typed; ++place)
            beyond = hrefAt(place) == before;
        beyond = beyond && (to >= last || document->characterAt(to) == QChar::ParagraphSeparator || hrefAt(to) != before);
    }
    // A web address typed and then left (a space, or Return) is a link.
    int wordFrom = -1, wordTo = -1;
    if (keyed && added == 1 && m_start == m_end && m_cursor > 0 && m_cursor <= last) {
        const QChar left = document->characterAt(m_cursor - 1);
        if (left.isSpace() || left == QChar::ParagraphSeparator) {
            const QTextBlock before = document->findBlock(m_cursor - 1);
            const QString text = before.text();
            int end = m_cursor - 1 - before.position(), start = end;
            while (start > 0 && !text.at(start - 1).isSpace())
                --start;
            end = start + addressLength(text.mid(start, end - start));
            if (end > start && kindOf(before.blockFormat()) != Mono && isAddress(text.mid(start, end - start))) {
                bool free = true;
                for (int place = start; place < end && free; ++place)
                    free = hrefAt(before.position() + place).isEmpty() && text.at(place) != pictureChar;
                if (free) {
                    wordFrom = before.position() + start;
                    wordTo = before.position() + end;
                }
            }
        }
    }
    bool untidy = typed || list >= 0 || beyond || wordFrom >= 0;
    QList<QTextBlock> blocks;
    for (QTextBlock block = document->findBlock(qBound(0, from, last)); block.isValid() && block.position() <= to; block = block.next())
        blocks.append(block);
    if (!untidy) {
        // (A copy of the document is not at hand to try on: ask each block
        // what tidy() would ask.)
        for (const QTextBlock &block : std::as_const(blocks)) {
            const QTextBlockFormat have = block.blockFormat();
            const int kind = kindOf(have);
            if (block.textList() || have != shape(kind, levelOf(have), have.boolProperty(CheckedProperty), have.boolProperty(QuoteProperty))) {
                untidy = true;
                break;
            }
            Marks own = marksIn(block.charFormat());
            own.link.clear();
            if (block.charFormat() != dress(kind, own)) {
                untidy = true;
                break;
            }
            for (auto it = block.begin(); !it.atEnd() && !untidy; ++it) {
                const QTextCharFormat have = it.fragment().charFormat();
                untidy = !isPicture(have) && have != dress(kind, marksIn(have));
            }
            if (untidy)
                break;
        }
    }
    if (untidy) {
        QTextCursor cursor(document);
        cursor.joinPreviousEditBlock();
        if (typed) {
            cursor.setPosition(typedAt);
            cursor.setPosition(m_cursor, QTextCursor::KeepAnchor);
            cursor.setCharFormat(m_typed);
        }
        for (const QTextBlock &block : std::as_const(blocks))
            tidy(block);
        const auto relink = [this, document](int start, int end, const QString &link) {
            struct Piece {
                int from, to;
                QTextCharFormat format;
            };
            QList<Piece> pieces;
            const QTextBlock block = document->findBlock(start);
            for (auto it = block.begin(); !it.atEnd(); ++it) {
                const QTextFragment fragment = it.fragment();
                const int a = qMax(fragment.position(), start), b = qMin(fragment.position() + fragment.length(), end);
                if (a >= b || isPicture(fragment.charFormat()))
                    continue;
                Marks marks = marksIn(fragment.charFormat());
                marks.link = link;
                pieces.append({a, b, dress(kindOf(block.blockFormat()), marks)});
            }
            QTextCursor change(document);
            for (const Piece &piece : std::as_const(pieces)) {
                change.setPosition(piece.from);
                change.setPosition(piece.to, QTextCursor::KeepAnchor);
                change.setCharFormat(piece.format);
            }
        };
        if (beyond)
            relink(from, to, QString());
        if (wordFrom >= 0) {
            const QString word = document->findBlock(wordFrom).text().mid(wordFrom - document->findBlock(wordFrom).position(), wordTo - wordFrom);
            relink(wordFrom, wordTo, word.startsWith(QLatin1String("www."), Qt::CaseInsensitive) ? QStringLiteral("https://") + word : word);
        }
        if (list >= 0) {
            const bool quoted = at.blockFormat().boolProperty(QuoteProperty);
            cursor.setPosition(at.position());
            cursor.setPosition(at.position() + at.length() - 1, QTextCursor::KeepAnchor);
            cursor.removeSelectedText();
            cursor.setBlockFormat(shape(list, 0, false, quoted));
        }
        cursor.endEditBlock();
    }
    m_loading = false;
    kitRedrawTables(document);
    remark();
    m_changed.start();
    m_told.start();
}

// The marks before list items and the bars beside quotes, as the document
// now stands. A numbered item counts on from the one before it at its
// level; an item of another kind at its level or above, or anything that
// is no item, starts the count again (as notes.mjs writes the numbers).
void Editor::remark()
{
    QVariantList made;
    const QTextDocument *document = text_();
    QList<int> numbers;
    for (QTextBlock block = document ? document->begin() : QTextBlock(); block.isValid(); block = block.next()) {
        const QTextBlockFormat format = block.blockFormat();
        const int kind = kindOf(format), level = isList(kind) ? levelOf(format) : 0;
        const bool quoted = format.boolProperty(QuoteProperty);
        int number = 0;
        if (kind == Number) {
            numbers.resize(level + 1);
            number = ++numbers[level];
        } else if (isList(kind)) {
            if (numbers.size() > level)
                numbers.resize(level);
        } else {
            numbers.clear();
        }
        if (!isList(kind) && !quoted)
            continue;
        made.append(QVariantMap{
            {QStringLiteral("kind"), nameOf(kind)},
            {QStringLiteral("level"), level},
            {QStringLiteral("checked"), format.boolProperty(CheckedProperty)},
            {QStringLiteral("number"), number},
            {QStringLiteral("quote"), quoted},
            {QStringLiteral("start"), block.position()},
            {QStringLiteral("last"), block.position() + block.length() - 1},
            {QStringLiteral("x"), format.leftMargin()},
        });
    }
    if (made != m_markers) {
        m_markers = made;
        Q_EMIT markersChanged();
    }
    // The tables, and where each cell's text begins and ends.
    QVariantList tables;
    const QList<QTextFrame *> frames = document ? document->rootFrame()->childFrames() : QList<QTextFrame *>();
    for (QTextFrame *frame : frames) {
        auto *table = qobject_cast<QTextTable *>(frame);
        if (!table)
            continue;
        QVariantList cells;
        for (int row = 0; row < table->rows(); ++row) {
            for (int column = 0; column < table->columns(); ++column) {
                const QTextTableCell cell = table->cellAt(row, column);
                cells << cell.firstPosition() << cell.lastPosition();
            }
        }
        tables.append(QVariantMap{
            {QStringLiteral("start"), table->firstPosition()},
            {QStringLiteral("end"), table->lastPosition()},
            {QStringLiteral("rows"), table->rows()},
            {QStringLiteral("columns"), table->columns()},
            {QStringLiteral("cells"), cells},
        });
    }
    if (tables != m_tables) {
        m_tables = tables;
        Q_EMIT tablesChanged();
    }
}

void Editor::changeChars(const std::function<void(Marks &)> &change)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    if (m_start == m_end) {
        const QTextBlock block = document->findBlock(m_cursor);
        const int kind = kindOf(block.blockFormat());
        Marks marks = marksIn(charFormat());
        change(marks);
        m_pending = dress(kind, marks);
        m_pendingAt = m_cursor;
        // An empty paragraph takes it as its own: what is typed there
        // gets its format from the paragraph.
        if (block.isValid() && block.length() <= 1) {
            m_loading = true;
            QTextCursor(block).setBlockCharFormat(m_pending);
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
    QList<QPair<QTextBlock, QTextCharFormat>> bare;
    // (A range of cells is a rectangle of them: the cells beside it lie
    // between its ends in the document, and are not of it.)
    const Chosen cells = chosen();
    for (QTextBlock block = document->findBlock(m_start); block.isValid() && block.position() < m_end; block = block.next()) {
        if (cells.range && tableAt(block.position()) == cells.table) {
            const QTextTableCell cell = cells.table->cellAt(block.position());
            if (cell.row() < cells.row || cell.row() >= cells.row + cells.rows || cell.column() < cells.column || cell.column() >= cells.column + cells.columns)
                continue;
        }
        const int kind = kindOf(block.blockFormat());
        if (block.length() <= 1) {
            Marks marks = marksIn(block.charFormat());
            marks.link.clear();
            change(marks);
            bare.append({block, dress(kind, marks)});
        }
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            const int from = qMax(fragment.position(), m_start), to = qMin(fragment.position() + fragment.length(), m_end);
            if (from >= to || isPicture(fragment.charFormat()))
                continue;
            Marks marks = marksIn(fragment.charFormat());
            change(marks);
            pieces.append({from, to, dress(kind, marks)});
        }
    }
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
    for (const auto &[block, format] : std::as_const(bare))
        QTextCursor(block).setBlockCharFormat(format);
    cursor.endEditBlock();
    m_changed.start();
}

void Editor::setBold(bool on) { changeChars([on](Marks &marks) { marks.bold = on; }); }
void Editor::setItalic(bool on) { changeChars([on](Marks &marks) { marks.italic = on; }); }
void Editor::setUnderline(bool on) { changeChars([on](Marks &marks) { marks.underline = on; }); }
void Editor::setStrike(bool on) { changeChars([on](Marks &marks) { marks.strike = on; }); }
void Editor::setHighlight(const QString &color)
{
    const QString k = color.trimmed().toLower();
    changeChars([k](Marks &marks) { marks.highlight = (marks.highlight == k) ? QString() : k; });
}

// Every character of a paragraph in another kind's dress, its marks kept.
void Editor::redress(const QTextBlock &block, int kind)
{
    struct Piece {
        int from, to;
        QTextCharFormat format;
    };
    QList<Piece> pieces;
    for (auto it = block.begin(); !it.atEnd(); ++it) {
        const QTextFragment fragment = it.fragment();
        if (isPicture(fragment.charFormat()))
            continue;
        pieces.append({fragment.position(), fragment.position() + fragment.length(), dress(kind, marksIn(fragment.charFormat()))});
    }
    QTextCursor cursor(block);
    for (const Piece &piece : std::as_const(pieces)) {
        cursor.setPosition(piece.from);
        cursor.setPosition(piece.to, QTextCursor::KeepAnchor);
        cursor.setCharFormat(piece.format);
    }
    Marks own = marksIn(block.charFormat());
    own.link.clear();
    QTextCursor(block).setBlockCharFormat(dress(kind, own));
}

void Editor::changeBlocks(const std::function<void(int &, int &, bool &, bool &)> &change)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    const int from = m_start != m_end ? m_start : m_cursor;
    // A selection that ends where a paragraph begins doesn't take it in.
    const int to = m_start != m_end ? m_end - 1 : m_cursor;
    QList<QTextBlock> blocks;
    // (A cell is body text and stays it.)
    for (QTextBlock block = document->findBlock(from); block.isValid() && block.position() <= to; block = block.next()) {
        if (!tableAt(block.position()))
            blocks.append(block);
    }
    if (blocks.isEmpty())
        return;
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    for (const QTextBlock &block : std::as_const(blocks)) {
        const QTextBlockFormat format = block.blockFormat();
        const int was = kindOf(format);
        int kind = was, level = levelOf(format);
        bool checked = format.boolProperty(CheckedProperty), quoted = format.boolProperty(QuoteProperty);
        change(kind, level, checked, quoted);
        if (kind != was)
            redress(block, kind);
        const QTextBlockFormat now = shape(kind, level, checked, quoted);
        if (now != format)
            QTextCursor(block).setBlockFormat(now);
    }
    cursor.endEditBlock();
    m_changed.start();
}

void Editor::setKind(const QString &name)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    int target = kindNamed(name);
    if (isList(target)) {
        const int from = m_start != m_end ? m_start : m_cursor, to = m_start != m_end ? m_end - 1 : m_cursor;
        bool all = true;
        for (QTextBlock block = document->findBlock(from); block.isValid() && block.position() <= to && all; block = block.next())
            all = kindOf(block.blockFormat()) == target;
        if (all)
            target = Body;
    }
    changeBlocks([target](int &kind, int &level, bool &checked, bool &) {
        if (kind != target)
            checked = false;
        kind = target;
        if (!isList(kind))
            level = 0;
    });
}

void Editor::setQuote(bool on)
{
    changeBlocks([on](int &, int &, bool &, bool &quoted) { quoted = on; });
}

void Editor::setChecked(bool on)
{
    changeBlocks([on](int &kind, int &, bool &checked, bool &) {
        if (kind == Check)
            checked = on;
    });
    if (m_sortCheckedItems)
        sortCheckedAround(m_start != m_end ? m_start : m_cursor);
}

void Editor::toggleChecked(int position)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    const QTextBlock block = document->findBlock(position);
    if (!block.isValid())
        return;
    const QTextBlockFormat format = block.blockFormat();
    if (kindOf(format) != Check)
        return;
    const bool nextChecked = !format.boolProperty(CheckedProperty);
    QTextCursor(block).setBlockFormat(shape(Check, levelOf(format), nextChecked, format.boolProperty(QuoteProperty)));
    if (m_sortCheckedItems)
        sortCheckedAround(block.position());
}

void Editor::sortCheckedAround(int position, bool force)
{
    if (!force && !m_sortCheckedItems)
        return;
    QTextDocument *document = text_();
    if (!document)
        return;
    const QTextBlock anchor = document->findBlock(position);
    if (!anchor.isValid() || kindOf(anchor.blockFormat()) != Check || tableAt(anchor.position()) != nullptr)
        return;
    QTextBlock first = anchor;
    while (first.previous().isValid()
           && kindOf(first.previous().blockFormat()) == Check
           && tableAt(first.previous().position()) == nullptr) {
        first = first.previous();
    }
    QTextBlock last = anchor;
    while (last.next().isValid()
           && kindOf(last.next().blockFormat()) == Check
           && tableAt(last.next().position()) == nullptr) {
        last = last.next();
    }
    if (first == last)
        return;

    struct Run {
        QString text;
        QTextCharFormat format;
    };
    struct Row {
        QTextBlockFormat blockFormat;
        bool checked = false;
        QList<Run> runs;
    };

    QList<Row> uncheckedRows;
    QList<Row> checkedRows;
    bool sawChecked = false;
    bool needsSort = false;
    for (QTextBlock b = first; b.isValid(); b = b.next()) {
        Row row;
        row.blockFormat = b.blockFormat();
        row.checked = row.blockFormat.boolProperty(CheckedProperty);
        if (row.checked)
            sawChecked = true;
        else if (sawChecked)
            needsSort = true;
        for (auto it = b.begin(); !it.atEnd(); ++it) {
            const QTextFragment frag = it.fragment();
            if (frag.isValid())
                row.runs.append({frag.text(), frag.charFormat()});
        }
        if (row.checked)
            checkedRows.append(row);
        else
            uncheckedRows.append(row);
        if (b == last)
            break;
    }
    if (!needsSort)
        return;

    QList<Row> ordered;
    ordered.reserve(uncheckedRows.size() + checkedRows.size());
    ordered.append(uncheckedRows);
    ordered.append(checkedRows);

    const int rangeStart = first.position();
    const int rangeEnd = last.position() + qMax(0, last.length() - 1);
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    cursor.setPosition(rangeStart);
    cursor.setPosition(rangeEnd, QTextCursor::KeepAnchor);
    cursor.removeSelectedText();
    for (int i = 0; i < ordered.size(); ++i) {
        if (i > 0)
            cursor.insertBlock();
        cursor.setBlockFormat(ordered[i].blockFormat);
        if (ordered[i].runs.isEmpty()) {
            cursor.setBlockCharFormat(dress(Check, {}));
        } else {
            for (const Run &r : std::as_const(ordered[i].runs))
                cursor.insertText(r.text, r.format);
        }
    }
    cursor.endEditBlock();
    remark();
}

void Editor::moveCheckedToBottom()
{
    QTextDocument *document = text_();
    if (!document)
        return;
    const int pos = m_start != m_end ? m_start : m_cursor;
    const QTextBlock at = document->findBlock(pos);
    if (at.isValid() && kindOf(at.blockFormat()) == Check && tableAt(at.position()) == nullptr) {
        sortCheckedAround(pos, true);
        return;
    }
    // Outside a specific checklist: sort every checklist group in the note.
    QList<int> starts;
    bool inGroup = false;
    for (QTextBlock b = document->begin(); b.isValid(); b = b.next()) {
        const bool isChk = kindOf(b.blockFormat()) == Check && tableAt(b.position()) == nullptr;
        if (isChk && !inGroup)
            starts.append(b.position());
        inGroup = isChk;
    }
    for (int i = starts.size() - 1; i >= 0; --i)
        sortCheckedAround(starts[i], true);
}

void Editor::setAllChecked(bool on)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    const int pos = m_start != m_end ? m_start : m_cursor;
    const QTextBlock at = document->findBlock(pos);
    QTextBlock first, last;
    if (at.isValid() && kindOf(at.blockFormat()) == Check && tableAt(at.position()) == nullptr) {
        first = at;
        while (first.previous().isValid() && kindOf(first.previous().blockFormat()) == Check && tableAt(first.previous().position()) == nullptr)
            first = first.previous();
        last = at;
        while (last.next().isValid() && kindOf(last.next().blockFormat()) == Check && tableAt(last.next().position()) == nullptr)
            last = last.next();
    }
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    for (QTextBlock b = first.isValid() ? first : document->begin(); b.isValid(); b = b.next()) {
        if (kindOf(b.blockFormat()) == Check && tableAt(b.position()) == nullptr) {
            const QTextBlockFormat fmt = b.blockFormat();
            QTextCursor(b).setBlockFormat(shape(Check, levelOf(fmt), on, fmt.boolProperty(QuoteProperty)));
        }
        if (last.isValid() && b == last)
            break;
    }
    cursor.endEditBlock();
    remark();
}

void Editor::deleteChecked()
{
    QTextDocument *document = text_();
    if (!document)
        return;
    const int pos = m_start != m_end ? m_start : m_cursor;
    const QTextBlock at = document->findBlock(pos);
    QTextBlock first, last;
    if (at.isValid() && kindOf(at.blockFormat()) == Check && tableAt(at.position()) == nullptr) {
        first = at;
        while (first.previous().isValid() && kindOf(first.previous().blockFormat()) == Check && tableAt(first.previous().position()) == nullptr)
            first = first.previous();
        last = at;
        while (last.next().isValid() && kindOf(last.next().blockFormat()) == Check && tableAt(last.next().position()) == nullptr)
            last = last.next();
    }
    QList<int> blockNums;
    for (QTextBlock b = first.isValid() ? first : document->begin(); b.isValid(); b = b.next()) {
        if (kindOf(b.blockFormat()) == Check && b.blockFormat().boolProperty(CheckedProperty) && tableAt(b.position()) == nullptr)
            blockNums.append(b.blockNumber());
        if (last.isValid() && b == last)
            break;
    }
    if (blockNums.isEmpty())
        return;
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    for (int i = blockNums.size() - 1; i >= 0; --i) {
        const QTextBlock b = document->findBlockByNumber(blockNums[i]);
        if (!b.isValid())
            continue;
        QTextCursor c(b);
        c.select(QTextCursor::BlockUnderCursor);
        if (b.next().isValid()) {
            c.setPosition(b.position());
            c.setPosition(b.next().position(), QTextCursor::KeepAnchor);
            c.removeSelectedText();
        } else if (b.previous().isValid()) {
            c.setPosition(b.previous().position() + qMax(0, b.previous().length() - 1));
            c.setPosition(b.position() + qMax(0, b.length() - 1), QTextCursor::KeepAnchor);
            c.removeSelectedText();
        } else {
            c.removeSelectedText();
            c.setBlockFormat(shape(Body, 0, false, false));
        }
    }
    cursor.endEditBlock();
    remark();
}

bool Editor::indent(int by)
{
    QTextDocument *document = text_();
    if (!document)
        return false;
    const int from = m_start != m_end ? m_start : m_cursor, to = m_start != m_end ? m_end - 1 : m_cursor;
    bool any = false;
    for (QTextBlock block = document->findBlock(from); block.isValid() && block.position() <= to && !any; block = block.next())
        any = isList(kindOf(block.blockFormat()));
    if (!any)
        return false;
    changeBlocks([by](int &kind, int &level, bool &, bool &) {
        if (isList(kind))
            level = qBound(0, level + by, deepest);
    });
    return true;
}

bool Editor::returnKey()
{
    QTextDocument *document = text_();
    if (!document || m_start != m_end)
        return false;
    const QTextBlock block = document->findBlock(m_cursor);
    const QTextBlockFormat format = block.blockFormat();
    const int kind = kindOf(format), level = levelOf(format);
    const bool quoted = format.boolProperty(QuoteProperty);
    const bool bare = block.length() <= 1;
    QTextCursor cursor(document);
    cursor.setPosition(m_cursor);
    if (isList(kind) && bare) {
        // An empty item: a level out, and at the first level out of the list.
        cursor.beginEditBlock();
        cursor.setBlockFormat(level > 0 ? shape(kind, level - 1, false, quoted) : shape(Body, 0, false, quoted));
        if (level == 0)
            redress(block, Body);
        cursor.endEditBlock();
        m_changed.start();
        return true;
    }
    if (quoted && bare && kind == Body) {
        cursor.setBlockFormat(shape(Body, 0, false, false));
        m_changed.start();
        return true;
    }
    if (headed(kind)) {
        // After a title or a heading comes body text.
        cursor.insertBlock(shape(Body, 0, false, quoted), dress(Body, {}));
        return true;
    }
    if (kind == Check && format.boolProperty(CheckedProperty)) {
        // The next item starts unchecked.
        cursor.insertBlock(shape(Check, level, false, quoted));
        return true;
    }
    return false;
}

bool Editor::backspaceKey()
{
    QTextDocument *document = text_();
    if (!document || m_start != m_end)
        return false;
    const QTextBlock block = document->findBlock(m_cursor);
    if (m_cursor != block.position())
        return false;
    const QTextBlockFormat format = block.blockFormat();
    const int kind = kindOf(format);
    const bool quoted = format.boolProperty(QuoteProperty);
    if (!isList(kind) && !quoted)
        return false;
    QTextCursor cursor(block);
    cursor.beginEditBlock();
    if (isList(kind)) {
        redress(block, Body);
        cursor.setBlockFormat(shape(Body, 0, false, quoted));
    } else {
        cursor.setBlockFormat(shape(kind, 0, false, false));
    }
    cursor.endEditBlock();
    m_changed.start();
    return true;
}

// A paragraph's text between two places, as runs.
QVariantList Editor::runsOf(const QTextBlock &block, int from, int to) const
{
    QVariantList runs;
    for (auto it = block.begin(); !it.atEnd(); ++it) {
        const QTextFragment fragment = it.fragment();
        const int start = qMax(fragment.position(), from), end = qMin(fragment.position() + fragment.length(), to);
        if (start >= end)
            continue;
        if (isPicture(fragment.charFormat())) {
            // One run for each picture, though like ones side by side
            // are one fragment.
            QVariantMap run = runOf(QString(pictureChar), {});
            run.insert(QStringLiteral("picture"), pictureName(fragment.charFormat()));
            for (int n = start; n < end; ++n)
                runs.append(run);
            continue;
        }
        const Marks read = marksIn(fragment.charFormat());
        const QString text = fragment.text().mid(start - fragment.position(), end - start);
        if (!runs.isEmpty()) {
            QVariantMap before = runs.last().toMap();
            const Marks last = marksOf(before);
            if (!before.contains(QStringLiteral("picture")) && last.bold == read.bold && last.italic == read.italic && last.underline == read.underline
                && last.strike == read.strike && last.link == read.link && last.highlight == read.highlight) {
                before.insert(QStringLiteral("text"), before.value(QStringLiteral("text")).toString() + text);
                runs.last() = before;
                continue;
            }
        }
        runs.append(runOf(text, read));
    }
    return runs;
}

// A cell as one paragraph of body text, cut to two places: were it given
// more paragraphs than one (a paste Qt did), a line's end stands between
// them.
QVariantMap Editor::cellOf(const QTextTableCell &cell, int from, int to) const
{
    QVariantList runs;
    const QTextDocument *document = text_();
    bool first = true;
    for (QTextBlock block = document->findBlock(cell.firstPosition()); block.isValid() && block.position() <= cell.lastPosition(); block = block.next()) {
        if (!first && block.position() > from && block.position() <= to)
            runs.append(runOf(QString(QChar::LineSeparator), {}));
        runs += runsOf(block, from, to);
        first = false;
    }
    return {
        {QStringLiteral("kind"), nameOf(Body)},
        {QStringLiteral("level"), 0},
        {QStringLiteral("checked"), false},
        {QStringLiteral("quote"), false},
        {QStringLiteral("runs"), runs},
    };
}

// The paragraphs between two places, the first and the last cut to them.
// A table wholly between them, or the cells of one that are (a rectangle
// of them, as a selection among cells is), is a table: each cell a
// paragraph that says which table, row and column. What is within one
// cell is that much of its text, of no table.
QVariantList Editor::taken(int from, int to) const
{
    QVariantList list;
    const QTextDocument *document = text_();
    if (!document)
        return list;
    int tables = 0;
    QTextBlock block = document->findBlock(from);
    while (block.isValid() && block.position() < qMax(to, from + 1)) {
        if (QTextTable *table = tableAt(block.position())) {
            const int first = table->firstPosition(), last = table->lastPosition();
            const bool whole = from <= first && to >= last;
            const QTextTableCell a = whole ? table->cellAt(0, 0) : table->cellAt(qBound(first, from, last));
            const QTextTableCell b = whole ? table->cellAt(table->rows() - 1, table->columns() - 1) : table->cellAt(qBound(first, to, last));
            if (a.isValid() && b.isValid() && !whole && a == b) {
                list.append(cellOf(a, from, to));
            } else if (a.isValid() && b.isValid()) {
                const int top = qMin(a.row(), b.row()), bottom = qMax(a.row(), b.row());
                const int left = qMin(a.column(), b.column()), right = qMax(a.column(), b.column());
                ++tables;
                for (int row = top; row <= bottom; ++row) {
                    for (int column = left; column <= right; ++column) {
                        QVariantMap paragraph = cellOf(table->cellAt(row, column), 0, document->characterCount());
                        paragraph.insert(QStringLiteral("table"), tables);
                        paragraph.insert(QStringLiteral("row"), row - top);
                        paragraph.insert(QStringLiteral("column"), column - left);
                        list.append(paragraph);
                    }
                }
            }
            if (to <= from)
                break;
            block = document->findBlock(last).next();
            continue;
        }
        const QTextBlockFormat format = block.blockFormat();
        list.append(QVariantMap{
            {QStringLiteral("kind"), nameOf(kindOf(format))},
            {QStringLiteral("level"), levelOf(format)},
            {QStringLiteral("checked"), format.boolProperty(CheckedProperty)},
            {QStringLiteral("quote"), format.boolProperty(QuoteProperty)},
            {QStringLiteral("runs"), runsOf(block, from, to)},
        });
        if (to <= from)
            break;
        block = block.next();
    }
    return list;
}

QVariantList Editor::paragraphs() const
{
    const QTextDocument *document = text_();
    return document ? taken(0, document->characterCount()) : QVariantList();
}

// A paragraph's runs put in at a cursor, in a kind's dress.
void Editor::runsIn(QTextCursor &cursor, int kind, const QVariantList &runs)
{
    for (const QVariant &each : runs) {
        const QVariantMap run = each.toMap();
        const QString name = run.value(QStringLiteral("picture")).toString();
        if (!name.isEmpty() && !name.contains(QLatin1Char('/')))
            cursor.insertText(QString(pictureChar), picture(kind, name));
        else
            cursor.insertText(run.value(QStringLiteral("text")).toString().remove(pictureChar), dress(kind, marksOf(run)));
    }
}

// Paragraphs put in at a cursor: the first into the paragraph the cursor
// is in (which takes its kind if it was empty), each of the others in one
// of its own. A table's cells make a table, which leaves what was before
// the cursor in a paragraph over it and what was after in one under it
// (the next paragraph goes into that one). In a cell nothing of the kind:
// each paragraph is a line of the cell's text, a table's cells too.
void Editor::put(QTextCursor &cursor, const QVariantList &paragraphs)
{
    bool first = true;
    const bool inCell = cursor.currentTable() != nullptr;
    for (int at = 0; at < paragraphs.size(); ++at) {
        const QVariantMap paragraph = paragraphs.at(at).toMap();
        const int which = paragraph.value(QStringLiteral("table")).toInt();
        if (inCell) {
            if (!first)
                cursor.insertText(QString(which > 0 && paragraph.value(QStringLiteral("column")).toInt() > 0 ? QChar(QLatin1Char('\t')) : QChar(QChar::LineSeparator)), dress(Body, {}));
            first = false;
            runsIn(cursor, Body, paragraph.value(QStringLiteral("runs")).toList());
            continue;
        }
        if (which > 0) {
            int end = at, rows = 0, columns = 0;
            for (; end < paragraphs.size() && paragraphs.at(end).toMap().value(QStringLiteral("table")).toInt() == which; ++end) {
                const QVariantMap cell = paragraphs.at(end).toMap();
                rows = qMax(rows, cell.value(QStringLiteral("row")).toInt() + 1);
                columns = qMax(columns, cell.value(QStringLiteral("column")).toInt() + 1);
            }
            rows = qBound(1, rows, 500);
            columns = qBound(1, columns, 64);
            QTextTable *table = cursor.insertTable(rows, columns, tableShape(columns));
            dressCells(table, 0, 0, rows, columns);
            for (int k = at; k < end; ++k) {
                const QVariantMap entry = paragraphs.at(k).toMap();
                const QTextTableCell cell = table->cellAt(entry.value(QStringLiteral("row")).toInt(), entry.value(QStringLiteral("column")).toInt());
                if (!cell.isValid())
                    continue;
                QTextCursor in = cell.lastCursorPosition();
                if (cell.lastPosition() > cell.firstPosition())
                    in.insertText(QString(QChar::LineSeparator), dress(Body, {}));
                runsIn(in, Body, entry.value(QStringLiteral("runs")).toList());
            }
            cursor.setPosition(table->lastPosition() + 1);
            first = true;
            at = end - 1;
            continue;
        }
        int kind = kindNamed(paragraph.value(QStringLiteral("kind")).toString());
        const QTextBlockFormat format = shape(kind, paragraph.value(QStringLiteral("level")).toInt(), paragraph.value(QStringLiteral("checked")).toBool(),
                                              paragraph.value(QStringLiteral("quote")).toBool());
        if (!first) {
            cursor.insertBlock(format, dress(kind, {}));
        } else if (cursor.block().length() <= 1) {
            cursor.setBlockFormat(format);
            cursor.setBlockCharFormat(dress(kind, {}));
        } else {
            kind = kindOf(cursor.blockFormat());
        }
        first = false;
        runsIn(cursor, kind, paragraph.value(QStringLiteral("runs")).toList());
    }
    // (What a table left under it, with nothing put in it, is body text.)
    if (first && !inCell && !paragraphs.isEmpty() && cursor.block().length() <= 1) {
        cursor.setBlockFormat(shape(Body, 0, false, false));
        cursor.setBlockCharFormat(dress(Body, {}));
    }
}

// Text from elsewhere put in at a cursor, what is a web address in it a
// link (not in monostyled text, which is as it was written).
void Editor::putText(QTextCursor &cursor, const QString &text)
{
    static const QRegularExpression address(QStringLiteral(R"(https?://[^\s<>/][^\s<>]*)"), QRegularExpression::CaseInsensitiveOption);
    const int kind = kindOf(cursor.blockFormat());
    Marks marks = marksIn(cursor.charFormat());
    marks.link.clear();
    QString clean = QString(text).remove(pictureChar);
    // (In a cell a new line is a line of the cell's.)
    if (cursor.currentTable())
        clean.replace(QLatin1String("\r\n"), QString(QChar::LineSeparator)).replace(QLatin1Char('\n'), QChar::LineSeparator).replace(QChar::ParagraphSeparator, QChar::LineSeparator);
    if (kind == Mono) {
        cursor.insertText(clean, dress(kind, marks));
        return;
    }
    int from = 0;
    for (auto it = address.globalMatch(clean); it.hasNext();) {
        const QRegularExpressionMatch match = it.next();
        const int length = addressLength(match.captured());
        const QString url = match.captured().left(length);
        if (!isAddress(url))
            continue;
        if (match.capturedStart() > from)
            cursor.insertText(clean.mid(from, match.capturedStart() - from), dress(kind, marks));
        Marks linked = marks;
        linked.link = url;
        cursor.insertText(url, dress(kind, linked));
        from = match.capturedStart() + length;
    }
    if (from < clean.size())
        cursor.insertText(clean.mid(from), dress(kind, marks));
}

void Editor::setParagraphs(const QVariantList &paragraphs)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    m_loading = true;
    m_pendingAt = -1;
    // What was still to be settled or told of the note before is dropped:
    // it is not this one's.
    m_touchedFrom = m_touchedTo = m_typedAt = -1;
    m_told.stop();
    // The marks go first: they say places in the text that is going.
    if (!m_markers.isEmpty()) {
        m_markers.clear();
        Q_EMIT markersChanged();
    }
    document->setUndoRedoEnabled(false);
    document->clear();
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    if (paragraphs.isEmpty()) {
        cursor.setBlockFormat(shape(Body, 0, false, false));
        cursor.setBlockCharFormat(dress(Body, {}));
    } else {
        put(cursor, paragraphs);
    }
    cursor.endEditBlock();
    document->setUndoRedoEnabled(true);
    document->setModified(false);
    m_loading = false;
    kitRedrawTables(document);
    remark();
    m_changed.start();
}

namespace {
bool isSketchFilename(const QString &nameOrPath)
{
    return nameOrPath.endsWith(QLatin1String("-sketch-d.png"))
        || nameOrPath.endsWith(QLatin1String("-sketch-l.png"));
}

// Adapt monochrome strokes in transparent Notes sketches when rendering onto a
// surface of the opposite polarity (e.g. a dark-mode white-ink sketch onto light
// UI, white PDF paper, or external app clipboard), leaving colored strokes intact.
QImage adaptSketchForSurface(const QImage &src, const QString &nameOrPath, bool targetDark, bool flattenOnWhite = false)
{
    if (src.isNull())
        return src;
    const bool adaptLightToDark = targetDark && nameOrPath.endsWith(QLatin1String("-sketch-l.png"));
    const bool adaptDarkToLight = !targetDark && nameOrPath.endsWith(QLatin1String("-sketch-d.png"));
    QImage out = src;
    if (adaptLightToDark || adaptDarkToLight) {
        out = out.convertToFormat(QImage::Format_ARGB32);
        for (int y = 0; y < out.height(); ++y) {
            QRgb *line = reinterpret_cast<QRgb *>(out.scanLine(y));
            for (int x = 0; x < out.width(); ++x) {
                const int a = qAlpha(line[x]);
                if (a == 0)
                    continue;
                const int r = qRed(line[x]);
                const int g = qGreen(line[x]);
                const int b = qBlue(line[x]);
                const int spread = qMax(r, qMax(g, b)) - qMin(r, qMin(g, b));
                if (spread <= 24)
                    line[x] = qRgba(255 - r, 255 - g, 255 - b, a);
            }
        }
        out = out.convertToFormat(QImage::Format_ARGB32_Premultiplied);
    }
    if (flattenOnWhite && isSketchFilename(nameOrPath)) {
        QImage flat(out.size(), QImage::Format_ARGB32_Premultiplied);
        flat.fill(Qt::white);
        QPainter p(&flat);
        p.drawImage(0, 0, out);
        p.end();
        return flat;
    }
    return out;
}
} // namespace

void Editor::copy()
{
    if (m_start == m_end)
        return;
    const QVariantList list = taken(m_start, m_end);
    // As text: a line a paragraph, a list's items marked as Markdown's.
    QStringList lines;
    QList<int> numbers;
    for (const QVariant &entry : list) {
        const QVariantMap paragraph = entry.toMap();
        // A table's row is a line, a tab between its cells.
        if (paragraph.value(QStringLiteral("table")).toInt() > 0) {
            const QString text = textOf(paragraph).replace(QChar::LineSeparator, QLatin1Char(' '));
            if (paragraph.value(QStringLiteral("column")).toInt() > 0 && !lines.isEmpty())
                lines.last() += QLatin1Char('\t') + text;
            else
                lines.append(text);
            numbers.clear();
            continue;
        }
        const int kind = kindNamed(paragraph.value(QStringLiteral("kind")).toString());
        const int level = isList(kind) ? paragraph.value(QStringLiteral("level")).toInt() : 0;
        QString mark;
        if (kind == Number) {
            numbers.resize(level + 1);
            mark = QString::number(++numbers[level]) + QStringLiteral(". ");
        } else if (isList(kind)) {
            if (numbers.size() > level)
                numbers.resize(level);
            mark = kind == Check ? (paragraph.value(QStringLiteral("checked")).toBool() ? QStringLiteral("- [x] ") : QStringLiteral("- [ ] ")) : QStringLiteral("- ");
        } else {
            numbers.clear();
        }
        lines.append(QString(level, QLatin1Char('\t')) + (list.size() > 1 ? mark : QString()) + textOf(paragraph).replace(QChar::LineSeparator, QLatin1Char('\n')));
    }
    auto *data = new QMimeData;
    const QString text = lines.join(QLatin1Char('\n')).remove(pictureChar);
    if (!text.isEmpty())
        data->setText(text);
    // A picture by itself is a picture to other programs too. For sketches,
    // adapt dark-mode white strokes to dark ink on a white backing so pasting
    // into TextEdit, Preview, or Mail is readable in any theme (Notes-to-Notes
    // paste uses ourMime and preserves the original transparent sketch file).
    if (m_end - m_start == 1) {
        const QString file = pictureAt(m_start);
        const QImage image = file.isEmpty() ? QImage() : QImage(file);
        if (!image.isNull())
            data->setImageData(isSketchFilename(file) ? adaptSketchForSurface(image, file, false, true) : image);
    }
    data->setData(ourMime, QJsonDocument(QJsonArray::fromVariantList(list)).toJson(QJsonDocument::Compact));
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setMimeData(data);
    else
        delete data;
}

void Editor::cut()
{
    QTextDocument *document = text_();
    if (!document || m_start == m_end)
        return;
    copy();
    QTextCursor cursor(document);
    cursor.setPosition(m_start);
    cursor.setPosition(m_end, QTextCursor::KeepAnchor);
    cursor.removeSelectedText();
}

namespace
{
// Translate external HTML clipboard content (from browsers, TextEdit, etc.)
// into Notes' native paragraph/table/run schema so pasted headings, lists,
// links, tables, and inline emphasis keep their structure and adopt Notes' look.
QVariantList paragraphsFromHtml(const QString &html)
{
    QTextDocument scratch;
    scratch.setHtml(html);
    QVariantList out;
    QHash<QTextTable *, int> tables;
    int nextTable = 1;

    for (QTextBlock block = scratch.begin(); block.isValid(); block = block.next()) {
        QVariantList runs;
        bool allMono = true;
        bool anyText = false;
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment frag = it.fragment();
            if (!frag.isValid())
                continue;
            QString text = frag.text();
            text.remove(QChar::ObjectReplacementCharacter);
            if (text.isEmpty())
                continue;
            anyText = true;
            const QTextCharFormat cf = frag.charFormat();
            const bool fixed = cf.fontFixedPitch()
                || cf.fontStyleHint() == QFont::Monospace
                || cf.fontFamilies().toStringList().join(QLatin1Char(' ')).contains(QLatin1String("mono"), Qt::CaseInsensitive);
            if (!fixed)
                allMono = false;
            const QString href = cf.isAnchor() ? cf.anchorHref().trimmed() : QString();
            QVariantMap run{{QStringLiteral("text"), text}};
            if (cf.fontWeight() >= QFont::DemiBold)
                run.insert(QStringLiteral("bold"), true);
            if (cf.fontItalic())
                run.insert(QStringLiteral("italic"), true);
            if (cf.fontUnderline() && href.isEmpty())
                run.insert(QStringLiteral("underline"), true);
            if (cf.fontStrikeOut())
                run.insert(QStringLiteral("strike"), true);
            if (!href.isEmpty())
                run.insert(QStringLiteral("link"), href);
            runs.append(run);
        }

        QTextCursor bc(block);
        if (QTextTable *tbl = bc.currentTable()) {
            int tid = tables.value(tbl, 0);
            if (tid == 0) {
                tid = nextTable++;
                tables.insert(tbl, tid);
            }
            const QTextTableCell cell = tbl->cellAt(bc);
            out.append(QVariantMap{
                {QStringLiteral("table"), tid},
                {QStringLiteral("row"), cell.row()},
                {QStringLiteral("column"), cell.column()},
                {QStringLiteral("runs"), runs},
            });
            continue;
        }

        const QTextBlockFormat bf = block.blockFormat();
        QString kind = QStringLiteral("body");
        int level = 0;
        bool quote = false;
        if (bf.headingLevel() == 1) {
            kind = QStringLiteral("title");
        } else if (bf.headingLevel() == 2) {
            kind = QStringLiteral("heading");
        } else if (bf.headingLevel() >= 3) {
            kind = QStringLiteral("subheading");
        } else if (QTextList *list = block.textList()) {
            const auto style = list->format().style();
            kind = (style == QTextListFormat::ListDecimal || style == QTextListFormat::ListLowerAlpha
                    || style == QTextListFormat::ListUpperAlpha || style == QTextListFormat::ListLowerRoman
                    || style == QTextListFormat::ListUpperRoman)
                ? QStringLiteral("number")
                : QStringLiteral("bullet");
            level = qBound(0, list->format().indent() - 1, 8);
        } else if (bf.leftMargin() >= 18.0 || bf.intProperty(QTextFormat::BlockQuoteLevel) > 0) {
            quote = true;
        } else if (anyText && allMono) {
            kind = QStringLiteral("mono");
        }

        out.append(QVariantMap{
            {QStringLiteral("kind"), kind},
            {QStringLiteral("level"), level},
            {QStringLiteral("checked"), false},
            {QStringLiteral("quote"), quote},
            {QStringLiteral("runs"), runs},
        });
    }
    return out;
}
} // namespace

void Editor::paste()
{
    QTextDocument *document = text_();
    const QClipboard *cb = QGuiApplication::clipboard();
    const QMimeData *data = cb ? cb->mimeData() : nullptr;
    if (!document || !data)
        return;
    QVariantList ours;
    if (data->hasFormat(ourMime)) {
        QJsonParseError err;
        const QJsonDocument doc = QJsonDocument::fromJson(data->data(ourMime), &err);
        if (err.error == QJsonParseError::NoError && doc.isArray())
            ours = doc.array().toVariantList();
    }
    // Picture files copied in a file manager; a picture itself (not the
    // one some programs send along with text that says the same).
    QStringList names;
    if (ours.isEmpty() && data->hasUrls()) {
        const QList<QUrl> urls = data->urls();
        for (const QUrl &url : urls) {
            const QString name = url.isLocalFile() ? adopt(url.toLocalFile()) : QString();
            if (name.isEmpty()) {
                names.clear();
                break;
            }
            names << name;
        }
    }
    if (ours.isEmpty() && names.isEmpty() && data->hasImage()
        && (!data->hasText() || !data->hasHtml() || data->html().contains(QLatin1String("<img"), Qt::CaseInsensitive))) {
        const QString name = adopt(qvariant_cast<QImage>(data->imageData()));
        if (!name.isEmpty())
            names << name;
    }
    // External rich HTML paste (browsers, TextEdit, etc.): convert semantic HTML
    // into Notes' native headings, lists, links, tables, and inline emphasis.
    if (ours.isEmpty() && names.isEmpty() && data->hasHtml()) {
        const QVariantList fromHtml = paragraphsFromHtml(data->html());
        if (!fromHtml.isEmpty())
            ours = fromHtml;
    }
    if (ours.isEmpty() && names.isEmpty() && !data->hasText())
        return;
    QTextCursor cursor(document);
    cursor.setPosition(m_start);
    cursor.setPosition(m_end, QTextCursor::KeepAnchor);
    const Chosen cells = chosen();
    cursor.beginEditBlock();
    cursor.removeSelectedText();
    // (Over a range of cells: they are emptied, and it goes into the
    // first.)
    if (cells.range)
        cursor.setPosition(cells.table->cellAt(cells.row, cells.column).firstPosition());
    if (!ours.isEmpty()) {
        put(cursor, ours);
    } else if (!names.isEmpty()) {
        const int kind = kindOf(cursor.blockFormat());
        for (const QString &name : std::as_const(names))
            cursor.insertText(QString(pictureChar), picture(kind, name));
    } else {
        putText(cursor, data->text());
    }
    cursor.endEditBlock();
}

void Editor::pastePlain()
{
    QTextDocument *document = text_();
    const QClipboard *cb = QGuiApplication::clipboard();
    const QMimeData *data = cb ? cb->mimeData() : nullptr;
    if (!document || !data || !data->hasText())
        return;
    QTextCursor cursor(document);
    cursor.setPosition(m_start);
    cursor.setPosition(m_end, QTextCursor::KeepAnchor);
    const Chosen cells = chosen();
    cursor.beginEditBlock();
    cursor.removeSelectedText();
    if (cells.range)
        cursor.setPosition(cells.table->cellAt(cells.row, cells.column).firstPosition());
    putText(cursor, data->text());
    cursor.endEditBlock();
}

QVariantMap Editor::linkAt(int at) const
{
    const QTextDocument *document = text_();
    if (!document || at < 0 || at >= document->characterCount())
        return {};
    const QTextBlock block = document->findBlock(at);
    QString link, text;
    int start = -1, end = -1;
    bool has = false;
    for (auto it = block.begin(); !it.atEnd(); ++it) {
        const QTextFragment fragment = it.fragment();
        const QTextCharFormat format = fragment.charFormat();
        const QString href = format.isAnchor() && !isPicture(format) ? format.anchorHref() : QString();
        if (href.isEmpty() || href != link || fragment.position() != end) {
            if (has)
                break;
            link = href;
            start = fragment.position();
            text.clear();
        }
        end = fragment.position() + fragment.length();
        text += fragment.text();
        has = has || (!href.isEmpty() && at >= fragment.position() && at < end);
    }
    if (!has)
        return {};
    return {{QStringLiteral("start"), start}, {QStringLiteral("end"), end}, {QStringLiteral("link"), link}, {QStringLiteral("text"), text}};
}

void Editor::setLink(int start, int end, const QString &link, const QString &name)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    const int last = document->characterCount() - 1;
    start = qBound(0, start, last);
    end = qBound(start, end, last);
    QTextCursor cursor(document);
    cursor.setPosition(start);
    cursor.setPosition(end, QTextCursor::KeepAnchor);
    const QString have = cursor.selectedText();
    const int kind = kindOf(document->findBlock(start).blockFormat());
    if (start == end || (!name.isEmpty() && name != have && !have.contains(QChar::ParagraphSeparator) && !have.contains(pictureChar))) {
        // Other words, or new ones: in the marks of what was there.
        const QString words = name.isEmpty() ? link : name;
        if (words.isEmpty())
            return;
        QTextCursor look(document);
        look.setPosition(start < end ? start + 1 : start);
        Marks marks = marksIn(look.charFormat());
        marks.link = link;
        cursor.insertText(words, dress(kind, marks));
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
            const int a = qMax(fragment.position(), start), b = qMin(fragment.position() + fragment.length(), end);
            if (a >= b || isPicture(fragment.charFormat()))
                continue;
            Marks marks = marksIn(fragment.charFormat());
            marks.link = link;
            pieces.append({a, b, dress(kindOf(block.blockFormat()), marks)});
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

// ---------------------------------------------------------------------------
// Tables.

QTextTable *Editor::tableAt(int position) const
{
    const QTextDocument *document = text_();
    if (!document || position < 0 || position >= document->characterCount())
        return nullptr;
    for (QTextFrame *frame = document->frameAt(position); frame; frame = frame->parentFrame()) {
        if (auto *table = qobject_cast<QTextTable *>(frame))
            return table;
    }
    return nullptr;
}

// As wide as the note, its columns alike, nothing of Qt's drawn round the
// cells (the window draws the lines).
QTextTableFormat Editor::tableShape(int columns) const
{
    QTextTableFormat format;
    format.setCellPadding(cellPad);
    format.setCellSpacing(0);
    format.setBorder(0);
    format.setTopMargin(tableAbove);
    format.setBottomMargin(tableBelow);
    format.setLeftMargin(0);
    format.setRightMargin(0);
    format.setWidth(QTextLength(QTextLength::PercentageLength, 100));
    format.setColumnWidthConstraints(QList<QTextLength>(qMax(1, columns), QTextLength(QTextLength::PercentageLength, 100.0 / qMax(1, columns))));
    return format;
}

// New cells are body text.
void Editor::dressCells(QTextTable *table, int row, int column, int rows, int columns)
{
    for (int r = row; r < row + rows && r < table->rows(); ++r) {
        for (int c = column; c < column + columns && c < table->columns(); ++c) {
            QTextCursor in = table->cellAt(r, c).firstCursorPosition();
            in.setBlockFormat(shape(Body, 0, false, false));
            in.setBlockCharFormat(dress(Body, {}));
        }
    }
}

// The cells the selection is in. (Among cells a selection is a rectangle
// of them, from the cell it began in to the one it ends in.)
Editor::Chosen Editor::chosen() const
{
    Chosen found;
    QTextDocument *document = text_();
    if (!document)
        return found;
    const int last = document->characterCount() - 1;
    QTextCursor look(document);
    look.setPosition(qBound(0, m_start != m_end ? m_start : m_cursor, last));
    if (m_start != m_end)
        look.setPosition(qBound(0, m_end, last), QTextCursor::KeepAnchor);
    QTextTable *table = look.currentTable();
    if (!table || tableAt(look.anchor()) != table)
        return found;
    if (look.hasComplexSelection()) {
        look.selectedTableCells(&found.row, &found.rows, &found.column, &found.columns);
        found.range = true;
    } else {
        const QTextTableCell cell = table->cellAt(look.position());
        if (!cell.isValid())
            return found;
        found.row = cell.row();
        found.column = cell.column();
        found.rows = found.columns = 1;
    }
    if (found.rows < 1 || found.columns < 1)
        return found;
    found.table = table;
    return found;
}

QVariantMap Editor::cells() const
{
    const Chosen found = chosen();
    if (!found.table)
        return {};
    int which = -1;
    for (int at = 0; at < m_tables.size() && which < 0; ++at) {
        if (m_tables.at(at).toMap().value(QStringLiteral("start")).toInt() == found.table->firstPosition())
            which = at;
    }
    if (which < 0)
        return {};
    return {
        {QStringLiteral("table"), which},
        {QStringLiteral("row"), found.row},
        {QStringLiteral("column"), found.column},
        {QStringLiteral("rows"), found.rows},
        {QStringLiteral("columns"), found.columns},
        {QStringLiteral("range"), found.range},
    };
}

bool Editor::inTable() const
{
    return chosen().table != nullptr;
}

// A cell's text, as a selection to make.
QVariantMap Editor::cellRange(QTextTable *table, int row, int column) const
{
    const QTextTableCell cell = table->cellAt(row, column);
    if (!cell.isValid())
        return {};
    return {{QStringLiteral("start"), cell.firstPosition()}, {QStringLiteral("end"), cell.lastPosition()}};
}

// A table taken out of the document, the paragraph under it left its own
// (Qt joins it to the one over the table). Where the one over it ends.
int Editor::removeTable(QTextTable *table)
{
    QTextDocument *document = text_();
    const int before = table->firstPosition() - 1;
    const QTextBlock under = document->findBlock(table->lastPosition() + 1);
    const QTextBlockFormat format = under.blockFormat();
    const QTextCharFormat chars = under.charFormat();
    table->removeRows(0, table->rows());
    QTextCursor cursor(document);
    cursor.setPosition(qBound(0, before, document->characterCount() - 1));
    cursor.insertBlock(format, chars);
    return before;
}

QVariantMap Editor::insertTable()
{
    QTextDocument *document = text_();
    if (!document || tableAt(m_cursor) || tableAt(m_start) || tableAt(m_end))
        return {};
    QTextCursor cursor(document);
    cursor.setPosition(m_end);
    cursor.beginEditBlock();
    const QTextBlock block = cursor.block();
    // An empty paragraph gives the table its place: it goes after the
    // paragraph before, and the empty one is the one under it. Else it
    // goes under the paragraph the cursor is in.
    if (block.length() <= 1 && block.position() > 0 && !tableAt(block.position() - 1))
        cursor.setPosition(block.position() - 1);
    else
        cursor.movePosition(QTextCursor::EndOfBlock);
    QTextTable *table = cursor.insertTable(2, 2, tableShape(2));
    dressCells(table, 0, 0, 2, 2);
    QTextCursor after(document);
    after.setPosition(table->lastPosition() + 1);
    if (after.block().length() <= 1) {
        after.setBlockFormat(shape(Body, 0, false, false));
        after.setBlockCharFormat(dress(Body, {}));
    }
    cursor.endEditBlock();
    return cellRange(table, 0, 0);
}

QVariantMap Editor::tableKey(const QString &key)
{
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return {};
    QTextTable *table = found.table;
    const int rows = table->rows(), columns = table->columns();
    int row = found.row, column = found.column;
    QTextCursor cursor(document);
    if (key == QLatin1String("backtab")) {
        if (column > 0) {
            --column;
        } else if (row > 0) {
            --row;
            column = columns - 1;
        }
        return cellRange(table, row, column);
    }
    if (key == QLatin1String("tab")) {
        if (column + 1 < columns) {
            ++column;
        } else {
            ++row;
            column = 0;
        }
    } else if (key == QLatin1String("return")) {
        row = found.row + found.rows;
        if (row >= rows && rows > 1) {
            // A last row with nothing in it: it goes, and the cursor
            // leaves the table.
            bool bare = true;
            for (int c = 0; c < columns && bare; ++c) {
                const QTextTableCell cell = table->cellAt(rows - 1, c);
                bare = cell.firstPosition() == cell.lastPosition();
            }
            if (bare) {
                cursor.beginEditBlock();
                table->removeRows(rows - 1, 1);
                cursor.endEditBlock();
                const int after = table->lastPosition() + 1;
                return {{QStringLiteral("start"), after}, {QStringLiteral("end"), after}};
            }
        }
    } else {
        return {};
    }
    if (row >= rows) {
        cursor.beginEditBlock();
        table->appendRows(1);
        dressCells(table, rows, 0, 1, columns);
        cursor.endEditBlock();
    }
    return cellRange(table, row, column);
}

QVariantMap Editor::addRow(bool below)
{
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return {};
    const int at = below ? found.row + found.rows : found.row;
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    found.table->insertRows(at, 1);
    dressCells(found.table, at, 0, 1, found.table->columns());
    cursor.endEditBlock();
    return cellRange(found.table, at, found.column);
}

QVariantMap Editor::addColumn(bool after)
{
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table || found.table->columns() >= mostColumns)
        return {};
    const int at = after ? found.column + found.columns : found.column;
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    found.table->insertColumns(at, 1);
    found.table->setFormat(tableShape(found.table->columns()));
    dressCells(found.table, 0, at, found.table->rows(), 1);
    cursor.endEditBlock();
    return cellRange(found.table, found.row, at);
}

QVariantMap Editor::deleteRows()
{
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return {};
    QTextTable *table = found.table;
    QTextCursor cursor(document);
    if (found.row == 0 && found.rows >= table->rows()) {
        // Every row: the table. The cursor is left under where it was.
        cursor.beginEditBlock();
        const int under = removeTable(table) + 1;
        cursor.endEditBlock();
        return {{QStringLiteral("start"), under}, {QStringLiteral("end"), under}};
    }
    cursor.beginEditBlock();
    table->removeRows(found.row, found.rows);
    cursor.endEditBlock();
    return cellRange(table, qMin(found.row, table->rows() - 1), found.column);
}

QVariantMap Editor::deleteColumns()
{
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return {};
    QTextTable *table = found.table;
    QTextCursor cursor(document);
    if (found.column == 0 && found.columns >= table->columns()) {
        cursor.beginEditBlock();
        const int under = removeTable(table) + 1;
        cursor.endEditBlock();
        return {{QStringLiteral("start"), under}, {QStringLiteral("end"), under}};
    }
    cursor.beginEditBlock();
    table->removeColumns(found.column, found.columns);
    table->setFormat(tableShape(table->columns()));
    cursor.endEditBlock();
    return cellRange(table, found.row, qMin(found.column, table->columns() - 1));
}

QVariantMap Editor::tableToText()
{
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return {};
    QTextTable *table = found.table;
    // A row a paragraph, a tab between its cells.
    QVariantList lines;
    for (int row = 0; row < table->rows(); ++row) {
        QVariantList runs;
        for (int column = 0; column < table->columns(); ++column) {
            if (column > 0)
                runs.append(runOf(QStringLiteral("\t"), {}));
            runs += cellOf(table->cellAt(row, column), 0, document->characterCount()).value(QStringLiteral("runs")).toList();
        }
        lines.append(QVariantMap{
            {QStringLiteral("kind"), nameOf(Body)},
            {QStringLiteral("level"), 0},
            {QStringLiteral("checked"), false},
            {QStringLiteral("quote"), false},
            {QStringLiteral("runs"), runs},
        });
    }
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    const int before = removeTable(table);
    // Into the paragraph that was over the table if nothing is in it,
    // else under it.
    cursor.setPosition(qBound(0, before, document->characterCount() - 1));
    if (cursor.block().length() > 1)
        cursor.insertBlock(shape(Body, 0, false, false), dress(Body, {}));
    put(cursor, lines);
    cursor.endEditBlock();
    return {{QStringLiteral("start"), cursor.position()}, {QStringLiteral("end"), cursor.position()}};
}

void Editor::lineBreak()
{
    QTextDocument *document = text_();
    if (!document)
        return;
    QTextCursor cursor(document);
    cursor.setPosition(m_start);
    cursor.setPosition(m_end, QTextCursor::KeepAnchor);
    cursor.insertText(QString(QChar::LineSeparator));
}

// ---------------------------------------------------------------------------
// Pictures.

QString Editor::fileOf(const QString &name) const
{
    return m_attachments + QLatin1Char('/') + name;
}

// What a picture is made of, kept under a name made from it: the same
// picture put in twice is one file.
QString Editor::keep(const QByteArray &bytes, const QString &suffix)
{
    if (m_attachments.isEmpty() || bytes.isEmpty() || suffix.isEmpty() || !QDir().mkpath(m_attachments))
        return {};
    const QString name = QString::fromLatin1(QCryptographicHash::hash(bytes, QCryptographicHash::Sha1).toHex().left(20)) + QLatin1Char('.') + suffix;
    const QString path = fileOf(name);
    if (!QFile::exists(path)) {
        QSaveFile file(path);
        if (!file.open(QIODevice::WriteOnly))
            return {};
        if (file.write(bytes) != bytes.size()) {
            file.cancelWriting();
            return {};
        }
        if (!file.commit())
            return {};
    }
    return name;
}

// Clean display name for an attachment: strips the "<10-hex>-" prefix we add
// when adopting generic files and PDFs into .attachments/.
QString attachmentDisplayName(const QString &storedName)
{
    static const QRegularExpression hashPrefix(QStringLiteral("^[0-9a-f]{10}-(.+)$"));
    const auto m = hashPrefix.match(storedName);
    if (m.hasMatch())
        return m.captured(1);
    return storedName;
}

QString formatAttachmentSize(qint64 bytes)
{
    if (bytes >= 1024LL * 1024 * 1024)
        return QStringLiteral("%1 GB").arg(double(bytes) / (1024.0 * 1024.0 * 1024.0), 0, 'f', 1);
    if (bytes >= 1024LL * 1024)
        return QStringLiteral("%1 MB").arg(double(bytes) / (1024.0 * 1024.0), 0, 'f', 1);
    if (bytes >= 1024LL)
        return QStringLiteral("%1 KB").arg(qMax<qint64>(1, qRound64(double(bytes) / 1024.0)));
    return QStringLiteral("%1 B").arg(qMax<qint64>(0, bytes));
}

struct FileBadge {
    QString label;
    QString kind;
    QColor color;
};

FileBadge attachmentBadgeFor(const QString &name)
{
    auto trKind = [](const char *s) { return QCoreApplication::translate("Ambrosia", s); };
    const QString ext = QFileInfo(name).suffix().toLower();
    if (ext == QLatin1String("pdf"))
        return { QStringLiteral("PDF"), trKind("PDF Document"), QColor(QStringLiteral("#e5484d")) };
    if (ext == QLatin1String("doc") || ext == QLatin1String("docx") || ext == QLatin1String("odt") || ext == QLatin1String("rtf"))
        return { ext.toUpper().left(4), trKind("Document"), QColor(QStringLiteral("#007aff")) };
    if (ext == QLatin1String("txt") || ext == QLatin1String("md") || ext == QLatin1String("json") || ext == QLatin1String("csv"))
        return { ext.toUpper().left(4), trKind("Text File"), QColor(QStringLiteral("#0a84ff")) };
    if (ext == QLatin1String("xls") || ext == QLatin1String("xlsx") || ext == QLatin1String("ods") || ext == QLatin1String("numbers"))
        return { ext.toUpper().left(4), trKind("Spreadsheet"), QColor(QStringLiteral("#2e9d5b")) };
    if (ext == QLatin1String("ppt") || ext == QLatin1String("pptx") || ext == QLatin1String("key") || ext == QLatin1String("odp"))
        return { ext.toUpper().left(4), trKind("Presentation"), QColor(QStringLiteral("#d97706")) };
    if (ext == QLatin1String("zip") || ext == QLatin1String("tar") || ext == QLatin1String("gz") || ext == QLatin1String("7z") || ext == QLatin1String("xz"))
        return { ext.toUpper().left(4), trKind("Archive"), QColor(QStringLiteral("#8e55ea")) };
    if (ext == QLatin1String("mp3") || ext == QLatin1String("wav") || ext == QLatin1String("m4a") || ext == QLatin1String("flac") || ext == QLatin1String("ogg"))
        return { ext.toUpper().left(4), trKind("Audio"), QColor(QStringLiteral("#e93d82")) };
    if (ext == QLatin1String("mp4") || ext == QLatin1String("mov") || ext == QLatin1String("mkv") || ext == QLatin1String("webm"))
        return { ext.toUpper().left(4), trKind("Video"), QColor(QStringLiteral("#7c3aed")) };
    return { ext.isEmpty() ? QStringLiteral("FILE") : ext.toUpper().left(4), trKind("File"), QColor(QStringLiteral("#6e737a")) };
}

bool isRasterImageFile(const QString &path)
{
    const QFileInfo fi(path);
    if (!fi.isFile())
        return false;
    const QString ext = fi.suffix().toLower();
    if (ext == QLatin1String("pdf"))
        return false;
    QImageReader reader(path);
    reader.setDecideFormatFromContent(true);
    const QByteArray fmt = reader.format().toLower();
    return reader.canRead() && !fmt.isEmpty() && fmt != "pdf";
}

void drawAttachmentCard(QPainter *painter, const QRectF &rect, const QString &storedName, const QString &filePath, bool dark)
{
    painter->save();
    painter->setRenderHint(QPainter::Antialiasing, true);

    const QRectF card = rect.adjusted(0.5, 2.0, -0.5, -2.0);
    QPainterPath bg;
    bg.addRoundedRect(card, 10.0, 10.0);
    painter->fillPath(bg, dark ? QColor(QStringLiteral("#2c2b2b")) : QColor(QStringLiteral("#f5f5f7")));
    painter->setPen(QPen(dark ? QColor(QStringLiteral("#444343")) : QColor(QStringLiteral("#dcdce0")), 1.0));
    painter->drawPath(bg);

    const QString displayName = attachmentDisplayName(storedName);
    const FileBadge badge = attachmentBadgeFor(displayName);
    const QFileInfo info(filePath);
    const qint64 fileBytes = info.exists() ? info.size() : 0;

    // Document icon sheet with folded top-right corner and colored badge pill.
    const QRectF doc(card.left() + 12.0, card.top() + (card.height() - 40.0) / 2.0, 32.0, 40.0);
    const qreal fold = 9.0;
    QPainterPath sheet;
    sheet.moveTo(doc.left() + 4.0, doc.top());
    sheet.lineTo(doc.right() - fold, doc.top());
    sheet.lineTo(doc.right(), doc.top() + fold);
    sheet.lineTo(doc.right(), doc.bottom() - 4.0);
    sheet.quadTo(doc.right(), doc.bottom(), doc.right() - 4.0, doc.bottom());
    sheet.lineTo(doc.left() + 4.0, doc.bottom());
    sheet.quadTo(doc.left(), doc.bottom(), doc.left(), doc.bottom() - 4.0);
    sheet.lineTo(doc.left(), doc.top() + 4.0);
    sheet.quadTo(doc.left(), doc.top(), doc.left() + 4.0, doc.top());
    sheet.closeSubpath();
    painter->fillPath(sheet, dark ? QColor(QStringLiteral("#3a3939")) : QColor(QStringLiteral("#ffffff")));
    painter->setPen(QPen(dark ? QColor(QStringLiteral("#565555")) : QColor(QStringLiteral("#d0d0d6")), 1.0));
    painter->drawPath(sheet);

    // Folded corner triangle
    QPainterPath corner;
    corner.moveTo(doc.right() - fold, doc.top());
    corner.lineTo(doc.right() - fold, doc.top() + fold);
    corner.lineTo(doc.right(), doc.top() + fold);
    corner.closeSubpath();
    painter->fillPath(corner, dark ? QColor(QStringLiteral("#4c4b4b")) : QColor(QStringLiteral("#e5e5ea")));

    // Colored extension pill inside document icon
    const QRectF pill(doc.left() + 3.0, doc.bottom() - 16.0, doc.width() - 6.0, 12.0);
    QPainterPath pillPath;
    pillPath.addRoundedRect(pill, 3.0, 3.0);
    painter->fillPath(pillPath, badge.color);
    QFont pillFont = painter->font();
    pillFont.setPixelSize(7);
    pillFont.setWeight(QFont::Bold);
    painter->setFont(pillFont);
    painter->setPen(Qt::white);
    painter->drawText(pill, Qt::AlignCenter, badge.label);

    // Title & subtitle text
    const qreal textX = doc.right() + 12.0;
    const qreal textW = qMax<qreal>(40.0, card.right() - textX - 14.0);
    QFont titleFont = painter->font();
    titleFont.setPixelSize(13);
    titleFont.setWeight(QFont::DemiBold);
    painter->setFont(titleFont);
    painter->setPen(dark ? QColor(QStringLiteral("#f5f5f5")) : QColor(QStringLiteral("#1d1d1f")));
    const QFontMetricsF fmTitle(titleFont);
    const QString elidedName = fmTitle.elidedText(displayName, Qt::ElideMiddle, textW);
    painter->drawText(QRectF(textX, card.top() + 10.0, textW, 18.0), Qt::AlignLeft | Qt::AlignVCenter, elidedName);

    QString subtitle = badge.kind;
    if (fileBytes > 0)
        subtitle += QStringLiteral(" · ") + formatAttachmentSize(fileBytes);
    if (badge.label == QLatin1String("PDF") && info.exists()) {
#if AMBROSIA_HAS_QPDFDOCUMENT
        QPdfDocument pdf;
        if (pdf.load(filePath) == QPdfDocument::Error::None && pdf.pageCount() > 0) {
            const int pages = pdf.pageCount();
            subtitle += QStringLiteral(" · ")
                + (pages == 1 ? QCoreApplication::translate("Ambrosia", "1 page")
                              : QCoreApplication::translate("Ambrosia", "%1 pages").arg(pages));
        }
#endif
    }
    QFont subFont = painter->font();
    subFont.setPixelSize(11);
    subFont.setWeight(QFont::Normal);
    painter->setFont(subFont);
    painter->setPen(dark ? QColor(QStringLiteral("#a3a2a2")) : QColor(QStringLiteral("#6e6e73")));
    const QFontMetricsF fmSub(subFont);
    painter->drawText(QRectF(textX, card.top() + 30.0, textW, 16.0), Qt::AlignLeft | Qt::AlignVCenter,
                      fmSub.elidedText(subtitle, Qt::ElideRight, textW));

    painter->restore();
}

// A file taken in: images are kept by SHA-1 hash + image format; PDFs and
// arbitrary files are kept as "<sha1-10>-<sanitized-filename>" so the card
// preserves the user's original filename while remaining Markdown-safe.
QString Editor::adopt(const QString &path)
{
    const QFileInfo info(path);
    if (!info.isFile() || info.size() <= 0 || info.size() > largestFile || m_attachments.isEmpty())
        return {};
    if (info.absolutePath() == QFileInfo(m_attachments).absoluteFilePath())
        return info.fileName();
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return {};
    const QByteArray bytes = file.read(largestFile + 1);
    if (bytes.isEmpty() || bytes.size() > largestFile)
        return {};
    QImageReader reader(path);
    reader.setDecideFormatFromContent(true);
    const QString format = QString::fromLatin1(reader.format()).toLower();
    if (reader.canRead() && !format.isEmpty() && format != QLatin1String("pdf"))
        return keep(bytes, format == QLatin1String("jpeg") ? QStringLiteral("jpg") : format);

    if (!QDir().mkpath(m_attachments))
        return {};
    QString clean = info.fileName();
    clean.replace(QRegularExpression(QStringLiteral("[\\s()/\\\\<>:\"|?*]+")), QStringLiteral("_"));
    if (clean.isEmpty())
        clean = QStringLiteral("Attachment");
    const QString hash = QString::fromLatin1(QCryptographicHash::hash(bytes, QCryptographicHash::Sha1).toHex().left(10));
    const QString stored = hash + QLatin1Char('-') + clean;
    const QString dest = fileOf(stored);
    if (!QFile::exists(dest)) {
        QSaveFile out(dest);
        if (!out.open(QIODevice::WriteOnly))
            return {};
        if (out.write(bytes) != bytes.size()) {
            out.cancelWriting();
            return {};
        }
        if (!out.commit())
            return {};
    }
    return stored;
}

QString Editor::adopt(const QImage &image)
{
    if (image.isNull())
        return {};
    QByteArray bytes;
    QBuffer buffer(&bytes);
    buffer.open(QIODevice::WriteOnly);
    if (!image.save(&buffer, "PNG"))
        return {};
    return keep(bytes, QStringLiteral("png"));
}

// How large a picture's file says it is, the right way up.
QSize Editor::naturalOf(const QString &name)
{
    const auto known = m_natural.constFind(name);
    if (known != m_natural.constEnd())
        return *known;
    const QString path = fileOf(name);
    if (!QFileInfo(path).isFile()) {
        const QSize missing(160, 100);
        m_natural.insert(name, missing);
        return missing;
    }
    QImageReader reader(path);
    reader.setDecideFormatFromContent(true);
    QSize size = reader.size();
    if (reader.transformation() & QImageIOHandler::TransformationRotate90)
        size.transpose();
    // (One that can't be read gets a gray card this large.)
    if (!size.isValid() || size.isEmpty())
        size = QSize(240, 160);
    m_natural.insert(name, size);
    return size;
}

QImage Editor::master(const QString &name)
{
    const auto known = m_masters.constFind(name);
    if (known != m_masters.constEnd())
        return *known;
    const QString path = fileOf(name);
    if (!QFileInfo(path).isFile()) {
        m_masters.insert(name, QImage());
        return {};
    }
    QImageReader reader(path);
    reader.setDecideFormatFromContent(true);
    reader.setAutoTransform(true);
    const QSize size = reader.size();
    if (size.isValid() && (size.width() > 32768 || size.height() > 32768)) {
        m_masters.insert(name, QImage());
        return {};
    }
    if (size.isValid() && (size.width() > largestSide || size.height() > largestSide))
        reader.setScaledSize(size.scaled(largestSide, largestSide, Qt::KeepAspectRatio));
    QImage image = reader.read();
    if (image.isNull()) {
        image = QImage(naturalOf(name), QImage::Format_ARGB32_Premultiplied);
        image.fill(QColor(128, 128, 128, 70));
    }
    if (m_masters.size() >= 16)
        m_masters.clear();
    m_masters.insert(name, image);
    return image;
}

// A picture's character: a text object of our kind that says which file.
QTextCharFormat Editor::picture(int kind, const QString &name) const
{
    QTextCharFormat format = dress(kind, {});
    format.setObjectType(PictureObject);
    format.setProperty(PictureProperty, name);
    return format;
}

// As wide as the picture is, and never wider than its paragraph's text.
// Non-image attachments (PDFs and generic files) render as 320×60 pt cards.
QSizeF Editor::intrinsicSize(QTextDocument *document, int position, const QTextFormat &format)
{
    const QString name = pictureName(format);
    const QTextBlockFormat block = document->findBlock(position).blockFormat();
    const qreal room = document->pageSize().width() - 2 * document->documentMargin() - block.leftMargin() - block.rightMargin();
    if (!isRasterImageFile(fileOf(name))) {
        const qreal cardW = room > 1 ? qMin<qreal>(320.0, qMax<qreal>(180.0, room)) : 320.0;
        return QSizeF(cardW, 60.0);
    }
    const QSize natural = naturalOf(name);
    const qreal wide = room > 1 ? qMin<qreal>(natural.width(), room) : natural.width();
    return QSizeF(wide, qMax<qreal>(1, wide * natural.height() / qMax(1, natural.width())));
}

// Drawn at the screen's dots: raster images scale smoothly; PDFs and generic
// files draw as macOS Notes attachment cards with icon badge, name & size.
void Editor::drawObject(QPainter *painter, const QRectF &rect, QTextDocument *, int, const QTextFormat &format)
{
    const QString name = pictureName(format);
    const QString path = fileOf(name);
    if (!isRasterImageFile(path)) {
        drawAttachmentCard(painter, rect, name, path, m_dark);
        return;
    }
    const qreal ratio = painter->device() ? painter->device()->devicePixelRatioF() : 1;
    const QImage full = master(name);
    const QSize wanted(qBound(1, qRound(rect.width() * ratio), qMax(1, full.width())), qBound(1, qRound(rect.height() * ratio), qMax(1, full.height())));
    const bool adaptLightToDark = m_dark && name.endsWith(QLatin1String("-sketch-l.png"));
    const bool adaptDarkToLight = !m_dark && name.endsWith(QLatin1String("-sketch-d.png"));
    const QString cacheKey = (adaptLightToDark || adaptDarkToLight)
        ? (name + (m_dark ? QStringLiteral("@dark") : QStringLiteral("@light")))
        : name;
    QImage drawn = m_drawn.value(cacheKey);
    if (drawn.size() != wanted) {
        drawn = full.size() == wanted ? full : full.scaled(wanted, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
        if (adaptLightToDark || adaptDarkToLight)
            drawn = adaptSketchForSurface(drawn, name, m_dark, false);
        if (m_drawn.size() >= 32)
            m_drawn.clear();
        m_drawn.insert(cacheKey, drawn);
    }
    painter->setRenderHint(QPainter::SmoothPixmapTransform);
    painter->drawImage(rect, drawn);
}

int Editor::insertPictures(const QStringList &files)
{
    QTextDocument *document = text_();
    if (!document)
        return 0;
    QStringList names;
    for (const QString &file : files) {
        const QString name = adopt(file.startsWith(QLatin1String("file:")) ? QUrl(file).toLocalFile() : file);
        if (!name.isEmpty())
            names << name;
    }
    if (names.isEmpty())
        return 0;
    QTextCursor cursor(document);
    cursor.setPosition(m_start);
    cursor.setPosition(m_end, QTextCursor::KeepAnchor);
    cursor.beginEditBlock();
    cursor.removeSelectedText();
    const int kind = kindOf(cursor.blockFormat());
    for (const QString &name : std::as_const(names))
        cursor.insertText(QString(pictureChar), picture(kind, name));
    cursor.endEditBlock();
    return names.size();
}

bool Editor::insertSketch(int width, int height, const QVariantList &strokes, const QColor &background)
{
    QTextDocument *document = text_();
    if (!document || m_attachments.isEmpty())
        return false;
    if (width < 64 || width > 2048 || height < 64 || height > 2048 || strokes.isEmpty())
        return false;

    const bool transparentBg = !background.isValid() || background.alpha() == 0;
    const QColor bg = transparentBg ? QColor(Qt::transparent) : background;
    QImage img(width * 2, height * 2, QImage::Format_ARGB32_Premultiplied);
    if (img.isNull())
        return false;
    img.fill(bg);

    int drawnStrokes = 0;
    {
        QPainter painter(&img);
        if (!painter.isActive())
            return false;
        painter.setRenderHint(QPainter::Antialiasing, true);
        painter.scale(2.0, 2.0);

        for (const QVariant &sv : strokes) {
            const QVariantMap sm = sv.toMap();
            const QVariantList pts = sm.value(QStringLiteral("points")).toList();
            if (pts.isEmpty())
                continue;
            const QString tool = sm.value(QStringLiteral("tool"), QStringLiteral("pen")).toString();
            const qreal rawW = sm.value(QStringLiteral("width"), 3.0).toReal();
            const qreal strokeW = std::isfinite(rawW) ? qBound<qreal>(1.0, rawW, 48.0) : 3.0;
            QColor col(sm.value(QStringLiteral("color"), QStringLiteral("#1c1c1e")).toString());
            if (!col.isValid())
                col = QColor(0x1c, 0x1c, 0x1e);
            const bool isEraser = (tool == QLatin1String("eraser"));
            if (isEraser) {
                if (transparentBg) {
                    painter.setCompositionMode(QPainter::CompositionMode_Clear);
                    col = QColor(Qt::transparent);
                } else {
                    painter.setCompositionMode(QPainter::CompositionMode_SourceOver);
                    col = bg;
                }
            } else {
                painter.setCompositionMode(QPainter::CompositionMode_SourceOver);
                if (tool == QLatin1String("marker"))
                    col.setAlphaF(0.38f);
            }

            QList<QPointF> cleanPts;
            cleanPts.reserve(pts.size());
            for (const QVariant &pv : pts) {
                const QVariantMap pm = pv.toMap();
                const qreal px = pm.value(QStringLiteral("x")).toReal();
                const qreal py = pm.value(QStringLiteral("y")).toReal();
                if (std::isfinite(px) && std::isfinite(py))
                    cleanPts.append(QPointF(qBound<qreal>(0.0, px, width), qBound<qreal>(0.0, py, height)));
            }
            if (cleanPts.isEmpty())
                continue;

            ++drawnStrokes;
            if (cleanPts.size() == 1) {
                painter.setPen(Qt::NoPen);
                painter.setBrush(col);
                const qreal r = strokeW * 0.5;
                painter.drawEllipse(cleanPts.first(), r, r);
            } else {
                QPen pen(col, strokeW, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin);
                painter.setPen(pen);
                painter.setBrush(Qt::NoBrush);
                QPainterPath path(cleanPts.first());
                for (int i = 1; i < cleanPts.size(); ++i)
                    path.lineTo(cleanPts.at(i));
                painter.drawPath(path);
            }
        }
        painter.end();
    }
    if (drawnStrokes == 0)
        return false;

    QByteArray pngBytes;
    {
        QBuffer buf(&pngBytes);
        if (!buf.open(QIODevice::WriteOnly))
            return false;
        QImageWriter writer(&buf, "png");
        if (!writer.write(img))
            return false;
    }
    if (pngBytes.isEmpty())
        return false;

    const QString suffix = transparentBg
        ? (m_dark ? QStringLiteral("-sketch-d.png") : QStringLiteral("-sketch-l.png"))
        : QStringLiteral(".png");
    const QString name = QString::fromLatin1(QCryptographicHash::hash(pngBytes, QCryptographicHash::Sha1).toHex()) + suffix;
    if (!QDir().mkpath(m_attachments))
        return false;
    const QString dest = m_attachments + QLatin1Char('/') + name;
    if (!QFileInfo::exists(dest)) {
        const QString tmp = dest + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
        QFile out(tmp);
        if (!out.open(QIODevice::WriteOnly | QIODevice::Truncate))
            return false;
        const qint64 written = out.write(pngBytes);
        const bool ok = (written == pngBytes.size()) && out.flush();
        out.close();
        if (!ok || std::rename(QFile::encodeName(tmp).constData(), QFile::encodeName(dest).constData()) != 0) {
            QFile::remove(tmp);
            return false;
        }
    }

    QTextCursor cursor(document);
    cursor.setPosition(m_start);
    cursor.setPosition(m_end, QTextCursor::KeepAnchor);
    cursor.beginEditBlock();
    cursor.removeSelectedText();
    const int kind = kindOf(cursor.blockFormat());
    cursor.insertText(QString(pictureChar), picture(kind, name));
    cursor.endEditBlock();
    return true;
}

bool Editor::savePicture(const QString &file, const QUrl &to) const
{
    const QString target = to.toLocalFile();
    if (file.isEmpty() || target.isEmpty() || !QFile::exists(file))
        return false;
    const QString srcCanon = QFileInfo(file).canonicalFilePath();
    const QString dstCanon = QFileInfo(target).canonicalFilePath();
    if (!srcCanon.isEmpty() && srcCanon == dstCanon)
        return true;
    const QString tmp = target + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    if (!QFile::copy(file, tmp)) {
        QFile::remove(tmp);
        return false;
    }
    if (std::rename(QFile::encodeName(tmp).constData(), QFile::encodeName(target).constData()) != 0) {
        QFile::remove(tmp);
        return false;
    }
    return true;
}

void Editor::copyText(const QString &text) const
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

void Editor::copyLink(const QString &url, const QString &label) const
{
    QClipboard *cb = QGuiApplication::clipboard();
    if (url.isEmpty() || !cb)
        return;
    const QString shown = label.trimmed().isEmpty() ? url : label.trimmed();
    auto *mime = new QMimeData;
    mime->setText(url);
    mime->setUrls({QUrl::fromUserInput(url)});
    mime->setHtml(QStringLiteral("<a href=\"%1\">%2</a>").arg(url.toHtmlEscaped(), shown.toHtmlEscaped()));
    cb->setMimeData(mime);
}

QString Editor::pictureAt(int at) const
{
    const QTextDocument *document = text_();
    if (!document || at < 0 || at >= document->characterCount() - 1)
        return {};
    QTextCursor look(const_cast<QTextDocument *>(document));
    look.setPosition(at + 1);
    const QString name = pictureName(look.charFormat());
    return name.isEmpty() ? QString() : fileOf(name);
}

QVariantMap Editor::find(const QString &what, int from, bool backward) const
{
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

// (What is put in takes the marks of what it replaces; settle() dresses
// it as its paragraph's kind.)
void Editor::replace(int start, int end, const QString &with)
{
    QTextDocument *document = text_();
    if (!document)
        return;
    QTextCursor cursor(document);
    cursor.setPosition(start);
    cursor.setPosition(end, QTextCursor::KeepAnchor);
    cursor.insertText(with);
}

int Editor::replaceAll(const QString &what, const QString &with)
{
    QTextDocument *document = text_();
    if (!document || what.isEmpty())
        return 0;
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

bool Editor::exportPdf(const QUrl &file, const QString &title, const QSizeF &size, const QVariantMap &options) const
{
    const QTextDocument *document = text_();
    const QString dest = file.toLocalFile();
    if (!document || dest.isEmpty())
        return false;
    const bool rewrapToFit = options.value(QStringLiteral("rewrapToFit"), true).toBool();
    const QString tmpDest = dest + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    {
    QPdfWriter writer(tmpDest);
    writer.setTitle(title);
    writer.setCreator(QStringLiteral("Notes"));
    const bool validSize = !size.isEmpty()
        && std::isfinite(size.width()) && std::isfinite(size.height())
        && size.width() <= 14400 && size.height() <= 14400;
    if (!validSize)
        writer.setPageSize(QPageSize(QLocale().measurementSystem() == QLocale::MetricSystem ? QPageSize::A4 : QPageSize::Letter));
    else
        writer.setPageSize(QPageSize(size.width() > size.height() ? size.transposed() : size, QPageSize::Point, QString(), QPageSize::ExactMatch));
    writer.setPageOrientation(validSize && size.width() > size.height() ? QPageLayout::Landscape : QPageLayout::Portrait);
    // An inch all round.
    writer.setPageMargins(QMarginsF(72, 72, 72, 72), QPageLayout::Point);
    // On paper the marks are text: a copy with each written before its
    // item, in points for the window's pixels.
    // Laid out for the page here, in the screen's dots (print() turns them
    // into the paper's): left to lay it out itself, print() numbers the
    // pages, and a Mac's are bare.
    const QScreen *screen = QGuiApplication::primaryScreen();
    const qreal dots = screen ? qRound(screen->logicalDotsPerInchX()) : 96;
    const QSizeF page = writer.pageLayout().paintRect(QPageLayout::Point).size() * dots / 72;
    QTextDocument paper;
    QFont font = document->defaultFont();
    font.setPointSizeF(sizeOf(Body));
    paper.setDefaultFont(font);
    QTextCursor cursor(&paper);
    bool first = true;
    QList<int> numbers;
    const QVariantList list = paragraphs();
    // A run of a paragraph on paper, in a kind's type.
    const auto onPaper = [this](int kind, bool quoted, const Marks &marks) {
        QTextCharFormat format;
        format.setFontPointSize(sizeOf(kind));
        format.setFontWeight(headed(kind) || marks.bold ? QFont::Bold : QFont::Normal);
        format.setFontItalic(marks.italic || quoted);
        format.setFontUnderline(marks.underline || !marks.link.isEmpty());
        format.setFontStrikeOut(marks.strike);
        if (kind == Mono) {
            format.setFontFamilies({m_mono});
            format.setFontFixedPitch(true);
        }
        if (!marks.link.isEmpty()) {
            // (On paper, the color links have in the light.)
            format.setAnchor(true);
            format.setAnchorHref(marks.link);
            format.setForeground(QColor(0xb5, 0x89, 0x00));
        }
        return format;
    };
    for (int at = 0; at < list.size(); ++at) {
        const QVariantMap paragraph = list.at(at).toMap();
        // A table: Qt's own, with hairlines round its cells (pictures in
        // one are left out).
        const int which = paragraph.value(QStringLiteral("table")).toInt();
        if (which > 0) {
            int end = at, rows = 0, columns = 0;
            for (; end < list.size() && list.at(end).toMap().value(QStringLiteral("table")).toInt() == which; ++end) {
                rows = qMax(rows, list.at(end).toMap().value(QStringLiteral("row")).toInt() + 1);
                columns = qMax(columns, list.at(end).toMap().value(QStringLiteral("column")).toInt() + 1);
            }
            QTextTableFormat shape;
            shape.setCellPadding(5 * dots / 72);
            shape.setCellSpacing(0);
            // (A whole dot of the screen's: Qt draws no thinner line
            // between cells.)
            shape.setBorder(1);
            shape.setBorderStyle(QTextFrameFormat::BorderStyle_Solid);
            shape.setBorderBrush(QColor(0xb0, 0xb0, 0xb0));
            shape.setBorderCollapse(true);
            shape.setTopMargin(4 * dots / 72);
            shape.setBottomMargin(4 * dots / 72);
            shape.setWidth(QTextLength(QTextLength::PercentageLength, 100));
            shape.setColumnWidthConstraints(QList<QTextLength>(columns, QTextLength(QTextLength::PercentageLength, 100.0 / columns)));
            QTextTable *table = cursor.insertTable(rows, columns, shape);
            for (int k = at; k < end; ++k) {
                const QVariantMap cell = list.at(k).toMap();
                QTextCursor in = table->cellAt(cell.value(QStringLiteral("row")).toInt(), cell.value(QStringLiteral("column")).toInt()).firstCursorPosition();
                const QVariantList runs = cell.value(QStringLiteral("runs")).toList();
                for (const QVariant &each : runs) {
                    if (!each.toMap().contains(QStringLiteral("picture")))
                        in.insertText(each.toMap().value(QStringLiteral("text")).toString(), onPaper(Body, false, marksOf(each.toMap())));
                }
            }
            cursor.setPosition(table->lastPosition() + 1);
            numbers.clear();
            first = true;
            at = end - 1;
            continue;
        }
        const int kind = kindNamed(paragraph.value(QStringLiteral("kind")).toString());
        const int level = isList(kind) ? paragraph.value(QStringLiteral("level")).toInt() : 0;
        const bool quoted = paragraph.value(QStringLiteral("quote")).toBool();
        QString mark;
        if (kind == Number) {
            numbers.resize(level + 1);
            mark = QString::number(++numbers[level]) + QStringLiteral(".  ");
        } else if (isList(kind)) {
            if (numbers.size() > level)
                numbers.resize(level);
            mark = kind == Bullet ? QStringLiteral("•  ") : kind == Dash ? QStringLiteral("–  ")
                 : paragraph.value(QStringLiteral("checked")).toBool() ? QStringLiteral("☑  ") : QStringLiteral("☐  ");
        } else {
            numbers.clear();
        }
        QTextBlockFormat block;
        block.setLeftMargin((quoted ? 2 * quoteInset : 0) + (isList(kind) ? 8 + level * levelInset : 0));
        const auto dressed = [&](const Marks &marks) { return onPaper(kind, quoted, marks); };
        if (first)
            cursor.setBlockFormat(block);
        else
            cursor.insertBlock(block);
        first = false;
        if (!mark.isEmpty())
            cursor.insertText(mark, dressed({}));
        const QVariantList runs = paragraph.value(QStringLiteral("runs")).toList();
        for (const QVariant &each : runs) {
            const QVariantMap run = each.toMap();
            const QString name = run.value(QStringLiteral("picture")).toString();
            if (name.isEmpty()) {
                cursor.insertText(run.value(QStringLiteral("text")).toString(), dressed(marksOf(run)));
                continue;
            }
            auto *self = const_cast<Editor *>(this);
            const QSize natural = self->naturalOf(name);
            // A picture: a point for each of its pixels, no wider than
            // the page and no taller (it is never cut in two).
            const qreal tall = page.height() - 2 * paper.documentMargin() - 2 * sizeOf(Body) * dots / 72.0;
            qreal wide = qMin(natural.width() * dots / 72.0, page.width() - block.leftMargin() - 2 * paper.documentMargin());
            wide = qMin(wide, tall * natural.width() / qMax(1, natural.height()));
            QTextImageFormat image;
            image.setName(QStringLiteral("picture:") + name);
            image.setWidth(wide);
            image.setHeight(wide * natural.height() / qMax(1, natural.width()));
            const QImage paperImg = adaptSketchForSurface(self->master(name), name, false, false);
            paper.addResource(QTextDocument::ImageResource, QUrl(image.name()), paperImg);
            cursor.insertImage(image);
        }
    }
    if (rewrapToFit) {
        paper.setPageSize(page);
        paper.print(&writer);
    } else {
        // Preserve original line breaks (no rewrap) and scale uniformly to fit the printable width
        // so long lines are never clipped at the right page edge.
        QTextOption opt = paper.defaultTextOption();
        opt.setWrapMode(QTextOption::NoWrap);
        paper.setDefaultTextOption(opt);
        paper.setTextWidth(-1);
        const qreal naturalW = paper.idealWidth();
        const qreal fit = (naturalW > page.width() && naturalW > 1.0) ? (page.width() / naturalW) : 1.0;
        const qreal docW = qMax(page.width(), naturalW);
        const qreal docPageH = page.height() / fit;
        paper.setPageSize(QSizeF(docW, docPageH));

        QPainter painter(&writer);
        if (!painter.isActive()) {
            QFile::remove(tmpDest);
            return false;
        }
        const int totalPages = qMax(1, paper.pageCount());
        const qreal scale = (qreal(writer.resolution()) / qMax<qreal>(1.0, dots)) * fit;
        for (int p = 0; p < totalPages; ++p) {
            if (p > 0)
                writer.newPage();
            painter.save();
            painter.scale(scale, scale);
            painter.translate(0, -p * docPageH);
            paper.drawContents(&painter, QRectF(0, p * docPageH, docW, docPageH));
            painter.restore();
        }
        painter.end();
    }
    }
    if (std::rename(QFile::encodeName(tmpDest).constData(), QFile::encodeName(dest).constData()) != 0) {
        QFile::remove(tmpDest);
        return false;
    }
    return true;
}
