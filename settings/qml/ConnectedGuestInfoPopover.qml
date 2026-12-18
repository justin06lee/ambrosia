// macOS 26 AirPort Utility Connected Guest Info popover (AUConnectedGuestInfoViewController-view-301x175).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 301
    implicitHeight: 175
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string titleText: "guest"
    property string clientName: ""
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
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    // 7 right-aligned detail rows ending at x=131.5
    Repeater {
        model: [
            { label: "name",             val: root.clientName,      y: 45 },
            { label: "IP address",       val: root.ipAddress,       y: 61 },
            { label: "hardware address", val: root.hardwareAddress, y: 77 },
            { label: "quality",          val: root.linkQuality,     y: 93 },
            { label: "data rate",        val: root.dataRate,        y: 109 },
            { label: "RSSI",             val: root.rssi,            y: 125 },
            { label: "PHY mode",         val: root.phyMode,         y: 141 }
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
                color: root.dark ? "#d1d1d1" : "#3e3e3e"
                renderType: Text.QtRendering
            }

            Text {
                x: 140
                width: 148
                elide: Text.ElideRight
                text: modelData.val
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.dark ? "#fafafa" : "#060606"
                renderType: Text.QtRendering
            }
        }
    }
}
