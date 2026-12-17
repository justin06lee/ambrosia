import QtQuick
import Ambrosia

// Bluetooth custom passkey entry sheet, pixel-matched to macOS 26
// IOBluetoothUI.framework PairingPanel.nib (361×193 pt).
Rectangle {
    id: root

    implicitWidth: 361
    implicitHeight: 193
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string passkey: ""
    property bool canSubmit: passkey.length > 0

    signal cancelClicked()
    signal okClicked(string passkey)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disabledFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disabledInk: Theme.dark ? "#767676" : "#9c9c9c"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        x: 20; y: 20; width: 321; height: 16
        text: "Please enter a Passkey to use with this device"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 44; width: 321; height: 56
        text: "Passkeys are required to pair with a Bluetooth device.  The same passkey must be entered on the device as well as this computer. Most devices allow you to create your own Passkey, but some devices require a fixed one."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 37; y: 107; width: 305; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 7; y: 0; width: parent.width - 14; height: 24
            text: root.passkey; onTextChanged: root.passkey = text
            color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: TextInput.AlignVCenter
        }
    }

    Rectangle {
        x: 174; y: 150; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 258; y: 150; width: 83; height: 24; radius: 6; color: root.canSubmit ? root.ctrlFill : root.disabledFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.canSubmit ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canSubmit; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.okClicked(root.passkey) }
    }
}
