// FileSharingStopTimerSheet.qml — macOS 26 File Sharing disconnect countdown sheet
// Nib: SharingPrefsExtension.appex/AFPStopWindow-win-426x150 (426x152)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 426
    implicitHeight: 152
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias minutes: minInput.text
    signal cancelClicked()
    signal okClicked(string minutes)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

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
