// BluetoothPasscodeOptionsSheet.qml — macOS 27.3 Bluetooth Passcode Options sheet
// Nib: BluetoothSetupAssistant.app/MainWindowController.nib (450x336)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 336
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    // 0 = auto, 1 = specific, 2 = none
    property int selectedMode: 0
    property alias passcode: codeInput.text
    signal cancelClicked()
    signal okClicked(int mode, string passcode)

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color radioInk: dark ? "#dedddd" : "#272727"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDotInk: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color fieldDisInk: dark ? "#5a5959" : "#bdbdbd"

    Text {
        x: 20; y: 20; width: 410
        text: "For most Bluetooth devices, we can automatically connect to the device. Some devices may use other passcode options. See the documentation that came with your Bluetooth device if you are having trouble connecting. The selected option may be ignored if the device is \"Simple Secure Pairing\" capable."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }

    // Option 0: Automatically generate a passcode
    Rectangle {
        x: 32; y: 118.5; width: 16; height: 16; radius: 8
        color: root.selectedMode === 0 ? root.radioOnFill : root.radioOffFill
        Rectangle {
            visible: root.selectedMode === 0
            anchors.centerIn: parent
            width: 5.5; height: 5.5; radius: 2.75
            color: root.radioDotInk
        }
    }
    Text {
        x: 54; y: 118.5; height: 16
        text: "Automatically generate a passcode"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.radioInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 30; y: 116; width: 280; height: 22
        onClicked: root.selectedMode = 0
    }
    Text {
        x: 62; y: 137; width: 368
        text: "Some Bluetooth devices use a passcode that is created automatically."
        font.family: Theme.uiFont; font.pixelSize: 10
        color: root.labelInk
        wrapMode: Text.WordWrap
    }

    // Option 1: Use a specific passcode
    Rectangle {
        x: 32; y: 177.5; width: 16; height: 16; radius: 8
        color: root.selectedMode === 1 ? root.radioOnFill : root.radioOffFill
        Rectangle {
            visible: root.selectedMode === 1
            anchors.centerIn: parent
            width: 5.5; height: 5.5; radius: 2.75
            color: root.radioDotInk
        }
    }
    Text {
        x: 54; y: 177.5; height: 16
        text: "Use a specific passcode:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.radioInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 30; y: 175; width: 250; height: 22
        onClicked: root.selectedMode = 1
    }

    Rectangle {
        x: 303; y: 170; width: 98; height: 26; radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            id: codeInput
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: "0000"
            enabled: root.selectedMode === 1
            font.family: Theme.uiFont; font.pixelSize: 13
            color: enabled ? root.labelInk : root.fieldDisInk
            clip: true
        }
    }
    Text {
        x: 62; y: 200; width: 368
        text: "Use this option if your Bluetooth device requires a specific passcode."
        font.family: Theme.uiFont; font.pixelSize: 10
        color: root.labelInk
        wrapMode: Text.WordWrap
    }

    // Option 2: Do not use a passcode
    Rectangle {
        x: 32; y: 236.5; width: 16; height: 16; radius: 8
        color: root.selectedMode === 2 ? root.radioOnFill : root.radioOffFill
        Rectangle {
            visible: root.selectedMode === 2
            anchors.centerIn: parent
            width: 5.5; height: 5.5; radius: 2.75
            color: root.radioDotInk
        }
    }
    Text {
        x: 54; y: 236.5; height: 16
        text: "Do not use a passcode with this device"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.radioInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 30; y: 234; width: 300; height: 22
        onClicked: root.selectedMode = 2
    }
    Text {
        x: 62; y: 259; width: 368
        text: "Most Bluetooth devices require that you use a passcode. Some Bluetooth devices, such as certain Bluetooth printers, do not require a passcode."
        font.family: Theme.uiFont; font.pixelSize: 10
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }

    Rectangle {
        x: 286; y: 293; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 364; y: 293; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked(root.selectedMode, root.passcode) }
    }
}
