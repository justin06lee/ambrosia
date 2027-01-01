#include "spelling.h"

#if __has_include(<Sonnet/Speller>)
#include <Sonnet/Speller>
#define KIT_SPELLING_SONNET 1
#else
namespace Sonnet {
class Speller {
public:
    bool isValid() const { return false; }
    void setLanguage(const QString &) {}
    QStringList availableLanguages() const { return {}; }
    QStringList suggest(const QString &) const { return {}; }
    bool isMisspelled(const QString &) const { return false; }
    void addToSession(const QString &) {}
    void addToPersonal(const QString &) {}
};
}
#endif

#include <QAbstractTextDocumentLayout>
#include <QCoreApplication>
#include <QLocale>
#include <QTextBlock>
#include <QTextCursor>
#include <QTextLayout>

#include <algorithm>
#include <cmath>

using namespace Qt::StringLiterals;

namespace
{
bool latin(QChar c)
{
    return c.isLetter() && c.script() == QChar::Script_Latin;
}
bool apostrophe(QChar c)
{
    return c == u'\'' || c == u'’';
}

int damerauDistance(const QString &a, const QString &b)
{
    const int n = a.size(), m = b.size();
    if (n > 64 || m > 64 || qAbs(n - m) > 2)
        return 3;
    QList<QList<int>> d(n + 1, QList<int>(m + 1, 0));
    for (int i = 0; i <= n; ++i)
        d[i][0] = i;
    for (int j = 0; j <= m; ++j)
        d[0][j] = j;
    for (int i = 1; i <= n; ++i) {
        for (int j = 1; j <= m; ++j) {
            const int cost = a.at(i - 1) == b.at(j - 1) ? 0 : 1;
            int v = qMin(qMin(d[i - 1][j] + 1, d[i][j - 1] + 1), d[i - 1][j - 1] + cost);
            if (i > 1 && j > 1 && a.at(i - 1) == b.at(j - 2) && a.at(i - 2) == b.at(j - 1))
                v = qMin(v, d[i - 2][j - 2] + 1);
            d[i][j] = v;
        }
    }
    return d[n][m];
}

// The words of a line that can be asked about, each as where it starts and
// how long it is: letters of the Latin script, an apostrophe between two of
// them part of the word. Nothing of a piece of text that reads as an
// address (a link, an e-mail), nor a word with a figure against it.
template<typename Each>
void words(const QString &text, Each &&each)
{
    const int n = text.size();
    int i = 0;
    while (i < n) {
        int end = i;
        while (end < n && !text.at(end).isSpace())
            ++end;
        const QStringView chunk = QStringView(text).mid(i, end - i);
        if (!chunk.isEmpty() && !chunk.contains(u'@') && !chunk.contains(u"://") && !chunk.startsWith(u"www.")) {
            int j = i;
            while (j < end) {
                if (!text.at(j).isLetter()) {
                    ++j;
                    continue;
                }
                int k = j;
                bool all = true;
                while (k < end && (text.at(k).isLetter() || (apostrophe(text.at(k)) && k + 1 < end && text.at(k + 1).isLetter()))) {
                    all = all && (latin(text.at(k)) || apostrophe(text.at(k)));
                    ++k;
                }
                const bool figure = (j > i && text.at(j - 1).isDigit()) || (k < end && text.at(k).isDigit());
                if (all && !figure && k - j >= 2)
                    each(j, k - j);
                j = k;
            }
        }
        i = end + 1;
    }
}
}

Spelling::Spelling(QObject *parent)
    : QObject(parent)
    , m_speller(std::make_unique<Sonnet::Speller>())
{
    // The system's language where it has a dictionary, else English.
    if (!m_speller->isValid())
        m_speller->setLanguage(u"en_US"_s);
    m_scan.setSingleShot(true);
    m_scan.setInterval(250);
    connect(&m_scan, &QTimer::timeout, this, &Spelling::scan);
    m_place.setSingleShot(true);
    m_place.setInterval(0);
    connect(&m_place, &QTimer::timeout, this, &Spelling::place);
}

Spelling::~Spelling() = default;

bool Spelling::found() const
{
    return m_speller->isValid();
}

void Spelling::setLanguage(const QString &code)
{
    if (code == m_language)
        return;
    m_language = code;
    if (code.isEmpty()) {
        m_speller->setLanguage(QString());
        if (!m_speller->isValid())
            m_speller->setLanguage(u"en_US"_s);
    } else {
        m_speller->setLanguage(code);
    }
    m_known.clear();
    Q_EMIT languageChanged();
    scan();
}

QVariantList Spelling::availableLanguages() const
{
    QVariantList out;
    out.append(QVariantMap{{u"code"_s, QString()}, {u"name"_s, QCoreApplication::translate("Ambrosia", "Automatic by Language")}});
    const QStringList codes = m_speller->availableLanguages();
    for (const QString &code : codes) {
        const QLocale loc(code);
        QString label = loc.nativeLanguageName();
        if (label.isEmpty())
            label = QLocale::languageToString(loc.language());
        if (label.isEmpty() || label == u"C"_s)
            label = code;
        else if (code.contains(u'_') || code.contains(u'-')) {
            const QString territory = QLocale::territoryToString(loc.territory());
            if (!territory.isEmpty() && territory != u"Any Territory"_s)
                label += u" ("_s + territory + u")"_s;
        }
        if (!label.isEmpty())
            label[0] = label[0].toUpper();
        out.append(QVariantMap{{u"code"_s, code}, {u"name"_s, label}});
    }
    std::sort(out.begin() + 1, out.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(u"name"_s).toString().localeAwareCompare(b.toMap().value(u"name"_s).toString()) < 0;
    });
    return out;
}

QStringList Spelling::suggest(const QString &word)
{
    if (!m_speller->isValid() || word.trimmed().isEmpty())
        return {};
    QString asked = word.trimmed();
    asked.replace(u'’', u'\'');
    return m_speller->suggest(asked).mid(0, 12);
}

void Spelling::setDocument(QQuickTextDocument *document)
{
    if (document == m_given)
        return;
    if (m_document) {
        disconnect(m_document, nullptr, this, nullptr);
        if (m_document->documentLayout()) {
            disconnect(m_document->documentLayout(), nullptr, this, nullptr);
            disconnect(m_document->documentLayout(), nullptr, &m_place, nullptr);
        }
    }
    m_given = document;
    m_document = document ? document->textDocument() : nullptr;
    m_typing = -1;
    if (m_document) {
        connect(m_document, &QTextDocument::contentsChange, this, &Spelling::changed);
        // The lines moved (a font, a page's size): the words are where
        // they were in the text, and somewhere else on the page.
        if (auto *layout = m_document->documentLayout())
            connect(layout, &QAbstractTextDocumentLayout::documentSizeChanged, &m_place, qOverload<>(&QTimer::start));
    }
    Q_EMIT documentChanged();
    scan();
}

void Spelling::setActive(bool active)
{
    if (active == m_active)
        return;
    m_active = active;
    Q_EMIT activeChanged();
    scan();
}

void Spelling::setCursorPosition(int position)
{
    if (position == m_cursor)
        return;
    m_cursor = position;
    Q_EMIT cursorPositionChanged();
    if (m_typing < 0 || position == m_typing)
        return;
    // Still in the word that was being typed, or out of it: then it is
    // judged now.
    if (sameWord(m_typing, position)) {
        m_typing = position;
    } else {
        m_typing = -1;
        scan();
    }
}

// Whether nothing but a word's letters lies between two places in the text.
bool Spelling::sameWord(int one, int other) const
{
    if (!m_document || one < 0 || other < 0)
        return false;
    const int from = qMin(one, other), to = qMax(one, other);
    const QTextBlock block = m_document->findBlock(from);
    if (!block.isValid() || to > block.position() + block.length() - 1)
        return false;
    const QString text = block.text();
    const int startIdx = qMax(0, from - block.position());
    const int endIdx = qMin(to - block.position(), text.size());
    for (int i = startIdx; i < endIdx; ++i) {
        if (!text.at(i).isLetter() && !apostrophe(text.at(i)))
            return false;
    }
    return true;
}

void Spelling::setViewTop(qreal top)
{
    if (!std::isfinite(top) || qFuzzyCompare(top + 1, m_top + 1))
        return;
    m_top = top;
    Q_EMIT viewChanged();
    show();
}

void Spelling::setAcross(qreal across)
{
    if (!std::isfinite(across) || qFuzzyCompare(across + 1, m_across + 1))
        return;
    m_across = across;
    Q_EMIT acrossChanged();
    m_place.start();
}

void Spelling::setViewBottom(qreal bottom)
{
    if (!std::isfinite(bottom) || qFuzzyCompare(bottom + 1, m_bottom + 1))
        return;
    m_bottom = bottom;
    Q_EMIT viewChanged();
    show();
}

bool Spelling::wrong(const QString &word)
{
    const auto known = m_known.constFind(word);
    if (known != m_known.constEnd())
        return *known;
    QString asked = word;
    asked.replace(u'’', u'\'');
    // hunspell's English has OK and okay alone; a Mac passes "ok" too.
    const bool is = asked.compare(u"ok"_s, Qt::CaseInsensitive) != 0 && m_speller->isMisspelled(asked);
    if (m_known.size() >= 16384)
        m_known.clear();
    m_known.insert(word, is);
    return is;
}

// The text changed: what is marked after the change moves with it at once
// (the dots stay under their words while typing), what the change went
// through is dropped, and the whole is read again in a moment.
void Spelling::changed(int position, int removed, int added)
{
    const int by = added - removed;
    for (auto it = m_wrong.begin(); it != m_wrong.end();) {
        if (it->start >= position + removed) {
            it->start += by;
            ++it;
        } else if (it->start + it->length >= position) {
            it = m_wrong.erase(it);
        } else {
            ++it;
        }
    }
    m_typing = position + added;
    m_place.start();
    m_scan.start();
}

void Spelling::scan()
{
    m_scan.stop();
    m_wrong.clear();
    if (m_document && m_active && m_speller->isValid()) {
        constexpr int kMaxScanChars = 65536;
        constexpr int kMaxWrongRanges = 1500;
        int scannedChars = 0;
        for (QTextBlock block = m_document->begin(); block.isValid(); block = block.next()) {
            if (scannedChars >= kMaxScanChars || m_wrong.size() >= kMaxWrongRanges)
                break;
            const QString text = block.text();
            scannedChars += text.size() + 1;
            const int at = block.position();
            words(text, [&](int start, int length) {
                if (m_wrong.size() >= kMaxWrongRanges || !wrong(text.mid(start, length)))
                    return;
                const int from = at + start;
                // Still being typed: the insertion point is in it or at
                // its end, where the last change left it.
                if (m_typing >= from && m_typing <= from + length)
                    return;
                m_wrong.append({from, length});
            });
        }
    }
    place();
}

// Where each marked word lies: along its line from its first letter to its
// last (to the line's end for a word broken over two), on the baseline.
void Spelling::place()
{
    m_place.stop();
    m_spots.clear();
    if (m_document && m_document->documentLayout()) {
        m_spots.reserve(m_wrong.size());
        for (const Range &range : std::as_const(m_wrong)) {
            const QTextBlock block = m_document->findBlock(range.start);
            if (!block.isValid() || !block.layout())
                continue;
            const int within = range.start - block.position();
            const QTextLine line = block.layout()->lineForTextPosition(within);
            if (!line.isValid())
                continue;
            const int until = qMin(within + range.length, line.textStart() + line.textLength());
            const qreal from = line.cursorToX(within);
            const qreal to = line.cursorToX(until);
            // (Where the document's layout has the block: inside a
            // table its own layout only knows its place in the cell.)
            const QPointF origin = m_document->documentLayout()->blockBoundingRect(block).topLeft();
            m_spots.append({origin.x() + qMin(from, to), origin.y() + line.y() + line.ascent(), qAbs(to - from)});
        }
    }
    show();
}

void Spelling::show()
{
    QVariantList marks;
    const bool all = m_top == 0 && m_bottom == 0;
    const qreal beyond = 400;
    for (const Spot &spot : std::as_const(m_spots)) {
        if (!all && (spot.y < m_top - beyond || spot.y > m_bottom + beyond))
            continue;
        marks.append(QVariantMap{{u"x"_s, spot.x}, {u"y"_s, spot.y}, {u"width"_s, spot.width}});
        if (marks.size() >= 1500)
            break;
    }
    if (marks == m_marks)
        return;
    m_marks = marks;
    Q_EMIT marksChanged();
}

QVariantMap Spelling::wordAt(int position)
{
    QVariantMap found{{u"word"_s, QString()}, {u"start"_s, 0}, {u"length"_s, 0}, {u"wrong"_s, false}, {u"guesses"_s, QStringList()}};
    if (!m_document)
        return found;
    const QTextBlock block = m_document->findBlock(position);
    if (!block.isValid())
        return found;
    const QString text = block.text();
    const int within = position - block.position();
    words(text, [&](int start, int length) {
        if (within < start || within > start + length)
            return;
        const QString word = text.mid(start, length);
        found[u"word"_s] = word;
        found[u"start"_s] = block.position() + start;
        found[u"length"_s] = length;
        if (m_active && m_speller->isValid() && wrong(word)) {
            QString asked = word;
            asked.replace(u'’', u'\'');
            found[u"wrong"_s] = true;
            found[u"guesses"_s] = m_speller->suggest(asked).mid(0, 5);
        }
    });
    return found;
}

QVariantMap Spelling::next(int from)
{
    if (!m_document || !m_speller->isValid())
        return {};
    Range first{-1, 0}, after{-1, 0};
    for (QTextBlock block = m_document->begin(); block.isValid() && after.start < 0; block = block.next()) {
        const QString text = block.text();
        const int at = block.position();
        words(text, [&](int start, int length) {
            if (after.start >= 0 || !wrong(text.mid(start, length)))
                return;
            if (first.start < 0)
                first = {at + start, length};
            if (at + start >= from)
                after = {at + start, length};
        });
    }
    const Range found = after.start >= 0 ? after : first;
    if (found.start < 0)
        return {};
    return {{u"start"_s, found.start}, {u"length"_s, found.length}};
}

QVariantMap Spelling::autoCorrect(int position)
{
    if (!m_active || !m_document || !m_speller->isValid() || position <= 0)
        return {};
    const QTextBlock block = m_document->findBlock(position);
    if (!block.isValid())
        return {};
    const QString text = block.text();
    const int within = position - block.position();
    QVariantMap out;
    words(text, [&](int start, int length) {
        if (!out.isEmpty() || start + length != within || length < 3)
            return;
        const QString word = text.mid(start, length);
        // Never silently rewrite ALL-CAPS acronyms or valid dictionary words.
        if (word == word.toUpper() || !wrong(word))
            return;
        QString asked = word;
        asked.replace(u'’', u'\'');
        const QStringList guesses = m_speller->suggest(asked);
        if (guesses.isEmpty())
            return;
        QString top = guesses.constFirst().trimmed();
        if (top.isEmpty() || top.contains(u' ') || top.contains(u'-'))
            return;
        const int maxDist = asked.size() <= 4 ? 1 : 2;
        if (damerauDistance(asked.toLower(), top.toLower()) > maxDist)
            return;
        if (word.at(0).isUpper() && top.at(0).isLower())
            top[0] = top.at(0).toUpper();
        if (top == word)
            return;
        out = {
            {u"start"_s, block.position() + start},
            {u"length"_s, length},
            {u"word"_s, word},
            {u"replacement"_s, top},
        };
    });
    return out;
}

void Spelling::replace(int start, int length, const QString &with)
{
    if (!m_document || start < 0 || length <= 0)
        return;
    const int maxPos = qMax(0, m_document->characterCount() - 1);
    if (start > maxPos || length > maxPos - start)
        return;
    QTextCursor cursor(m_document);
    cursor.setPosition(start);
    cursor.setPosition(start + length, QTextCursor::KeepAnchor);
    // The letters keep the look of the ones they take the place of.
    const QTextCharFormat format = cursor.charFormat();
    cursor.insertText(with, format);
    m_typing = -1;
}

void Spelling::ignore(const QString &word)
{
    QString asked = word;
    asked.replace(u'’', u'\'');
    m_speller->addToSession(asked);
    m_known.clear();
    scan();
}

void Spelling::learn(const QString &word)
{
    QString asked = word;
    asked.replace(u'’', u'\'');
    m_speller->addToPersonal(asked);
    m_known.clear();
    scan();
}
