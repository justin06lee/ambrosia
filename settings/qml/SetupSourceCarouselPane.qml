import QtQuick
import Ambrosia

// Setup Assistant migration source picker carousel container (macOS 27.3 SourcePickerViewController, 670x160).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal previousClicked()
    signal nextClicked()

    implicitWidth: 670
    implicitHeight: 160
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color arrowInk: root.dark ? "#777777" : "#a2a2a2"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left circular arrow button (x=0, y=70.5, w=26, h=25.5)
    Canvas {
        x: 0
        y: 70.5
        width: 26
        height: 25.5
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.arrowInk
            ctx.lineWidth = 1.75
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.arc(13.0, 12.75, 10.6, 0, Math.PI * 2)
            ctx.stroke()

            ctx.beginPath()
            ctx.moveTo(18.0, 12.75); ctx.lineTo(8.2, 12.75)
            ctx.moveTo(12.2, 8.75); ctx.lineTo(8.0, 12.75); ctx.lineTo(12.2, 16.75)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.previousClicked()
        }
    }

    // Right circular arrow button (x=644, y=67.5, w=26, h=25.5)
    Canvas {
        x: 644
        y: 67.5
        width: 26
        height: 25.5
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.arrowInk
            ctx.lineWidth = 1.75
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.arc(13.0, 12.75, 10.6, 0, Math.PI * 2)
            ctx.stroke()

            ctx.beginPath()
            ctx.moveTo(8.0, 12.75); ctx.lineTo(17.8, 12.75)
            ctx.moveTo(13.8, 8.75); ctx.lineTo(18.0, 12.75); ctx.lineTo(13.8, 16.75)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.nextClicked()
        }
    }
}
