// SwitchReassignBar.qml — macOS 27.3 Accessibility Switch Device Reassign button bar
// Nib: AccessibilitySettingsExtension.appex/UAPDeviceAssignmentWindowController-view-290x64 (290x64)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 290
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    signal reassignClicked()
    signal cancelClicked()
    signal doneClicked()

    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        x: 45.5; y: 20; width: 78.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Reassign"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.reassignClicked() }
    }
    Rectangle {
        x: 136; y: 20; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 214; y: 20; width: 56; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Done"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
