import QtQuick
import Ambrosia

// Grapher Axis Numbering inspector pane, pixel-matched to macOS 27.3
// Grapher.app Inspector.nib (301×90 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property real positionValue: 0.0    // -25 .. 25
    property real offsetValue: 0.0      // -100 .. 100
    property real rotationDegrees: 360  // 0 .. 360
    property bool showMin: false
    property bool showMax: false
    property bool showOrigin: false

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#545353" : "#c5c5c5"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color dialFill: dark ? "#353333" : "#ebebeb"
    readonly property color dialMark: dark ? "#eaeaea" : "#242424"

    implicitWidth: 301
    implicitHeight: 90

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component TickedSlider1: Item {
        property real minValue: -1
        property real maxValue: 1
        property real value: 0
        signal moved(real v)
        readonly property real frac: Math.max(0, Math.min(1, (value - minValue) / (maxValue - minValue)))
        readonly property real knobX: Math.round(frac * (width - 10))
        height: 18

        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2; color: root.trackFill }
        Rectangle { x: Math.round(parent.width / 2) - 1; y: 14; width: 2; height: 2; radius: 1; color: root.tickColor }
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

    component MiniLabelCheck: Item {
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
            x: 18; y: 0; height: 14
            text: parent.label
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 9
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

    Text { x: 18; y: 8; width: 66; height: 14; text: "Numbering:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 87.5; y: 8; width: 49.5; height: 14; text: "Position:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    TickedSlider1 { x: 143; y: 6; width: 76; minValue: -25; maxValue: 25; value: root.positionValue; onMoved: function(v) { root.positionValue = v } }

    Text { x: 97; y: 28; width: 40; height: 14; text: "Offset:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    TickedSlider1 { x: 143; y: 26; width: 76; minValue: -100; maxValue: 100; value: root.offsetValue; onMoved: function(v) { root.offsetValue = v } }

    Rectangle {
        x: 226; y: 23; width: 36; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        clip: true
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 4
            text: Math.round(root.rotationDegrees) + "°"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onEditingFinished: {
                var n = parseFloat(text.replace("°", ""))
                if (!isNaN(n)) root.rotationDegrees = Math.max(0, Math.min(360, n))
            }
        }
    }

    Rectangle {
        x: 267; y: 25; width: 20; height: 20; radius: 10
        color: root.dialFill
        Item {
            anchors.fill: parent
            rotation: root.rotationDegrees % 360
            Rectangle { x: 9; y: 2.5; width: 2; height: 5; radius: 1; color: root.dialMark }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateAngle(mx, my) {
                var a = Math.atan2(mx - 10, -(my - 10)) * 180 / Math.PI
                if (a < 0) a += 360
                root.rotationDegrees = Math.round(a)
            }
            onPressed: function(m) { updateAngle(m.x, m.y) }
            onPositionChanged: function(m) { if (pressed) updateAngle(m.x, m.y) }
        }
    }

    Text { x: 91; y: 48; width: 46; height: 14; text: "Display:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    MiniLabelCheck { x: 143; y: 48; width: 36; label: "Min"; checked: root.showMin; onToggled: function(v) { root.showMin = v } }
    MiniLabelCheck { x: 185; y: 48; width: 38; label: "Max"; checked: root.showMax; onToggled: function(v) { root.showMax = v } }
    MiniLabelCheck { x: 143; y: 69; width: 50; label: "Origin"; checked: root.showOrigin; onToggled: function(v) { root.showOrigin = v } }
}
