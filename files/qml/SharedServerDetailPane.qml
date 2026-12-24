import QtQuick
import Ambrosia

// AppKit Shared Network Server Detail Pane (AppKit.framework/NSNavSharedServerView.nib, 256x189).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 256
    implicitHeight: 189
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string serverName: "Server Name"
    property string statusText: "Connecting..."

    signal connectAsClicked()
    signal shareScreenClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color cardColor: dk ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textSecondary: dk ? "#d2d2d2" : "#404040"
    readonly property color textControl: dk ? "#e1e1e1" : "#232323"
    readonly property color ctrlFill: dk ? "#3b3939" : "#e4e4e4"
    readonly property color ctrlPressed: dk ? "#4a4848" : "#d4d4d4"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: root.cardColor
    }

    // Original Ambrosia glowing cobalt network globe emblem (32x32 centered at 112, 24)
    Canvas {
        x: 112
        y: 24
        width: 32
        height: 32
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 16, cy = 16, r = 13.5
            var g = ctx.createRadialGradient(cx - 4, cy - 5, 2, cx, cy, r)
            g.addColorStop(0.0, "#74c2ff")
            g.addColorStop(0.42, "#2466e0")
            g.addColorStop(0.85, "#15368a")
            g.addColorStop(1.0, "#10286b")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            ctx.fill()

            ctx.save()
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            ctx.clip()

            ctx.strokeStyle = "rgba(180, 224, 255, 0.72)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.ellipse(cx - 6, cy - r, 12, r * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.ellipse(cx - r, cy - 5.5, r * 2, 11)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(cx - r, cy + 2)
            ctx.quadraticCurveTo(cx, cy - 6, cx + r, cy + 2)
            ctx.stroke()

            // Glowing constellation nodes
            var nodes = [[11, 10], [20, 12], [15, 19], [23, 21], [9, 20]]
            for (var i = 0; i < nodes.length; i++) {
                ctx.fillStyle = "#e8f6ff"
                ctx.beginPath()
                ctx.arc(nodes[i][0], nodes[i][1], 1.35, 0, Math.PI * 2)
                ctx.fill()
            }
            ctx.restore()

            ctx.strokeStyle = "rgba(150, 212, 255, 0.65)"
            ctx.lineWidth = 0.8
            ctx.beginPath()
            ctx.arc(cx, cy, r - 0.4, 0, Math.PI * 2)
            ctx.stroke()
        }
    }

    Text {
        x: 16
        y: 80
        width: 224
        height: 15
        text: root.serverName
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 12 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 16
        y: 103
        width: 224
        height: 14
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textSecondary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Connect As... (76, 125, 104x24)
    Rectangle {
        x: 76
        y: 125
        width: 104
        height: 24
        radius: 6
        color: connMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Connect As..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: connMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.connectAsClicked()
        }
    }

    // Share Screen... (76, 157, 104x24)
    Rectangle {
        x: 76
        y: 157
        width: 104
        height: 24
        radius: 6
        color: shareMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Share Screen..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: shareMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.shareScreenClicked()
        }
    }
}
