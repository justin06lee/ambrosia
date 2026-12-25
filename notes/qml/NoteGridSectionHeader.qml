import QtQuick
import Ambrosia

// Notes gallery grid section header row, pixel-matched to macOS 27.3 Notes'
// ICMNoteGridSectionHeaderView.nib (500×30 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 500
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string title: "Do not localize"

    readonly property color titleInk: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 0; y: 15.5; width: root.width; height: 16
        text: root.title
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
