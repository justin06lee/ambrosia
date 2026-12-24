import QtQuick
import Ambrosia

// Notes inline #tag / @mention autocomplete suggestion row, pixel-matched to
// macOS 27.3 Notes' ICAutoCompleteSuggestionsTableCellView.nib (452×74 pt).
Rectangle {
    id: root

    implicitWidth: 452
    implicitHeight: 74
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string primaryText: "Do not localize"
    property string secondaryText: "Do not localize"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 0; y: 29.5; width: 200; height: 16
        text: root.primaryText
        color: root.labelInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: root.width - 200; y: 29.5; width: 200; height: 16
        text: root.secondaryText
        color: root.labelInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideLeft
    }
}
