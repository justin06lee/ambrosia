// ConnectedClientIpHoverCard — Wi-Fi connected client IP detail popover card (macOS 26 AUConnectedClientInfoViewController_IP-view-253x134).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 253
    implicitHeight: 134
    width: 253
    height: 134
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string ipAddress: ""
    property string hardwareAddress: ""
    property string quality: ""
    property string dataRate: ""
    property string rssi: ""
    property string phyMode: ""

    readonly property color keyInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color valInk: Theme.dark ? "#ffffff" : "#000000"

    Repeater {
        model: [
            { label: "IP address", value: root.ipAddress, yPos: 20 },
            { label: "hardware address", value: root.hardwareAddress, yPos: 36 },
            { label: "quality", value: root.quality, yPos: 52 },
            { label: "data rate", value: root.dataRate, yPos: 68 },
            { label: "RSSI", value: root.rssi, yPos: 84 },
            { label: "PHY mode", value: root.phyMode, yPos: 100 }
        ]

        delegate: Item {
            x: 0
            y: modelData.yPos
            width: root.width
            height: 14

            Text {
                x: 18
                y: 0
                width: 114
                height: 14
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.keyInk
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                x: 140
                y: 0
                width: 95
                height: 14
                text: modelData.value
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.valInk
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
    }
}
