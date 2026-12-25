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
    readonly property real dotSize: Math.max(2.6, Math.min(9.6, 2.8 + Math.max(0, factor - 1.0) * 6.8))
    readonly property int samplePx: Math.max(3, Math.round(3.4 + Math.max(0, factor - 1.0) * 6.8))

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
            x: Math.max(3, tile.dotSize * 0.72)
            y: Math.max(2.5, tile.dotSize * 0.55)
            spacing: Math.max(1.5, tile.dotSize * 0.45)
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
        Rectangle {
            id: barRule
            x: 0
            y: dots.y + tile.dotSize + Math.max(2, tile.dotSize * 0.45)
            width: parent.width
            height: 0.5
            color: Look.hairline
        }
        Text {
            x: dots.x
            y: barRule.y + Math.max(2, tile.dotSize * 0.35)
            width: Math.max(parent.width - x - 1, parent.width * (tile.factor >= 1.7 ? 1.55 : 1.08))
            wrapMode: Text.WordWrap
            text: "Here’s to the crazy ones. The misfits. The rebels. The troublemakers. The round pegs in the square holes. The ones who see things differently."
            color: Theme.color.label.primary
            opacity: 0.86
            font.family: Theme.uiFont
            font.pixelSize: tile.samplePx
            lineHeight: 1.16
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
