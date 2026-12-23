import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKNotificationBannerOSX.nib (326x66).
Item {
    id: root
    implicitWidth: 326
    implicitHeight: 66
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string descriptionText: "<<description - do not localize>>"
    signal clicked()

    readonly property color bgColor: dark ? "#4b4b4b" : "#c7c7c7"
    readonly property color inkPrimary: dark ? "#ffffff" : "#000000"

    onDarkChanged: orbCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia chromatic multi-orb arcade badge
    Canvas {
        id: orbCanvas
        x: 30; y: 12; width: 42; height: 42
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Large cyan-blue sphere (top-left)
            var g1 = ctx.createRadialGradient(14, 14, 2, 17, 19, 15)
            g1.addColorStop(0, "#4ce8ff")
            g1.addColorStop(1, "#0b7dff")
            ctx.fillStyle = g1
            ctx.beginPath(); ctx.arc(17, 19, 14, 0, Math.PI * 2); ctx.fill()

            // Gold-green translucent sphere (top-right)
            var g2 = ctx.createRadialGradient(28, 11, 2, 27, 14, 12)
            g2.addColorStop(0, "rgba(255,232,38,0.92)")
            g2.addColorStop(1, "rgba(64,204,92,0.86)")
            ctx.fillStyle = g2
            ctx.beginPath(); ctx.arc(27, 14, 11, 0, Math.PI * 2); ctx.fill()

            // Violet-magenta sphere (bottom-left)
            var g3 = ctx.createRadialGradient(16, 33, 1, 16, 33, 7.5)
            g3.addColorStop(0, "rgba(195,90,255,0.92)")
            g3.addColorStop(1, "rgba(148,40,240,0.88)")
            ctx.fillStyle = g3
            ctx.beginPath(); ctx.arc(16, 33, 7.0, 0, Math.PI * 2); ctx.fill()

            // Coral-pink sphere (bottom-right)
            var g4 = ctx.createRadialGradient(29, 28, 1, 29, 29, 10)
            g4.addColorStop(0, "rgba(255,95,120,0.94)")
            g4.addColorStop(1, "rgba(255,40,110,0.90)")
            ctx.fillStyle = g4
            ctx.beginPath(); ctx.arc(29, 29, 9.6, 0, Math.PI * 2); ctx.fill()
        }
    }

    Text {
        x: 92; y: 25; width: 214; height: 16
        text: root.descriptionText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
