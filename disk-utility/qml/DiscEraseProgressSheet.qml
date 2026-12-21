import QtQuick
import Ambrosia

// Disc Erase Progress sheet, pixel-matched to macOS 27.3
// DiscRecordingUI.framework EraseProgress.nib (428×99 pt).
Rectangle {
    id: root

    implicitWidth: 428
    implicitHeight: 99
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string descriptionText: "Erase Description - do not localize"
    property real progress: 0.0

    readonly property color labelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"

    // Hand-drawn optical erase emblem (56×56 at 23.5, 19)
    Canvas {
        x: 23.5; y: 19; width: 56; height: 56
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            var cx = 28, cy = 28, r = 27
            ctx.save()
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.clip()
            var bg = ctx.createRadialGradient(cx, cy - 8, 4, cx, cy, r)
            bg.addColorStop(0, "#464646"); bg.addColorStop(1, "#141414")
            ctx.fillStyle = bg; ctx.fillRect(0, 0, 56, 56)
            var tg = ctx.createLinearGradient(0, 2, 0, 54)
            tg.addColorStop(0, "#3cf6d0"); tg.addColorStop(1, "#5bf0e4")
            ctx.fillStyle = tg
            for (var i = 0; i < 2; i++) {
                ctx.save(); ctx.translate(cx, cy); ctx.rotate(i * Math.PI)
                ctx.beginPath()
                ctx.moveTo(0, 0)
                ctx.bezierCurveTo(6, -12, 20, -14, 24, -2)
                ctx.arc(0, 0, r, -0.1, -Math.PI * 0.72, true)
                ctx.bezierCurveTo(-8, -8, -4, -3, 0, 0)
                ctx.closePath(); ctx.fill()
                ctx.restore()
            }
            var gloss = ctx.createLinearGradient(0, 1, 0, 24)
            gloss.addColorStop(0, "rgba(255,255,255,0.48)"); gloss.addColorStop(1, "rgba(255,255,255,0.0)")
            ctx.fillStyle = gloss; ctx.beginPath(); ctx.ellipse(cx - 19, 3, 38, 18, 0, 0, Math.PI * 2); ctx.fill()
            ctx.restore()
        }
    }

    Text {
        x: 101; y: 15; width: 308; height: 16
        text: root.descriptionText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 100; y: 65; width: 308; height: 8; radius: 4
        color: root.trackBorder
        clip: true
        Rectangle { x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 3.5; color: root.trackFill }
        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(308, Math.round(308 * root.progress)))
            height: 8; radius: 4; color: "#aaaaaa"
        }
    }
}
