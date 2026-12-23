// SafariWebCrashBanner.qml — macOS 27.3 Safari Webpage Crash Recovery banner
// Nib: Safari.framework/WebCrashBanner.nib (540x32)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 540
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string message: "A problem repeatedly occurred with this webpage."

    signal closeClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color closeCircleColor: dark ? "#757373" : "#a9a9a9"

    color: bgColor

    Canvas {
        id: closeBtn
        x: 9; y: 9; width: 15; height: 15
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.closeCircleColor
            ctx.beginPath()
            ctx.arc(7.5, 7.5, 6.25, 0, Math.PI * 2)
            ctx.fill()

            ctx.strokeStyle = root.bgColor
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(5.0, 5.0)
            ctx.lineTo(10.0, 10.0)
            ctx.moveTo(10.0, 5.0)
            ctx.lineTo(5.0, 10.0)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { closeBtn.requestPaint() }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.closeClicked()
        }
    }

    Text {
        x: 33; y: 8; width: 495
        text: root.matchNib ? "Web crash banner description text (do not localize)" : root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        elide: Text.ElideRight
    }
}
