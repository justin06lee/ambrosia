import QtQuick
import Ambrosia

// Game Center leaderboard top-rank highlight cell (macOS 27.3 GKLeaderboardScoreHighRankCell_OSX, 400x88).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string playerName: root.matchNib ? "Large Title" : "Player Name"
    property string rankText: "99"
    property string scoreText: root.matchNib ? "Score Label" : "12,450 pts"

    implicitWidth: 400
    implicitHeight: 88
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 56x56 avatar slot
    Item {
        x: 20
        y: 16
        width: 56
        height: 56
    }

    Text {
        x: 96
        y: 16
        text: root.playerName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 24
    }

    Text {
        x: 96
        y: 49
        text: root.rankText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 18
    }

    Text {
        x: 318
        y: 37
        text: root.scoreText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }
}
