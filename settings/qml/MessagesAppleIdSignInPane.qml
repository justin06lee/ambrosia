// macOS 26 iMessage activation Apple ID sign-in pane (AuthKitUI).
// Pixel-matched against macOS 26 AKLegacyInlineSignInViewController-view-502x265 (502×265 pt) in Dark & Light.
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

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#767676"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color linkColor: dark ? "#d1d1d1" : "#3d3d3d"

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
        color: createArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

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
        color: nextArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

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
