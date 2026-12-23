import QtQuick
import Ambrosia

// Grapher Shadow inspector pane, pixel-matched to macOS 27.3
// Grapher.app Inspector.nib (300×90 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool shadowEnabled: false
    property real angleDegrees: 0       // 0 .. 360
    property color shadowColor: "#ffffff"
    property real blur: 15.0            // 1 .. 21
    property real opacityValue: 2.0 / 3.0 // 0 .. 1

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color dialFill: dark ? "#353333" : "#ebebeb"
    readonly property color dialMark: dark ? "#eaeaea" : "#242424"
    readonly property color wellRing: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#545353" : "#c5c5c5"

    implicitWidth: 300
    implicitHeight: 90

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component TickedSlider5: Item {
        property real minValue: 0
        property real maxValue: 1
        property real value: 0
        signal moved(real v)
        readonly property real frac: Math.max(0, Math.min(1, (value - minValue) / (maxValue - minValue)))
        readonly property real knobX: Math.round(frac * (width - 10))
        height: 18

        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2; color: root.trackFill }

        Repeater {
            model: 5
            Rectangle {
                required property int index
                x: Math.round(5 + index * (parent.width - 10) / 4.0) - 1
                y: 14
                width: 2; height: 2; radius: 1
                color: root.tickColor
            }
        }

        Rectangle {
            x: parent.knobX; y: 0.5; width: 10; height: 17; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 5) / Math.max(1, width - 10)))
                parent.value = parent.minValue + f * (parent.maxValue - parent.minValue)
                parent.moved(parent.value)
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    // Shadow checkbox
    Item {
        x: 20; y: 14; width: 64; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.shadowEnabled ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent
                visible: root.shadowEnabled
                property color tc: root.chkTick
                onTcChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = tc
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: "Shadow"
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.shadowEnabled = !root.shadowEnabled
        }
    }

    // Circular angle dial (156,11 20×20)
    Rectangle {
        x: 156; y: 11; width: 20; height: 20; radius: 10
        color: root.dialFill
        Item {
            anchors.fill: parent
            rotation: root.angleDegrees % 360
            Rectangle {
                x: 9; y: 2.5; width: 2; height: 5; radius: 1
                color: root.dialMark
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateAngle(mx, my) {
                var a = Math.atan2(mx - 10, -(my - 10)) * 180 / Math.PI
                if (a < 0) a += 360
                root.angleDegrees = Math.round(a)
            }
            onPressed: function(m) { updateAngle(m.x, m.y) }
            onPositionChanged: function(m) { if (pressed) updateAngle(m.x, m.y) }
        }
    }

    // Large color well pill (184,6 60×30)
    Rectangle {
        x: 184; y: 6; width: 60; height: 30; radius: 15
        color: root.wellRing
        Rectangle {
            x: 3; y: 3; width: 54; height: 24; radius: 12
            color: root.shadowColor
            border.width: 1
            border.color: root.dark ? "#ffffff" : "#e3e3e3"
        }
    }

    // Blur row
    Text { x: 149.5; y: 44; width: 28.5; height: 14; text: "Blur:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    TickedSlider5 {
        x: 184; y: 42; width: 60
        minValue: 1; maxValue: 21; value: root.blur
        onMoved: function(v) { root.blur = v }
    }

    // Opacity row
    Text { x: 130; y: 68; width: 48; height: 14; text: "Opacity:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    TickedSlider5 {
        x: 184; y: 66; width: 60
        minValue: 0; maxValue: 1; value: root.opacityValue
        onMoved: function(v) { root.opacityValue = v }
    }
}
