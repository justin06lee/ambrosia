// macOS 27.3 Genmoji suggestions onboarding card (CharacterPicker).
// Pixel-matched against macOS 27.3 CPKSuggestedGenmojiOnboardingView.nib (288×172 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 288
    implicitHeight: 172
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal dismissed()
    signal showSuggestionsRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color iconColor: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color closeFill: dark ? "#484646" : "#d9d9d9"
    readonly property color closeGlyph: dark ? "#adacac" : "#6d6d6d"
    readonly property color titleColor: dark ? "#fbfbfb" : "#050505"
    readonly property color subtitleColor: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color pillFill: dark ? "#353333" : "#ebebeb"
    readonly property color pillInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: {
        peopleIcon.requestPaint()
        closeGlyphCanvas.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 3-person group silhouette (x:92.5..196.5, y:12.0..62.0)
    Canvas {
        id: peopleIcon
        x: 90
        y: 10
        width: 110
        height: 56
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var fg = root.iconColor.toString()
            var bg = root.bgColor.toString()

            function drawHead(cx, cy, rx, ry) {
                ctx.fillStyle = fg
                ctx.beginPath()
                ctx.ellipse(cx - rx, cy - ry, rx * 2, ry * 2)
                ctx.fill()
            }

            function drawDome(cx, topY, botY, halfW, cornerR) {
                ctx.beginPath()
                ctx.moveTo(cx - halfW + cornerR, botY)
                ctx.quadraticCurveTo(cx - halfW, botY, cx - halfW, botY - cornerR)
                ctx.bezierCurveTo(cx - halfW, topY + (botY - topY) * 0.30,
                                  cx - halfW * 0.56, topY,
                                  cx, topY)
                ctx.bezierCurveTo(cx + halfW * 0.56, topY,
                                  cx + halfW, topY + (botY - topY) * 0.30,
                                  cx + halfW, botY - cornerR)
                ctx.quadraticCurveTo(cx + halfW, botY, cx + halfW - cornerR, botY)
                ctx.closePath()
                ctx.fill()
            }

            // Side persons
            drawHead(22.8, 16.5, 9.7, 11.0)
            drawHead(86.0, 16.5, 9.9, 11.0)
            ctx.fillStyle = fg
            drawDome(22.8, 30.5, 52.0, 20.3, 4.5)
            drawDome(86.0, 30.5, 52.0, 20.3, 4.5)

            // Center person cutout halo so center shoulders sit cleanly in front
            ctx.fillStyle = bg
            drawDome(54.3, 27.5, 53.5, 26.2, 6.0)

            // Center person head + shoulders
            drawHead(54.3, 14.3, 11.2, 12.2)
            ctx.fillStyle = fg
            drawDome(54.3, 30.5, 52.0, 23.0, 5.2)
        }
    }

    // Circular close button (x:253.5 y:16 w:19 h:19)
    Rectangle {
        id: closeBtn
        x: 253.5
        y: 16
        width: 19
        height: 19
        radius: 9.5
        color: closeArea.pressed ? (root.dark ? "#545454" : "#c0c0c0") : root.closeFill

        Canvas {
            id: closeGlyphCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.closeGlyph.toString()
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(6.0, 6.0)
                ctx.lineTo(13.0, 13.0)
                ctx.moveTo(13.0, 6.0)
                ctx.lineTo(6.0, 13.0)
                ctx.stroke()
            }
        }

        MouseArea {
            id: closeArea
            anchors.fill: parent
            onClicked: root.dismissed()
        }
    }

    Text {
        x: 0
        y: 86
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: "Suggest Genmoji of you?"
        color: root.titleColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 0
        y: 106
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: "Manage Genmoji suggestions in Settings."
        color: root.subtitleColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Full-width pill CTA button (x:20 y:128 w:248 h:28 r:14)
    Rectangle {
        x: 20
        y: 128
        width: 248
        height: 28
        radius: 14
        color: showArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.pillFill

        Text {
            anchors.centerIn: parent
            text: "Show Suggestions"
            color: root.pillInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        MouseArea {
            id: showArea
            anchors.fill: parent
            onClicked: root.showSuggestionsRequested()
        }
    }
}
