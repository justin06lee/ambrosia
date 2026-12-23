import QtQuick
import Ambrosia

// Grapher Curve Resolution & Line Options inspector pane, pixel-matched to
// macOS 27.3 Grapher.app Inspector.nib (300×68 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property real resolution: 0.2       // 0 .. 1 (11 ticks)
    property bool niceEnds: false
    property bool continuous: false
    signal resetRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#545353" : "#c5c5c5"
    readonly property color resetInk: dark ? "#9c9b9b" : "#7f7f7f"

    implicitWidth: 300
    implicitHeight: 68

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component SmallCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled(bool value)
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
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
            text: parent.label
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                parent.checked = !parent.checked
                parent.toggled(parent.checked)
            }
        }
    }

    Text { x: 18; y: 6; width: 64; height: 14; text: "Resolution:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 124.5; y: 6; width: 25; height: 14; text: "Low"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Item {
        id: resSlider
        x: 153.5; y: 4; width: 68; height: 18
        readonly property real frac: Math.max(0, Math.min(1, root.resolution))
        readonly property real knobX: Math.round(frac * (width - 10))

        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2; color: root.trackFill }

        Repeater {
            model: 11
            Rectangle {
                required property int index
                x: Math.round(5 + index * (resSlider.width - 10) / 10.0) - 1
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
                root.resolution = Math.round(f * 10) / 10.0
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    Text { x: 225.5; y: 6; width: 29; height: 14; text: "High"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Text { x: 18; y: 28; width: 32; height: 14; text: "Line:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallCheck { x: 126.5; y: 28; width: 74; label: "Nice Ends"; checked: root.niceEnds; onToggled: function(v) { root.niceEnds = v } }
    SmallCheck { x: 126.5; y: 48; width: 82; label: "Continuous"; checked: root.continuous; onToggled: function(v) { root.continuous = v } }

    // Original Ambrosia circular refresh/recompute icon button (254,14 32×38)
    Canvas {
        x: 254; y: 14; width: 32; height: 38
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
