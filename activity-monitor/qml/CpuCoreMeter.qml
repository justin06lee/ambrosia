import QtQuick
import Ambrosia

// Activity Monitor vertical 20-segment CPU core usage meter (⌘2),
// matched to live macOS 27.3 Golden Gate CPU Usage (30×89 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property real usage: 1.0          // 0..1 total usage (user + system)
    property real systemUsage: 0.0    // 0..1 red/system portion at bottom
    readonly property int litCount: Math.max(0, Math.min(20, Math.round(usage * 20)))
    readonly property int sysCount: Math.max(0, Math.min(litCount, Math.round(systemUsage * 20)))

    width: 30
    height: 89
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Rectangle {
        anchors.fill: parent
        radius: 5
        color: root.dark ? "#080808" : "#3e3e3e"
        border.width: 1
        border.color: root.dark ? "#0b0b0b" : "#383838"

        Canvas {
            id: segCanvas
            anchors.fill: parent
            property int lit: root.litCount
            property int sys: root.sysCount
            property bool isDark: root.dark
            onLitChanged: requestPaint()
            onSysChanged: requestPaint()
            onIsDarkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                const userRows = ["#bbe7ff", "#7dcefb", "#67c1f7", "#5fbaf5", "#5cb6f4", "#5cb6f4"];
                const sysRows  = ["#ffb8b0", "#ff7466", "#ff5847", "#f24838", "#e63b2e", "#e63b2e"];
                const offRows  = ["#3d4951", "#2a4150", "#233e4f", "#213c4e", "#1f3a4e", "#1f3a4e"];
                for (let i = 0; i < 20; i++) {
                    const fromBottom = 19 - i;
                    const isLit = fromBottom < lit;
                    const isSys = fromBottom < sys;
                    const y = 5 + i * 4;
                    ctx.save();
                    ctx.beginPath();
                    ctx.roundedRect(4, y, 22, 3, 1.5, 1.5);
                    ctx.clip();
                    const rows = !isLit ? offRows : (isSys ? sysRows : userRows);
                    for (let r = 0; r < 6; r++) {
                        ctx.fillStyle = rows[r];
                        ctx.fillRect(4, y + r * 0.5, 22, 0.5);
                    }
                    ctx.restore();
                }
            }
        }
    }
}
