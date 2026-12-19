import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 443
    implicitHeight: 126
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    signal usePasswordRequested()
    signal cancelRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Use Password... button (223, 82, 120x24, r=6)
    Rectangle {
        x: 223; y: 82; width: 120; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Use Password..."; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.usePasswordRequested() }
    }

    // Cancel button (355, 82, 68x24, r=6)
    Rectangle {
        x: 355; y: 82; width: 68; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }
}
