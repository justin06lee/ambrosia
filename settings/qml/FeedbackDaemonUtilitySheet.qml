// FeedbackDaemonUtilitySheet.qml — macOS 27.3 Feedback Assistant privileged helper sheet
// Nib: Feedback Assistant.app/DebugPrivileged-win-230x92 (230x92)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 230
    implicitHeight: 92
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    signal makeReadyClicked()
    signal pingDaemonClicked()

    readonly property color btnInk: dark ? "#e5e5e5" : "#222222"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    Rectangle {
        x: 20; y: 20; width: 190; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Make Ready"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.makeReadyClicked() }
    }
    Rectangle {
        x: 20; y: 48; width: 190; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Ping Daemon"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.pingDaemonClicked() }
    }
}
