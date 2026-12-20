// ConnectedClientMacHoverCard — Wi-Fi connected client MAC detail popover card (macOS 27.3 AUConnectedClientInfoViewController_MAC, 253×118 pt).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 253
    implicitHeight: 118
    width: 253
    height: 118
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string hardwareAddress: ""
    property string quality: ""
    property string dataRate: ""
    property string rssi: ""
    property string phyMode: ""

    readonly property color keyInk: dark ? "#dad9d9" : "#515151"
    readonly property color valInk: dark ? "#fbfbfb" : "#050505"

    Repeater {
        model: [
            { label: "hardware address", value: root.hardwareAddress, yPos: 20 },
            { label: "quality", value: root.quality, yPos: 36 },
            { label: "data rate", value: root.dataRate, yPos: 52 },
            { label: "RSSI", value: root.rssi, yPos: 68 },
            { label: "PHY mode", value: root.phyMode, yPos: 84 }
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
