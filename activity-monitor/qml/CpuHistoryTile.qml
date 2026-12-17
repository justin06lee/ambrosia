import QtQuick
import Ambrosia

// Activity Monitor per-core CPU History collection tile (⌘3), pixel-matched
// to macOS 26's SMCPUHistoryCollectionViewItem.nib (202×42 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string coreLabel: "Core"
    property var samples: []   // optional array of { user: 0..1, sys: 0..1 }

    width: 202
    height: 42
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Canvas {
        x: 2
        y: 2
        width: root.width - 4
        height: root.height - 4
        visible: root.samples.length > 0
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const n = root.samples.length;
            if (n <= 0) return;
            const step = width / Math.max(1, n);
            for (let i = 0; i < n; i++) {
                const s = root.samples[i];
                const u = Math.max(0, Math.min(1, s.user || 0));
                const sys = Math.max(0, Math.min(1 - u, s.sys || 0));
                const x = i * step;
                const sh = sys * height;
                const uh = u * height;
                if (sh > 0) {
                    ctx.fillStyle = "#ff453a";
                    ctx.fillRect(x, height - sh, Math.ceil(step), sh);
                }
                if (uh > 0) {
                    ctx.fillStyle = "#48b6ee";
                    ctx.fillRect(x, height - sh - uh, Math.ceil(step), uh);
                }
            }
        }
        Connections {
            target: root
            function onSamplesChanged() { parent.requestPaint(); }
        }
    }

    Text {
        x: 6
        y: 6
        text: root.coreLabel
        color: "#ffffff"
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }
}
