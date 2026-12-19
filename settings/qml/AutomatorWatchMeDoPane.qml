// macOS 26 Automator Watch Me Do playback controls — pixel-matched to
// Watch Me Do main-view-566x157 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 566
    implicitHeight: 157
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string applicationName: "An Application"
    property string userActionName: "An Action"
    property int timeoutSeconds: 0
    property real playbackSpeed: 0.5 // 0..1 across 5 ticks (.1x .. 1x .. 10x)

    onDkChanged: {
        stepCanvas.requestPaint()
        sliderCanvas.requestPaint()
    }
    onPlaybackSpeedChanged: sliderCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Left vertical etched divider (2pt wide with 1pt top/bottom caps)
    Item {
        x: 10
        y: 43
        width: 2
        height: 104
        Rectangle { x: 0; y: 0; width: 2; height: 1; color: root.dk ? "#353535" : "#e5e5e5" }
        Rectangle { x: 0; y: 1; width: 0.5; height: 102; color: root.dk ? "#363636" : "#e4e4e4" }
        Rectangle { x: 0.5; y: 1; width: 1; height: 102; color: root.dk ? "#2b2b2b" : "#f0f0f0" }
        Rectangle { x: 1.5; y: 1; width: 0.5; height: 102; color: root.dk ? "#363636" : "#e4e4e4" }
        Rectangle { x: 0; y: 103; width: 2; height: 1; color: root.dk ? "#353535" : "#e5e5e5" }
    }

    // Application row
    Text {
        x: 23.5
        y: 43.5
        text: "Application"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
    Text {
        x: 99.5
        y: 43.5
        text: root.applicationName
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // User Action row
    Text {
        x: 23
        y: 61.5
        text: "User Action"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
    Text {
        x: 99.5
        y: 61.5
        text: root.userActionName
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Timeout row
    Text {
        x: 41.5
        y: 79.5
        text: "Timeout"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 98.5
        y: 74
        width: 38
        height: 24
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            text: String(root.timeoutSeconds)
            onTextEdited: {
                var n = parseInt(text, 10)
                if (!isNaN(n) && n >= 0) root.timeoutSeconds = n
            }
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }
    }

    // Stepper control
    Item {
        x: 137.5
        y: 76
        width: 17
        height: 20

        Canvas {
            id: stepCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = root.dk ? "#303030" : "#e3e3e3"
                ctx.beginPath()
                ctx.roundedRect(0, 0, 17, 20, 5, 5)
                ctx.fill()
                // Center 1pt divider at y=9.5
                ctx.fillStyle = root.dk ? "#505050" : "#c3c3c3"
                ctx.fillRect(0, 9.5, 17, 1)
                // Up & down chevrons
                ctx.strokeStyle = root.dk ? "#d8d8d8" : "#262626"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.6, 6.2)
                ctx.lineTo(8.5, 3.3)
                ctx.lineTo(11.4, 6.2)
                ctx.moveTo(5.6, 13.8)
                ctx.lineTo(8.5, 16.7)
                ctx.lineTo(11.4, 13.8)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 17; height: 10
            onClicked: root.timeoutSeconds = root.timeoutSeconds + 1
        }
        MouseArea {
            x: 0; y: 10; width: 17; height: 10
            onClicked: if (root.timeoutSeconds > 0) root.timeoutSeconds = root.timeoutSeconds - 1
        }
    }

    Text {
        x: 160.5
        y: 79.5
        text: "seconds"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Playback Speed row
    Text {
        x: 22.5
        y: 113.5
        text: "Playback Speed:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Slider with 5 tick dots and vertical pill knob
    Item {
        x: 117
        y: 108
        width: 90
        height: 24

        Canvas {
            id: sliderCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                // Unfilled full track (right half #343434 / #dedede)
                ctx.fillStyle = root.dk ? "#343434" : "#dedede"
                ctx.beginPath()
                ctx.roundedRect(0, 10, 90, 4, 2, 2)
                ctx.fill()
                // Filled left half up to knob center (#515151 / #bfbfbf)
                var kcx = 5 + root.playbackSpeed * 80
                ctx.fillStyle = root.dk ? "#515151" : "#bfbfbf"
                ctx.beginPath()
                ctx.roundedRect(0, 10, kcx, 4, 2, 2)
                ctx.fill()
                // 5 tick dots at x = 5, 25, 45, 65, 85 (global 122, 142, 162, 182, 202), y = 18 (global 126)
                ctx.fillStyle = root.dk ? "#565656" : "#b6b6b6"
                var ticks = [5, 25, 45, 65, 85]
                for (var i = 0; i < ticks.length; i++) {
                    ctx.beginPath()
                    ctx.arc(ticks[i], 18, 1, 0, Math.PI * 2)
                    ctx.fill()
                }
                // Knob pill centered at x = 5 + playbackSpeed * 80 (45 at 0.5 -> global x=157..167, y=111..129)
                var kx = 5 + root.playbackSpeed * 80 - 5
                ctx.save()
                ctx.shadowColor = root.dk ? "rgba(0,0,0,0.35)" : "rgba(0,0,0,0.12)"
                ctx.shadowBlur = 2
                ctx.shadowOffsetY = 0.5
                ctx.fillStyle = "#ffffff"
                ctx.beginPath()
                ctx.roundedRect(kx, 3, 10, 18, 5, 5)
                ctx.fill()
                ctx.restore()
            }
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(mouse) {
                root.playbackSpeed = Math.max(0, Math.min(1, (mouse.x - 5) / 80))
            }
            onPositionChanged: function(mouse) {
                if (pressed) root.playbackSpeed = Math.max(0, Math.min(1, (mouse.x - 5) / 80))
            }
        }
    }

    Text {
        x: 110.5
        y: 130.5
        text: ".1x"
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
    Text {
        x: 157
        y: 130.5
        text: "1x"
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
    Text {
        x: 198.5
        y: 130.5
        text: "10x"
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
