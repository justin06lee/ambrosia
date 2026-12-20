// macOS 27.3 iCloud Account General details form (AOSUI).
// Pixel-matched against macOS 27.3 iCloudAccountsDetailsGeneral-view-419x121 (419×121 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 419
    implicitHeight: 121
    width: implicitWidth
    height: implicitHeight

    property string firstName: ""
    property string lastName: ""
    property string appleAccount: "jonnyAppleseed@icloud.com"

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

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
        y: 58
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
        height: 23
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
        y: 86
        width: 176
        horizontalAlignment: Text.AlignRight
        text: "Apple Account:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 205
        y: 86
        text: root.appleAccount
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
