// macOS 27.3 Golden Gate iMessage activation Apple ID sign-in pane (AuthKitUI).
// Pixel-matched against macOS 27.3 AKLegacyInlineSignInViewController.nib (502×265 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 502
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight

    property string appleId: ""

    signal createAccountRequested()
    signal nextRequested(string appleId)
    signal forgotPasswordRequested()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#a6a5a5" : "#828282"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color linkColor: "#007aff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 102
        y: 31
        text: "Enter Apple ID"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 14
    }

    Text {
        x: 101
        y: 55
        text: "Sign in with your Apple ID to activate iMessage."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Text {
        x: 107
        y: 81
        text: "Apple ID:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Apple ID text field (x:164.5 y:76 w:232 h:24 r:5)
    Rectangle {
        x: 164.5
        y: 76
        width: 232
        height: 24
        radius: 5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: root.appleId.length === 0
            text: "example@icloud.com"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.appleId
            onTextEdited: root.appleId = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            clip: true
        }
    }

    // Create Apple ID... button (x:165.5 y:137 w:111 h:20)
    Rectangle {
        x: 165.5
        y: 137
        width: 111
        height: 20
        radius: 5
        color: createArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Create Apple ID..."
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: createArea
            anchors.fill: parent
            onClicked: root.createAccountRequested()
        }
    }

    // Next button (x:284.5 y:137 w:111 h:20)
    Rectangle {
        x: 284.5
        y: 137
        width: 111
        height: 20
        radius: 5
        color: nextArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Next"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: nextArea
            anchors.fill: parent
            onClicked: root.nextRequested(root.appleId)
        }
    }

    // Forgot password? link (x:234 y:165)
    Text {
        x: 234
        y: 165
        text: "Forgot password?"
        color: root.linkColor
        font.family: Theme.uiFont
        font.pixelSize: 11

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgotPasswordRequested()
        }
    }
}
