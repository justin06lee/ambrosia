// NoiseControlTogglePane — Bluetooth audio noise control toggle checkboxes (macOS 26 AudioOptionsViewNoiseControl-view-339x60).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 339
    implicitHeight: 60
    width: 339
    height: 60
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool noiseCancellation: false
    property bool transparency: false
    property bool offMode: true

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color checkLabelInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color boxUnchecked: Theme.dark ? "#343434" : "#dedede"
    readonly property color boxChecked: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkInk: Theme.dark ? "#e1e1e1" : "#202020"

    Text {
        x: 0.5
        y: 0
        width: 195.5
        height: 16
        text: "Noise Control Toggles Between:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Repeater {
        model: [
            { label: "Noise Cancellation", yPos: 0, key: "nc" },
            { label: "Transparency", yPos: 22, key: "tr" },
            { label: "Off", yPos: 44, key: "off" }
        ]

        delegate: Item {
            id: rowItem
            x: 204
            y: modelData.yPos
            width: 135
            height: 16

            readonly property bool isChecked: modelData.key === "nc" ? root.noiseCancellation
                                            : modelData.key === "tr" ? root.transparency
                                            : root.offMode

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 4.5
                color: rowItem.isChecked ? root.boxChecked : root.boxUnchecked

                Canvas {
                    id: chk
                    anchors.fill: parent
                    visible: rowItem.isChecked
                    property bool darkMode: Theme.dark
                    onDarkModeChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = root.checkInk
                        ctx.lineWidth = 1.8
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(4.0, 8.4)
                        ctx.lineTo(6.8, 11.4)
                        ctx.lineTo(12.2, 4.6)
                        ctx.stroke()
                    }
                }
            }

            Text {
                x: 22
                y: 0
                height: 16
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.checkLabelInk
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (modelData.key === "nc") root.noiseCancellation = !root.noiseCancellation
                    else if (modelData.key === "tr") root.transparency = !root.transparency
                    else root.offMode = !root.offMode
                }
            }
        }
    }
}
