import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 130
    implicitHeight: 74
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string rankText: matchNib ? "#00" : "#1"
    property string categoryLabel: matchNib ? "LABEL" : "LEADERBOARD"
    property string subtitleLabel: matchNib ? "Label" : "Friends"
    property string countText: "2"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 15
        width: 120
        height: 16
        text: root.rankText
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        x: 0
        y: 37
        width: 120
        height: 16
        text: root.categoryLabel
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        x: 0
        y: 55
        width: 100
        height: 16
        text: root.subtitleLabel
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        x: 112
        y: 55
        width: 16
        height: 16
        text: root.countText
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }
}
