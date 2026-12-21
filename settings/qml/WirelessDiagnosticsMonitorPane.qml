import QtQuick
import Ambrosia

// Wireless Diagnostics Wi-Fi Monitor pane (WDMonitor, 446x306).
// Pixel-matched against macOS 27.3 Wireless Diagnostics.app (WDMonitor.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 446
    implicitHeight: 306
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: "Monitoring your Wi-Fi connection..."
    property string activeSinceText: "Active since 12/8/12, 4:33 PM"

    readonly property color labelText: dark ? "#fafafa" : "#060606"

    Text {
        x: 20; y: 20; width: 396
        text: "Wireless Diagnostics is monitoring your wireless connection for connectivity failures. You will be notified when a failure has been detected."
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Text {
        x: 20; y: 80; width: 396
        text: "You may click 'Continue' to stop monitoring and move on to the next screen."
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Text {
        x: 40; y: 152; width: 370
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Text {
        x: 40; y: 203; width: 370
        text: root.activeSinceText
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText
    }
}
