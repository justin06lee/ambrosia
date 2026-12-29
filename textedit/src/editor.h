#pragma once

#include <QColor>
#include <QHash>
#include <QImage>
#include <QObject>
#include <QPointer>
#include <QQuickTextDocument>
#include <QSizeF>
#include <QTextBlockFormat>
#include <QTextCharFormat>
#include <QTextObjectInterface>
#include <QTimer>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

#include <functional>

class QTextDocument;
class QTextTable;

// A window's hands on its text: the QML TextEdit shows and edits the
// document, this reads and changes what QML can't reach. It says what the
// format is where the cursor stands (for the format bar and the ruler),
// changes the selection's characters and paragraphs, turns the document
// into rtf.mjs's model and back, finds and replaces, and prints to a PDF.
// Sizes are in points, which here are the window's pixels (main.cpp).
//
// A rich document may hold files beside its text (a picture, or any
// other: an .rtfd, as a Mac's TextEdit keeps them). One stands in the text
// as a single character, a text object of our own kind that the Editor
// sizes, the window draws over its place and the Editor itself draws on
// paper: a picture as large as its file says (a point to a pixel unless
// the file says how many to the inch; a PDF as its first page), cut off
// where the paragraph's text ends, as a Mac shows one; any other file as
// its kind's icon, 32 across. Their bytes are kept by the program for as
// long as it runs (attachments.cpp's store), under what they are made of,
// so that one copied goes into another window, and Undo brings one back.
//
// A rich document may hold tables, as a Mac's does (Format ▸ Table…): a
// table of the document's own (a QTextTable), of which Qt draws nothing.
// Each cell's border, fill, upright alignment and width are in its format
// (tables.h); `tableCells` says where the cells are and the window draws
// their fills and borders, as the Editor does on paper. Measured from
// AppKit's text view: a cell's text stands 5 points from its border left
// and right and right against it above and below; columns that say no
// width share the text's width alike; borders of cells side by side are
// one line.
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
    Q_PROPERTY(bool modified READ modified WRITE setModified NOTIFY modifiedChanged)
    // The window is dark: the document's colors show with their lightness
    // turned over, hue kept, as a Mac's TextEdit shows them in Dark (black
    // text white, a pale highlight a deep one under it). The document here
    // holds the colors as shown; the model, and so the file, the true ones.
    Q_PROPERTY(bool dark READ dark WRITE setDark NOTIFY darkChanged)
    // Format ▸ Prevent Editing: nothing here changes the document while it
    // is on (the TextEdit itself takes no typing then; this is for what
    // goes round it: the menus, the panels, the keys).
    Q_PROPERTY(bool readOnly MEMBER m_readOnly NOTIFY readOnlyChanged)
    Q_PROPERTY(bool empty READ empty NOTIFY formatChanged)
    // The characters' format at the cursor, or where the selection begins.
    Q_PROPERTY(bool bold READ bold NOTIFY formatChanged)
    Q_PROPERTY(bool italic READ italic NOTIFY formatChanged)
    Q_PROPERTY(bool underline READ underline NOTIFY formatChanged)
    Q_PROPERTY(bool strike READ strike NOTIFY formatChanged)
    Q_PROPERTY(QString family READ family NOTIFY formatChanged)
    Q_PROPERTY(int weight READ weight NOTIFY formatChanged)
    Q_PROPERTY(qreal size READ size NOTIFY formatChanged)
    // Not valid: the text's own color, no highlight.
    Q_PROPERTY(QColor color READ color NOTIFY formatChanged)
    Q_PROPERTY(QColor highlight READ highlight NOTIFY formatChanged)
    // A highlighter's (Format ▸ Font ▸ Highlight), by its color scheme:
    // "default" (the accent color's), "purple", "pink", "orange", "mint",
    // "blue"; nothing: none. Its words show in the scheme's ink; the
    // fills under them are the window's to draw, where marks() says.
    Q_PROPERTY(QString mark READ mark NOTIFY formatChanged)
    Q_PROPERTY(QColor accent READ accent WRITE setAccent NOTIFY formatChanged)
    // The paragraph's: "left", "center", "right" or "justify"; the list's
    // marker (rtf.mjs's names) or nothing; line height, 1 being single;
    // indents from the text's left and right edges, the first line's from
    // the left indent; tab stops from the left edge.
    Q_PROPERTY(QString alignment READ alignment NOTIFY formatChanged)
    Q_PROPERTY(QString listMarker READ listMarker NOTIFY formatChanged)
    Q_PROPERTY(qreal spacing READ spacing NOTIFY formatChanged)
    Q_PROPERTY(qreal leftIndent READ leftIndent NOTIFY formatChanged)
    Q_PROPERTY(qreal firstIndent READ firstIndent NOTIFY formatChanged)
    Q_PROPERTY(qreal rightIndent READ rightIndent NOTIFY formatChanged)
    Q_PROPERTY(QVariantList tabs READ tabs NOTIFY formatChanged)
    // The paragraph's writing direction, and the selection's: "rtl",
    // "ltr" or nothing (the text's own).
    Q_PROPERTY(QString direction READ direction NOTIFY formatChanged)
    Q_PROPERTY(QString textDirection READ textDirection NOTIFY formatChanged)
    // How many pages the text fills while it is wrapped to a page
    // (setPaging); 1 otherwise.
    Q_PROPERTY(int pages READ pages NOTIFY pagesChanged)
    // The text holds a file: the document is to be saved as an .rtfd.
    Q_PROPERTY(bool attachments READ attachments NOTIFY formatChanged)
    // The clipboard holds what paste() takes: files, a picture by itself,
    // or what copy() put there.
    Q_PROPERTY(bool pasteable READ pasteable NOTIFY pasteableChanged)
    // Every cell of every table, where it is in the document: { x, y,
    // width, height (its box, from the middle of one line to the middle
    // of the next), border, borderColor, edged and lines (a cell whose
    // sides aren't alike: each drawn side's { side (0 top, 1 left, 2
    // bottom, 3 right), w, color }), fill (none: undefined), table
    // (where the table begins), row, column, rows, columns, first, last
    // (its text's places) }.
    Q_PROPERTY(QVariantList tableCells READ tableCells NOTIFY tablesChanged)
    // Large plain-text windowing (>= 256 KiB or >= 4,000 lines): keeps only
    // the visible viewport window inside QTextDocument so opening, scrolling,
    // typing, find, save, undo, and word count stay fast on 20+ MB files.
    Q_PROPERTY(bool largeMode READ largeMode NOTIFY largeModeChanged)
    Q_PROPERTY(qreal windowY READ windowY NOTIFY largeLayoutChanged)
    Q_PROPERTY(qreal largeContentHeight READ largeContentHeight NOTIFY largeLayoutChanged)
    Q_PROPERTY(bool largeCanUndo READ largeCanUndo NOTIFY largeUndoChanged)
    Q_PROPERTY(bool largeCanRedo READ largeCanRedo NOTIFY largeUndoChanged)
    // The table the selection is in, for the Table panel; nothing outside
    // one: { rows, columns, merge and split (whether the cells can be),
    // across ("left"…), upright ("top", "middle", "bottom", "baseline"),
    // border, borderColor, fill ("" for none), start }.
    Q_PROPERTY(QVariantMap table READ table NOTIFY formatChanged)

public:
    explicit Editor(QObject *parent = nullptr);

    // Wrap to Page: the text laid out in pages `height` tall, `top` and
    // `bottom` of each kept clear (the paper's margins, and the gap the
    // window shows between two pages); 0 for one endless page, as a
    // window wraps it. The TextEdit goes on showing the document as one
    // tall item: the lines are simply placed page by page. The margins
    // are the root frame's, which Qt keeps as an edit: so that Undo can't
    // take them back they are set with Undo off, and its history goes.
    Q_INVOKABLE void setPaging(qreal height, qreal top, qreal bottom);
    int pages() const;

    QQuickTextDocument *document() const { return m_document; }
    void setDocument(QQuickTextDocument *document);
    int cursorPosition() const { return m_cursor; }
    void setCursorPosition(int position);
    int selectionStart() const { return m_start; }
    void setSelectionStart(int position);
    int selectionEnd() const { return m_end; }
    void setSelectionEnd(int position);
    bool modified() const;
    void setModified(bool modified);
    bool empty() const;
    bool dark() const { return m_dark; }
    void setDark(bool dark);

    bool bold() const;
    bool italic() const;
    bool underline() const;
    bool strike() const;
    QString family() const;
    int weight() const;
    qreal size() const;
    QColor color() const;
    QColor highlight() const;
    QString mark() const;
    QColor accent() const;
    void setAccent(const QColor &accent);
    QString alignment() const;
    QString listMarker() const;
    qreal spacing() const;
    qreal leftIndent() const;
    qreal firstIndent() const;
    qreal rightIndent() const;
    QVariantList tabs() const;

    // The whole document as rtf.mjs's model, and from one (which empties
    // the undo history and leaves it unmodified). `package`: the folder
    // the model's attachments are read from (one whose file isn't there
    // is left out, as a Mac shows nothing for it). An attachment's run
    // also says what it is kept under while the program runs (`kept`):
    // a model handed to another window (File ▸ Duplicate) needs no folder.
    Q_INVOKABLE QVariantMap model() const;
    Q_INVOKABLE void setModel(const QVariantMap &model, const QUrl &package = QUrl());
    // The document as a folder (.rtfd): `rtf` as its TXT.rtf, and each
    // file the text holds under the name model() gave it. Made whole
    // beside where it goes and then put in its place; what went wrong, or
    // nothing.
    Q_INVOKABLE QString writePackage(const QUrl &to, const QString &rtf) const;
    // The document as a Word document: what docx.mjs wrote ({ parts,
    // media }), zipped with the pictures it names; what went wrong, or
    // nothing.
    Q_INVOKABLE QString writeDocx(const QUrl &to, const QVariantMap &written) const;
    bool attachments() const;
    bool pasteable() const;
    // Files (paths or file: addresses) put in where the cursor is, in
    // place of the selection. How many of them could be.
    Q_INVOKABLE int attach(const QStringList &files);
    // The attachments between two places, and where each is in the
    // document: [{ at, id, x, y, width, height, whole, gap }]. The window
    // draws them there itself (image://attachment/ID), `whole` wide and
    // cut off at `width`. `gap` (with `lineY`, `lineHeight`): the room
    // left of one that begins a line not set at the left, which the
    // text's own drawing wrongly colors when it is selected.
    Q_INVOKABLE QVariantList attachmentsIn(int start, int end) const;
    // The attachment at a place opened by whatever the system has for
    // its kind (a copy of it: the document may be nowhere yet).
    Q_INVOKABLE bool openAttachment(int at) const;
    // Links. A stretch of text may lead to an address (RTF's HYPERLINK
    // field): it shows in a Mac's link color, underlined, whatever its
    // characters' own color and underline, which are kept and saved; what
    // is typed at either end of it is not part of it. linkAt: the link
    // the character at a place belongs to, { link, start, end }, or
    // nothing. linkHere: what Edit ▸ Link… is about, the selection (and
    // the first address in it) or, with none, the link the cursor is
    // inside ({ link: "" } and an empty stretch where there is none).
    // setLink: a stretch made a link, or with no address no link; an
    // empty stretch gets the address as its text.
    Q_INVOKABLE QVariantMap linkAt(int position) const;
    Q_INVOKABLE QVariantMap linkHere() const;
    Q_INVOKABLE void setLink(int start, int end, const QString &link);
    // The clipboard, where attachments are part of it; false when there
    // was nothing of the kind and it is the TextEdit's to do. A copy
    // keeps its attachments only into this program's own windows; one
    // picture copied by itself is a picture to any other.
    Q_INVOKABLE bool copy() const;
    Q_INVOKABLE bool paste();

    // Tables (tables.cpp). Those that move the cursor say where to: {
    // start, end }, or nothing when there was nothing to do.
    QVariantList tableCells() const { return m_tableCells; }
    QVariantMap table() const;
    Q_INVOKABLE QVariantMap insertTable();
    Q_INVOKABLE QVariantMap setTableSize(int rows, int columns);
    Q_INVOKABLE QVariantMap mergeCells();
    Q_INVOKABLE QVariantMap splitCells();
    Q_INVOKABLE void setCellAlignment(const QString &across);
    Q_INVOKABLE void setCellUpright(const QString &upright);
    Q_INVOKABLE void setCellBorder(qreal width);
    Q_INVOKABLE void setCellBorderColor(const QString &name);
    Q_INVOKABLE void setCellFill(const QString &name);
    Q_INVOKABLE QVariantMap tableKey(const QString &key);
    Q_INVOKABLE void setColumnWidth(int tableAt, int column, qreal width, bool more = false);

    // An attachment's size in the text, and the attachment drawn.
    QSizeF intrinsicSize(QTextDocument *document, int position, const QTextFormat &format) override;
    void drawObject(QPainter *painter, const QRectF &rect, QTextDocument *document, int position, const QTextFormat &format) override;
    // The text alone, and a plain document from text.
    Q_INVOKABLE QString text() const;
    Q_INVOKABLE void setText(const QString &text);
    // Large plain-text windowing controls.
    bool largeMode() const { return m_largeMode; }
    qreal windowY() const { return m_windowY; }
    qreal largeContentHeight() const { return m_largeContentHeight; }
    bool largeCanUndo() const { return m_largeMode && m_largeUndoIndex > 0; }
    bool largeCanRedo() const { return m_largeMode && m_largeUndoIndex < m_largeUndo.size(); }
    Q_INVOKABLE int toGlobal(int localPos) const { return m_largeMode ? int(m_before.size()) + localPos : localPos; }
    Q_INVOKABLE void syncViewport(qreal viewTop, qreal viewHeight, qreal textWidth);
    Q_INVOKABLE void setLargeMetrics(qreal actualWindowHeight, qreal textWidth);
    Q_INVOKABLE QVariantMap revealRange(int globalStart, int globalEnd);
    Q_INVOKABLE QVariantMap undoLarge();
    Q_INVOKABLE QVariantMap redoLarge();
    // A new rich document's paragraph: Cocoa's twelve tab stops, 28 apart.
    Q_INVOKABLE void startRich();

    Q_INVOKABLE void setBold(bool on);
    Q_INVOKABLE void setItalic(bool on);
    Q_INVOKABLE void setUnderline(bool on);
    Q_INVOKABLE void setStrike(bool on);
    Q_INVOKABLE void setFamily(const QString &family);
    Q_INVOKABLE void setStyle(int weight, bool italic);
    Q_INVOKABLE void setSize(qreal size);
    // Each run a point (or `by`) larger than it is.
    Q_INVOKABLE void bigger(qreal by);
    // By name ("#rrggbb"), the true color; nothing for the text's own
    // color, no highlight. storedName: a shown color's true one.
    Q_INVOKABLE QString storedName(const QColor &shown) const;
    Q_INVOKABLE void setColor(const QString &name);
    Q_INVOKABLE void setHighlight(const QString &name);
    Q_INVOKABLE void setAlignment(const QString &alignment);
    Q_INVOKABLE void setSpacing(qreal spacing);
    Q_INVOKABLE void setList(const QString &marker);
    Q_INVOKABLE void setMark(const QString &scheme);
    Q_INVOKABLE QVariantList marks(qreal top, qreal bottom) const;
    // Format ▸ Text ▸ Spacing…: { multiple, least, most, leading, before,
    // after }, a line's height so many times its own and at least and at
    // most so many points (alike: exactly), the room between lines and
    // before and after the paragraph.
    Q_INVOKABLE QVariantMap lineOptions() const;
    Q_INVOKABLE void setLineOptions(const QVariantMap &options);
    // Format ▸ List…: { marker, prefix, suffix, start, prepend, level }.
    Q_INVOKABLE QVariantMap listOptions() const;
    Q_INVOKABLE void setListOptions(const QVariantMap &options);
    Q_INVOKABLE void setIndents(qreal left, qreal first, qreal right);
    Q_INVOKABLE void setTabs(const QVariantList &tabs);
    // What the Format menu's Font and Text rows do beyond these, as
    // AppKit's text view does them (editor.cpp says how each is kept):
    // Baseline (script: 1 superscript, -1 subscript, 0 neither and no
    // raising), Kern ("default", "none",
    // "tighten", "loosen"), Ligatures ("default", "none", "all"), Copy
    // Style and Paste Style (the characters' whole format, kept while
    // the program runs), Copy Ruler and Paste Ruler (the paragraph's
    // alignment, indents, tab stops, line height, direction), Writing
    // Direction (the paragraph's, and the selection's: marks put round
    // it; where the selection then is).
    Q_INVOKABLE void script(int by);
    Q_INVOKABLE void kern(const QString &how);
    Q_INVOKABLE void ligatures(const QString &how);
    Q_INVOKABLE void copyStyle();
    Q_INVOKABLE void pasteStyle();
    Q_INVOKABLE void copyRuler();
    Q_INVOKABLE void pasteRuler();
    // Format ▸ Font ▸ Styles…: a style is a run of the model's without
    // its words, in the file's colors. The document's, each once in the
    // order they come; the one where the selection begins; one put on
    // the selection (`whole`: in place of what is there, else over it;
    // a style that names no font leaves each character its own; with a
    // ruler, that on its paragraphs in the same step for Undo); the
    // next stretch in one after `from` ({ start, end }, none: {}); a
    // color as this window shows it. A ruler is a paragraph's alignment,
    // indents, tab stops and line settings in a shape that can be kept
    // ({ props, tabs, said }; no `tabs`: they are left as they are).
    Q_INVOKABLE QVariantList styles() const;
    Q_INVOKABLE QVariantMap styleHere() const;
    Q_INVOKABLE void applyStyle(const QVariantMap &style, bool whole, const QVariantMap &ruler = QVariantMap());
    Q_INVOKABLE QVariantMap nextInStyle(const QVariantMap &style, int from) const;
    Q_INVOKABLE QVariantMap nextInStyleMatching(const QVariantMap &style, int from, const QVariantMap &options) const;
    Q_INVOKABLE QVariantMap parseRulerMarker(const QString &raw, bool isMetric, qreal maxPoints) const;
    Q_INVOKABLE QString shownName(const QString &stored);
    Q_INVOKABLE QVariantMap rulerHere() const;
    Q_INVOKABLE void applyRuler(const QVariantMap &ruler);
    QString direction() const;
    Q_INVOKABLE void setDirection(const QString &direction);
    QString textDirection() const;
    Q_INVOKABLE QVariantMap setTextDirection(const QString &direction);
    // Edit ▸ Insert: "line" (a line's end inside the paragraph),
    // "paragraph", or "page" (a paragraph that begins a new page: a page
    // break, where the text is wrapped to pages and on paper).
    Q_INVOKABLE void insertBreak(const QString &kind);
    // Edit ▸ Find ▸ Select Line…: the paragraphs "12", "3-5", "+2" or
    // "-2" name, with what ends them: { start, end }, or nothing.
    Q_INVOKABLE QVariantMap lineRange(const QString &said) const;
    // Return in an empty list item ends the list; Tab and Shift-Tab in an
    // item move it a level in or out. False when there was nothing of the
    // kind to do and the key is the TextEdit's.
    Q_INVOKABLE bool returnInList();
    Q_INVOKABLE bool indentList(int by);

    // Where `what` next is from a place, going round the end: { start,
    // end }, or nothing. How many there are. Replacing one, or all.
    Q_INVOKABLE QVariantMap find(const QString &what, int from, bool backward) const;
    Q_INVOKABLE int count(const QString &what) const;
    Q_INVOKABLE QVariantMap stats(int start = -1, int end = -1) const;
    Q_INVOKABLE void replace(int start, int end, const QString &with);
    Q_INVOKABLE int replaceAll(const QString &what, const QString &with);
    // The document on paper, as a PDF.
    // `paper`: its size in points (wider than tall: on its side); none is
    // the region's, upright.
    Q_INVOKABLE bool exportPdf(const QUrl &file, const QString &title, const QSizeF &paper = QSizeF(), int scale = 100) const;

Q_SIGNALS:
    void documentChanged();
    void selectionChanged();
    void modifiedChanged();
    void darkChanged();
    void readOnlyChanged();
    void formatChanged();
    void pagesChanged();
    void pasteableChanged();
    void tablesChanged();
    void largeModeChanged();
    void largeLayoutChanged();
    void largeUndoChanged();

private Q_SLOTS:
    void selectionDrawn();

private:
    struct Chosen {
        QTextTable *table = nullptr;
        int row = 0, column = 0, rows = 0, columns = 0;
        bool range = false;
    };
    Chosen chosen() const;
    void changeCells(const std::function<void(QTextCharFormat &)> &change);
    void layTables();
    bool tidyTables(const std::function<void()> &before);
    void numberLists(const std::function<void()> &before);

    QTextDocument *text_() const;
    QTextCharFormat charFormat() const;
    QTextBlockFormat blockFormat() const;
    void changeChars(const std::function<void(QTextCharFormat &)> &change);
    void changeBlocks(const std::function<void(QTextBlockFormat &)> &change);
    void contentsChanged(int position, int removed, int added);
    void settle();
    void moved();
    void leaveLink();
    void page();
    // Each attachment's name in the folder, by what it is made of: the
    // name it came with, or that and a number when another has it.
    QHash<QString, QString> names() const;
    void put(const QStringList &ids, const QStringList &names);
    QVariantMap styleOf(const QTextCharFormat &format) const;
    QColor shown(const QColor &stored);
    QColor stored(const QColor &shown) const;
    QTextCharFormat dressed(QTextCharFormat format);
    void recolor(bool dark);
    void truly(QTextDocument *copy) const;

    // Large plain-text windowing helpers.
    struct SegmentStats {
        int chars = 0;
        int words = 0;
        int newlines = 0;
        int visualRows = 0;
        bool startsWord = false;
        bool endsWord = false;
    };
    struct LargeEdit {
        int pos = 0;
        QString removed;
        QString inserted;
    };
    static SegmentStats scanSegment(QStringView text, int cols, bool skipLeadingLine, bool skipTrailingEmpty = false);
    void exitLargeMode();
    void loadLargeWindow(const QString &full, int targetChar, int ensureEndChar = -1);
    void updateLargeLayout();
    int largeCols() const;
    QVariantMap applyLargeUndoRedo(bool isUndo);
    QVariantMap findInLarge(const QString &what, int from, bool backward) const;
    int countInLarge(const QString &what) const;
    QVariantMap statsInLarge(int start, int end) const;

    QPointer<QQuickTextDocument> m_document;
    QPointer<QTextDocument> m_connected;
    int m_cursor = 0;
    int m_start = 0;
    int m_end = 0;
    // What will be typed at the cursor when a format was chosen with
    // nothing selected: the next characters put there take it.
    QTextCharFormat m_pending;
    int m_pendingAt = -1;
    // The link the cursor stands beside when that is why (leaveLink).
    QString m_pendingLink;
    QString m_typedLink;
    // What settle() has to see to once the TextEdit's own change is done:
    // text typed at m_typedAt that takes m_typed, and the stretch of the
    // document that changed.
    QTextCharFormat m_typed;
    int m_typedAt = -1;
    int m_touchedFrom = -1;
    int m_touchedTo = -1;
    // The stretch where text was put in (not only its looks changed).
    int m_grownFrom = -1;
    int m_grownTo = -1;
    bool m_settling = false;
    bool m_loading = false;
    bool m_dark = false;
    bool m_readOnly = false;
    qreal m_pageHeight = 0;
    qreal m_pageTop = 0;
    qreal m_pageBottom = 0;
    bool m_paging = false;
    // Sizes on paper are in the screen's dots (exportPdf): how many of
    // them a point is there.
    qreal m_scale = 1;
    bool m_paper = false;
    // In Dark: each shown color's true one, where it came from a file or a
    // well, so that writing gives back exactly what was read.
    QHash<QRgb, QRgb> m_trueColors;
    QTimer m_changed;
    QVariantList m_tableCells;
    bool m_laying = false;
    // The document has a list written with the marker of the item it is
    // under first (numberLists looks only then).
    bool m_prepends = false;
    // The TextEdit the document is of, and whether it had a selection when
    // it last drew one (kit/tableredraw.h).
    QPointer<QObject> m_textEdit;
    bool m_selected = false;

    // Large plain-text windowing state (3-part gap buffer: m_before + active QTextDocument + m_after).
    bool m_largeMode = false;
    bool m_largeModified = false;
    QString m_before;
    QString m_windowShadow;
    QString m_after;
    SegmentStats m_beforeStats;
    SegmentStats m_afterStats;
    QList<LargeEdit> m_largeUndo;
    int m_largeUndoIndex = 0;
    int m_largeCleanIndex = 0;
    qreal m_lineHeight = 16.0;
    qreal m_avgCharWidth = 7.5;
    qreal m_largeTextWidth = 600.0;
    qreal m_windowY = 0.0;
    qreal m_windowActualHeight = 0.0;
    qreal m_largeContentHeight = 0.0;
};
