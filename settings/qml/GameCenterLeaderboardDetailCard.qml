import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKDashboardLeaderboardDetailViewController_OSX.nib (320x438).
Item {
    id: root
    implicitWidth: 320
    implicitHeight: 438
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string nameText: "Name Label"
    property string descriptionText: "Description Label"
    property string earnedOnText: "Earned On Label"
    property string infoText: "Info Label"
    property string reportButtonText: "Report a Problem"
    signal reportClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18; y: 178; width: 284; height: 21
        text: root.nameText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 18
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 207; width: 284; height: 17
        text: root.descriptionText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 228; width: 284; height: 14
        text: root.earnedOnText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 384; width: 284; height: 14
        text: root.infoText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 102.5; y: 406; width: 115.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.reportButtonText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.reportClicked() }
    }
}
