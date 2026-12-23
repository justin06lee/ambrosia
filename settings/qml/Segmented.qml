import QtQuick
import Ambrosia
import Settings

// A segmented control across its box, 24 tall with 6 corners (Sound's
// Output | Input): equal segments, the one chosen filled in the accent color.
Rectangle {
    id: control

    property var items: [] // [{text, value}]
    property var current
    signal chosen(var value)

    implicitWidth: Look.boxWidth - 2 * Look.boxPadding
    implicitHeight: Look.segmented
    radius: Look.segmentedRadius
    color: Look.face
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: (Theme.increaseContrast || Theme.showBorders)
        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.30))
        : "transparent"
    Accessible.role: Accessible.PageTabList

    Row {
        anchors.fill: parent
        Repeater {
            model: control.items
            Item {
                id: segment
                required property var modelData
                readonly property bool chosen: control.current === modelData.value
                width: control.width / control.items.length
                height: control.height
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.text

                Rectangle {
                    anchors.fill: parent
                    radius: Look.segmentedRadius
                    visible: segment.chosen
                    color: Look.accentBlue
                }
                Label {
                    anchors.centerIn: parent
                    text: segment.modelData.text
                    color: segment.chosen ? Theme.accent.fg : Theme.color.label.primary
                }
                MouseArea { anchors.fill: parent; onClicked: control.chosen(segment.modelData.value) }
            }
        }
    }
}
