import QtQuick
import Ambrosia 1.0

// Setup Assistant automatic restart progress pane — macOS 27.3 Golden Gate
// Setup Assistant.app/Restart View.nib (713x326).
Item {
    id: root
    implicitWidth: 713
    implicitHeight: 326

    property bool dark: Theme.dark
    property bool matchNib: false
    property string resumeMessage: "Setup Assistant will resume after restarting."
    property string countdownMessage: "Your computer will automatically restart in 5 seconds."

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#000000"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia brushed-aluminum compact desktop hardware emblem (228x228 at x=0, y=0)
    Canvas {
        id: miniDesktopCanvas
        x: 0
        y: 0
        width: 228
        height: 228
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)

            // Soft contact shadow underneath
            ctx.fillStyle = isDark ? "rgba(0,0,0,0.45)" : "rgba(0,0,0,0.14)"
            ctx.beginPath()
            ctx.roundedRect(30, 155, 168, 8, 4, 4)
            ctx.fill()

            // Aluminum enclosure body
            var bodyGrad = ctx.createLinearGradient(26, 0, 202, 0)
            bodyGrad.addColorStop(0.0, "#a7abaf")
            bodyGrad.addColorStop(0.10, "#eceef0")
            bodyGrad.addColorStop(0.28, "#d4d7da")
            bodyGrad.addColorStop(0.75, "#dcdfe2")
            bodyGrad.addColorStop(0.92, "#f0f2f4")
            bodyGrad.addColorStop(1.0, "#9fa3a7")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.roundedRect(26, 86, 176, 74, 14, 14)
            ctx.fill()

            // Chamfered aluminum top deck (clean, logo-free)
            var topGrad = ctx.createLinearGradient(0, 68, 0, 100)
            topGrad.addColorStop(0.0, "#f2f4f6")
            topGrad.addColorStop(0.65, "#d8dbde")
            topGrad.addColorStop(1.0, "#c3c7cb")
            ctx.fillStyle = topGrad
            ctx.beginPath()
            ctx.moveTo(46, 68)
            ctx.lineTo(182, 68)
            ctx.quadraticCurveTo(198, 69, 202, 92)
            ctx.quadraticCurveTo(199, 100, 184, 100)
            ctx.lineTo(44, 100)
            ctx.quadraticCurveTo(29, 100, 26, 92)
            ctx.quadraticCurveTo(30, 69, 46, 68)
            ctx.closePath()
            ctx.fill()

            // Front dual USB-C ports
            ctx.fillStyle = "#2b2b2d"
            ctx.beginPath()
            ctx.roundedRect(61, 132, 3.6, 12, 1.8, 1.8)
            ctx.roundedRect(82, 132, 3.6, 12, 1.8, 1.8)
            ctx.fill()

            // Status LED
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.arc(147, 138, 1.6, 0, Math.PI * 2)
            ctx.fill()

            // Headphone jack
            ctx.fillStyle = "#1c1c1e"
            ctx.beginPath()
            ctx.arc(164, 138, 3.0, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        x: 0
        y: 236
        width: 713
        height: 16
        text: root.matchNib ? "<DNL> Setup Assistant will resume after these messages" : root.resumeMessage
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 0
        y: 260
        width: 713
        height: 16
        text: root.matchNib ? "<DNL> Your Computer will Auomatically Restart in N Seconds" : root.countdownMessage
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
