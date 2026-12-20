// FileSharingStopTimerSheet.qml — macOS 27.3 File Sharing disconnect countdown sheet
// Nib: Sharing.appex/AFPStopWindow-win-426x152 (426x152)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 426
    implicitHeight: 152
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property alias minutes: minInput.text
    signal cancelClicked()
    signal okClicked(string minutes)

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e5e5e5" : "#222222"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Text {
        x: 20; y: 20; width: 386
        text: "There may be users connected to this computer.\nEnter the number of minutes before file sharing is turned off."
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        lineHeight: 1.07
    }

    Rectangle {
        x: 163; y: 67; width: 44; height: 26; radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            id: minInput
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: "10"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            clip: true
            onAccepted: root.okClicked(text)
        }
    }
    Text {
        x: 213; y: 72; width: 80; height: 16
        text: "Minutes"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 256; y: 108; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 334; y: 108; width: 72; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked(root.minutes) }
    }
}
