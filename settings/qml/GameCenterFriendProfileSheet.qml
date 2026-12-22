// GameCenterFriendProfileSheet.qml — macOS 27.3 Game Center Friend Profile Details sheet
// Nib: GameCenterAccountsUIPlugin.bundle/FriendDetailsViewController.nib (480x220)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string nickname: "Nickname"
    property string fullName: "Name"
    property string descriptionText: "Description"

    signal reportProblemClicked()
    signal closeClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryColor: dark ? "#828282" : "#919191"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 261; y: 18
        text: root.nickname
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.DemiBold
        color: root.labelColor
    }

    Text {
        x: 261; y: 55
        text: root.fullName
        font.family: Theme.uiFont
        font.pixelSize: 16
        font.weight: Font.DemiBold
        color: root.secondaryColor
    }

    Text {
        x: 261; y: 90
        text: root.descriptionText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 14; y: 182; width: 147; height: 24; radius: 6
        color: repMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Report A Problem"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: repMa
            anchors.fill: parent
            onClicked: root.reportProblemClicked()
        }
    }

    Rectangle {
        x: 405.5; y: 180; width: 58.5; height: 24; radius: 6
        color: clsMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Close"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: clsMa
            anchors.fill: parent
            onClicked: root.closeClicked()
        }
    }
}
