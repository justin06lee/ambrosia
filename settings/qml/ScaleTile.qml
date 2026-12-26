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
    // Normalized 0.0 (More Space) .. 1.0 (Larger Text); falls back to factor when unset.
    property real rank: -1
    property bool chosen: false
    readonly property real norm: rank >= 0 ? Math.max(0, Math.min(1, rank))
                                           : Math.max(0, Math.min(1, (factor - 1.0) / 1.5))
    readonly property real zoom: 0.34 + norm * 0.66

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

        // Uniformly scaled miniature window so traffic lights, titlebar and text
        // preserve identical line breaks and smooth proportions across all scale steps.
        Item {
            x: 0
            y: 0
            width: 132
            height: 132
            transform: Scale {
                xScale: tile.zoom
                yScale: tile.zoom
            }

            Row {
                id: dots
                x: 6.5
                y: 5.0
                spacing: 7.5
                Repeater {
                    model: [Theme.windowControls.close, Theme.windowControls.minimize, Theme.windowControls.zoom]
                    Rectangle {
                        required property color modelData
                        width: 13.0
                        height: 13.0
                        radius: 6.5
                        color: modelData
                    }
                }
            }
            Rectangle {
                id: barRule
                x: 0
                y: 23.0
                width: parent.width
                height: Math.max(0.5, 0.6 / tile.zoom)
                color: Look.hairline
            }
            Text {
                x: 6.5
                y: 27.5
                width: 122
                wrapMode: Text.WordWrap
                text: "Here’s to the crazy ones. The troublemakers. The round pegs in the square holes. The ones who see things differently. They’re not fond of rules. And they have no respect for the status quo. You can quote them, disagree with them. About the only thing you can’t do is ignore them. Because they change things."
                color: Theme.color.label.primary
                opacity: 0.90
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                lineHeight: 1.18
                renderType: Text.QtRendering
            }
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
