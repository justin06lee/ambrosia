import QtQuick
import Ambrosia

// macOS 27.3 Account Inline Sign-In Pane — pixel-matched to AKInlineSignInViewController_OSX-view-323x227 (323x227pt)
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
    color: dark ? "#242222" : "#ffffff"

    // Rounded stacked credential frame (20..303, 20..52, 0.5pt rim + middle hairline)
    Rectangle {
        x: 20
        y: 20
        width: 283
        height: 32
        radius: 4
        color: "transparent"
        border.width: 0.5
        border.color: root.dark ? "#5b5959" : "#7f7f7f"

        Rectangle {
            x: 0.5
            y: 15.5
            width: parent.width - 1
            height: 0.5
            color: root.dark ? "#3f3e3e" : "#bfbfbf"
        }
    }

    TextInput {
        x: 28
        y: 26.5
        width: 267
        height: 18
        text: root.email
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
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
            ? (root.dark ? "#4a4949" : "#dfdfdf")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Next"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.dark ? "#e5e5e5" : "#262626"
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
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        color: "#007aff"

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
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        color: "#007aff"

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgotPasswordClicked()
        }
    }
}
