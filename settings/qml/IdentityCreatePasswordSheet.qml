import QtQuick
import Ambrosia

// System Identity Create Password sheet, pixel-matched to macOS 27.3
// Collaboration.framework CBIdentityPicker.nib (372×178 pt).
Rectangle {
    id: root

    implicitWidth: 372
    implicitHeight: 178
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string headingText: "DNT Choose a password for \u201c%@\u201d."
    property string passwordText: ""
    property string verifyText: ""

    signal helpClicked()
    signal cancelClicked()
    signal createAccountClicked()

    readonly property color labelInk: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 20; y: 20; width: 332; height: 16
        text: root.headingText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 28; y: 60; width: 64; height: 16
        text: "Password:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 99; y: 55; width: 242; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.passwordText; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.passwordText = text
        }
    }

    Text {
        x: 51; y: 94; width: 41; height: 16
        text: "Verify:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 99; y: 89; width: 242; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.verifyText; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.verifyText = text
        }
    }

    Rectangle {
        x: 20; y: 134; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
    Rectangle {
        x: 142; y: 134; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 234; y: 134; width: 118; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Create Account"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.createAccountClicked() }
    }
}
