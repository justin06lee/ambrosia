import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 258
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property string statusText: "Authorizing..."
    property real progress: 0.0

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#fbfbfb" : "#050505"
    readonly property color barBg: dk ? "#303030" : "#e8e8e8"
    readonly property color barBorder: dk ? "#3a3a3a" : "#d5d5d5"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 23
        text: root.statusText
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Progress bar (18, 64, 222x8, r=4)
    Rectangle {
        x: 18; y: 64; width: 222; height: 8; radius: 4
        color: root.barBg; border.width: 0.5; border.color: root.barBorder
        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(parent.width, Math.round(root.progress * parent.width)))
            height: 8; radius: 4
            color: "#aaaaaa"
        }
    }
}
