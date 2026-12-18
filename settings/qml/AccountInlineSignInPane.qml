import QtQuick
import Ambrosia

// macOS 26 Account Inline Sign-In Pane — pixel-matched to AKInlineSignInViewController_OSX-view-323x227 (323x227pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string email: "example@icloud.com"
    signal nextClicked(string email)
    signal createAccountClicked()
    signal forgotPasswordClicked()

    width: 323
    height: 227
    implicitWidth: 323
    implicitHeight: 227
    color: dark ? "#1e1e1e" : "#f6f6f6"

    TextInput {
        x: 28
        y: 26.5
        width: 267
        height: 18
        text: root.email
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#d1d1d1" : "#3e3e3e"
        selectByMouse: true
        onTextEdited: root.email = text
        onAccepted: root.nextClicked(root.email)
    }

    Rectangle {
        x: 91.5
        y: 72
        width: 140
        height: 24
        radius: 6
        color: nextMa.pressed
            ? (root.dark ? "#444444" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Next"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: nextMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.nextClicked(root.email)
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 164.5
        text: "Create new Apple ID"
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.dark ? "#d1d1d1" : "#3d3d3d"

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.createAccountClicked()
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 189.5
        text: "Forgot Apple Account or password?"
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.dark ? "#d1d1d1" : "#3d3d3d"

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgotPasswordClicked()
        }
    }
}
