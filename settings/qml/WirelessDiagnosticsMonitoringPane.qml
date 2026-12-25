// macOS 27.3 Wireless Diagnostics monitoring status pane (WDMonitor-view-446x306).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 306

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string statusText: "Monitoring your Wi-Fi connection..."
    property string activeSinceText: "Active since 12/8/12, 4:33 PM"

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 20.5
        text: "Wireless Diagnostics is monitoring your wireless connection for\nconnectivity failures. You will be notified when a failure has been\ndetected."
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
        y: 80.5
        text: "You may click 'Continue' to stop monitoring and move on to the\nnext screen."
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
        x: 40
        y: 152.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 40
        y: 203.5
        text: root.activeSinceText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }
}
