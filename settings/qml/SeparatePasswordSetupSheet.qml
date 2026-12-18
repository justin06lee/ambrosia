import QtQuick
import Ambrosia

// macOS 26 Separate Password Setup Sheet — pixel-matched to MBConvertiCloudToStandardAuthWindow-win-433x324 (433x318pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string newPassword: ""
    property string verifyPassword: ""
    property string passwordHint: ""
    signal submitted(string password, string hint)

    width: 433
    height: 318
    implicitWidth: 433
    implicitHeight: 318
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 20
        y: 20.5
        text: "Create a separate password"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#ffffff" : "#000000"
    }

    // New password
    Text {
        x: 20
        y: 126.5
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "New password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 119.5
        y: 121
        width: 294.5
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.newPassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            selectByMouse: true
            clip: true
            onTextEdited: root.newPassword = text
        }
    }

    // Verify
    Text {
        x: 20
        y: 170.5
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 119.5
        y: 165
        width: 294.5
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.verifyPassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            selectByMouse: true
            clip: true
            onTextEdited: root.verifyPassword = text
        }
    }

    // Password Hint (Recommended)
    Text {
        x: 20
        y: 214.5
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "Password Hint:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Text {
        x: 20
        y: 232.5
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "(Recommended)"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 119.5
        y: 209
        width: 294.5
        height: 46
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            text: root.passwordHint
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            clip: true
            onTextChanged: root.passwordHint = text
        }
    }

    // Action button
    Rectangle {
        x: 379
        y: 274
        width: 34
        height: 24
        radius: 6
        color: okMa.pressed
            ? (root.dark ? "#444444" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.submitted(root.newPassword, root.passwordHint)
        }
    }
}
