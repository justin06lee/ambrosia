import QtQuick
import Ambrosia

// Preview PostScript conversion loading view, pixel-matched to macOS 27.3's
// PSContentLoadingView.nib (643×474 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string statusText: "Converting PostScript file..."
    property string pageText: "Page n of n"
    property bool spinning: false

    width: 643
    height: 474
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"

    Canvas {
        visible: root.spinning
        x: 218.5
        y: 221
        width: 32
        height: 32
        property real phase: 0
        NumberAnimation on phase {
            running: root.spinning && !Theme.reduceMotion
            from: 0; to: 12; duration: 900; loops: Animation.Infinite
        }
        onPhaseChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            const cx = width / 2, cy = height / 2;
            const head = Math.floor(phase) % 12;
            for (let i = 0; i < 12; i++) {
                const a = (i / 12) * Math.PI * 2;
                const d = (i - head + 12) % 12;
                const alpha = 0.2 + 0.8 * (1 - d / 12);
                ctx.strokeStyle = root.dark
                    ? ("rgba(224,224,224," + alpha.toFixed(2) + ")")
                    : ("rgba(34,34,34," + alpha.toFixed(2) + ")");
                ctx.lineWidth = 2.4;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.moveTo(cx + Math.cos(a) * 7, cy + Math.sin(a) * 7);
                ctx.lineTo(cx + Math.cos(a) * 13, cy + Math.sin(a) * 13);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 258.5
        y: 229
        width: 170
        text: root.statusText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 258.5
        y: 245
        width: 170
        text: root.pageText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        renderType: Text.NativeRendering
    }
}
