// RecoveryContactsPromptPane.qml — iCloud Account Recovery Contacts management prompt pane
// Nib: AOSUI.framework/AOSUIWalrusAccountContactsViewController-view-420x240 (420x240)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 420
    implicitHeight: 240
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal manageContactsClicked()
    signal cancelClicked()
    signal continueClicked()

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color linkBlue: dark ? "#0091ff" : "#0088ff"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 22; y: 200
        text: "Manage Recovery Contacts"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.linkBlue
        MouseArea { anchors.fill: parent; onClicked: root.manageContactsClicked() }
    }

    Rectangle {
        x: 247.5; y: 196; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 321.5; y: 196; width: 78.5; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Continue"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.continueClicked() }
    }
}
