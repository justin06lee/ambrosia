// AudioOutputMappingTablesPane.qml — Stacked AVB/network audio output mapping tables
// Reference: macOS 27 AACEntitiesSetupOutputMappingViewController-view-594x466
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 594
    implicitHeight: 466
    width: implicitWidth
    height: implicitHeight

    property var streamRows: []
    property var programStreamRows: []
    property var signalRows: []
    property int selectedStreamRow: -1
    property int selectedProgramRow: -1
    property int selectedSignalRow: -1
    signal mappingRowSelected(int tableIndex, int rowIndex)

    property bool dark: Theme.dark
    readonly property color gapBg: dark ? "#242222" : "#ffffff"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color outerBorderColor: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color innerBorderColor: dark ? "#3a3a3a" : "#ededed"
    readonly property color headerSepColor: dark ? "#393939" : "#e5e5e5"
    readonly property color headerShadowColor: "#343434"
    readonly property color colDivColor: dark ? "#414141" : "#e5e5e5"
    readonly property color headerTextColor: dark ? "#fafafa" : "#060606"
    readonly property color rowTextColor: dark ? "#e5e5e5" : "#1d1d1d"
    readonly property color selRowBg: dark ? "#2a4a7a" : "#0a60ff"

    Rectangle {
        anchors.fill: parent
        color: root.gapBg
    }

    component OutputTable: Rectangle {
        id: tbl
        property int tableIdx: 0
        property var headers: []
        property var dividers: []
        property var colXs: []
        property var colWidths: []
        property var modelRows: []
        property int currentRow: -1

        x: 0
        width: root.width
        height: 150
        color: root.tableBg

        // 2-ring Retina NSScrollView bezel (outer 0.5pt + inner 0.5pt)
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 0.5; color: root.outerBorderColor }
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 0.5; color: root.outerBorderColor }
        Rectangle { anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 0.5; color: root.outerBorderColor }
        Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 0.5; color: root.outerBorderColor }
        Rectangle { x: 0.5; y: 0.5; width: parent.width - 1; height: 0.5; color: root.innerBorderColor }
        Rectangle { x: 0.5; y: parent.height - 1; width: parent.width - 1; height: 0.5; color: root.innerBorderColor }
        Rectangle { x: 0.5; y: 0.5; width: 0.5; height: parent.height - 1; color: root.innerBorderColor }
        Rectangle { x: parent.width - 1; y: 0.5; width: 0.5; height: parent.height - 1; color: root.innerBorderColor }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.headerSepColor
        }

        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.headerShadowColor
        }

        Repeater {
            model: tbl.dividers
            delegate: Rectangle {
                required property real modelData
                x: modelData
                y: 7
                width: 1
                height: 16
                color: root.colDivColor
            }
        }

        Repeater {
            model: tbl.headers
            delegate: Text {
                required property string modelData
                required property int index
                x: tbl.colXs[index]
                y: 8
                width: tbl.colWidths[index]
                text: modelData
                elide: Text.ElideRight
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.headerTextColor
            }
        }

        ListView {
            x: 1
            y: 30
            width: parent.width - 2
            height: parent.height - 31
            clip: true
            model: tbl.modelRows
            delegate: Rectangle {
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 22
                color: index === tbl.currentRow ? root.selRowBg : "transparent"

                Repeater {
                    model: tbl.colXs.length
                    delegate: Text {
                        required property int index
                        x: tbl.colXs[index] - 1
                        width: tbl.colWidths[index]
                        anchors.verticalCenter: parent.verticalCenter
                        text: (parent.modelData && parent.modelData[index]) ? parent.modelData[index] : ""
                        elide: Text.ElideRight
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: parent.index === tbl.currentRow ? "#ffffff" : root.rowTextColor
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (tbl.tableIdx === 0) root.selectedStreamRow = index
                        else if (tbl.tableIdx === 1) root.selectedProgramRow = index
                        else root.selectedSignalRow = index
                        root.mappingRowSelected(tbl.tableIdx, index)
                    }
                }
            }
        }
    }

    // Table 1: Stream / Stream Channel / Cluster / Cluster Channel
    OutputTable {
        y: 0
        tableIdx: 0
        headers: ["Stream", "Stream Channel", "Cluster", "Cluster Channel"]
        dividers: [185, 297, 484]
        colXs: [11, 198, 310, 497]
        colWidths: [168, 93, 168, 87]
        modelRows: root.streamRows
        currentRow: root.selectedStreamRow
    }

    // Table 2: Stream / Program Stream / Elementary Stream / Cluster
    OutputTable {
        y: 158
        tableIdx: 1
        headers: ["Stream", "Program Stream", "Elementary Stream", "Cluster"]
        dividers: [185, 297, 408]
        colXs: [11, 198, 310, 421]
        colWidths: [168, 93, 92, 163]
        modelRows: root.programStreamRows
        currentRow: root.selectedProgramRow
    }

    // Table 3: Stream / Stream Signal / Cluster
    OutputTable {
        y: 316
        tableIdx: 2
        headers: ["Stream", "Stream Signal", "Cluster"]
        dividers: [185, 408]
        colXs: [11, 198, 421]
        colWidths: [168, 204, 163]
        modelRows: root.signalRows
        currentRow: root.selectedSignalRow
    }
}
