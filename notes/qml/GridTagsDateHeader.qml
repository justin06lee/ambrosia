import QtQuick
import Ambrosia

// Notes gallery Tags + Date composite section header, pixel-matched to macOS 27.3
// Notes' ICMNoteGridTagsWithDateHeaderView.nib (500×115 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 115
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string tagsHeading: "Do not localize"
    property string dateHeading: "Do not localize"

    readonly property color secondaryInk: dark ? "#b5b4b4" : "#4e4e4e"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 0; y: 10; width: root.width; height: 13
        text: root.tagsHeading
        color: root.secondaryInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 10 })
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 0; y: 99.5; width: root.width; height: 16
        text: root.dateHeading
        color: root.labelInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
