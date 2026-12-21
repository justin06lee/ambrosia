import QtQuick
import Ambrosia

// Wireless Diagnostics Not Connected instructions pane, pixel-matched to macOS 27.3 Golden Gate
// Wireless Diagnostics.app WDNotConnected.nib (446×306 pt).
Rectangle {
    id: root

    implicitWidth: 446
    implicitHeight: 306
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    readonly property color labelInk: dark ? "#fafafa" : "#060606"

    Text {
        x: 18; y: 20; width: 410; height: 32
        text: "Join the problematic Wi-Fi network now to collect additional debugging information."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    Text {
        x: 18; y: 64; width: 410; height: 48
        text: "If you are experiencing problems maintaining connectivity, you can choose to monitor your Wi-Fi connection for problems after running diagnostics."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    Text {
        x: 18; y: 124; width: 410; height: 32
        text: "Click 'Continue' after attempting to join the problematic Wi-Fi network."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }
}
