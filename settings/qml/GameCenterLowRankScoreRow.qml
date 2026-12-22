import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKDashboardLeaderboardScoreLowRankCell_OSX.nib (320x55).
Item {
    id: root
    implicitWidth: 320
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string rankText: "99"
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
        x: 18; y: 10.5; width: 40; height: 33
        text: root.rankText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 28; font.weight: Font.Thin
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 114; y: 11.5; width: 188; height: 15
        text: root.nameText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 114; y: 28.5; width: 188; height: 14
        text: root.scoreText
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
