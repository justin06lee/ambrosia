// DualBandNetworkHoverCard — Dual-band Wi-Fi network info hover card (macOS 27.3 AUNetworkInfoHover_SDB-view-253x86).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 253
    implicitHeight: 86
    width: 253
    height: 86
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string securityMode: ""
    property string channel24: ""
    property string channel5: ""

    readonly property color keyInk: dark ? "#dad9d9" : "#515151"
    readonly property color valInk: dark ? "#ffffff" : "#000000"

    Repeater {
        model: [
            { label: "security", value: root.securityMode, yPos: 20 },
            { label: "2.4GHz channel", value: root.channel24, yPos: 36 },
            { label: "5GHz channel", value: root.channel5, yPos: 52 }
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
                width: 115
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
