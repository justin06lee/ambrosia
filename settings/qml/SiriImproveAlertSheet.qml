import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate SiriUI.framework/SiriUIImproveSiriAlert.nib (420x311).
Item {
    id: root
    implicitWidth: 420
    implicitHeight: 311
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "\u00abDo Not Localize\u00bb"
    property string bodyText: "\u00abDo Not Localize\u00bb"
    property string linkText: "\u00abDo Not Localize\u00bb"
    property string secondaryButtonText: "\u00abDo Not Localize\u00bb"
    property string primaryButtonText: "\u00abDo Not Localize\u00bb"
    signal learnMoreClicked()
    signal secondaryClicked()
    signal primaryClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color footerFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color btnFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color linkBlue: dark ? "#0091ff" : "#0088ff"

    onDarkChanged: orbCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia luminous voice-assistant aurora orb (65x65).
    Canvas {
        id: orbCanvas
        x: 177; y: 52; width: 65; height: 65
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 32.5, cy = 32.5, r = 31.0
            ctx.save()
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            ctx.clip()

            var base = ctx.createRadialGradient(cx, cy, 4, cx, cy, r)
            base.addColorStop(0.0, "#1d2642")
            base.addColorStop(0.75, "#15192e")
            base.addColorStop(1.0, "#243050")
            ctx.fillStyle = base
            ctx.fillRect(0, 0, 65, 65)

            var g1 = ctx.createRadialGradient(20, 30, 2, 20, 30, 26)
            g1.addColorStop(0.0, "rgba(255, 72, 130, 0.90)")
            g1.addColorStop(1.0, "rgba(255, 72, 130, 0.0)")
            ctx.fillStyle = g1
            ctx.fillRect(0, 0, 65, 65)

            var g2 = ctx.createRadialGradient(42, 22, 2, 42, 22, 24)
            g2.addColorStop(0.0, "rgba(42, 214, 152, 0.85)")
            g2.addColorStop(1.0, "rgba(42, 214, 152, 0.0)")
            ctx.fillStyle = g2
            ctx.fillRect(0, 0, 65, 65)

            var g3 = ctx.createRadialGradient(44, 42, 2, 44, 42, 24)
            g3.addColorStop(0.0, "rgba(48, 174, 255, 0.85)")
            g3.addColorStop(1.0, "rgba(48, 174, 255, 0.0)")
            ctx.fillStyle = g3
            ctx.fillRect(0, 0, 65, 65)

            var core = ctx.createRadialGradient(cx, cy - 1, 0, cx, cy - 1, 14)
            core.addColorStop(0.0, "rgba(255, 255, 255, 0.98)")
            core.addColorStop(0.55, "rgba(230, 236, 255, 0.45)")
            core.addColorStop(1.0, "rgba(255, 255, 255, 0.0)")
            ctx.fillStyle = core
            ctx.fillRect(0, 0, 65, 65)
            ctx.restore()

            ctx.strokeStyle = "rgba(180, 210, 255, 0.35)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.arc(cx, cy, r - 0.5, 0, Math.PI * 2)
            ctx.stroke()
        }
    }

    Text {
        x: 20; y: 148; width: 380; height: 28
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 24
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 184; width: 380; height: 16
        text: root.bodyText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 149.5; y: 209.5; width: 121; height: 16
        Text {
            anchors.fill: parent
            text: root.linkText
            color: root.linkBlue
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreClicked()
        }
    }

    // Bottom action bar box (clipped at bottom edge, r=10 top corners)
    Rectangle {
        x: -5; y: 247; width: 430; height: 69; radius: 10
        color: root.footerFill
    }

    Rectangle {
        x: 115; y: 267; width: 136.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            text: root.secondaryButtonText
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.secondaryClicked() }
    }

    Rectangle {
        x: 263.5; y: 267; width: 136.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            text: root.primaryButtonText
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.primaryClicked() }
    }
}
