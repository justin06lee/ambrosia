import QtQuick
import Ambrosia
import TextEditor

// A row of joined buttons on one rounded face, as the format bar's B I U S
// and its four alignments: a short rule between two that aren't chosen, a
// lighter face under each that is. `segments` are { key, on } with either
// a `glyph` (glyphs.js) or a `letter` and how it is set (bold, italic,
// underline, strike).
Rectangle {
    id: group

    property var segments: []
    readonly property real each: width / Math.max(1, segments.length)
    signal tapped(string key)

    height: Look.control
    radius: Look.controlRadius
    color: Look.controlFill
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24)

    Item {
        anchors.fill: parent
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        Repeater {
            model: group.segments
            Item {
            id: segment
            required property var modelData
            required property int index
            readonly property bool first: index === 0
            readonly property bool last: index === group.segments.length - 1
            x: index * group.each
            width: group.each
            height: group.height
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: modelData.key
            Accessible.checked: !!modelData.on
            Keys.onSpacePressed: (event) => { group.tapped(segment.modelData.key); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } group.tapped(segment.modelData.key); event.accepted = true; }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } group.tapped(segment.modelData.key); event.accepted = true; }

            Rectangle {
                anchors.fill: parent
                visible: segment.modelData.on || area.pressed
                color: segment.modelData.on ? Look.controlChosen : Look.controlPressed
                topLeftRadius: segment.modelData.on || segment.first ? group.radius : 0
                bottomLeftRadius: segment.modelData.on || segment.first ? group.radius : 0
                topRightRadius: segment.modelData.on || segment.last ? group.radius : 0
                bottomRightRadius: segment.modelData.on || segment.last ? group.radius : 0
            }
            Rectangle {
                visible: segment.activeFocus
                anchors.fill: parent
                radius: group.radius
                color: "transparent"
                border.width: 2
                border.color: Theme.accent.bg
            }
            // The rule before it, unless a chosen face is on either side.
            Rectangle {
                visible: !segment.first && !segment.modelData.on && !group.segments[segment.index - 1].on
                x: -0.5
                y: 5
                width: 1
                height: parent.height - 10
                color: Look.segmentRule
            }
            Glyph {
                visible: !!segment.modelData.glyph || (!!segment.modelData.italic && segment.modelData.letter === "I")
                anchors.centerIn: parent
                name: segment.modelData.glyph ?? "italicI"
                size: 15
                color: segment.modelData.on ? "#ffffff" : Look.glyph
            }
            Text {
                visible: !!segment.modelData.letter && !(!!segment.modelData.italic && segment.modelData.letter === "I")
                anchors.centerIn: parent
                text: segment.modelData.letter ?? ""
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: segment.modelData.bold ? 700 : (Look.dark ? 500 : 400)
                font.variableAxes: ({ "opsz": 12 })
                font.italic: !!segment.modelData.italic
                font.underline: !!segment.modelData.underline
                color: segment.modelData.on ? "#ffffff" : Look.glyph
                renderType: Text.NativeRendering
            }
            Rectangle {
                visible: !!segment.modelData.strike
                anchors.centerIn: parent
                width: 8.5
                height: 1
                color: segment.modelData.on ? "#ffffff" : Look.glyph
            }
            MouseArea {
                id: area
                anchors.fill: parent
                onClicked: group.tapped(segment.modelData.key)
            }
        }
        }
    }
}
