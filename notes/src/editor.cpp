#include "editor.h"

#include <QAbstractTextDocumentLayout>
#include <QBuffer>
#include <QClipboard>
#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFont>
#include <QGuiApplication>
#include <QImageReader>
#include <QJsonArray>
#include <QJsonDocument>
#include <QLocale>
#include <QMimeData>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPdfWriter>
#include <QRegularExpression>
#include <QSaveFile>
#include <QScreen>
#include <QTextCursor>
#include <QTextDocument>
#include <QTextList>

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
    return run;
}

Marks marksOf(const QVariantMap &run)
{
    return {run.value(QStringLiteral("bold")).toBool(), run.value(QStringLiteral("italic")).toBool(), run.value(QStringLiteral("underline")).toBool(),
            run.value(QStringLiteral("strike")).toBool(), run.value(QStringLiteral("link")).toString()};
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
    return marks;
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
    m_document = document;
    m_connected = text_();
    m_pendingAt = -1;
    if (m_connected) {
        connect(m_connected, &QTextDocument::contentsChange, this, &Editor::contentsChanged);
        // Pictures in it are ours to size and draw.
        m_connected->documentLayout()->registerHandler(PictureObject, this);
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
}

void Editor::setAttachments(const QString &directory)
{
    if (m_attachments == directory)
        return;
    m_attachments = directory;
    Q_EMIT attachmentsChanged();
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
    format.setProperty(QTextFormat::FontPixelSize, sizeOf(kind));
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
    if (added == 1 && m_start == m_end && at.isValid() && kindOf(at.blockFormat()) == Body && m_cursor == at.position() + at.length() - 1) {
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
    if (made == m_markers)
        return;
    m_markers = made;
    Q_EMIT markersChanged();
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
    for (QTextBlock block = document->findBlock(m_start); block.isValid() && block.position() < m_end; block = block.next()) {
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
    for (QTextBlock block = document->findBlock(from); block.isValid() && block.position() <= to; block = block.next())
        blocks.append(block);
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
    QTextCursor(block).setBlockFormat(shape(Check, levelOf(format), !format.boolProperty(CheckedProperty), format.boolProperty(QuoteProperty)));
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

// The paragraphs between two places, the first and the last cut to them.
QVariantList Editor::taken(int from, int to) const
{
    QVariantList list;
    const QTextDocument *document = text_();
    if (!document)
        return list;
    for (QTextBlock block = document->findBlock(from); block.isValid() && block.position() < qMax(to, from + 1); block = block.next()) {
        const QTextBlockFormat format = block.blockFormat();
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
                    && last.strike == read.strike && last.link == read.link) {
                    before.insert(QStringLiteral("text"), before.value(QStringLiteral("text")).toString() + text);
                    runs.last() = before;
                    continue;
                }
            }
            runs.append(runOf(text, read));
        }
        list.append(QVariantMap{
            {QStringLiteral("kind"), nameOf(kindOf(format))},
            {QStringLiteral("level"), levelOf(format)},
            {QStringLiteral("checked"), format.boolProperty(CheckedProperty)},
            {QStringLiteral("quote"), format.boolProperty(QuoteProperty)},
            {QStringLiteral("runs"), runs},
        });
        if (to <= from)
            break;
    }
    return list;
}

QVariantList Editor::paragraphs() const
{
    const QTextDocument *document = text_();
    return document ? taken(0, document->characterCount()) : QVariantList();
}

// Paragraphs put in at a cursor: the first into the paragraph the cursor
// is in (which takes its kind if it was empty), each of the others in one
// of its own.
void Editor::put(QTextCursor &cursor, const QVariantList &paragraphs)
{
    bool first = true;
    for (const QVariant &entry : paragraphs) {
        const QVariantMap paragraph = entry.toMap();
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
        const QVariantList runs = paragraph.value(QStringLiteral("runs")).toList();
        for (const QVariant &each : runs) {
            const QVariantMap run = each.toMap();
            const QString name = run.value(QStringLiteral("picture")).toString();
            if (!name.isEmpty() && !name.contains(QLatin1Char('/')))
                cursor.insertText(QString(pictureChar), picture(kind, name));
            else
                cursor.insertText(run.value(QStringLiteral("text")).toString().remove(pictureChar), dress(kind, marksOf(run)));
        }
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
    const QString clean = QString(text).remove(pictureChar);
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
    remark();
    m_changed.start();
}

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
    // A picture by itself is a picture to other programs too.
    if (m_end - m_start == 1) {
        const QString file = pictureAt(m_start);
        const QImage image = file.isEmpty() ? QImage() : QImage(file);
        if (!image.isNull())
            data->setImageData(image);
    }
    data->setData(ourMime, QJsonDocument(QJsonArray::fromVariantList(list)).toJson(QJsonDocument::Compact));
    QGuiApplication::clipboard()->setMimeData(data);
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

void Editor::paste()
{
    QTextDocument *document = text_();
    const QMimeData *data = QGuiApplication::clipboard()->mimeData();
    if (!document || !data)
        return;
    QVariantList ours;
    if (data->hasFormat(ourMime))
        ours = QJsonDocument::fromJson(data->data(ourMime)).array().toVariantList();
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
    if (ours.isEmpty() && names.isEmpty() && !data->hasText())
        return;
    QTextCursor cursor(document);
    cursor.setPosition(m_start);
    cursor.setPosition(m_end, QTextCursor::KeepAnchor);
    cursor.beginEditBlock();
    cursor.removeSelectedText();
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
        file.write(bytes);
        if (!file.commit())
            return {};
    }
    return name;
}

// A file taken in if it is a picture: its name among the attachments, or
// nothing. (A PDF's first page is no picture.)
QString Editor::adopt(const QString &path)
{
    const QFileInfo info(path);
    if (!info.isFile() || info.size() > largestFile || m_attachments.isEmpty())
        return {};
    if (info.absolutePath() == QFileInfo(m_attachments).absoluteFilePath())
        return info.fileName();
    QImageReader reader(path);
    reader.setDecideFormatFromContent(true);
    const QString format = QString::fromLatin1(reader.format()).toLower();
    if (!reader.canRead() || format.isEmpty() || format == QLatin1String("pdf"))
        return {};
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return {};
    return keep(file.readAll(), format == QLatin1String("jpeg") ? QStringLiteral("jpg") : format);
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
    QImageReader reader(fileOf(name));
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
    QImageReader reader(fileOf(name));
    reader.setDecideFormatFromContent(true);
    reader.setAutoTransform(true);
    const QSize size = reader.size();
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
QSizeF Editor::intrinsicSize(QTextDocument *document, int position, const QTextFormat &format)
{
    const QSize natural = naturalOf(pictureName(format));
    const QTextBlockFormat block = document->findBlock(position).blockFormat();
    const qreal room = document->pageSize().width() - 2 * document->documentMargin() - block.leftMargin() - block.rightMargin();
    const qreal wide = room > 1 ? qMin<qreal>(natural.width(), room) : natural.width();
    return QSizeF(wide, qMax<qreal>(1, wide * natural.height() / qMax(1, natural.width())));
}

// Drawn at the screen's dots: made smaller once, well, and kept until it
// is wanted at another size.
void Editor::drawObject(QPainter *painter, const QRectF &rect, QTextDocument *, int, const QTextFormat &format)
{
    const QString name = pictureName(format);
    const qreal ratio = painter->device() ? painter->device()->devicePixelRatioF() : 1;
    const QImage full = master(name);
    const QSize wanted(qBound(1, qRound(rect.width() * ratio), qMax(1, full.width())), qBound(1, qRound(rect.height() * ratio), qMax(1, full.height())));
    QImage drawn = m_drawn.value(name);
    if (drawn.size() != wanted) {
        drawn = full.size() == wanted ? full : full.scaled(wanted, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
        if (m_drawn.size() >= 32)
            m_drawn.clear();
        m_drawn.insert(name, drawn);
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

bool Editor::savePicture(const QString &file, const QUrl &to) const
{
    const QString target = to.toLocalFile();
    if (file.isEmpty() || target.isEmpty() || !QFile::exists(file))
        return false;
    if (QFile::exists(target) && !QFile::remove(target))
        return false;
    return QFile::copy(file, target);
}

void Editor::copyText(const QString &text) const
{
    QGuiApplication::clipboard()->setText(text);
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
    int count = 0;
    for (QTextCursor found = document->find(what, 0); !found.isNull(); found = document->find(what, found))
        ++count;
    return count;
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

bool Editor::exportPdf(const QUrl &file, const QString &title, const QSizeF &size) const
{
    const QTextDocument *document = text_();
    if (!document)
        return false;
    QPdfWriter writer(file.toLocalFile());
    writer.setTitle(title);
    writer.setCreator(QStringLiteral("Notes"));
    if (size.isEmpty())
        writer.setPageSize(QPageSize(QLocale().measurementSystem() == QLocale::MetricSystem ? QPageSize::A4 : QPageSize::Letter));
    else
        writer.setPageSize(QPageSize(size.width() > size.height() ? size.transposed() : size, QPageSize::Point, QString(), QPageSize::ExactMatch));
    writer.setPageOrientation(size.width() > size.height() ? QPageLayout::Landscape : QPageLayout::Portrait);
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
    for (const QVariant &entry : list) {
        const QVariantMap paragraph = entry.toMap();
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
        const auto dressed = [&](const Marks &marks) {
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
            paper.addResource(QTextDocument::ImageResource, QUrl(image.name()), self->master(name));
            cursor.insertImage(image);
        }
    }
    paper.setPageSize(page);
    paper.print(&writer);
    return true;
}
