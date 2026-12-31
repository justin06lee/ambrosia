import QtQuick
import Ambrosia
import Settings

// A list added to from elsewhere (Login Items, Preferred Languages), as System
// Settings draws it: an optional header, 24-tall rows, and under them a bar
// with + and − (the chosen row). `items` are [{value, text}].
Rectangle {
    id: list

    property var items: []
    property string heading
    property string title
    property string column
    // What's on the right of every row (Kind's Application), and x for per-row secondary text (Preferred Languages).
    property string detail
    property int subX: 168
    property bool canRemove: true
    property int minRows: 3
    property int bottomPad: 0
    signal addRequested()
    signal removeRequested(string value)

    property string chosen

    width: parent ? parent.width : Look.boxWidth
    height: column.height
    radius: Look.boxRadius
    clip: true
    color: Look.box

    Column {
        id: column
        width: parent.width
        Item {
            visible: list.heading !== ""
            width: parent.width
            height: 37
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: list.heading
                font.weight: 600
            }
            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                color: Look.hairline
            }
        }
        Rectangle {
            visible: list.title !== ""
            width: parent.width
            height: 27
            topLeftRadius: list.heading === "" ? Look.boxRadius : 0
            topRightRadius: list.heading === "" ? Look.boxRadius : 0
            color: Look.tableFill
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: list.title
                style: Theme.text.caption
                color: Theme.color.label.secondary
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 242
                anchors.verticalCenter: parent.verticalCenter
                text: list.column
                style: Theme.text.caption
                color: Theme.color.label.secondary
            }
            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                color: Look.dark ? "#464443" : "#e8e8e8"
            }
        }
        Repeater {
            model: Math.max(list.minRows, list.items.length)
            Rectangle {
                id: row
                required property int index
                readonly property var entry: index < list.items.length ? list.items[index] : null
                readonly property bool isChosen: entry !== null && list.chosen === entry.value
                width: column.width
                height: 24
                color: isChosen ? Look.accentBlue : (index % 2 === 1 ? Look.tableFill : Look.box)
                Label {
                    visible: row.entry !== null
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxPadding
                    width: (row.entry && row.entry.sub) ? list.subX - Look.boxPadding - 8 : (list.detail !== "" ? 226 : parent.width - 2 * Look.boxPadding)
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: /[\u1100-\u11FF\u3130-\u318F\uAC00-\uD7AF\u3040-\u30FF\u4E00-\u9FFF]/.test(text) ? 1.5 : 0.5
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: row.entry ? row.entry.text : ""
                    color: row.isChosen ? Theme.accent.fg : Theme.color.label.primary
                }
                Label {
                    visible: row.entry !== null && !!row.entry.sub
                    anchors.left: parent.left
                    anchors.leftMargin: list.subX
                    anchors.right: parent.right
                    anchors.rightMargin: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: row.entry && row.entry.sub ? row.entry.sub : ""
                    color: row.isChosen ? Theme.accent.fg : Theme.color.label.secondary
                }
                Label {
                    visible: row.entry !== null && list.detail !== ""
                    anchors.left: parent.left
                    anchors.leftMargin: 242
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: list.detail
                    color: row.isChosen ? Theme.accent.fg : Theme.color.label.primary
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: row.entry !== null
                    onClicked: list.chosen = row.entry.value
                }
            }
        }
        Item {
            visible: list.bottomPad > 0
            width: parent.width
            height: list.bottomPad
        }
        Rectangle {
            width: parent.width
            height: 1
            color: Look.dark ? "#474644" : "#e8e8e8"
        }
        Rectangle {
            width: parent.width
            height: Look.editListBar - 1
            bottomLeftRadius: Look.boxRadius
            bottomRightRadius: Look.boxRadius
            color: Look.dark ? "#3b3a39" : "#f2f2f2"
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 2
                height: parent.height
                Item {
                    objectName: "pickListAddBtn"
                    width: 22
                    height: parent.height
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Add")
                    Glyph {
                        anchors.centerIn: parent
                        name: "plus"
                        size: 13
                        color: Theme.color.label.secondary
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: list.addRequested()
                    }
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 15
                    color: Look.dark ? "#545250" : "#dcdcdc"
                }
                Item {
                    readonly property bool usable: list.chosen !== "" && list.canRemove
                    width: 25
                    height: parent.height
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Remove")
                    Glyph {
                        anchors.centerIn: parent
                        name: "minus"
                        size: 13
                        color: parent.usable ? Theme.color.label.secondary : Theme.color.label.tertiary
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: parent.usable
                        onClicked: {
                            const value = list.chosen;
                            list.chosen = "";
                            list.removeRequested(value);
                        }
                    }
                }
            }
        }
    }
}
