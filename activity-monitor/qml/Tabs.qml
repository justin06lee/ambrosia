import QtQuick
import Ambrosia
import ActivityMonitor
import "monitor.mjs" as Monitor

// CPU, Memory, Energy, Disk and Network on one floating Liquid Glass capsule,
// 74 each, the active one on a 68 x 28 pill inset inside the capsule.
Capsule {
    id: tabs

    required property Window window

    width: Monitor.tabs.length * Look.tabWidth
    height: Look.control

    Item {
        width: tabs.width
        height: tabs.height

        readonly property int at: Math.max(0, Monitor.tabs.findIndex(tab => tab.key === tabs.window.tabKey))

        // Subtle 14 pt vertical dividers between unselected tabs (as macOS 26 Activity Monitor).
        Repeater {
            model: Monitor.tabs.length - 1
            Rectangle {
                required property int index
                visible: parent.at !== index && parent.at !== index + 1
                x: (index + 1) * Look.tabWidth
                y: (tabs.height - 14) / 2
                width: 0.5
                height: 14
                color: Look.capsuleDivider
            }
        }
        Rectangle {
            x: parent.at * Look.tabWidth + 3
            y: (parent.height - Look.tabFace) / 2
            width: Look.tabWidth - 6
            height: Look.tabFace
            radius: height / 2
            color: Look.tabChosen
            Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }
        Repeater {
            model: Monitor.tabs
            Item {
                id: tab
                required property var modelData
                required property int index
                readonly property bool chosen: tabs.window.tabKey === modelData.key
                x: index * Look.tabWidth
                width: Look.tabWidth
                height: tabs.height

                Label {
                    anchors.centerIn: parent
                    text: tab.modelData.title
                    font.weight: tab.chosen ? 500 : 400
                    color: !tabs.window.looksActive ? (tab.chosen ? Qt.lighter(Look.glyphInactive, 1.2) : Look.glyphInactive) : Look.glyph
                }
                MouseArea {
                    anchors.fill: parent
                    onPressed: tabs.window.tabKey = tab.modelData.key
                }
            }
        }
    }
}
