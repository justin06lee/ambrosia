import QtQuick
import Ambrosia
import Settings

// Notifications, as macOS 26 System Settings lays it out: header card with bell
// icon, Notification Center heading + description, Show previews (Always /
// When Unlocked / Never), indented Show Notifications toggles (sleeping,
// locked, mirroring/sharing), Summarize notifications row, and Application
// Notifications list.
Page {
    id: page

    readonly property string previewMode: {
        const mode = Preferences.all.notificationPreviewsMode;
        if (mode === "always" || mode === "unlocked" || mode === "never")
            return mode;
        return (Preferences.all.notificationPreviews === false) ? "never" : "unlocked";
    }
    readonly property bool allowWhenSleeping: Preferences.all.notificationsWhenSleeping ?? false
    readonly property bool allowWhenLocked: Preferences.all.notificationsWhenLocked ?? true
    readonly property string mirroringMode: Preferences.all.notificationsWhenMirroring ?? "off"
    readonly property bool summarizeOn: Preferences.all.notificationsSummarize ?? false

    readonly property var apps: (Preferences.all.notificationApps ?? []).map(each => {
        const parts = each.split("\t");
        return { name: parts[0], icon: parts[1] ?? "" };
    }).sort((a, b) => a.name.localeCompare(b.name))
    readonly property var off: Preferences.all.notificationsOff ?? []
    readonly property var quietApps: Preferences.all.notificationsQuiet ?? []
    readonly property var noBadgeApps: Preferences.all.notificationsNoBadge ?? []
    readonly property var muteSoundApps: Preferences.all.notificationsMuteSound ?? []
    readonly property var alertApps: Preferences.all.notificationsAlerts ?? []

    Box {
        Item {
            width: parent.width
            height: 65.5
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 11
                y: 12
                size: 26
                glyph: "notifications"
                tint: "red"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                horizontalAlignment: Text.AlignLeft
                y: 10.5
                text: qsTr("Notifications")
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                horizontalAlignment: Text.AlignLeft
                y: 28
                style: Theme.text.caption
                color: Theme.color.label.secondary
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                textFormat: Text.RichText
                text: qsTr("Customize when and how notifications appear, if they play a sound, and which apps can send them.")
                    + " <a href='help' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#0068da") + ";'>" + qsTr("Learn more…") + "</a>"
                onLinkActivated: if (page.settings && page.settings.showHelp) page.settings.showHelp("notifications")
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 65.5
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            y: 20
            text: qsTr("Notification Center")
            font.weight: 600
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            y: 38
            width: parent.width - 2 * Look.boxPadding
            style: Theme.text.caption
            color: Theme.color.label.secondary
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: qsTr("Notification Center shows your notifications in the top-right corner of your screen.\nYou can show and hide Notification Center by clicking the clock in the menu bar.")
        }
    }

    Box {
        FormRow {
            label: qsTr("Show previews")
            PopUpButton {
                items: [
                    { text: qsTr("Always"), value: "always" },
                    { text: qsTr("When Unlocked"), value: "unlocked" },
                    { text: qsTr("Never"), value: "never" },
                ]
                current: page.previewMode
                onChosen: (value) => {
                    Preferences.set("notificationPreviewsMode", value);
                    Preferences.set("notificationPreviews", value !== "never");
                }
            }
        }
        Item {
            width: parent.width
            height: 36
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show Notifications:")
            }
        }
        Item {
            property real dividerInset: 41
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 40.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("when display is sleeping")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: page.allowWhenSleeping
                onToggled: Preferences.set("notificationsWhenSleeping", !page.allowWhenSleeping)
            }
        }
        Item {
            property real dividerInset: 41
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 40.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("when screen is locked")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: page.allowWhenLocked
                onToggled: Preferences.set("notificationsWhenLocked", !page.allowWhenLocked)
            }
        }
        Item {
            width: parent.width
            height: 37
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 40.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("when mirroring or sharing the display")
            }
            PopUpButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                items: [
                    { text: qsTr("Notifications Off"), value: "off" },
                    { text: qsTr("Allow Notifications"), value: "allow" },
                ]
                current: page.mirroringMode
                onChosen: (value) => Preferences.set("notificationsWhenMirroring", value)
            }
        }
        Item {
            id: summarizeRow
            width: parent.width
            height: 36
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: qsTr("Summarize notifications")
            Accessible.checked: page.summarizeOn
            Keys.onSpacePressed: (event) => { Preferences.set("notificationsSummarize", !page.summarizeOn); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Preferences.set("notificationsSummarize", !page.summarizeOn); event.accepted = true; }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Preferences.set("notificationsSummarize", !page.summarizeOn); event.accepted = true; }
            Rectangle {
                visible: summarizeRow.activeFocus
                anchors.fill: parent
                anchors.margins: 2
                radius: 6
                color: "transparent"
                border.width: 2
                border.color: Look.focusRing
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Summarize notifications")
            }
            Label {
                anchors.right: summarizeChevron.left
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: page.summarizeOn ? qsTr("On") : qsTr("Off")
                color: Theme.color.label.secondary
            }
            Glyph {
                id: summarizeChevron
                anchors.right: parent.right
                anchors.rightMargin: Look.chevronRight - 3
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronRight"
                size: 14.5
                color: Look.dark ? "#686767" : "#bfbfbf"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: Preferences.set("notificationsSummarize", !page.summarizeOn)
            }
        }
    }

    SectionHeading { text: qsTr("Application Notifications") }
    Box {
        Item {
            visible: page.apps.length === 0
            width: parent.width
            height: 52
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Apps appear here once they've sent a notification.")
            }
        }
        Repeater {
            model: page.apps
            Item {
                id: row
                required property var modelData
                readonly property bool allowed: !page.off.includes(modelData.name)
                readonly property bool quiet: page.quietApps.includes(modelData.name)
                width: parent.width
                height: 52
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: row.modelData.name
                Keys.onSpacePressed: (event) => { appNotifSheet.openFor(row.modelData.name); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } appNotifSheet.openFor(row.modelData.name); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } appNotifSheet.openFor(row.modelData.name); event.accepted = true; }
                Rectangle {
                    visible: row.activeFocus
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: 6
                    color: "transparent"
                    border.width: 2
                    border.color: Look.focusRing
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: appNotifSheet.openFor(row.modelData.name)
                }
                Image {
                    id: appIcon
                    anchors.left: parent.left
                    anchors.leftMargin: 7.5
                    anchors.verticalCenter: parent.verticalCenter
                    width: 33
                    height: 33
                    sourceSize: Qt.size(66, 66)
                    visible: status === Image.Ready && implicitWidth > 0
                    source: {
                        const ic = row.modelData.icon;
                        if (!ic) return "";
                        return (ic.startsWith("/") || ic.startsWith("file:")) ? ic : "image://icon/" + ic;
                    }
                }
                PaneIcon {
                    anchors.left: parent.left
                    anchors.leftMargin: 10.5
                    anchors.verticalCenter: parent.verticalCenter
                    size: 27
                    visible: !appIcon.visible
                    glyph: "notifications"
                    tint: "red"
                }
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 48
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -0.5
                    spacing: 2
                    Label { text: row.modelData.name }
                    Label {
                        readonly property bool isAlert: page.alertApps.includes(row.modelData.name)
                        readonly property bool hasSound: !page.muteSoundApps.includes(row.modelData.name)
                        readonly property bool hasBadge: !page.noBadgeApps.includes(row.modelData.name)
                        text: {
                            if (!row.allowed) return qsTr("Off");
                            const parts = [row.quiet ? qsTr("None") : (isAlert ? qsTr("Alerts") : qsTr("Banners"))];
                            if (!row.quiet && hasSound) parts.push(qsTr("Sounds"));
                            if (hasBadge) parts.push(qsTr("Badges"));
                            return parts.join(", ");
                        }
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                    }
                }
                Glyph {
                    anchors.right: parent.right
                    anchors.rightMargin: Look.chevronRight - 3
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronRight"
                    size: 14.5
                    color: Look.dark ? "#686767" : "#bfbfbf"
                }
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 35.5
        HelpButton {
            anchors.right: parent.right
            y: 11.5
            topic: "notifications"
        }
    }

    Sheet {
        id: appNotifSheet
        settings: page.settings
        sheetWidth: 420
        below: 24
        property string appName: ""
        readonly property bool appAllowed: appName !== "" && !page.off.includes(appName)
        readonly property bool appQuiet: appName !== "" && page.quietApps.includes(appName)
        readonly property bool appAlert: appName !== "" && page.alertApps.includes(appName)
        readonly property bool appBadge: appName !== "" && !page.noBadgeApps.includes(appName)
        readonly property bool appSound: appName !== "" && !page.muteSoundApps.includes(appName)
        readonly property string appStyle: appQuiet ? "none" : (appAlert ? "alerts" : "banners")
        function openFor(name) {
            appName = name;
            open = true;
        }
        function setStyle(style) {
            const name = appName;
            if (!name) return;
            Preferences.set("notificationsQuiet", style === "none"
                ? (page.quietApps.includes(name) ? page.quietApps : page.quietApps.concat([name]))
                : page.quietApps.filter(each => each !== name));
            Preferences.set("notificationsAlerts", style === "alerts"
                ? (page.alertApps.includes(name) ? page.alertApps : page.alertApps.concat([name]))
                : page.alertApps.filter(each => each !== name));
        }
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Allow notifications from %1").arg(appNotifSheet.appName)
                Switch {
                    checked: appNotifSheet.appAllowed
                    onToggled: Preferences.set("notificationsOff", appNotifSheet.appAllowed
                        ? page.off.concat([appNotifSheet.appName])
                        : page.off.filter(each => each !== appNotifSheet.appName))
                }
            }
            FormRow {
                label: qsTr("Alert style")
                description: qsTr("Banners appear briefly; Alerts stay on screen until dismissed.")
                PopUpButton {
                    enabled: appNotifSheet.appAllowed
                    items: [
                        { text: qsTr("None"), value: "none" },
                        { text: qsTr("Banners"), value: "banners" },
                        { text: qsTr("Alerts"), value: "alerts" },
                    ]
                    current: appNotifSheet.appStyle
                    onChosen: (v) => appNotifSheet.setStyle(v)
                }
            }
            FormRow {
                label: qsTr("Badge application icon")
                Switch {
                    enabled: appNotifSheet.appAllowed
                    checked: appNotifSheet.appBadge
                    onToggled: Preferences.set("notificationsNoBadge", appNotifSheet.appBadge
                        ? page.noBadgeApps.concat([appNotifSheet.appName])
                        : page.noBadgeApps.filter(each => each !== appNotifSheet.appName))
                }
            }
            FormRow {
                label: qsTr("Play sound for notification")
                Switch {
                    enabled: appNotifSheet.appAllowed && !appNotifSheet.appQuiet
                    checked: appNotifSheet.appSound
                    onToggled: Preferences.set("notificationsMuteSound", appNotifSheet.appSound
                        ? page.muteSoundApps.concat([appNotifSheet.appName])
                        : page.muteSoundApps.filter(each => each !== appNotifSheet.appName))
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                minimumWidth: 70
                onClicked: appNotifSheet.close()
            }
        ]
    }
}
