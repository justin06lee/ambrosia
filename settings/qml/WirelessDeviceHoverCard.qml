// WirelessDeviceHoverCard — Dual-band wireless base station hover info card (macOS 26 AUDeviceInfoHover_SDB-view-327x102).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 327
    implicitHeight: 102
    width: 327
    height: 102
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string modelName: ""
    property string ethernetMac: ""
    property string wifi24Mac: ""
    property string wifi5Mac: ""

    readonly property color keyInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color valInk: Theme.dark ? "#ffffff" : "#000000"

    Repeater {
        model: [
            { label: "model", value: root.modelName, yPos: 20 },
            { label: "ethernet", value: root.ethernetMac, yPos: 36 },
            { label: "wi-fi (2.4GHz)", value: root.wifi24Mac, yPos: 52 },
            { label: "wi-fi (5GHz)", value: root.wifi5Mac, yPos: 68 }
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
                width: 189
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
