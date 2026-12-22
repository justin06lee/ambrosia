import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKDashboardTurnDetailViewController_OSX.nib (320x400).
Item {
    id: root
    implicitWidth: 320
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string playingWithText: "Playing With Label"
    property string creationDateText: "Creation Date Label"
    property string secondButtonText: "Second Button"
    property string firstButtonText: "First Button"
    signal secondClicked()
    signal firstClicked()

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
        x: 20; y: 9; width: 280; height: 21
        text: root.playingWithText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 18
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 20; y: 32; width: 280; height: 16
        text: root.creationDateText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 83.5; y: 362; width: 114; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.secondButtonText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.secondClicked() }
    }

    Rectangle {
        x: 205.5; y: 362; width: 94.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.firstButtonText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.firstClicked() }
    }
}
