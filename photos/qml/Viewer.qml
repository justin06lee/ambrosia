import QtQuick
import QtQuick.Window
import Ambrosia
import Photos
import "photos.mjs" as Logic

// One picture large, over the grid: as large as fits under the bar (never
// larger than it is), then zoomed by the bar's slider, a pinch, Command
// and the wheel, or Z (to its true size and back) and moved by a drag.
// The arrows show the one before and after; Escape, Space or two clicks
// go back. Dragged while it is not zoomed, the picture goes out of the
// window as from the grid. A kept thumbnail shows at once and the picture itself over it
// when it has been read.
Item {
    id: viewer

    required property var window
    required property var shelf
    readonly property int row: window.showing
    // The picture open: { path, key, stamp, width, height, favorite, … }.
    // Kept while the view fades out.
    property var photo: ({})
    readonly property real ratio: Screen.devicePixelRatio
    readonly property real wide: (photo.width ?? 0) > 0 ? photo.width : quick.implicitWidth * ratio
    readonly property real tall: (photo.height ?? 0) > 0 ? photo.height : quick.implicitHeight * ratio
    // Fitted, in the screen's pixels; shown in the window's points.
    readonly property var fitted: Logic.fit(wide, tall, flick.width * ratio, flick.height * ratio)
    readonly property real fitWidth: fitted.width / ratio
    readonly property real fitHeight: fitted.height / ratio
    // The zoom at which a pixel of the picture is a pixel of the screen,
    // and the most the slider gives.
    readonly property real actual: fitted.width > 0 ? Math.max(1, wide / fitted.width) : 1
    readonly property real most: Math.max(4, actual * 2)
    property real zoom: 1
    readonly property real place: Logic.placeOf(zoom, most)

    function refresh() {
        if (row >= 0)
            photo = shelf.get(row);
    }
    onRowChanged: {
        refresh();
        zoom = 1;
    }
    onVisibleChanged: if (!visible) photo = ({})
    Connections {
        target: viewer.shelf
        function onRefilled() { viewer.refresh(); }
        function onDataChanged() { viewer.refresh(); }
    }

    // Zooms about a point of the view (its middle, unless said).
    function zoomTo(next, px, py) {
        const to = Math.max(1, Math.min(most, next));
        if (fitWidth <= 0 || to === zoom)
            return;
        const x = px ?? flick.width / 2, y = py ?? flick.height / 2;
        const w0 = fitWidth * zoom, h0 = fitHeight * zoom;
        const fx = (flick.contentX + x - Math.max(0, (flick.width - w0) / 2)) / w0;
        const fy = (flick.contentY + y - Math.max(0, (flick.height - h0) / 2)) / h0;
        zoom = to;
        const w1 = fitWidth * to, h1 = fitHeight * to;
        flick.contentX = Math.max(0, Math.min(Math.max(0, w1 - flick.width), fx * w1 + Math.max(0, (flick.width - w1) / 2) - x));
        flick.contentY = Math.max(0, Math.min(Math.max(0, h1 - flick.height), fy * h1 + Math.max(0, (flick.height - h1) / 2) - y));
    }
    function zoomBy(factor) {
        zoomTo(zoom * factor);
    }
    function setPlace(place) {
        zoomTo(Logic.zoomAt(place, most));
    }
    // Z: to the picture's true size (twice, for one that already fits at
    // it), and back.
    function toggleActual() {
        zoomTo(zoom > 1.01 ? 1 : actual > 1.05 ? actual : 2);
    }

    Rectangle { anchors.fill: parent; color: Look.ground }

    Flickable {
        id: flick
        y: Look.toolbar
        width: parent.width
        height: parent.height - y
        contentWidth: Math.max(width, viewer.fitWidth * viewer.zoom)
        contentHeight: Math.max(height, viewer.fitHeight * viewer.zoom)
        boundsBehavior: Flickable.StopAtBounds
        interactive: viewer.zoom > 1
        clip: true

        Item {
            id: picture
            x: Math.round(Math.max(0, (flick.width - width) / 2))
            y: Math.round(Math.max(0, (flick.height - height) / 2))
            width: viewer.fitWidth * viewer.zoom
            height: viewer.fitHeight * viewer.zoom

            Image {
                id: quick
                anchors.fill: parent
                source: viewer.photo.key !== undefined ? "image://photo/1024/" + viewer.photo.key : ""
                asynchronous: true
                fillMode: Image.PreserveAspectFit
            }
            Image {
                id: whole
                anchors.fill: parent
                source: viewer.photo.key !== undefined ? "image://photo/0/" + viewer.photo.key : ""
                // (No picture is drawn from more than this.)
                sourceSize: Qt.size(8192, 8192)
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                mipmap: true
                opacity: status === Image.Ready ? 1 : 0
            }
        }
    }

    PinchHandler {
        target: null
        onScaleChanged: (delta) => viewer.zoomTo(viewer.zoom * delta, centroid.position.x, centroid.position.y - Look.toolbar)
    }
    WheelHandler {
        acceptedModifiers: Qt.ControlModifier
        onWheel: (event) => viewer.zoomTo(viewer.zoom * Math.pow(1.002, event.angleDelta.y), point.position.x, point.position.y - Look.toolbar)
    }
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onDoubleTapped: viewer.window.closeViewer()
    }
    DragHandler {
        target: null
        enabled: viewer.zoom <= 1
        onActiveChanged: {
            if (active)
                viewer.window.startDrag(viewer.row);
            else
                viewer.window.dragWanted = false;
        }
    }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: viewer.window.menuAt(viewer.row)
    }
}
