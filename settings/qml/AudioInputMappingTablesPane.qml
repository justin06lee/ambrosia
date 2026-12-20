// AudioInputMappingTablesPane.qml — Stacked AVB/network audio input mapping tables
// Reference: macOS 27.3 Golden Gate AACEntitiesSetupInputMappingViewController-view-594x466
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 594
    implicitHeight: 466
    width: implicitWidth
    height: implicitHeight

    property var clusterRows: []
    property var programStreamRows: []
    property var signalRows: []
    property int selectedClusterRow: -1
    property int selectedProgramRow: -1
    property int selectedSignalRow: -1
    signal mappingRowSelected(int tableIndex, int rowIndex)

    property bool dark: Theme.dark
    readonly property color gapBg: dark ? "#242222" : "#ffffff"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color borderColor: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color borderInnerColor: dark ? "#3a3a3a" : "#ededed"
    readonly property color headerSepColor: dark ? "#393939" : "#e5e5e5"
    readonly property color headerShadowColor: dark ? "#343434" : "#eaeaea"
    readonly property color colDivColor: dark ? "#414141" : "#e5e5e5"
    readonly property color headerTextColor: dark ? "#e5e5e5" : "#262626"
    readonly property color rowTextColor: dark ? "#e5e5e5" : "#1d1d1d"
    readonly property color selRowBg: dark ? "#2a4a7a" : "#0a60ff"

    Rectangle {
        anchors.fill: parent
        color: root.gapBg
    }

    component MappingTable: Rectangle {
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
        border.width: 0.5
        border.color: root.borderColor

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            color: "transparent"
            border.width: 0.5
            border.color: root.borderInnerColor
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.headerSepColor
        }

        Rectangle {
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
                        if (tbl.tableIdx === 0) root.selectedClusterRow = index
                        else if (tbl.tableIdx === 1) root.selectedProgramRow = index
                        else root.selectedSignalRow = index
                        root.mappingRowSelected(tbl.tableIdx, index)
                    }
                }
            }
        }
    }

    // Table 1: Cluster / Cluster Channel / Stream / Stream Channel
    MappingTable {
        y: 0
        tableIdx: 0
        headers: ["Cluster", "Cluster Channel", "Stream", "Stream Channel"]
        dividers: [185, 297, 504]
        colXs: [11, 198, 310, 517]
        colWidths: [168, 93, 188, 67]
        modelRows: root.clusterRows
        currentRow: root.selectedClusterRow
    }

    // Table 2: Cluster / Stream / Program Stream / Elementary Stream
    MappingTable {
        y: 158
        tableIdx: 1
        headers: ["Cluster", "Stream", "Program Stream", "Elementary Stream"]
        dividers: [185, 372, 484]
        colXs: [11, 198, 385, 497]
        colWidths: [168, 168, 93, 87]
        modelRows: root.programStreamRows
        currentRow: root.selectedProgramRow
    }

    // Table 3: Cluster / Stream / Stream Signal
    MappingTable {
        y: 316
        tableIdx: 2
        headers: ["Cluster", "Stream", "Stream Signal"]
        dividers: [185, 372]
        colXs: [11, 198, 385]
        colWidths: [168, 168, 199]
        modelRows: root.signalRows
        currentRow: root.selectedSignalRow
    }
}
