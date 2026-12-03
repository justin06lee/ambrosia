#pragma once

#include <QColor>
#include <QList>
#include <QRectF>
#include <QTextFormat>
#include <QTextTableCellFormat>
#include <QTextTableFormat>
#include <QVariantList>

#include <array>

class QTextBlock;
class QTextDocument;
class QTextTable;

// Tables in a rich document, as a Mac's TextEdit has them (editor.h says
// how one stands in the text). A table is the document's own (a
// QTextTable); what Qt would draw of it is switched off, and what a Mac
// shows that Qt has no word for is kept in each cell's format as
// properties of ours.
namespace Tables
{
enum Property {
    // A cell's: its border's width in points and color, its fill (none:
    // not there), how its text stands upright (Upright), and its text's
    // width in points (0: its share of what the others leave).
    Border = QTextFormat::UserProperty + 0x20,
    BorderColor,
    Fill,
    Valign,
    Width,
    // A block's: an empty paragraph beside a table that is Qt's and not
    // the text's (Qt keeps one before a table that begins the text and one
    // after every table; a text may begin or end with its table).
    Helper,
    // A cell's again: its four sides where they aren't alike (lines under
    // a heading row only, a rule above and below), as text: top, left,
    // bottom and right, each "width #rrggbb", with | between. Border is
    // then the widest of them, and what the padding goes by.
    Edges,
};
enum Upright { Top, Middle, Bottom, Baseline };

// Cocoa's padding left and right of a cell's text (\clpadl100), and the
// room the table keeps around itself: half the hairline its cells have
// when they are new, so that the outer lines are whole.
const qreal pad = 5;
const qreal edge = 0.5;

QString uprightName(int upright);
int uprightOf(const QString &name);

// A cell's looks put on a format: Qt's padding makes room for half its
// border all round (the other half is the cell's beside it), and Cocoa's
// padding. (A cell's format is also its first paragraph's character
// format, the one an empty paragraph types in: Qt keeps the two as one.
// So a cell is never given a format made from nothing, and its first
// paragraph never a character format that isn't made from the cell's.)
QTextCharFormat dressed(QTextCharFormat base, qreal border, const QColor &borderColor, const QColor &fill, int upright, qreal width,
                        const QString &edges = QString());
// A cell's four sides between the model's shape ([{ w, color }] for top,
// left, bottom, right) and the Edges property's; nothing for anything
// that isn't four sides, or four alike.
QString edgesText(const QVariantList &edges);
QVariantList edgesList(const QString &text);
struct Edge {
    qreal w = 0;
    QColor color;
};
// The four as a format has them: its Edges, or its border all round.
std::array<Edge, 4> edgesOf(const QTextCharFormat &format);
// A new cell's, as the Table panel makes one: a hairline of 75% gray,
// upright in the middle, no fill.
QTextCharFormat fresh(const QTextCharFormat &base);

// The table a place is in a cell of; none outside.
QTextTable *at(const QTextDocument *document, int position);
QList<QTextTable *> all(const QTextDocument *document);
// How wide the text can be: the page or the window.
qreal room(const QTextDocument *document);
// A table's shape from its cells: a column whose cells say a width has
// it, the others share what is left alike (as percentages: right for the
// width the text has now).
void shape(QTextTable *table, qreal room);
bool isHelper(const QTextBlock &block);

// A cell as the window draws it: its box (from the middle of one line to
// the middle of the next, in the document's coordinates) and its looks.
struct Box {
    QRectF rect;
    qreal border = 0;
    QColor borderColor, fill;
    bool edged = false; // its sides aren't alike: edges says each
    std::array<Edge, 4> edges;
    // Side i's line: half of it either side of the box's edge, its ends
    // square (as the border all round is drawn).
    QRectF line(int i) const
    {
        const qreal w = edges[i].w;
        const QRectF out = rect.adjusted(-w / 2, -w / 2, w / 2, w / 2);
        return i == 0 ? QRectF(out.x(), out.y(), out.width(), w) : i == 1 ? QRectF(out.x(), out.y(), w, out.height())
             : i == 2 ? QRectF(out.x(), out.bottom() - w, out.width(), w) : QRectF(out.right() - w, out.y(), w, out.height());
    }
    int table = 0, row = 0, column = 0, rows = 1, columns = 1, first = 0, last = 0;
};

// Where every cell is, once the document is laid out; and each cell's
// text moved to where its upright alignment puts it (Qt Quick draws a
// cell's text at the cell's top whatever its format says, so the lines
// are moved here, after every layout: nothing in the document changes).
// `moved`: some text was moved, and is to be drawn again.
QList<Box> lay(QTextDocument *document, bool *moved);
}
