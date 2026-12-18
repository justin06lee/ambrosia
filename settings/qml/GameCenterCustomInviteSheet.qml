// GameCenterCustomInviteSheet.qml — macOS 26 Game Center custom invite message sheet
// Nib: GameCenterUI.framework/GKMultiplayerCustomInviteMessageViewController_OSX-view-480x300 (480x300)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string inviteMessage: ""
    signal doneClicked(string message)

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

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
