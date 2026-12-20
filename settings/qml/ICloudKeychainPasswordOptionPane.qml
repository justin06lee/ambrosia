// macOS 27.3 System Settings ▸ Apple Account ▸ iCloud Keychain Security Code Transition pane.
// Pixel-matched against macOS 27.3 CoreCDPUI CDPOption.nib (445×204 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 445
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight

    signal nextRequested()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 0
        width: 440
        wrapMode: Text.WordWrap
        text: "iCloud keychain will now use your password instead of your iCloud security code."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    // Next button (x:392.5 y:180 w:52.5 h:24)
    Rectangle {
        x: 392.5
        y: 180
        width: 52.5
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Next"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.nextRequested()
        }
    }
}
