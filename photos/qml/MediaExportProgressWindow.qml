import QtQuick
import Ambrosia

// AVKit Media Export Progress sheet, pixel-matched to macOS 27.3
// AVKit.framework AVExportProgressWindow.nib (350×86 pt).
Rectangle {
    id: root

    implicitWidth: 350
    implicitHeight: 86
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property real progress: 0.0
    property string statusText: ""

    signal cancelClicked()

    readonly property color trackFill: Theme.dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: Theme.dark ? "#454444" : "#e5e5e5"
    readonly property color btnFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

    // Determinate progress bar (20,14 310×20 -> 8pt bar centered at y=20)
    Rectangle {
        x: 20; y: 20; width: 310; height: 8; radius: 4
        color: root.trackFill; border.width: 0.5; border.color: root.trackBorder
        clip: true
        Rectangle {
            x: 0; y: 0; width: Math.max(4, parent.width * Math.min(1, Math.max(0, root.progress))); height: 8; radius: 4
            color: root.progress > 0 ? "#0088ff" : "#aaaaaa"
        }
    }

    Text {
        x: 18; y: 47; width: 240; height: 16
        text: root.statusText; color: Theme.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 264; y: 43; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
}
