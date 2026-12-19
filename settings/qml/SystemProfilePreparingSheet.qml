import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 350
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property string statusText: "Preparing system profile..."
    property real progress: 0.0
    signal cancelRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"
    readonly property color barBg: dk ? "#303030" : "#e8e8e8"
    readonly property color barBorder: dk ? "#383838" : "#d8d8d8"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 20; y: 21
        text: root.statusText
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }

    // Progress bar (20, 50, 310x8, r=4)
    Rectangle {
        x: 20; y: 50; width: 310; height: 8; radius: 4
        color: root.barBg; border.width: 0.5; border.color: root.barBorder
        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(parent.width, Math.round(root.progress * parent.width)))
            height: 8; radius: 4
            color: "#aaaaaa"
        }
    }

    // Cancel button (250, 84, 80x24, r=6)
    Rectangle {
        x: 250; y: 84; width: 80; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }
}
