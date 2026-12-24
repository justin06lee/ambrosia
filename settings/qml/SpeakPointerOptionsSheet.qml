// macOS 27.3 Accessibility Speak Item Under Pointer Options sheet — pixel-matched to
// AccessibilitySettingsExtension UAPSpokenContentViewController (397x188) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 397
    implicitHeight: 188
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property var speakModes: ["Only when zoomed", "Always"]
    property int speakModeIndex: 0
    property var verbosityLevels: ["Low", "Medium", "High"]
    property int verbosityIndex: 0
    property real delayRatio: 0.2

    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Row 1: Speak item under the pointer
    Text {
        x: 20
        y: 19
        text: "Speak item under the pointer:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 207.5
        y: 14.5
        width: 163.5
        height: 24
        radius: 6
        color: modeMa.pressed ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.speakModes[root.speakModeIndex] || "Only when zoomed"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: modeChev
            x: parent.width - 19
            y: 6.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.1); ctx.lineTo(5.0, 1.1); ctx.lineTo(8.0, 4.1)
                ctx.moveTo(2.0, 6.9); ctx.lineTo(5.0, 9.9); ctx.lineTo(8.0, 6.9)
                ctx.stroke()
            }
            Connections { target: root; function onDkChanged() { modeChev.requestPaint() } }
        }

        MouseArea {
            id: modeMa
            anchors.fill: parent
            onClicked: root.speakModeIndex = (root.speakModeIndex + 1) % root.speakModes.length
        }
    }

    // Row 2: Speech verbosity
    Text {
        x: 90.5
        y: 51.5
        text: "Speech verbosity:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 207.5
        y: 47
        width: 163.5
        height: 24
        radius: 6
        color: verbMa.pressed ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.verbosityLevels[root.verbosityIndex] || "Low"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: verbChev
            x: parent.width - 19
            y: 6.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.1); ctx.lineTo(5.0, 1.1); ctx.lineTo(8.0, 4.1)
                ctx.moveTo(2.0, 6.9); ctx.lineTo(5.0, 9.9); ctx.lineTo(8.0, 6.9)
                ctx.stroke()
            }
            Connections { target: root; function onDkChanged() { verbChev.requestPaint() } }
        }

        MouseArea {
            id: verbMa
            anchors.fill: parent
            onClicked: root.verbosityIndex = (root.verbosityIndex + 1) % root.verbosityLevels.length
        }
    }

    // Row 3: After delay ticked slider
    Text {
        x: 20
        y: 80
        text: "After delay:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Item {
        x: 98
        y: 79
        width: 273
        height: 18

        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: 6
            radius: 3
            color: root.dk ? "#343434" : "#dedede"
        }

        Rectangle {
            x: 0
            y: 5
            width: Math.round(root.delayRatio * (parent.width - 19)) + 9.5
            height: 6
            radius: 3
            color: root.dk ? "#505050" : "#bababa"
        }

        Repeater {
            model: 6
            delegate: Rectangle {
                required property int index
                x: 9.25 + index * (253.0 / 5.0)
                y: 14.5
                width: 1.5
                height: 1.5
                radius: 0.75
                color: root.dk ? "#505050" : "#b5b5b5"
            }
        }

        Rectangle {
            x: Math.round(root.delayRatio * (parent.width - width))
            y: 0
            width: 19
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(m) { root.delayRatio = Math.max(0, Math.min(1, (m.x - 9.5) / (width - 19))) }
            onPositionChanged: function(m) {
                if (pressed) root.delayRatio = Math.max(0, Math.min(1, (m.x - 9.5) / (width - 19)))
            }
        }
    }

    Text {
        x: 95.5
        y: 101
        text: "Short"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 351
        y: 101
        text: "Long"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Cancel & OK buttons
    Rectangle {
        x: 233
        y: 144
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 311
        y: 144
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
