// macOS 27.3 AirPort Utility Connected Guest IP Info popover (AUConnectedGuestInfoViewController_IP, 252×158 pt).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 252
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string titleText: "guest"
    property string ipAddress: ""
    property string hardwareAddress: ""
    property string linkQuality: ""
    property string dataRate: ""
    property string rssi: ""
    property string phyMode: ""

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 22
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    // 6 right-aligned detail rows ending at x=131.5
    Repeater {
        model: [
            { label: "IP address",       val: root.ipAddress,       y: 45 },
            { label: "hardware address", val: root.hardwareAddress, y: 61 },
            { label: "quality",          val: root.linkQuality,     y: 77 },
            { label: "data rate",        val: root.dataRate,        y: 93 },
            { label: "RSSI",             val: root.rssi,            y: 109 },
            { label: "PHY mode",         val: root.phyMode,         y: 125 }
        ]

        Item {
            x: 0
            y: modelData.y
            width: root.width
            height: 16

            Text {
                x: 16
                width: 116
                horizontalAlignment: Text.AlignRight
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#dad9d9" : "#515151"
                renderType: Text.NativeRendering
            }

            Text {
                x: 140
                width: 100
                elide: Text.ElideRight
                text: modelData.val
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#fbfbfb" : "#050505"
                renderType: Text.NativeRendering
            }
        }
    }
}
