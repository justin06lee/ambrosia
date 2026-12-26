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
                x: 11
                y: 12
                glyph: "privacy"
                tint: "blue"
                size: 26
            }
            Column {
                x: 48
                y: 10.5
                width: parent.width - x - Look.boxPadding
                spacing: 1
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
                anchors.rightMargin: 6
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

    Box {
        Item {
            id: analyticsRow
            width: parent.width
            height: 42
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Analytics & Improvements")
            Keys.onSpacePressed: (event) => { analyticsSheet.open = true; event.accepted = true; }
            Keys.onReturnPressed: (event) => { analyticsSheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { analyticsSheet.open = true; event.accepted = true; }
            Rectangle {
                visible: analyticsRow.activeFocus
                anchors.fill: parent; anchors.margins: 2; radius: 6
                color: "transparent"; border.width: 2; border.color: Look.focusRing
            }
            PaneIcon { x: 9.5; anchors.verticalCenter: parent.verticalCenter; size: 22; glyph: "analyticsBars"; tint: "blue" }
            Label { x: 40.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Analytics & Improvements") }
            Glyph { x: parent.width - Look.chevronRight - width + 3; anchors.verticalCenter: parent.verticalCenter; name: "chevronRight"; size: 14.5; color: Look.dark ? "#686767" : "#bfbfbf" }
            MouseArea { anchors.fill: parent; onClicked: analyticsSheet.open = true }
        }
        Item {
            id: adsRow
            width: parent.width
            height: 42
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Advertising")
            Keys.onSpacePressed: (event) => { analyticsSheet.open = true; event.accepted = true; }
            Keys.onReturnPressed: (event) => { analyticsSheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { analyticsSheet.open = true; event.accepted = true; }
            Rectangle {
                visible: adsRow.activeFocus
                anchors.fill: parent; anchors.margins: 2; radius: 6
                color: "transparent"; border.width: 2; border.color: Look.focusRing
            }
            PaneIcon { x: 9.5; anchors.verticalCenter: parent.verticalCenter; size: 22; glyph: "megaphone"; tint: "blue" }
            Label { x: 40.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Advertising") }
            Glyph { x: parent.width - Look.chevronRight - width + 3; anchors.verticalCenter: parent.verticalCenter; name: "chevronRight"; size: 14.5; color: Look.dark ? "#686767" : "#bfbfbf" }
            MouseArea { anchors.fill: parent; onClicked: analyticsSheet.open = true }
        }
    }

    Box {
        Item {
            id: reportRow
            width: parent.width
            height: 42
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("App Privacy Report")
            Keys.onSpacePressed: (event) => { Preferences.set("appPrivacyReport", !(Preferences.all.appPrivacyReport ?? true)); event.accepted = true; }
            Keys.onReturnPressed: (event) => { Preferences.set("appPrivacyReport", !(Preferences.all.appPrivacyReport ?? true)); event.accepted = true; }
            Keys.onEnterPressed: (event) => { Preferences.set("appPrivacyReport", !(Preferences.all.appPrivacyReport ?? true)); event.accepted = true; }
            Rectangle {
                visible: reportRow.activeFocus
                anchors.fill: parent; anchors.margins: 2; radius: 6
                color: "transparent"; border.width: 2; border.color: Look.focusRing
            }
            PaneIcon { x: 9.5; anchors.verticalCenter: parent.verticalCenter; size: 22; glyph: "sparkles"; tint: "purple" }
            Label { x: 40.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("App Privacy Report") }
            Label {
                anchors.right: reportChevron.left; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: (Preferences.all.appPrivacyReport ?? true) ? qsTr("On") : qsTr("Off")
            }
            Glyph { id: reportChevron; x: parent.width - Look.chevronRight - width + 3; anchors.verticalCenter: parent.verticalCenter; name: "chevronRight"; size: 14.5; color: Look.dark ? "#686767" : "#bfbfbf" }
            MouseArea { anchors.fill: parent; onClicked: Preferences.set("appPrivacyReport", !(Preferences.all.appPrivacyReport ?? true)) }
        }
    }

    Box {
        Item {
            id: locReportRow
            width: parent.width
            height: 42
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Location Access Report")
            Keys.onSpacePressed: (event) => { Preferences.set("locationAccessReport", !(Preferences.all.locationAccessReport ?? true)); event.accepted = true; }
            Keys.onReturnPressed: (event) => { Preferences.set("locationAccessReport", !(Preferences.all.locationAccessReport ?? true)); event.accepted = true; }
            Keys.onEnterPressed: (event) => { Preferences.set("locationAccessReport", !(Preferences.all.locationAccessReport ?? true)); event.accepted = true; }
            Rectangle {
                visible: locReportRow.activeFocus
                anchors.fill: parent; anchors.margins: 2; radius: 6
                color: "transparent"; border.width: 2; border.color: Look.focusRing
            }
            PaneIcon { x: 9.5; anchors.verticalCenter: parent.verticalCenter; size: 22; glyph: "locationArrow"; tint: "blue" }
            Label { x: 40.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Location Access Report") }
            Label {
                anchors.right: locReportChevron.left; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: (Preferences.all.locationAccessReport ?? true) ? qsTr("On") : qsTr("Off")
            }
            Glyph { id: locReportChevron; x: parent.width - Look.chevronRight - width + 3; anchors.verticalCenter: parent.verticalCenter; name: "chevronRight"; size: 14.5; color: Look.dark ? "#686767" : "#bfbfbf" }
            MouseArea { anchors.fill: parent; onClicked: Preferences.set("locationAccessReport", !(Preferences.all.locationAccessReport ?? true)) }
        }
    }

    SectionHeading {
        text: qsTr("Security")
    }
    Box {
        FormRow {
            height: 37.5
            label: qsTr("Allow applications from")
            PopUpButton {
                items: [
                    { text: qsTr("Store & Known Developers"), value: "identified" },
                    { text: qsTr("App Store"), value: "store" },
                    { text: qsTr("Anywhere"), value: "anywhere" },
                ]
                current: Preferences.all.allowAppsFrom ?? "identified"
                onChosen: (v) => Preferences.set("allowAppsFrom", v)
            }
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
            Keys.onReturnPressed: (event) => { securitySheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { securitySheet.open = true; event.accepted = true; }
            Rectangle {
                visible: encryptionRow.activeFocus
                anchors.fill: parent; anchors.margins: 2; radius: 6
                color: "transparent"; border.width: 2; border.color: Look.focusRing
            }
            PaneIcon { x: 9.5; anchors.verticalCenter: parent.verticalCenter; size: 22; glyph: "lockHouse"; tint: "gray" }
            Label { x: 40.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Disk Encryption") }
            Label {
                anchors.right: encChevron.left; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: Privacy.diskEncryption === "on" ? qsTr("On") : Privacy.diskEncryption === "off" ? qsTr("Off") : qsTr("Unknown")
            }
            Glyph { id: encChevron; x: parent.width - Look.chevronRight - width + 3; anchors.verticalCenter: parent.verticalCenter; name: "chevronRight"; size: 14.5; color: Look.dark ? "#686767" : "#bfbfbf" }
            MouseArea { anchors.fill: parent; onClicked: securitySheet.open = true }
        }
        Item {
            id: bgSecRow
            width: parent.width
            height: 42
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Background Security Improvements")
            Keys.onSpacePressed: (event) => { securitySheet.open = true; event.accepted = true; }
            Keys.onReturnPressed: (event) => { securitySheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { securitySheet.open = true; event.accepted = true; }
            Rectangle {
                visible: bgSecRow.activeFocus
                anchors.fill: parent; anchors.margins: 2; radius: 6
                color: "transparent"; border.width: 2; border.color: Look.focusRing
            }
            PaneIcon { x: 9.5; anchors.verticalCenter: parent.verticalCenter; size: 22; glyph: "shieldCheck"; tint: "blue" }
            Label { x: 40.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Background Security Improvements") }
            Glyph { x: parent.width - Look.chevronRight - width + 3; anchors.verticalCenter: parent.verticalCenter; name: "chevronRight"; size: 14.5; color: Look.dark ? "#686767" : "#bfbfbf" }
            MouseArea { anchors.fill: parent; onClicked: securitySheet.open = true }
        }
    }
    Box {
        Item {
            id: lockdownRow
            width: parent.width
            height: 42
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Lockdown Mode")
            Keys.onSpacePressed: (event) => { lockdownSheet.open = true; event.accepted = true; }
            Keys.onReturnPressed: (event) => { lockdownSheet.open = true; event.accepted = true; }
            Keys.onEnterPressed: (event) => { lockdownSheet.open = true; event.accepted = true; }
            Rectangle {
                visible: lockdownRow.activeFocus
                anchors.fill: parent; anchors.margins: 2; radius: 6
                color: "transparent"; border.width: 2; border.color: Look.focusRing
            }
            PaneIcon { x: 9.5; anchors.verticalCenter: parent.verticalCenter; size: 22; glyph: "privacy"; tint: "blue" }
            Label { x: 40.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Lockdown Mode") }
            Label {
                anchors.right: ldChevron.left; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: (Preferences.all.lockdownMode ?? false) ? qsTr("On") : qsTr("Off")
            }
            Glyph { id: ldChevron; x: parent.width - Look.chevronRight - width + 3; anchors.verticalCenter: parent.verticalCenter; name: "chevronRight"; size: 14.5; color: Look.dark ? "#686767" : "#bfbfbf" }
            MouseArea { anchors.fill: parent; onClicked: lockdownSheet.open = true }
        }
    }
    Item {
        width: Look.boxWidth
        height: 42
        Label {
            x: Look.boxPadding
            y: 0.5
            width: parent.width - 2 * Look.boxPadding
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: qsTr("This computer can reduce your exposure to digital threats by applying security limits to apps and features. This is intended for people in high-risk situations, such as journalists, activists, and public figures.")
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
                text: qsTr("Advanced\u2026")
                onClicked: securitySheet.open = true
            }
            HelpButton {
                topic: "privacy"
            }
        }
    }

    Sheet {
        id: analyticsSheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Share system analytics")
                Switch {
                    checked: Preferences.all.shareSystemAnalytics ?? false
                    onToggled: Preferences.set("shareSystemAnalytics", !(Preferences.all.shareSystemAnalytics ?? false))
                }
            }
            FormRow {
                label: qsTr("Personalized advertising")
                Switch {
                    checked: Preferences.all.personalizedAds ?? false
                    onToggled: Preferences.set("personalizedAds", !(Preferences.all.personalizedAds ?? false))
                }
            }
        }
        trailing: [
            PushButton { text: qsTr("Done"); primary: true; minimumWidth: 70; onClicked: analyticsSheet.close() }
        ]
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
                label: qsTr("Background Security Improvements")
                Switch {
                    checked: Preferences.all.backgroundSecurityUpdates ?? true
                    onToggled: Preferences.set("backgroundSecurityUpdates", !(Preferences.all.backgroundSecurityUpdates ?? true))
                }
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
                        onClicked: { securitySheet.close(); page.settings.choose("network"); }
                    }
                }
            }
            FormRow {
                label: qsTr("Require administrator password for system-wide settings")
                Switch {
                    checked: Preferences.all.requireAdminForSystemSettings ?? true
                    onToggled: Preferences.set("requireAdminForSystemSettings", !(Preferences.all.requireAdminForSystemSettings ?? true))
                }
            }
        }
        trailing: [
            PushButton { text: qsTr("Done"); primary: true; minimumWidth: 70; onClicked: securitySheet.close() }
        ]
    }
    Sheet {
        id: lockdownSheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Lockdown Mode")
                Switch {
                    checked: Preferences.all.lockdownMode ?? false
                    onToggled: Preferences.set("lockdownMode", !(Preferences.all.lockdownMode ?? false))
                }
            }
        }
        trailing: [
            PushButton { text: qsTr("Done"); primary: true; minimumWidth: 70; onClicked: lockdownSheet.close() }
        ]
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
