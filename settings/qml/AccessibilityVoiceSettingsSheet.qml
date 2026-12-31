// macOS 27.3 Accessibility Custom Voice Settings sheet (Accessibility / Speech).
// Pixel-matched against macOS 27.3 VoiceSettingsWindow-win-379x248 (379×248 pt) in Dark & Light.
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

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool hostedInSheet: false
    // System voice selection is read-only until a multi-voice TTS catalog exists.
    property bool voiceEnabled: false

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet && !root.matchNib) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color textColor: dark ? "#e5e5e5" : "#262626"
    readonly property color chkTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color controlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color disabledFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color chkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackActive: dark ? "#626161" : "#d0d0d0"
    readonly property color tickColor: dark ? "#666666" : "#c9c9c9"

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
        anchors.left: parent.left
        anchors.leftMargin: 45
        y: 23
        text: qsTr("Voice:")
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 87.5
        y: 19
        width: 202
        height: 24
        radius: 6
        color: !root.voiceEnabled
            ? root.disabledFill
            : (popArea.pressed ? (root.dark ? "#4a4949" : "#dfdfdf") : root.controlFill)

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: popChevron.left
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedVoice === "Use System Voice" ? qsTr("Use System Voice") : root.selectedVoice
            elide: Text.ElideRight
            color: !root.voiceEnabled ? root.disabledInk : root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: popChevron
            anchors.right: parent.right
            anchors.rightMargin: 7
            y: 6
            width: 12
            height: 12
            property color ink: !root.voiceEnabled ? root.disabledInk : root.textColor
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink.toString()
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
            enabled: root.voiceEnabled
        }
    }

    // Use custom rate checkbox (x:45 y:63 w:16 h:16)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 45
        y: 63
        width: 16
        height: 16
        radius: 4
        color: root.customRate ? Theme.accent.bg : root.chkFill

        Canvas {
            id: chk1Canvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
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
            objectName: "a11yVoiceRateCheck"
            anchors.fill: parent
            onClicked: root.customRate = !root.customRate
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 67
        y: 64
        text: qsTr("Use custom rate")
        color: root.chkTextColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        MouseArea { anchors.fill: parent; onClicked: root.customRate = !root.customRate }
    }

    // Rate slider (x:87.5 y:95 w:202 h:6, 5 ticks; physical LTR min->max)
    Item {
        id: rateSliderBox
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        anchors.left: parent.left
        anchors.leftMargin: 87.5
        y: 88
        width: 202
        height: 36

        Rectangle {
            x: 0
            y: 7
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
                x: 9 + index * 45.5
                y: 16
                width: 2
                height: 2
                radius: 1
                color: root.tickColor
            }
        }

        Rectangle {
            x: root.speechRate * 182
            y: 2
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#eaeaea"
        }

        MouseArea {
            objectName: "a11yVoiceRateSlider"
            x: 0
            y: 0
            width: 202
            height: 20
            onPressed: function(m) { root.customRate = true; root.speechRate = Math.max(0, Math.min(1, m.x / width)) }
            onPositionChanged: function(m) { if (pressed) { root.customRate = true; root.speechRate = Math.max(0, Math.min(1, m.x / width)) } }
        }

        Text { anchors.left: parent.left; y: 21; text: qsTr("Slow"); color: root.labelColor; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 10 }); renderType: Text.NativeRendering }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: 21; text: qsTr("Normal"); color: root.labelColor; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 10 }); renderType: Text.NativeRendering }
        Text { anchors.right: parent.right; y: 21; text: qsTr("Fast"); color: root.labelColor; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 10 }); renderType: Text.NativeRendering }
    }

    // Use custom volume checkbox (x:45 y:136 w:16 h:16)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 45
        y: 136
        width: 16
        height: 16
        radius: 4
        color: root.customVolume ? Theme.accent.bg : root.chkFill

        Canvas {
            id: chk2Canvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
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
            objectName: "a11yVoiceVolumeCheck"
            anchors.fill: parent
            onClicked: root.customVolume = !root.customVolume
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 67
        y: 137
        text: qsTr("Use custom volume")
        color: root.chkTextColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        MouseArea { anchors.fill: parent; onClicked: root.customVolume = !root.customVolume }
    }

    // Volume slider (x:87.5 y:174 w:202 h:6, 10 ticks; physical LTR min->max)
    Item {
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        anchors.left: parent.left
        anchors.leftMargin: 87.5
        y: 167
        width: 202
        height: 22

        Rectangle {
            x: 0
            y: 7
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
                x: 9 + index * 20.2
                y: 16
                width: 2
                height: 2
                radius: 1
                color: root.tickColor
            }
        }

        Rectangle {
            x: root.speechVolume * 182
            y: 2
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#eaeaea"
        }

        MouseArea {
            objectName: "a11yVoiceVolumeSlider"
            x: 0
            y: 0
            width: 202
            height: 20
            onPressed: function(m) { root.customVolume = true; root.speechVolume = Math.max(0, Math.min(1, m.x / width)) }
            onPositionChanged: function(m) { if (pressed) { root.customVolume = true; root.speechVolume = Math.max(0, Math.min(1, m.x / width)) } }
        }
    }

    // Play button (x:20 y:205 w:72 h:24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 205
        width: 72
        height: 24
        radius: 6
        color: playArea.pressed ? (root.dark ? "#4a4949" : "#dfdfdf") : root.controlFill

        Text { anchors.centerIn: parent; text: qsTr("Play"); color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { id: playArea; objectName: "a11yVoicePlayBtn"; anchors.fill: parent; onClicked: root.playRequested() }
    }

    // Cancel button (x:203 y:205 w:72 h:24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 203
        y: 205
        width: 72
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#4a4949" : "#dfdfdf") : root.controlFill

        Text { anchors.centerIn: parent; text: qsTr("Cancel"); color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { id: cancelArea; objectName: "a11yVoiceCancelBtn"; anchors.fill: parent; onClicked: root.cancelled() }
    }

    // OK button (x:287 y:205 w:72 h:24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 287
        y: 205
        width: 72
        height: 24
        radius: 6
        color: okArea.pressed ? (root.dark ? "#4a4949" : "#dfdfdf") : root.controlFill

        Text { anchors.centerIn: parent; text: qsTr("OK"); color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { id: okArea; objectName: "a11yVoiceOkBtn"; anchors.fill: parent; onClicked: root.accepted() }
    }
}
