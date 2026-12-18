// macOS 26 System Settings ▸ Privacy & Security ▸ FileVault Recovery Key view.
// Pixel-matched against macOS 26 FDERecovery-view-496x143 (496×143 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 496
    implicitHeight: 143
    width: implicitWidth
    height: implicitHeight

    property string recoveryKey: "WWWW-XXXX-YYYY-ZZZZ"

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 8
        y: 20
        width: 478
        wrapMode: Text.WordWrap
        text: "The recovery key is a code which can be used to unlock the disk if you forget your password."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 1.12
    }

    Text {
        x: 8
        y: 63
        width: 454
        wrapMode: Text.WordWrap
        text: "Make a copy of this code and store it in a safe place. If you forget your password and lose the recovery key, all the data on your disk will be lost."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 1.15
    }

    Text {
        x: 28
        y: 105
        text: root.recoveryKey
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.weight: Font.Bold
    }
}
