import QtQuick
import Ambrosia

// Bluetooth 6-Digit Pairing Passkey display, pixel-matched to macOS 26
// IOBluetoothUI.framework PasskeyDisplay.nib (239×48 pt).
Rectangle {
    id: root

    implicitWidth: 239
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string passkey: "123456"

    readonly property color digitInk: Theme.dark ? "#fafafa" : "#060606"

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
