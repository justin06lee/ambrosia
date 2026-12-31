import QtQuick
import Ambrosia
import Settings

// A Wi-Fi network in a list, as System Settings has it: its name, with
// room before it for the check by the one in use; a lock if it takes a
// password and its signal at the right; pointed at, a Connect button left
// of them, and its ⋯ right of them. Known networks' rows are 40 tall,
// others' 44.
Item {
    id: row

    required property var network
    property bool known: false
    signal connect()
    signal more(Item button)

    width: parent ? parent.width : Look.boxWidth
    height: known ? 40 : 44
    Accessible.role: Accessible.ListItem
    Accessible.name: network.ssid

    HoverHandler { id: hover }

    Glyph {
        visible: row.network.current
        anchors.left: parent.left
        anchors.leftMargin: 18.2
        y: (row.height - 16) / 2 + 0.5
        name: "tick"
        size: 16
    }
    Label {
        anchors.left: parent.left
        anchors.leftMargin: 41
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: connectButton.left
        anchors.rightMargin: 8
        horizontalAlignment: Text.AlignLeft
        text: row.network.ssid
        elide: Text.ElideRight
    }
    PushButton {
        id: connectButton
        anchors.right: sig.left
        anchors.rightMargin: 7
        anchors.verticalCenter: parent.verticalCenter
        width: 76
        visible: hover.hovered && !row.network.current
        text: qsTr("Connect")
        onClicked: row.connect()
    }
    NetworkSignal {
        id: sig
        anchors.right: moreButton.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        secure: row.network.secure
        bars: row.network.bars
    }
    Glyph {
        id: moreButton
        anchors.right: parent.right
        anchors.rightMargin: 28
        anchors.verticalCenter: parent.verticalCenter
        name: "more"
        size: 18.7
        color: Theme.color.label.secondary
        Accessible.role: Accessible.ButtonMenu
        Accessible.name: qsTr("Show Detail")
        MouseArea { anchors.fill: parent; onClicked: row.more(moreButton) }
    }
}
