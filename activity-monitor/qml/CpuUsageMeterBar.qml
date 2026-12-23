import QtQuick
import Ambrosia

// Activity Monitor 20-segment vertical LED CPU core usage meter (macOS 27.3 SMCPUUsageCollectionViewItem, 30x89).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property real level: 1.0

    implicitWidth: 30
    implicitHeight: 89
    width: implicitWidth
    height: implicitHeight

    readonly property color housingBg: root.dark ? "#090909" : "#404040"
    readonly property color outerBg: root.dark ? "#242222" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.outerBg
    }

    // Rounded LED meter housing
    Rectangle {
        anchors.fill: parent
        radius: 4
        color: root.housingBg
    }

    // 20 vertical LED pill segments (x=4, y=5 + i*4, w=22, h=3)
    Repeater {
        model: 20
        delegate: Canvas {
            x: 4
            y: 5 + index * 4
            width: 22
            height: 3
            readonly property bool lit: root.matchNib || ((19 - index) < Math.round(root.level * 20))
            onLitChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                if (!lit) return
                var g = ctx.createLinearGradient(0, 0, 0, 3)
                g.addColorStop(0.0, "#8ed8fc")
                g.addColorStop(0.45, "#67c1f7")
                g.addColorStop(1.0, "#4ea9ef")
                ctx.fillStyle = g
                ctx.beginPath()
                ctx.roundedRect(0, 0, width, height, 1.5, 1.5)
                ctx.fill()
            }
        }
    }
}
