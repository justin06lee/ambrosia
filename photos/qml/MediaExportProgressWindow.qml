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
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property real progress: 0.0
    property string statusText: ""

    signal cancelClicked()

    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    // Determinate progress bar (20,14 310×20 -> 8pt bar centered at y=20)
    Rectangle {
        x: 20; y: 20; width: 310; height: 8; radius: 4
        color: root.trackBorder
        clip: true
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.trackFill
        }
        Rectangle {
            x: 0; y: 0; width: Math.max(4, parent.width * Math.min(1, Math.max(0, root.progress))); height: 8; radius: 4
            color: root.progress > 0 ? "#017aff" : "#aaaaaa"
        }
    }

    Text {
        x: 20; y: 47; width: 240; height: 16
        text: root.statusText; color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 264; y: 43; width: 66; height: 24; radius: 7; color: root.btnFill
        Text {
            anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
}
