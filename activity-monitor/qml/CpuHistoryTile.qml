import QtQuick
import Ambrosia

// Activity Monitor per-core CPU History collection tile (⌘3), matched to
// live macOS 27.3 Golden Gate CPU History (pure #000000 canvas in Dark & Light,
// white core label, green user / red system history ticks).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string coreLabel: "Core"
    property var samples: []   // optional array of { user: 0..1, sys: 0..1 }

    width: 202
    height: 42
    color: "#000000"

    Canvas {
        LayoutMirroring.enabled: false
        anchors.fill: parent
        anchors.margins: 2
        visible: root.samples.length > 0
        onPaint: {
            const ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            const n = root.samples.length;
            if (n <= 0) return;
            const colW = 3;
            const colStep = 4;
            const maxCols = Math.max(1, Math.floor(width / colStep));
            const count = Math.min(n, maxCols);
            const startIdx = n - count;
            const segH = 2;
            const segStep = 3;
            const maxSegs = Math.max(1, Math.floor(height / segStep));
            for (let k = 0; k < count; k++) {
                const s = root.samples[startIdx + k];
                const u = Math.max(0, Math.min(1, s.user || 0));
                const sys = Math.max(0, Math.min(1 - u, s.sys !== undefined ? s.sys : (s.system || 0)));
                const x = width - (count - k) * colStep + 1;
                const sysSegs = Math.round(sys * maxSegs);
                const usrSegs = Math.round(u * maxSegs);
                for (let r = 0; r < sysSegs + usrSegs && r < maxSegs; r++) {
                    ctx.fillStyle = r < sysSegs ? "#ff3b30" : "#2fd046";
                    ctx.fillRect(x, height - (r + 1) * segStep + 1, colW, segH);
                }
            }
        }
        Connections {
            target: root
            function onSamplesChanged() { parent.requestPaint(); }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 4
        anchors.right: parent.right
        anchors.rightMargin: 4
        y: 4.5
        horizontalAlignment: Text.AlignLeft
        elide: Text.ElideRight
        text: root.coreLabel
        color: "#ffffff"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 500
        font.letterSpacing: -0.25
        font.variableAxes: ({ "opsz": 13, "wght": 540 })
        renderType: Text.NativeRendering
    }
}
