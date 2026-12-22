import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKTurnBasedMatchDetailView.nib (389x400).
Item {
    id: root
    implicitWidth: 389
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string playingWithText: "Playing With Label"
    property string creationDateText: "Creation Date Label"
    property string removeText: "Remove"
    property string doneText: "Done"
    property string playTurnText: "Play Your Turn"
    signal removeClicked()
    signal doneClicked()
    signal playTurnClicked()

    readonly property color bgColor: dark ? "#282828" : "#f0f0f0"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d3d3d3" : "#3c3c3c"
    readonly property color btnFill: dark ? "#383838" : "#dedede"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 20; y: 20; width: 72.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.removeText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeClicked() }
    }

    Rectangle {
        x: 313; y: 20; width: 56; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.doneText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }

    Text {
        x: 18; y: 148; width: 353; height: 19
        text: root.playingWithText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 16
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 173; width: 353; height: 16
        text: root.creationDateText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 139; y: 214; width: 111; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.playTurnText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.playTurnClicked() }
    }
}
