import QtQuick
import Ambrosia

// Bluetooth remote device passkey prompt sheet, pixel-matched to macOS 27.3
// IOBluetoothUI.framework PasskeyPanel.nib (442×215 pt).
Rectangle {
    id: root

    implicitWidth: 442
    implicitHeight: 215
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string passkey: ""

    signal cancelClicked()
    signal continueClicked(string passkey)

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        x: 20; y: 20; width: 402; height: 64
        text: "The remote device requires a passkey in order to establish a secure connection. Please provide the passkey below and click Continue to complete the connection. Otherwise, click Cancel to reject the connection."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; wrapMode: Text.WordWrap
    }

    Text { x: 116.5; y: 96; width: 55.5; height: 16; text: "Passkey:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 179; y: 91; width: 146; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 8; y: 0; width: parent.width - 16; height: 26
            text: root.passkey; onTextChanged: root.passkey = text
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
        }
    }

    Text {
        x: 20; y: 124; width: 402; height: 28
        text: "If you're not sure what passkey to use, see the documentation that came with the device."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 238; y: 172; width: 86; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 336; y: 172; width: 86; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Continue"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked(root.passkey) }
    }
}
