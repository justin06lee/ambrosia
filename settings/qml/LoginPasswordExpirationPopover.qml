// LoginPasswordExpirationPopover.qml — Login screen password expiration popover
// Reference: macOS 26 LUIPasswordExpirationPopoverPortrait-view-260x156 (opaque 260x152)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 260
    implicitHeight: 152
    width: implicitWidth
    height: implicitHeight

    property string titleText: "Password Expiration"

    signal changePasswordClicked()
    signal continueClicked()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#242424"
    readonly property color buttonBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color buttonText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.textColor
    }

    Rectangle {
        x: 16
        y: 76
        width: 228
        height: 28
        radius: 14
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Change Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.changePasswordClicked()
        }
    }

    Rectangle {
        x: 16
        y: 108
        width: 228
        height: 28
        radius: 14
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
