import QtQuick
import QtQuick.Effects
import Ambrosia
import Settings

// One of Displays' scale choices: the top corner of a window as it would
// look at that scale (its lights and scaled sample text running off its
// edge), in a 49×48 point tile; the chosen one ringed in accent.
Item {
    id: tile

    property real factor: 1
    property bool chosen: false
    readonly property real dotSize: Math.max(3.6, Math.min(11.4, 3.6 + Math.max(0, factor - 1.0) * 7.8))
    readonly property int samplePx: Math.max(4, Math.round(4 + Math.max(0, factor - 1.0) * 10))

    width: 49
    height: 48

    Rectangle {
        visible: !Theme.dark && !tile.chosen
        anchors.fill: face
        radius: face.radius
        color: Look.tileWindow
        layer.enabled: visible
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.14
            shadowBlur: 0.32
            shadowVerticalOffset: 1.0
            blurMax: 6
        }
    }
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
            x: Math.max(3.5, tile.dotSize * 0.72)
            y: Math.max(2.5, tile.dotSize * 0.56)
            spacing: Math.max(1.8, tile.dotSize * 0.65)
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
            y: dots.y + tile.dotSize + Math.max(2, tile.dotSize * 0.48)
            width: parent.width
            height: 0.5
            color: Look.hairline
        }
        Text {
            x: dots.x
            y: barRule.y + Math.max(2, tile.dotSize * 0.42)
            width: Math.max(parent.width - x - 1, parent.width * (tile.factor >= 1.7 ? 1.55 : 1.08))
            wrapMode: Text.WordWrap
            text: "Here’s to the crazy ones. The misfits. The rebels. The troublemakers. The round pegs in the square holes. The ones who see things differently."
            color: Theme.color.label.primary
            opacity: 0.90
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
        border.color: Look.dark ? "#429cff" : "#448ee4"
    }
}
