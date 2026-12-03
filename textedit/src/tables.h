#pragma once

#include <QColor>
#include <QList>
#include <QRectF>
#include <QTextFormat>
#include <QTextTableCellFormat>
#include <QTextTableFormat>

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
QTextCharFormat dressed(QTextCharFormat base, qreal border, const QColor &borderColor, const QColor &fill, int upright, qreal width);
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
    int table = 0, row = 0, column = 0, rows = 1, columns = 1, first = 0, last = 0;
};

// Where every cell is, once the document is laid out; and each cell's
// text moved to where its upright alignment puts it (Qt Quick draws a
// cell's text at the cell's top whatever its format says, so the lines
// are moved here, after every layout: nothing in the document changes).
// `moved`: some text was moved, and is to be drawn again.
QList<Box> lay(QTextDocument *document, bool *moved);
}
