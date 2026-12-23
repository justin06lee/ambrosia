#pragma once

#include <QAbstractTextDocumentLayout>
#include <QTextBlock>
#include <QTextDocument>
#include <QTextFrame>
#include <QTextTable>

// For an app of ours whose text, in a Qt Quick TextEdit, can hold tables
// (TextEdit, Notes). The TextEdit keeps what it drew of each stretch of
// text and draws again only what changed, and with a table in the text it
// gets that wrong (qquicktextedit.cpp, updatePaintNode: whatever was to be
// drawn again, each table's blocks are added from the table's start, and
// so is the first paragraph after the place, while what was drawn of them
// before stays). Text in or beside a table then shows twice, which looks
// bold: a word selected over a table was enough.
//
// It comes out right when everything from the first table's start to the
// paragraph after the last table is drawn again. So the app calls
// kitRedrawTables whenever something of the text is to be drawn again
// (the text changed; a block was moved; and the selection, below): it
// says those blocks changed, by the layout's updateBlock, which is all
// the TextEdit hears. Nothing happens in a text without tables.
//
// A selection is drawn again more often than it changes: the TextEdit
// does so at every one of its selectedTextChanged and
// cursorPositionChanged signals while there is a selection or was one at
// the signal before (a mouse button let go is enough). So the app's
// Editor has a slot for those two signals of the TextEdit, which is its
// QQuickTextDocument's parent (kitTextEditOf), and calls
// kitRedrawSelection there with a flag of its own to keep.
inline void kitRedrawTables(QTextDocument *document)
{
    if (!document)
        return;
    const QTextTable *first = nullptr, *last = nullptr;
    const QList<QTextFrame *> frames = document->rootFrame()->childFrames();
    for (QTextFrame *frame : frames) {
        if (const auto *table = qobject_cast<QTextTable *>(frame)) {
            if (!first || table->firstPosition() < first->firstPosition())
                first = table;
            if (!last || table->lastPosition() > last->lastPosition())
                last = table;
        }
    }
    if (!first)
        return;
    QAbstractTextDocumentLayout *layout = document->documentLayout();
    if (!layout)
        return;
    const int end = last->lastPosition() + 1;
    for (QTextBlock block = document->findBlock(first->firstPosition()); block.isValid(); block = block.next()) {
        Q_EMIT layout->updateBlock(block);
        if (block.position() >= end)
            break;
    }
}

// The TextEdit a document is of, as an object with its properties and
// signals (the item itself is Qt's own business).
inline QObject *kitTextEditOf(QObject *quickDocument)
{
    return quickDocument ? quickDocument->parent() : nullptr;
}

inline void kitRedrawSelection(QObject *textEdit, QTextDocument *document, bool *selectedBefore)
{
    if (!selectedBefore)
        return;
    const bool selected = textEdit && textEdit->property("selectionStart") != textEdit->property("selectionEnd");
    if (selected || *selectedBefore)
        kitRedrawTables(document);
    *selectedBefore = selected;
}
