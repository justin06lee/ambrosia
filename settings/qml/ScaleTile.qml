import QtQuick
import Ambrosia
import Settings

// One of Displays' scale choices: the top corner of a window as it would
// look at that scale (its lights and scaled sample text running off its
// edge), in a 49×40 point landscape tile; the chosen one ringed in accent.
Item {
    id: tile

    property real factor: 1
    property bool chosen: false
    readonly property real dotSize: Math.max(2.5, Math.min(7.5, 4.4 * factor))
    readonly property int samplePx: Math.max(3, Math.round(6.2 * factor))

    width: 49
    height: 48

    Rectangle {
        id: face
        anchors.fill: parent
        anchors.margins: 2.5
        radius: 5.5
        color: Look.tileWindow
        border.width: 0.5
        border.color: Theme.dark ? "#424140" : "#d8d8d8"
        clip: true

        Row {
            id: dots
            x: Math.max(3, tile.dotSize * 0.9)
            y: Math.max(3, tile.dotSize * 0.85)
            spacing: Math.max(1.5, tile.dotSize * 0.52)
            Repeater {
                model: [Theme.windowControls.close, Theme.windowControls.minimize, Theme.windowControls.zoom]
                Rectangle {
                    required property color modelData
                    width: tile.dotSize
                    height: tile.dotSize
                    radius: width / 2
                    color: modelData
                }
            }
        }
        Text {
            x: dots.x
            y: dots.y + tile.dotSize + Math.max(2.5, tile.dotSize * 0.7)
            width: parent.width - x - 2
            wrapMode: Text.WordWrap
            text: "Here’s to the crazy ones. The misfits. The rebels. The troublemakers. The round pegs in the square holes. The ones who see things differently."
            color: Theme.color.label.primary
            opacity: 0.82
            font.family: Theme.uiFont
            font.pixelSize: tile.samplePx
            lineHeight: 1.18
            renderType: Text.NativeRendering
        }
    }
    Rectangle {
        visible: tile.chosen
        anchors.fill: parent
        anchors.margins: 0.5
        radius: 7.5
        color: "transparent"
        border.width: 2.5
        border.color: Look.accentBlue
    }
}
