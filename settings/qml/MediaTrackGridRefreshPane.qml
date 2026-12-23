// MediaTrackGridRefreshPane — macOS 27.3 Golden Gate AMPDesktopUI.framework/AMPTrackGridLockup.nib (480x251)
// Media track grid lockup rounded card with title, subtitle, and top-right Refresh action.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 251
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string title: "Title <DO NOT LOCALIZE>"
    property string subtitle: "Subtitle <DO NOT LOCALIZE>"
    signal refreshRequested()

    onDarkChanged: refreshIcon.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Rounded lockup card surface (starts at y: 0.5)
    Rectangle {
        x: 0; y: 0.5; width: parent.width; height: parent.height - 0.5
        radius: 10
        color: root.dark ? "#323131" : "#f5f5f5"
    }

    Text {
        x: 20; y: 19
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 17
        font.weight: Font.Bold
        color: root.dark ? "#ffffff" : "#000000"
    }

    Text {
        x: 20; y: 41
        text: root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#dbdbdb" : "#525252"
    }

    // Top-right "Refresh" button
    Item {
        x: 392; y: 38; width: 68; height: 19

        Canvas {
            id: refreshIcon
            x: 1; y: 2; width: 14; height: 15
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = "#007aff"
                ctx.fillStyle = "#007aff"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                var cx = 7.2, cy = 8.4, r = 5.0
                ctx.beginPath()
                ctx.arc(cx, cy, r, -Math.PI * 0.45, Math.PI * 1.15, false)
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
}
