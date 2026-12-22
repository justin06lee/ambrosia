import QtQuick
import Ambrosia

// Grapher Action in Progress sheet, pixel-matched to macOS 27.3
// Grapher Action.nib (399×104 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 399
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string message: "Action in Progress..."
    property real progress: 0.0
    property bool activeControls: true

    signal cancelClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"

    Text {
        x: 20; y: 20; width: 260; height: 16
        text: root.message; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Determinate progress bar (20,51 282×8, radius 4)
    Rectangle {
        x: 20; y: 51; width: 282; height: 8; radius: 4
        color: root.trackBorder
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 3.5
            color: root.trackFill
            clip: true

            Rectangle {
                x: 0; y: 0
                width: Math.max(4, Math.min(parent.width, Math.round(parent.width * root.progress)))
                height: parent.height; radius: 3.5
                color: (root.activeControls && root.progress > 0) ? Theme.accent.bg : "#aaaaaa"
            }
        }
    }

    Rectangle {
        x: 308; y: 43; width: 71; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
}
