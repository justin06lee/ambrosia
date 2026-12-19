// macOS 26 Character Viewer Unicode / UTF-8 inspector rows — pixel-matched to
// CVWindowView-view-204x42 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 204
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string unicodeCodePoint: ""
    property string utf8Bytes: ""

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 11
        width: 46
        horizontalAlignment: Text.AlignRight
        text: "Unicode"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        x: 52
        y: 11
        width: root.width - 54
        text: root.unicodeCodePoint
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#dfdfdf" : "#232323"
        elide: Text.ElideRight
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 28.5
        width: 46
        horizontalAlignment: Text.AlignRight
        text: "UTF-8"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        x: 52
        y: 28.5
        width: root.width - 54
        text: root.utf8Bytes
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#dfdfdf" : "#232323"
        elide: Text.ElideRight
        renderType: Text.QtRendering
    }
}
