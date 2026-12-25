import QtQuick
import Ambrosia

// Terminal Background Opacity & Blur popover, pixel-matched to macOS 27.3
// Terminal.app TTAppPreferences.nib (257×160 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property real activeBlur: 0.5
    property bool inactiveEnabled: true
    property real inactiveOpacity: 1.0
    property real inactiveBlur: 0.5
    property string activeBlurText: ""
    property string inactiveOpacityText: ""
    property string inactiveBlurText: ""

    readonly property color ground: dark ? "#1e1e1e" : "#f6f6f6"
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

    implicitWidth: 257
    implicitHeight: 160

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component TickedSlider3: Item {
        property real value: 0.5
        signal moved(real v)
        readonly property real frac: Math.max(0, Math.min(1, value))
        readonly property real knobX: Math.round(frac * (width - 10))
        height: 18

        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2; color: root.trackFill }

        Repeater {
            model: 3
            Rectangle {
                required property int index
                x: Math.round(5 + index * (parent.width - 10) / 2.0) - 1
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
                parent.value = f
                parent.moved(f)
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    component ValueBox: Rectangle {
        property string valueText: ""
        signal edited(string t)
        width: 46; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 4
            text: parent.valueText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: parent.edited(text)
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
    }

    // Active Blur
    Text { x: 9; y: 3.5; width: 32; height: 14; text: "Blur"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    TickedSlider3 { x: 9; y: 16; width: 188; value: root.activeBlur; onMoved: function(v) { root.activeBlur = v } }
    ValueBox { x: 202; y: 13; valueText: root.activeBlurText; onEdited: function(t) { root.activeBlurText = t } }

    // Inactive Windows bold check
    Item {
        x: 9; y: 51; width: 120; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.inactiveEnabled ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent
                visible: root.inactiveEnabled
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
            text: "Inactive Windows"
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.inactiveEnabled = !root.inactiveEnabled }
    }

    // Inactive Opacity
    Text { x: 9; y: 73; width: 48; height: 14; text: "Opacity"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    TickedSlider3 { x: 9; y: 87; width: 188; value: root.inactiveOpacity; onMoved: function(v) { root.inactiveOpacity = v } }
    ValueBox { x: 202; y: 84; valueText: root.inactiveOpacityText; onEdited: function(t) { root.inactiveOpacityText = t } }

    // Inactive Blur
    Text { x: 9; y: 113; width: 32; height: 14; text: "Blur"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    TickedSlider3 { x: 9; y: 127; width: 188; value: root.inactiveBlur; onMoved: function(v) { root.inactiveBlur = v } }
    ValueBox { x: 202; y: 124; valueText: root.inactiveBlurText; onEdited: function(t) { root.inactiveBlurText = t } }
}
