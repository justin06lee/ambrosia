// ScriptEventLogPane.qml — macOS 26 Script Editor Event Log split window
// Nib: Script Editor.app/SEEventLogWindow-win-700x350 (700x350)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 700
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#ffffff"

    property int activeTab: 3 // 0=Result, 1=Messages, 2=Events, 3=Replies

    readonly property color hdrInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color tabMutedInk: Theme.dark ? "#b0b0b0" : "#555555"
    readonly property color tabActiveInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color tabActiveFill: Theme.dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color tabBarBg: Theme.dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color plainRow: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color altRow: Theme.dark ? "#292929" : "#f4f5f5"
    readonly property color hdrSep: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color barSep: Theme.dark ? "#353535" : "#dddddd"
    readonly property color colSepHdr: Theme.dark ? "#464646" : "#cbcbcb"
    readonly property color colSepPlain: Theme.dark ? "#393939" : "#e5e5e5"
    readonly property color colSepAlt: Theme.dark ? "#434343" : "#dbdcdc"

    // Left table pane (0..203)
    Item {
        x: 0; y: 0; width: 203; height: 350
        clip: true

        // Zebra rows (y=28..350, row height=16)
        Repeater {
            model: 21
            Rectangle {
                required property int index
                x: 0; y: 28 + index * 16; width: 203; height: 16
                color: (index % 2 === 1) ? root.altRow : root.plainRow
                Rectangle {
                    x: 142; y: 0; width: 1; height: 16
                    color: (index % 2 === 1) ? root.colSepAlt : root.colSepPlain
                }
            }
        }

        // Subtle 0.5pt drop row line in Dark at y=28
        Rectangle {
            visible: Theme.dark
            x: 0; y: 28; width: 203; height: 0.5
            color: "#2e2e2e"
        }

        // Table header (y=0..27)
        Rectangle {
            x: 0; y: 0; width: 203; height: 27
            color: root.plainRow

            Text {
                x: 18; y: 0; width: 120; height: 27
                text: "Events"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.hdrInk
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                x: 142; y: 0; width: 1; height: 27
                color: root.colSepHdr
            }

            Text {
                x: 148; y: 0; width: 52; height: 27
                text: "Time"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.hdrInk
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Header bottom hairline
        Rectangle {
            x: 0; y: 27; width: 203; height: 1
            color: root.hdrSep
        }
    }

    // Split divider (x=203)
    Rectangle {
        x: 203; y: 0; width: 1; height: 350
        color: Theme.dark ? "#1e1e1e" : "#f6f6f6"
    }

    // Right pane top tab bar (x=204..700, y=0..22)
    Rectangle {
        x: 204; y: 0; width: 496; height: 22
        color: root.tabBarBg

        component ScopeTab: Rectangle {
            property int tabIndex: 0
            property string label: ""
            readonly property bool selected: root.activeTab === tabIndex
            y: 1; height: 20; radius: 5
            color: selected ? root.tabActiveFill : "transparent"

            Text {
                anchors.centerIn: parent
                text: parent.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: parent.selected ? root.tabActiveInk : root.tabMutedInk
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.activeTab = parent.tabIndex
            }
        }

        ScopeTab { x: 211 - 204; width: 53; tabIndex: 0; label: "Result" }
        ScopeTab { x: 272 - 204; width: 73; tabIndex: 1; label: "Messages" }
        ScopeTab { x: 353 - 204; width: 55.5; tabIndex: 2; label: "Events" }
        ScopeTab { x: 416.5 - 204; width: 58.5; tabIndex: 3; label: "Replies" }
    }

    // Right pane bar separator (y=22)
    Rectangle {
        x: 204; y: 22; width: 496; height: 1
        color: root.barSep
    }

    // Right pane text body (x=204..700, y=23..350)
    Rectangle {
        x: 204; y: 23; width: 496; height: 327
        color: root.plainRow
    }
}
