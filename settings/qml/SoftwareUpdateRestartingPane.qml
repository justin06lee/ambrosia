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
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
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
            var shades = root.isDark
                ? ["#737373", "#646464", "#555555", "#474747", "#3a3a3a", "#323232", "#404040", "#5a5a5a"]
                : ["#9a9a9a", "#a9a9a9", "#b8b8b8", "#c8c8c8", "#d6d6d6", "#e1e1e1", "#cccccc", "#b0b0b0"]
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                ctx.strokeStyle = shades[i]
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
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
