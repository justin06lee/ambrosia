import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 327
    implicitHeight: 264
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int colorIndex: 0
    property var colorOptions: ["Red", "Magenta", "Blue", "Cyan", "Green", "Yellow", "Slow Cycling", "Rainbow", "RGB", "Psychedelic"]
    property real streamsValue: 0.5
    property real thicknessValue: 0.5
    property real speedValue: 0.5
    signal canceled()
    signal accepted()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackLeft: dark ? "#515151" : "#bfbfbf"
    readonly property color trackRight: dark ? "#343434" : "#dedede"
    readonly property color tickFill: dark ? "#5a5959" : "#bdbdbd"

    onDarkChanged: colorChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Color row
    Text {
        x: 85 - implicitWidth
        y: 20.5
        text: "Color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 94
        y: 16
        width: 131.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 11.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.colorOptions[root.colorIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        Canvas {
            id: colorChev
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.4)
                ctx.lineTo(5.0, 1.6)
                ctx.lineTo(7.8, 4.4)
                ctx.moveTo(2.2, 7.6)
                ctx.lineTo(5.0, 10.4)
                ctx.lineTo(7.8, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.colorIndex = (root.colorIndex + 1) % root.colorOptions.length
        }
    }

    component LabeledSliderRow: Item {
        id: srow
        property string title: ""
        property string minLabel: ""
        property string maxLabel: ""
        property real value: 0.5
        signal valueEdited(real nextValue)

        x: 0
        width: root.width
        height: 44

        Text {
            x: 85 - implicitWidth
            y: 4.5
            text: srow.title
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            renderType: Text.NativeRendering
        }

        Item {
            id: trackBox
            x: 94.5
            y: 1.5
            width: 202
            height: 20

            property real knobCenterX: 9.5 + srow.value * (width - 19.0)

            Rectangle {
                x: 0
                y: 6.5
                width: parent.width
                height: 6
                radius: 3
                color: root.trackRight
            }

            Rectangle {
                x: 0
                y: 6.5
                width: Math.max(6, Math.min(parent.width, trackBox.knobCenterX))
                height: 6
                radius: 3
                color: root.trackLeft
            }

            // Two end tick dots
            Rectangle {
                x: 8.5
                y: 15.5
                width: 2
                height: 2
                radius: 1
                color: root.tickFill
            }
            Rectangle {
                x: parent.width - 10.5
                y: 15.5
                width: 2
                height: 2
                radius: 1
                color: root.tickFill
            }

            // White pill knob (19x15, r: 7.5)
            Rectangle {
                x: trackBox.knobCenterX - 9.5
                y: 2.0
                width: 19
                height: 15
                radius: 7.5
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5
                border.color: "#d4d4d4"
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                function setFromX(mx) {
                    var t = (mx - 9.5) / (trackBox.width - 19.0)
                    srow.valueEdited(Math.max(0, Math.min(1, t)))
                }
                onPressed: function(mouse) { setFromX(mouse.x) }
                onPositionChanged: function(mouse) { if (pressed) setFromX(mouse.x) }
            }
        }

        Text {
            x: 92.5
            y: 23.5
            text: srow.minLabel
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ opsz: 10 })
            color: root.labelInk
            renderType: Text.NativeRendering
        }

        Text {
            x: 300.5 - implicitWidth
            y: 23.5
            text: srow.maxLabel
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ opsz: 10 })
            color: root.labelInk
            renderType: Text.NativeRendering
        }
    }

    LabeledSliderRow {
        y: 60
        title: "Streams:"
        minLabel: "Few"
        maxLabel: "Many"
        value: root.streamsValue
        onValueEdited: function(v) { root.streamsValue = v }
    }

    LabeledSliderRow {
        y: 112
        title: "Thickness:"
        minLabel: "Thin"
        maxLabel: "Thick"
        value: root.thicknessValue
        onValueEdited: function(v) { root.thicknessValue = v }
    }

    LabeledSliderRow {
        y: 164
        title: "Speed:"
        minLabel: "Slow"
        maxLabel: "Fast"
        value: root.speedValue
        onValueEdited: function(v) { root.speedValue = v }
    }

    // Cancel & OK buttons
    Rectangle {
        x: 151
        y: 220
        width: 72
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.canceled()
        }
    }

    Rectangle {
        x: 235
        y: 220
        width: 72
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
