// macOS 27.3 Software Update completed restarting status pane (Setup Assistant.app/SoftwareUpdateViewController, 422x108).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 422
    implicitHeight: 108
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string statusText: "Update completed. Restarting."

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Canvas {
        id: spinnerCanvas
        x: 20
        y: 46
        width: 16
        height: 16
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()
            ctx.translate(8, 8)
            ctx.strokeStyle = root.isDark ? "#605f5f" : "#b9b9b9"
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                ctx.beginPath()
                ctx.moveTo(0, -3.5)
                ctx.lineTo(0, -6.8)
                ctx.stroke()
                ctx.restore()
            }
            ctx.restore()
        }
    }

    Text {
        x: 44.5
        y: 46
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }
}
