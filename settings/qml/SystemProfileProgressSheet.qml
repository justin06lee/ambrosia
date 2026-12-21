import QtQuick
import Ambrosia

// System Information profile generation progress sheet, pixel-matched to macOS 27.3
// System Information.app SPWindow.nib (350×128 pt).
Rectangle {
    id: root

    implicitWidth: 350
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: "Preparing system profile\u2026"
    property real progress: 0.0

    signal cancelClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color barBg: dark ? "#353333" : "#f0f0f0"
    readonly property color barBorder: dark ? "#3d3b3b" : "#dfdfdf"

    Text {
        x: 20; y: 20; width: 310; height: 16
        text: root.message
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Regular progress bar (20,50 310×8, radius 4)
    Rectangle {
        x: 20; y: 50; width: 310; height: 8; radius: 4
        color: root.barBorder
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 3.5
            color: root.barBg
            clip: true
            Rectangle {
                x: 0; y: 0; height: parent.height; radius: 3.5
                width: root.progress > 0 ? Math.max(8, Math.min(parent.width, parent.width * root.progress)) : 4
                color: root.progress > 0 ? "#0a84ff" : "#aaaaaa"
            }
        }
    }

    Rectangle {
        x: 250; y: 84; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
}
