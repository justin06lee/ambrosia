import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Window
import Ambrosia
import Photos
import "photos.mjs" as Logic

// A row's pictures, oldest first, as a grid: cut square (or shown whole:
// View ▸ Aspect Ratio Grid), a hair apart, as many across as the slider
// says, from under the bar to the bottom; it opens at its end, where the
// newest are, as a Mac's. A click chooses one (with Command one more,
// with Shift all from the last), two open it large, the other button
// brings its menu. A chosen picture wears a ring in the accent, a
// favorite a small heart. After the last, how many there are.
Item {
    id: pane

    required property var window
    required property var shelf
    readonly property var lay: Logic.layout(width - 2 * Look.gap, window.zoom, Look.gap)
    readonly property int columns: lay.columns
    // The thumbnails asked for: no smaller than a cell's pixels.
    readonly property int pixels: Math.ceil(lay.size * Screen.devicePixelRatio)
    readonly property int tier: Logic.tier(pixels)
    // The first and last picture in view under the bar.
    readonly property int firstRow: Math.max(0, Math.min(grid.count - 1, Math.floor(Math.max(0, grid.contentY + Look.toolbar) / lay.cell) * columns))
    readonly property int lastRow: Math.max(0, Math.min(grid.count - 1, (Math.floor(Math.max(0, grid.contentY + grid.height - 1) / lay.cell) + 1) * columns - 1))

    // Brings a picture into view, if it is not.
    function reveal(row) {
        if (row < 0 || row >= grid.count)
            return;
        const top = Math.floor(row / columns) * lay.cell;
        if (top < grid.contentY + Look.toolbar + 4)
            grid.contentY = top - Look.toolbar - 4;
        else if (top + lay.cell > grid.contentY + grid.height)
            grid.contentY = Math.min(top + lay.cell - grid.height + Look.gap, Math.max(-grid.topMargin, grid.contentHeight + grid.bottomMargin - grid.height));
    }
    // Puts a picture's row first under the bar.
    function toTop(row) {
        grid.positionViewAtIndex(Math.max(0, Math.min(grid.count - 1, row)), GridView.Beginning);
        grid.contentY -= Look.toolbar + 4;
        if (grid.contentY < -grid.topMargin)
            grid.contentY = -grid.topMargin;
    }
    function toEnd() {
        grid.positionViewAtEnd();
    }

    // The rows were made again: the view stays by the picture it was at,
    // or at its end if it was there (or the row shown is another).
    property string was: ""
    property string heldPath: ""
    property bool heldEnd: true
    Connections {
        target: pane.shelf
        function onModelAboutToBeReset() {
            pane.heldEnd = grid.count === 0 || grid.atYEnd;
            pane.heldPath = pane.shelf.pathAt(pane.firstRow);
        }
        function onModelReset() {
            const now = pane.shelf.source + "\n" + pane.shelf.query;
            const other = now !== pane.was;
            pane.was = now;
            const row = pane.shelf.rowOf(pane.heldPath);
            Qt.callLater(() => other || pane.heldEnd || row < 0 ? pane.toEnd() : pane.toTop(row));
        }
    }
    // More or fewer across: the same pictures stay first.
    property int heldRow: 0
    onColumnsChanged: {
        const row = heldRow;
        Qt.callLater(() => grid.atYEnd ? pane.toEnd() : pane.toTop(row));
    }
    Timer {
        id: rest
        interval: 150
        onTriggered: pane.heldRow = pane.firstRow
    }
    Component.onCompleted: {
        was = shelf.source + "\n" + shelf.query;
        Qt.callLater(toEnd);
    }

    GridView {
        id: grid
        x: Look.gap + pane.lay.left
        width: pane.columns * pane.lay.cell
        height: parent.height
        // (At its top the pictures start under the title; scrolled, they
        // pass under it and the bar.)
        topMargin: Look.toolbar + Look.titleRoom
        bottomMargin: Look.gap
        cellWidth: pane.lay.cell
        cellHeight: pane.lay.cell
        model: pane.shelf
        boundsBehavior: Flickable.StopAtBounds
        cacheBuffer: 600
        reuseItems: true
        Controls.ScrollBar.vertical: ScrollThumb {
            parent: pane
            x: pane.width - width
            y: Look.toolbar
            height: pane.height - Look.toolbar
        }
        onContentYChanged: rest.restart()

        delegate: Item {
            id: cell
            required property int index
            required property string path
            required property string key
            required property bool favorite
            required property real ratio
            readonly property bool chosen: { pane.window.pickRevision; return pane.window.isPicked(path); }
            // Whole: as large as fits the square, in its middle.
            readonly property real shownWidth: !Prefs.whole ? pane.lay.size : ratio >= 1 ? pane.lay.size : pane.lay.size * ratio
            readonly property real shownHeight: !Prefs.whole ? pane.lay.size : ratio >= 1 ? pane.lay.size / ratio : pane.lay.size

            width: grid.cellWidth
            height: grid.cellHeight
            Accessible.role: Accessible.ListItem
            Accessible.name: path.slice(path.lastIndexOf("/") + 1)
            Accessible.selected: chosen

            Rectangle {
                id: shown
                x: Math.round((pane.lay.size - width) / 2)
                y: Math.round((pane.lay.size - height) / 2)
                width: Math.round(cell.shownWidth)
                height: Math.round(cell.shownHeight)
                color: Look.tile
                Image {
                    anchors.fill: parent
                    source: "image://photo/" + pane.tier + "/" + cell.key
                    // (Handed over at the cell's size: src/thumbs.cpp.)
                    sourceSize: Qt.size(pane.pixels, pane.pixels)
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    retainWhileLoading: true
                    clip: true
                }
                // A favorite's heart, in its corner.
                Glyph {
                    visible: cell.favorite && parent.width >= 40
                    x: 5
                    y: parent.height - height - 5
                    name: "heartFill"
                    size: 14
                    color: "white"
                }
                Rectangle {
                    visible: cell.chosen
                    anchors.fill: parent
                    color: "transparent"
                    border.width: Look.ring
                    border.color: pane.window.looksActive ? Theme.accent.bg : Look.faint
                }
            }
        }

        footer: Item {
            width: grid.width
            // (A search's count is the title already.)
            height: grid.count > 0 && !pane.window.searching ? Look.foot : Look.gap
            Label {
                visible: grid.count > 0 && !pane.window.searching
                anchors.centerIn: parent
                text: Logic.countText(grid.count)
                font.weight: 600
                color: Look.second
            }
        }
    }

    // The clicks, over all of it but the scroll bar's strip.
    MouseArea {
        width: parent.width - 12
        height: parent.height
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        function rowAt(mouse) {
            const x = mouse.x - grid.x, y = mouse.y + grid.contentY;
            if (x < 0 || x >= grid.width || y < 0)
                return -1;
            // (Not in the hair between two.)
            if (x % pane.lay.cell >= pane.lay.size || y % pane.lay.cell >= pane.lay.size)
                return -1;
            const row = Math.floor(y / pane.lay.cell) * pane.columns + Math.floor(x / pane.lay.cell);
            return row < grid.count ? row : -1;
        }
        onPressed: (mouse) => {
            const row = rowAt(mouse);
            if (mouse.button === Qt.RightButton) {
                pane.window.takeKeys();
                if (row >= 0)
                    pane.window.menuAt(row);
                else
                    pane.window.clearPicked();
                return;
            }
            pane.window.click(row, mouse.modifiers);
        }
        onDoubleClicked: (mouse) => {
            const row = rowAt(mouse);
            if (mouse.button === Qt.LeftButton && row >= 0 && !(mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.ShiftModifier)))
                pane.window.open(row);
        }
    }
}
