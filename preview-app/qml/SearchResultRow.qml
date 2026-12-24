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

    readonly property color titleInk: "#63686e"
    readonly property color countInk: "#818b94"
    readonly property color bodyInk: "#63686e"

    Text {
        x: 6; y: 6; width: root.width - 80; height: 14
        text: root.title
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: root.width - 69.5; y: 6; width: 65.5; height: 14
        text: root.matchCount
        color: root.countInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 6; y: 25.5; width: root.width - 10; height: 48
        text: root.snippet
        color: root.bodyInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        wrapMode: Text.Wrap
        elide: Text.ElideRight
        maximumLineCount: 3
    }
}
