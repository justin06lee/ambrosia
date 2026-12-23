import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate CoreCDPUI.framework/CDPTrustedDeviceViewItem.nib (106x106).
Item {
    id: root
    implicitWidth: 106
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string deviceName: "Emily Parker's iPhone"
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"

    onDarkChanged: deviceCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia brushed-aluminum compact desktop emblem (no Apple logo).
    Canvas {
        id: deviceCanvas
        x: 31; y: 10; width: 44; height: 44
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Top deck trapezoid with rounded corners
            var topGrad = ctx.createLinearGradient(0, 13, 0, 22)
            topGrad.addColorStop(0, "#dfdfdf")
            topGrad.addColorStop(1, "#c4c5c7")
            ctx.fillStyle = topGrad
            ctx.beginPath()
            ctx.moveTo(9, 13.5)
            ctx.lineTo(35, 13.5)
            ctx.quadraticCurveTo(38, 13.5, 40, 17.5)
            ctx.lineTo(40, 21)
            ctx.lineTo(4, 21)
            ctx.lineTo(4, 17.5)
            ctx.quadraticCurveTo(6, 13.5, 9, 13.5)
            ctx.closePath()
            ctx.fill()

            // Brushed aluminum front chassis
            var frontGrad = ctx.createLinearGradient(4, 0, 40, 0)
            frontGrad.addColorStop(0.0, "#a7a8aa")
            frontGrad.addColorStop(0.12, "#dadbdc")
            frontGrad.addColorStop(0.5, "#cfd0d2")
            frontGrad.addColorStop(0.88, "#dcdde0")
            frontGrad.addColorStop(1.0, "#a2a3a5")
            ctx.fillStyle = frontGrad
            ctx.beginPath()
            ctx.moveTo(4, 19.5)
            ctx.lineTo(40, 19.5)
            ctx.lineTo(40, 31.5)
            ctx.quadraticCurveTo(40, 33.5, 36.5, 33.5)
            ctx.lineTo(7.5, 33.5)
            ctx.quadraticCurveTo(4, 33.5, 4, 31.5)
            ctx.closePath()
            ctx.fill()

            // Subtle dark underside recess
            ctx.fillStyle = "rgba(0,0,0,0.22)"
            ctx.fillRect(7, 33.2, 30, 1.0)

            // Twin front USB-C slots & status indicator
            ctx.fillStyle = "#2b2c2e"
            ctx.fillRect(11.5, 27.5, 1.3, 3.0)
            ctx.fillRect(15.5, 27.5, 1.3, 3.0)
            ctx.fillStyle = "#f2f2f2"
            ctx.beginPath(); ctx.arc(28.5, 29.0, 0.7, 0, Math.PI * 2); ctx.fill()
            ctx.fillStyle = "#2b2c2e"
            ctx.beginPath(); ctx.arc(32.5, 29.0, 0.9, 0, Math.PI * 2); ctx.fill()
        }
    }

    Text {
        x: 9; y: 57; width: 88; height: 28
        text: root.deviceName
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight; lineHeight: 14
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
