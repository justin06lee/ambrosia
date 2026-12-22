import QtQuick
import Ambrosia 1.0

// macOS 27.3 Setup Assistant.app CapturingSysdiagnose.nib (354x107)
// Compact progress sheet displayed while capturing system diagnostics.
Item {
    id: root
    implicitWidth: 354
    implicitHeight: 107
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusText: "Label"
    property real progress: 0.0

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color barRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color barFill: "#aaaaaa"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 20
        y: 20
        width: 314
        height: 16
        text: root.statusText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // macOS 27.3 large progress bar (77, 72.5, 200x8)
    Rectangle {
        x: 77
        y: 72.5
        width: 200
        height: 8
        radius: 4
        color: root.barRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.barTrack
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, parent.width * Math.max(0, Math.min(1, root.progress)))
                height: parent.height
                radius: 3.5
                color: root.barFill
            }
        }
    }
}
