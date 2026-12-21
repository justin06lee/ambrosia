// ScriptEventLogPane.qml — macOS 27.3 Script Editor Event Log split window
// Nib: Script Editor.app/SEEventLogWindow-win-700x350 (700x350)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 700
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    property bool dark: Theme.dark
    property int activeTab: 3 // 0=Result, 1=Messages, 2=Events, 3=Replies

    readonly property color hdrInk: dark ? "#fafafa" : "#060606"
    readonly property color tabMutedInk: dark ? "#b0b0b0" : "#555555"
    readonly property color tabActiveInk: dark ? "#e3e2e2" : "#212121"
    readonly property color tabActiveFill: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color tabBarBg: dark ? "#242222" : "#ffffff"
    readonly property color plainRow: dark ? "#1e1e1e" : "#ffffff"
    readonly property color altRow: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color hdrSep: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSubSep: dark ? "#323232" : "#e8e8e8"
    readonly property color barSep: dark ? "#3a3939" : "#e5e5e5"
    readonly property color colSepHdrFull: dark ? "#232323" : "#fcfcfc"
    readonly property color colSepHdr: dark ? "#494949" : "#e1e1e1"
    readonly property color colSepPlain: dark ? "#404040" : "#e8e8e8"
    readonly property color colSepAlt: dark ? "#4a4a4a" : "#dedfdf"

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

        // Subtle 0.5pt drop row line at y=28 (both Dark and Light in macOS 27.3)
        Rectangle {
            x: 0; y: 28; width: 203; height: 0.5
            color: root.hdrSubSep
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
                color: root.colSepHdrFull
            }
            Rectangle {
                x: 142; y: 6.5; width: 1; height: 15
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
        color: root.tabBarBg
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
