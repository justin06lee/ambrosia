import QtQuick
import Ambrosia 1.0

// Configuration profile update password prompt matched to macOS 27.3
// ConfigurationProfilesUI.bundle/ProfileUpdatePassword.nib (490x163).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string heading: "Profile update requires password:"
    property string subtitle: "Enter the profile password to continue."
    property string passwordText: ""
    property string secondaryLabel: "Cancel"
    property string primaryLabel: "Continue"

    signal cancelled()
    signal accepted(string password)

    implicitWidth: 490
    implicitHeight: 163
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 20
        y: 20
        width: 450
        height: 16
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 20
        y: 44
        width: 450
        height: 14
        text: root.matchNib ? "<Do Not Localize>" : root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 19
        y: 65
        width: 452
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            text: root.passwordText
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            clip: true
            onTextEdited: root.passwordText = text
        }
    }

    Rectangle {
        x: 0
        y: 97.5
        width: parent.width
        height: 1
        color: root.ruleColor
    }

    Rectangle {
        x: 256
        y: 119
        width: 101
        height: 24
        radius: 6
        color: secMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "<DoNotLoc>" : root.secondaryLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: secMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 369
        y: 119
        width: 101
        height: 24
        radius: 6
        color: priMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "<DoNotLoc>" : root.primaryLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: priMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.passwordText)
        }
    }
}
