// macOS 27.3 Wireless Diagnostics not-connected pane (WDNotConnected-view-446x306).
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
        text: "Join the problematic Wi-Fi network now to collect additional\ndebugging information."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 64.5
        text: "If you are experiencing problems maintaining connectivity, you can\nchoose to monitor your Wi-Fi connection for problems after\nrunning diagnostics."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 124.5
        text: "Click 'Continue' after attempting to join the problematic Wi-\nFi network."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }
}
