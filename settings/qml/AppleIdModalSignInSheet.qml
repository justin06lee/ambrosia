import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKModalSignInViewController_OSX.nib (420x191).
Item {
    id: root
    implicitWidth: 420
    implicitHeight: 191
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Sign in with your Apple ID"
    property string promptText: "Enter the password for your Apple ID\n\"fritz@icloud.com\" to confirm purchasing this Great App for $3.99 and also see how this looks with many many lines."
    property string password: ""
    property string errorText: "Incorrect Password."
    property string forgotText: "Forgot Password?"
    signal signInRequested()
    signal forgotClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkPlaceholder: dark ? "#9e9e9e" : "#777777"
    readonly property color inkError: dark ? "#ff4245" : "#ff383c"
    readonly property color linkBlue: dark ? "#0091ff" : "#0088ff"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20; y: 10; width: 380; height: 17
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 30; y: 37; width: 360; height: 48
        text: root.promptText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Light
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        horizontalAlignment: Text.AlignHCenter
    }

    Rectangle {
        x: 41.5; y: 94; width: 242; height: 32; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        Text {
            visible: root.password.length === 0
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: "Password"
            color: root.inkPlaceholder
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
            onTextEdited: root.password = text
        }
    }

    Rectangle {
        x: 297.5; y: 98; width: 80; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Sign In"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.signInRequested() }
    }

    Text {
        x: 20; y: 135; width: 380; height: 16
        text: root.errorText
        color: root.inkError
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 150; y: 163.5; width: 120; height: 15
        Text {
            anchors.fill: parent
            text: root.forgotText
            color: root.linkBlue
            font.family: Theme.uiFont
            font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.forgotClicked() }
    }
}
