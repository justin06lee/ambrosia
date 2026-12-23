import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKPickerGroupNearbyCell_OSX.nib (72x128).
Item {
    id: root
    implicitWidth: 72
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string footnoteText: "Footnote"
    property string badgeCount: "2"
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color radarInk: dark ? "#9c9b9b" : "#808080"
    readonly property color badgeRed: dark ? "#ff4245" : "#ff373c"

    onDarkChanged: radarCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia nearby-players person + broadcast radar waves (x=12, y=18, 48x44)
    Canvas {
        id: radarCanvas
        x: 12; y: 18; width: 48; height: 44
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            var c = root.radarInk.toString()
            ctx.strokeStyle = c; ctx.fillStyle = c
            ctx.lineCap = "round"

            var cx = 24, cy = 22
            // Outer & inner signal arcs around head
            ctx.lineWidth = 2.0
            ctx.beginPath(); ctx.arc(cx, cy, 18.2, Math.PI * 0.78, Math.PI * 2.22); ctx.stroke()
            ctx.beginPath(); ctx.arc(cx, cy, 11.8, Math.PI * 0.78, Math.PI * 2.22); ctx.stroke()

            // Person head & shoulders silhouette
            ctx.beginPath(); ctx.arc(cx, cy, 5.2, 0, Math.PI * 2); ctx.fill()
            ctx.beginPath()
            ctx.moveTo(cx - 11.2, 40.5)
            ctx.quadraticCurveTo(cx - 11.2, 31.5, cx, 31.5)
            ctx.quadraticCurveTo(cx + 11.2, 31.5, cx + 11.2, 40.5)
            ctx.closePath(); ctx.fill()
        }
    }

    // Notification badge (x=53.5, y=7.5, 17x17)
    Rectangle {
        x: 53.5; y: 7.5; width: 17; height: 17; radius: 8.5
        visible: root.badgeCount.length > 0
        color: root.badgeRed
        Text {
            anchors.fill: parent
            text: root.badgeCount
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
    }

    Text {
        x: 0; y: 84; width: 72; height: 15
        text: root.footnoteText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
