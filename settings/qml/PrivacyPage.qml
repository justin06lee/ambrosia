import QtQuick
import Ambrosia
import Settings

// Privacy & Security, as macOS 26 System Settings lays it out: Privacy header
// card, Location Services card, full list of data & hardware permission
// categories (Calendars, Contacts, Files & Folders, Full Disk Access, Home,
// Media & Music, Passkeys, Photos, Camera, Microphone, Screen & System Audio
// Recording), and Security ▸ Disk encryption.
Page {
    id: page

    readonly property bool firewallOn: Network.firewallBackend !== "" ? Network.firewallActive : (Preferences.all.firewallEnabled ?? false)

    Component.onCompleted: {
        Privacy.read();
        Network.readFirewall();
    }

    readonly property var kinds: [
        { id: "calendars", name: qsTr("Calendars"), glyph: "calendarIcon", tint: "white", glyphColor: "#ff3b30", portal: false },
        { id: "contacts", name: qsTr("Contacts"), glyph: "personCard", tint: "gray", glyphColor: "white", portal: false },
        { id: "files", name: qsTr("Files & Folders"), glyph: "folder", tint: "cyan", glyphColor: "white", portal: false },
        { id: "home", name: qsTr("Home"), glyph: "house", tint: "white", glyphColor: "#ff9500", portal: false },
        { id: "media", name: qsTr("Media & Music"), glyph: "musicNote", tint: "white", glyphColor: "#1d1d1f", portal: false },
        { id: "passkeys", name: qsTr("Passkeys Access for Web Browsers"), glyph: "key", tint: "gray", glyphColor: "white", portal: false },
        { id: "photos", name: qsTr("Photos"), glyph: "photosIcon", tint: "white", glyphColor: "#007aff", portal: false },
        { id: "reminders", name: qsTr("Reminders"), glyph: "loginitems", tint: "white", glyphColor: "#007aff", portal: false },
        { id: "fulldisk", name: qsTr("Full Disk Access"), glyph: "storage", tint: "gray", glyphColor: "white", portal: false },
        { id: "camera", name: qsTr("Camera"), glyph: "camera", tint: "gray", glyphColor: "white", portal: true },
        { id: "microphone", name: qsTr("Microphone"), glyph: "microphone", tint: "orange", glyphColor: "white", portal: true },
        { id: "screen", name: qsTr("Screen & System Audio Recording"), glyph: "screenRecording", tint: "red", glyphColor: "white", portal: true },
    ]

    function countFor(id) {
        return (Privacy.apps[id] ?? []).filter(app => app.allowed).length;
    }

    function summaryFor(kind) {
        const n = countFor(kind.id);
        if (n === 0)
            return qsTr("None");
        return n === 1 ? qsTr("1 app") : qsTr("%1 apps").arg(n);
    }

    Box {
        Item {
            width: parent.width
            height: 65.5
            PaneIcon {
                x: Look.boxPadding
                y: 11.5
                glyph: "privacy"
                tint: "blue"
                size: 28
            }
            Column {
                x: 48
                y: 10.5
                width: parent.width - x - Look.boxPadding
                spacing: 2
                Label {
                    text: qsTr("Privacy")
                }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    textFormat: Text.RichText
                    text: qsTr("Control which apps can access your data, location, camera, and microphone, and manage safety protections.")
                        + " <a href='help' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#007aff") + ";'>" + qsTr("Learn more…") + "</a>"
                    onLinkActivated: if (page.settings && page.settings.showHelp) page.settings.showHelp("privacy")
                }
            }
        }
    }

    Box {
        Item {
            id: locationRow
            width: parent.width
            height: 42
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Location Services")
            Keys.onSpacePressed: (event) => { locationSheet.open = true; event.accepted = true; }
            Keys.onReturnPressed: (event) => { locationSheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { locationSheet.open = true; event.accepted = true; }
            Rectangle {
                visible: locationRow.activeFocus
                anchors.fill: parent
                anchors.margins: 2
                radius: 6
                color: "transparent"
                border.width: 2
                border.color: Look.focusRing
            }
            PaneIcon {
                x: 9.5
                anchors.verticalCenter: parent.verticalCenter
                size: 22
                glyph: "locationArrow"
                tint: "blue"
            }
            Label {
                x: 40.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Location Services")
            }
            Label {
                anchors.right: locChevron.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: (Preferences.all.locationServices ?? true) ? "1" : "0"
            }
            Glyph {
                id: locChevron
                x: parent.width - Look.chevronRight - width + 3
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronRight"
                size: 14.5
                color: Look.dark ? "#686767" : "#bfbfbf"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: locationSheet.open = true
            }
        }
    }

    Box {
        Repeater {
            model: page.kinds
            Item {
                id: row
                required property var modelData
                width: parent ? parent.width : Look.boxWidth
                height: 52
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: row.modelData.name
                Keys.onSpacePressed: (event) => { page.settings.choose("privacy-apps?" + row.modelData.id); event.accepted = true; }
                Keys.onReturnPressed: (event) => { page.settings.choose("privacy-apps?" + row.modelData.id); event.accepted = true; }
                Keys.onEnterPressed: (event) => { page.settings.choose("privacy-apps?" + row.modelData.id); event.accepted = true; }
                Rectangle {
                    visible: row.activeFocus
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: 6
                    color: "transparent"
                    border.width: 2
                    border.color: Look.focusRing
                }
                PaneIcon {
                    x: 9.5
                    anchors.verticalCenter: parent.verticalCenter
                    size: 22
                    glyph: row.modelData.glyph
                    tint: row.modelData.tint
                    glyphColor: row.modelData.glyphColor
                }
                Column {
                    x: 40.5
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    Label { text: row.modelData.name }
                    Label {
                        text: page.summaryFor(row.modelData)
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                    }
                }
                Glyph {
                    id: chevron
                    x: row.width - Look.chevronRight - width + 3
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronRight"
                    size: 14.5
                    color: Look.dark ? "#686767" : "#bfbfbf"
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: page.settings.choose("privacy-apps?" + row.modelData.id)
                }
            }
        }
    }

    SectionHeading {
        text: qsTr("Security")
    }
    Box {
        FormRow {
            label: qsTr("Disk encryption")
            description: qsTr("Whether the disk this system starts from is encrypted.")
            value: Privacy.diskEncryption === "on" ? qsTr("On") : Privacy.diskEncryption === "off" ? qsTr("Off") : qsTr("Unknown")
        }
        FormRow {
            label: qsTr("Firewall")
            description: Network.firewallBackend !== ""
                ? (page.firewallOn ? qsTr("Active (%1)").arg(Network.firewallBackend) : qsTr("Inactive (%1)").arg(Network.firewallBackend))
                : (page.firewallOn ? qsTr("Active") : qsTr("Inactive"))
            Row {
                spacing: 10
                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: page.firewallOn
                    onToggled: {
                        const next = !checked;
                        Preferences.set("firewallEnabled", next);
                        Network.setFirewallActive(next);
                    }
                }
                PushButton {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Options…")
                    onClicked: page.settings.choose("network")
                }
            }
        }
    }

    Sheet {
        id: locationSheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Location Services")
                Switch {
                    checked: Preferences.all.locationServices ?? true
                    onToggled: Preferences.set("locationServices", !(Preferences.all.locationServices ?? true))
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                minimumWidth: 70
                onClicked: locationSheet.close()
            }
        ]
    }
}
