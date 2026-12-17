import QtQuick
import Ambrosia

// System Information profile generation progress sheet, pixel-matched to macOS 26
// System Information.app SPWindow.nib (360×128 pt).
Rectangle {
    id: root

    implicitWidth: 360
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "Preparing system profile\u2026"
    property real progress: 0.0

    signal cancelClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    Text {
        x: 20; y: 20; width: 320; height: 16
        text: root.message
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Regular progress bar (20,50 320×8, radius 4)
    Rectangle {
        x: 20; y: 50; width: 320; height: 8; radius: 4
        color: Theme.dark ? "#303030" : "#e8e8e8"
        border.width: 0.5
        border.color: Theme.dark ? "#383838" : "#d8d8d8"
        clip: true
        Rectangle {
            x: 0; y: 0; height: 8; radius: 4
            width: root.progress > 0 ? Math.max(8, Math.min(320, 320 * root.progress)) : 4
            color: root.progress > 0 ? "#0a84ff" : "#aaaaaa"
        }
    }

    Rectangle {
        x: 260; y: 84; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
}
