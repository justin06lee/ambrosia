import QtQuick
import Ambrosia

// Game Center leaderboard / achievement detail card (macOS 27.3 GKDashboardLeaderboardDetailViewController_OSXNoBubbles, 320x313).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string nameText: root.matchNib ? "Name Label" : "High Score"
    property string descriptionText: root.matchNib ? "Description Label" : "Top score recorded for this leaderboard."
    property string earnedOnText: root.matchNib ? "Earned On Label" : "Earned Today"
    property string infoText: root.matchNib ? "Info Label" : "Verified score"

    signal reportProblemRequested()

    implicitWidth: 320
    implicitHeight: 313
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 125x125 badge slot
    Item {
        x: 97.5
        y: 18
        width: 125
        height: 125
    }

    Text {
        x: 18
        y: 178
        width: 284
        horizontalAlignment: Text.AlignHCenter
        text: root.nameText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 18
    }

    Text {
        x: 18
        y: 207
        width: 284
        horizontalAlignment: Text.AlignHCenter
        text: root.descriptionText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 14
    }

    Text {
        x: 18
        y: 228
        width: 284
        horizontalAlignment: Text.AlignHCenter
        text: root.earnedOnText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Text {
        x: 18
        y: 259
        width: 284
        horizontalAlignment: Text.AlignHCenter
        text: root.infoText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Rectangle {
        x: 102.5
        y: 281
        width: 115.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Report a Problem"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.reportProblemRequested()
        }
    }
}
