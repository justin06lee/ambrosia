import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool readOnly: true
    property string statusText: "12 items, 248.4 GB available"
    property bool busy: true
    property real iconScale: 0.283

    signal reloadClicked()

    implicitWidth: 513
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color topLine0: root.dark ? "#000000" : "#d9d9d9"
    readonly property color topLine1: root.dark ? "#1b1919" : "#f2f2f2"
    readonly property color statusInk: root.dark ? "#dad9d9" : "#383838"
    readonly property color iconInk: root.dark ? "#8e8d8d" : "#757575"
    readonly property color reloadFill: root.dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color trackFill: root.dark ? "#565454" : "#c5c5c5"
    readonly property color trackBg: root.dark ? "#393838" : "#e6e6e6"

    Rectangle { anchors.fill: parent; color: root.groundColor }
    Rectangle { x: 0; y: 0;   width: parent.width; height: 0.5; color: root.topLine0 }
    Rectangle { x: 0; y: 0.5; width: parent.width; height: 0.5; color: root.topLine1 }

    // Read-only crossed pencil glyph (x=8, y=3, 13x13)
    Canvas {
        x: 8; y: 3; width: 13; height: 13
        visible: root.readOnly
        property color ink: root.iconInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink; ctx.fillStyle = ink; ctx.lineCap = "round"; ctx.lineJoin = "round"
            // Pencil body
            ctx.lineWidth = 1.6
            ctx.beginPath(); ctx.moveTo(3.5, 10.5); ctx.lineTo(10.0, 4.0); ctx.stroke()
            ctx.beginPath(); ctx.moveTo(2.4, 11.6); ctx.lineTo(3.4, 9.6); ctx.lineTo(4.4, 10.6); ctx.closePath(); ctx.fill()
            // Slash through pencil
            ctx.lineWidth = 1.4
            ctx.beginPath(); ctx.moveTo(3.0, 3.0); ctx.lineTo(10.5, 10.5); ctx.stroke()
        }
    }

    // Centered status summary text
    Text {
        x: 188.5; y: 3; width: 125; height: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<< Do Not Localize >>" : root.statusText
        color: root.statusInk
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    // 8-spoke progress spinner (x=373, y=2, 16x16)
    Canvas {
        x: 373; y: 2; width: 16; height: 16
        visible: root.busy
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var alphas = [0.65, 0.25, 0.25, 0.25, 0.25, 0.35, 0.45, 0.55]
            var rgb = isDark ? "180,180,180" : "90,90,90"
            ctx.lineWidth = 1.6; ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI / 4) - Math.PI / 2
                ctx.strokeStyle = "rgba(" + rgb + "," + alphas[i] + ")"
                ctx.beginPath()
                ctx.moveTo(8 + Math.cos(a) * 3.6, 8 + Math.sin(a) * 3.6)
                ctx.lineTo(8 + Math.cos(a) * 6.5, 8 + Math.sin(a) * 6.5)
                ctx.stroke()
            }
        }
    }

    // Reload circular badge button (x=397, y=3.5, 13x13)
    Canvas {
        x: 397; y: 3.5; width: 13; height: 13
        property color bg: root.reloadFill
        property color cut: root.groundColor
        onBgChanged: requestPaint()
        onCutChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = bg
            ctx.beginPath(); ctx.arc(6.5, 6.5, 5.4, 0, Math.PI * 2); ctx.fill()
            // Inner refresh arc
            ctx.strokeStyle = cut; ctx.lineWidth = 1.25; ctx.lineCap = "round"
            ctx.beginPath(); ctx.arc(6.5, 6.5, 2.8, -0.35 * Math.PI, 1.35 * Math.PI); ctx.stroke()
            ctx.fillStyle = cut
            ctx.beginPath(); ctx.moveTo(6.3, 2.2); ctx.lineTo(8.5, 3.7); ctx.lineTo(6.3, 5.1); ctx.closePath(); ctx.fill()
        }
        MouseArea { anchors.fill: parent; onClicked: root.reloadClicked() }
    }

    // Icon-size pill slider (x=418, y=3, w=80, h=14)
    Item {
        x: 418; y: 3; width: 80; height: 14
        readonly property real thumbW: 20
        readonly property real thumbX: Math.round((width - thumbW) * Math.max(0, Math.min(1, root.iconScale)))
        Rectangle {
            x: 0; y: 5; width: parent.width; height: 4; radius: 2
            color: root.trackBg
            Rectangle {
                x: 0; y: 0; width: parent.parent.thumbX + 10; height: 4; radius: 2
                color: root.trackFill
            }
        }
        Rectangle {
            x: parent.thumbX; y: 0; width: parent.thumbW; height: 14; radius: 7
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }
    }
}
