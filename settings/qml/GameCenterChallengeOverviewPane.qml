import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKChallengeDetailViewController_OSX.nib (800x450).
Item {
    id: root
    implicitWidth: 800
    implicitHeight: 450
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string categoryText: "Category Label"
    property string titleText: "Title Label"
    property string descriptionText: "Description Label"
    property string challengerText: "Challenged by Challenger Name"
    property string playNowText: "Play Now"
    property string declineText: "Decline"
    signal playNowClicked()
    signal declineClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkAction: dark ? "#d2d2d2" : "#3f3f3f"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 100; y: 297; width: 200; height: 14
        text: root.categoryText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 100; y: 316; width: 200; height: 21
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 18
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 100; y: 342; width: 200; height: 16
        text: root.descriptionText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 508; y: 229; width: 200; height: 16
        text: root.challengerText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 430; y: 275; width: 350; height: 16
        Text {
            anchors.fill: parent
            text: root.playNowText
            color: root.inkAction
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.playNowClicked() }
    }

    Item {
        x: 430; y: 299; width: 350; height: 16
        Text {
            anchors.fill: parent
            text: root.declineText
            color: root.inkAction
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.declineClicked() }
    }
}
