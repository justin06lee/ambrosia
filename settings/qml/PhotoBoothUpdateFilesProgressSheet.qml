import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property real progress: 0.0
    property string titleText: "Photo Booth needs to update your existing files"

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color barBg: dark ? "#353333" : "#f0f0f0"
    readonly property color barBorder: dark ? "#3d3b3b" : "#dfdfdf"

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

    // Progress bar (92, 59, 368x8, r=4)
    Rectangle {
        x: 92
        y: 59
        width: 368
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
