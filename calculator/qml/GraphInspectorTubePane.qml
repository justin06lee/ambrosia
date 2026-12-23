import QtQuick
import Ambrosia

// Grapher 3D Curve Tube inspector pane, pixel-matched to macOS 27.3
// Grapher.app Inspector.nib (300×78 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool tubeEnabled: false
    property real radiusValue: 10.0         // 0 .. 20 (9 ticks)
    property real resolutionValue: 10.0     // 5 .. 50 (10 ticks)
    property real radialResolution: 10.0    // 3 .. 20 (18 ticks)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#545353" : "#c5c5c5"

    implicitWidth: 300
    implicitHeight: 78

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component TickedSliderN: Item {
        property real minValue: 0
        property real maxValue: 20
        property real value: 10
        property int tickCount: 9
        signal moved(real v)
        readonly property real frac: Math.max(0, Math.min(1, (value - minValue) / (maxValue - minValue)))
        readonly property real knobX: Math.round(frac * (width - 10))
        height: 18

        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2; color: root.trackFill }

        Repeater {
            model: parent.tickCount
            Rectangle {
                required property int index
                x: Math.round(5 + index * (parent.width - 10) / Math.max(1, parent.tickCount - 1)) - 1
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

    // Tube checkbox
    Item {
        x: 20; y: 8; width: 48; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.tubeEnabled ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent
                visible: root.tubeEnabled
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
            text: "Tube"
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.tubeEnabled = !root.tubeEnabled
        }
    }

    Text { x: 132; y: 8.5; width: 40; height: 13; text: "Radius:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    TickedSliderN { x: 178; y: 6; width: 102; minValue: 0; maxValue: 20; value: root.radiusValue; tickCount: 9; onMoved: function(v) { root.radiusValue = v } }

    Text { x: 114; y: 32.5; width: 58; height: 13; text: "Resolution:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    TickedSliderN { x: 178; y: 30; width: 102; minValue: 5; maxValue: 50; value: root.resolutionValue; tickCount: 10; onMoved: function(v) { root.resolutionValue = v } }

    Text { x: 81.5; y: 56.5; width: 90.5; height: 13; text: "Radial Resolution:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    TickedSliderN { x: 178; y: 54; width: 102; minValue: 3; maxValue: 20; value: root.radialResolution; tickCount: 18; onMoved: function(v) { root.radialResolution = v } }
}
