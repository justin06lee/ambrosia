import QtQuick
import Ambrosia
import ActivityMonitor
import "monitor.mjs" as Monitor

// CPU, Memory, Energy, Disk and Network on one floating Liquid Glass capsule,
// 74 each, the active one on a 68 x 28 pill inset inside the capsule.
Capsule {
    id: tabs

    required property var window

    width: Monitor.tabs.length * Look.tabWidth
    height: Look.control
    Accessible.role: Accessible.PageTabList
    Accessible.name: qsTr("Activity Monitor Tabs")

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
                activeFocusOnTab: true
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.title
                Accessible.selected: chosen
                Keys.onSpacePressed: (event) => { tabs.window.tabKey = tab.modelData.key; event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } tabs.window.tabKey = tab.modelData.key; event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } tabs.window.tabKey = tab.modelData.key; event.accepted = true; }
                Keys.onLeftPressed: (event) => {
                    const prev = (tab.index - 1 + Monitor.tabs.length) % Monitor.tabs.length;
                    tabs.window.tabKey = Monitor.tabs[prev].key;
                    event.accepted = true;
                }
                Keys.onRightPressed: (event) => {
                    const next = (tab.index + 1) % Monitor.tabs.length;
                    tabs.window.tabKey = Monitor.tabs[next].key;
                    event.accepted = true;
                }
                Rectangle {
                    visible: tab.activeFocus
                    x: 2; y: 2; width: tab.width - 4; height: tab.height - 4
                    radius: height / 2
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                }

                Label {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: 1
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr(tab.modelData.title)
                    font.weight: 500
                    font.letterSpacing: -0.15
                    font.variableAxes: Theme.axesFor(13, undefined, 500)
                    color: !tabs.window.looksActive ? (tab.chosen ? Look.tabChosenInkInactive : Look.glyphInactive) : Look.glyph
                }
                MouseArea {
                    anchors.fill: parent
                    onPressed: tabs.window.tabKey = tab.modelData.key
                }
            }
        }
    }
}
