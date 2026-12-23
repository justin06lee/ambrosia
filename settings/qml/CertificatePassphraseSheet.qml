import QtQuick
import Ambrosia

// Certificate Assistant P12 Passphrase sheet (P12Password, 587x106).
// Pixel-matched against macOS 27.3 Certificate Assistant.app (P12Password.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 587
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string passphrase: ""

    signal cancelled()
    signal accepted(string passphrase)

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 61
        y: 20
        width: 113.5
        horizontalAlignment: Text.AlignRight
        text: "Enter Passphrase:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // NSSecureTextField bezel draws 1pt outside AppKit frame (179.5, 16, 387.5x24)
    Rectangle {
        x: 178.5
        y: 15
        width: 389.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passphrase
            onTextEdited: root.passphrase = text
            onAccepted: root.accepted(root.passphrase)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 423
        y: 62
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 501
        y: 62
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.passphrase) }
    }
}
