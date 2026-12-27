import QtQuick
import Ambrosia

// Printer Supply Level row, pixel-matched to macOS 27.3
// PrintingPrivate.framework SupplyBarSingleColor.nib (478×20 pt)
// and SupplyOK_Unkown.nib (478×24 pt when statusOnly is true).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool embedded: false
    property bool statusOnly: false
    property string supplyName: "<Supply Name>"
    property string statusText: "OK"
    property bool warning: true
    property real level: -1 // 0..1 when populated, <0 for unpopulated placeholder
    property color supplyColor: "#1c1c1e"

    implicitWidth: 478
    implicitHeight: statusOnly ? 24 : 20
    width: implicitWidth
    height: implicitHeight
    color: embedded ? "transparent" : (dark ? "#242222" : "#ffffff")

    readonly property color labelInk: dark ? "#ffffff" : "#000000"

    Text {
        x: 16; y: root.statusOnly ? 4 : 2; width: Math.max(80, root.width - 218); height: 16
        text: root.supplyName
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    // Low-supply warning triangle (17×15 at 283.5,2.5 when width=478)
    Canvas {
        id: warnCanvas
        x: root.width - 194.5; y: 2.5; width: 17; height: 15
        visible: !root.statusOnly && root.warning
        onVisibleChanged: if (visible) requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.fillStyle = root.dark ? "#ffd601" : "#ffcc02"
            ctx.beginPath()
            ctx.moveTo(8.5, 0.8)
            ctx.quadraticCurveTo(9.5, 0.8, 10.1, 1.9)
            ctx.lineTo(16.1, 12.6)
            ctx.quadraticCurveTo(16.7, 13.8, 15.5, 14.3)
            ctx.lineTo(1.5, 14.3)
            ctx.quadraticCurveTo(0.3, 13.8, 0.9, 12.6)
            ctx.lineTo(6.9, 1.9)
            ctx.quadraticCurveTo(7.5, 0.8, 8.5, 0.8)
            ctx.closePath()
            ctx.fill()

            ctx.fillStyle = "#ffffff"
            ctx.fillRect(7.8, 4.8, 1.4, 5.2)
            ctx.beginPath()
            ctx.arc(8.5, 11.9, 0.9, 0, Math.PI * 2)
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { warnCanvas.requestPaint() }
        }
    }

    // Optional filled ink/toner gauge bar (302,2 160×16 when width=478)
    Rectangle {
        x: root.width - 176; y: 2; width: 160; height: 16; radius: 4
        visible: !root.statusOnly && root.level >= 0
        color: root.dark ? "#2c2c2e" : "#e5e5ea"
        border.width: 0.5
        border.color: root.dark ? "#3e3e40" : "#cccccc"
        clip: true
        Rectangle {
            x: 1; y: 1; height: 14; radius: 3
            width: Math.max(0, Math.min(158, 158 * root.level))
            color: root.supplyColor
        }
    }

    // Right-aligned status text for OK / Unknown rows (300,4 162×16 when width=478)
    Text {
        x: root.width - 178; y: 4; width: 162; height: 16
        visible: root.statusOnly
        text: root.statusText
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
}
