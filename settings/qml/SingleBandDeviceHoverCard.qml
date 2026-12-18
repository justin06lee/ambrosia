// SingleBandDeviceHoverCard — Base station device info hover card (macOS 26 AUDeviceInfoHover-view-273x86).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 273
    implicitHeight: 86
    width: 273
    height: 86
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string modelName: ""
    property string ethernetMac: ""
    property string wifiMac: ""

    readonly property color keyInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color valInk: Theme.dark ? "#ffffff" : "#000000"

    Repeater {
        model: [
            { label: "model", value: root.modelName, yPos: 20 },
            { label: "ethernet", value: root.ethernetMac, yPos: 36 },
            { label: "wi-fi", value: root.wifiMac, yPos: 52 }
        ]

        delegate: Item {
            x: 0
            y: modelData.yPos
            width: root.width
            height: 14

            Text {
                x: 18
                y: 0
                width: 94
                height: 14
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.keyInk
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                x: 120
                y: 0
                width: 135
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
