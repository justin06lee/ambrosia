#include "tables.h"
#include "editor.h"
#include "../../kit/tableredraw.h"

#include <QAbstractTextDocumentLayout>
#include <QFontMetricsF>
#include <QTextBlock>
#include <QTextCursor>
#include <QTextDocument>
#include <QTextDocumentFragment>
#include <QTextFrame>
#include <QTextLayout>
#include <QTextTable>

#include <cmath>

namespace Tables
{
QString uprightName(int upright)
{
    switch (upright) {
    case Middle: return QStringLiteral("middle");
    case Bottom: return QStringLiteral("bottom");
    case Baseline: return QStringLiteral("baseline");
    default: return QStringLiteral("top");
    }
}

int uprightOf(const QString &name)
{
    if (name == QLatin1String("middle"))
        return Middle;
    if (name == QLatin1String("bottom"))
        return Bottom;
    return name == QLatin1String("baseline") ? Baseline : Top;
}

QString edgesText(const QVariantList &edges)
{
    if (edges.size() != 4)
        return {};
    QStringList sides;
    bool alike = true;
    for (const QVariant &edge : edges) {
        const QVariantMap one = edge.toMap();
        const qreal rawW = one.value(QStringLiteral("w")).toDouble();
        const qreal w = std::isfinite(rawW) ? qBound(0.0, rawW, 100.0) : 0.0;
        const QColor color(one.value(QStringLiteral("color")).toString());
        sides << QString::number(w) + QLatin1Char(' ') + (w > 0 && color.isValid() ? color.name() : QStringLiteral("#000000"));
        alike = alike && sides.last() == sides.first();
    }
    return alike ? QString() : sides.join(QLatin1Char('|'));
}

QVariantList edgesList(const QString &text)
{
    const QStringList sides = text.split(QLatin1Char('|'));
    if (sides.size() != 4)
        return {};
    QVariantList edges;
    for (const QString &side : sides) {
        const qreal raw = side.section(QLatin1Char(' '), 0, 0).toDouble();
        const qreal w = std::isfinite(raw) ? qBound(0.0, raw, 100.0) : 0.0;
        edges << QVariantMap{{QStringLiteral("w"), w}, {QStringLiteral("color"), side.section(QLatin1Char(' '), 1, 1)}};
    }
    return edges;
}

std::array<Edge, 4> edgesOf(const QTextCharFormat &format)
{
    std::array<Edge, 4> out;
    const QVariantList edges = edgesList(format.stringProperty(Edges));
    for (int i = 0; i < 4; ++i) {
        if (edges.isEmpty()) {
            out[i] = {format.doubleProperty(Border), format.colorProperty(BorderColor)};
        } else {
            const QVariantMap one = edges.at(i).toMap();
            out[i] = {one.value(QStringLiteral("w")).toDouble(), QColor(one.value(QStringLiteral("color")).toString())};
        }
    }
    return out;
}

QTextCharFormat dressed(QTextCharFormat base, qreal border, const QColor &borderColor, const QColor &fill, int upright, qreal width, const QString &edges)
{
    // (Sides that aren't alike: the widest is the border the padding and
    // the widths go by.)
    const QVariantList sides = edgesList(edges);
    if (sides.isEmpty()) {
        base.clearProperty(Edges);
    } else {
        base.setProperty(Edges, edges);
        border = 0;
        for (const QVariant &side : sides)
            border = qMax(border, side.toMap().value(QStringLiteral("w")).toDouble());
    }
    border = std::isfinite(border) ? qBound(0.0, border, 100.0) : 0.0;
    base.setProperty(QTextFormat::TableCellTopPadding, border / 2);
    base.setProperty(QTextFormat::TableCellBottomPadding, border / 2);
    base.setProperty(QTextFormat::TableCellLeftPadding, border / 2 + pad);
    base.setProperty(QTextFormat::TableCellRightPadding, border / 2 + pad);
    base.setProperty(Border, border);
    base.setProperty(BorderColor, borderColor.isValid() ? borderColor : QColor(Qt::black));
    if (fill.isValid())
        base.setProperty(Fill, fill);
    else
        base.clearProperty(Fill);
    base.setProperty(Valign, upright);
    base.setProperty(Width, std::isfinite(width) ? qBound(0.0, width, 10000.0) : 0.0);
    return base;
}

QTextCharFormat fresh(const QTextCharFormat &base)
{
    return dressed(base, 1, QColor(191, 191, 191), QColor(), Middle, 0);
}

QTextTable *at(const QTextDocument *document, int position)
{
    if (!document || position < 0 || position >= document->characterCount())
        return nullptr;
    for (QTextFrame *frame = document->frameAt(position); frame; frame = frame->parentFrame()) {
        if (auto *table = qobject_cast<QTextTable *>(frame))
            return position >= table->firstPosition() && position <= table->lastPosition() ? table : nullptr;
    }
    return nullptr;
}

QList<QTextTable *> all(const QTextDocument *document)
{
    QList<QTextTable *> tables;
    if (!document || !document->rootFrame())
        return tables;
    const QList<QTextFrame *> frames = document->rootFrame()->childFrames();
    for (QTextFrame *frame : frames) {
        if (auto *table = qobject_cast<QTextTable *>(frame))
            tables.append(table);
    }
    return tables;
}

qreal room(const QTextDocument *document)
{
    qreal width = document->textWidth();
    if (width <= 0)
        width = document->pageSize().width();
    if (width <= 0)
        width = 576;
    return qMax(50.0, width - 2 * document->documentMargin());
}

void shape(QTextTable *table, qreal room)
{
    if (!table)
        return;
    const int columns = table->columns(), rows = table->rows();
    if (columns < 1 || rows < 1)
        return;
    // A column's whole width, where its cells say how wide their text is.
    QList<qreal> fixed(columns, 0.0);
    for (int c = 0; c < columns; ++c) {
        for (int r = 0; r < rows; ++r) {
            const QTextTableCell cell = table->cellAt(r, c);
            if (!cell.isValid() || cell.column() != c || cell.columnSpan() != 1)
                continue;
            const QTextCharFormat format = cell.format();
            if (format.doubleProperty(Width) > 0)
                fixed[c] = qMax(fixed[c], format.doubleProperty(Width) + 2 * pad + format.doubleProperty(Border));
        }
    }
    qreal taken = 0;
    int free = 0;
    for (const qreal width : std::as_const(fixed)) {
        taken += width;
        free += width > 0 ? 0 : 1;
    }
    QTextTableFormat format = table->format();
    format.setCellPadding(0);
    format.setCellSpacing(0);
    format.setBorder(0);
    format.setLeftMargin(edge);
    format.setRightMargin(edge);
    format.setTopMargin(edge);
    if (!format.hasProperty(QTextFormat::FrameBottomMargin))
        format.setBottomMargin(0);
    QList<QTextLength> lengths;
    const qreal inside = qMax(1.0, room - 2 * edge);
    if (free == 0) {
        format.setWidth(QTextLength(QTextLength::FixedLength, taken + 2 * edge));
        for (const qreal width : std::as_const(fixed))
            lengths << QTextLength(QTextLength::FixedLength, width);
    } else {
        format.setWidth(QTextLength(QTextLength::PercentageLength, 100));
        const qreal each = qMax(10.0, (inside - taken) / free) / inside * 100;
        for (const qreal width : std::as_const(fixed)) {
            if (width > 0)
                lengths << QTextLength(QTextLength::FixedLength, width);
            else
                lengths << QTextLength(QTextLength::PercentageLength, taken > 0 ? each : 100.0 / columns);
        }
    }
    format.setColumnWidthConstraints(lengths);
    if (format != table->format())
        table->setFormat(format);
}

bool isHelper(const QTextBlock &block)
{
    return block.isValid() && block.length() <= 1 && block.blockFormat().boolProperty(Helper);
}

QList<Box> lay(QTextDocument *document, bool *moved)
{
    QList<Box> boxes;
    if (!document)
        return boxes;
    QAbstractTextDocumentLayout *layout = document->documentLayout();
    if (!layout)
        return boxes;
    const qreal pageHeight = document->pageSize().height();
    const auto pageOf = [pageHeight](qreal y) { return pageHeight > 0 && pageHeight < 1e7 ? int(y / pageHeight) : 0; };
    const QList<QTextTable *> tables = all(document);
    for (QTextTable *table : tables) {
        const int rows = table->rows(), columns = table->columns();
        if (rows < 1 || columns < 1)
            continue;
        const QRectF whole = layout->frameBoundingRect(table);
        const QTextTableFormat format = table->format();
        // (Qt says a table is where its first cell's text is, and as
        // large as all of it.)
        const QTextCharFormat opening = table->cellAt(0, 0).format();
        const qreal outerLeft = whole.left() - opening.doubleProperty(QTextFormat::TableCellLeftPadding) - format.leftMargin();
        const qreal outerTop = whole.top() - opening.doubleProperty(QTextFormat::TableCellTopPadding) - format.topMargin();
        const qreal gridLeft = outerLeft + format.leftMargin(), gridRight = outerLeft + whole.width() - format.rightMargin();
        const qreal gridBottom = outerTop + whole.height() - format.bottomMargin();
        struct Cell {
            QTextTableCell cell;
            QTextBlock first, last;
            // Its first line's top as it stands, its height with its
            // padding, and the padding over it.
            qreal top = 0, height = 0, over = 0;
        };
        QList<Cell> cells;
        QList<qreal> lefts(columns + 1, -1.0), tops(rows + 1, -1.0), heights(rows, -1.0);
        QList<int> anchors(rows, -1);
        lefts[0] = gridLeft;
        lefts[columns] = gridRight;
        tops[rows] = gridBottom;
        for (int r = 0; r < rows; ++r) {
            for (int c = 0; c < columns; ++c) {
                const QTextTableCell cell = table->cellAt(r, c);
                if (!cell.isValid() || cell.row() != r || cell.column() != c)
                    continue;
                const QTextCharFormat own = cell.format();
                const qreal padTop = own.doubleProperty(QTextFormat::TableCellTopPadding), padBottom = own.doubleProperty(QTextFormat::TableCellBottomPadding);
                Cell one{cell, document->findBlock(cell.firstPosition()), document->findBlock(cell.lastPosition())};
                const QRectF begins = layout->blockBoundingRect(one.first), ends = layout->blockBoundingRect(one.last);
                one.top = begins.top();
                one.over = padTop;
                one.height = ends.bottom() - begins.top() + one.last.blockFormat().bottomMargin() + padTop + padBottom;
                if (c > 0 && lefts.at(c) < 0)
                    lefts[c] = begins.left() - own.doubleProperty(QTextFormat::TableCellLeftPadding);
                // The row's tallest cell of one row's height is where Qt
                // put it, always (it is never moved here): the row's top
                // is read from it.
                if (cell.rowSpan() == 1 && one.height > heights.at(r)) {
                    heights[r] = one.height;
                    anchors[r] = cells.size();
                }
                cells.append(one);
            }
        }
        for (int r = 0; r < rows; ++r) {
            if (anchors.at(r) >= 0) {
                tops[r] = cells.at(anchors.at(r)).top - cells.at(anchors.at(r)).over;
                continue;
            }
            // A row no cell of its own height is in: by a cell that
            // begins in it (those aren't moved either).
            for (const Cell &one : std::as_const(cells)) {
                if (one.cell.row() == r)
                    tops[r] = tops.at(r) < 0 ? one.top - one.over : qMin(tops.at(r), one.top - one.over);
            }
        }
        // (The table ends where its last row does: Qt's own figure for
        // the whole of it is a point more.)
        if (heights.at(rows - 1) >= 0 && tops.at(rows - 1) >= 0)
            tops[rows] = tops.at(rows - 1) + heights.at(rows - 1);
        for (int r = rows - 1; r >= 0; --r) {
            if (tops.at(r) < 0)
                tops[r] = tops.at(r + 1);
        }
        // (A column no cell begins in lies evenly between its neighbors.)
        for (int c = 1; c < columns; ++c) {
            if (lefts.at(c) >= 0)
                continue;
            int next = c + 1;
            while (next < columns && lefts.at(next) < 0)
                ++next;
            lefts[c] = lefts.at(c - 1) + (lefts.at(next) - lefts.at(c - 1)) / (next - c + 1);
        }
        // Where a row ends: where the next begins, unless that one went
        // to the next page.
        const auto bottomOf = [&](int r) {
            const qreal next = tops.at(r + 1);
            if (r + 1 < rows && heights.at(r) >= 0 && pageOf(next) != pageOf(tops.at(r)))
                return tops.at(r) + heights.at(r);
            return next;
        };
        for (int at = 0; at < cells.size(); ++at) {
            const Cell &one = cells.at(at);
            const QTextCharFormat own = one.cell.format();
            const int r = one.cell.row(), c = one.cell.column();
            const qreal top = tops.at(r), bottom = bottomOf(qMin(rows - 1, r + one.cell.rowSpan() - 1));
            Box box;
            box.rect = QRectF(lefts.at(c), top, lefts.at(qMin(columns, c + one.cell.columnSpan())) - lefts.at(c), bottom - top);
            box.border = own.doubleProperty(Border);
            box.borderColor = own.colorProperty(BorderColor);
            box.edged = own.hasProperty(Edges);
            box.edges = edgesOf(own);
            box.fill = own.hasProperty(Fill) ? own.colorProperty(Fill) : QColor();
            box.table = table->firstPosition();
            box.row = r;
            box.column = c;
            box.rows = one.cell.rowSpan();
            box.columns = one.cell.columnSpan();
            box.first = one.cell.firstPosition();
            box.last = one.cell.lastPosition();
            boxes.append(box);
            // Its text where its alignment puts it. (Not a cell of
            // several rows, nor one that runs over a page's end.)
            qreal offset = 0;
            const int upright = own.intProperty(Valign);
            if (one.cell.rowSpan() == 1 && at != anchors.at(r) && pageOf(top) == pageOf(bottom - 0.01) && (upright == Middle || upright == Bottom)) {
                const qreal spare = bottom - top - one.height;
                offset = spare < 0.01 ? 0 : upright == Middle ? spare / 2 : spare;
            }
            if (one.cell.rowSpan() != 1 || at == anchors.at(r))
                continue;
            const qreal by = top + one.over + offset - one.top;
            if (qAbs(by) < 0.01)
                continue;
            for (QTextBlock block = one.first; block.isValid(); block = block.next()) {
                if (block.layout())
                    block.layout()->setPosition(block.layout()->position() + QPointF(0, by));
                if (block == one.last)
                    break;
            }
            if (moved)
                *moved = true;
        }
        // An empty paragraph right under a table: Qt gives it no line
        // and puts it at the table's corner. The table keeps the line's
        // room under itself (Editor::tidyTables); the paragraph goes
        // there.
        const QTextBlock under = document->findBlock(table->lastPosition() + 1);
        if (under.isValid() && under.length() <= 1 && !isHelper(under) && under.layout()) {
            const QPointF place(outerLeft, outerTop + whole.height() - format.bottomMargin());
            if ((under.layout()->position() - place).manhattanLength() > 0.01) {
                under.layout()->setPosition(place);
                if (moved)
                    *moved = true;
            }
        }
    }
    return boxes;
}
}

using namespace Tables;

void Editor::layTables()
{
    QTextDocument *document = text_();
    if (!document || m_laying || m_loading)
        return;
    m_laying = true;
    bool moved = false;
    QVariantList cells;
    const QList<Box> boxes = lay(document, &moved);
    for (const Box &box : boxes) {
        // (Its sides' lines, where they aren't alike: the window draws
        // those, each where it is, and no border all round.)
        QVariantList lines;
        for (int i = 0; box.edged && i < 4; ++i) {
            if (box.edges[i].w > 0)
                lines << QVariantMap{{QStringLiteral("side"), i}, {QStringLiteral("w"), box.edges[i].w}, {QStringLiteral("color"), box.edges[i].color}};
        }
        cells << QVariantMap{
            {QStringLiteral("edged"), box.edged}, {QStringLiteral("lines"), lines},
            {QStringLiteral("x"), box.rect.x()}, {QStringLiteral("y"), box.rect.y()},
            {QStringLiteral("width"), box.rect.width()}, {QStringLiteral("height"), box.rect.height()},
            {QStringLiteral("border"), box.border}, {QStringLiteral("borderColor"), box.borderColor},
            {QStringLiteral("fill"), box.fill.isValid() ? QVariant(box.fill) : QVariant()},
            {QStringLiteral("table"), box.table}, {QStringLiteral("row"), box.row}, {QStringLiteral("column"), box.column},
            {QStringLiteral("rows"), box.rows}, {QStringLiteral("columns"), box.columns},
            {QStringLiteral("first"), box.first}, {QStringLiteral("last"), box.last},
        };
    }
    // (What was moved is drawn again: kit/tableredraw.h.)
    if (moved)
        kitRedrawTables(document);
    m_laying = false;
    // (Text that was moved is somewhere else for whoever draws by it: the
    // selection's shape, the dots under a word.)
    if (cells != m_tableCells || moved) {
        m_tableCells = cells;
        // (Said a moment later: this is often in the middle of a layout.)
        QMetaObject::invokeMethod(this, &Editor::tablesChanged, Qt::QueuedConnection);
    }
}

// What Qt's layout does with an empty paragraph beside a table, put right
// where the paragraph is the text's own (not a Helper): one before a
// table would get no line at all, unless its format has a background
// (Qt's own exception, and ours has none to show); one after a table gets
// none either, so the table keeps the line's room under itself, where
// lay() then puts the paragraph. `before` is called ahead of the first
// change; whether there was any.
bool Editor::tidyTables(const std::function<void()> &before)
{
    QTextDocument *document = text_();
    if (!document)
        return false;
    bool any = false;
    const auto change = [&] {
        if (!any)
            before();
        any = true;
    };
    const QList<QTextTable *> tables = all(document);
    for (QTextTable *table : tables) {
        // A table from elsewhere (pasted from a web page): its cells get
        // a new table's looks, and what Qt would draw of it goes.
        bool foreign = false;
        for (int r = 0; r < table->rows(); ++r) {
            for (int c = 0; c < table->columns(); ++c) {
                QTextTableCell cell = table->cellAt(r, c);
                if (!cell.isValid() || cell.row() != r || cell.column() != c || cell.format().hasProperty(Border))
                    continue;
                change();
                cell.setFormat(fresh(cell.format()));
                foreign = true;
            }
        }
        if (foreign)
            shape(table, room(document));
        const QTextBlock over = document->findBlock(table->firstPosition() - 1);
        if (over.isValid()) {
            QTextBlockFormat format = over.blockFormat();
            const bool empty = over.length() <= 1, helper = format.boolProperty(Helper), marked = format.hasProperty(QTextFormat::BackgroundBrush);
            const bool mark = empty && !helper;
            if (mark != marked || (helper && !empty)) {
                change();
                if (mark)
                    format.setProperty(QTextFormat::BackgroundBrush, QBrush(Qt::NoBrush));
                else
                    format.clearProperty(QTextFormat::BackgroundBrush);
                if (!empty)
                    format.clearProperty(Helper);
                QTextCursor(over).setBlockFormat(format);
            }
        }
        const QTextBlock under = document->findBlock(table->lastPosition() + 1);
        qreal below = 0;
        if (under.isValid()) {
            const bool empty = under.length() <= 1;
            if (!empty && under.blockFormat().boolProperty(Helper)) {
                change();
                QTextBlockFormat format = under.blockFormat();
                format.clearProperty(Helper);
                QTextCursor(under).setBlockFormat(format);
            }
            if (empty && !under.blockFormat().boolProperty(Helper)) {
                qreal line = under.layout() && under.layout()->lineCount() > 0 ? under.layout()->boundingRect().height() : 0;
                if (line <= 0) {
                    QFont font = under.charFormat().font();
                    if (under.charFormat().fontPointSize() <= 0)
                        font = document->defaultFont();
                    line = QFontMetricsF(font).lineSpacing();
                }
                below = line;
            }
        }
        QTextTableFormat format = table->format();
        if (qAbs(format.bottomMargin() - below) > 0.01) {
            change();
            format.setBottomMargin(below);
            table->setFormat(format);
        }
    }
    return any;
}

// The cells the selection is in. (Among cells a selection is a rectangle
// of them, from the cell it began in to the one it ends in.)
Editor::Chosen Editor::chosen() const
{
    Chosen found;
    QTextDocument *document = text_();
    if (!document)
        return found;
    const int last = document->characterCount() - 1;
    QTextCursor look(document);
    look.setPosition(qBound(0, m_start != m_end ? m_start : m_cursor, last));
    if (m_start != m_end)
        look.setPosition(qBound(0, m_end, last), QTextCursor::KeepAnchor);
    QTextTable *table = at(document, look.position());
    if (!table || at(document, look.anchor()) != table)
        return found;
    if (look.hasComplexSelection()) {
        look.selectedTableCells(&found.row, &found.rows, &found.column, &found.columns);
        found.range = true;
    } else {
        const QTextTableCell cell = table->cellAt(look.position());
        if (!cell.isValid())
            return found;
        found.row = cell.row();
        found.column = cell.column();
        found.rows = cell.rowSpan();
        found.columns = cell.columnSpan();
    }
    if (found.rows < 1 || found.columns < 1)
        return found;
    found.table = table;
    return found;
}

namespace
{
// Each cell of a stretch of a table, once.
QList<QTextTableCell> cellsOf(QTextTable *table, int row, int column, int rows, int columns)
{
    QList<QTextTableCell> cells;
    for (int r = row; r < row + rows && r < table->rows(); ++r) {
        for (int c = column; c < column + columns && c < table->columns(); ++c) {
            const QTextTableCell cell = table->cellAt(r, c);
            if (cell.isValid() && !cells.contains(cell))
                cells.append(cell);
        }
    }
    return cells;
}

QVariantMap place(int at)
{
    return {{QStringLiteral("start"), at}, {QStringLiteral("end"), at}};
}
}

QVariantMap Editor::table() const
{
    const Chosen found = chosen();
    if (!found.table)
        return {};
    const QList<QTextTableCell> cells = cellsOf(found.table, found.row, found.column, found.rows, found.columns);
    if (cells.isEmpty())
        return {};
    const QTextTableCell first = cells.first();
    const QTextCharFormat format = first.format();
    return {
        {QStringLiteral("rows"), found.table->rows()},
        {QStringLiteral("columns"), found.table->columns()},
        {QStringLiteral("merge"), cells.size() > 1},
        {QStringLiteral("split"), cells.size() == 1 && (first.rowSpan() > 1 || first.columnSpan() > 1)},
        {QStringLiteral("across"), alignment()},
        {QStringLiteral("upright"), uprightName(format.intProperty(Valign))},
        {QStringLiteral("border"), format.doubleProperty(Border)},
        {QStringLiteral("borderColor"), format.colorProperty(BorderColor).name()},
        {QStringLiteral("fill"), format.hasProperty(Fill) ? format.colorProperty(Fill).name() : QString()},
        {QStringLiteral("start"), found.table->firstPosition()},
    };
}

// As a Mac's Format ▸ Table… puts one in (measured from AppKit's own
// panel): two rows of three, the selection's paragraphs the first cell's
// text; a paragraph over it where it would begin the text, and one under
// it where it would end it.
QVariantMap Editor::insertTable()
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    if (!document || at(document, m_cursor) || at(document, m_start) || at(document, m_end))
        return {};
    const int last = document->characterCount() - 1;
    const QTextBlock from = document->findBlock(qBound(0, m_start != m_end ? m_start : m_cursor, last));
    // (A selection that ends where a paragraph begins doesn't take it in.)
    const QTextBlock to = document->findBlock(qBound(from.position(), m_start != m_end ? m_end - 1 : m_cursor, last));
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    // The paragraphs, taken out: theirs is the first cell.
    QTextCursor taken(document);
    taken.setPosition(from.position());
    taken.setPosition(to.position() + to.length() - 1, QTextCursor::KeepAnchor);
    const QTextBlockFormat shape_ = from.blockFormat();
    const QTextCharFormat chars = from.charFormat();
    const bool said = taken.hasSelection();
    const QTextDocumentFragment text = taken.selection();
    taken.removeSelectedText();
    // What is left of them is one empty paragraph: the table goes after
    // the paragraph before it, and it stays under the table, or over it
    // where it begins the text (Qt has one there in any case).
    const QTextBlock left = taken.block();
    const bool begins = left.position() == 0;
    cursor.setPosition(begins ? 0 : left.position() - 1);
    QTextTable *table = cursor.insertTable(2, 3);
    for (int r = 0; r < 2; ++r) {
        for (int c = 0; c < 3; ++c) {
            table->cellAt(r, c).setFormat(fresh(chars));
            table->cellAt(r, c).firstCursorPosition().setBlockFormat(shape_);
        }
    }
    shape(table, room(document));
    if (said)
        table->cellAt(0, 0).firstCursorPosition().insertFragment(text);
    // Under it now: the paragraph Qt keeps after a table and (unless it
    // began the text) the emptied one. A Mac has neither where more text
    // follows, and one where the text ends there.
    QTextCursor under(document);
    under.setPosition(table->lastPosition() + 1);
    for (int i = 0; i < (begins ? 1 : 2); ++i) {
        const QTextBlock next = under.block().next();
        if (!next.isValid() || under.block().length() > 1 || at(document, next.position()))
            break;
        const QTextBlockFormat keep = next.blockFormat();
        const QTextCharFormat keepChars = next.charFormat();
        under.deleteChar();
        under.setBlockFormat(keep);
        under.setBlockCharFormat(keepChars);
    }
    // (Where the table began the text and ends it too, the one Qt made
    // is the text's last paragraph: shaped as the one that was taken.)
    if (begins && under.block().length() <= 1 && !under.block().next().isValid()) {
        under.setBlockFormat(shape_);
        under.setBlockCharFormat(chars);
    }
    tidyTables([] {});
    cursor.endEditBlock();
    m_changed.start();
    return place(table->cellAt(0, 0).firstPosition());
}

// The Table panel's Rows and Columns: more of them are put after the
// last, fewer taken from the end; none of either and the table goes, its
// cells' paragraphs staying as the text's.
QVariantMap Editor::setTableSize(int rows, int columns)
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return {};
    QTextTable *table = found.table;
    rows = qBound(0, rows, 1000);
    columns = qBound(0, columns, 60);
    if (rows == table->rows() && columns == table->columns())
        return {};
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    if (rows == 0 || columns == 0) {
        QList<QTextDocumentFragment> texts;
        const QList<QTextTableCell> cells = cellsOf(table, 0, 0, table->rows(), table->columns());
        for (const QTextTableCell &cell : cells) {
            QTextCursor in = cell.firstCursorPosition();
            in.setPosition(cell.lastPosition(), QTextCursor::KeepAnchor);
            if (in.hasSelection())
                texts.append(in.selection());
        }
        const int over = table->firstPosition() - 1;
        const QTextBlock under = document->findBlock(table->lastPosition() + 1);
        const QTextBlockFormat keep = under.blockFormat();
        const QTextCharFormat keepChars = under.charFormat();
        table->removeRows(0, table->rows());
        // (Qt leaves the paragraph that was under the table joined to
        // the one over it: parted again, the cells' text between them.)
        QTextCursor in(document);
        in.setPosition(qBound(0, over, document->characterCount() - 1));
        in.insertBlock(keep, keepChars);
        in.setPosition(qBound(0, over, document->characterCount() - 1));
        for (const QTextDocumentFragment &text : std::as_const(texts)) {
            in.insertBlock();
            in.insertFragment(text);
        }
        tidyTables([] {});
        cursor.endEditBlock();
        m_changed.start();
        return place(in.position());
    }
    const int had = table->rows(), wide = table->columns();
    // New cells look as the ones they are put beside.
    if (rows > had) {
        table->appendRows(rows - had);
        for (int r = had; r < rows; ++r) {
            for (int c = 0; c < wide; ++c) {
                const QTextTableCell like = table->cellAt(had - 1, c);
                table->cellAt(r, c).setFormat(like.format());
                table->cellAt(r, c).firstCursorPosition().setBlockFormat(like.firstCursorPosition().blockFormat());
            }
        }
    } else if (rows < had) {
        table->removeRows(rows, had - rows);
    }
    if (columns > wide) {
        table->appendColumns(columns - wide);
        for (int r = 0; r < table->rows(); ++r) {
            for (int c = wide; c < columns; ++c) {
                const QTextTableCell like = table->cellAt(r, wide - 1);
                QTextCharFormat format = like.format();
                // (Its own share of the width, whatever its neighbor's.)
                format.setProperty(Width, 0.0);
                table->cellAt(r, c).setFormat(format);
                table->cellAt(r, c).firstCursorPosition().setBlockFormat(like.firstCursorPosition().blockFormat());
            }
        }
    } else if (columns < wide) {
        table->removeColumns(columns, wide - columns);
    }
    shape(table, room(document));
    tidyTables([] {});
    cursor.endEditBlock();
    m_changed.start();
    // The cursor stays in its cell, or goes to the last one left.
    const QTextTableCell stays = table->cellAt(qMin(found.row, table->rows() - 1), qMin(found.column, table->columns() - 1));
    const int in = table->cellAt(m_cursor).isValid() ? qBound(table->firstPosition(), m_cursor, table->lastPosition()) : stays.firstPosition();
    return place(in);
}

QVariantMap Editor::mergeCells()
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table || cellsOf(found.table, found.row, found.column, found.rows, found.columns).size() < 2)
        return {};
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    // The other cells' text goes into the first as paragraphs of its own,
    // as a Mac's does (Qt would run it on in the first one's last).
    QList<QTextDocumentFragment> texts;
    const QList<QTextTableCell> cells = cellsOf(found.table, found.row, found.column, found.rows, found.columns);
    for (int i = 1; i < cells.size(); ++i) {
        QTextCursor in = cells.at(i).firstCursorPosition();
        in.setPosition(cells.at(i).lastPosition(), QTextCursor::KeepAnchor);
        if (!in.hasSelection())
            continue;
        texts.append(in.selection());
        in.removeSelectedText();
    }
    found.table->mergeCells(found.row, found.column, found.rows, found.columns);
    QTextCursor in = found.table->cellAt(found.row, found.column).lastCursorPosition();
    for (const QTextDocumentFragment &text : std::as_const(texts)) {
        in.insertBlock();
        in.insertFragment(text);
    }
    shape(found.table, room(document));
    cursor.endEditBlock();
    m_changed.start();
    return place(found.table->cellAt(found.row, found.column).lastPosition());
}

QVariantMap Editor::splitCells()
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return {};
    const QTextTableCell cell = found.table->cellAt(found.row, found.column);
    if (!cell.isValid() || (cell.rowSpan() == 1 && cell.columnSpan() == 1))
        return {};
    const int row = cell.row(), column = cell.column(), rows = cell.rowSpan(), columns = cell.columnSpan();
    const QTextCharFormat format = cell.format();
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    found.table->splitCell(row, column, 1, 1);
    for (int r = row; r < row + rows; ++r) {
        for (int c = column; c < column + columns; ++c) {
            if (r == row && c == column)
                continue;
            found.table->cellAt(r, c).setFormat(format);
            found.table->cellAt(r, c).firstCursorPosition().setBlockFormat(found.table->cellAt(row, column).firstCursorPosition().blockFormat());
        }
    }
    shape(found.table, room(document));
    cursor.endEditBlock();
    m_changed.start();
    return place(found.table->cellAt(row, column).firstPosition());
}

void Editor::changeCells(const std::function<void(QTextCharFormat &)> &change)
{
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return;
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    const QList<QTextTableCell> cells = cellsOf(found.table, found.row, found.column, found.rows, found.columns);
    for (const QTextTableCell &cell : cells) {
        QTextCharFormat format = cell.format();
        change(format);
        // (The padding goes by the border.)
        QTextTableCell(cell).setFormat(Tables::dressed(format, format.doubleProperty(Border), format.colorProperty(BorderColor),
                                               format.hasProperty(Fill) ? format.colorProperty(Fill) : QColor(), format.intProperty(Valign),
                                               format.doubleProperty(Width), format.stringProperty(Edges)));
    }
    shape(found.table, room(document));
    cursor.endEditBlock();
    m_changed.start();
}

// The paragraphs of the selection's cells, all of them (the panel's
// Alignment is the cells', not one paragraph's).
void Editor::setCellAlignment(const QString &across)
{
    if (m_readOnly)
        return;
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return;
    QTextBlockFormat aligned;
    aligned.setAlignment(across == QLatin1String("center") ? Qt::AlignHCenter
                         : across == QLatin1String("right") ? Qt::AlignRight | Qt::AlignAbsolute
                         : across == QLatin1String("justify") ? Qt::AlignJustify : Qt::AlignLeft | Qt::AlignAbsolute);
    QTextCursor cursor(document);
    cursor.beginEditBlock();
    const QList<QTextTableCell> cells = cellsOf(found.table, found.row, found.column, found.rows, found.columns);
    for (const QTextTableCell &cell : cells) {
        QTextCursor in = cell.firstCursorPosition();
        in.setPosition(cell.lastPosition(), QTextCursor::KeepAnchor);
        in.mergeBlockFormat(aligned);
    }
    cursor.endEditBlock();
    m_changed.start();
}

void Editor::setCellUpright(const QString &upright)
{
    if (m_readOnly)
        return;
    const int to = uprightOf(upright);
    changeCells([to](QTextCharFormat &format) { format.setProperty(Valign, to); });
}

void Editor::setCellBorder(qreal width)
{
    if (m_readOnly || !std::isfinite(width))
        return;
    width = qBound(0.0, width, 100.0);
    // (All four sides, as the panel's on a Mac sets them.)
    changeCells([width](QTextCharFormat &format) {
        format.setProperty(Border, width);
        format.clearProperty(Edges);
    });
}

void Editor::setCellBorderColor(const QString &name)
{
    if (m_readOnly)
        return;
    const QColor color(name);
    if (!color.isValid())
        return;
    // (Sides that aren't alike keep their widths.)
    changeCells([&color](QTextCharFormat &format) {
        format.setProperty(BorderColor, color);
        QVariantList edges = edgesList(format.stringProperty(Edges));
        for (QVariant &edge : edges) {
            QVariantMap one = edge.toMap();
            one[QStringLiteral("color")] = color.name();
            edge = one;
        }
        if (!edges.isEmpty())
            format.setProperty(Edges, edgesText(edges));
    });
}

void Editor::setCellFill(const QString &name)
{
    if (m_readOnly)
        return;
    const QColor color = name.isEmpty() ? QColor() : QColor(name);
    changeCells([&color](QTextCharFormat &format) {
        if (color.isValid())
            format.setProperty(Fill, color);
        else
            format.clearProperty(Fill);
    });
}

// Tab in a cell goes to where the next one begins, and out of the last
// one to the paragraph under the table; Shift-Tab to where the cell
// before ends. Measured from AppKit's text view. Nothing outside a table:
// the key is someone else's.
QVariantMap Editor::tableKey(const QString &key)
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    const Chosen found = chosen();
    if (!document || !found.table)
        return {};
    QTextTable *table = found.table;
    const QList<QTextTableCell> cells = cellsOf(table, 0, 0, table->rows(), table->columns());
    const int here = cells.indexOf(table->cellAt(found.row, found.column));
    if (here < 0)
        return {};
    if (key == QLatin1String("tab")) {
        if (here + 1 < cells.size())
            return place(cells.at(here + 1).firstPosition());
        QTextBlock under = document->findBlock(table->lastPosition() + 1);
        if (isHelper(under) && under.next().isValid() && !at(document, under.next().position()))
            under = under.next();
        return place(under.isValid() ? under.position() : table->lastPosition());
    }
    if (key == QLatin1String("backtab"))
        return place(here > 0 ? cells.at(here - 1).lastPosition() : m_cursor);
    return {};
}

// A column's text as wide as said (its cells' own width; the others
// share what is left), by the line right of it being dragged. `more`:
// the drag goes on, and is one step to undo with what it did before.
void Editor::setColumnWidth(int tableAt, int column, qreal width, bool more)
{
    if (m_readOnly || !std::isfinite(width))
        return;
    QTextDocument *document = text_();
    QTextTable *table = at(document, tableAt);
    if (!table || column < 0 || column >= table->columns())
        return;
    width = qBound(4.0, width, 4000.0);
    QTextCursor cursor(document);
    if (more)
        cursor.joinPreviousEditBlock();
    else
        cursor.beginEditBlock();
    for (int r = 0; r < table->rows(); ++r) {
        QTextTableCell cell = table->cellAt(r, column);
        if (!cell.isValid() || cell.column() != column || cell.columnSpan() != 1)
            continue;
        QTextCharFormat format = cell.format();
        format.setProperty(Width, width);
        cell.setFormat(format);
    }
    shape(table, room(document));
    cursor.endEditBlock();
    m_changed.start();
}
