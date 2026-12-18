import QtQuick
import Ambrosia

// macOS 26 Automator Action Empty Description Pane — pixel-matched to AMDescriptionView-view-346x142 (346x142pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string titleText: "No Selection"
    property string detailText: "No Selection"

    width: 346
    height: 142
    implicitWidth: 346
    implicitHeight: 142
    color: dark ? "#1e1e1e" : "#ffffff"

    Text {
        x: 54
        y: 76
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 19
        font.weight: Font.Bold
        color: root.dark ? "#d1d1d1" : "#404040"
    }

    Text {
        x: 12
        y: 113
        text: root.detailText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#d1d1d1" : "#404040"
    }
}
