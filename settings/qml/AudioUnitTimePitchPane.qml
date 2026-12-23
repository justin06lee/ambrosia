import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property real rate: 1.0
    property real pitchCents: 0.0
    property string overlapPreset: "Maximum"

    signal presetMenuClicked()

    implicitWidth: 343
    implicitHeight: 122
    width: implicitWidth
    height: implicitHeight

    // Studio indigo-charcoal symmetric vignette background + fluted rotary module card
    Canvas {
        id: studioCanvas
        anchors.fill: parent
        property bool isDark: root.dark
        property real rateVal: root.rate
        property real pitchVal: root.pitchCents
        onIsDarkChanged: requestPaint()
        onRateValChanged: requestPaint()
        onPitchValChanged: requestPaint()
        Component.onCompleted: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width
            var h = height

            // 1. Vertical base studio gradient (edge profile)
            var vGrad = ctx.createLinearGradient(0, 0, 0, h)
            vGrad.addColorStop(0.0,  "#272731")
            vGrad.addColorStop(0.25, "#232334")
            vGrad.addColorStop(0.50, "#1d1d30")
            vGrad.addColorStop(0.75, "#20202c")
            vGrad.addColorStop(1.0,  "#222224")
            ctx.fillStyle = vGrad
            ctx.fillRect(0, 0, w, h)

            // 2. Center horizontal darkening band (symmetric dark trough at x=w/2)
            var hGrad = ctx.createLinearGradient(0, 0, w, 0)
            hGrad.addColorStop(0.0,  "rgba(0, 0, 0, 0.0)")
            hGrad.addColorStop(0.18, "rgba(0, 0, 0, 0.18)")
            hGrad.addColorStop(0.50, "rgba(0, 0, 0, 0.62)")
            hGrad.addColorStop(0.82, "rgba(0, 0, 0, 0.18)")
            hGrad.addColorStop(1.0,  "rgba(0, 0, 0, 0.0)")
            ctx.fillStyle = hGrad
            ctx.fillRect(0, 0, w, h)

            // 3. Center parameter group card (x=85.5, y=12, w=172, h=98, r=5)
            var cx = 85.5, cy = 12.0, cw = 172.0, ch = 98.0, cr = 5.0
            ctx.save()
            ctx.beginPath()
            ctx.roundedRect(cx, cy, cw, ch, cr, cr)
            ctx.clip()

            // Card body metallic vertical gradient
            var bodyGrad = ctx.createLinearGradient(0, cy + 16, 0, cy + ch)
            bodyGrad.addColorStop(0.0,  "#595959")
            bodyGrad.addColorStop(0.10, "#4f4f4f")
            bodyGrad.addColorStop(0.30, "#383838")
            bodyGrad.addColorStop(0.55, "#1d1d1d")
            bodyGrad.addColorStop(0.78, "#030303")
            bodyGrad.addColorStop(1.0,  "#000000")
            ctx.fillStyle = bodyGrad
            ctx.fillRect(cx, cy + 16, cw, ch - 16)

            // Blue header strip (y=12..28)
            ctx.fillStyle = "#7eb2ff"
            ctx.fillRect(cx, cy, cw, 16)

            // Draw two original Ambrosia studio rotary dials
            function drawDial(kx, ky) {
                var outerR = 21.0
                var innerR = 14.5

                // Outer bezel rim gradient
                var rimGrad = ctx.createLinearGradient(kx, ky - outerR, kx, ky + outerR)
                rimGrad.addColorStop(0.0, "#626262")
                rimGrad.addColorStop(0.5, "#262626")
                rimGrad.addColorStop(1.0, "#4e4e4e")
                ctx.beginPath()
                ctx.arc(kx, ky, outerR, 0, Math.PI * 2)
                ctx.fillStyle = rimGrad
                ctx.fill()

                // Dark fluted ring track
                var ringGrad = ctx.createLinearGradient(kx, ky - outerR, kx, ky + outerR)
                ringGrad.addColorStop(0.0, "#3a3a3a")
                ringGrad.addColorStop(0.45, "#131313")
                ringGrad.addColorStop(1.0, "#090909")
                ctx.beginPath()
                ctx.arc(kx, ky, outerR - 1.1, 0, Math.PI * 2)
                ctx.fillStyle = ringGrad
                ctx.fill()

                // Radial knurl notches (36 ticks)
                ctx.save()
                ctx.lineWidth = 0.8
                for (var i = 0; i < 36; i++) {
                    var a = (i / 36.0) * Math.PI * 2
                    var shade = 0.14 + 0.16 * Math.max(0, -Math.sin(a))
                    ctx.strokeStyle = "rgba(255,255,255," + shade.toFixed(2) + ")"
                    ctx.beginPath()
                    ctx.moveTo(kx + Math.cos(a) * (innerR + 0.6), ky + Math.sin(a) * (innerR + 0.6))
                    ctx.lineTo(kx + Math.cos(a) * (outerR - 1.3), ky + Math.sin(a) * (outerR - 1.3))
                    ctx.stroke()
                }
                ctx.restore()

                // Inner dark dome cap
                var domeGrad = ctx.createLinearGradient(kx, ky - innerR, kx, ky + innerR)
                domeGrad.addColorStop(0.0, "#242424")
                domeGrad.addColorStop(0.55, "#0e0e0e")
                domeGrad.addColorStop(1.0, "#141414")
                ctx.beginPath()
                ctx.arc(kx, ky, innerR, 0, Math.PI * 2)
                ctx.fillStyle = domeGrad
                ctx.fill()

                // Subtle lower specular oval reflection
                ctx.save()
                ctx.beginPath()
                ctx.ellipse(kx - 10.5, ky + 1.0, 21.0, 12.0)
                ctx.fillStyle = "rgba(255,255,255,0.035)"
                ctx.fill()
                ctx.restore()
            }

            drawDial(132.5, 73.5)
            drawDial(206.5, 73.5)

            ctx.restore()

            // Card outer 1pt border (#808080)
            ctx.beginPath()
            ctx.roundedRect(cx, cy, cw, ch, cr, cr)
            ctx.strokeStyle = "#808080"
            ctx.lineWidth = 1.0
            ctx.stroke()

            // Top-right preset icon: circle with three dots + up/down chevrons
            var iconInk = isDark ? "#e6f0ff" : "#3a5680"
            var ix = 239.5, iy = 20.0
            ctx.strokeStyle = iconInk
            ctx.fillStyle = iconInk
            ctx.lineWidth = 0.9
            ctx.beginPath()
            ctx.arc(ix, iy, 4.1, 0, Math.PI * 2)
            ctx.stroke()
            for (var d = -2.0; d <= 2.0; d += 2.0) {
                ctx.beginPath()
                ctx.arc(ix + d, iy, 0.55, 0, Math.PI * 2)
                ctx.fill()
            }

            // Up/down chevron at x=249.5
            ctx.lineWidth = 1.35
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(247.3, 18.4); ctx.lineTo(249.5, 16.2); ctx.lineTo(251.7, 18.4)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(247.3, 21.6); ctx.lineTo(249.5, 23.8); ctx.lineTo(251.7, 21.6)
            ctx.stroke()
        }
    }

    MouseArea {
        x: 233; y: 12; width: 24; height: 18
        onClicked: root.presetMenuClicked()
    }
}
