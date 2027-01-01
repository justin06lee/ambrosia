import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// An event's card, beside it in the view (two clicks on the event, or
// Edit ▸ Get Info): its title and place, whether it lasts whole days,
// when it starts and ends, how it repeats and until when, the alert
// before it, its calendar and its notes. Each change is made as it is set; the words when the
// keys leave their field. A change to an event that repeats is asked
// about first (this one only, or all from here on). A click anywhere
// else, or Escape, puts the card away. (Ours, in a Mac's manner: a Mac's
// own card was not looked at.)
Item {
    id: card
    objectName: "calendarEventCard"

    function localizeRepeatText(t) {
        switch (String(t ?? "")) {
        case "None": return qsTr("None");
        case "Every Day": return qsTr("Every Day");
        case "Every Week": return qsTr("Every Week");
        case "Every 2 Weeks": return qsTr("Every 2 Weeks");
        case "Every Month": return qsTr("Every Month");
        case "Every Year": return qsTr("Every Year");
        default: return String(t ?? "");
        }
    }
    function localizeAlertText(t) {
        const s = String(t ?? "");
        switch (s) {
        case "None": return qsTr("None");
        case "At time of event": return qsTr("At time of event");
        case "5 minutes before": return qsTr("5 minutes before");
        case "10 minutes before": return qsTr("10 minutes before");
        case "15 minutes before": return qsTr("15 minutes before");
        case "30 minutes before": return qsTr("30 minutes before");
        case "1 hour before": return qsTr("1 hour before");
        case "2 hours before": return qsTr("2 hours before");
        case "1 day before": return qsTr("1 day before");
        case "2 days before": return qsTr("2 days before");
        case "On day of event (9 AM)": return qsTr("On day of event (9 AM)");
        case "1 day before (9 AM)": return qsTr("1 day before (9 AM)");
        case "2 days before (9 AM)": return qsTr("2 days before (9 AM)");
        case "1 week before": return qsTr("1 week before");
        default: break;
        }
        const m = /^(\d+)\s+(minute|hour|day|week)s?\s+(before|after)$/.exec(s);
        if (m) {
            const n = Number(m[1]), u = m[2], rel = m[3];
            if (u === "minute") return rel === "before" ? (n === 1 ? qsTr("1 minute before") : qsTr("%1 minutes before").arg(n)) : (n === 1 ? qsTr("1 minute after") : qsTr("%1 minutes after").arg(n));
            if (u === "hour") return rel === "before" ? (n === 1 ? qsTr("1 hour before") : qsTr("%1 hours before").arg(n)) : (n === 1 ? qsTr("1 hour after") : qsTr("%1 hours after").arg(n));
            if (u === "day") return rel === "before" ? (n === 1 ? qsTr("1 day before") : qsTr("%1 days before").arg(n)) : (n === 1 ? qsTr("1 day after") : qsTr("%1 days after").arg(n));
            if (u === "week") return rel === "before" ? (n === 1 ? qsTr("1 week before") : qsTr("%1 weeks before").arg(n)) : (n === 1 ? qsTr("1 week after") : qsTr("%1 weeks after").arg(n));
        }
        return s;
    }
    function localizeTravelText(t) {
        switch (String(t ?? "")) {
        case "None": return qsTr("None");
        case "5 minutes": return qsTr("5 minutes");
        case "15 minutes": return qsTr("15 minutes");
        case "30 minutes": return qsTr("30 minutes");
        case "1 hour": return qsTr("1 hour");
        case "1 hour 30 minutes": return qsTr("1 hour 30 minutes");
        case "2 hours": return qsTr("2 hours");
        default: return String(t ?? "");
        }
    }
    function localizeAvailabilityText(t) {
        if (t === "Busy") return qsTr("Busy");
        if (t === "Free") return qsTr("Free");
        return String(t ?? "");
    }
    function mapChoices(list, fn) {
        return (list || []).map(item => item && item.text !== undefined ? ({ text: fn(item.text), value: item.value }) : item);
    }

    required property var window
    readonly property string key: window.card
    readonly property var at: {
        window.revision;
        return key === "" ? null : window.find(key);
    }
    // (Each asks again with every change: an event is changed in place.)
    readonly property var span: {
        window.revision;
        return at === null ? null : Logic.spanOn(at.event, at.day);
    }
    readonly property bool allDay: span?.allDay ?? false
    readonly property var rule: {
        window.revision;
        return at?.event.repeat ?? null;
    }
    readonly property string repeat: Logic.repeatValue(rule)
    // Minutes from its start; null: no alert. Plus all alerts & active time zone.
    readonly property var alert: {
        window.revision;
        return at?.event.alert ?? null;
    }
    readonly property var allAlerts: {
        window.revision;
        return at === null ? [] : Logic.eventAlerts(at.event);
    }
    readonly property string eventZone: {
        window.revision;
        return at === null ? "" : Logic.zoneOf(at.event);
    }
    readonly property int travelMinutes: {
        window.revision;
        return at?.event.travelMinutes ?? 0;
    }
    readonly property string availability: {
        window.revision;
        return at?.event.availability ?? "busy";
    }
    readonly property var attendees: {
        window.revision;
        return at?.event.attendees ?? [];
    }
    // Inline Custom Alert editor state (-1 = closed, >= 0 = alert index being edited)
    property int customAlertIndex: -1
    property int customCount: 15
    property string customUnit: "minutes"
    property string customRel: "before"
    // The event the fields were filled for, and what they were filled
    // with. `dirtyFailed` stays true after a refused save so onRevisionChanged
    // does not overwrite the user's typed text.
    property string filled: ""
    property var was: ({ title: "", location: "", url: "", notes: "" })
    property bool dirtyFailed: false
    property bool committing: false
    property bool pendingScope: false
    property var pendingDoneCallbacks: []

    function openCustomAlert(idx, currentMinutes) {
        customAlertIndex = idx;
        if (typeof currentMinutes === "number" && currentMinutes !== 0) {
            customRel = currentMinutes < 0 ? "before" : "after";
            const absM = Math.abs(currentMinutes);
            if (absM % 1440 === 0) { customCount = absM / 1440; customUnit = "days"; }
            else if (absM % 60 === 0) { customCount = absM / 60; customUnit = "hours"; }
            else { customCount = absM; customUnit = "minutes"; }
        } else {
            customCount = 15;
            customUnit = "minutes";
            customRel = "before";
        }
    }
    function applyCustomAlert() {
        const mult = customUnit === "days" ? 1440 : customUnit === "hours" ? 60 : 1;
        const mins = Math.max(1, customCount) * mult * (customRel === "after" ? 1 : -1);
        const idx = customAlertIndex;
        customAlertIndex = -1;
        card.change((each) => Logic.setAlertAt(each, idx, mins));
    }

    visible: key !== "" && at !== null

    // (Asked of the window, not `at`: this runs as the key changes, before
    // what hangs on the key has.)
    function fill() {
        const there = key === "" ? null : window.find(key);
        was = { title: there?.event.title ?? "", location: there?.event.location ?? "", url: there?.event.url ?? "", notes: there?.event.notes ?? "" };
        dirtyFailed = false;
        titleField.text = was.title;
        placeField.text = was.location;
        urlField.text = was.url;
        notesField.text = was.notes;
    }
    // The words typed are the event's (one with no title is a New Event).
    // Returns true/false synchronously when applied immediately, or "pending"
    // when waiting for the repeating-event scope prompt (`onPendingDone(status)`
    // runs later with "ok", "failed", or "cancelled").
    function commit(onPendingDone) {
        if (pendingScope) {
            if (onPendingDone)
                pendingDoneCallbacks.push(onPendingDone);
            return "pending";
        }
        if (filled === "" || window.find(filled) === null)
            return true;
        const now = { title: titleField.text.trim() || qsTr("New Event"), location: placeField.text.trim(), url: urlField.text.trim(), notes: notesField.text.trim() };
        if (now.title === was.title && now.location === was.location && now.url === was.url && now.notes === was.notes) {
            dirtyFailed = false;
            return true;
        }
        committing = true;
        let syncResult = null;
        const res = window.alter(filled, (each) => {
            each.title = now.title;
            each.location = now.location;
            each.url = now.url;
            each.notes = now.notes;
        }, undefined, (status) => {
            const wasPending = pendingScope;
            pendingScope = false;
            committing = false;
            if (status === "ok") {
                if (now.location !== "")
                    Prefs.noteLocation(now.location);
                was = now;
                dirtyFailed = false;
                syncResult = true;
            } else if (status === "failed") {
                dirtyFailed = true;
                syncResult = false;
            } else {
                dirtyFailed = false;
                syncResult = false;
            }
            if (wasPending) {
                const cbs = pendingDoneCallbacks.slice();
                pendingDoneCallbacks = [];
                for (let i = 0; i < cbs.length; ++i)
                    cbs[i](status);
            }
        });
        if (res === "pending") {
            pendingScope = true;
            if (onPendingDone)
                pendingDoneCallbacks.push(onPendingDone);
            return "pending";
        }
        committing = false;
        if (syncResult !== null)
            return syncResult;
        if (!res) {
            dirtyFailed = true;
            return false;
        }
        if (now.location !== "")
            Prefs.noteLocation(now.location);
        was = now;
        dirtyFailed = false;
        return true;
    }
    function close() {
        const askDiscard = () => {
            window.askDiscardEventChanges(() => {
                card.dirtyFailed = false;
                card.fill();
                card.window.closeCard();
            });
        };
        const res = commit((status) => {
            if (status === "ok")
                card.window.closeCard();
            else if (status === "failed")
                askDiscard();
        });
        if (res === "pending")
            return;
        if (!res) {
            askDiscard();
            return;
        }
        window.closeCard();
    }
    function change(deed, which) {
        const res = commit((status) => {
            if (status === "ok")
                window.alter(card.key, deed, which);
        });
        if (res === "pending" || !res)
            return false;
        return window.alter(key, deed, which);
    }
    onKeyChanged: {
        if (!pendingScope && !committing)
            commit();
        customAlertIndex = -1;
        filled = key;
        if (key === "") {
            dirtyFailed = false;
            return;
        }
        fill();
        if (window.cardNamed) {
            titleField.forceActiveFocus();
            titleField.selectAll();
        } else {
            box.forceActiveFocus();
        }
    }
    Connections {
        target: card.window
        // Changed from elsewhere (Undo, another program, a change not
        // made after all): shown as it is now, unless being typed, waiting
        // on a repeating-event choice, or held after a refused save.
        function onRevisionChanged() {
            if (card.visible && !card.committing && !card.pendingScope && !card.dirtyFailed && !titleField.activeFocus && !placeField.activeFocus && !urlField.activeFocus && !notesField.activeFocus && !inviteeField.activeFocus)
                card.fill();
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: card.close()
        onWheel: (wheel) => wheel.accepted = true
    }

    FocusScope {
        id: box

        // The event's place in the window; none: the card stands in the
        // window's middle.
        readonly property var beside: card.window.cardRect
        readonly property bool onRight: beside === null || beside.x + beside.width + 12 + width <= card.width - 8 || beside.x - 12 - width < 8
        readonly property real arrowY: beside === null ? -100 : beside.y + Math.min(beside.height, 40) / 2 - y
        readonly property bool arrowed: beside !== null && arrowY > 18 && arrowY < height - 18

        x: beside === null ? (card.width - width) / 2
                           : Math.max(8, Math.min(card.width - width - 8, onRight ? beside.x + beside.width + 12 : beside.x - 12 - width))
        y: beside === null ? (card.height - height) / 2
                           : Math.max(Look.toolbar + 6, Math.min(card.height - height - 12, beside.y + Math.min(beside.height, 40) / 2 - 38))
        width: 300
        height: column.height + 26

        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } card.close(); }
        Keys.onPressed: (event) => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                card.close();
                event.accepted = true;
                return;
            }
            // (Only with no field in use: a field's own Delete is its own.)
            if ((event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) && card.window.activeFocusItem === box) {
                card.window.deleteChosen();
                event.accepted = true;
            }
        }

        // The arrow, at the event.
        Rectangle {
            visible: box.arrowed
            x: box.onRight ? -6 : box.width - 6
            y: box.arrowY - 6
            width: 12
            height: 12
            rotation: 45
            color: Look.cardFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
            border.color: Theme.increaseContrast
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : Theme.showBorders
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                    : Look.rim
        }
        Rectangle {
            id: face
            anchors.fill: parent
            radius: 16
            color: Look.cardFill
            border.width: 1
            border.color: Theme.increaseContrast
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : Theme.showBorders
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                    : Look.formRim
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
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: box.forceActiveFocus() }

        component Rule: Item {
            width: column.width
            height: 13
            Rectangle { y: 6; width: parent.width; height: 0.5; color: Look.divider }
        }
        component Name: Label {
            anchors.left: parent.left
            width: 68
            horizontalAlignment: Theme.isRtl ? Text.AlignLeft : Text.AlignRight
            font.pixelSize: 11
            color: Look.second
        }
        component Words: TextInput {
            id: wordsField
            property string hint
            width: parent.width
            height: 20
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: Look.text
            selectionColor: Look.selection
            selectedTextColor: Look.text
            selectByMouse: true
            renderType: Text.NativeRendering
            Accessible.role: Accessible.EditableText
            Accessible.name: hint
            // (Return: the words are kept and the keys go to the card. A
            // focus scope gives them straight back to its field unless
            // the field lets go first.)
            function done() {
                focus = false;
                box.forceActiveFocus();
            }
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } done(); }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } done(); }
            onActiveFocusChanged: if (!activeFocus && card.window.active) card.commit()
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; cardEditMenu.field = wordsField; cardEditMenu.open(); }
            }
            Label {
                visible: parent.text === ""
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: parent.hint
                font.pixelSize: parent.font.pixelSize
                font.weight: parent.font.weight
                color: Look.faint
            }
        }

        Column {
            id: column
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 13
            spacing: 3

            Item {
                width: parent.width
                height: 22
                Words {
                    id: titleField
                    objectName: "eventCardTitleField"
                    anchors.left: parent.left
                    anchors.right: calDot.left
                    anchors.rightMargin: 10
                    height: 22
                    hint: qsTr("New Event")
                    font.pixelSize: 15
                    font.weight: 600
                }
                // The calendar's color.
                Rectangle {
                    id: calDot
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 12
                    radius: 3.5
                    color: card.at?.calendar.color ?? "transparent"
                }
            }
            Words {
                id: placeField
                hint: qsTr("Add Location")
                font.pixelSize: 12
                color: Look.second
            }
            // Live recent locations autocomplete from Prefs.recentLocations (0 px when unfocused or no matches).
            Rectangle {
                readonly property var hits: {
                    if (!placeField.activeFocus) return [];
                    const q = placeField.text.trim().toLowerCase();
                    const all = Prefs.recentLocations || [];
                    return all.filter(loc => {
                        const s = String(loc || "").trim();
                        if (s === "" || s.toLowerCase() === q) return false;
                        return q === "" || s.toLowerCase().includes(q);
                    }).slice(0, 4);
                }
                visible: hits.length > 0
                width: parent.width
                height: visible ? (locSugCol.implicitHeight + 6) : 0
                radius: 6
                color: Look.dark ? "#2c2b2a" : "#f7f7f7"
                border.width: 0.5
                border.color: Look.rim
                Column {
                    id: locSugCol
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 3 }
                    Repeater {
                        model: parent.parent.hits
                        Rectangle {
                            required property var modelData
                            width: parent.width; height: 22; radius: 4
                            color: locSugMa.containsMouse ? Theme.accent.bg : "transparent"
                            Label {
                                anchors.left: parent.left
                                anchors.leftMargin: 8
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: String(parent.modelData)
                                font.pixelSize: 11
                                color: locSugMa.containsMouse ? "#ffffff" : Look.text
                            }
                            MouseArea {
                                id: locSugMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    placeField.text = String(parent.modelData);
                                    card.commit();
                                    box.forceActiveFocus();
                                }
                            }
                        }
                    }
                }
            }
            Rule {}
            Item {
                width: parent.width
                height: 22
                Name { text: qsTr("all-day"); anchors.verticalCenter: parent.verticalCenter }
                PrefCheck {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.verticalCenter: parent.verticalCenter
                    box: 14
                    size: 12
                    text: ""
                    checked: card.allDay
                    // (An alert counts from another moment then: one
                    // that had an alert gets the other kind's usual one.)
                    onToggled: card.change((each) => {
                        Logic.setAllDay(each, !each.allDay, Logic.nextHour(Date.now()));
                        if (each.alert !== null)
                            Logic.setAlert(each, Prefs.alertFor(each.allDay) ?? (each.allDay ? 540 : -15));
                    })
                }
            }
            Item {
                width: parent.width
                height: 22
                Name { text: qsTr("starts"); anchors.verticalCenter: parent.verticalCenter }
                StepField {
                    id: startDay
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "date"
                    value: card.span?.start.date ?? ""
                    onEdited: (value) => {
                        const by = Logic.daysBetween(card.span.start.date, value);
                        if (by !== 0)
                            card.change((each) => Logic.shift(each, by, 0));
                    }
                }
                StepField {
                    visible: !card.allDay
                    anchors.left: startDay.right
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "time"
                    value: card.span?.start.time || "00:00"
                    onEdited: (value) => {
                        const by = Logic.minutes(value) - Logic.minutes(card.span.start.time);
                        if (by !== 0)
                            card.change((each) => Logic.shift(each, 0, by));
                    }
                }
            }
            Item {
                width: parent.width
                height: 22
                Name { text: qsTr("ends"); anchors.verticalCenter: parent.verticalCenter }
                StepField {
                    id: endDay
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "date"
                    value: card.span?.end.date ?? ""
                    onEdited: (value) => {
                        if (value !== card.span.end.date)
                            card.change((each) => Logic.place(each, each.start, { date: value, time: each.end.time }, each.allDay));
                    }
                }
                StepField {
                    visible: !card.allDay
                    anchors.left: endDay.right
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "time"
                    value: card.span?.end.time || "00:00"
                    onEdited: (value) => {
                        if (value !== card.span.end.time)
                            card.change((each) => Logic.place(each, each.start, { date: each.end.date, time: value }, false));
                    }
                }
            }
            Item {
                visible: !card.allDay && (Prefs.timeZoneSupport || card.eventZone !== "")
                width: parent.width
                height: 24
                Name { text: qsTr("time zone"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: card.mapChoices(Logic.zoneChoices(card.eventZone), t => t === "Floating (Local)" ? qsTr("Floating (Local)") : t).concat([{}, { text: qsTr("Other…"), value: "__other__" }])
                    current: card.eventZone
                    onChosen: (value) => {
                        if (value === "__other__") {
                            card.window.pickTimeZone();
                        } else if (value !== card.eventZone) {
                            card.change((each) => Logic.setZone(each, value));
                        }
                    }
                }
            }
            Item {
                width: parent.width
                height: 24
                Name { text: qsTr("repeat"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: card.mapChoices(Logic.repeats, card.localizeRepeatText).concat(card.repeat === "custom" ? [{}, { text: qsTr("Custom"), value: "custom" }] : [])
                    current: card.repeat
                    onChosen: (value) => {
                        if (value !== "custom" && value !== card.repeat)
                            card.change((each) => Logic.setRepeat(each, Logic.repeatRule(value, each.repeat?.until ?? "")), "future");
                    }
                }
            }
            Item {
                visible: card.rule !== null
                width: parent.width
                height: 24
                Name { text: qsTr("end repeat"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    id: untilKind
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.verticalCenter: parent.verticalCenter
                    width: 86
                    small: true
                    items: [{ text: qsTr("Never"), value: "never" }, { text: qsTr("On Date"), value: "date" }]
                    current: (card.rule?.until ?? "") !== "" ? "date" : "never"
                    onChosen: (value) => {
                        const until = value === "never" ? "" : Logic.addDays(card.span.start.date, 30);
                        if ((value === "never") !== ((card.rule?.until ?? "") === ""))
                            card.change((each) => Logic.setRepeat(each, Object.assign({}, each.repeat, { until: until, count: 0 })), "future");
                    }
                }
                StepField {
                    visible: (card.rule?.until ?? "") !== ""
                    anchors.left: untilKind.right
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "date"
                    value: card.rule?.until ?? ""
                    onEdited: (value) => {
                        if (value !== card.rule.until && value >= card.span.start.date)
                            card.change((each) => Logic.setRepeat(each, Object.assign({}, each.repeat, { until: value, count: 0 })), "future");
                    }
                }
            }
            Item {
                width: parent.width
                height: 24
                Name { text: qsTr("alert"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.rightMargin: card.alert !== null ? 22 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: card.mapChoices(Logic.alertChoices(card.allDay, card.alert), card.localizeAlertText).concat([{}, { text: qsTr("Custom…"), value: "custom" }])
                    current: card.alert ?? "none"
                    onChosen: (value) => {
                        if (value === "custom") {
                            card.openCustomAlert(0, card.alert);
                            return;
                        }
                        const to = value === "none" ? null : value;
                        if (to !== card.alert)
                            card.change((each) => Logic.setAlertAt(each, 0, to));
                    }
                }
                Rectangle {
                    visible: card.alert !== null
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18
                    height: 18
                    radius: 4.5
                    color: addAlertMa.containsMouse ? (Look.dark ? "#4a4948" : "#e5e5e5") : "transparent"
                    Label {
                        anchors.centerIn: parent
                        text: "+"
                        font.pixelSize: 13
                        font.weight: 600
                        color: Look.second
                    }
                    MouseArea {
                        id: addAlertMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.change((each) => Logic.addAlert(each))
                    }
                }
            }
            Repeater {
                model: card.allAlerts.length > 1 ? card.allAlerts.slice(1) : []
                Item {
                    required property var modelData
                    required property int index
                    readonly property int alertIndex: index + 1
                    width: column.width
                    height: 24
                    Name { text: qsTr("alert %1").arg(parent.alertIndex + 1); anchors.verticalCenter: parent.verticalCenter }
                    PrefPopup {
                        anchors.left: parent.left
                        anchors.leftMargin: 78
                        anchors.right: parent.right
                        anchors.rightMargin: 22
                        anchors.verticalCenter: parent.verticalCenter
                        small: true
                        items: card.mapChoices(Logic.alertChoices(card.allDay, parent.modelData), card.localizeAlertText).concat([{}, { text: qsTr("Custom…"), value: "custom" }])
                        current: parent.modelData
                        onChosen: (value) => {
                            if (value === "custom") {
                                card.openCustomAlert(parent.alertIndex, parent.modelData);
                                return;
                            }
                            const to = value === "none" ? null : value;
                            card.change((each) => Logic.setAlertAt(each, parent.alertIndex, to));
                        }
                    }
                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 18
                        radius: 4.5
                        color: rmAlertMa.containsMouse ? (Look.dark ? "#4a4948" : "#e5e5e5") : "transparent"
                        Label {
                            anchors.centerIn: parent
                            text: "−"
                            font.pixelSize: 13
                            font.weight: 600
                            color: Look.second
                        }
                        MouseArea {
                            id: rmAlertMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: card.change((each) => Logic.removeAlertAt(each, parent.parent.alertIndex))
                        }
                    }
                }
            }
            // Inline Custom Alert editor
            Rectangle {
                visible: card.customAlertIndex >= 0
                width: parent.width
                height: 60
                radius: 8
                color: Look.dark ? "#2f2e2d" : "#f3f3f3"
                border.width: 0.5
                border.color: Look.divider
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    y: 7
                    spacing: 5
                    Rectangle {
                        width: 44
                        height: 20
                        radius: 5
                        color: Look.dark ? "#1b1a19" : "#ffffff"
                        border.width: 0.5
                        border.color: Look.divider
                        TextInput {
                            anchors.fill: parent
                            anchors.leftMargin: 5
                            anchors.rightMargin: 5
                            verticalAlignment: TextInput.AlignVCenter
                            horizontalAlignment: TextInput.AlignRight
                            text: String(card.customCount)
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            color: Look.text
                            selectionColor: Theme.textHighlight
                            selectedTextColor: Look.text
                            selectByMouse: true
                            validator: IntValidator { bottom: 1; top: 999 }
                            onTextEdited: {
                                const n = parseInt(text, 10);
                                if (!isNaN(n) && n > 0) card.customCount = n;
                            }
                        }
                    }
                    PrefPopup {
                        width: 82
                        small: true
                        items: [{ text: qsTr("minutes"), value: "minutes" }, { text: qsTr("hours"), value: "hours" }, { text: qsTr("days"), value: "days" }]
                        current: card.customUnit
                        onChosen: (v) => card.customUnit = v
                    }
                    PrefPopup {
                        width: 72
                        small: true
                        items: [{ text: qsTr("before"), value: "before" }, { text: qsTr("after"), value: "after" }]
                        current: card.customRel
                        onChosen: (v) => card.customRel = v
                    }
                }
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    y: 33
                    spacing: 6
                    PushButton { text: qsTr("Cancel"); width: 54; height: 20; onClicked: card.customAlertIndex = -1 }
                    PushButton { text: qsTr("OK"); width: 46; height: 20; primary: true; onClicked: card.applyCustomAlert() }
                }
            }
            Item {
                visible: !card.allDay
                width: parent.width
                height: 24
                Name { text: qsTr("travel time"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: card.mapChoices(Logic.travelTimes, card.localizeTravelText)
                    current: card.travelMinutes
                    onChosen: (value) => card.change((each) => each.travelMinutes = Number(value) || 0)
                }
            }
            Item {
                width: parent.width
                height: 24
                Name { text: qsTr("calendar"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: card.window.order.map(each => ({ text: each.name, value: each.id }))
                    current: card.at?.calendar.id ?? ""
                    onChosen: (value) => {
                        card.commit();
                        card.window.setCalendar(card.key, value);
                    }
                }
            }
            Item {
                width: parent.width
                height: 24
                Name { text: qsTr("show as"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: card.mapChoices(Logic.availabilities, card.localizeAvailabilityText)
                    current: card.availability
                    onChosen: (value) => card.change((each) => Logic.setAvailability(each, value))
                }
            }
            Rule {}
            // Invitees (ATTENDEE)
            Column {
                width: parent.width
                spacing: 3
                Repeater {
                    model: card.attendees
                    delegate: Item {
                        required property int index
                        required property var modelData
                        visible: Prefs.showInviteeDeclines || modelData.status !== "DECLINED"
                        width: parent.width
                        height: visible ? 20 : 0
                        Rectangle {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            width: 6; height: 6; radius: 3
                            color: modelData.status === "ACCEPTED" ? "#34c759"
                                 : modelData.status === "DECLINED" ? "#ff3b30"
                                 : modelData.status === "TENTATIVE" ? "#ff9500"
                                 : Look.faint
                        }
                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 11
                            anchors.right: parent.right
                            anchors.rightMargin: 19
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            color: Look.text
                            textFormat: Text.PlainText
                            text: Logic.attendeeLabel(modelData)
                        }
                        Label {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: "×"
                            font.pixelSize: 13
                            color: rmAttMa.containsMouse ? Look.text : Look.faint
                            MouseArea {
                                id: rmAttMa
                                anchors.fill: parent
                                anchors.margins: -3
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: card.change((each) => Logic.removeAttendee(each, index))
                            }
                        }
                    }
                }
                TextInput {
                    id: inviteeField
                    width: parent.width
                    height: 20
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: Look.text
                    selectionColor: Look.selection
                    selectedTextColor: Look.text
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Add Invitees")
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                        const raw = text.trim();
                        if (raw !== "") {
                            text = "";
                            Prefs.noteAttendee(raw);
                            card.change((each) => Logic.addAttendee(each, raw));
                        } else {
                            focus = false;
                            box.forceActiveFocus();
                        }
                    }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } Keys.onReturnPressed(event); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; cardEditMenu.field = inviteeField; cardEditMenu.open(); }
                    }
                    Label {
                        visible: inviteeField.text === ""
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Add Invitees")
                        font.pixelSize: 12
                        color: Look.faint
                    }
                }
                // Live recent invitees autocomplete from Prefs.recentAttendees (0 px when unfocused or no matches).
                Rectangle {
                    readonly property var hits: {
                        if (!inviteeField.activeFocus) return [];
                        const q = inviteeField.text.trim().toLowerCase();
                        const existing = (card.at?.event.attendees || []).map(a => String(a.email || a.name || "").toLowerCase());
                        const all = Prefs.recentAttendees || [];
                        return all.filter(att => {
                            const s = String(att || "").trim();
                            if (s === "" || existing.includes(s.toLowerCase())) return false;
                            return q === "" || s.toLowerCase().includes(q);
                        }).slice(0, 4);
                    }
                    visible: hits.length > 0
                    width: parent.width
                    height: visible ? (attSugCol.implicitHeight + 6) : 0
                    radius: 6
                    color: Look.dark ? "#2c2b2a" : "#f7f7f7"
                    border.width: 0.5
                    border.color: Look.rim
                    Column {
                        id: attSugCol
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 3 }
                        Repeater {
                            model: parent.parent.hits
                            Rectangle {
                                required property var modelData
                                width: parent.width; height: 22; radius: 4
                                color: attSugMa.containsMouse ? Theme.accent.bg : "transparent"
                                Label {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 8
                                    anchors.right: parent.right
                                    anchors.rightMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    elide: Text.ElideRight
                                    text: String(parent.modelData)
                                    font.pixelSize: 11
                                    color: attSugMa.containsMouse ? "#ffffff" : Look.text
                                }
                                MouseArea {
                                    id: attSugMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const chosen = String(parent.modelData);
                                        inviteeField.text = "";
                                        Prefs.noteAttendee(chosen);
                                        card.change((each) => Logic.addAttendee(each, chosen));
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Rule {}
            // Event URL with quick-open button
            Item {
                width: parent.width
                height: 20
                Words {
                    id: urlField
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.rightMargin: urlField.text.trim() !== "" ? 22 : 0
                    hint: qsTr("Add URL")
                    font.pixelSize: 12
                    color: urlField.text.trim() !== "" ? Theme.accent.bg : Look.second
                }
                Label {
                    visible: urlField.text.trim() !== ""
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "↗"
                    font.pixelSize: 12
                    color: openUrlMa.containsMouse ? Look.text : Theme.accent.bg
                    MouseArea {
                        id: openUrlMa
                        anchors.fill: parent
                        anchors.margins: -3
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            card.commit();
                            App.openUrl(urlField.text);
                        }
                    }
                }
            }
            Rule {}
            TextEdit {
                id: notesField
                width: parent.width
                wrapMode: TextEdit.Wrap
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: Look.second
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Notes")
                onActiveFocusChanged: if (!activeFocus && card.window.active) card.commit()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; cardEditMenu.field = notesField; cardEditMenu.open(); }
                }
                Label {
                    visible: notesField.text === ""
                    anchors.left: parent.left
                    text: qsTr("Add Notes")
                    font.pixelSize: 12
                    color: Look.faint
                }
            }
        }
    }

    Platform.Menu {
        id: cardEditMenu
        property var field: null
        onAboutToShow: card.window.menusOpen++
        onAboutToHide: card.window.menusOpen = Math.max(0, card.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); enabled: cardEditMenu.field !== null && cardEditMenu.field.selectedText.length > 0; onTriggered: if (cardEditMenu.field) cardEditMenu.field.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: cardEditMenu.field !== null && cardEditMenu.field.selectedText.length > 0; onTriggered: if (cardEditMenu.field) cardEditMenu.field.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: cardEditMenu.field !== null && cardEditMenu.field.canPaste; onTriggered: if (cardEditMenu.field) cardEditMenu.field.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: cardEditMenu.field !== null && cardEditMenu.field.text.length > 0; onTriggered: if (cardEditMenu.field) cardEditMenu.field.selectAll() }
        Platform.MenuSeparator { visible: cardEditMenu.field === urlField && urlField.text.trim() !== "" }
        Platform.MenuItem {
            text: qsTr("Open URL")
            visible: cardEditMenu.field === urlField && urlField.text.trim() !== ""
            onTriggered: { card.commit(); App.openUrl(urlField.text); }
        }
    }

    FocusTrap {
        active: card.visible
        target: card
    }
}
