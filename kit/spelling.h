#pragma once

#include <QHash>
#include <QList>
#include <QObject>
#include <QPointer>
#include <QQuickTextDocument>
#include <QString>
#include <QTextDocument>
#include <QTimer>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

#include <memory>

namespace Sonnet
{
class Speller;
}

// Spelling as it is typed, for a text an app of ours edits (TextEdit,
// Notes): which words no dictionary has, and where each lies, for the
// window to draw a Mac's red dots under (`marks`: { x, y, width } in the
// document's own measure, y the line's baseline). Nothing is written into
// the document or its layout: Qt Quick draws a highlighter's underline
// only where a run of text has no underline property of its own, which a
// rich text's runs all have. The words are Sonnet's to judge (KDE's
// library over hunspell's dictionaries); only words in Latin letters are
// asked about, so a text in another script isn't red from end to end.
// A word still being typed isn't marked until the insertion point leaves
// it, as on a Mac. An app that uses this lists the header and spelling.cpp
// among its QML module's sources and links KF6::SonnetCore.
class Spelling : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQuickTextDocument *document READ document WRITE setDocument NOTIFY documentChanged)
    Q_PROPERTY(bool active READ active WRITE setActive NOTIFY activeChanged)
    Q_PROPERTY(int cursorPosition READ cursorPosition WRITE setCursorPosition NOTIFY cursorPositionChanged)
    // The part of the document in view, top and bottom: marks are made
    // for it and a little beyond. Both 0: for all of it.
    Q_PROPERTY(qreal viewTop READ viewTop WRITE setViewTop NOTIFY viewChanged)
    Q_PROPERTY(qreal viewBottom READ viewBottom WRITE setViewBottom NOTIFY viewChanged)
    // The width the text is laid out in: as it changes the lines move, and
    // the marks are placed again. (The layout's own word that something
    // needs drawing comes with every frame: listening to it and answering
    // with new marks never ends.)
    Q_PROPERTY(qreal across READ across WRITE setAcross NOTIFY acrossChanged)
    Q_PROPERTY(QVariantList marks READ marks NOTIFY marksChanged)
    // Whether there is a dictionary to go by.
    Q_PROPERTY(bool found READ found CONSTANT)
    // Active dictionary language code ("" = Automatic by Language).
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY languageChanged)

public:
    explicit Spelling(QObject *parent = nullptr);
    ~Spelling() override;

    QQuickTextDocument *document() const { return m_given; }
    void setDocument(QQuickTextDocument *document);
    bool active() const { return m_active; }
    void setActive(bool active);
    int cursorPosition() const { return m_cursor; }
    void setCursorPosition(int position);
    qreal viewTop() const { return m_top; }
    void setViewTop(qreal top);
    qreal viewBottom() const { return m_bottom; }
    void setViewBottom(qreal bottom);
    qreal across() const { return m_across; }
    void setAcross(qreal across);
    QVariantList marks() const { return m_marks; }
    bool found() const;
    QString language() const { return m_language; }
    void setLanguage(const QString &code);

    // Installed dictionaries as [{ code, name }], starting with Automatic by Language.
    Q_INVOKABLE QVariantList availableLanguages() const;
    // Dictionary suggestions for any typed word (used by SpellingPanel's Guess button).
    Q_INVOKABLE QStringList suggest(const QString &word);

    // The word at a place in the text: { word, start, length, wrong,
    // guesses } (`word` empty where there is none).
    Q_INVOKABLE QVariantMap wordAt(int position);
    // Check Document Now: the first wrong word that starts at or after a
    // place, going round to the top: { start, length }, or nothing.
    // Whether or not words are marked as typed.
    Q_INVOKABLE QVariantMap next(int from);
    // Correct Spelling Automatically: if the word ending at `position` is a
    // high-confidence misspelling (Damerau-Levenshtein distance <= 1 for short
    // words, <= 2 for longer words, skipping ALL-CAPS), returns { start,
    // length, word, replacement }; empty map otherwise.
    Q_INVOKABLE QVariantMap autoCorrect(int position);
    // Puts another word in its place (one step for Undo).
    Q_INVOKABLE void replace(int start, int length, const QString &with);
    // Ignore Spelling (until the app quits) and Learn Spelling (kept).
    Q_INVOKABLE void ignore(const QString &word);
    Q_INVOKABLE void learn(const QString &word);

Q_SIGNALS:
    void documentChanged();
    void activeChanged();
    void cursorPositionChanged();
    void viewChanged();
    void acrossChanged();
    void marksChanged();
    void languageChanged();

private:
    struct Range {
        int start;
        int length;
    };
    struct Spot {
        qreal x;
        qreal y;
        qreal width;
    };
    void changed(int position, int removed, int added);
    void scan();
    void place();
    void show();
    bool wrong(const QString &word);

    QPointer<QQuickTextDocument> m_given;
    QPointer<QTextDocument> m_document;
    std::unique_ptr<Sonnet::Speller> m_speller;
    QString m_language;
    QHash<QString, bool> m_known;
    QList<Range> m_wrong;
    QList<Spot> m_spots;
    QVariantList m_marks;
    QTimer m_scan;
    QTimer m_place;
    bool m_active = true;
    int m_cursor = 0;
    // Where the insertion point is in the word being typed (-1: in none):
    // set by a change to the text, followed while it stays in that word.
    int m_typing = -1;
    bool sameWord(int one, int other) const;
    qreal m_top = 0;
    qreal m_bottom = 0;
    qreal m_across = 0;
};
