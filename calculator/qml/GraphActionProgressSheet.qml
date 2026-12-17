import QtQuick
import Ambrosia

// Grapher Action in Progress sheet, pixel-matched to macOS 26
// Grapher Action.nib (399×104 pt).
Rectangle {
    id: root

    implicitWidth: 399
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "Action in Progress…"
    property real progress: 0.0

    signal cancelClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color trackFill: Theme.dark ? "#303030" : "#e8e8e8"
    readonly property color trackBorder: Theme.dark ? "#383838" : "#d8d8d8"

    Text {
        x: 20; y: 20; width: 260; height: 16
        text: root.message; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Determinate progress bar (20,51 282×8, radius 4)
    Rectangle {
        x: 20; y: 51; width: 282; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5; border.color: root.trackBorder
        clip: true

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(282, Math.round(282 * root.progress)))
            height: 8; radius: 4
            color: "#aaaaaa"
        }
    }

    Rectangle {
        x: 308; y: 43; width: 71; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
}
