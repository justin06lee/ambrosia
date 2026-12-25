import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 399
    implicitHeight: 198
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool eqOn: false
    property int presetIndex: 0
    property var presets: ["Loading...", "Flat", "Acoustic", "Bass Booster", "Classical", "Dance", "Electronic", "Jazz", "Pop", "Rock", "Vocal Booster"]
    property var bandValues: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5]
    readonly property var bandXs: [21.0, 85.5, 112.0, 140.5, 172.5, 205.5, 234.5, 260.0, 286.5, 313.0, 342.0]
    readonly property var bandLabels: ["Preamp", "32", "64", "125", "250", "500", "1K", "2K", "4K", "8K", "16K"]
    signal readCurrentSettingsRequested()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbOffFill: dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbTickInk: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackUpper: dark ? "#343434" : "#dedede"
    readonly property color trackLower: dark ? "#515151" : "#bfbfbf"
    readonly property color tickFill: dark ? "#5b5a5a" : "#bdbdbd"

    onDarkChanged: {
        presetChev.requestPaint()
        onTick.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Top row: On checkbox, Loading... popup, Current iTunes Settings button
    Rectangle {
        x: 16
        y: 13
        width: 14
        height: 14
        radius: 4.5
        color: root.eqOn ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: onTick
            anchors.fill: parent
            visible: root.eqOn
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.cbTickInk
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.6, 7.2)
                ctx.lineTo(6.0, 9.6)
                ctx.lineTo(10.5, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.eqOn = !root.eqOn
        }
    }

    Text {
        x: 34.5
        y: 13.5
        text: "On"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 79.5
        y: 10
        width: 90.5
        height: 20
        radius: 5
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.presets[root.presetIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        Canvas {
            id: presetChev
            x: parent.width - 15.5
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.4)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(7.6, 4.4)
                ctx.moveTo(2.4, 7.6)
                ctx.lineTo(5.0, 10.2)
                ctx.lineTo(7.6, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.presetIndex = (root.presetIndex + 1) % root.presets.length
        }
    }

    Rectangle {
        x: 215
        y: 10
        width: 144
        height: 20
        radius: 5
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Current iTunes Settings"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.readCurrentSettingsRequested()
        }
    }

    // dB reference labels between Preamp and 32 Hz
    Text {
        x: 73 - implicitWidth
        y: 47
        text: "+12 dB"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 73 - implicitWidth
        y: 100
        text: "0 dB"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 73 - implicitWidth
        y: 153
        text: "\u221212 dB"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    // 11 vertical sliders (Preamp + 10 octave bands)
    Repeater {
        model: 11
        Item {
            id: bandSlot
            property int idx: index
            property real trackX: root.bandXs[index]
            property real val: root.bandValues[index]
            property real knobCenterY: 57.0 + (1.0 - val) * 99.0

            // Track background (upper inactive)
            Rectangle {
                x: bandSlot.trackX
                y: 47.5
                width: 6
                height: 118
                radius: 3
                color: root.trackUpper
            }

            // Track active lower portion
            Rectangle {
                x: bandSlot.trackX
                y: bandSlot.knobCenterY
                width: 6
                height: Math.max(6, 165.5 - bandSlot.knobCenterY)
                radius: 3
                color: root.trackLower
            }

            // 9 tick dots on right side of track
            Repeater {
                model: 9
                Rectangle {
                    x: bandSlot.trackX + 9.0
                    y: 55.75 + index * 12.375
                    width: 2
                    height: 2
                    radius: 1
                    color: root.tickFill
                }
            }

            // White vertical capsule knob (15x19, r: 7.5)
            Rectangle {
                x: bandSlot.trackX - 4.5
                y: bandSlot.knobCenterY - 9.5
                width: 15
                height: 19
                radius: 7.5
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5
                border.color: "#dcdcdc"
            }

            MouseArea {
                x: bandSlot.trackX - 6
                y: 46
                width: 18
                height: 122
                cursorShape: Qt.PointingHandCursor
                function updateFromY(my) {
                    var t = 1.0 - Math.max(0, Math.min(1, (my - 11.0) / 99.0))
                    var next = root.bandValues.slice()
                    next[bandSlot.idx] = t
                    root.bandValues = next
                }
                onPressed: function(mouse) { updateFromY(mouse.y) }
                onPositionChanged: function(mouse) { if (pressed) updateFromY(mouse.y) }
            }

            Text {
                x: bandSlot.idx === 0 ? 11.5 : (bandSlot.trackX + 3 - implicitWidth / 2)
                y: 174.5
                text: root.bandLabels[bandSlot.idx]
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.labelInk
                renderType: Text.NativeRendering
            }
        }
    }
}
