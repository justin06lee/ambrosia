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
    property string statusText: qsTr("OK")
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
        anchors.left: parent.left; anchors.leftMargin: 16; y: root.statusOnly ? 4 : 2; width: Math.max(80, root.width - 218); height: 16
        text: root.supplyName
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    // Low-supply warning triangle (13.5×12.0 pt drawn at x=285.0, y=4.5 when width=478, matching macOS 27.3 27×24 px @2x)
    Canvas {
        id: warnCanvas
        anchors.right: parent.right; anchors.rightMargin: 178.5; y: 3.5; width: 15.5; height: 13.5
        visible: !root.statusOnly && root.warning
        onVisibleChanged: if (visible) requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.fillStyle = root.dark ? "#ffd601" : "#ffcc02"
            ctx.beginPath()
            ctx.moveTo(7.75, 0.8)
            ctx.quadraticCurveTo(8.55, 0.8, 9.05, 1.7)
            ctx.lineTo(14.55, 11.4)
            ctx.quadraticCurveTo(15.05, 12.4, 13.95, 12.85)
            ctx.lineTo(1.55, 12.85)
            ctx.quadraticCurveTo(0.45, 12.4, 0.95, 11.4)
            ctx.lineTo(6.45, 1.7)
            ctx.quadraticCurveTo(6.95, 0.8, 7.75, 0.8)
            ctx.closePath()
            ctx.fill()

            ctx.fillStyle = "#ffffff"
            ctx.fillRect(7.1, 4.3, 1.3, 4.6)
            ctx.beginPath()
            ctx.arc(7.75, 10.6, 0.8, 0, Math.PI * 2)
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { warnCanvas.requestPaint() }
        }
    }

    // Optional filled ink/toner gauge bar (302,2 160×16 when width=478)
    Rectangle {
        anchors.right: parent.right; anchors.rightMargin: 16; y: 2; width: 160; height: 16; radius: 4
        visible: !root.statusOnly && root.level >= 0
        color: root.dark ? "#2c2c2e" : "#e5e5ea"
        border.width: 0.5
        border.color: root.dark ? "#3e3e40" : "#cccccc"
        clip: true
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 1; y: 1; height: 14; radius: 3
            width: Math.max(0, Math.min(158, 158 * root.level))
            color: root.supplyColor
        }
    }

    // Right-aligned status text for OK / Unknown rows (300,4 162×16 when width=478)
    Text {
        anchors.right: parent.right; anchors.rightMargin: 16; y: 4; width: 162; height: 16
        visible: root.statusOnly
        text: root.statusText
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
}
