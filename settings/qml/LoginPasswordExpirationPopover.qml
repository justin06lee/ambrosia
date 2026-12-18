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

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color buttonBg: dark ? "#303030" : "#e3e3e3"
    readonly property color buttonText: dark ? "#dfdfdf" : "#232323"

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
