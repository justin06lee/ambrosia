import QtQuick
import Ambrosia

// Grapher 3D Surface / Volume Resolution inspector pane, pixel-matched to
// macOS 27.3 Grapher.app Inspector.nib (300×78 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property real abscissaResolution: 30.0  // 0 .. 100 (11 ticks)
    property real ordinateResolution: 30.0  // 0 .. 100 (11 ticks)
    property real heightResolution: 30.0    // 0 .. 100 (11 ticks)
    signal resetRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#545353" : "#c5c5c5"
    readonly property color resetInk: dark ? "#9c9b9b" : "#7f7f7f"

    implicitWidth: 300
    implicitHeight: 78

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component TickedSlider11: Item {
        property real value: 30.0
        signal moved(real v)
        readonly property real frac: Math.max(0, Math.min(1, value / 100.0))
        readonly property real knobX: Math.round(frac * (width - 10))
        height: 18

        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2; color: root.trackFill }

        Repeater {
            model: 11
            Rectangle {
                required property int index
                x: Math.round(5 + index * (parent.width - 10) / 10.0) - 1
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
                parent.value = Math.round(f * 10) * 10.0
                parent.moved(parent.value)
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    Text { x: 18; y: 32; width: 64; height: 14; text: "Resolution:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Text { x: 120.5; y: 8.5; width: 48; height: 13; text: "Abscissa"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
    TickedSlider11 { x: 174; y: 6; width: 74; value: root.abscissaResolution; onMoved: function(v) { root.abscissaResolution = v } }

    Text { x: 120.5; y: 32.5; width: 48; height: 13; text: "Ordinate"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
    TickedSlider11 { x: 174; y: 30; width: 74; value: root.ordinateResolution; onMoved: function(v) { root.ordinateResolution = v } }

    Text { x: 120.5; y: 56.5; width: 48; height: 13; text: "Height"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
    TickedSlider11 { x: 174; y: 54; width: 74; value: root.heightResolution; onMoved: function(v) { root.heightResolution = v } }

    // Original Ambrosia circular refresh icon button (256,19 32×38)
    Canvas {
        x: 256; y: 19; width: 32; height: 38
        property color inkCol: root.resetInk
        onInkColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = inkCol
            ctx.lineWidth = 2.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            var cx = 16, cy = 22, r = 11.5
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0.05, Math.PI * 1.5, false)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(cx - 1.5, cy - r - 4.5)
            ctx.lineTo(cx + 3.8, cy - r)
            ctx.lineTo(cx - 1.5, cy - r + 4.5)
            ctx.stroke()
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetRequested()
        }
    }
}
