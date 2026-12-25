// SingleBandNetworkHoverCard — Single-band Wi-Fi network info hover card (macOS 27.3 AirPort Utility.app/AUNetworkInfoHover, 253x70).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 253
    implicitHeight: 70
    width: 253
    height: 70
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string securityMode: ""
    property string channel: ""

    readonly property color keyInk: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color valInk: dark ? "#fbfbfb" : "#050505"

    Repeater {
        model: [
            { label: "security", value: root.securityMode, yPos: 19.5 },
            { label: "channel", value: root.channel, yPos: 35.5 }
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
                width: 115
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
