// QuartzPublishedPortsPane.qml — macOS 27.3 Quartz Published Inputs & Outputs inspector pane
// Nib: QuartzComposer.framework/QCPatchActorInspectorViews-view-300x400-3 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: root.dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    readonly property color labelInk: root.dark ? "#e5e5e5" : "#262626"
    readonly property color tableBorder: root.dark ? "#3a3a3a" : "#e9e9e9"
    readonly property color hdrSep: root.dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color plainRow: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color altRow: root.dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color colTrackHdr: root.dark ? "#242424" : "#e9e9e9"
    readonly property color colCapHdr: root.dark ? "#424242" : "#d4d4d4"
    readonly property color colSepHdr: root.dark ? "#494949" : "#cecece"
    readonly property color colSepPlain: root.dark ? "#404040" : "#e9e9e9"
    readonly property color colSepAlt: root.dark ? "#4b4b4b" : "#dedfdf"

    component PortTable: Rectangle {
        property real colSplitX: 120.5
        width: 280; height: 161
        color: root.plainRow
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1; y: 1; width: 278; height: 159
            clip: true

            // Zebra rows below header (y=28..159, row height=16)
            Repeater {
                model: 9
                Rectangle {
                    required property int index
                    x: 0; y: 28 + index * 16; width: 278; height: 16
                    color: (index % 2 === 1) ? root.altRow : root.plainRow
                    Rectangle {
                        x: colSplitX; y: 0; width: 1; height: 16
                        color: (index % 2 === 1) ? root.colSepAlt : root.colSepPlain
                    }
                }
            }

            Rectangle {
                visible: root.dark
                x: 0; y: 28; width: 278; height: 0.5
                color: "#323232"
            }

            // Header (y=0..27)
            Rectangle {
                x: 0; y: 0; width: 278; height: 27
                color: root.plainRow

                Text {
                    x: 10; y: 0; width: colSplitX - 14; height: 27
                    text: "Name"
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: root.labelInk
                    verticalAlignment: Text.AlignVCenter
                }

                Rectangle { x: colSplitX; y: 0; width: 1; height: 27; color: root.colTrackHdr }
                Rectangle { x: colSplitX; y: 6; width: 1; height: 0.5; color: root.colCapHdr }
                Rectangle { x: colSplitX; y: 6.5; width: 1; height: 15; color: root.colSepHdr }
                Rectangle { x: colSplitX; y: 21.5; width: 1; height: 0.5; color: root.colCapHdr }

                Text {
                    x: colSplitX + 6; y: 0; width: 278 - colSplitX - 10; height: 27
                    text: "Key"
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: root.labelInk
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Rectangle {
                x: 0; y: 27; width: 278; height: 1
                color: root.hdrSep
            }
            Rectangle {
                x: colSplitX; y: 27; width: 1; height: 1
                color: root.dark ? "#414141" : "#cecece"
            }
            Rectangle {
                visible: root.dark
                x: colSplitX; y: 28; width: 1; height: 0.5
                color: "#4f4f4f"
            }
        }
    }

    Text {
        x: 0; y: 10; width: 300; height: 14
        text: "Published Inputs From Subpatches"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    PortTable {
        x: 10; y: 34
        colSplitX: 119.5 // global x = 10 + 1 + 119.5 = 130.5
    }

    Text {
        x: 0; y: 205; width: 300; height: 14
        text: "Published Outputs From Subpatches"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    PortTable {
        x: 10; y: 229
        colSplitX: 126.5 // global x = 10 + 1 + 126.5 = 137.5
    }
}
