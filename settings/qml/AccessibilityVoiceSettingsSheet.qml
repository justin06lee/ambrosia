// macOS 26 Accessibility Custom Voice Settings sheet (Accessibility / Speech).
// Pixel-matched against macOS 26 VoiceSettingsWindow-win-379x244 (379×248 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 379
    implicitHeight: 248
    width: implicitWidth
    height: implicitHeight

    property string selectedVoice: "Use System Voice"
    property var voices: ["Use System Voice", "Samantha", "Alex", "Daniel", "Karen"]
    property bool customRate: false
    property real speechRate: 0.5
    property bool customVolume: false
    property real speechVolume: 1.0

    signal playRequested()
    signal cancelled()
    signal accepted()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color controlFill: dark ? "#303030" : "#e3e3e3"
    readonly property color chkFill: dark ? "#343434" : "#dedede"
    readonly property color trackFill: dark ? "#343434" : "#dedede"
    readonly property color trackActive: dark ? "#515151" : "#bfbfbf"
    readonly property color tickColor: dark ? "#686868" : "#a8a8a8"

    onDarkChanged: {
        popChevron.requestPaint()
        chk1Canvas.requestPaint()
        chk2Canvas.requestPaint()
    }
    onCustomRateChanged: chk1Canvas.requestPaint()
    onCustomVolumeChanged: chk2Canvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Voice popup row
    Text {
        x: 45
        y: 23
        text: "Voice:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 87.5
        y: 19
        width: 202
        height: 24
        radius: 6
        color: popArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedVoice
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            id: popChevron
            x: parent.width - 19
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.textColor.toString()
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 4.6)
                ctx.lineTo(6.0, 2.0)
                ctx.lineTo(8.8, 4.6)
                ctx.moveTo(3.2, 7.6)
                ctx.lineTo(6.0, 10.2)
                ctx.lineTo(8.8, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                var idx = root.voices.indexOf(root.selectedVoice)
                root.selectedVoice = root.voices[(idx + 1) % root.voices.length]
            }
        }
    }

    // Use custom rate checkbox (x:45 y:63 w:16 h:16)
    Rectangle {
        x: 45
        y: 63
        width: 16
        height: 16
        radius: 4
        color: root.customRate ? Theme.accent : root.chkFill

        Canvas {
            id: chk1Canvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                if (!root.customRate) return
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.9
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.8, 8.2)
                ctx.lineTo(6.8, 11.4)
                ctx.lineTo(12.2, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.customRate = !root.customRate
        }
    }

    Text {
        x: 67
        y: 64
        text: "Use custom rate"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        MouseArea { anchors.fill: parent; onClicked: root.customRate = !root.customRate }
    }

    // Rate slider (x:87.5 y:95 w:202 h:6, 5 ticks)
    Rectangle {
        x: 87.5
        y: 95
        width: 202
        height: 6
        radius: 3
        color: root.trackFill

        Rectangle {
            x: 0
            y: 0
            width: Math.max(6, Math.round(root.speechRate * parent.width))
            height: 6
            radius: 3
            color: root.trackActive
        }
    }

    Repeater {
        model: 5
        Rectangle {
            x: 96.5 + index * 45.5
            y: 104
            width: 2
            height: 2
            radius: 1
            color: root.tickColor
        }
    }

    Rectangle {
        x: 87.5 + root.speechRate * 182
        y: 90
        width: 20
        height: 16
        radius: 8
        color: "#ffffff"
    }

    MouseArea {
        x: 87.5
        y: 88
        width: 202
        height: 20
        onPressed: function(m) { root.speechRate = Math.max(0, Math.min(1, m.x / width)) }
        onPositionChanged: function(m) { if (pressed) root.speechRate = Math.max(0, Math.min(1, m.x / width)) }
    }

    Text { x: 85; y: 109; text: "Slow"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium }
    Text { x: 171; y: 109; text: "Normal"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium }
    Text { x: 272; y: 109; text: "Fast"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium }

    // Use custom volume checkbox (x:45 y:136 w:16 h:16)
    Rectangle {
        x: 45
        y: 136
        width: 16
        height: 16
        radius: 4
        color: root.customVolume ? Theme.accent : root.chkFill

        Canvas {
            id: chk2Canvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                if (!root.customVolume) return
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.9
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.8, 8.2)
                ctx.lineTo(6.8, 11.4)
                ctx.lineTo(12.2, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.customVolume = !root.customVolume
        }
    }

    Text {
        x: 67
        y: 137
        text: "Use custom volume"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        MouseArea { anchors.fill: parent; onClicked: root.customVolume = !root.customVolume }
    }

    // Volume slider (x:87.5 y:174 w:202 h:6, 10 ticks)
    Rectangle {
        x: 87.5
        y: 174
        width: 202
        height: 6
        radius: 3
        color: root.trackFill

        Rectangle {
            x: 0
            y: 0
            width: Math.max(6, Math.round(root.speechVolume * parent.width))
            height: 6
            radius: 3
            color: root.trackActive
        }
    }

    Repeater {
        model: 10
        Rectangle {
            x: 96.5 + index * 20.2
            y: 183
            width: 2
            height: 2
            radius: 1
            color: root.tickColor
        }
    }

    Rectangle {
        x: 87.5 + root.speechVolume * 182
        y: 169
        width: 20
        height: 16
        radius: 8
        color: "#ffffff"
    }

    MouseArea {
        x: 87.5
        y: 167
        width: 202
        height: 20
        onPressed: function(m) { root.speechVolume = Math.max(0, Math.min(1, m.x / width)) }
        onPositionChanged: function(m) { if (pressed) root.speechVolume = Math.max(0, Math.min(1, m.x / width)) }
    }

    // Play button (x:20 y:205 w:72 h:24)
    Rectangle {
        x: 20
        y: 205
        width: 72
        height: 24
        radius: 6
        color: playArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

        Text { anchors.centerIn: parent; text: "Play"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: playArea; anchors.fill: parent; onClicked: root.playRequested() }
    }

    // Cancel button (x:203 y:205 w:72 h:24)
    Rectangle {
        x: 203
        y: 205
        width: 72
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

        Text { anchors.centerIn: parent; text: "Cancel"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: cancelArea; anchors.fill: parent; onClicked: root.cancelled() }
    }

    // OK button (x:287 y:205 w:72 h:24)
    Rectangle {
        x: 287
        y: 205
        width: 72
        height: 24
        radius: 6
        color: okArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

        Text { anchors.centerIn: parent; text: "OK"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: okArea; anchors.fill: parent; onClicked: root.accepted() }
    }
}
