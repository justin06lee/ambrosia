import QtQuick
import Ambrosia

// Bluetooth Custom Passkey sheet, pixel-matched to macOS 27.3
// IOBluetoothUI.framework PairingPanel.nib (361×193 pt).
Rectangle {
    id: root

    implicitWidth: 361
    implicitHeight: 193
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string passkey: ""
    property bool canConfirm: passkey.length > 0

    signal cancelClicked()
    signal okClicked(string key)

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6f6f6f" : "#a6a6a6"
    readonly property color fieldBg: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Text {
        x: 18; y: 20; width: 325; height: 16
        text: "Please enter a Passkey to use with this device"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 44; width: 325; height: 56
        text: "Passkeys are required to pair with a Bluetooth device.  The same passkey must be entered on the device as well as this computer. Most devices allow you to create your own Passkey, but some devices require a fixed one."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        lineHeight: 14; lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 37; y: 107; width: 305; height: 24; radius: 6; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 303; height: 22; radius: 5; color: root.fieldBg
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                text: root.passkey; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 11
                onTextEdited: root.passkey = text
            }
        }
    }

    Rectangle {
        x: 174; y: 150; width: 72; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 258; y: 150; width: 83; height: 24; radius: 6
        color: root.canConfirm ? root.btnFill : root.disFill
        Text {
            anchors.centerIn: parent; text: "OK"
            color: root.canConfirm ? root.btnInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
        }
        MouseArea { enabled: root.canConfirm; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked(root.passkey) }
    }
}
