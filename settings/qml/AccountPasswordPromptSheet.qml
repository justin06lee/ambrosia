// AccountPasswordPromptSheet.qml — macOS 27.3 AccountsUI Credential Password Prompt sheet
// Nib: AccountsUI.framework/ACUICredentialPromptViewController-win-540x498 (540x498)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 540
    implicitHeight: 498
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string accountName: ""
    signal cancelClicked()

    readonly property color labelInk: root.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: root.dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: root.dark ? "#3b3a3a" : "#efefef"

    Text {
        x: 20; y: 20; width: 500; height: 17
        text: "Enter the password for the account \u201c" + root.accountName + "\u201d."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 455; width: 90; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
}
