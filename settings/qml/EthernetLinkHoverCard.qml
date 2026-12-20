// EthernetLinkHoverCard — Ethernet connection status hover card (macOS 27.3 AUConnectionInfoHover-view-253x102).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 253
    implicitHeight: 102
    width: 253
    height: 102
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string linkType: "Ethernet"
    property string currentSpeed: ""
    property string maximumSpeed: ""
    property string duplex: ""

    readonly property color keyInk: dark ? "#dad9d9" : "#515151"
    readonly property color valInk: dark ? "#ffffff" : "#000000"

    Repeater {
        model: [
            { label: "type", value: root.linkType, yPos: 20 },
            { label: "current speed", value: root.currentSpeed, yPos: 36 },
            { label: "maximum speed", value: root.maximumSpeed, yPos: 52 },
            { label: "duplex", value: root.duplex, yPos: 68 }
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
