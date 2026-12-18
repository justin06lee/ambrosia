// SyncResetConfirmSheet.qml — macOS 26 Sync Services reset confirmation sheet
// Nib: SyncServicesUI.framework/Airbag-win-494x198 (494x198)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 494
    implicitHeight: 198
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal cancelClicked()
    signal resetClicked()

    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Rectangle {
        x: 316; y: 158; width: 82; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 398; y: 158; width: 82; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Reset"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.resetClicked() }
    }
}
