// SingleBandDeviceHoverCard — Base station device info hover card (macOS 27.3 AirPort Utility.app/AUDeviceInfoHover, 273x86).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 273
    implicitHeight: 86
    width: 273
    height: 86
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string modelName: ""
    property string ethernetMac: ""
    property string wifiMac: ""

    readonly property color keyInk: dark ? "#dad9d9" : "#515151"
    readonly property color valInk: dark ? "#fbfbfb" : "#050505"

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
                renderType: Text.QtRendering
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
                renderType: Text.QtRendering
            }
        }
    }
}
