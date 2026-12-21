import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 350
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string statusText: "Preparing system profile\u2026"
    property real progress: 0.0
    signal cancelRequested()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color barBg: dark ? "#353333" : "#f0f0f0"
    readonly property color barBorder: dark ? "#3d3b3b" : "#dfdfdf"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 20; y: 21
        text: root.statusText
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }

    // Progress bar (20, 50, 310x8, r=4)
    Rectangle {
        x: 20; y: 50; width: 310; height: 8; radius: 4
        color: root.barBorder
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 3.5
            color: root.barBg
            clip: true
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, Math.min(parent.width, Math.round(root.progress * parent.width)))
                height: parent.height; radius: 3.5
                color: "#aaaaaa"
            }
        }
    }

    // Cancel button (250, 84, 80x24, r=6)
    Rectangle {
        x: 250; y: 84; width: 80; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }
}
