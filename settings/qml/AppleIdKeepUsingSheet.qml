import QtQuick
import Ambrosia

// Apple Account Keep Using Signed-In Account sheet (AKKeepUsing, 480x128).
// Pixel-matched against macOS 26 AuthKitUI.framework (AKKeepUsing.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string accountEmail: "example@icloud.com"

    signal useAnotherAccountClicked()
    signal keepUsingClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#2b2b2b"

    Text {
        x: 20; y: 20; width: 440
        text: "\"" + root.accountEmail + "\" is already signed in"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 20; y: 44; width: 395
        text: "You can keep using the already logged in iCloud account or use another one."
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 20; y: 84; width: 150.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Use another account"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.useAnotherAccountClicked() }
    }

    Rectangle {
        x: 267.5; y: 84; width: 192.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Use \"" + root.accountEmail + "\""; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.keepUsingClicked() }
    }
}
