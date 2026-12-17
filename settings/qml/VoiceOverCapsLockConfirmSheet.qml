import QtQuick
import Ambrosia

// VoiceOver Caps Lock Modifier confirmation sheet (SCRUICapsLockDisableConfirmation, 495x136).
// Pixel-matched against macOS 26 ScreenReader.framework (SCRUICapsLockDisableConfirmation.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 495
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark

    signal cancelClicked()
    signal confirmClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#2b2b2b"

    Text {
        x: 101; y: 20; width: 370
        text: "VoiceOver is configured to use Caps Lock as the VoiceOver modifier. Do you want to use Control and Option instead?"
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 311; y: 93; width: 72.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 395.5; y: 93; width: 72.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Confirm"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.confirmClicked() }
    }
}
