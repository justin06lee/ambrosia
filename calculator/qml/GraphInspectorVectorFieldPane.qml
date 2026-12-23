import QtQuick
import Ambrosia

// Grapher Vector Field inspector pane, pixel-matched to macOS 27.3
// Grapher.app Inspector.nib (300×120 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property real density: 1.0          // 0 .. 3 (4 ticks)
    property real vectorSize: 1.0       // 0.1 .. 2.0
    property bool proportional: false
    property bool useColors: false
    signal resetRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#545353" : "#c5c5c5"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color resetInk: dark ? "#9c9b9b" : "#7f7f7f"

    implicitWidth: 300
    implicitHeight: 120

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

    // Density row
    Text { x: 18; y: 15; width: 50; height: 14; text: "Density:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 126; y: 15; width: 25.5; height: 14; text: "Low"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Item {
        id: densitySlider
        x: 155.5; y: 13; width: 68; height: 18
        readonly property real frac: Math.max(0, Math.min(1, root.density / 3.0))
        readonly property real knobX: Math.round(frac * (width - 10))

        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2; color: root.trackFill }

        Repeater {
            model: 4
            Rectangle {
                required property int index
                x: Math.round(5 + index * (densitySlider.width - 10) / 3.0) - 1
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
                root.density = Math.round(f * 3)
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    Text { x: 227.5; y: 15; width: 29; height: 14; text: "High"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    // Original Ambrosia circular refresh/reseed icon button (262,2 32×38)
    Canvas {
        id: resetIcon
        x: 262; y: 2; width: 32; height: 38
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
            // Arrowhead at top pointing right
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

    // Vector Size row (small unticked horizontal-pill slider)
    Text { x: 18; y: 40; width: 70; height: 14; text: "Vector Size:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Item {
        id: sizeSlider
        x: 128; y: 40; width: 154; height: 14
        readonly property real frac: Math.max(0, Math.min(1, (root.vectorSize - 0.1) / 1.9))
        readonly property real knobX: Math.round(frac * (width - 18))

        Rectangle { x: 0; y: 5; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 5; width: Math.max(4, parent.knobX + 9); height: 4; radius: 2; color: root.trackFill }
        Rectangle {
            x: parent.knobX; y: 0.5; width: 18; height: 13; radius: 6.5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 9) / Math.max(1, width - 18)))
                root.vectorSize = 0.1 + f * 1.9
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    SmallCheck {
        x: 164; y: 63; width: 88
        label: "Proportional"
        checked: root.proportional
        onToggled: function(v) { root.proportional = v }
    }

    SmallCheck {
        x: 20; y: 93; width: 84
        label: "Use Colors:"
        checked: root.useColors
        onToggled: function(v) { root.useColors = v }
    }
}
