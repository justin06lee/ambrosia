import QtQuick
import Ambrosia
import FontBook

// The views' switch on the toolbar: a capsule of glyphs, the chosen one on
// a lighter face 32 by 28, a rule between two that aren't chosen.
Capsule {
    id: segments

    required property var window
    // [{ key, glyph }]
    property var items: []
    property string current
    signal chosen(string key)

    width: items.length * Look.segment + 9
    Accessible.role: Accessible.PageTabList
    Accessible.name: qsTr("View")

    Item {
        width: segments.width
        height: Look.control

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 4.5
            height: Look.control

            Repeater {
                model: segments.items

            Item {
                id: segment
                required property var modelData
                required property int index
                readonly property bool on: segments.current === modelData.key
                width: Look.segment
                height: Look.control
                activeFocusOnTab: true
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.key
                Accessible.selected: on
                Keys.onSpacePressed: (event) => { segments.chosen(segment.modelData.key); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } segments.chosen(segment.modelData.key); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } segments.chosen(segment.modelData.key); event.accepted = true; }
                Keys.onLeftPressed: (event) => {
                    const prev = (segment.index - 1 + segments.items.length) % segments.items.length;
                    segments.chosen(segments.items[prev].key);
                    event.accepted = true;
                }
                Keys.onRightPressed: (event) => {
                    const next = (segment.index + 1) % segments.items.length;
                    segments.chosen(segments.items[next].key);
                    event.accepted = true;
                }

                Rectangle {
                    visible: segment.on || area.pressed
                    anchors.centerIn: parent
                    width: Look.segmentFace
                    height: 28
                    radius: 14
                    color: segment.on ? Look.segmentChosen : Look.pressed
                }
                Rectangle {
                    visible: segment.activeFocus
                    anchors.centerIn: parent
                    width: Look.segmentFace
                    height: 28
                    radius: 14
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                }
                Rectangle {
                    // Between this one and the next, neither chosen.
                    visible: segment.index < segments.items.length - 1 && !segment.on && segments.current !== segments.items[segment.index + 1].key
                    anchors.right: parent.right
                    anchors.rightMargin: -0.5
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 20
                    color: Look.capsuleDivider
                }
                Glyph {
                    anchors.centerIn: parent
                    name: segment.modelData.glyph
                    size: 18.0
                    color: segments.window.looksActive ? Look.glyph : (segment.on ? Look.segmentChosenInactive : Look.glyphInactive)
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    onClicked: segments.chosen(segment.modelData.key)
                }
            }
        }
        }
    }
}
