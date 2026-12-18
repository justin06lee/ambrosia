// AppleAccountSignInBanner — System Settings Apple Account sign-in banner (macOS 26 AccountProfileSignInViewController-view-659x111).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 659
    implicitHeight: 111
    width: 659
    height: 111
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal signInRequested()

    readonly property color primaryInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color buttonFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color buttonInk: Theme.dark ? "#dfdfdf" : "#232323"

    Text {
        x: 97
        y: 36
        width: 192.5
        height: 16
        text: "Sign in to your Apple Account"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 97
        y: 55
        width: 210.5
        height: 14
        text: "Set up iCloud, the App Store, and more."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 573.5
        y: 43.5
        width: 65.5
        height: 24
        radius: 6
        color: root.buttonFill

        Text {
            anchors.centerIn: parent
            text: "Sign In"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.signInRequested()
        }
    }
}
