import QtQuick
import Ambrosia

// Apple Account Forgot Password sheet (AKTooManyAttempts, 480x133).
// Pixel-matched against macOS 27.3 Golden Gate AuthKitUI.framework (AKTooManyAttempts.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 133
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal cancelClicked()
    signal forgotPasswordClicked()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color accentFill: dark ? "#353333" : "#ebebeb"

    Text {
        x: 106; y: 17; width: 354
        text: "Did you forget your password?"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 106; y: 39; width: 354
        text: "Your password was entered incorrectly more than once. For your protection, you will need to retrieve it before continuing."
        wrapMode: Text.WordWrap
        lineHeight: 14; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText
    }

    Rectangle {
        x: 106; y: 89; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 327.5; y: 89; width: 132.5; height: 24; radius: 7; color: root.accentFill
        Text { anchors.centerIn: parent; text: "Forgot Password?"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.forgotPasswordClicked() }
    }
}
