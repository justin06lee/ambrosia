// macOS 26 Finder Get Info tagging header section (InfoWindowTaggingHeaderView-view-265x89).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 265
    implicitHeight: 71
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string modifiedLabel: "Modified:"
    property string modifiedValue: ""

    Text {
        x: 49
        y: 28.5
        text: root.modifiedLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        visible: root.modifiedValue.length > 0
        x: 102
        y: 28.5
        width: root.width - 114
        elide: Text.ElideRight
        text: root.modifiedValue
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Bottom separator hairline: y=69.5, h=1
    Rectangle {
        x: 0
        y: 69.5
        width: root.width
        height: 1
        color: root.dark ? "#393939" : "#dddddd"
    }
}
