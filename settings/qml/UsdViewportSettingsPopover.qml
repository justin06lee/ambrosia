// UsdViewportSettingsPopover — Preview RealityKit 3D viewport settings popover (macOS 27.3 PVUSDViewportSettings, 328x191).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 328
    implicitHeight: 191
    width: 328
    height: 191
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int rendererIndex: 0
    property var renderers: ["RealityKit", "OpenUSD Storm", "Raytracer"]
    property real slider0: 0.102
    property real slider1: 0.500
    property real slider2: 0.168
    property string value0: ""
    property string value1: ""
    property string value2: ""

    signal resetRequested()

    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupInk: dark ? "#e0e0e0" : "#242424"
    readonly property color dividerInk: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackRest: dark ? "#393838" : "#e6e6e6"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"

    Text {
        x: 8.5; y: 22; width: 120
        horizontalAlignment: Text.AlignRight
        text: "Renderer:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
    }

    // Renderer PopUpButton
    Rectangle {
        x: 140
        y: 18
        width: 170
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.renderers[root.rendererIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupInk
        }

        Canvas {
            id: rendererChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popupInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.rendererIndex = (root.rendererIndex + 1) % root.renderers.length
        }
    }

    // Horizontal divider
    Rectangle {
        x: 18
        y: 51.5
        width: 292
        height: 1
        color: root.dividerInk
    }

    // 3 Slider + Numeric Input rows
    Repeater {
        model: [
            { label: "Shadow Distance:", yLabel: 65, yTrack: 72, yThumb: 67, yField: 62, idx: 0 },
            { label: "Exposure:", yLabel: 93, yTrack: 100, yThumb: 95, yField: 90, idx: 1 },
            { label: "Gamma:", yLabel: 121, yTrack: 128, yThumb: 123, yField: 118, idx: 2 }
        ]

        delegate: Item {
            id: row
            x: 0
            y: 0
            width: root.width
            height: root.height

            Text {
                x: 8.5; y: modelData.yLabel; width: 120
                horizontalAlignment: Text.AlignRight
                text: modelData.label
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                color: root.labelInk
            }

            readonly property real frac: modelData.idx === 0 ? root.slider0
                                       : modelData.idx === 1 ? root.slider1
                                       : root.slider2
            readonly property real thumbX: 140 + frac * (116 - 18)

            // Slider track background (unfilled)
            Rectangle {
                x: 140
                y: modelData.yTrack
                width: 116
                height: 4
                radius: 2
                color: root.trackRest
            }

            // Slider track active (filled)
            Rectangle {
                x: 140
                y: modelData.yTrack
                width: Math.max(4, row.thumbX - 140 + 9)
                height: 4
                radius: 2
                color: root.trackFill
            }

            // macOS 27.3 pill thumb
            Rectangle {
                x: row.thumbX
                y: modelData.yThumb
                width: 18
                height: 14
                radius: 7
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5
                border.color: "#d4d4d4"
            }

            MouseArea {
                x: 140
                y: modelData.yThumb - 2
                width: 116
                height: 18
                onPressed: function(m) { updateVal(m.x) }
                onPositionChanged: function(m) { if (pressed) updateVal(m.x) }
                function updateVal(mx) {
                    var v = Math.max(0, Math.min(1, (mx - 9) / (116 - 18)))
                    if (modelData.idx === 0) root.slider0 = v
                    else if (modelData.idx === 1) root.slider1 = v
                    else root.slider2 = v
                }
            }

            // Numeric text field
            Rectangle {
                x: 265
                y: modelData.yField
                width: 46
                height: 24
                radius: 6
                color: root.fieldFill
                border.width: 1
                border.color: root.fieldBorder

                TextInput {
                    anchors.fill: parent
                    anchors.leftMargin: 5
                    anchors.rightMargin: 5
                    text: modelData.idx === 0 ? root.value0
                        : modelData.idx === 1 ? root.value1
                        : root.value2
                    onTextChanged: {
                        if (modelData.idx === 0) root.value0 = text
                        else if (modelData.idx === 1) root.value1 = text
                        else root.value2 = text
                    }
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.labelInk
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                }
            }
        }
    }

    // Bottom action button ("Reset All")
    Rectangle {
        x: 127.5
        y: 153
        width: 73
        height: 20
        radius: 5
        color: root.popupFill

        Text {
            anchors.centerIn: parent
            text: "Reset All"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.resetRequested()
        }
    }
}
