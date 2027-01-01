import QtQuick
import Ambrosia
import Settings

// A table across the foot of a box, as Sound lists its devices: Name and
// Type over a rule, a row each, the one in use chosen (gray, or the accent
// color while the table has the focus). Clicking a row, or the arrow keys,
// says which was chosen.
FocusScope {
    id: table

    property var rows: [] // [{name, title, kind, current}]
    property string accessibleLabel: ""
    signal chosen(string name)

    readonly property int current: rows.findIndex(row => row.current)

    width: parent ? parent.width : Look.boxWidth
    height: Look.tableHeader + rows.length * Look.tableRow
    activeFocusOnTab: true
    Accessible.role: Accessible.Table
    Accessible.name: accessibleLabel || qsTr("Devices")

    Keys.onUpPressed: if (current > 0) chosen(rows[current - 1].name)
    Keys.onDownPressed: if (current < rows.length - 1) chosen(rows[current + 1].name)

    // Header band takes the subtle elevated tint while device rows sit cleanly
    // on the box surface, matching macOS 26 System Settings Sound.
    Rectangle {
        y: 0
        width: parent.width
        height: Look.tableHeader - 1
        color: Look.tableFill
    }
    Repeater {
        model: [qsTr("Name"), qsTr("Type")]
        Label {
            required property int index
            required property string modelData
            anchors.left: parent.left
            anchors.leftMargin: index === 0 ? 8 : Look.tableNameWidth + 15
            width: index === 0 ? (Look.tableNameWidth - 16) : Math.max(0, table.width - (Look.tableNameWidth + 15) - 8)
            y: (Look.tableHeader - 1 - height) / 2
            text: modelData
            style: Theme.text.caption
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
        }
    }
    Rectangle {
        y: Look.tableHeader - 1
        width: parent.width
        height: 1
        color: Look.tableRule
    }
    Repeater {
        model: table.rows
        Rectangle {
            id: row
            required property int index
            required property var modelData
            readonly property bool last: index === table.rows.length - 1
            readonly property bool emphasized: modelData.current && table.activeFocus
            y: Look.tableHeader + index * Look.tableRow
            width: table.width
            height: Look.tableRow
            color: !modelData.current ? "transparent" : emphasized ? Look.accentBlue : Look.tableChosen
            bottomLeftRadius: last ? Look.boxRadius : 0
            bottomRightRadius: last ? Look.boxRadius : 0
            Accessible.role: Accessible.Row
            Accessible.name: modelData.title

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 10
                width: Look.tableNameWidth - 20
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: row.modelData.title
                color: row.emphasized ? Theme.accent.fg : Theme.color.label.primary
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.tableNameWidth + 17
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: row.modelData.kind
                color: row.emphasized ? Theme.accent.fg : Theme.color.label.primary
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    table.forceActiveFocus();
                    table.chosen(row.modelData.name);
                }
            }
        }
    }
}
