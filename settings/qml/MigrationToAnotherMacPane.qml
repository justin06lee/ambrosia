// MigrationToAnotherMacPane.qml — macOS 26 Migration Assistant "To Another Mac" transfer wait view
// Nib: SystemMigration.framework/To Another Mac View-view-648x359 (648x359)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 648
    implicitHeight: 359
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property bool spinning: false
    property int phase: 0

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    onIsDarkChanged: spinnerCanvas.requestPaint()
    onPhaseChanged: spinnerCanvas.requestPaint()

    Timer {
        interval: 80
        repeat: true
        running: root.spinning
        onTriggered: root.phase = (root.phase + 1) % 8
    }

    Text {
        x: 0.5
        y: 21
        text: "Make sure your other Mac is connected to this Mac or on the same network."
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        x: 0.5
        y: 53
        width: 644
        text: "Open the Applications folder, then the Utilities folder, open the Migration Assistant app and select \"From a\nMac\" to transfer information."
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    Canvas {
        id: spinnerCanvas
        x: 0
        y: 338
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cols = root.isDark
                ? ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
                : ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            var cx = 7.75
            var cy = 7.75
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = ((i + root.phase) % 8) * Math.PI / 4 - Math.PI / 2
                ctx.strokeStyle = cols[i]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.5, cy + Math.sin(a) * 3.5)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
    }
}
