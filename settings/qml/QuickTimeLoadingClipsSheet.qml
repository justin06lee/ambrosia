import QtQuick
import Ambrosia

// QuickTime Player Loading Clips progress sheet (MGClipLoadingWindow-win-350x75, 350x75).
// Pixel-matched against macOS 27.3 QuickTime Player.app (MGClipLoadingWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 350
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string titleText: "Loading Clips..."
    property real progress: 0.0

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: "#aaaaaa"

    Text {
        x: 20; y: 11; width: 310
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    Rectangle {
        x: 20; y: 41; width: 310; height: 8; radius: 4
        color: root.trackRim

        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 3.5
            color: root.trackFill
        }

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(310, Math.round(310 * root.progress)))
            height: 8; radius: 4
            color: root.barFill
        }
    }
}
