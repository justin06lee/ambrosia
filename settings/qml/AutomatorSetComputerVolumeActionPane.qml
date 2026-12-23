import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property real outputVolume: 0.5
    property real alertVolume: 0.5
    property real inputVolume: 0.5
    property bool muted: false

    implicitWidth: 430
    implicitHeight: 124
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color sliderTrack: root.dark ? "#393838" : "#e6e6e6"
    readonly property color sliderFill: root.dark ? "#565454" : "#c5c5c5"
    readonly property color sliderTick: root.dark ? "#5a5959" : "#bdbdbd"
    readonly property color knobRim: root.dark ? "#242222" : "#efefef"
    readonly property color glyphInk: root.dark ? "#8b8b8b" : "#747474"
    readonly property color dotActive: root.dark ? "#050505" : "#050505"
    readonly property color dotRing: root.dark ? "#2d2b2b" : "#b8b8b8"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component VolumeSlider: Item {
        id: sl
        property real value: 0.5
        signal moved(real v)
        width: 190
        height: 22

        Rectangle {
            x: 0; y: 7; width: sl.width; height: 4; radius: 2
            color: root.sliderTrack
        }
        Rectangle {
            x: 0; y: 7
            width: Math.max(4, Math.round(sl.value * (sl.width - 10)) + 5)
            height: 4; radius: 2
            color: root.sliderFill
        }
        Repeater {
            model: 5
            Rectangle {
                x: 4 + index * 45
                y: 14.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.sliderTick
            }
        }
        Rectangle {
            x: Math.round(sl.value * (sl.width - 10))
            y: 0
            width: 10; height: 18; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: root.knobRim
        }
        MouseArea {
            anchors.fill: parent
            onPressed: function(m) {
                var v = Math.max(0, Math.min(1, (m.x - 5) / (sl.width - 10)))
                sl.moved(v)
            }
            onPositionChanged: function(m) {
                if (pressed) {
                    var v = Math.max(0, Math.min(1, (m.x - 5) / (sl.width - 10)))
                    sl.moved(v)
                }
            }
        }
    }

    component SpeakerGlyph: Canvas {
        property bool loud: false
        property color ink: root.glyphInk
        onInkChanged: requestPaint()
        width: loud ? 32 : 22
        height: 22
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = ink
            ctx.strokeStyle = ink
            ctx.lineCap = "round"
            var ox = loud ? 2 : 2
            ctx.beginPath()
            ctx.moveTo(ox + 1.5, 8.2)
            ctx.lineTo(ox + 5.6, 8.2)
            ctx.lineTo(ox + 11.2, 3.6)
            ctx.lineTo(ox + 12.6, 3.6)
            ctx.lineTo(ox + 12.6, 18.4)
            ctx.lineTo(ox + 11.2, 18.4)
            ctx.lineTo(ox + 5.6, 13.8)
            ctx.lineTo(ox + 1.5, 13.8)
            ctx.closePath()
            ctx.fill()
            if (loud) {
                ctx.lineWidth = 1.65
                ctx.beginPath(); ctx.arc(ox + 12.5, 11, 4.4, -0.62, 0.62); ctx.stroke()
                ctx.beginPath(); ctx.arc(ox + 12.5, 11, 8.0, -0.68, 0.68); ctx.stroke()
                ctx.beginPath(); ctx.arc(ox + 12.5, 11, 11.6, -0.72, 0.72); ctx.stroke()
            }
        }
    }

    component MicGlyph: Canvas {
        property bool high: false
        property color ink: root.glyphInk
        property color ring: root.dotRing
        onInkChanged: requestPaint()
        onRingChanged: requestPaint()
        width: 32
        height: 32
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = ink
            ctx.strokeStyle = ink
            ctx.lineCap = "round"
            // Capsule head
            ctx.beginPath()
            ctx.roundedRect(8.5, 4.5, 7.6, 14.5, 3.8, 3.8)
            ctx.fill()
            // Cradle arc
            ctx.lineWidth = 1.6
            ctx.beginPath()
            ctx.arc(12.3, 15.2, 6.2, 0.08, Math.PI - 0.08)
            ctx.stroke()
            // Stem & base
            ctx.beginPath()
            ctx.moveTo(12.3, 21.5); ctx.lineTo(12.3, 26.5)
            ctx.moveTo(7.8, 26.8); ctx.lineTo(16.8, 26.8)
            ctx.stroke()
            // 6 vertical level dots
            for (var i = 0; i < 6; i++) {
                var dy = 7.0 + i * 3.8
                ctx.beginPath()
                ctx.arc(25.2, dy, 1.35, 0, Math.PI * 2)
                if (high || i === 5) {
                    ctx.fillStyle = root.dotActive
                    ctx.fill()
                } else {
                    ctx.strokeStyle = ring
                    ctx.lineWidth = 0.85
                    ctx.stroke()
                }
            }
        }
    }

    // Row 1: Output volume
    Text {
        x: 8; y: 17; width: 85; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Output volume:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    SpeakerGlyph { x: 100; y: 12.5; loud: false }
    VolumeSlider {
        x: 135; y: 15
        value: root.outputVolume
        onMoved: function(v) { root.outputVolume = v }
    }
    SpeakerGlyph { x: 333; y: 12.3; loud: true }

    Item {
        x: 373; y: 17; width: 50; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.muted ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: root.muted
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(5.8, 9.8); ctx.lineTo(10.4, 4.3); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0; width: 32; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Mute"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.muted = !root.muted
        }
    }

    // Row 2: Alert volume
    Text {
        x: 8; y: 55; width: 85; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Alert volume:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    SpeakerGlyph { x: 100; y: 50.5; loud: false }
    VolumeSlider {
        x: 135; y: 53
        value: root.alertVolume
        onMoved: function(v) { root.alertVolume = v }
    }
    SpeakerGlyph { x: 333; y: 50.3; loud: true }

    // Row 3: Input volume
    Text {
        x: 8; y: 93; width: 85; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Input volume:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    MicGlyph { x: 96; y: 84; high: false }
    VolumeSlider {
        x: 135; y: 91
        value: root.inputVolume
        onMoved: function(v) { root.inputVolume = v }
    }
    MicGlyph { x: 333; y: 84; high: true }
}
