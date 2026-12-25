// SingleBandDeviceHoverCard — Base station device info hover card (macOS 27.3 AirPort Utility.app/AUDeviceInfoHover, 273x86).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 273
    implicitHeight: 86
    width: 273
    height: 86
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string modelName: ""
    property string ethernetMac: ""
    property string wifiMac: ""

    readonly property color keyInk: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color valInk: dark ? "#fbfbfb" : "#050505"

    Repeater {
        model: [
            { label: "model", value: root.modelName, yPos: 19.5 },
            { label: "ethernet", value: root.ethernetMac, yPos: 35.5 },
            { label: "wi-fi", value: root.wifiMac, yPos: 51.5 }
        ]

        delegate: Item {
            x: 0
            y: modelData.yPos
            width: root.width
            height: 15

            Text {
                x: 18
                y: 0
                width: 93
                height: 15
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.letterSpacing: Theme.trackingFor(12)
                color: root.keyInk
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                x: 120
                y: 0
                width: 135
                height: 15
                text: modelData.value
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.letterSpacing: Theme.trackingFor(12)
                color: root.valInk
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
    }
}
