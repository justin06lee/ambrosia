// QuartzPublishedPortsPane.qml — macOS 26 Quartz Published Inputs & Outputs inspector pane
// Nib: Quartz.framework/QCPatchActorInspectorViews-view-300x400-3 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSep: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color plainRow: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color altRow: Theme.dark ? "#292929" : "#f4f5f5"
    readonly property color colSepHdr: Theme.dark ? "#464646" : "#cbcbcb"
    readonly property color colSepPlain: Theme.dark ? "#393939" : "#e5e5e5"
    readonly property color colSepAlt: Theme.dark ? "#434343" : "#dbdcdc"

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
                visible: Theme.dark
                x: 0; y: 28; width: 278; height: 0.5
                color: "#2e2e2e"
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

                Rectangle {
                    x: colSplitX; y: 0; width: 1; height: 27
                    color: root.colSepHdr
                }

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
