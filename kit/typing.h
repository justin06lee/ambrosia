#pragma once

#include <QClipboard>
#include <QCoreApplication>
#include <QGuiApplication>
#include <QKeyEvent>
#include <QList>
#include <QObject>
#include <QQuickItem>
#include <QQuickTextDocument>
#include <QString>
#include <QTextBlock>
#include <QTextCursor>
#include <QTextDocument>
#include <QTextFragment>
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

public:
    using QObject::QObject;

    // A key about to go into `edit` (call from Keys.onPressed with the
    // event's text): true when something else was typed in its place.
    // Quotes: " and ' open after nothing, a space or an opening bracket
    // and close anywhere else (so ' in a word is an apostrophe). Dashes:
    // a second hyphen makes the two a long dash.
    Q_INVOKABLE bool typed(QQuickItem *edit, const QString &text, bool quotes, bool dashes)
    {
        if (!edit || m_typing || text.size() != 1)
            return false;
        const QChar key = text.at(0);
        const int from = edit->property("selectionStart").toInt();
        const int to = edit->property("selectionEnd").toInt();
        QString put;
        if (quotes && (key == u'"' || key == u'\'')) {
            const QString before = from > 0 ? textOf(edit, from - 1, from) : QString();
            const bool opens = before.isEmpty() || before.at(0).isSpace() || QStringView(u"([{<“‘—–-/").contains(before.at(0));
            put = key == u'"' ? (opens ? QStringLiteral(u"“") : QStringLiteral(u"”")) : (opens ? QStringLiteral(u"‘") : QStringLiteral(u"’"));
        } else if (dashes && key == u'-' && from == to && from > 0 && textOf(edit, from - 1, from) == QStringLiteral(u"-")) {
            select(edit, from - 1, from);
            put = QStringLiteral(u"—");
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

    // "upper", "lower" or "capitalize" over the selection, or the word the
    // insertion point is in when nothing is selected. Each run of letters
    // keeps its look; one step for Undo.
    Q_INVOKABLE void transform(QQuickItem *edit, QQuickTextDocument *document, const QString &how)
    {
        QTextDocument *text = document ? document->textDocument() : nullptr;
        if (!edit || !text)
            return;
        const int cursorWas = edit->property("cursorPosition").toInt();
        int from = edit->property("selectionStart").toInt();
        int to = edit->property("selectionEnd").toInt();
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

    // Paste and Match Style: the clipboard's words alone, looking as the
    // text they land in.
    Q_INVOKABLE void pastePlain(QQuickItem *edit, QQuickTextDocument *document)
    {
        QTextDocument *text = document ? document->textDocument() : nullptr;
        const QString pasted = QGuiApplication::clipboard()->text();
        if (!edit || !text || pasted.isEmpty())
            return;
        const int from = edit->property("selectionStart").toInt();
        const int to = edit->property("selectionEnd").toInt();
        // A cursor's format is that of the letter before it: for a
        // selection, its first.
        QTextCursor look(text);
        look.setPosition(from != to ? from + 1 : from);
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

    Q_INVOKABLE bool canPastePlain() const { return !QGuiApplication::clipboard()->text().isEmpty(); }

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
};
