import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Shapes
import Ambrosia
import Preview
import "view.mjs" as View

// A picture on the window's ground, in the middle of it. One that was
// shrunk to fit as it opened keeps fitting as the window is resized, until
// it is zoomed by hand; a small one stays at its own size. In a window of
// several, `window.index` says which shows. A drag over the picture
// selects a part of it (a Mac's rectangular selection: a dashed line that
// crawls, eight handles, the part moved by a drag inside it), which Copy
// copies and Tools ▸ Crop keeps; Crop, Adjust Size and the flips change
// the picture kept for it in memory (App, edits.h) until it is saved.
Item {
    id: view

    required property Window window

    readonly property var files: window.files
    readonly property int index: window.index
    readonly property url source: files[index] ?? ""
    // What shows: the file, or the picture as changed here and not yet
    // saved, read again whenever App.revision moves. (The revision is put
    // to a use in each binding: read and left unused, the QML compiler
    // drops the read and the binding never hears of a change.)
    readonly property int revision: App.revision
    readonly property url shownSource: revision >= 0 ? App.shownAs(source) : ""
    readonly property size natural: revision >= 0 ? App.imageSize(source) : Qt.size(0, 0)
    readonly property bool failed: natural.width <= 0 || natural.height <= 0
    // 1 is a picture point for each of the screen's.
    property real zoom: 1
    // "window": the zoom follows the view; "": it stays as set.
    property string fitting: ""
    property real renderZoom: zoom
    // Until the view has had its first size: the picture is placed then.
    property bool fresh: true
    // Quarter turns clockwise, by picture.
    property var turns: ({})
    readonly property int quarter: turns[index] ?? 0
    readonly property var shown: View.turned(natural, quarter)
    readonly property real least: 0.02
    readonly property real most: 32
    readonly property int pageCount: files.length
    readonly property int currentPage: index
    readonly property bool hasSelection: !failed
    // A drawing stays lines: nothing of it is selected, cropped or sized.
    readonly property bool editable: !failed && !drawing
    readonly property bool canSelectAll: editable
    // The part selected, in the picture's pixels as it shows.
    property rect selection: Qt.rect(0, 0, 0, 0)
    readonly property bool selected: selection.width >= 1 && selection.height >= 1
    // Something Save would write: a change kept in memory, or a turn.
    readonly property bool edited: !failed && revision >= 0 && (App.edited(source) || quarter !== 0)
    readonly property bool canFind: false
    // A drawing keeps its lines sharp however far it is zoomed.
    readonly property bool drawing: /\.svgz?$/i.test(source.toString())

    function fitted() {
        return View.fit(shown.width, shown.height, flick.width, flick.height);
    }
    // As a picture opens: at its own size if that fits, else fitted, and
    // following the view from then on.
    function reset() {
        if (failed || flick.width <= 0 || flick.height <= 0)
            return;
        const fit = fitted();
        fitting = fit <= 1.0001 ? "window" : "";
        zoom = View.clamp(Math.min(1, fit), least, most);
        renderZoom = zoom;
        fresh = false;
        flick.contentX = 0;
        flick.contentY = 0;
    }
    function refit() {
        if (fitting === "window" && !failed && flick.width > 0 && flick.height > 0)
            setZoom(fitted());
    }
    function setZoom(next, px, py) {
        next = View.clamp(next, least, most);
        if (Math.abs(next - zoom) < 1e-6)
            return;
        const x = px ?? flick.width / 2, y = py ?? flick.height / 2;
        const fx = slot.width > 0 ? (flick.contentX + x - slot.x) / slot.width : 0.5;
        const fy = slot.height > 0 ? (flick.contentY + y - slot.y) / slot.height : 0.5;
        zoom = next;
        flick.contentX = View.hold(fx, slot.width, slot.x, x, flick.width, flick.contentWidth);
        flick.contentY = View.hold(fy, slot.height, slot.y, y, flick.height, flick.contentHeight);
        settle.restart();
    }
    function zoomIn() {
        fitting = "";
        setZoom(View.zoomed(zoom, 1, least, most));
    }
    function zoomOut() {
        fitting = "";
        setZoom(View.zoomed(zoom, -1, least, most));
    }
    // A picture pixel for each of the screen's.
    function actualSize() {
        fitting = "";
        setZoom(1 / Screen.devicePixelRatio);
    }
    function zoomToFit() {
        fitting = "window";
        refit();
    }
    // What ⌘Z takes back, by picture, newest last: a turn or a change,
    // each with the quarter turns the picture showed by before it.
    property var steps: ({})
    readonly property bool canUndo: (steps[index] ?? []).length > 0
    readonly property bool canGoBack: false
    readonly property bool canGoForward: false
    function remember(kind, was) {
        const next = Object.assign({}, steps);
        next[index] = (steps[index] ?? []).concat([{ kind: kind, turns: was }]);
        steps = next;
    }
    function setTurns(at, to) {
        const next = Object.assign({}, turns);
        next[at] = to;
        turns = next;
    }
    function undo() {
        const mine = (steps[index] ?? []).slice(), last = mine.pop();
        if (!last)
            return;
        if (last.kind === "change")
            App.undo(source);
        setTurns(index, last.turns);
        const next = Object.assign({}, steps);
        next[index] = mine;
        steps = next;
        clearSelection();
        Qt.callLater(refit);
    }
    // After Save or Revert there is nothing to take back.
    function forget() {
        steps = ({});
    }
    function rotate(direction) {
        remember("turn", quarter);
        setTurns(index, (quarter + direction + 4) % 4);
        clearSelection();
        refit();
    }
    // A change made the turn part of the picture: it shows unturned.
    function changed(did, was) {
        if (!did)
            return;
        remember("change", was);
        setTurns(index, 0);
        clearSelection();
        Qt.callLater(refit);
    }
    function crop() {
        if (editable && selected)
            changed(App.crop(source, quarter, selection), quarter);
    }
    function flip(sideways) {
        if (editable)
            changed(App.flip(source, quarter, sideways), quarter);
    }
    function resize(width, height) {
        if (editable)
            changed(App.resize(source, quarter, width, height), quarter);
    }
    function jump(page) {
        goToPage(page);
    }
    function back() {}
    function forward() {}
    function goToPage(page) {
        if (page >= 0 && page < files.length)
            window.index = page;
    }
    function scroll(dx, dy) {
        flick.contentX = View.clamp(flick.contentX + dx, 0, Math.max(0, flick.contentWidth - flick.width));
        flick.contentY = View.clamp(flick.contentY + dy, 0, Math.max(0, flick.contentHeight - flick.height));
    }
    // An arrow scrolls a picture larger than the view; otherwise it goes to
    // the picture before or after.
    function arrow(dx, dy) {
        const room = dx !== 0 ? flick.contentWidth > flick.width + 1 : flick.contentHeight > flick.height + 1;
        if (room)
            scroll(dx * 40, dy * 40);
        else
            goToPage(index + (dx !== 0 ? dx : dy));
    }
    function pageStep(direction) {
        if (flick.contentHeight > flick.height + 1)
            scroll(0, direction * Math.max(40, flick.height - 40));
        else
            goToPage(index + direction);
    }
    function toStart() {
        flick.contentY = 0;
        if (flick.contentHeight <= flick.height + 1)
            goToPage(0);
    }
    function toEnd() {
        flick.contentY = Math.max(0, flick.contentHeight - flick.height);
        if (flick.contentHeight <= flick.height + 1)
            goToPage(files.length - 1);
    }
    function selectAll() {
        if (editable)
            selection = Qt.rect(0, 0, shown.width, shown.height);
    }
    function clearSelection() {
        selection = Qt.rect(0, 0, 0, 0);
    }
    function copy() {
        if (!failed)
            App.copyPicture(source, quarter, selected ? selection : Qt.rect(0, 0, 0, 0));
    }
    function findNext(direction) {}

    Timer {
        id: settle
        interval: 140
        onTriggered: view.renderZoom = view.zoom
    }

    onWidthChanged: fresh ? reset() : refit()
    onHeightChanged: fresh ? reset() : refit()
    onSourceChanged: {
        clearSelection();
        Qt.callLater(reset);
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: Math.max(width, slot.width)
        contentHeight: Math.max(height, slot.height)
        boundsBehavior: Flickable.StopAtBounds
        acceptedButtons: Qt.NoButton
        clip: true

        Controls.ScrollBar.vertical: ScrollThumb {}
        Controls.ScrollBar.horizontal: ScrollThumb {}


        Item {
            id: slot
            x: Math.round((flick.contentWidth - width) / 2)
            y: Math.round((flick.contentHeight - height) / 2)
            width: Math.round(view.shown.width * view.zoom)
            height: Math.round(view.shown.height * view.zoom)

            Image {
                anchors.centerIn: parent
                width: view.quarter % 2 !== 0 ? parent.height : parent.width
                height: view.quarter % 2 !== 0 ? parent.width : parent.height
                rotation: view.quarter * 90
                source: view.failed ? "" : view.shownSource
                autoTransform: true
                asynchronous: true
                cache: false
                mipmap: true
                // A drawing is drawn again for the zoom; a very large
                // picture is read at a size a texture can hold.
                sourceSize: {
                    const longer = Math.max(view.natural.width, view.natural.height);
                    if (view.drawing) {
                        const scale = Math.min(Math.max(1, view.renderZoom) * Screen.devicePixelRatio, 8192 / Math.max(1, longer));
                        return Qt.size(Math.round(view.natural.width * scale), Math.round(view.natural.height * scale));
                    }
                    if (longer > 8192)
                        return Qt.size(Math.round(view.natural.width * 8192 / longer), Math.round(view.natural.height * 8192 / longer));
                    return undefined;
                }
            }

            // The selection: a white line with black dashes crawling
            // along it, and a handle at each corner and side.
            Item {
                id: marquee
                visible: view.selected
                x: Math.round(view.selection.x * view.zoom)
                y: Math.round(view.selection.y * view.zoom)
                width: Math.round(view.selection.width * view.zoom)
                height: Math.round(view.selection.height * view.zoom)

                Shape {
                    anchors.fill: parent
                    ShapePath {
                        strokeColor: "white"
                        strokeWidth: 1
                        fillColor: "transparent"
                        startX: 0.5; startY: 0.5
                        PathLine { x: marquee.width - 0.5; y: 0.5 }
                        PathLine { x: marquee.width - 0.5; y: marquee.height - 0.5 }
                        PathLine { x: 0.5; y: marquee.height - 0.5 }
                        PathLine { x: 0.5; y: 0.5 }
                    }
                    ShapePath {
                        id: ants
                        strokeColor: "black"
                        strokeWidth: 1
                        fillColor: "transparent"
                        strokeStyle: ShapePath.DashLine
                        dashPattern: [4, 4]
                        startX: 0.5; startY: 0.5
                        PathLine { x: marquee.width - 0.5; y: 0.5 }
                        PathLine { x: marquee.width - 0.5; y: marquee.height - 0.5 }
                        PathLine { x: 0.5; y: marquee.height - 0.5 }
                        PathLine { x: 0.5; y: 0.5 }
                        NumberAnimation on dashOffset { running: marquee.visible; from: 8; to: 0; duration: 700; loops: Animation.Infinite }
                    }
                }
                Repeater {
                    model: hand.handles
                    Rectangle {
                        required property var modelData
                        x: modelData.fx * marquee.width - width / 2
                        y: modelData.fy * marquee.height - height / 2
                        width: 9
                        height: 9
                        radius: 4.5
                        color: Theme.accent.bg
                        border.width: 1
                        border.color: "white"
                    }
                }
            }
        }

        // The pointer over the ground and the picture: a press on the
        // picture begins a selection, on a handle reshapes the one there,
        // inside it moves it; a click anywhere else lets it go.
        MouseArea {
            id: hand
            width: flick.contentWidth
            height: flick.contentHeight
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton

            readonly property var handles: [
                { name: "nw", fx: 0, fy: 0 }, { name: "n", fx: 0.5, fy: 0 }, { name: "ne", fx: 1, fy: 0 }, { name: "e", fx: 1, fy: 0.5 },
                { name: "se", fx: 1, fy: 1 }, { name: "s", fx: 0.5, fy: 1 }, { name: "sw", fx: 0, fy: 1 }, { name: "w", fx: 0, fy: 0.5 },
            ]
            // What the press began: "new", "move", a handle's name, or "".
            property string doing: ""
            property string over: ""
            property point from
            property rect had
            property point pointer

            // The place in the picture's pixels, kept inside it.
            function at(x, y) {
                return Qt.point(View.clamp((x - slot.x) / view.zoom, 0, view.shown.width), View.clamp((y - slot.y) / view.zoom, 0, view.shown.height));
            }
            function onPicture(x, y) {
                return x >= slot.x && y >= slot.y && x <= slot.x + slot.width && y <= slot.y + slot.height;
            }
            // What a press here would begin.
            function hit(x, y) {
                if (!view.editable)
                    return "";
                if (view.selected) {
                    const left = slot.x + marquee.x, top = slot.y + marquee.y;
                    for (const handle of handles) {
                        if (Math.abs(x - (left + handle.fx * marquee.width)) <= 7 && Math.abs(y - (top + handle.fy * marquee.height)) <= 7)
                            return handle.name;
                    }
                    if (x >= left && y >= top && x <= left + marquee.width && y <= top + marquee.height)
                        return "move";
                }
                // From the ground too: the part begins at the picture's edge.
                return "new";
            }
            function drag(x, y) {
                const to = at(x, y);
                let x1 = had.x, y1 = had.y, x2 = had.x + had.width, y2 = had.y + had.height;
                if (doing === "new") {
                    x1 = from.x; y1 = from.y; x2 = to.x; y2 = to.y;
                } else if (doing === "move") {
                    const dx = View.clamp(to.x - from.x, -had.x, view.shown.width - x2);
                    const dy = View.clamp(to.y - from.y, -had.y, view.shown.height - y2);
                    x1 += dx; x2 += dx; y1 += dy; y2 += dy;
                } else {
                    if (doing.includes("w")) x1 = to.x;
                    if (doing.includes("e")) x2 = to.x;
                    if (doing.includes("n")) y1 = to.y;
                    if (doing.includes("s")) y2 = to.y;
                }
                const left = Math.round(Math.min(x1, x2)), top = Math.round(Math.min(y1, y2));
                view.selection = Qt.rect(left, top, Math.round(Math.max(x1, x2)) - left, Math.round(Math.max(y1, y2)) - top);
            }

            cursorShape: {
                const what = doing !== "" ? doing : over;
                if (what === "new") return pressed || onPicture(pointer.x, pointer.y) ? Qt.CrossCursor : Qt.ArrowCursor;
                if (what === "move") return pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor;
                if (what === "n" || what === "s") return Qt.SizeVerCursor;
                if (what === "e" || what === "w") return Qt.SizeHorCursor;
                if (what === "nw" || what === "se") return Qt.SizeFDiagCursor;
                if (what === "ne" || what === "sw") return Qt.SizeBDiagCursor;
                return Qt.ArrowCursor;
            }
            onPressed: (mouse) => {
                view.window.takeKeys();
                doing = hit(mouse.x, mouse.y);
                from = at(mouse.x, mouse.y);
                had = view.selection;
                pointer = Qt.point(mouse.x, mouse.y);
                if (doing === "" || doing === "new")
                    view.clearSelection();
            }
            onPositionChanged: (mouse) => {
                pointer = Qt.point(mouse.x, mouse.y);
                if (pressed && doing !== "")
                    drag(mouse.x, mouse.y);
                else if (!pressed)
                    over = hit(mouse.x, mouse.y);
            }
            onReleased: (mouse) => {
                if (!view.selected)
                    view.clearSelection();
                doing = "";
                over = hit(mouse.x, mouse.y);
            }
            onCanceled: doing = ""
            onExited: over = ""

            // How large the part is, by the pointer while it is drawn.
            Rectangle {
                visible: hand.pressed && hand.doing !== "" && hand.doing !== "move" && view.selected
                x: Math.min(hand.pointer.x + 14, hand.width - width - 4)
                y: Math.min(hand.pointer.y + 16, hand.height - height - 4)
                width: sized.implicitWidth + 12
                height: 20
                radius: 5
                color: "#d9202020"
                Label {
                    id: sized
                    anchors.centerIn: parent
                    text: view.selection.width + " × " + view.selection.height
                    style: Theme.text.caption
                    color: "white"
                }
            }
        }
    }

    PinchHandler {
        target: null
        onScaleChanged: (delta) => {
            view.fitting = "";
            view.setZoom(view.zoom * delta, centroid.position.x, centroid.position.y);
        }
    }
}
