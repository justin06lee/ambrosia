// MediaTrackGridRefreshPane — macOS 26 AMPTrackGridLockup-view-480x251
// Media track grid lockup container with top-right Refresh action and content surface.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 250
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    signal refreshRequested()

    onIsDarkChanged: refreshIcon.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    // Top-right "Refresh" button
    Item {
        x: 392; y: 37; width: 68; height: 19

        Canvas {
            id: refreshIcon
            x: 1; y: 2; width: 14; height: 15
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = "#007aff"
                ctx.fillStyle = "#007aff"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                var cx = 7.2, cy = 8.4, r = 5.0
                ctx.beginPath()
                ctx.arc(cx, cy, r, -Math.PI * 0.45, Math.PI * 1.15, true)
                ctx.stroke()
                // Arrowhead pointing right at top
                ctx.beginPath()
                ctx.moveTo(cx + 0.3, cy - r - 2.3)
                ctx.lineTo(cx + 2.8, cy - r)
                ctx.lineTo(cx + 0.3, cy - r + 2.3)
                ctx.stroke()
            }
        }

        Text {
            x: 19; y: 2.5
            text: "Refresh"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: "#007aff"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.refreshRequested()
        }
    }

    // Content card surface
    Rectangle {
        x: 20; y: 65; width: 440; height: 165
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }
}
