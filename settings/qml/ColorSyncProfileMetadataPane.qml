import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate ColorSync Profile Metadata Pane — pixel-matched to MetaTag-view-487x155 (487x155pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string heading: "Profile Metadata"
    property var entries: []

    width: 487
    height: 155
    implicitWidth: 487
    implicitHeight: 155
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 40
        y: 40.5
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dark ? "#e5e5e5" : "#262626"
    }

    Rectangle {
        x: 40
        y: 63
        width: 407
        height: 52
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }
}
