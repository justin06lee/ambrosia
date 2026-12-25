// macOS 27.3 AirPort Utility Connected Guest Hardware Info popover (AUConnectedGuestInfoViewController_MAC, 253×142 pt).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 253
    implicitHeight: 142
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string titleText: "guest"
    property string hardwareAddress: ""
    property string linkQuality: ""
    property string dataRate: ""
    property string rssi: ""
    property string phyMode: ""

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 22
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { label: "hardware address", val: root.hardwareAddress, y: 45 },
            { label: "quality",          val: root.linkQuality,     y: 61 },
            { label: "data rate",        val: root.dataRate,        y: 77 },
            { label: "RSSI",             val: root.rssi,            y: 93 },
            { label: "PHY mode",         val: root.phyMode,         y: 109 }
        ]

        Item {
            x: 0
            y: modelData.y
            width: root.width
            height: 16

            Text {
                x: 16
                width: 116
                horizontalAlignment: Text.AlignRight
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#dad9d9" : "#515151"
                renderType: Text.NativeRendering
            }

            Text {
                x: 140
                width: 100
                elide: Text.ElideRight
                text: modelData.val
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#fbfbfb" : "#050505"
                renderType: Text.NativeRendering
            }
        }
    }
}
