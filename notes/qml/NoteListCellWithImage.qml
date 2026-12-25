import QtQuick
import Ambrosia

// Notes list cell with thumbnail image, pixel-matched to macOS 27.3
// Notes' ICMNoteListCellWithImageView.nib (300×56 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 300
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string title: "New Note"
    property string dateText: "Today"
    property string snippet: "No additional text"
    property url thumbnailSource: ""

    readonly property color titleInk: dark ? "#fbfbfb" : "#050505"
    readonly property color dateInk: dark ? "#fbfbfb" : "#050505"
    readonly property color snippetInk: dark ? "#d9d9d9" : "#4e4e4e"

    Text {
        x: 19; y: 12.5; width: 225; height: 16
        text: root.title
        color: root.titleInk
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
        color: root.dateInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 110; y: 28.5; width: 132; height: 15
        text: root.snippet
        color: root.snippetInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Image {
        visible: root.thumbnailSource.toString().length > 0
        x: 252; y: 6; width: 44; height: 44
        source: root.thumbnailSource
        fillMode: Image.PreserveAspectCrop
        clip: true
    }
}
