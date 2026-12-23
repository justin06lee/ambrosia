import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKPickerGroupCell_OSX.nib (72x128).
Item {
    id: root
    implicitWidth: 72
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool matchNib: true
    property string footnoteText: "Footnote"
    property string captionText: "Caption"
    property bool showNearbyBadge: true
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bottom-right nearby badge box (x=55, y=58, 20x20, clipped cleanly at tile edge)
    Rectangle {
        x: 55; y: 58; width: 20; height: 20
        visible: root.showNearbyBadge
        color: "#f0f0f0"

        Canvas {
            x: 1.5; y: 2; width: 17; height: 15
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = "#525252"; ctx.fillStyle = "#525252"
                ctx.lineCap = "round"
                var cx = 8.5, cy = 7.5
                ctx.lineWidth = 0.9
                ctx.beginPath(); ctx.arc(cx, cy, 6.4, Math.PI * 0.78, Math.PI * 2.22); ctx.stroke()
                ctx.beginPath(); ctx.arc(cx, cy, 4.1, Math.PI * 0.78, Math.PI * 2.22); ctx.stroke()
                ctx.beginPath(); ctx.arc(cx, cy, 1.8, 0, Math.PI * 2); ctx.fill()
                ctx.beginPath()
                ctx.moveTo(cx - 3.9, 13.8)
                ctx.quadraticCurveTo(cx - 3.9, 10.6, cx, 10.6)
                ctx.quadraticCurveTo(cx + 3.9, 10.6, cx + 3.9, 13.8)
                ctx.closePath(); ctx.fill()
            }
        }
    }

    Text {
        x: 0; y: 85; width: 72; height: 15
        text: root.footnoteText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 0; y: 102; width: 72; height: 13
        text: root.captionText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 10
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
