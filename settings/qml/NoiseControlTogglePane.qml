// NoiseControlTogglePane — Bluetooth audio noise control toggle checkboxes (macOS 27.3 AudioOptionsViewNoiseControl-view-339x60).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 339
    implicitHeight: 60
    width: 339
    height: 60
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool noiseCancellation: false
    property bool transparency: false
    property bool offMode: true

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkLabelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color boxChecked: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"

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
                    property bool darkMode: root.dark
                    onDarkModeChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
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
