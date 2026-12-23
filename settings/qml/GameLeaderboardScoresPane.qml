import QtQuick
import Ambrosia

// Game Center leaderboard scores browser pane (macOS 27.3 GKLeaderboardScoreViewController_OSX, 800x700).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string leaderboardName: "Leaderboard Name"
    property int scopeIndex: 1 // 0: Friends, 1: Global (active in nib)
    property string bannerTitle: root.matchNib ? "Label" : "All Time"
    property string bannerDetail: root.matchNib ? "Multiline Label" : "Compare scores with friends and global players."
    property string timeScopeText: ""

    implicitWidth: 800
    implicitHeight: 700
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color segActiveBg: root.dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 40
        y: 52
        width: 720
        text: root.leaderboardName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 34
    }

    // Friends / Global full-width segmented control (x=40, y=120, w=720, h=24)
    Item {
        x: 40
        y: 120
        width: 720
        height: 24

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: root.ctrlBg
        }

        Rectangle {
            x: root.scopeIndex === 0 ? 0 : 360
            y: 0
            width: 360
            height: 24
            radius: 6
            color: root.segActiveBg
        }

        Item {
            x: 0; y: 0; width: 360; height: 24
            Text {
                anchors.centerIn: parent
                text: "Friends"
                color: root.ctrlInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }
            MouseArea { anchors.fill: parent; onClicked: root.scopeIndex = 0 }
        }

        Item {
            x: 360; y: 0; width: 360; height: 24
            Text {
                anchors.centerIn: parent
                text: "Global"
                color: root.ctrlInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }
            MouseArea { anchors.fill: parent; onClicked: root.scopeIndex = 1 }
        }
    }

    // Summary banner labels
    Text {
        x: 58
        y: 197.5
        text: root.bannerTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 58
        y: 221.5
        width: 680
        text: root.bannerDetail
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Time scope popup (x=686.5, y=363, w=57.5, h=24)
    Rectangle {
        x: 686.5
        y: 363
        width: 57.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.timeScopeText
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 14
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 5.3); ctx.lineTo(5.0, 2.5); ctx.lineTo(8.0, 5.3)
                ctx.moveTo(2.0, 8.7); ctx.lineTo(5.0, 11.5); ctx.lineTo(8.0, 8.7)
                ctx.stroke()
            }
        }
    }

    // Scores collection viewport slot (720x280)
    Item {
        x: 40
        y: 400
        width: 720
        height: 280
    }
}
