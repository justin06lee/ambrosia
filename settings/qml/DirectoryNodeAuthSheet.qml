import QtQuick
import Ambrosia

// macOS 27.3 DirectoryEditor.framework AuthToNodeSheet.nib (400x164):
// Directory node authentication sheet with User Name/Password fields, Cancel, and OK.
Item {
    id: root
    implicitWidth: 400
    implicitHeight: 164

    property bool dark: Theme.dark
    property bool matchNib: false

    property string promptText: matchNib ? "<DNL>" : "Authenticate to directory node:"
    property string userName: ""
    property string password: ""

    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 360
        text: root.promptText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
    }

    Text {
        x: 19.5
        y: 48
        width: 73.5
        horizontalAlignment: Text.AlignRight
        text: "User Name:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 101
        y: 44
        width: 279
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            onTextEdited: root.userName = text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    Text {
        x: 29
        y: 80
        width: 64
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 101
        y: 76
        width: 279
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            onTextEdited: root.password = text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Cancel button
    Rectangle {
        x: 200
        y: 120
        width: 84
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // OK button
    Rectangle {
        x: 296
        y: 120
        width: 84
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
