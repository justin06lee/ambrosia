import QtQuick
import Ambrosia

// macOS 26 Account Apps Selection Pane — pixel-matched to ACUIAccountSetupViewController-view-405x299 (405x299pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string promptText: "Select the apps you want to use with this account:"
    property var apps: []

    width: 405
    height: 299
    implicitWidth: 405
    implicitHeight: 299
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 20
        y: 1.5
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 20
        y: 24
        width: 365
        height: 255
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#dddddd"
    }
}
