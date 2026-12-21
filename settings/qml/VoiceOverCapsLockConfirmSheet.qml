import QtQuick
import Ambrosia

// VoiceOver Caps Lock Modifier confirmation sheet (SCRUICapsLockDisableConfirmation, 495x136).
// Pixel-matched against macOS 27.3 ScreenReaderUIServer.app (SCRUICapsLockDisableConfirmation.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 495
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal cancelClicked()
    signal confirmClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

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
