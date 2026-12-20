// macOS 27.3 System Settings ▸ Privacy & Security ▸ FileVault Managed Recovery Key view.
// Pixel-matched against macOS 27.3 FDERecovery-view-496x80 (496×80 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 496
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight

    property string title: "Recovery Key"
    property string message: "A recovery key has been set by your company, school, or institution."

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 8
        y: 20
        text: root.title
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 8
        y: 46
        width: 472
        wrapMode: Text.WordWrap
        text: root.message
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }
}
