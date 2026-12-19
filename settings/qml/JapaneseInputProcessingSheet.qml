// macOS 26 Japanese Input Method processing progress sheet — pixel-matched to
// JIMPrefPane-win-337x131 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 337
    implicitHeight: 131
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string statusText: "Now processing..."
    property real progress: 0.0

    signal cancelRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 21
        y: 20.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        id: track
        x: 20
        y: 52
        width: 297
        height: 8
        radius: 4
        color: root.dk ? "#303030" : "#e8e8e8"
        border.width: 0.5
        border.color: root.dk ? "#383838" : "#d8d8d8"
        clip: true

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.min(parent.width, Math.round(root.progress * parent.width)))
            height: parent.height
            radius: 4
            color: "#aaaaaa"
        }
    }

    Rectangle {
        x: 229
        y: 87
        width: 88
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d5d5d5")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelRequested()
        }
    }
}
