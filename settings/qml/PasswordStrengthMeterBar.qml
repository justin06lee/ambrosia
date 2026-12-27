import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool embedded: false
    property bool matchNib: false
    property real strength: 1.0
    property string strengthLabel: ""

    function scorePassword(pw) {
        if (!pw || pw.length === 0)
            return { strength: 0.0, label: "" };
        let pool = 0;
        if (/[a-z]/.test(pw)) pool += 26;
        if (/[A-Z]/.test(pw)) pool += 26;
        if (/[0-9]/.test(pw)) pool += 10;
        if (/[^a-zA-Z0-9]/.test(pw)) pool += 32;
        const unique = new Set(pw.split("")).size;
        const entropy = pw.length * Math.log2(Math.max(2, pool)) * (unique / pw.length);
        const s = Math.max(0.08, Math.min(1.0, entropy / 72.0));
        const label = s < 0.35 ? qsTr("Weak")
            : s < 0.65 ? qsTr("Fair")
            : s < 0.85 ? qsTr("Good") : qsTr("Strong");
        return { strength: s, label: label };
    }

    implicitWidth: 279
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"

    Rectangle { anchors.fill: parent; visible: !root.embedded; color: root.groundColor }

    Canvas {
        id: barCanvas
        x: 0; y: 0; width: root.width; height: 16
        property real sVal: root.strength
        property bool isDark: root.dark
        onSValChanged: requestPaint()
        onIsDarkChanged: requestPaint()
        onWidthChanged: requestPaint()
        Component.onCompleted: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var bx = 1.0, by = 1.0, bw = Math.max(40.0, width - 2.0), bh = 14.0, br = 3.5

            ctx.save()
            ctx.beginPath()
            ctx.roundedRect(bx, by, bw, bh, br, br)
            ctx.clip()

            var fillW = bw * Math.max(0, Math.min(1, sVal))

            // Top glossy half (y=1..7.5)
            var topGrad = ctx.createLinearGradient(bx, 0, bx + bw, 0)
            topGrad.addColorStop(0.00, "#eb7c69")
            topGrad.addColorStop(0.11, "#f18372")
            topGrad.addColorStop(0.21, "#f89280")
            topGrad.addColorStop(0.31, "#ffa48a")
            topGrad.addColorStop(0.41, "#ffb691")
            topGrad.addColorStop(0.50, "#ffcc92")
            topGrad.addColorStop(0.60, "#ffe595")
            topGrad.addColorStop(0.70, "#fff797")
            topGrad.addColorStop(0.79, "#eafd94")
            topGrad.addColorStop(0.89, "#a1fc8c")
            topGrad.addColorStop(1.00, "#68fa88")
            ctx.fillStyle = topGrad
            ctx.fillRect(bx, by, fillW, bh * 0.5)

            // Bottom saturated half (y=7.5..15)
            var botGrad = ctx.createLinearGradient(bx, 0, bx + bw, 0)
            botGrad.addColorStop(0.00, "#e1270a")
            botGrad.addColorStop(0.11, "#ee3b1e")
            botGrad.addColorStop(0.21, "#fa5732")
            botGrad.addColorStop(0.31, "#ff7443")
            botGrad.addColorStop(0.41, "#ff9447")
            botGrad.addColorStop(0.50, "#ffbc4b")
            botGrad.addColorStop(0.60, "#ffe04f")
            botGrad.addColorStop(0.70, "#fefc52")
            botGrad.addColorStop(0.79, "#abfb44")
            botGrad.addColorStop(0.89, "#00fa38")
            botGrad.addColorStop(1.00, "#00f830")
            ctx.fillStyle = botGrad
            ctx.fillRect(bx, by + bh * 0.5, fillW, bh * 0.5)

            ctx.restore()

            // Outer 1pt vertical-beveled rim (#4b4b4b top -> #000000 bottom)
            var bdrGrad = ctx.createLinearGradient(0, by, 0, by + bh)
            bdrGrad.addColorStop(0.0, "#4b4b4b")
            bdrGrad.addColorStop(0.4, "#242424")
            bdrGrad.addColorStop(1.0, "#000000")
            ctx.beginPath()
            ctx.roundedRect(bx + 0.5, by + 0.5, bw - 1.0, bh - 1.0, br, br)
            ctx.strokeStyle = bdrGrad
            ctx.lineWidth = 1.0
            ctx.stroke()
        }
    }

    Text {
        x: 0; y: 18; width: parent.width; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.strengthLabel
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
}
