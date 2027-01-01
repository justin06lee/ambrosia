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

    readonly property bool firewallAvailable: Network.firewallBackend !== ""
    readonly property bool firewallOn: firewallAvailable && Network.firewallActive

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
        if (!kind.portal)
            return qsTr("Not available");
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
                anchors.left: parent.left
                anchors.leftMargin: 11
                y: 12
                glyph: "privacy"
                tint: "blue"
                size: 26
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 10.5
                spacing: 1
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Privacy")
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    textFormat: Text.RichText
                    text: qsTr("Control which apps can access your data, location, camera, and microphone, and manage safety protections.")
                        + " <a href='help' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#0068da") + ";'>" + qsTr("Learn more…") + "</a>"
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
            enabled: false
            opacity: 0.55
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Location Services: Not available")
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                size: Look.icon
                glyph: "locationArrow"
                tint: "blue"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 40.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Location Services")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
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
                enabled: row.modelData.portal
                opacity: row.modelData.portal ? 1.0 : 0.55
                activeFocusOnTab: row.modelData.portal
                Accessible.role: row.modelData.portal ? Accessible.Button : Accessible.StaticText
                Accessible.name: row.modelData.portal ? row.modelData.name : qsTr("%1: Not available").arg(row.modelData.name)
                Keys.onSpacePressed: (event) => { if (row.modelData.portal) { page.settings.choose("privacy-apps?" + row.modelData.id); event.accepted = true; } }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (row.modelData.portal) { page.settings.choose("privacy-apps?" + row.modelData.id); event.accepted = true; } }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (row.modelData.portal) { page.settings.choose("privacy-apps?" + row.modelData.id); event.accepted = true; } }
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
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    size: Look.icon
                    glyph: row.modelData.glyph
                    tint: row.modelData.tint
                    glyphColor: row.modelData.glyphColor
                }
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 40.5
                    anchors.right: chevron.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: row.modelData.name
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: page.summaryFor(row.modelData)
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                    }
                }
                Glyph {
                    id: chevron
                    visible: row.modelData.portal
                    anchors.right: parent.right
                    anchors.rightMargin: Look.chevronRight - 3
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronRight"
                    size: 14.5
                    color: Look.dark ? "#686767" : "#bfbfbf"
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: row.modelData.portal
                    onClicked: page.settings.choose("privacy-apps?" + row.modelData.id)
                }
            }
        }
    }

    Box {
        Item {
            id: analyticsRow
            width: parent.width
            height: 42
            enabled: false
            opacity: 0.55
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Analytics & Improvements: Not available")
            PaneIcon { anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; size: Look.icon; glyph: "analyticsBars"; tint: "blue" }
            Label { anchors.left: parent.left; anchors.leftMargin: 40.5; anchors.right: analyticsNa.left; anchors.rightMargin: 8; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Analytics & Improvements") }
            Label {
                id: analyticsNa
                anchors.right: parent.right; anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            id: adsRow
            width: parent.width
            height: 42
            enabled: false
            opacity: 0.55
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Advertising: Not available")
            PaneIcon { anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; size: Look.icon; glyph: "megaphone"; tint: "blue" }
            Label { anchors.left: parent.left; anchors.leftMargin: 40.5; anchors.right: adsNa.left; anchors.rightMargin: 8; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Advertising") }
            Label {
                id: adsNa
                anchors.right: parent.right; anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }

    Box {
        Item {
            id: reportRow
            width: parent.width
            height: 42
            enabled: false
            opacity: 0.55
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("App Privacy Report: Not available")
            PaneIcon { anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; size: Look.icon; glyph: "sparkles"; tint: "purple" }
            Label { anchors.left: parent.left; anchors.leftMargin: 40.5; anchors.right: reportNa.left; anchors.rightMargin: 8; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("App Privacy Report") }
            Label {
                id: reportNa
                anchors.right: parent.right; anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }

    Box {
        Item {
            id: locReportRow
            width: parent.width
            height: 42
            enabled: false
            opacity: 0.55
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Location Access Report: Not available")
            PaneIcon { anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; size: Look.icon; glyph: "locationArrow"; tint: "blue" }
            Label { anchors.left: parent.left; anchors.leftMargin: 40.5; anchors.right: locReportNa.left; anchors.rightMargin: 8; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Location Access Report") }
            Label {
                id: locReportNa
                anchors.right: parent.right; anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }

    SectionHeading {
        text: qsTr("Security")
    }
    Box {
        FormRow {
            height: 37.5
            enabled: false
            opacity: 0.55
            label: qsTr("Allow applications from")
            value: qsTr("Not available")
        }
    }
    Box {
        Item {
            id: encryptionRow
            width: parent.width
            height: 42
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Disk Encryption")
            Keys.onSpacePressed: (event) => { securitySheet.open = true; event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } securitySheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } securitySheet.open = true; event.accepted = true; }
            Rectangle {
                visible: encryptionRow.activeFocus
                anchors.fill: parent; anchors.margins: 2; radius: 6
                color: "transparent"; border.width: 2; border.color: Look.focusRing
            }
            PaneIcon { anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; size: Look.icon; glyph: "lockHouse"; tint: "gray" }
            Label { anchors.left: parent.left; anchors.leftMargin: 40.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Disk Encryption") }
            Label {
                anchors.right: encChevron.left; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: Privacy.diskEncryption === "on" ? qsTr("On") : Privacy.diskEncryption === "off" ? qsTr("Off") : qsTr("Unknown")
            }
            Glyph { id: encChevron; anchors.right: parent.right; anchors.rightMargin: Look.chevronRight - 3; anchors.verticalCenter: parent.verticalCenter; name: "chevronRight"; size: 14.5; color: Look.dark ? "#686767" : "#bfbfbf" }
            MouseArea { anchors.fill: parent; onClicked: securitySheet.open = true }
        }
        Item {
            id: bgSecRow
            width: parent.width
            height: 42
            enabled: false
            opacity: 0.55
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Background Security Improvements: Not available")
            PaneIcon { anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; size: Look.icon; glyph: "shieldCheck"; tint: "blue" }
            Label { anchors.left: parent.left; anchors.leftMargin: 40.5; anchors.right: bgSecNa.left; anchors.rightMargin: 8; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Background Security Improvements") }
            Label {
                id: bgSecNa
                anchors.right: parent.right; anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }
    Box {
        Item {
            id: lockdownRow
            width: parent.width
            height: 42
            enabled: false
            opacity: 0.55
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Lockdown Mode: Not available")
            PaneIcon { anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; size: Look.icon; glyph: "privacy"; tint: "blue" }
            Label { anchors.left: parent.left; anchors.leftMargin: 40.5; anchors.right: lockdownNa.left; anchors.rightMargin: 8; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Lockdown Mode") }
            Label {
                id: lockdownNa
                anchors.right: parent.right; anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }
    Item {
        width: Look.boxWidth
        height: 42
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            y: 0.5
            width: parent.width - 2 * Look.boxPadding
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: qsTr("Lockdown Mode is not available on this system. No additional app or feature restrictions are applied by this setting.")
        }
    }
    Item {
        width: Look.boxWidth
        height: 34
        Row {
            anchors.right: parent.right
            y: 10
            spacing: 10
            PushButton {
                onWindow: true
                text: qsTr("Advanced\u2026")
                onClicked: securitySheet.open = true
            }
            HelpButton {
                topic: "privacy"
            }
        }
    }

    Sheet {
        id: securitySheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Disk encryption")
                description: qsTr("Whether the disk this system starts from is encrypted.")
                value: Privacy.diskEncryption === "on" ? qsTr("On") : Privacy.diskEncryption === "off" ? qsTr("Off") : qsTr("Unknown")
            }
            FormRow {
                label: qsTr("Firewall")
                description: page.firewallAvailable
                    ? (page.firewallOn ? qsTr("Active (%1)").arg(Network.firewallBackend) : qsTr("Inactive (%1)").arg(Network.firewallBackend))
                    : qsTr("Not available (no firewall service installed)")
                Row {
                    spacing: 10
                    Switch {
                        anchors.verticalCenter: parent.verticalCenter
                        enabled: page.firewallAvailable
                        checked: page.firewallOn
                        onToggled: Network.setFirewallActive(!checked)
                    }
                    PushButton {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Options…")
                        onClicked: { securitySheet.close(); page.settings.choose("network"); }
                    }
                }
            }
            FormRow {
                label: qsTr("Require administrator password for system-wide settings")
                value: qsTr("Not available")
            }
        }
        trailing: [
            PushButton { text: qsTr("Done"); primary: true; minimumWidth: 70; onClicked: securitySheet.close() }
        ]
    }
}
