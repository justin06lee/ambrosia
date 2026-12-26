import QtQuick
import Ambrosia
import Settings

// Focus, as macOS 27 System Settings lays it out: Do Not Disturb, Reduce
// Interruptions, Sleep, and custom Focus modes with per-mode activation,
// timed durations, and live time-of-day schedules evaluated by the shell,
// plus Add Focus…, Share across devices, Focus status, and Help.
Page {
    id: page

    readonly property bool dndOn: Preferences.all.doNotDisturb ?? false
    readonly property string activeMode: dndOn ? String(Preferences.all.focusMode || "dnd") : ""
    readonly property double dndUntil: Number(Preferences.all.dndUntil ?? 0)
    readonly property bool shareAcrossDevices: Preferences.all.focusShareAcrossDevices ?? true
    readonly property bool focusStatusOn: Preferences.all.focusStatus ?? true

    readonly property var schedules: {
        try {
            const parsed = JSON.parse(String(Preferences.all.focusSchedules || "{}"));
            return (parsed && typeof parsed === "object" && !Array.isArray(parsed)) ? parsed : ({});
        } catch (e) {
            return ({});
        }
    }
    readonly property var customFocuses: {
        try {
            const parsed = JSON.parse(String(Preferences.all.focusCustomList || "[]"));
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    }

    function defaultWindowFor(k) {
        if (k === "sleep") return { from: "22:00", to: "07:00" };
        if (k === "reduce") return { from: "09:00", to: "17:00" };
        return { from: "23:00", to: "07:00" };
    }

    function scheduleFor(k) {
        const def = defaultWindowFor(k);
        const cur = schedules[k];
        return {
            enabled: Boolean(cur?.enabled),
            from: String(cur?.from || def.from),
            to: String(cur?.to || def.to),
        };
    }

    function updateSchedule(k, enabled, from, to) {
        const next = Object.assign({}, schedules);
        next[k] = { enabled: Boolean(enabled), from: String(from), to: String(to) };
        Preferences.set("focusSchedules", JSON.stringify(next));
    }

    function addCustomFocus(name, tint) {
        const clean = String(name || "").trim();
        if (clean === "") return;
        const id = clean.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "") || ("focus-" + Date.now());
        const uniqueId = customFocuses.some(f => f.id === id) ? (id + "-" + (Date.now() % 1000)) : id;
        const next = customFocuses.concat([{ id: uniqueId, name: clean, glyph: "focus", tint: tint || "indigo" }]);
        Preferences.set("focusCustomList", JSON.stringify(next));
    }

    function deleteCustomFocus(id) {
        const key = "custom:" + id;
        if (activeMode === key) {
            Preferences.set("doNotDisturb", false);
            Preferences.set("dndUntil", 0);
            Preferences.set("focusMode", "");
        }
        const nextSched = Object.assign({}, schedules);
        delete nextSched[key];
        Preferences.set("focusSchedules", JSON.stringify(nextSched));
        Preferences.set("focusCustomList", JSON.stringify(customFocuses.filter(f => f.id !== id)));
    }

    function badgeFor(k) {
        if (activeMode === k) {
            if (dndUntil > Date.now()) {
                const fmt = (Preferences.all.clock24 ?? false) ? "HH:mm" : "h:mm AP";
                return qsTr("Until ") + Qt.formatTime(new Date(dndUntil), fmt);
            }
            return qsTr("On");
        }
        const sc = scheduleFor(k);
        if (sc.enabled)
            return sc.from + "–" + sc.to;
        return "";
    }

    function eveningTargetMs() {
        const d = new Date();
        const target = new Date(d.getFullYear(), d.getMonth(), d.getDate(), 19, 0, 0, 0);
        if (target.getTime() <= d.getTime() + 60000) {
            target.setDate(target.getDate() + 1);
            target.setHours(7, 0, 0, 0);
        }
        return target.getTime();
    }

    function durationChoiceFor(k) {
        if (activeMode !== k || dndUntil <= Date.now()) return "manual";
        return (dndUntil - Date.now()) <= 3700000 ? "hour" : "evening";
    }

    function applyDuration(k, choice) {
        Preferences.set("focusMode", k);
        Preferences.set("doNotDisturb", true);
        if (choice === "manual")
            Preferences.set("dndUntil", 0);
        else if (choice === "hour")
            Preferences.set("dndUntil", Date.now() + 3600000);
        else if (choice === "evening")
            Preferences.set("dndUntil", eveningTargetMs());
    }

    readonly property var hourItems: {
        const list = [];
        for (let h = 0; h < 24; h++) {
            const hh = (h < 10 ? "0" : "") + h + ":00";
            const label = (Preferences.all.clock24 ?? false)
                ? hh
                : (h === 0 ? "12:00 AM" : h < 12 ? (h + ":00 AM") : h === 12 ? "12:00 PM" : ((h - 12) + ":00 PM"));
            list.push({ text: label, value: hh });
        }
        return list;
    }

    component FocusRow: Item {
        id: row
        property string name
        property string glyph
        property string tint
        property string badge: ""
        signal clicked()

        width: parent.width
        height: 52
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: row.badge !== "" ? (row.name + ", " + row.badge) : row.name
        Keys.onSpacePressed: (event) => { row.clicked(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { row.clicked(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { row.clicked(); event.accepted = true; }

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
            x: 11.5
            anchors.verticalCenter: parent.verticalCenter
            size: 29
            glyph: row.glyph
            tint: row.tint
        }
        Label {
            x: 52
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: row.name
        }
        Label {
            visible: row.badge !== ""
            x: rowChevron.x - width - 6
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: row.badge
            color: Theme.color.label.secondary
        }
        Glyph {
            id: rowChevron
            x: parent.width - Look.chevronRight - width + 3
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronRight"
            size: 14.5
            color: Look.dark ? "#686767" : "#bfbfbf"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: row.clicked()
        }
    }

    Box {
        FocusRow {
            name: qsTr("Do Not Disturb")
            glyph: "focus"
            tint: "indigo"
            badge: page.badgeFor("dnd")
            onClicked: focusSheet.openFor("dnd", qsTr("Do Not Disturb"), qsTr("Holds back notifications, except urgent ones."), false)
        }
        FocusRow {
            name: qsTr("Reduce Interruptions")
            glyph: "sparkles"
            tint: "purple"
            badge: page.badgeFor("reduce")
            onClicked: focusSheet.openFor("reduce", qsTr("Reduce Interruptions"), qsTr("Silences non-urgent notifications during deep work."), false)
        }
        FocusRow {
            name: qsTr("Sleep")
            glyph: "bed"
            tint: "mint"
            badge: page.badgeFor("sleep")
            onClicked: focusSheet.openFor("sleep", qsTr("Sleep"), qsTr("Silences notifications overnight during your Sleep schedule."), false)
        }
        Repeater {
            model: page.customFocuses
            FocusRow {
                required property var modelData
                name: modelData.name
                glyph: modelData.glyph || "focus"
                tint: modelData.tint || "indigo"
                badge: page.badgeFor("custom:" + modelData.id)
                onClicked: focusSheet.openFor("custom:" + modelData.id, modelData.name, qsTr("Custom Focus mode silencing notifications while active."), true, modelData.id)
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 24
        PushButton {
            anchors.right: parent.right
            text: qsTr("Add Focus…")
            onWindow: true
            onClicked: {
                addSheet.draftName = "";
                addSheet.draftTint = "blue";
                addSheet.open = true;
            }
        }
    }

    Box {
        FormRow {
            height: 66
            contentOffset: 0.5
            firstLine: Look.switchHeight
            label: qsTr("Share across devices")
            description: qsTr("Focus is shared across your devices, and turning one on for this device will turn it on for all of them.")
            Switch {
                checked: page.shareAcrossDevices
                onToggled: Preferences.set("focusShareAcrossDevices", !page.shareAcrossDevices)
            }
        }
    }

    Box {
        Item {
            id: focusStatusRow
            width: parent.width
            height: 68
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: qsTr("Focus status")
            Accessible.checked: page.focusStatusOn
            Keys.onSpacePressed: (event) => { Preferences.set("focusStatus", !page.focusStatusOn); event.accepted = true; }
            Keys.onReturnPressed: (event) => { Preferences.set("focusStatus", !page.focusStatusOn); event.accepted = true; }
            Keys.onEnterPressed: (event) => { Preferences.set("focusStatus", !page.focusStatusOn); event.accepted = true; }
            Rectangle {
                visible: focusStatusRow.activeFocus
                anchors.fill: parent
                anchors.margins: 2
                radius: 6
                color: "transparent"
                border.width: 2
                border.color: Look.focusRing
            }
            Label {
                x: Look.boxPadding
                y: 10.5
                text: qsTr("Focus status")
            }
            Label {
                x: Look.boxPadding
                y: 30.5
                width: parent.width - 70
                style: Theme.text.caption
                color: Theme.color.label.secondary
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("When you give an app permission, it can share that you have notifications silenced when using Focus.")
            }
            Label {
                x: statusChevron.x - width - 5
                y: 10.5
                text: page.focusStatusOn ? qsTr("On") : qsTr("Off")
                color: Theme.color.label.secondary
            }
            Glyph {
                id: statusChevron
                x: parent.width - Look.chevronRight - width + 3
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronRight"
                size: 14.5
                color: Look.dark ? "#686767" : "#bfbfbf"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: Preferences.set("focusStatus", !page.focusStatusOn)
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 36
        HelpButton {
            anchors.right: parent.right
            y: 10
        }
    }

    Sheet {
        id: focusSheet
        settings: page.settings
        sheetWidth: 440
        property string kind: "dnd"
        property string titleText: qsTr("Do Not Disturb")
        property string descText: qsTr("Holds back notifications, except urgent ones.")
        property bool isCustom: false
        property string customId: ""
        readonly property bool thisOn: page.activeMode === kind
        readonly property var sched: page.scheduleFor(kind)

        function openFor(k, t, d, custom, cid) {
            kind = k;
            titleText = t;
            descText = d || qsTr("Holds back notifications, except urgent ones.");
            isCustom = Boolean(custom);
            customId = String(cid || "");
            open = true;
        }
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: focusSheet.titleText
                description: focusSheet.descText
                firstLine: Look.switchHeight
                Switch {
                    checked: focusSheet.thisOn
                    onToggled: {
                        if (focusSheet.thisOn) {
                            Preferences.set("doNotDisturb", false);
                            Preferences.set("dndUntil", 0);
                            Preferences.set("focusMode", "");
                        } else {
                            Preferences.set("focusMode", focusSheet.kind);
                            Preferences.set("dndUntil", 0);
                            Preferences.set("doNotDisturb", true);
                        }
                    }
                }
            }
            FormRow {
                label: qsTr("Duration")
                PopUpButton {
                    enabled: focusSheet.thisOn
                    items: [
                        { text: qsTr("Until Turned Off"), value: "manual" },
                        { text: qsTr("For 1 Hour"), value: "hour" },
                        { text: (new Date().getHours() >= 19) ? qsTr("Until Tomorrow Morning") : qsTr("Until This Evening"), value: "evening" },
                    ]
                    current: page.durationChoiceFor(focusSheet.kind)
                    onChosen: (value) => page.applyDuration(focusSheet.kind, value)
                }
            }
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Turn on automatically")
                description: qsTr("Activate this Focus on a daily time schedule.")
                firstLine: Look.switchHeight
                Switch {
                    checked: focusSheet.sched.enabled
                    onToggled: page.updateSchedule(focusSheet.kind, !focusSheet.sched.enabled, focusSheet.sched.from, focusSheet.sched.to)
                }
            }
            FormRow {
                visible: focusSheet.sched.enabled
                label: qsTr("From")
                PopUpButton {
                    items: page.hourItems
                    current: focusSheet.sched.from
                    onChosen: (value) => page.updateSchedule(focusSheet.kind, true, value, focusSheet.sched.to)
                }
            }
            FormRow {
                visible: focusSheet.sched.enabled
                label: qsTr("To")
                PopUpButton {
                    items: page.hourItems
                    current: focusSheet.sched.to
                    onChosen: (value) => page.updateSchedule(focusSheet.kind, true, focusSheet.sched.from, value)
                }
            }
        }
        leading: [
            PushButton {
                visible: focusSheet.isCustom
                text: qsTr("Delete Focus")
                onClicked: {
                    page.deleteCustomFocus(focusSheet.customId);
                    focusSheet.close();
                }
            }
        ]
        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                onClicked: focusSheet.close()
            }
        ]
    }

    Sheet {
        id: addSheet
        settings: page.settings
        sheetWidth: 400
        property string draftName: ""
        property string draftTint: "blue"
        onAccepted: {
            if (draftName.trim() !== "") {
                page.addCustomFocus(draftName, draftTint);
                close();
            }
        }
        Label {
            text: qsTr("New Custom Focus")
            style: Theme.text.headline
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Name")
                NameField {
                    width: 220
                    value: addSheet.draftName
                    placeholder: qsTr("Work, Reading, Gaming…")
                    onTextChanged: addSheet.draftName = text
                }
            }
            FormRow {
                label: qsTr("Color")
                PopUpButton {
                    items: [
                        { text: qsTr("Blue"), value: "blue" },
                        { text: qsTr("Indigo"), value: "indigo" },
                        { text: qsTr("Purple"), value: "purple" },
                        { text: qsTr("Teal"), value: "teal" },
                        { text: qsTr("Green"), value: "green" },
                        { text: qsTr("Orange"), value: "orange" },
                        { text: qsTr("Pink"), value: "pink" },
                    ]
                    current: addSheet.draftTint
                    onChosen: (value) => addSheet.draftTint = value
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                onClicked: addSheet.close()
            },
            PushButton {
                text: qsTr("Add")
                primary: true
                enabled: addSheet.draftName.trim() !== ""
                onClicked: {
                    page.addCustomFocus(addSheet.draftName, addSheet.draftTint);
                    addSheet.close();
                }
            }
        ]
    }
}
