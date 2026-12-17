import QtQuick
import Ambrosia

// Certificate Assistant P12 Passphrase sheet (P12Password, 587x106).
// Pixel-matched against macOS 26 Certificate Assistant.app (P12Password.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 587
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string passphrase: ""

    signal cancelled()
    signal accepted(string passphrase)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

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
