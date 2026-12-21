// ChallengeFriendsHeaderSheet — macOS 27.3 GKChallengePlayerPickerViewController_OSX-view-480x600
// Game Center Challenge Friends player picker sheet with Cancel, centered title, and Send action bar.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 600
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string title: "Challenge Friends"
    signal cancelled()
    signal sent()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 12; y: 8; width: 66; height: 24; radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 12
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
    }

    Rectangle {
        x: 413; y: 8; width: 55; height: 24; radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: "Send"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.sent()
        }
    }
}
