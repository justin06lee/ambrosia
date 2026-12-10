import QtQuick
import Ambrosia
import Photos

// What goes with the pointer while pictures are dragged out of the
// window: the one the drag began on, 96 on its longer side, two more of
// the chosen askew behind it, and how many there are on a red disc at its
// corner. It lies behind everything in the window and is never seen
// there: it is drawn to a picture for the drag (PhotosWindow.startDrag).
Item {
    id: carried

    // The picture on top ({ key, ratio }), the keys of those behind it,
    // how many are dragged; the thumbnails as the grid asks for them (the
    // one on top is then in hand already).
    property var front: ({})
    property var under: []
    property int count: 0
    property int tier: 256
    property int pixels: 256
    readonly property real ratio: (front.ratio ?? 1) > 0 ? (front.ratio ?? 1) : 1
    readonly property int wide: Math.round(ratio >= 1 ? 96 : 96 * ratio)
    readonly property int tall: Math.round(ratio >= 1 ? 96 / ratio : 96)
    readonly property int edge: 16
    // The one on top has been read (or can't be).
    readonly property bool ready: face.status === Image.Ready || face.status === Image.Error

    width: wide + 2 * edge
    height: tall + 2 * edge

    component Leaf: Rectangle {
        property string key: ""
        property alias status: picture.status
        x: carried.edge
        y: carried.edge
        width: carried.wide
        height: carried.tall
        color: Look.tile
        antialiasing: true
        Image {
            id: picture
            anchors.fill: parent
            source: parent.key !== "" ? "image://photo/" + carried.tier + "/" + parent.key : ""
            sourceSize: Qt.size(carried.pixels, carried.pixels)
            fillMode: Image.PreserveAspectCrop
            clip: true
        }
    }

    Repeater {
        model: carried.under
        Leaf {
            required property var modelData
            required property int index
            key: modelData
            rotation: index === 0 ? -6 : 5
        }
    }
    Leaf {
        id: face
        key: carried.front.key ?? ""
    }
    Rectangle {
        visible: carried.count > 1
        x: Math.min(carried.width - width, carried.edge + carried.wide - width / 2 - 3)
        y: Math.max(0, carried.edge - height / 2 + 3)
        width: Math.max(22, number.implicitWidth + 12)
        height: 22
        radius: 11
        color: Look.red
        Label {
            id: number
            anchors.centerIn: parent
            text: carried.count
            font.pixelSize: 12
            font.weight: 600
            color: "white"
        }
    }
}
