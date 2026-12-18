// ProfileEnrollmentSheet.qml — macOS 26 Configuration Profiles enrollment confirmation sheet
// Nib: ConfigurationProfilesUI.framework/ADxE_EnrollmentSheet-win-480x146 (480x146)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 146
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal cancelClicked()
    signal continueClicked()

    readonly property color topFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color divColor: Theme.dark ? "#1a1a1a" : "#e6e6e6"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    // Upper enrollment content well
    Rectangle {
        x: 0; y: 0; width: 480; height: 81
        color: root.topFill
    }

    // Full-width divider
    Rectangle {
        x: 0; y: 81; width: 480; height: 1
        color: root.divColor
    }

    Rectangle {
        x: 302; y: 102; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 380; y: 102; width: 80; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.continueClicked() }
    }
}
