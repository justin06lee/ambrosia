// WirelessDeviceHoverCard — Dual-band wireless base station hover info card (macOS 27.3 AUDeviceInfoHover_SDB-view-327x102).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 327
    implicitHeight: 102
    width: 327
    height: 102
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string modelName: ""
    property string ethernetMac: ""
    property string wifi24Mac: ""
    property string wifi5Mac: ""

    readonly property color keyInk: dark ? "#dad9d9" : "#515151"
    readonly property color valInk: dark ? "#fafafa" : "#060606"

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
