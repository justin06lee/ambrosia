import QtQuick
import Ambrosia

// Certificate Assistant PKCS#12 Passphrase sheet, pixel-matched to macOS 27.3
// Certificate Assistant.app P12Password.nib (587×106 pt).
Rectangle {
    id: root

    implicitWidth: 587
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string passphrase: ""

    signal cancelClicked()
    signal okClicked(string pw)

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 61; y: 20; width: 113.5; height: 16
        text: "Enter Passphrase:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 178.5; y: 15; width: 389.5; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 387.5; height: 24; radius: 6; color: root.fieldBg
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
                text: root.passphrase; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                onTextEdited: root.passphrase = text
                onAccepted: root.okClicked(root.passphrase)
            }
        }
    }

    Rectangle {
        x: 423; y: 62; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 501; y: 62; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked(root.passphrase) }
    }
}
