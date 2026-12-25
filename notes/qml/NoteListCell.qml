import QtQuick
import Ambrosia

// Notes list row cell (bold title, date + preview snippet), pixel-matched to
// macOS 27.3 Notes' ICMNoteListCellView.nib (300×56 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 300
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string noteTitle: "Do not localize"
    property string dateText: "Do not localize"
    property string snippetText: "Do not localize"
    property bool selected: false

    signal clicked()

    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: dark ? "#d9d9d9" : "#4e4e4e"

    Text {
        x: 19; y: 12.5; width: root.width - 44; height: 16
        text: root.noteTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 19; y: 28.5; width: 88; height: 15
        text: root.dateText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 111; y: 28.5; width: root.width - 139; height: 15
        text: root.snippetText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
