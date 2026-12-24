// AppleAccountSignInBanner — System Settings Apple Account sign-in banner (macOS 27.3 Golden Gate AccountProfileSignInViewController-view-659x111).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 659
    implicitHeight: 111
    width: 659
    height: 111
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    signal signInRequested()

    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color buttonFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color buttonInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 97
        y: 36.5
        width: 192.5
        height: 16
        text: "Sign in to your Apple Account"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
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
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.buttonInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.signInRequested()
        }
    }
}
