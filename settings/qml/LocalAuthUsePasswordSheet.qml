import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 443
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    signal usePasswordRequested()
    signal cancelRequested()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Use Password… button (223, 84, 120x24, r=6)
    Rectangle {
        x: 223; y: 84; width: 120; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Use Password\u2026"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.usePasswordRequested() }
    }

    // Cancel button (355, 84, 68x24, r=6)
    Rectangle {
        x: 355; y: 84; width: 68; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }
}
