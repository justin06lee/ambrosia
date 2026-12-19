import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 405
    implicitHeight: 319
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    signal cancelRequested()
    signal openSafariRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Cancel (192.5, 275, 90x24, r=6)
    Rectangle {
        x: 192.5; y: 275; width: 90; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    // Open Safari (289.5, 275, 95.5x24, r=6)
    Rectangle {
        x: 289.5; y: 275; width: 95.5; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Open Safari"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openSafariRequested() }
    }
}
