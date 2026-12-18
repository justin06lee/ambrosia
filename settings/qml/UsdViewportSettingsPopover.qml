// UsdViewportSettingsPopover — Preview RealityKit 3D viewport settings popover (macOS 26 PVUSDViewportSettings-view-328x191).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 328
    implicitHeight: 191
    width: 328
    height: 191
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property int rendererIndex: 0
    property var renderers: ["RealityKit", "OpenUSD Storm", "Raytracer"]
    property real slider0: 0.102
    property real slider1: 0.500
    property real slider2: 0.168
    property string value0: ""
    property string value1: ""
    property string value2: ""

    signal resetRequested()

    readonly property color popupFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color popupInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color dividerInk: Theme.dark ? "#393939" : "#dddddd"
    readonly property color trackFill: Theme.dark ? "#515151" : "#bfbfbf"
    readonly property color trackRest: Theme.dark ? "#343434" : "#dedede"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"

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
            property bool darkMode: Theme.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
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
            { yTrack: 72, yThumb: 67, yField: 62, idx: 0 },
            { yTrack: 100, yThumb: 95, yField: 90, idx: 1 },
            { yTrack: 128, yThumb: 123, yField: 118, idx: 2 }
        ]

        delegate: Item {
            id: row
            x: 0
            y: 0
            width: root.width
            height: root.height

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

            // macOS 26 pill thumb
            Rectangle {
                x: row.thumbX
                y: modelData.yThumb
                width: 18
                height: 14
                radius: 7
                color: "#ffffff"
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

    // Bottom action button (sz=1)
    Rectangle {
        x: 149
        y: 153
        width: 30
        height: 20
        radius: 5
        color: root.popupFill

        MouseArea {
            anchors.fill: parent
            onClicked: root.resetRequested()
        }
    }
}
