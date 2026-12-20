// GameCenterCustomInviteSheet.qml — macOS 27.3 Game Center custom invite message sheet
// Nib: GameCenterUI.framework/GKMultiplayerCustomInviteMessageViewController_OSX.nib (480×300)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string inviteMessage: ""
    signal doneClicked(string message)

    readonly property color labelInk: dark ? "#e5e5e5" : "#222222"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#222222"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    Rectangle {
        x: 412; y: 10; width: 56; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Done"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked(root.inviteMessage) }
    }

    TextEdit {
        x: 20; y: 46; width: 440; height: 234
        text: root.inviteMessage
        onTextChanged: root.inviteMessage = text
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        wrapMode: TextEdit.Wrap
        clip: true
    }
}
