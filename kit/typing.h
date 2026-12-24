#pragma once

#include <QClipboard>
#include <QCoreApplication>
#include <QDir>
#include <QDateTime>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QKeyEvent>
#include <QList>
#include <QMap>
#include <QObject>
#include <QQuickItem>
#include <QQuickTextDocument>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QString>
#include <QTextBlock>
#include <QTextCursor>
#include <QTextDocument>
#include <QTextFragment>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

// What a Mac's Edit menu does to a text besides cut, copy and paste, for
// an app of ours that edits one in a Qt Quick TextEdit (TextEdit, Notes):
// Substitutions (curly quotes and a long dash as they are typed),
// Transformations (upper case, lower case, capitalized) and Paste and
// Match Style. A header alone: an app lists it among its QML module's
// sources.
//
// The TextEdit keeps a cursor of its own that nothing outside can reach.
// What is typed in a key's place is therefore sent to it as a key of our
// own making, so it lands as typing does (the format being typed in, one
// step for Undo, the insertion point told to everyone). What is changed
// by a cursor of ours moves the TextEdit's without a word, so its place
// is set again afterwards.
class Typing : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString doubleQuoteStyle READ doubleQuoteStyle WRITE setDoubleQuoteStyle NOTIFY quoteStyleChanged)
    Q_PROPERTY(QString singleQuoteStyle READ singleQuoteStyle WRITE setSingleQuoteStyle NOTIFY quoteStyleChanged)

public:
    using QObject::QObject;

    QString doubleQuoteStyle() const { return m_doubleQuoteStyle; }
    void setDoubleQuoteStyle(const QString &style)
    {
        if (style.size() >= 2 && style != m_doubleQuoteStyle) {
            m_doubleQuoteStyle = style;
            Q_EMIT quoteStyleChanged();
        }
    }
    QString singleQuoteStyle() const { return m_singleQuoteStyle; }
    void setSingleQuoteStyle(const QString &style)
    {
        if (style.size() >= 2 && style != m_singleQuoteStyle) {
            m_singleQuoteStyle = style;
            Q_EMIT quoteStyleChanged();
        }
    }

Q_SIGNALS:
    void quoteStyleChanged();

public:

    // A key about to go into `edit` (call from Keys.onPressed with the
    // event's text): true when something else was typed in its place.
    // Quotes: " and ' open after nothing, a space or an opening bracket
    // and close anywhere else (so ' in a word is an apostrophe). Dashes:
    // a second hyphen makes the two a long dash. Text Replacement: expands
    // macOS built-in typographic tokens ((c), (r), (tm), 1/2, ..., ->, etc.)
    // and user-defined entries from ~/.config/ambrosia/text-replacements.json.
    Q_INVOKABLE bool typed(QQuickItem *edit, const QString &text, bool quotes, bool dashes, bool textReplace = false)
    {
        if (!edit || m_typing || text.size() != 1 || edit->property("readOnly").toBool())
            return false;
        const QChar key = text.at(0);
        const int from = edit->property("selectionStart").toInt();
        const int to = edit->property("selectionEnd").toInt();
        QString put;
        if (quotes && (key == u'"' || key == u'\'')) {
            const QString before = from > 0 ? textOf(edit, from - 1, from) : QString();
            const bool opens = before.isEmpty() || before.at(0).isSpace() || QStringView(u"([{<“‘«„‹‚—–-/").contains(before.at(0));
            const QChar openD = m_doubleQuoteStyle.front(), closeD = m_doubleQuoteStyle.back();
            const QChar openS = m_singleQuoteStyle.front(), closeS = m_singleQuoteStyle.back();
            put = key == u'"' ? QString(opens ? openD : closeD) : QString(opens ? openS : closeS);
        } else if (dashes && key == u'-' && from == to && from > 0 && textOf(edit, from - 1, from) == QStringLiteral(u"-")) {
            select(edit, from - 1, from);
            put = QStringLiteral(u"—");
        } else if (textReplace && from == to && from > 0) {
            // Immediate symbol completions (triggered on the closing character itself):
            if (key == u'.' && from >= 2 && textOf(edit, from - 2, from) == QStringLiteral("..")) {
                select(edit, from - 2, from);
                put = QStringLiteral(u"…");
            } else if (key == u')' && from >= 2) {
                const int look = qMin(from, 4);
                const QString tail = textOf(edit, from - look, from) + key;
                const QString low = tail.toLower();
                if (low.endsWith(QLatin1String("(c)"))) {
                    select(edit, from - 2, from);
                    put = QStringLiteral(u"©");
                } else if (low.endsWith(QLatin1String("(r)"))) {
                    select(edit, from - 2, from);
                    put = QStringLiteral(u"®");
                } else if (low.endsWith(QLatin1String("(tm)"))) {
                    select(edit, from - 3, from);
                    put = QStringLiteral(u"™");
                } else {
                    return false;
                }
            } else if (key.isSpace() || QStringView(u".,;:!?").contains(key)) {
                // Word/token replacements triggered on whitespace or punctuation boundary.
                const int look = qMin(from, 32);
                const QString window = textOf(edit, from - look, from);
                int wordStart = window.size();
                while (wordStart > 0 && !window.at(wordStart - 1).isSpace())
                    --wordStart;
                const QString token = window.mid(wordStart);
                const QString repl = replacementFor(token);
                if (repl.isEmpty())
                    return false;
                select(edit, from - token.size(), from);
                put = repl + key;
            } else {
                return false;
            }
        } else {
            return false;
        }
        m_typing = true;
        QKeyEvent down(QEvent::KeyPress, Qt::Key_unknown, Qt::NoModifier, put);
        QCoreApplication::sendEvent(edit, &down);
        QKeyEvent up(QEvent::KeyRelease, Qt::Key_unknown, Qt::NoModifier, put);
        QCoreApplication::sendEvent(edit, &up);
        m_typing = false;
        return true;
    }

    // Return the configured replacement for a token (built-ins + user JSON), or empty.
    static QString replacementFor(const QString &token)
    {
        if (token.isEmpty())
            return {};
        static const QMap<QString, QString> builtIn = {
            {QStringLiteral("1/2"), QStringLiteral(u"½")},
            {QStringLiteral("1/4"), QStringLiteral(u"¼")},
            {QStringLiteral("3/4"), QStringLiteral(u"¾")},
            {QStringLiteral("->"), QStringLiteral(u"→")},
            {QStringLiteral("<-"), QStringLiteral(u"←")},
            {QStringLiteral("!="), QStringLiteral(u"≠")},
            {QStringLiteral("<="), QStringLiteral(u"≤")},
            {QStringLiteral(">="), QStringLiteral(u"≥")},
            {QStringLiteral("+-"), QStringLiteral(u"±")},
            {QStringLiteral("omw"), QStringLiteral("On my way!")},
        };
        static const QString userPath = [] {
            QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
            if (cfg.isEmpty())
                cfg = QDir::homePath() + QStringLiteral("/.config");
            return cfg + QStringLiteral("/ambrosia/text-replacements.json");
        }();
        static qint64 s_mtime = -2;
        static qint64 s_size = -2;
        static QJsonObject s_userMap;
        const QFileInfo fi(userPath);
        const qint64 mt = fi.exists() ? fi.lastModified().toMSecsSinceEpoch() : -1;
        const qint64 sz = fi.exists() ? fi.size() : -1;
        if (mt != s_mtime || sz != s_size) {
            s_mtime = mt;
            s_size = sz;
            s_userMap = {};
            if (fi.exists() && fi.isFile() && sz > 0 && sz <= (1 << 20)) {
                QFile f(userPath);
                if (f.open(QIODevice::ReadOnly)) {
                    QJsonParseError err;
                    const QJsonDocument doc = QJsonDocument::fromJson(f.read(1 << 20), &err);
                    if (err.error == QJsonParseError::NoError && doc.isObject())
                        s_userMap = doc.object();
                }
            }
        }
        const QJsonValue hit = s_userMap.value(token);
        if (hit.isString() && !hit.toString().isEmpty())
            return hit.toString();
        return builtIn.value(token.toLower());
    }

    // Smart Copy/Paste spacing: inserts a single space when pasting a word adjacent
    // to another word character so pasted text never glues words together.
    static QString smartSpace(const QString &pasted, QChar before, QChar after)
    {
        if (pasted.isEmpty())
            return pasted;
        QString out = pasted;
        if (!before.isNull() && before.isLetterOrNumber() && out.front().isLetterOrNumber())
            out.prepend(QLatin1Char(' '));
        if (!after.isNull() && after.isLetterOrNumber() && out.back().isLetterOrNumber())
            out.append(QLatin1Char(' '));
        return out;
    }

    // "upper", "lower" or "capitalize" over the selection, or the word the
    // insertion point is in when nothing is selected. Each run of letters
    // keeps its look; one step for Undo.
    Q_INVOKABLE void transform(QQuickItem *edit, QQuickTextDocument *document, const QString &how)
    {
        QTextDocument *text = document ? document->textDocument() : nullptr;
        if (!edit || !text || edit->property("readOnly").toBool())
            return;
        const int docEnd = qMax(0, text->characterCount() - 1);
        const int cursorWas = qBound(0, edit->property("cursorPosition").toInt(), docEnd);
        int from = qBound(0, edit->property("selectionStart").toInt(), docEnd);
        int to = qBound(from, edit->property("selectionEnd").toInt(), docEnd);
        const bool word = from == to;
        if (word) {
            QTextCursor under(text);
            under.setPosition(from);
            under.select(QTextCursor::WordUnderCursor);
            from = under.selectionStart();
            to = under.selectionEnd();
        }
        if (from >= to)
            return;
        QTextCursor all(text);
        all.setPosition(from);
        all.setPosition(to, QTextCursor::KeepAnchor);
        const QString was = all.selectedText();
        QList<QString> now;
        now.reserve(was.size());
        bool inWord = from > 0 && text->characterAt(from - 1).isLetterOrNumber();
        for (const QChar c : was) {
            const QString one(c);
            if (how == QLatin1String("upper"))
                now.append(one.toUpper());
            else if (how == QLatin1String("lower"))
                now.append(one.toLower());
            else
                now.append(inWord ? one.toLower() : one.toUpper());
            inWord = c.isLetterOrNumber() || (inWord && (c == u'\'' || c == u'’'));
        }
        struct Piece {
            int from, to;
            QTextCharFormat format;
        };
        QList<Piece> pieces;
        for (QTextBlock block = text->findBlock(from); block.isValid() && block.position() < to; block = block.next()) {
            for (auto it = block.begin(); !it.atEnd(); ++it) {
                const QTextFragment fragment = it.fragment();
                const int start = qMax(fragment.position(), from), end = qMin(fragment.position() + fragment.length(), to);
                if (start < end)
                    pieces.append({start, end, fragment.charFormat()});
            }
        }
        int end = to;
        QTextCursor cursor(text);
        cursor.beginEditBlock();
        // From the last backward: the places before a change hold.
        for (auto piece = pieces.crbegin(); piece != pieces.crend(); ++piece) {
            QString changed;
            for (int i = piece->from; i < piece->to; ++i)
                changed += now.at(i - from);
            if (changed == was.mid(piece->from - from, piece->to - piece->from))
                continue;
            cursor.setPosition(piece->from);
            cursor.setPosition(piece->to, QTextCursor::KeepAnchor);
            cursor.insertText(changed, piece->format);
            end += changed.size() - (piece->to - piece->from);
        }
        cursor.endEditBlock();
        if (word) {
            const int at = qMin(cursorWas, end);
            select(edit, at, at);
        } else {
            select(edit, from, end);
        }
    }

    // Smart Links: detect a URL (http://, https://, www.) or email address
    // ending at the end of `window` (strips unmatched trailing punctuation).
    static QVariantMap detectLinkInText(const QString &window, int windowOrigin)
    {
        if (window.isEmpty())
            return {};
        int start = window.size();
        while (start > 0 && !window.at(start - 1).isSpace())
            --start;
        int end = window.size();
        while (start < end && QStringView(u"(<[\"'“‘").contains(window.at(start)))
            ++start;
        while (end > start) {
            const QChar last = window.at(end - 1);
            if (QStringView(u".,;:!?\"'”’>]}").contains(last)) {
                --end;
            } else if (last == u')') {
                const QStringView span = QStringView(window).mid(start, end - start);
                if (span.count(u')') > span.count(u'('))
                    --end;
                else
                    break;
            } else {
                break;
            }
        }
        if (end - start < 4)
            return {};
        const QString token = window.mid(start, end - start);
        QString url;
        static const QRegularExpression httpRe(QStringLiteral("^https?://[^\\s/$.?#][^\\s]*$"), QRegularExpression::CaseInsensitiveOption);
        static const QRegularExpression wwwRe(QStringLiteral("^www\\.[A-Za-z0-9-]+\\.[A-Za-z]{2,}(?:/[^\\s]*)?$"), QRegularExpression::CaseInsensitiveOption);
        static const QRegularExpression mailRe(QStringLiteral("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"));
        if (httpRe.match(token).hasMatch())
            url = token;
        else if (wwwRe.match(token).hasMatch())
            url = QStringLiteral("https://") + token;
        else if (mailRe.match(token).hasMatch())
            url = QStringLiteral("mailto:") + token;
        else
            return {};
        return {
            {QStringLiteral("start"), windowOrigin + start},
            {QStringLiteral("end"), windowOrigin + end},
            {QStringLiteral("text"), token},
            {QStringLiteral("url"), url},
        };
    }

    Q_INVOKABLE QVariantMap detectLink(QQuickItem *edit, int endPos) const
    {
        if (!edit || endPos <= 0)
            return {};
        const int origin = qMax(0, endPos - 256);
        return detectLinkInText(textOf(edit, origin, endPos), origin);
    }

    // macOS Data Detectors: inspects the paragraph around `position` for an
    // actionable URL, email address, phone number, or date spanning `position`.
    Q_INVOKABLE QVariantMap detectDataAt(QQuickTextDocument *document, int position) const
    {
        QTextDocument *doc = document ? document->textDocument() : nullptr;
        if (!doc || position < 0)
            return {};
        const QTextBlock block = doc->findBlock(position);
        if (!block.isValid())
            return {};
        const QString text = block.text();
        const int col = position - block.position();
        if (col < 0 || col > text.size())
            return {};

        auto scan = [&](const QRegularExpression &re, const QString &kind, auto makeValue) -> QVariantMap {
            auto it = re.globalMatch(text);
            while (it.hasNext()) {
                const QRegularExpressionMatch m = it.next();
                if (col >= m.capturedStart() && col <= m.capturedEnd()) {
                    const QString raw = m.captured(0);
                    return {
                        {QStringLiteral("kind"), kind},
                        {QStringLiteral("text"), raw},
                        {QStringLiteral("value"), makeValue(raw)},
                        {QStringLiteral("start"), block.position() + int(m.capturedStart())},
                        {QStringLiteral("end"), block.position() + int(m.capturedEnd())},
                    };
                }
            }
            return {};
        };

        static const QRegularExpression urlRe(QStringLiteral("(?:https?://[^\\s<>\"'\\)\\]]+|\\bwww\\.[A-Za-z0-9-]+\\.[A-Za-z]{2,}(?:/[^\\s<>\"'\\)\\]]*)?)"), QRegularExpression::CaseInsensitiveOption);
        if (auto hit = scan(urlRe, QStringLiteral("url"), [](const QString &s) {
                QString clean = s;
                while (!clean.isEmpty() && QStringView(u".,;:!?").contains(clean.back()))
                    clean.chop(1);
                return clean.startsWith(QLatin1String("http"), Qt::CaseInsensitive) ? clean : (QStringLiteral("https://") + clean);
            }); !hit.isEmpty())
            return hit;

        static const QRegularExpression mailRe(QStringLiteral("\\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}\\b"));
        if (auto hit = scan(mailRe, QStringLiteral("email"), [](const QString &s) { return QStringLiteral("mailto:") + s; }); !hit.isEmpty())
            return hit;

        static const QRegularExpression phoneRe(QStringLiteral("(?:\\+?\\d{1,3}[\\s.-]?)?(?:\\(\\d{3}\\)|\\d{3})[\\s.-]\\d{3}[\\s.-]\\d{4}\\b"));
        if (auto hit = scan(phoneRe, QStringLiteral("phone"), [](const QString &s) {
                QString digits;
                for (const QChar c : s) {
                    if (c.isDigit() || (c == u'+' && digits.isEmpty()))
                        digits.append(c);
                }
                return QStringLiteral("tel:") + digits;
            }); !hit.isEmpty())
            return hit;

        static const QRegularExpression dateRe(QStringLiteral("\\b(?:\\d{4}-\\d{2}-\\d{2}|\\d{1,2}/\\d{1,2}/\\d{2,4}|(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)\\s+\\d{1,2}(?:,\\s*\\d{4})?)\\b"), QRegularExpression::CaseInsensitiveOption);
        if (auto hit = scan(dateRe, QStringLiteral("date"), [](const QString &s) { return s; }); !hit.isEmpty())
            return hit;

        return {};
    }

    // Batch substitutions for SubstitutionsPanel ("Replace All" / "Replace in Selection").
    static QString substituteString(const QString &input, bool quotes, bool dashes, bool textReplace,
                                    QChar openD = u'“', QChar closeD = u'”', QChar openS = u'‘', QChar closeS = u'’')
    {
        QString out = input;
        if (textReplace) {
            out.replace(QLatin1String("..."), QStringLiteral(u"…"));
            out.replace(QLatin1String("(c)"), QStringLiteral(u"©"), Qt::CaseInsensitive);
            out.replace(QLatin1String("(r)"), QStringLiteral(u"®"), Qt::CaseInsensitive);
            out.replace(QLatin1String("(tm)"), QStringLiteral(u"™"), Qt::CaseInsensitive);
            out.replace(QLatin1String("->"), QStringLiteral(u"→"));
            out.replace(QLatin1String("<-"), QStringLiteral(u"←"));
            out.replace(QLatin1String("!="), QStringLiteral(u"≠"));
            out.replace(QLatin1String("<="), QStringLiteral(u"≤"));
            out.replace(QLatin1String(">="), QStringLiteral(u"≥"));
            out.replace(QLatin1String("+-"), QStringLiteral(u"±"));
        }
        if (dashes)
            out.replace(QLatin1String("--"), QStringLiteral(u"—"));
        if (quotes) {
            QString curled;
            curled.reserve(out.size());
            for (int i = 0; i < out.size(); ++i) {
                const QChar c = out.at(i);
                if (c == u'"' || c == u'\'') {
                    const bool opens = i == 0 || out.at(i - 1).isSpace() || QStringView(u"([{<“‘«„‹‚—–-/").contains(out.at(i - 1));
                    curled.append(c == u'"' ? (opens ? openD : closeD) : (opens ? openS : closeS));
                } else {
                    curled.append(c);
                }
            }
            out = curled;
        }
        return out;
    }

    Q_INVOKABLE int applySubstitutions(QQuickItem *edit, QQuickTextDocument *document, bool selectionOnly, bool quotes, bool dashes, bool textReplace)
    {
        QTextDocument *text = document ? document->textDocument() : nullptr;
        if (!edit || !text || edit->property("readOnly").toBool() || !(quotes || dashes || textReplace))
            return 0;
        const int docEnd = qMax(0, text->characterCount() - 1);
        const int from = selectionOnly ? qBound(0, edit->property("selectionStart").toInt(), docEnd) : 0;
        int to = selectionOnly ? qBound(from, edit->property("selectionEnd").toInt(), docEnd) : docEnd;
        if (from >= to)
            return 0;
        int replaced = 0;
        QTextCursor cursor(text);
        cursor.beginEditBlock();
        for (QTextBlock block = text->findBlock(from); block.isValid() && block.position() < to; block = block.next()) {
            const int bStart = qMax(block.position(), from);
            const int bEnd = qMin(block.position() + block.length() - 1, to);
            if (bStart >= bEnd)
                continue;
            QTextCursor c(text);
            c.setPosition(bStart);
            c.setPosition(bEnd, QTextCursor::KeepAnchor);
            const QString was = c.selectedText();
            const QString now = substituteString(was, quotes, dashes, textReplace,
                                                 m_doubleQuoteStyle.front(), m_doubleQuoteStyle.back(),
                                                 m_singleQuoteStyle.front(), m_singleQuoteStyle.back());
            if (now != was) {
                c.insertText(now);
                to += now.size() - was.size();
                ++replaced;
            }
        }
        cursor.endEditBlock();
        return replaced;
    }

    // Paste and Match Style: the clipboard's words alone, looking as the
    // text they land in. When `smartCopyPaste` is on, ensures word boundaries
    // don't glue adjacent words together.
    Q_INVOKABLE void pastePlain(QQuickItem *edit, QQuickTextDocument *document, bool smartCopyPaste = false)
    {
        QTextDocument *text = document ? document->textDocument() : nullptr;
        const QClipboard *cb = QGuiApplication::clipboard();
        QString pasted = cb ? cb->text() : QString();
        if (!edit || !text || edit->property("readOnly").toBool() || pasted.isEmpty())
            return;
        const int docEnd = qMax(0, text->characterCount() - 1);
        const int from = qBound(0, edit->property("selectionStart").toInt(), docEnd);
        const int to = qBound(from, edit->property("selectionEnd").toInt(), docEnd);
        if (smartCopyPaste) {
            const QChar before = from > 0 ? text->characterAt(from - 1) : QChar();
            const QChar after = to < docEnd ? text->characterAt(to) : QChar();
            pasted = smartSpace(pasted, before, after);
        }
        // A cursor's format is that of the letter before it: for a
        // selection, its first.
        QTextCursor look(text);
        look.setPosition(from != to ? qMin(from + 1, docEnd) : from);
        const QTextCharFormat format = look.charFormat();
        QTextCursor cursor(text);
        cursor.setPosition(from);
        cursor.setPosition(to, QTextCursor::KeepAnchor);
        cursor.insertText(pasted, format);
        const int end = cursor.position();
        // The TextEdit's cursor is there already and has told no one:
        // a step back and forth says where it is.
        select(edit, qMax(0, end - 1), qMax(0, end - 1));
        select(edit, end, end);
    }

    Q_INVOKABLE bool canPastePlain() const
    {
        const QClipboard *cb = QGuiApplication::clipboard();
        return cb && !cb->text().isEmpty();
    }

private:
    static QString textOf(QQuickItem *edit, int from, int to)
    {
        QString text;
        QMetaObject::invokeMethod(edit, "getText", Q_RETURN_ARG(QString, text), Q_ARG(int, from), Q_ARG(int, to));
        return text;
    }
    static void select(QQuickItem *edit, int from, int to)
    {
        QMetaObject::invokeMethod(edit, "select", Q_ARG(int, from), Q_ARG(int, to));
    }

    bool m_typing = false;
    QString m_doubleQuoteStyle = QStringLiteral(u"“abc”");
    QString m_singleQuoteStyle = QStringLiteral(u"‘abc’");
};
