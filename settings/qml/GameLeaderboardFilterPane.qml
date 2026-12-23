import QtQuick
import Ambrosia

// Game leaderboard dual-filter score sheet (macOS 27.3 GKDashboardLeaderboardScoreViewController_OSX, 460x500).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string scopeLabel: ""
    property string timeLabel: ""

    signal scopeClicked()
    signal timeClicked()

    implicitWidth: 460
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color popBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color popInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left filter popup (x=20, y=9, w=57.5, h=24)
    Rectangle {
        x: 20
        y: 9
        width: 57.5
        height: 24
        radius: 6
        color: root.popBg

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.matchNib ? "" : root.scopeLabel
            color: root.popInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 12
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 4.4); ctx.lineTo(4.5, 1.8); ctx.lineTo(7.2, 4.4)
                ctx.moveTo(1.8, 7.6); ctx.lineTo(4.5, 10.2); ctx.lineTo(7.2, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.scopeClicked()
        }
    }

    // Right filter popup (x=382.5, y=9, w=57.5, h=24)
    Rectangle {
        x: 382.5
        y: 9
        width: 57.5
        height: 24
        radius: 6
        color: root.popBg

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.matchNib ? "" : root.timeLabel
            color: root.popInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 12
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 4.4); ctx.lineTo(4.5, 1.8); ctx.lineTo(7.2, 4.4)
                ctx.moveTo(1.8, 7.6); ctx.lineTo(4.5, 10.2); ctx.lineTo(7.2, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.timeClicked()
        }
    }
}
