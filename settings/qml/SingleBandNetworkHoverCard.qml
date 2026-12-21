// SingleBandNetworkHoverCard — Single-band Wi-Fi network info hover card (macOS 27.3 AirPort Utility.app/AUNetworkInfoHover, 253x70).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 253
    implicitHeight: 70
    width: 253
    height: 70
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string securityMode: ""
    property string channel: ""

    readonly property color keyInk: dark ? "#dad9d9" : "#515151"
    readonly property color valInk: dark ? "#fbfbfb" : "#050505"

    Repeater {
        model: [
            { label: "security", value: root.securityMode, yPos: 20 },
            { label: "channel", value: root.channel, yPos: 36 }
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
                width: 115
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
