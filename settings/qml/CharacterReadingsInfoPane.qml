// macOS 26 Character Viewer Kanji Readings inspector rows — pixel-matched to
// CVWindowView-view-204x34 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 204
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string kunReading: ""
    property string onReading: ""

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 3
        width: 69.5
        horizontalAlignment: Text.AlignRight
        text: "Kun Reading"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        x: 76
        y: 3
        width: root.width - 78
        text: root.kunReading
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#dfdfdf" : "#232323"
        elide: Text.ElideRight
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 20
        width: 69.5
        horizontalAlignment: Text.AlignRight
        text: "On Reading"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    Text {
        x: 76
        y: 20
        width: root.width - 78
        text: root.onReading
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#dfdfdf" : "#232323"
        elide: Text.ElideRight
        renderType: Text.QtRendering
    }
}
