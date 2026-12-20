import QtQuick
import Ambrosia

// Bluetooth 6-Digit Pairing Passkey display, pixel-matched to macOS 27.3
// IOBluetoothUI.framework PasskeyDisplay.nib (239×48 pt).
Rectangle {
    id: root

    implicitWidth: 239
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string passkey: "123456"

    readonly property color digitInk: dark ? "#fbfbfb" : "#050505"

    Repeater {
        model: 6
        Text {
            x: 11 + index * 29; y: 6; width: 25; height: 36
            text: index < root.passkey.length ? root.passkey.charAt(index) : ""
            color: root.digitInk
            font.family: Theme.uiFont; font.pixelSize: 28; font.weight: Font.Bold
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
    }
}
