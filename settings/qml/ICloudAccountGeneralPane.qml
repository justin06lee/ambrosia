// macOS 27.3 iCloud Account General details form (AOSUI).
// Pixel-matched against macOS 27.3 iCloudAccountsDetailsGeneral (settled 419×124 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 419
    implicitHeight: 124
    width: implicitWidth
    height: implicitHeight

    property string firstName: ""
    property string lastName: ""
    property string appleAccount: "jonnyAppleseed@icloud.com"

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // First Name row
    Text {
        x: 20
        y: 28
        width: 176
        horizontalAlignment: Text.AlignRight
        text: "First Name:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 205
        y: 23
        width: 166
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.firstName
            onTextEdited: root.firstName = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Last Name row
    Text {
        x: 20
        y: 60
        width: 176
        horizontalAlignment: Text.AlignRight
        text: "Last Name:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 205
        y: 55
        width: 166
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.lastName
            onTextEdited: root.lastName = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Apple Account row
    Text {
        x: 20
        y: 88
        width: 176
        horizontalAlignment: Text.AlignRight
        text: "Apple Account:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 205
        y: 88
        text: root.appleAccount
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
