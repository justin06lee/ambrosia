// macOS 27.3 System Settings ▸ General ▸ Device Management ▸ About Device Management pane.
// Pixel-matched against macOS 27.3 ADxE_RequestUsername_LearnMore.nib (480×229 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 229
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: "About Device Management"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 20
        y: 44
        width: 440
        wrapMode: Text.WordWrap
        text: "Device management allows you to enroll your device in your organization’s mobile device management (MDM) service using your email address. Your email address is used to identify your organization’s MDM service. Your organization may also use your email address to verify your identity."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 12
        lineHeight: 1.03
    }

    Text {
        x: 20
        y: 119
        width: 440
        wrapMode: Text.WordWrap
        text: "When your device is unenrolled, managed accounts, managed apps, and the associated data, will be deleted from your device."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 12
        lineHeight: 1.03
    }

    Text {
        x: 20
        y: 164
        width: 440
        wrapMode: Text.WordWrap
        text: "To learn more about how your organization will remotely manage this device, contact your organization."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 12
        lineHeight: 1.03
    }
}
