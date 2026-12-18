// macOS 26 iCloud Account General details form (AOSUI).
// Pixel-matched against macOS 26 iCloudAccountsDetailsGeneral-view-419x121 (419×124 pt) in Dark & Light.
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

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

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
        y: 89
        width: 176
        horizontalAlignment: Text.AlignRight
        text: "Apple Account:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 205
        y: 89
        text: root.appleAccount
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
