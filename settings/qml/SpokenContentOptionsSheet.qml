// macOS 27.3 Accessibility Spoken Content Speech Options sheet (AccessibilitySettingsExtension/SpeechOptionsSheet, 374x184).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 374
    implicitHeight: 184
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string selectedVoice: "Use System Voice"
    property string selectedPhrase: "Application name"
    property int delayIndex: 3 // 0=0s, 1=2s, 2=5s, 3=10s, 4=30s, 5=60s
    signal voiceClicked()
    signal phraseClicked()
    signal playClicked()
    signal cancelled()
    signal accepted()

    // Right-aligned form labels ending at x=69
    Text {
        x: 0; y: 20; width: 69
        horizontalAlignment: Text.AlignRight
        text: "Voice:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
    Text {
        x: 0; y: 48; width: 69
        horizontalAlignment: Text.AlignRight
        text: "Phrase:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
    Text {
        x: 0; y: 76; width: 69
        horizontalAlignment: Text.AlignRight
        text: "Delay:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    component PopupPill: Rectangle {
        property string label: ""
        signal clicked()
        x: 78
        width: 223
        height: 24
        radius: 6
        color: ma.pressed
            ? (root.dark ? "#4c4b4b" : "#dedede")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chev
            x: 205
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.6)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(8.0, 4.6)
                ctx.moveTo(2.0, 7.6)
                ctx.lineTo(5.0, 10.4)
                ctx.lineTo(8.0, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    PopupPill { y: 16; label: root.selectedVoice;  onClicked: root.voiceClicked() }
    PopupPill { y: 44; label: root.selectedPhrase; onClicked: root.phraseClicked() }

    // Ticked Delay slider: x=85..307 (w=222), track y=80..86 (h=6, r=3)
    Item {
        id: sliderArea
        x: 85
        y: 74
        width: 222
        height: 20

        Rectangle {
            x: 0
            y: 6
            width: parent.width
            height: 6
            radius: 3
            color: root.dark ? "#393838" : "#e6e6e6"

            Rectangle {
                x: 0
                y: 0
                width: 10 + (root.delayIndex / 5.0) * 202
                height: parent.height
                radius: 3
                color: root.dark ? "#565454" : "#c5c5c5"
            }
        }

        // 6 tick dots beneath track
        Repeater {
            model: [10, 50.5, 91, 131.5, 172, 212]
            Rectangle {
                required property real modelData
                x: modelData - 1
                y: 15.5
                width: 2
                height: 2
                radius: 1
                color: root.dark ? "#5a5959" : "#bdbdbd"
            }
        }

        // Pill knob: w=20, h=16, r=8
        Rectangle {
            x: (root.delayIndex / 5.0) * 202
            y: 1
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function pick(mx) {
                var idx = Math.round(((mx - 10) / 202.0) * 5)
                root.delayIndex = Math.max(0, Math.min(5, idx))
            }
            onPressed: (ev) => pick(ev.x)
            onPositionChanged: (ev) => { if (pressed) pick(ev.x) }
        }
    }

    // Tick labels: 0, 2, 5, 10, 30, 60 + Seconds
    Repeater {
        model: [
            { t: "0",  cx: 95 },
            { t: "2",  cx: 135.5 },
            { t: "5",  cx: 174.5 },
            { t: "10", cx: 215 },
            { t: "30", cx: 256.5 },
            { t: "60", cx: 298 }
        ]
        Text {
            required property var modelData
            x: modelData.cx - implicitWidth / 2
            y: 90
            text: modelData.t
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ opsz: 10 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 312
        y: 90
        text: "Seconds"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    component SheetBtn: Rectangle {
        property string label: ""
        signal clicked()
        y: 140
        width: 72
        height: 24
        radius: 6
        color: btnMa.pressed
            ? (root.dark ? "#4c4b4b" : "#dedede")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    SheetBtn { x: 15;  label: "Play";   onClicked: root.playClicked() }
    SheetBtn { x: 198; label: "Cancel"; onClicked: root.cancelled() }
    SheetBtn { x: 282; label: "OK";     onClicked: root.accepted() }
}
