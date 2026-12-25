// macOS 27.3 Fast User Switching logout wait pane (FUS Logout Pane-view-242x186).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 242
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var activeUsers: []
    property string statusText: "Waiting for users to log out…"

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 0
        y: 5
        width: 242
        height: 135
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e9e9e9"

        ListView {
            anchors.fill: parent
            anchors.margins: 2
            clip: true
            model: root.activeUsers
            delegate: Item {
                width: ListView.view.width
                height: 24
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.dark ? "#fafafa" : "#060606"
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    Canvas {
        id: spinnerCanvas
        x: 0
        y: 150
        width: 16
        height: 16
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 8.0
            var cy = 8.0
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 8; i++) {
                var a = (i * 45 - 90) * Math.PI / 180.0
                var alpha = 0.14 + (i / 7.0) * 0.44
                ctx.strokeStyle = root.dark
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
        x: 24
        y: 148
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }
}
