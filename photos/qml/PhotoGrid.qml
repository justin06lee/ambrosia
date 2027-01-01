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
// brings its menu. A press on a picture that is dragged takes the chosen
// out of the window (to Files, another app, an album's row); one on the
// ground between them draws a rectangle that chooses what it crosses,
// the pictures moving under it at the top and the foot. A chosen picture
// wears a ring in the accent, a favorite a small heart, a film its
// length. After the last, how many there are.
Item {
    id: pane

    required property var window
    required property var shelf
    readonly property var lay: Logic.layout(width - 2 * Look.gap, window.zoom, Look.gap)
    readonly property int columns: lay.columns
    // The thumbnails asked for: no smaller than a cell's pixels.
    readonly property int pixels: Math.ceil(lay.size * Screen.devicePixelRatio)
    readonly property int tier: Logic.tier(pixels)
    // How far down the pictures the view's top edge is (under the first
    // line's top: 0). Not the grid's own contentY: that is measured from
    // wherever it last laid its cells out (originY), which is not the
    // first line once the cells have been laid out again (more or fewer
    // across); taken for the same, a click chose another picture.
    readonly property real scrolled: grid.contentY - grid.originY
    readonly property real least: -grid.topMargin
    readonly property real most: Math.max(least, grid.contentHeight + grid.bottomMargin - grid.height)
    function scrollTo(to) {
        grid.contentY = Math.max(least, Math.min(most, to)) + grid.originY;
    }
    // The first and last picture in view under the bar.
    readonly property int firstRow: Math.max(0, Math.min(grid.count - 1, Math.floor(Math.max(0, scrolled + Look.toolbar) / lay.cell) * columns))
    readonly property int lastRow: Math.max(0, Math.min(grid.count - 1, (Math.floor(Math.max(0, scrolled + grid.height - 1) / lay.cell) + 1) * columns - 1))

    // Brings a picture into view, if it is not.
    function reveal(row) {
        if (row < 0 || row >= grid.count)
            return;
        const top = Math.floor(row / columns) * lay.cell;
        if (top < scrolled + Look.toolbar + 4)
            scrollTo(top - Look.toolbar - 4);
        else if (top + lay.cell > scrolled + grid.height)
            scrollTo(top + lay.cell - grid.height + Look.gap);
    }
    // Puts a picture's row first under the bar.
    function toTop(row) {
        grid.positionViewAtIndex(Math.max(0, Math.min(grid.count - 1, row)), GridView.Beginning);
        scrollTo(scrolled - Look.toolbar - 4);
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
    // More or fewer across, or the pane another size: the same pictures
    // stay first, and a view that was at its end stays there (as it was
    // when it last rested: the cells laid out again, it no longer is; a
    // window opening at its kept size would begin at the top).
    property int heldRow: 0
    property bool restedAtEnd: true
    readonly property int cell: lay.cell
    function keepPlace() {
        const row = heldRow, end = restedAtEnd;
        Qt.callLater(() => end ? pane.toEnd() : pane.toTop(row));
    }
    onColumnsChanged: keepPlace()
    onCellChanged: if (restedAtEnd) Qt.callLater(toEnd)
    onHeightChanged: if (restedAtEnd) Qt.callLater(toEnd)
    Timer {
        id: rest
        interval: 150
        onTriggered: {
            pane.heldRow = pane.firstRow;
            pane.restedAtEnd = grid.count === 0 || grid.atYEnd;
        }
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
            anchors.right: parent.right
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
            required property real duration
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
                // A favorite's heart, in its corner (plus star rating badge when Prefs.showRatings is on).
                Glyph {
                    visible: cell.favorite && parent.width >= 40
                    anchors.left: parent.left
                    anchors.leftMargin: 5
                    y: parent.height - height - 5
                    name: "heartFill"
                    size: 14
                    color: "white"
                }
                Label {
                    visible: Prefs.showRatings && cell.favorite && parent.width >= 56
                    anchors.left: parent.left
                    anchors.leftMargin: 23
                    y: parent.height - height - 4
                    text: "★"
                    font.pixelSize: 12
                    color: "#ffd60a"
                }
                // A film's length, in the other corner, on a little shade
                // so that it reads over any picture.
                Rectangle {
                    visible: cell.duration > 0 && parent.width >= 56
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    width: Math.min(parent.width, 64)
                    height: 26
                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop { position: 0; color: "#00000000" }
                        GradientStop { position: 1; color: "#66000000" }
                    }
                    Label {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        text: Logic.clock(cell.duration)
                        font.pixelSize: 12
                        font.weight: 600
                        color: "white"
                    }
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
                text: { pane.shelf.revision; return pane.window?.formatCounts ? pane.window.formatCounts(grid.count, pane.shelf.videos) : Logic.countText(grid.count, pane.shelf.videos); }
                font.weight: 600
                color: Look.second
            }
        }
    }

    // The rectangle a drag from the ground draws: its corners among the
    // pictures (measured from the first one's corner).
    property bool banding: false
    property point bandFrom
    property point bandTo
    // Reordering inside a user album by drag-and-drop.
    property bool reordering: false
    property int reorderTarget: -1
    readonly property bool inUserAlbum: pane.shelf.source.startsWith("album:") && !pane.window.searching
    Rectangle {
        visible: pane.reordering && pane.reorderTarget >= 0
        x: {
            const col = pane.reorderTarget % pane.columns;
            return Theme.isRtl
                ? (grid.x + grid.width - col * pane.lay.cell + Math.round(Look.gap / 2) - 2)
                : (grid.x + col * pane.lay.cell - Math.round(Look.gap / 2) - 1);
        }
        y: Math.floor(Math.max(0, pane.reorderTarget) / pane.columns) * pane.lay.cell - pane.scrolled
        width: 3
        height: pane.lay.size
        radius: 1.5
        color: Theme.accent.bg
        z: 10
    }
    Rectangle {
        visible: pane.banding
        x: Theme.isRtl
            ? (grid.x + grid.width - Math.max(pane.bandFrom.x, pane.bandTo.x))
            : (grid.x + Math.min(pane.bandFrom.x, pane.bandTo.x))
        y: Math.min(pane.bandFrom.y, pane.bandTo.y) - pane.scrolled
        width: Math.abs(pane.bandTo.x - pane.bandFrom.x)
        height: Math.abs(pane.bandTo.y - pane.bandFrom.y)
        color: Look.band
        border.width: 1
        border.color: Look.bandRim
    }
    // Held at the top or the foot, the pictures move under it.
    Timer {
        interval: 16
        repeat: true
        running: pane.banding && (hits.last.y < Look.toolbar + 24 || hits.last.y > pane.height - 24)
        onTriggered: {
            const past = hits.last.y < Look.toolbar + 24 ? hits.last.y - (Look.toolbar + 24) : hits.last.y - (pane.height - 24);
            const was = pane.scrolled;
            pane.scrollTo(was + Math.max(-48, Math.min(48, past)) * 0.5);
            if (pane.scrolled !== was)
                hits.stretch();
        }
    }

    // The clicks and drags, over all of it but the scroll bar's strip.
    MouseArea {
        id: hits
        anchors.left: parent.left
        width: parent.width - 12
        height: parent.height
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        // The press: the picture under it (-1: the ground), where it was,
        // the keys held with it, whether the pointer has moved off since.
        // `narrow`: the picture was one of several chosen, so the choice
        // becomes it alone only when it is let go where it was (dragged,
        // the others go with it). `before`: what was chosen when a
        // rectangle was begun; `last`: where the pointer is.
        property int row: -1
        property point from
        property int held: 0
        property bool moved: false
        property bool narrow: false
        property var before: ({})
        property point last
        function gridX(mx) {
            const px = hits.x + mx;
            return Theme.isRtl ? (grid.x + grid.width - px) : (px - grid.x);
        }
        function among(x, y) {
            return Qt.point(gridX(x), y + pane.scrolled);
        }
        function stretch() {
            pane.bandTo = among(last.x, last.y);
            const crossed = [];
            for (const run of Logic.banded(pane.bandFrom.x, pane.bandFrom.y, pane.bandTo.x, pane.bandTo.y, pane.columns, pane.lay.cell, pane.lay.size, grid.count)) {
                for (const path of pane.shelf.paths(run[0], run[1]))
                    crossed.push(path);
            }
            const choice = Logic.bandChoice(before, crossed, held & (Qt.ControlModifier | Qt.MetaModifier) ? "toggle" : held & Qt.ShiftModifier ? "add" : "only");
            pane.window.pickSet(choice.picked, choice.count);
        }
        function letGo() {
            if (pane.reordering) {
                const target = pane.reorderTarget;
                pane.reordering = false;
                pane.reorderTarget = -1;
                if (target >= 0 && pane.inUserAlbum) {
                    const albumId = pane.shelf.source.slice(6);
                    Library.reorderAlbum(albumId, pane.window.targets(), target);
                }
            }
            if (pane.banding) {
                pane.banding = false;
                // (The keys move on from the first of them.)
                pane.window.settle();
            }
            pane.window.dragWanted = false;
            narrow = false;
            row = -1;
        }
        function rowAt(mouse) {
            const x = gridX(mouse.x), y = mouse.y + pane.scrolled;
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
            hits.row = row;
            from = Qt.point(mouse.x, mouse.y);
            last = from;
            held = mouse.modifiers;
            moved = false;
            const adding = (held & (Qt.ControlModifier | Qt.MetaModifier | Qt.ShiftModifier)) !== 0;
            narrow = row >= 0 && !adding && pane.window.pickedCount > 1 && pane.window.isPicked(pane.shelf.pathAt(row));
            // (On the ground with Command or Shift held, what is chosen
            // stays: a rectangle adds to it.)
            if (narrow || (row < 0 && adding))
                pane.window.takeKeys();
            else
                pane.window.click(row, mouse.modifiers);
        }
        onPositionChanged: (mouse) => {
            if (!(pressedButtons & Qt.LeftButton))
                return;
            last = Qt.point(mouse.x, mouse.y);
            if (!moved) {
                if (Math.abs(mouse.x - from.x) < 5 && Math.abs(mouse.y - from.y) < 5)
                    return;
                moved = true;
                if (row >= 0) {
                    narrow = false;
                    if (pane.inUserAlbum) {
                        pane.reordering = true;
                        pane.reorderTarget = row;
                    } else {
                        pane.window.startDrag(row);
                    }
                    return;
                }
                before = Object.assign({}, pane.window.picked);
                pane.bandFrom = among(from.x, from.y);
                pane.banding = true;
            }
            if (pane.reordering) {
                // Dragging out of the grid into the sidebar hands off to normal drag.
                if (Theme.isRtl ? (mouse.x > hits.width - 4) : (mouse.x < 4)) {
                    pane.reordering = false;
                    pane.reorderTarget = -1;
                    pane.window.startDrag(row);
                    return;
                }
                const gx = Math.max(0, gridX(mouse.x));
                const gy = Math.max(0, mouse.y + pane.scrolled);
                const col = Math.min(pane.columns, Math.round(gx / pane.lay.cell));
                const r = Math.floor(gy / pane.lay.cell);
                pane.reorderTarget = Math.max(0, Math.min(grid.count, r * pane.columns + col));
                return;
            }
            if (pane.banding)
                stretch();
        }
        onReleased: (mouse) => {
            if (mouse.button === Qt.LeftButton && narrow && !moved)
                pane.window.click(row, Qt.NoModifier);
            letGo();
        }
        onCanceled: letGo()
        onDoubleClicked: (mouse) => {
            const row = rowAt(mouse);
            if (mouse.button === Qt.LeftButton && row >= 0 && !(mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.ShiftModifier)))
                pane.window.open(row);
        }
    }
}
