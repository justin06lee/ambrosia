import QtQuick
import Ambrosia
import Settings

// A network service, as System Settings' Network lists them: its icon, its
// name, a dot and whether it's connected under it, and a chevron. Each opens
// its page: Wi-Fi's pane, the VPNs', or the service's own. Plain, at the top
// of that page, it's only the name and state.
Item {
    id: row

    required property var settings
    // {name, kind, state}, as Network gives them.
    required property var service
    property bool plain: false
    property real topInset: 0

    readonly property var look: service.kind === "thunderbolt" || String(service.name ?? "").toLowerCase().includes("thunderbolt")
        ? { glyph: "bolt", tint: "gray" }
        : ({
            wifi: { glyph: "wifi", tint: "blue" },
            ethernet: { glyph: "ethernet", tint: "gray" },
            bluetooth: { glyph: "bluetooth", tint: "blue" },
            modem: { glyph: "cellular", tint: "green" },
            vpn: { glyph: "network", tint: "blue" },
        })[service.kind] ?? { glyph: "ethernet", tint: "gray" }

    width: parent ? parent.width : Look.boxWidth
    height: 52
    activeFocusOnTab: !row.plain
    Accessible.role: row.plain ? Accessible.StaticText : Accessible.Button
    Accessible.name: row.service.name + (row.service.state ? (", " + row.service.state) : "")
    Keys.onPressed: (event) => {
        if (!row.plain && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
            row.settings.choose(row.service.kind === "wifi" ? "wifi" : row.service.kind === "vpn" ? "network-vpn" : "network-service?" + row.service.id);
            event.accepted = true;
        }
    }
    Rectangle {
        visible: !row.plain && row.activeFocus && row.focusReason === Qt.TabFocusReason
        anchors.fill: parent
        anchors.margins: 2
        radius: 6
        color: "transparent"
        border.width: 2
        border.color: Look.focusRing
    }

    PaneIcon {
        anchors.left: parent.left
        anchors.leftMargin: 11
        y: 12 + row.topInset
        size: 26
        glyph: row.look.glyph
        tint: row.look.tint
    }
    Label {
        anchors.left: parent.left
        anchors.leftMargin: 48.5
        anchors.right: chevron.visible ? chevron.left : parent.right
        anchors.rightMargin: 8
        horizontalAlignment: Text.AlignLeft
        y: 10.5 + row.topInset
        text: row.service.name
        elide: Text.ElideRight
    }
    StatusLine {
        anchors.left: parent.left
        anchors.leftMargin: 49
        y: 28.5 + row.topInset
        state: row.service.state ?? ""
    }
    Glyph {
        id: chevron
        visible: !row.plain
        anchors.right: parent.right
        anchors.rightMargin: 7
        y: 19.5
        name: "chevronRight"
        size: 14
        color: Theme.color.label.tertiary
    }
    MouseArea {
        visible: !row.plain
        anchors.fill: parent
        onClicked: row.settings.choose(row.service.kind === "wifi" ? "wifi" : row.service.kind === "vpn" ? "network-vpn" : "network-service?" + row.service.id)
    }
}
