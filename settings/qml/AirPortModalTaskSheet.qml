import QtQuick
import Ambrosia 1.0

// macOS 27.3 AirPort Utility.app AUGenericModalTaskSheetController.nib (440x91)
// Generic modal progress sheet with centered status title and full-width progress bar.
Item {
    id: root
    implicitWidth: 440
    implicitHeight: 91
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusText: "<NO LOC>"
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
        x: 17
        y: 20
        width: 406
        height: 17
        text: root.statusText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // macOS 27.3 large progress bar (18, 59, 404x8): nested 0.5pt rim + track + #aaaaaa cap
    Rectangle {
        x: 18
        y: 59
        width: 404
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
