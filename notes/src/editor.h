#pragma once

#include <QColor>
#include <QHash>
#include <QImage>
#include <QObject>
#include <QPointer>
#include <QQuickTextDocument>
#include <QTextBlock>
#include <QTextBlockFormat>
#include <QTextCharFormat>
#include <QTextObjectInterface>
#include <QTimer>
#include <QSizeF>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

#include <functional>

class QTextDocument;
class QTextTable;
class QTextTableCell;
class QTextTableFormat;

// What a stretch of text was given by hand: its marks, and where it leads
// if it is a link.
struct Marks {
    bool bold = false, italic = false, underline = false, strike = false;
    QString link;
    QString highlight;
};

// The window's hands on a note's text: the QML TextEdit shows and edits
// the document, this keeps it a note. Every paragraph is of one kind (a
// title, a heading, a subheading, body text, monostyled, or an item of a
// bulleted, dashed, numbered or check list), may be quoted, and a list's
// item stands at a level; the kind decides the paragraph's type and inset,
// and whatever comes into the document any other way (typing after a
// heading, a paste) is dressed to match once the change is done. The marks
// before list items and the bar beside a quote are not in the document:
// `markers` says where each belongs and the window draws them. It turns
// the document into notes.mjs's paragraphs and back, copies and pastes
// them whole, and prints a note to a PDF. Sizes are in the window's
// pixels.
//
// Some of the text may be a link (colored and underlined; `linkAt`,
// `setLink`), and a picture stands in the text as one character: its file
// is kept in `attachments` under a name made from what is in it, and it is
// shown as wide as it is or as its paragraph's text, whichever is less.
// (A text object of our own kind, which this sizes and draws: Qt's own
// pictures can't be told how wide an inset paragraph is, nor be drawn at
// the screen's dots without their size written in the document.)
//
// A table is a table of the document's (a QTextTable as wide as the note,
// its columns alike), every cell one paragraph of body text; its lines and
// handles are not in the document: `tables` says where its cells are and
// the window draws them, as it does the marks. What is done to one (rows
// and columns added and taken away, Tab and Return among the cells) says
// where the selection goes after, as { start, end }: the TextEdit's own
// insertion point is the window's to move.
class Editor : public QObject, public QTextObjectInterface
{
    Q_OBJECT
    Q_INTERFACES(QTextObjectInterface)
    QML_ELEMENT
    Q_PROPERTY(QQuickTextDocument *document READ document WRITE setDocument NOTIFY documentChanged)
    // Where the TextEdit's cursor and selection are (bound from it).
    Q_PROPERTY(int cursorPosition READ cursorPosition WRITE setCursorPosition NOTIFY selectionChanged)
    Q_PROPERTY(int selectionStart READ selectionStart WRITE setSelectionStart NOTIFY selectionChanged)
    Q_PROPERTY(int selectionEnd READ selectionEnd WRITE setSelectionEnd NOTIFY selectionChanged)
    // The family monostyled text is set in.
    Q_PROPERTY(QString monoFamily READ monoFamily WRITE setMonoFamily NOTIFY monoFamilyChanged)
    // A link's color.
    Q_PROPERTY(QColor linkColor READ linkColor WRITE setLinkColor NOTIFY linkColorChanged)
    // Dark appearance (selects Dark vs Light tinted highlight colors).
    Q_PROPERTY(bool dark READ dark WRITE setDark NOTIFY darkChanged)
    // Default text size scale (from Notes Settings slider, 1.0 = default).
    Q_PROPERTY(qreal textScale READ textScale WRITE setTextScale NOTIFY textScaleChanged)
    // Automatically move checked checklist items to the bottom of their list.
    Q_PROPERTY(bool sortCheckedItems READ sortCheckedItems WRITE setSortCheckedItems NOTIFY sortCheckedItemsChanged)
    // The directory pictures are kept in.
    Q_PROPERTY(QString attachments READ attachments WRITE setAttachments NOTIFY attachmentsChanged)
    // At the cursor, or where the selection begins: the characters' marks,
    // the paragraph's kind (notes.mjs's names), whether it is quoted and,
    // a checklist's item, checked.
    Q_PROPERTY(bool bold READ bold NOTIFY formatChanged)
    Q_PROPERTY(bool italic READ italic NOTIFY formatChanged)
    Q_PROPERTY(bool underline READ underline NOTIFY formatChanged)
    Q_PROPERTY(bool strike READ strike NOTIFY formatChanged)
    Q_PROPERTY(QString highlight READ highlight NOTIFY formatChanged)
    Q_PROPERTY(QString kind READ kind NOTIFY formatChanged)
    Q_PROPERTY(bool quote READ quote NOTIFY formatChanged)
    Q_PROPERTY(bool checked READ checked NOTIFY formatChanged)
    // Where the link at the cursor leads ("" when it is in none).
    Q_PROPERTY(QString link READ link NOTIFY formatChanged)
    // What is drawn beside the text: for each list item and quoted
    // paragraph { kind, level, checked, number, quote, start, last, x }
    // (its first and last places in the document; where its text begins).
    Q_PROPERTY(QVariantList markers READ markers NOTIFY markersChanged)
    // The note's tables, in order: { start, end, rows, columns, cells },
    // `cells` the first and last place of each cell, row by row.
    Q_PROPERTY(QVariantList tables READ tables NOTIFY tablesChanged)
    // The cells the cursor or the selection is in: { table (which of
    // `tables`), row, column, rows, columns, range (more than one cell's
    // text) }; nothing outside a table.
    Q_PROPERTY(QVariantMap cells READ cells NOTIFY formatChanged)
    Q_PROPERTY(bool inTable READ inTable NOTIFY formatChanged)

public:
    explicit Editor(QObject *parent = nullptr);

    QQuickTextDocument *document() const { return m_document; }
    void setDocument(QQuickTextDocument *document);
    int cursorPosition() const { return m_cursor; }
    void setCursorPosition(int position);
    int selectionStart() const { return m_start; }
    void setSelectionStart(int position);
    int selectionEnd() const { return m_end; }
    void setSelectionEnd(int position);
    QString monoFamily() const { return m_mono; }
    void setMonoFamily(const QString &family);
    QColor linkColor() const { return m_linkColor; }
    void setLinkColor(const QColor &color);
    bool dark() const { return m_dark; }
    void setDark(bool dark);
    qreal textScale() const { return m_textScale; }
    void setTextScale(qreal scale);
    bool sortCheckedItems() const { return m_sortCheckedItems; }
    void setSortCheckedItems(bool on);
    QString attachments() const { return m_attachments; }
    void setAttachments(const QString &directory);

    // A picture's size in the text, and the picture drawn.
    QSizeF intrinsicSize(QTextDocument *document, int position, const QTextFormat &format) override;
    void drawObject(QPainter *painter, const QRectF &rect, QTextDocument *document, int position, const QTextFormat &format) override;

    bool bold() const;
    bool italic() const;
    bool underline() const;
    bool strike() const;
    QString highlight() const;
    QString kind() const;
    bool quote() const;
    bool checked() const;
    QString link() const;
    QVariantList markers() const { return m_markers; }
    QVariantList tables() const { return m_tables; }
    QVariantMap cells() const;
    bool inTable() const;

    // The note as notes.mjs's paragraphs, and from them (which empties the
    // undo history; `edited` is not told).
    Q_INVOKABLE QVariantList paragraphs() const;
    Q_INVOKABLE void setParagraphs(const QVariantList &paragraphs);

    Q_INVOKABLE void setBold(bool on);
    Q_INVOKABLE void setItalic(bool on);
    Q_INVOKABLE void setUnderline(bool on);
    Q_INVOKABLE void setStrike(bool on);
    Q_INVOKABLE void setHighlight(const QString &color);
    // The selection's paragraphs take a kind; a list's kind chosen where
    // every one has it already turns them back to body text.
    Q_INVOKABLE void setKind(const QString &kind);
    Q_INVOKABLE void setQuote(bool on);
    // The selection's checklist items; the one at a place (its mark was
    // clicked).
    Q_INVOKABLE void setChecked(bool on);
    Q_INVOKABLE void toggleChecked(int position);
    Q_INVOKABLE void moveCheckedToBottom();
    Q_INVOKABLE void setAllChecked(bool on);
    Q_INVOKABLE void deleteChecked();
    // List items a level in or out. False: none was selected.
    Q_INVOKABLE bool indent(int by);
    // Keys the TextEdit would get wrong for a note. False: nothing of the
    // kind to do, the key is the TextEdit's. Return ends a list in an
    // empty item, and after a heading comes body text; Backspace at an
    // item's start takes its mark away.
    Q_INVOKABLE bool returnKey();
    Q_INVOKABLE bool backspaceKey();
    // A key is about to put text in: what follows is typing (a web
    // address typed becomes a link; what is typed after a link's end is
    // not the link's), which what Undo brings back is not.
    Q_INVOKABLE void keyed() { m_keyed = true; }

    // A table of two rows and two columns where the cursor is (an empty
    // paragraph gives it its place). Nothing in a table: none goes in one.
    Q_INVOKABLE QVariantMap insertTable();
    // "tab", "backtab", "return" in a cell: the next cell, the one before,
    // the one below, their text selected. Tab after the last cell and
    // Return in the last row make a row; Return in a last row with
    // nothing in it takes the row away and leaves the table. Nothing
    // outside a table: the key is someone else's.
    Q_INVOKABLE QVariantMap tableKey(const QString &key);
    // A row over or under the selection's cells, a column before or after
    // them; their rows or columns taken away (all of them: the table).
    Q_INVOKABLE QVariantMap addRow(bool below);
    Q_INVOKABLE QVariantMap addColumn(bool after);
    Q_INVOKABLE QVariantMap deleteRows();
    Q_INVOKABLE QVariantMap deleteColumns();
    // The table the cursor is in as paragraphs: a row a paragraph, a tab
    // between its cells.
    Q_INVOKABLE QVariantMap tableToText();
    // A line's end that ends no paragraph (a cell's second line).
    Q_INVOKABLE void lineBreak();

    // The link a character is part of: { start, end, link, text }, or
    // nothing. `at` is the character's place, not a cursor's.
    Q_INVOKABLE QVariantMap linkAt(int at) const;
    // The text between two places leads to `link` (none: it is a link no
    // more) and, when `name` is given and isn't what stands there, reads
    // `name`. With nothing between them, the name (or the link itself) is
    // put there.
    Q_INVOKABLE void setLink(int start, int end, const QString &link, const QString &name);
    // Pictures put in where the cursor is, from files (paths or file:
    // addresses). How many of them were pictures.
    Q_INVOKABLE int insertPictures(const QStringList &files);
    // Inline Markup / Sketch drawing: renders freehand vector strokes at 2x
    // into .attachments/<sha1>.png and inserts it at the cursor inside an undo block.
    Q_INVOKABLE bool insertSketch(int width, int height, const QVariantList &strokes, const QColor &background = QColor());
    // The file of the picture a character is ("" when it is none); one
    // written out as a file elsewhere; words put on the clipboard.
    Q_INVOKABLE QString pictureAt(int at) const;
    Q_INVOKABLE bool savePicture(const QString &file, const QUrl &to) const;
    Q_INVOKABLE void copyText(const QString &text) const;
    Q_INVOKABLE void copyLink(const QString &url, const QString &label = QString()) const;

    // The clipboard: paragraphs whole between notes; a picture, or picture
    // files, from anywhere; text to and from anything else, what is a web
    // address in it made a link.
    Q_INVOKABLE void copy();
    Q_INVOKABLE void cut();
    Q_INVOKABLE void paste();
    Q_INVOKABLE void pastePlain();
    // Finding: where `what` next is after a place (or before it), going
    // round the note's ends, as { start, end }, or nothing; how many times
    // it is there; one of them replaced, and all (how many there were).
    // Capitals are not told from small letters.
    Q_INVOKABLE QVariantMap find(const QString &what, int from, bool backward) const;
    Q_INVOKABLE int count(const QString &what) const;
    Q_INVOKABLE void replace(int start, int end, const QString &with);
    Q_INVOKABLE int replaceAll(const QString &what, const QString &with);
    // The note on paper, as a PDF.
    // `size`: the paper's in points (wider than tall: on its side); none
    // is the region's, upright.
    // `options`: optional print accessory map ({ printHeaderFooter: bool, rewrapToFit: bool }).
    Q_INVOKABLE bool exportPdf(const QUrl &file, const QString &title, const QSizeF &size = QSizeF(), const QVariantMap &options = QVariantMap()) const;

Q_SIGNALS:
    void documentChanged();
    void selectionChanged();
    void monoFamilyChanged();
    void linkColorChanged();
    void darkChanged();
    void textScaleChanged();
    void sortCheckedItemsChanged();
    void attachmentsChanged();
    void formatChanged();
    void markersChanged();
    void tablesChanged();
    // The note was changed by hand (not by setParagraphs).
    void edited();

private Q_SLOTS:
    void selectionDrawn();

private:
    QTextDocument *text_() const;
    QTextCharFormat charFormat() const;
    QTextBlock block_() const;
    QTextCharFormat dress(int kind, const Marks &marks) const;
    QTextBlockFormat shape(int kind, int level, bool checked, bool quote) const;
    void changeChars(const std::function<void(Marks &)> &change);
    void changeBlocks(const std::function<void(int &kind, int &level, bool &checked, bool &quote)> &change);
    void sortCheckedAround(int position, bool force = false);
    void redress(const QTextBlock &block, int kind);
    bool tidy(const QTextBlock &block);
    void contentsChanged(int position, int removed, int added);
    void settle();
    void moved();
    void remark();
    QVariantList taken(int from, int to) const;
    QVariantList runsOf(const QTextBlock &block, int from, int to) const;
    QVariantMap cellOf(const QTextTableCell &cell, int from, int to) const;
    void runsIn(QTextCursor &cursor, int kind, const QVariantList &runs);
    QTextTable *tableAt(int position) const;
    // The selection's cells: none (`table` null) outside a table.
    struct Chosen {
        QTextTable *table = nullptr;
        int row = 0, column = 0, rows = 0, columns = 0;
        bool range = false;
    };
    Chosen chosen() const;
    QTextTableFormat tableShape(int columns) const;
    void dressCells(QTextTable *table, int row, int column, int rows, int columns);
    QVariantMap cellRange(QTextTable *table, int row, int column) const;
    int removeTable(QTextTable *table);
    void put(QTextCursor &cursor, const QVariantList &paragraphs);
    void putText(QTextCursor &cursor, const QString &text);
    void linkTyped(QTextCursor &cursor, int typedAt);
    QString fileOf(const QString &name) const;
    QString adopt(const QString &path);
    QString adopt(const QImage &image);
    QString keep(const QByteArray &bytes, const QString &suffix);
    QSize naturalOf(const QString &name);
    QImage master(const QString &name);
    QTextCharFormat picture(int kind, const QString &name) const;

    QPointer<QQuickTextDocument> m_document;
    QPointer<QTextDocument> m_connected;
    QString m_mono = QStringLiteral("monospace");
    QColor m_linkColor = QColor(0xff, 0xd6, 0x0a);
    bool m_dark = true;
    qreal m_textScale = 1.0;
    bool m_sortCheckedItems = false;
    QString m_attachments;
    // A picture as large as it is ever shown; how large its file says it
    // is; the one last drawn, at the size it was drawn.
    QHash<QString, QImage> m_masters;
    QHash<QString, QSize> m_natural;
    QHash<QString, QImage> m_drawn;
    int m_cursor = 0;
    int m_start = 0;
    int m_end = 0;
    // What will be typed at the cursor when a mark was chosen with nothing
    // selected: the next characters put there take it.
    QTextCharFormat m_pending;
    int m_pendingAt = -1;
    QTextCharFormat m_typed;
    int m_typedAt = -1;
    // The stretch of the document a change touched, for settle(), and how
    // much it added.
    int m_touchedFrom = -1;
    int m_touchedTo = -1;
    int m_added = 0;
    bool m_settling = false;
    // The TextEdit the document is of, and whether it had a selection when
    // it last drew one (kit/tableredraw.h).
    QPointer<QObject> m_textEdit;
    bool m_selected = false;
    bool m_keyed = false;
    bool m_loading = false;
    QVariantList m_markers;
    QVariantList m_tables;
    QTimer m_changed;
    QTimer m_told;
};
