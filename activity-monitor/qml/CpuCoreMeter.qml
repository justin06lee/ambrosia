import QtQuick
import Ambrosia

// Activity Monitor vertical 20-segment CPU core usage meter (⌘2),
// pixel-matched to macOS 26's SMCPUUsageCollectionViewItem.nib (30×89 pt).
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
        radius: 4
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
                ctx.clearRect(0, 0, width, height);
                const userRows = ["#bbe7ff", "#7dcefb", "#67c1f7", "#5fbaf5", "#5cb6f4", "#5cb6f4"];
                const sysRows  = ["#ffb8b0", "#ff7466", "#ff5847", "#f24838", "#e63b2e", "#e63b2e"];
                for (let i = 0; i < 20; i++) {
                    const fromBottom = 19 - i;
                    const isLit = fromBottom < lit;
                    const isSys = fromBottom < sys;
                    const y = 5 + i * 4;
                    ctx.save();
                    ctx.beginPath();
                    ctx.roundedRect(4, y, 22, 3, 1.5, 1.5);
                    ctx.clip();
                    if (!isLit) {
                        ctx.fillStyle = isDark ? "#161a1e" : "#4b4b4b";
                        ctx.fillRect(4, y, 22, 3);
                    } else {
                        const rows = isSys ? sysRows : userRows;
                        for (let r = 0; r < 6; r++) {
                            ctx.fillStyle = rows[r];
                            ctx.fillRect(4, y + r * 0.5, 22, 0.5);
                        }
                    }
                    ctx.restore();
                }
            }
        }
    }
}
