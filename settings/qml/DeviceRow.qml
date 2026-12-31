import QtQuick
import Ambrosia
import Settings

// A Bluetooth device in a list, as System Settings has it: what it is, its
// name and, for one paired with this computer, whether it's connected;
// pointed at, Connect or Disconnect, and a spinner while it pairs or
// connects; a paired one's ⓘ opens its sheet. Paired devices' rows are 57
// tall, nearby ones' 44.
Item {
    id: row

    required property var device
    property bool paired: false
    signal toggle()
    signal info()

    width: parent ? parent.width : Look.boxWidth
    height: paired ? 57 : 44
    Accessible.role: Accessible.ListItem
    Accessible.name: device.name

    HoverHandler { id: hover }

    Glyph {
        anchors.left: parent.left
        anchors.leftMargin: 9
        y: (row.height - size) / 2 + 0.5
        name: row.device.kind
        size: 30
        color: Theme.color.label.secondary
    }
    Label {
        anchors.left: parent.left
        anchors.leftMargin: 48
        anchors.right: button.left
        anchors.rightMargin: 8
        horizontalAlignment: Text.AlignLeft
        y: row.paired ? 14 : (row.height - height) / 2
        elide: Text.ElideRight
        text: row.device.name
    }
    Label {
        visible: row.paired
        anchors.left: parent.left
        anchors.leftMargin: 48
        y: 32
        style: Theme.text.callout
        color: Theme.color.label.secondary
        text: row.device.busy ? qsTr("Connecting…") : row.device.connected ? qsTr("Connected") : qsTr("Not Connected")
    }
    // Paired rows keep their controls on the name's line, as the ⓘ is.
    PushButton {
        id: button
        anchors.right: parent.right
        anchors.rightMargin: 37.5
        y: row.paired ? 10.25 : (row.height - height) / 2
        visible: hover.hovered && !row.device.busy
        text: row.device.connected ? qsTr("Disconnect") : qsTr("Connect")
        onClicked: row.toggle()
    }
    Glyph {
        visible: row.paired
        anchors.right: parent.right
        anchors.rightMargin: 12.5
        y: 12.5
        name: "info"
        size: 17
        color: Theme.color.label.secondary
        MouseArea { anchors.fill: parent; onClicked: row.info() }
    }
    Spinner {
        anchors.right: parent.right
        anchors.rightMargin: 37.5
        y: row.paired ? 14.25 : (row.height - height) / 2
        running: row.device.busy
    }
}
