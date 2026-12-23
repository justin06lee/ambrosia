import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string title: "Parametric Equalizer"

    implicitWidth: 500
    implicitHeight: 200
    width: implicitWidth
    height: implicitHeight

    readonly property color plotFill: root.dark ? "#13131d" : "#1e1e28"
    readonly property color plotBorder: root.dark ? "#dedede" : "#ffffff"
    readonly property color hGridColor: root.dark ? "#414149" : "#4a4a52"
    readonly property color vMajorColor: root.dark ? "#4a4a51" : "#525259"
    readonly property color vMinorColor: root.dark ? "#1e1e28" : "#282832"
    readonly property color labelColor: root.dark ? "#e8e8ea" : "#f5f5f7"

    // Studio midnight gradient background + frequency-response plot grid
    Canvas {
        id: eqCanvas
        anchors.fill: parent
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width
            var h = height

            // 1. Vertical base studio gradient (left/right edge profile)
            var vGrad = ctx.createLinearGradient(0, 0, 0, h)
            vGrad.addColorStop(0.0,  "#282832")
            vGrad.addColorStop(0.20, "#242433")
            vGrad.addColorStop(0.50, "#1d1d30")
            vGrad.addColorStop(0.80, "#22222a")
            vGrad.addColorStop(1.0,  "#212123")
            ctx.fillStyle = vGrad
            ctx.fillRect(0, 0, w, h)

            // 2. Center horizontal darkening band (symmetric dark trough at x=w/2)
            var hGrad = ctx.createLinearGradient(0, 0, w, 0)
            hGrad.addColorStop(0.0,  "rgba(0, 0, 0, 0.0)")
            hGrad.addColorStop(0.18, "rgba(0, 0, 0, 0.16)")
            hGrad.addColorStop(0.50, "rgba(0, 0, 0, 0.56)")
            hGrad.addColorStop(0.82, "rgba(0, 0, 0, 0.16)")
            hGrad.addColorStop(1.0,  "rgba(0, 0, 0, 0.0)")
            ctx.fillStyle = hGrad
            ctx.fillRect(0, 0, w, h)

            // 3. Plot interior (x=51..468, y=37..165 -> 417x128)
            var px = 51, py = 37, pw = 417, ph = 128
            ctx.fillStyle = root.plotFill
            ctx.fillRect(px, py, pw, ph)

            // 4. Vertical minor & major grid lines (49 divisions across 417pt)
            var vMajors = [93, 134, 176, 218, 260, 301, 343, 385, 426]
            var majorSet = {}
            for (var m = 0; m < vMajors.length; m++) majorSet[vMajors[m]] = true

            ctx.fillStyle = root.vMinorColor
            for (var i = 1; i < 50; i++) {
                if (i % 5 === 0) continue
                var gx = Math.round(px + (i * pw) / 50.0)
                ctx.fillRect(gx, py + 1, 1, ph - 2)
            }

            ctx.fillStyle = root.vMajorColor
            for (var j = 0; j < vMajors.length; j++) {
                ctx.fillRect(vMajors[j], py + 1, 1, ph - 2)
            }

            // 5. Horizontal grid lines (y=62, 87, 113, 138)
            var hYs = [62, 87, 113, 138]
            ctx.fillStyle = root.hGridColor
            for (var k = 0; k < hYs.length; k++) {
                ctx.fillRect(px + 1, hYs[k], pw - 2, 1)
            }

            // 6. Crisp 1pt outer plot border (exact pixel-aligned edges)
            ctx.fillStyle = root.plotBorder
            ctx.fillRect(px, py, pw, 1)
            ctx.fillRect(px, py + ph - 1, pw, 1)
            ctx.fillRect(px, py, 1, ph)
            ctx.fillRect(px + pw - 1, py, 1, ph)
        }
    }

    // Centered header title
    Text {
        x: 0; y: 6; width: root.width; height: 20
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.title
        color: root.dark ? "#f0f0f2" : "#ffffff"
        font.family: Theme.uiFont
        font.pixelSize: 17
        renderType: Text.NativeRendering
    }

    // Y-axis ticks (10, 8, 6, 4, 2, 0)
    Repeater {
        model: [
            { label: "10", y: 31 },
            { label: "8",  y: 55 },
            { label: "6",  y: 80 },
            { label: "4",  y: 106 },
            { label: "2",  y: 131 },
            { label: "0",  y: 155 }
        ]
        Text {
            x: 16; y: modelData.y; width: 30; height: 12
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: modelData.label
            color: root.labelColor
            font.family: Theme.uiFont
            font.pixelSize: 10
            renderType: Text.NativeRendering
        }
    }

    // X-axis ticks (0..100)
    Repeater {
        model: [
            { label: "0",   cx: 51 },
            { label: "10",  cx: 93 },
            { label: "20",  cx: 134 },
            { label: "30",  cx: 176 },
            { label: "40",  cx: 218 },
            { label: "50",  cx: 260 },
            { label: "60",  cx: 301 },
            { label: "70",  cx: 343 },
            { label: "80",  cx: 385 },
            { label: "90",  cx: 426 },
            { label: "100", cx: 472 }
        ]
        Text {
            x: modelData.cx - 14; y: 168; width: 28; height: 12
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: modelData.label
            color: root.labelColor
            font.family: Theme.uiFont
            font.pixelSize: 10
            renderType: Text.NativeRendering
        }
    }
}
