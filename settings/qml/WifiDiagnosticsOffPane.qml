import QtQuick
import Ambrosia

// Wireless Diagnostics Wi-Fi interface turned off pane (WDWiFiOff, 446x306).
// Pixel-matched against macOS 26 Wireless Diagnostics.app (WDWiFiOff.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 446
    implicitHeight: 306
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark

    readonly property color labelText: dark ? "#ffffff" : "#000000"

    Text {
        x: 18
        y: 20
        width: 410
        wrapMode: Text.WordWrap
        text: "Turn on the Wi-Fi interface now to continue running diagnostics\ntests. Diagnostics tests will not be run unless the Wi-Fi interface is\nturned on."
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Text {
        x: 18
        y: 80
        width: 410
        wrapMode: Text.WordWrap
        text: "Alternatively, continue the assistant to gather information about\nyour system and create a diagnostics report."
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Text {
        x: 18
        y: 124
        width: 410
        text: "Click 'Continue' after turning on the Wi-Fi interface."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
}
