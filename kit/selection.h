#pragma once

#include <QAbstractTextDocumentLayout>
#include <QObject>
#include <QPointer>
#include <QQuickTextDocument>
#include <QRectF>
#include <QTextBlock>
#include <QTextCursor>
#include <QTextDocument>
#include <QTextLayout>
#include <QTextTable>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// A selection's shape as a Mac draws it, for an app of ours that edits a
// text in a Qt Quick TextEdit (TextEdit, Notes). Measured from AppKit's
// text view (macOS 27): on the line a selection begins in it starts at the
// first selected letter and on the line it ends in it stops at the last;
// every line it runs past the end of is filled to the text's right edge,
// and every line it came into from the one before from the text's left
// edge, whatever the paragraph's alignment or indent; the room between
// two paragraphs is filled too. Qt Quick colors only behind the letters.
//
// So the app draws these rectangles under its TextEdit, in the color it
// gives the TextEdit for its own selection, which has to be opaque: the
// TextEdit's coloring then lies over part of this one and the two show as
// one shape. A header alone: an app lists it among its QML module's
// sources.
//
// In the document's own coordinates (the TextEdit's, less its padding).
// Only the lines between `viewTop` and `viewBottom` are looked at. Lines
// in a table are left to Qt, unless `cells` says a cell is a text of its
// own, as in a Mac's TextEdit: its lines are then filled to the edges of
// the cell's text.
class SelectionShape : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQuickTextDocument *document MEMBER m_document NOTIFY changed)
    Q_PROPERTY(int start MEMBER m_start NOTIFY changed)
    Q_PROPERTY(int end MEMBER m_end NOTIFY changed)
    Q_PROPERTY(qreal viewTop MEMBER m_top NOTIFY changed)
    Q_PROPERTY(qreal viewBottom MEMBER m_bottom NOTIFY changed)
    // Counted up by the app whenever the text is laid out anew.
    Q_PROPERTY(int laid MEMBER m_laid NOTIFY changed)
    Q_PROPERTY(bool cells MEMBER m_cells NOTIFY changed)
    Q_PROPERTY(QVariantList rects READ rects NOTIFY changed)

public:
    using QObject::QObject;

    QVariantList rects() const
    {
        QVariantList out;
        const QTextDocument *document = m_document ? m_document->textDocument() : nullptr;
        const QAbstractTextDocumentLayout *layout = document ? document->documentLayout() : nullptr;
        if (!document || !layout)
            return out;
        const int maxPos = qMax(0, document->characterCount() - 1);
        const int start = qBound(0, m_start, maxPos);
        const int end = qBound(0, m_end, maxPos);
        if (start >= end)
            return out;
        const qreal across = document->textWidth() > 0 ? document->textWidth() : layout->documentSize().width();
        const qreal outerLeft = document->documentMargin(), outerRight = across - document->documentMargin();
        // Cells selected together (a selection from one cell into
        // another is those cells and the ones between, whole: Qt's own
        // start and end only reach the second one's first place): every
        // line of each, from edge to edge of its text.
        if (m_cells) {
            QTextCursor chosen(m_document->textDocument());
            chosen.setPosition(start);
            chosen.setPosition(end, QTextCursor::KeepAnchor);
            if (chosen.hasComplexSelection()) {
                int row = 0, rows = 0, column = 0, columns = 0;
                chosen.selectedTableCells(&row, &rows, &column, &columns);
                const QTextTable *table = chosen.currentTable();
                QList<int> seen;
                for (int r = row; table && r < row + rows; ++r) {
                    for (int c = column; c < column + columns; ++c) {
                        const QTextTableCell cell = table->cellAt(r, c);
                        if (!cell.isValid() || seen.contains(cell.firstPosition()))
                            continue;
                        seen.append(cell.firstPosition());
                        QRectF whole;
                        for (QTextBlock block = document->findBlock(cell.firstPosition()); block.isValid() && block.position() <= cell.lastPosition(); block = block.next()) {
                            const QTextLayout *lines = block.layout();
                            if (!lines || lines->lineCount() == 0)
                                continue;
                            const QRectF bounds = layout->blockBoundingRect(block);
                            const QTextLine opening = lines->lineAt(0), closing = lines->lineAt(lines->lineCount() - 1);
                            const QRectF rect(bounds.left(), bounds.top() + opening.y(), opening.x() + opening.width(), closing.y() + closing.height() - opening.y());
                            whole = whole.isValid() ? whole.united(rect) : rect;
                        }
                        if (whole.isValid() && whole.bottom() >= m_top && whole.top() <= m_bottom)
                            out << whole;
                    }
                }
                return out;
            }
        }
        // The rectangle being built, whether its last line was selected
        // past its end, and how far below it the next line may begin and
        // still be joined to it.
        QRectF last;
        bool open = false;
        qreal reach = 0;
        int inCell = -1;
        const auto flush = [&] {
            if (last.isValid())
                out << last;
            last = QRectF();
            open = false;
        };
        for (QTextBlock block = document->findBlock(start); block.isValid() && block.position() < end; block = block.next()) {
            const QRectF bounds = layout->blockBoundingRect(block);
            if (bounds.bottom() < m_top) {
                flush();
                continue;
            }
            if (bounds.top() > m_bottom)
                break;
            const QTextLayout *lines = block.layout();
            const QTextTable *table = QTextCursor(block).currentTable();
            if (!lines || lines->lineCount() == 0 || (table && !m_cells)) {
                flush();
                continue;
            }
            // (A block's own place is its cell's inside a table: the
            // document's layout knows where that is.)
            const QPointF origin = bounds.topLeft();
            // In a cell: the edges are its text's, and nothing joins it
            // to the cell before.
            const int cell = table ? table->cellAt(block.position()).firstPosition() : -1;
            if (cell != inCell)
                flush();
            inCell = cell;
            const qreal left = table ? bounds.left() : outerLeft;
            const qreal right = table ? bounds.left() + lines->lineAt(0).x() + lines->lineAt(0).width() : outerRight;
            const QTextBlockFormat format = block.blockFormat();
            const int first = block.position(), mark = first + block.length() - 1;
            for (int i = 0; i < lines->lineCount(); ++i) {
                const QTextLine line = lines->lineAt(i);
                const bool closing = i == lines->lineCount() - 1;
                // The line's characters, and for a paragraph's last line
                // the mark that ends it.
                const int from = first + line.textStart(), to = closing ? mark : from + line.textLength();
                if (start >= (closing ? to + 1 : to) || end <= from) {
                    if (end <= from)
                        break;
                    continue;
                }
                const bool before = start < from, after = end > to;
                const qreal x0 = before ? left : origin.x() + line.cursorToX(start - first);
                const qreal x1 = after ? right : origin.x() + line.cursorToX(qMin(end, to) - first);
                const qreal y = origin.y() + line.y();
                QRectF rect(qMin(x0, x1), y, qAbs(x1 - x0), line.height());
                // What lies between this line and the one before, when
                // the selection ran on from there: the room between two
                // lines or two paragraphs, not the gap between two pages.
                if (open && last.isValid()) {
                    const qreal gap = y - last.bottom();
                    if (gap > 0 && gap <= (i == 0 ? reach + format.topMargin() : last.height()) + 0.5)
                        last.setBottom(y);
                }
                if (last.isValid() && qAbs(last.left() - rect.left()) < 0.01 && qAbs(last.right() - rect.right()) < 0.01
                        && qAbs(last.bottom() - rect.top()) < 0.5) {
                    last.setBottom(rect.bottom());
                } else {
                    flush();
                    last = rect;
                }
                open = after;
                reach = format.bottomMargin();
            }
        }
        flush();
        return out;
    }

Q_SIGNALS:
    void changed();

private:
    QPointer<QQuickTextDocument> m_document;
    int m_start = 0;
    int m_end = 0;
    qreal m_top = 0;
    qreal m_bottom = 0;
    int m_laid = 0;
    bool m_cells = false;
};
