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
    height: 49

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

        // Uniformly scaled miniature window with fixed line breaks so traffic
        // lights, titlebar and text match the exact wrap & crop across scales.
        Item {
            x: 0
            y: 0
            width: 340
            height: 170
            transform: Scale {
                xScale: tile.zoom
                yScale: tile.zoom
            }

            Row {
                id: dots
                x: 8.0
                y: 4.5
                spacing: 8.0
                Repeater {
                    model: [Theme.windowControls.close, Theme.windowControls.minimize, Theme.windowControls.zoom]
                    Rectangle {
                        required property color modelData
                        width: 12.0
                        height: 12.0
                        radius: 6.0
                        color: modelData
                    }
                }
            }
            Rectangle {
                id: barRule
                x: 0
                y: 20.0
                width: parent.width
                height: Math.max(1.0, 0.7 / tile.zoom)
                color: Theme.dark ? "#545352" : "#c8c8c8"
            }
            Text {
                x: 8.0
                y: 25.5
                width: 340
                wrapMode: Text.NoWrap
                text: "Here\u2019s to the crazy ones. The misfits. The rebels. The\n"
                    + "troublemakers. The round pegs in the square holes. The\n"
                    + "ones who see things differently. They\u2019re not fond of\n"
                    + "rules. And they have no respect for the status quo. You\n"
                    + "can quote them, disagree with them, glorify or vilify\n"
                    + "them. About the only thing you can\u2019t do is ignore them.\n"
                    + "Because they change things. They push the human race"
                color: Theme.color.label.primary
                opacity: 0.90
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                lineHeightMode: Text.FixedHeight
                lineHeight: 15.0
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
