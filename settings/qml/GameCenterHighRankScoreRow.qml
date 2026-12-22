import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKDashboardLeaderboardScoreHighRankCell_OSX.nib (320x55).
Item {
    id: root
    implicitWidth: 320
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string rankText: "9,999,999"
    property string nameText: "Name Label"
    property string scoreText: "Score Label"
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 68; y: 11.5; width: 234; height: 16
        text: root.rankText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 68; y: 28.5; width: 71; height: 15
        text: root.nameText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 143; y: 29.5; width: 159; height: 14
        text: root.scoreText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
