import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property real progress: 0.0
    property string titleText: "Photo Booth needs to update your existing files"

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color barBg: dk ? "#303030" : "#e8e8e8"
    readonly property color barBorder: dk ? "#383838" : "#d8d8d8"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 91
        y: 21
        text: root.titleText
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    // Progress bar (91.5, 59, 368.5x8, r=4)
    Rectangle {
        x: 91.5
        y: 59
        width: 368.5
        height: 8
        radius: 4
        color: root.barBg
        border.width: 0.5
        border.color: root.barBorder

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.min(parent.width, Math.round(root.progress * parent.width)))
            height: 8
            radius: 4
            color: "#aaaaaa"
        }
    }
}
