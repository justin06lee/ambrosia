import QtQuick
import Ambrosia

// Game Center leaderboard ranked player row cell (macOS 27.3 GKLeaderboardScoreLowRankCell_OSX, 400x88).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string rankText: "99"
    property string playerName: root.matchNib ? "Name Label" : "Player Name"
    property string subtitleText: root.matchNib ? "Label" : "Friend"
    property string scoreText: root.matchNib ? "Score Label" : "8,920 pts"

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

    Text {
        x: 20
        y: 25.5
        text: root.rankText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 31
    }

    // 56x56 avatar slot
    Item {
        x: 76
        y: 16
        width: 56
        height: 56
    }

    Text {
        x: 152
        y: 16
        text: root.playerName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 152
        y: 56
        text: root.subtitleText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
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
