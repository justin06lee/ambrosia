// macOS 27.3 Golden Gate Automator Set iTunes Volume pane — pixel-matched to
// Set iTunes Volume main.nib (327x87) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 327
    implicitHeight: 87
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property real volume: 0.5 // 0..1
    signal readCurrentVolumeRequested()

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color iconInk: dk ? "#9c9b9b" : "#7f7f7f"
    readonly property color trackLeft: dk ? "#565454" : "#c5c5c5"
    readonly property color trackRight: dk ? "#393838" : "#e6e6e6"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnInk: dk ? "#e0e0e0" : "#242424"

    onDkChanged: {
        lowSpeaker.requestPaint()
        highSpeaker.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Left low-volume speaker icon (x: 22..29.5, y: 24.5..35.5)
    Canvas {
        id: lowSpeaker
        x: 21
        y: 23
        width: 10
        height: 14
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.iconInk
            ctx.beginPath()
            ctx.moveTo(1.2, 5.2)
            ctx.lineTo(4.0, 5.2)
            ctx.lineTo(7.4, 2.0)
            ctx.quadraticCurveTo(8.3, 1.4, 8.3, 2.5)
            ctx.lineTo(8.3, 11.8)
            ctx.quadraticCurveTo(8.3, 12.9, 7.4, 12.2)
            ctx.lineTo(4.0, 9.2)
            ctx.lineTo(1.2, 9.2)
            ctx.quadraticCurveTo(0.8, 9.2, 0.8, 8.7)
            ctx.lineTo(0.8, 5.7)
            ctx.quadraticCurveTo(0.8, 5.2, 1.2, 5.2)
            ctx.closePath()
            ctx.fill()
        }
    }

    // Continuous slider (x: 41.5..276.5, track y: 24.5, h: 4)
    Item {
        id: volSlider
        x: 41.5
        y: 19
        width: 235
        height: 15

        property real knobCenterX: 8.75 + root.volume * (width - 17.5)

        Rectangle {
            x: 0
            y: 5.5
            width: parent.width
            height: 4
            radius: 2
            color: root.trackRight
        }

        Rectangle {
            x: 0
            y: 5.5
            width: Math.max(4, Math.min(parent.width, volSlider.knobCenterX))
            height: 4
            radius: 2
            color: root.trackLeft
        }

        Rectangle {
            x: volSlider.knobCenterX - 8.75
            y: 0.75
            width: 17.5
            height: 13.5
            radius: 6.75
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setFromX(mx) {
                var t = (mx - 8.75) / (volSlider.width - 17.5)
                root.volume = Math.max(0, Math.min(1, t))
            }
            onPressed: function(mouse) { setFromX(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) setFromX(mouse.x) }
        }
    }

    // Right high-volume speaker + 3 arcs (x: 286.5..303.5, y: 24..36)
    Canvas {
        id: highSpeaker
        x: 285.5
        y: 23
        width: 19
        height: 14
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.iconInk
            ctx.beginPath()
            ctx.moveTo(1.2, 5.2)
            ctx.lineTo(4.0, 5.2)
            ctx.lineTo(7.4, 2.0)
            ctx.quadraticCurveTo(8.3, 1.4, 8.3, 2.5)
            ctx.lineTo(8.3, 11.8)
            ctx.quadraticCurveTo(8.3, 12.9, 7.4, 12.2)
            ctx.lineTo(4.0, 9.2)
            ctx.lineTo(1.2, 9.2)
            ctx.quadraticCurveTo(0.8, 9.2, 0.8, 8.7)
            ctx.lineTo(0.8, 5.7)
            ctx.quadraticCurveTo(0.8, 5.2, 1.2, 5.2)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.iconInk
            ctx.lineWidth = 1.05
            ctx.lineCap = "round"
            var cx = 8.4
            var cy = 7.1
            var radii = [2.9, 5.5, 8.1]
            var angles = [0.72, 0.82, 0.90]
            for (var i = 0; i < 3; i++) {
                ctx.beginPath()
                ctx.arc(cx, cy, radii[i], -angles[i], angles[i], false)
                ctx.stroke()
            }
        }
    }

    // Current iTunes Volume push button
    Rectangle {
        x: 89.5
        y: 47
        width: 139
        height: 20
        radius: 5
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Current iTunes Volume"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.btnInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.readCurrentVolumeRequested()
        }
    }
}
