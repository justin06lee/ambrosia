import QtQuick
import Ambrosia

// Bluetooth Passkey Entry sheet, pixel-matched to macOS 26
// IOBluetoothUI.framework PasskeyPanel.nib (442×215 pt).
Rectangle {
    id: root

    implicitWidth: 442
    implicitHeight: 215
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string passkey: ""

    signal cancelClicked()
    signal continueClicked(string key)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        x: 18; y: 20; width: 406; height: 64
        text: "The remote device requires a passkey in order to establish a secure connection. Please provide the passkey below and click Continue to complete the connection. Otherwise, click Cancel to reject the connection."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    Text {
        x: 116.5; y: 96; width: 57.5; height: 16
        text: "Passkey:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 179; y: 91; width: 146; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 144; height: 24; radius: 6; color: root.fieldBg
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                text: root.passkey; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                onTextEdited: root.passkey = text
            }
        }
    }

    Text {
        x: 18; y: 124; width: 406; height: 28
        text: "If you're not sure what passkey to use, see the documentation that came with the device."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 238; y: 172; width: 86; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 336; y: 172; width: 86; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Continue"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked(root.passkey) }
    }
}
