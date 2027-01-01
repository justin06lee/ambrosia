import QtQuick
import QtQuick.Effects
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// By year, a click on a day: what the day holds, on a card beside it,
// as a Mac lists a day there: the day in words, then each event (a dot
// in its calendar's color, its title, when it starts) and each reminder
// (its circle). A click on one shows it in its day; a click anywhere
// else, or Escape, puts the card away. (Ours, in a Mac's manner: a Mac's
// own was not looked at.)
Item {
    id: card
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    readonly property string day: window.listed
    readonly property var items: {
        window.revision;
        window.reminderLists;
        return day === "" ? [] : window.dayItems(day);
    }

    visible: day !== ""

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: card.window.listed = ""
        onWheel: (wheel) => wheel.accepted = true
    }

    Item {
        id: box

        readonly property var beside: card.window.listedRect
        readonly property bool onRight: beside === null || beside.x + beside.width + 10 + width <= card.width - 8 || beside.x - 10 - width < 8
        readonly property real arrowY: beside === null ? -100 : beside.y + beside.height / 2 - y
        readonly property bool arrowed: beside !== null && arrowY > 16 && arrowY < height - 16
        readonly property int rowHeight: 24
        readonly property int shownRows: Math.max(1, Math.min(9, card.items.length))

        x: beside === null ? (card.width - width) / 2
                           : Math.max(8, Math.min(card.width - width - 8, onRight ? beside.x + beside.width + 10 : beside.x - 10 - width))
        y: beside === null ? (card.height - height) / 2
                           : Math.max(Look.toolbar + 6, Math.min(card.height - height - 12, beside.y + beside.height / 2 - 28))
        width: 250
        height: 50 + shownRows * rowHeight + 8

        // The arrow, at the day.
        Rectangle {
            visible: box.arrowed
            x: box.onRight ? -6 : box.width - 6
            y: box.arrowY - 6
            width: 12
            height: 12
            rotation: 45
            color: Look.cardFill
            border.width: 0.5
            border.color: Look.rim
        }
        Rectangle {
            anchors.fill: parent
            radius: 14
            color: Look.cardFill
            border.width: 0.5
            border.color: Look.rim
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: 0.28
                shadowBlur: 1
                shadowVerticalOffset: 6
                blurMax: 40
            }
        }
        // (The arrow's foot, over the card's rim.)
        Rectangle {
            visible: box.arrowed
            x: box.onRight ? 0 : box.width - 1.5
            y: box.arrowY - 7.5
            width: 1.5
            height: 15
            color: Look.cardFill
        }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        Label {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            y: 14
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: card.day === "" ? "" : Logic.localeWeekday(Logic.weekdayOf(card.day), "long") + ", " + Logic.localeMonth(Number(card.day.slice(5, 7)) - 1, false) + " " + Number(card.day.slice(8)) + ", " + card.day.slice(0, 4)
            font.weight: 600
            color: Look.text
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            y: 41; height: 0.5; color: Look.divider
        }
        Label {
            visible: card.items.length === 0
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            y: 50 + (box.rowHeight - height) / 2
            horizontalAlignment: Text.AlignLeft
            text: qsTr("No Events")
            color: Look.second
        }
        ListView {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            y: 50
            height: box.shownRows * box.rowHeight
            clip: true
            interactive: card.items.length > box.shownRows
            boundsBehavior: Flickable.StopAtBounds
            model: card.items
                    ScrollKeeper { scopeKey: card.day }
            delegate: Item {
                id: row
                required property var modelData
                width: ListView.view.width
                height: box.rowHeight
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.title

                Rectangle {
                    anchors.fill: parent
                    radius: 6
                    color: Look.sidebarChosen
                    visible: press.pressed
                }
                MouseArea {
                    id: press
                    anchors.fill: parent
                    // (The window's to do: this row is gone once the view changes.)
                    onClicked: card.window.showListed(row.modelData.key)
                }
                Rectangle {
                    visible: !row.modelData.reminder
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: 8
                    height: 8
                    radius: row.modelData.allDay ? 2.5 : 4
                    color: row.modelData.color
                }
                Tick {
                    visible: !!row.modelData.reminder
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    tint: row.modelData.color
                    done: !!row.modelData.done
                    onToggled: card.window.tickReminder(row.modelData.key)
                }
                Label {
                    id: when
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.allDay ? (row.modelData.reminder ? "" : qsTr("all-day")) : Logic.shortTime(row.modelData.start.time, App.hour24)
                    font.pixelSize: 11
                    color: Look.second
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 26
                    anchors.right: when.left
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: row.modelData.title
                    color: row.modelData.done ? Look.second : Look.text
                }
            }
        }
    }

    FocusTrap {
        active: card.visible
        target: box
    }
}
