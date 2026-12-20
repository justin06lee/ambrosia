import QtQuick
import Ambrosia

// Directory Utility Active Directory Bind authentication sheet (ADSPanel, 452x218).
// Pixel-matched against macOS 27.3 Directory Utility.app (Active Directory.daplug/ADSPanel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 452
    implicitHeight: 218
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string username: ""
    property string password: ""
    property string computerOU: ""
    property bool useForAuthentication: false
    property bool useForContacts: false

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    // Username
    Text {
        x: 36
        y: 24
        width: 71.5
        horizontalAlignment: Text.AlignRight
        text: "Username:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 114.5
        y: 19
        width: 318.5
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.username
            onTextEdited: root.username = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Password
    Text {
        x: 43.5
        y: 56
        width: 66
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 114.5
        y: 51
        width: 318.5
        height: 26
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
            text: root.password
            onTextEdited: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Computer OU
    Text {
        x: 18
        y: 88
        width: 91.5
        horizontalAlignment: Text.AlignRight
        text: "Computer OU:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 114.5
        y: 83
        width: 318.5
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.computerOU
            onTextEdited: root.computerOU = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Checkboxes
    Item {
        x: 115.5
        y: 116
        width: 170
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.useForAuthentication ? root.checkActiveFill : root.checkFill

            Text {
                visible: root.useForAuthentication
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.dark ? "#e1e1e1" : "#202020"
            }
        }
        Text {
            x: 22
            y: 0
            text: "Use for authentication"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useForAuthentication = !root.useForAuthentication
        }
    }

    Item {
        x: 115.5
        y: 138
        width: 150
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.useForContacts ? root.checkActiveFill : root.checkFill

            Text {
                visible: root.useForContacts
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.dark ? "#e1e1e1" : "#202020"
            }
        }
        Text {
            x: 22
            y: 0
            text: "Use for contacts"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useForContacts = !root.useForContacts
        }
    }

    // Cancel (288, 174, 66x24)
    Rectangle {
        x: 288
        y: 174
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK (366, 174, 66x24)
    Rectangle {
        x: 366
        y: 174
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
