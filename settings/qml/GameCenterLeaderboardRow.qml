import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKDashboardLeaderboardCell_OSX.nib (320x55).
Item {
    id: root
    implicitWidth: 320
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Title Label"
    property string countText: "Count Label"
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Circular list emblem (x=20, y=7.5, 40x40, black outline + 3 list rows)
    Canvas {
        x: 20; y: 7.5; width: 40; height: 40
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = "#000000"; ctx.fillStyle = "#000000"
            ctx.lineWidth = 1.15
            ctx.beginPath(); ctx.arc(20, 20, 19.2, 0, Math.PI * 2); ctx.stroke()
            var ys = [14.5, 20.0, 25.5]
            for (var i = 0; i < 3; i++) {
                ctx.beginPath(); ctx.arc(12.2, ys[i], 1.15, 0, Math.PI * 2); ctx.fill()
                ctx.fillRect(15.2, ys[i] - 0.9, 13.5, 1.8)
            }
        }
    }

    Text {
        x: 74; y: 12; width: 228; height: 15
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 74; y: 29; width: 228; height: 14
        text: root.countText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
