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

        Rectangle {
            x: parent.at * Look.tabWidth + 3.5
            y: (parent.height - Look.tabFace) / 2
            width: Look.tabWidth - 7
            height: Look.tabFace
            radius: height / 2
            color: Look.tabChosen
            Behavior on x { NumberAnimation { duration: Theme.reduceMotion ? 0 : 180; easing.type: Easing.OutCubic } }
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
                    font.weight: 500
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
