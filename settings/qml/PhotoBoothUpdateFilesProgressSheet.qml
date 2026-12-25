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

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color barBg: dark ? "#303030" : "#e8e8e8"
    readonly property color barBorder: dark ? "#383838" : "#d8d8d8"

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
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Bold
        renderType: Text.NativeRendering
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
        clip: true

        Rectangle {
            x: root.progress > 0.0 ? 0 : -4
            y: 0
            width: root.progress > 0.0 ? Math.max(8, Math.min(parent.width, Math.round(root.progress * parent.width))) : 8
            height: 8
            radius: 4
            color: root.progress > 0.0 ? "#0a84ff" : (root.dark ? "#6e6c6c" : "#a8a8a8")
        }
    }
}
