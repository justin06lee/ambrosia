// macOS 27.3 Golden Gate Compact inline Apple ID sign-in pane (AuthKitUI).
// Pixel-matched against macOS 27.3 AKShortInlineSignInViewController-view-337x265 (337×265 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 337
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight

    property string appleId: ""

    signal skipped()
    signal nextRequested(string appleId)
    signal createAccountRequested()
    signal forgotPasswordRequested()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#9a9a9a" : "#929292"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color accentFill: dark ? "#353333" : "#ebebeb"
    readonly property color linkColor: dark ? "#9a9a9a" : "#767676"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 40
        y: 24
        text: "Apple ID:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Apple ID text field (x:104.5 y:19 w:176 h:26 r:6)
    Rectangle {
        x: 104.5
        y: 19
        width: 176
        height: 26
        radius: 7.5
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
            font.pixelSize: 13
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
            font.pixelSize: 13
            clip: true
        }
    }

    // Not Now button (x:105.5 y:96 w:80 h:24)
    Rectangle {
        x: 105.5
        y: 96
        width: 80
        height: 24
        radius: 7
        color: skipArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Not Now"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: skipArea
            anchors.fill: parent
            onClicked: root.skipped()
        }
    }

    // Next button (x:199.5 y:96 w:80 h:24)
    Rectangle {
        x: 199.5
        y: 96
        width: 80
        height: 24
        radius: 7
        color: nextArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.accentFill

        Text {
            anchors.centerIn: parent
            text: "Next"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: nextArea
            anchors.fill: parent
            onClicked: root.nextRequested(root.appleId)
        }
    }

    // Bottom links (y:251)
    Text {
        x: 54
        y: 251
        text: "Create new Apple ID..."
        color: root.linkColor
        font.family: Theme.uiFont
        font.pixelSize: 11

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.createAccountRequested()
        }
    }

    Text {
        x: 189
        y: 251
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
