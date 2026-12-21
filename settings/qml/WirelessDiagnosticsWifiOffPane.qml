// macOS 27.3 Wireless Diagnostics Wi-Fi off pane (WDWiFiOff-view-446x306).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 306

    property bool dark: Theme.dark
    property alias isDark: root.dark

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 20.5
        text: "Turn on the Wi-Fi interface now to continue running diagnostics\ntests. Diagnostics tests will not be run unless the Wi-Fi interface is\nturned on."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 80.5
        text: "Alternatively, continue the assistant to gather information about\nyour system and create a diagnostics report."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 124.5
        text: "Click 'Continue' after turning on the Wi-Fi interface."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
