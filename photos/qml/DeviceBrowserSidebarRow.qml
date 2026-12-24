import QtQuick
import Ambrosia

// Camera & scanner device browser sidebar row with eject, cloud & lock indicators (macOS 27.3 IKDeviceBrowserDataView, 200x22).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "Camera"
    property bool showEject: true
    property bool showCloud: true
    property bool showLocked: true

    signal ejectClicked()

    implicitWidth: 200
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color iconInk: root.dark ? "#9c9b9b" : "#7f7f7f"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 52
        y: 3
        width: 48
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Label" : root.deviceName
        textFormat: Text.PlainText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Eject icon (x=101.5, y=4.5, w=15, h=13)
    Canvas {
        x: 101.5
        y: 4.5
        width: 15
        height: 13
        visible: root.showEject
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.iconInk
            // Triangle
            ctx.beginPath()
            ctx.moveTo(7.5, 1.0)
            ctx.lineTo(13.3, 7.6)
            ctx.lineTo(1.7, 7.6)
            ctx.closePath()
            ctx.fill()
            // Bottom bar
            ctx.beginPath()
            ctx.roundedRect(1.7, 9.5, 11.6, 2.5, 1.0, 1.0)
            ctx.fill()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.ejectClicked()
        }
    }

    // Cloud outline icon (x=124, y=6.5, w=12.5, h=9)
    Canvas {
        x: 124
        y: 6.5
        width: 12.5
        height: 9
        visible: root.showCloud
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.iconInk
            ctx.lineWidth = 1.15
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(3.2, 8.0)
            ctx.lineTo(9.4, 8.0)
            ctx.arc(9.4, 5.9, 2.1, Math.PI * 0.5, -Math.PI * 0.5, true)
            ctx.arc(6.5, 3.8, 2.5, -Math.PI * 0.1, -Math.PI * 0.92, true)
            ctx.arc(3.2, 5.9, 2.1, -Math.PI * 0.55, Math.PI * 0.5, true)
            ctx.closePath()
            ctx.stroke()
        }
    }

    // Padlock icon (x=144, y=3.7, w=12, h=13.8)
    Canvas {
        x: 144
        y: 3.7
        width: 12
        height: 13.8
        visible: root.showLocked
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Shackle
            ctx.strokeStyle = root.iconInk
            ctx.lineWidth = 1.4
            ctx.beginPath()
            ctx.arc(6.0, 4.4, 2.5, Math.PI, 0, false)
            ctx.lineTo(8.5, 6.4)
            ctx.moveTo(3.5, 4.4)
            ctx.lineTo(3.5, 6.4)
            ctx.stroke()
            // Body
            ctx.fillStyle = root.iconInk
            ctx.beginPath()
            ctx.roundedRect(1.8, 6.0, 8.4, 7.0, 1.5, 1.5)
            ctx.fill()
        }
    }
}
