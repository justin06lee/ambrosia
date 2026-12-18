// EraseTimeMachineBackupSheet.qml — Erase Assistant latest Time Machine backup confirmation sheet
// Nib: DeauthorizationKit.framework/DKTimeMachineBackupWindowController-win-480x104 (480x104)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal continueClicked()

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color labelBold: dark ? "#fafafa" : "#060606"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 93; y: 20
        text: "Latest Backup:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelBold
    }

    Rectangle {
        x: 377; y: 62; width: 83; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.continueClicked() }
    }
}
