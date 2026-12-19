// macOS 26 Software Update completed restarting status pane (SoftwareUpdateViewController-view-422x108-2).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 422
    implicitHeight: 108

    property bool isDark: Theme.dark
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
            ctx.reset()
            var cx = 8.0
            var cy = 8.0
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 12; i++) {
                var a = (i * 30 - 90) * Math.PI / 180.0
                var alpha = 0.18 + (i / 11.0) * 0.62
                ctx.strokeStyle = root.isDark
                    ? "rgba(180,180,180," + alpha.toFixed(2) + ")"
                    : "rgba(110,110,110," + alpha.toFixed(2) + ")"
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.6, cy + Math.sin(a) * 3.6)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 44.5
        y: 46.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
