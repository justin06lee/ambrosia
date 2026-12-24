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

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"

    // Hand-drawn optical erase emblem (56×56 at 23.5, 19)
    Canvas {
        x: 23.5; y: 19; width: 56; height: 56
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            var cx = 28, cy = 28, r = 27
            ctx.save()
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.clip()
            var bg = ctx.createRadialGradient(cx, cy - 6, 3, cx, cy, r)
            bg.addColorStop(0, "#4c4c4c"); bg.addColorStop(0.7, "#242424"); bg.addColorStop(1, "#121212")
            ctx.fillStyle = bg; ctx.fillRect(0, 0, 56, 56)
            // Original 2-arm spiral swirl
            var tg = ctx.createRadialGradient(cx, cy - 6, 2, cx, cy, r)
            tg.addColorStop(0, "#8bf7ef"); tg.addColorStop(0.55, "#42f0d4"); tg.addColorStop(1, "#1fd4b8")
            ctx.strokeStyle = tg; ctx.lineCap = "round"
            for (var i = 0; i < 2; i++) {
                ctx.save(); ctx.translate(cx, cy); ctx.rotate(i * Math.PI - 0.5)
                ctx.beginPath()
                for (var t = 0; t <= 40; t++) {
                    var u = t / 40.0
                    var rad = 3.5 + u * 23.5
                    var ang = u * Math.PI * 1.15
                    var px = Math.cos(ang) * rad
                    var py = Math.sin(ang) * rad
                    if (t === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py)
                }
                ctx.lineWidth = 8.5
                ctx.stroke()
                ctx.restore()
            }
            var gloss = ctx.createLinearGradient(0, 1, 0, 24)
            gloss.addColorStop(0, "rgba(255,255,255,0.50)"); gloss.addColorStop(1, "rgba(255,255,255,0.0)")
            ctx.fillStyle = gloss; ctx.beginPath(); ctx.ellipse(cx - 19, 3, 38, 18); ctx.fill()
            ctx.restore()
            ctx.strokeStyle = "rgba(0,0,0,0.35)"; ctx.lineWidth = 1.0
            ctx.beginPath(); ctx.arc(cx, cy, r - 0.5, 0, Math.PI * 2); ctx.stroke()
        }
    }

    Text {
        x: 101; y: 15.5; width: 308; height: 16
        text: root.descriptionText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 100; y: 65; width: 308; height: 8; radius: 4
        color: root.trackBorder
        clip: true
        Rectangle { x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 3.5; color: root.trackFill }
        Item {
            x: 0; y: 0
            width: Math.max(4, Math.min(308, Math.round(308 * root.progress)))
            height: 8; clip: true
            Rectangle { width: Math.max(8, parent.width); height: 8; radius: 4; color: "#aaaaaa" }
        }
    }
}
