// AppletProgressSheet.qml — macOS 27.3 Golden Gate Script Applet progress bar sheet
// Nib: AppleScript.framework/AppletProgress.nib (404x106)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 404
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property real progress: 0.0
    signal stopClicked()

    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: "#aaaaaa"

    // Progress bar track (x: 20..315.5, y: 70, h: 8, 0.5pt rim)
    Rectangle {
        x: 20; y: 70; width: 295.5; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.round(parent.width * Math.max(0, Math.min(1, root.progress))))
            height: parent.height
            radius: 4
            color: root.barFill
        }
    }

    // Stop button
    Rectangle {
        x: 331.5; y: 62; width: 52.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Stop"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.stopClicked() }
    }
}
