import QtQuick
import Ambrosia

// Preview Sidebar Search Result item, pixel-matched to macOS 27.3
// Preview's SearchResultsSectionItemView.nib (372×79 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 372
    implicitHeight: 79
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string title: "Section Title or Page #"
    property string matchCount: "00 matches"
    property string snippet: "3 lines of\nresults\nin context"

    readonly property color titleInk: dark ? "#7d8287" : "#7c7c7c"
    readonly property color countInk: dark ? "#9fa3a8" : "#666666"
    readonly property color bodyInk: dark ? "#8b8f94" : "#6b6b6b"

    Text {
        x: 4; y: 6; width: root.width - 78; height: 14
        text: root.title
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: root.width - 69.5; y: 6; width: 65.5; height: 14
        text: root.matchCount
        color: root.countInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Light
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 4; y: 25; width: root.width - 8; height: 48
        text: root.snippet
        color: root.bodyInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        wrapMode: Text.Wrap
        elide: Text.ElideRight
        maximumLineCount: 3
    }
}
