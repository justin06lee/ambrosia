import QtQuick
import Ambrosia

// macOS 27.3 Account Apps Selection Pane — pixel-matched to ACUIAccountSetupViewController-view-405x299 (405x299pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string promptText: "Select the apps you want to use with this account:"
    property var apps: []

    width: 405
    height: 299
    implicitWidth: 405
    implicitHeight: 299
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 20
        y: 1.5
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.dark ? "#fbfbfb" : "#050505"
    }

    Rectangle {
        x: 20
        y: 24
        width: 365
        height: 255
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#414040" : "#eaeaea"
    }
}
