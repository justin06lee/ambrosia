import QtQuick
import Ambrosia

// Notes list cell with thumbnail image, pixel-matched to macOS 26
// Notes' ICMNoteListCellWithImageView.nib (300×56 pt).
Rectangle {
    id: root

    implicitWidth: 300
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string title: "New Note"
    property string dateText: "Today"
    property string snippet: "No additional text"
    property url thumbnailSource: ""

    readonly property color titleInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color dateInk: Theme.dark ? "#e8e8e8" : "#222222"
    readonly property color snippetInk: Theme.dark ? "#9c9c9c" : "#6c6c6c"

    Text {
        x: 19; y: 12; width: 225; height: 16
        text: root.title
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 19; y: 28; width: 84; height: 15
        text: root.dateText
        color: root.dateInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 110; y: 28; width: 132; height: 15
        text: root.snippet
        color: root.snippetInk
        font.family: Theme.uiFont
        font.pixelSize: 12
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
