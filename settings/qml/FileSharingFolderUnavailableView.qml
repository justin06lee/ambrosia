// macOS 26 System Settings ▸ General ▸ Sharing ▸ File Sharing unavailable folder view.
// Pixel-matched against macOS 26 AFPStopWindow-view-242x139 (242×139 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 242
    implicitHeight: 139
    width: implicitWidth
    height: implicitHeight

    property string message: "You can't give other users access to this shared folder because it isn't available."

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 15
        y: 20
        width: 212
        wrapMode: Text.WordWrap
        text: root.message
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        lineHeight: 1.03
    }
}
