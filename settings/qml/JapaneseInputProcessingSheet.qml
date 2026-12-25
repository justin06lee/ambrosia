// macOS 27.3 Golden Gate Japanese Input Method processing progress sheet — pixel-matched to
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

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string statusText: "Now processing..."
    property real progress: 0.0

    signal cancelRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 21
        y: 20.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: track
        x: 20
        y: 52
        width: 297
        height: 8
        radius: 4
        color: root.dark ? "#353333" : "#f0f0f0"
        border.width: 0.5
        border.color: root.dark ? "#3d3b3b" : "#dfdfdf"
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
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelRequested()
        }
    }
}
