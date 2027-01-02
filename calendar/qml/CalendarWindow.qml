import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// Calendar's window, laid out as macOS 27's (Look.qml): under a bar 52
// tall a title and the days by day, week, month or year; the calendar
// list slides in at the left. Frameless: it draws its own corners and
// lights (KWin draws the shadow; App.decorate asks for it) and is moved
// by its bar and resized by its edges. Store keeps the files, one for
// each calendar; what a file says, when an event comes round and where a
// view puts it is calendar.mjs's. Every change is written as it is made,
// and can be undone: what the changed calendars' files said before is
// kept. Reminders with a day show among the events (their lists are
// Reminders' files, read through App; a tick here is written there).
Window {
    id: win

    // The calendars as calendar.mjs reads them; what each one's file said
    // when last read or written (by its name); a number that goes up with
    // every change (the calendars are changed in place).
    property var calendars: []
    property var known: ({})
    property int revision: 0
    // What is shown: by "day", "week", "month" or "year", around a day.
    property string view: "month"
    property string day: Logic.dayOf(Date.now())
    // Now, for today and the line across it: looked at again each while.
    property double now: Date.now()
    readonly property string today: Logic.dayOf(now)
    // The chosen event (one time it comes round: a key of calendar.mjs's),
    // the one whose card is open, and whether the card opened on an event
    // just made (its title is to be typed).
    property string chosen: ""
    property string card: ""
    property bool stale: false
    onCardChanged: if (card === "" && stale) sync()
    // The day last clicked on, where nothing is ("": none).
    property string picked: ""
    // What was cut or copied: { calendar (its file's name), event }.
    property var clip: null
    property bool cardNamed: false
    property var cardRect: null
    property string query: ""
    readonly property bool searching: query.trim() !== ""
    property bool sidebarShown: false
    // The calendar chosen in the list, and the one whose name is being
    // changed there.
    property string listChosen: ""
    property string renaming: ""
    // What can be undone and done again: for each, what the calendars it
    // changed said before ({ before: { name: text or null } }).
    property var undone: []
    property var redone: []
    readonly property string undoLabel: undone.length > 0 ? String(undone[undone.length - 1].label ?? "") : ""
    readonly property string redoLabel: redone.length > 0 ? String(redone[redone.length - 1].label ?? "") : ""

    readonly property int firstWeekday: Prefs.weekStart < 0 || Prefs.weekStart > 6 ? App.firstWeekday : Prefs.weekStart
    readonly property var hidden: Prefs.hiddenList
    readonly property var order: { revision; return Logic.sorted(calendars); }
    // (The Settings window's pop-up lists them.)
    onOrderChanged: Prefs.calendarNames = order.map(each => ({ text: each.name, value: each.id }))
    readonly property var weeks: Logic.monthWeeks(day, firstWeekday)
    readonly property var week: Logic.weekDays(day, firstWeekday, Prefs.daysPerWeek)
    // The days in view (by year, no event is shown).
    readonly property var span: view === "month" ? [weeks[0][0], weeks[5][6]] : view === "week" ? [week[0], week[week.length - 1]] : view === "day" ? [day, day] : null
    readonly property var events: {
        revision;
        if (!ready || span === null)
            return [];
        const own = Logic.shown(calendars, span[0], span[1], hidden);
        const withRem = remindersShown ? Logic.withReminders(own, reminderLists, span[0], span[1], Prefs.doneReminders) : own;
        const withHol = holidaysShown ? Logic.withHolidays(withRem, span[0], span[1]) : withRem;
        const bdayAlert = (!Prefs.birthdaysIgnoreAlerts && Prefs.birthdayAlert !== "") ? Number(Prefs.birthdayAlert) : null;
        return birthdaysShown ? Logic.withBirthdays(withHol, birthdays, span[0], span[1], bdayAlert) : withHol;
    }
    readonly property var chosenEvent: chosen === "" ? null : events.find(each => each.key === chosen) ?? null
    // Reminders' lists & contact birthdays parsed from local vCards.
    property var reminderLists: []
    property var birthdays: []
    readonly property bool remindersShown: reminderLists.length > 0 && !hidden.includes(Logic.remindersId)
    readonly property bool holidaysShown: Prefs.showHolidays && !hidden.includes(Logic.holidaysId)
    readonly property bool birthdaysShown: Prefs.showBirthdays && !hidden.includes(Logic.birthdaysId)
    // What is chosen is a reminder; a holiday/birthday; an event; an event that repeats.
    readonly property bool chosenReminder: Logic.isReminder(chosen)
    readonly property bool chosenHoliday: Logic.isHoliday(chosen) || Logic.isBirthday(chosen)
    readonly property bool oneEvent: chosen !== "" && !chosenReminder && !chosenHoliday
    readonly property bool chosenRepeats: oneEvent && (chosenEvent?.repeats ?? false)
    // By year: the day whose list is open ("": none), and where the day
    // stands in the window.
    property string listed: ""
    property var listedRect: null
    readonly property var heading: Logic.title(view, day)
    readonly property var results: { revision; return searching ? Logic.found(calendars, query, now, hidden) : []; }

    // A window keeps its active look while one of its menus is open, as on
    // a Mac; --active draws it active for grabs.
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml).
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int corner: maximized ? 0 : Look.windowRadius
    // How far the calendar list is out (it slides), and where the rest
    // starts.
    property real sidebarOut: sidebarShown ? 1 : 0
    Behavior on sidebarOut { enabled: win.ready && !Theme.reduceMotion; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
    readonly property real paneX: Math.round(Look.sidebarWidth * sidebarOut)
    property double lastLoadedAt: 0
    onActiveChanged: {
        if (active) {
            menusOpen = 0;
            now = Date.now();
            if (now - lastLoadedAt >= 500) {
                sync();
                loadReminders();
                loadBirthdays();
            }
        }
    }

    function loadBirthdays() {
        birthdays = Logic.parseVcardBirthdays(Array.from(App.contactVcards()));
    }

    function calendarOf(id) {
        return calendars.find(each => each.id === id) ?? null;
    }
    function find(key) {
        return key === "" ? null : Logic.locate(calendars, key);
    }

    // ---- the files ----

    // Reads everything kept. With nothing there, the first two are made.
    function load() {
        const made = [], said = {};
        for (const file of Array.from(Store.read())) {
            made.push(Logic.parseCalendar(file.text, file.id, file.stamp));
            said[file.id] = file.text;
        }
        if (made.length === 0) {
            const first = [Logic.freshCalendar("home", "Home", Logic.blue, 0), Logic.freshCalendar("work", "Work", "#CC73E1", 1)];
            for (const each of first) {
                const text = Logic.writeCalendar(each);
                if (Store.write(each.id, text)) {
                    made.push(each);
                    said[each.id] = text;
                }
            }
        }
        calendars = made;
        known = said;
        ++revision;
        settle();
    }
    // The files changed (another program's doing, or this one's own):
    // read again only if one says something else than is known. Defer
    // while an event inspector card is open so active edits aren't wiped.
    function sync() {
        if (card !== "") {
            stale = true;
            return;
        }
        stale = false;
        const read = Array.from(Store.read());
        let same = read.length === Object.keys(known).length;
        for (const file of read) {
            if (known[file.id] !== file.text)
                same = false;
        }
        if (same)
            return;
        // (What was undone is of files that are no longer those.)
        undone = [];
        redone = [];
        load();
    }
    property string saveErrorText: ""
    function reportSaveError(msg) {
        saveErrorText = String(msg || qsTr("Couldn’t save calendar changes."));
        calSaveErrorTimer.restart();
    }
    Timer {
        id: calSaveErrorTimer
        interval: 8000
        onTriggered: win.saveErrorText = ""
    }
    function save(calendar, beforeMap) {
        const text = Logic.writeCalendar(calendar);
        const base = known[calendar.id] === undefined ? null : known[calendar.id];
        if (base === text)
            return true;
        let toWrite = text;
        let mergedFrom = null;
        const diskEntry = Array.from(Store.read()).find(each => each.id === calendar.id);
        const diskText = diskEntry ? diskEntry.text : null;
        if (diskText !== base) {
            if (base === null) {
                reportSaveError(qsTr("Couldn’t save calendar “%1”: another calendar with that name already exists.").arg(calendar.name || calendar.id));
                return false;
            }
            const res = Logic.calendarApplyDiff(diskText, calendar.id, text, base, Date.now());
            if (res.status !== "ok" || typeof res.text !== "string") {
                reportSaveError(qsTr("Couldn’t save calendar “%1”: it was changed elsewhere.").arg(calendar.name || calendar.id));
                return false;
            }
            toWrite = res.text;
            mergedFrom = diskText;
        }
        if (!Store.write(calendar.id, toWrite)) {
            console.warn("Calendar: couldn’t write the calendar", calendar.id);
            reportSaveError(qsTr("Couldn’t save calendar “%1”. Check disk space and permissions.").arg(calendar.name || calendar.id));
            return false;
        }
        known[calendar.id] = toWrite;
        if (mergedFrom !== null) {
            if (beforeMap && calendar.id in beforeMap)
                beforeMap[calendar.id] = mergedFrom;
            const parsed = Logic.parseCalendar(toWrite, calendar.id, Date.now());
            calendars = calendars.map(each => each.id === calendar.id ? parsed : each);
        }
        return true;
    }
    function refresh() {
        calendars = calendars.slice();
        ++revision;
        settle();
    }
    // What is chosen is always something there is.
    function settle() {
        if (chosen !== "" && find(chosen) === null)
            chosen = "";
        if (card !== "" && find(card) === null)
            card = "";
        if (listChosen !== "" && calendarOf(listChosen) === null)
            listChosen = "";
        Qt.callLater(place);
    }

    // ---- reminders among the events ----

    function loadReminders() {
        reminderLists = Logic.readReminders(Array.from(App.reminderFiles()));
        if (chosenReminder) {
            const at = Logic.reminderAt(chosen);
            if (at === null || !reminderLists.some(l => l.id === at.list && l.reminders.some(r => r.uid === at.uid)))
                chosen = "";
        }
    }
    // A reminder ticked (or its tick taken away): written to its list's
    // file, as Reminders would.
    function tickReminder(key) {
        const at = Logic.reminderAt(key);
        const file = at === null ? undefined : Array.from(App.reminderFiles()).find(each => each.id === at.list);
        if (file === undefined)
            return;
        const text = Logic.reminderTicked(file.text, at.list, at.uid, Date.now());
        if (text !== "" && !App.writeReminders(at.list, text)) {
            console.warn("Calendar: couldn’t write the reminders’ list", at.list);
            reportSaveError(qsTr("Couldn’t update reminder. Check disk space and permissions."));
        }
        loadReminders();
    }
    function toggleReminder() {
        if (chosenReminder)
            tickReminder(chosen);
    }
    function newReminder(onDay, time) {
        const inView = span !== null && today >= span[0] && today <= span[1];
        const at = typeof onDay === "string" && onDay !== "" ? onDay : (picked !== "" ? picked : (inView || view === "year" ? today : day));
        reminderSheet.openNew(at, typeof time === "string" ? time : "");
    }
    function moveReminder(key, days, minutes) {
        const at = Logic.reminderAt(key);
        const file = at === null ? undefined : Array.from(App.reminderFiles()).find(each => each.id === at.list);
        if (file === undefined)
            return;
        const now = Date.now();
        const prevText = file.text;
        const beforeSnap = Logic.reminderSnapshot(prevText, at.list, at.uid, now);
        const text = Logic.reminderMoved(prevText, at.list, at.uid, days, minutes, now);
        if (text === "")
            return;
        if (!App.writeReminders(at.list, text)) {
            console.warn("Calendar: couldn’t move reminder in", at.list);
            reportSaveError(qsTr("Couldn’t move reminder. Check disk space and permissions."));
            loadReminders();
            return;
        }
        const afterSnap = Logic.reminderSnapshot(text, at.list, at.uid, now);
        undone = undone.concat([{ kind: "reminder", listId: at.list, uid: at.uid, beforeSnap: beforeSnap, afterSnap: afterSnap, selectKey: key }]).slice(-60);
        redone = [];
        loadReminders();
    }
    function deleteReminder(key) {
        const at = Logic.reminderAt(key);
        const file = at === null ? undefined : Array.from(App.reminderFiles()).find(each => each.id === at.list);
        if (file === undefined)
            return;
        const now = Date.now();
        const prevText = file.text;
        const beforeSnap = Logic.reminderSnapshot(prevText, at.list, at.uid, now);
        const text = Logic.reminderDeleted(prevText, at.list, at.uid, now);
        if (text === "")
            return;
        if (!App.writeReminders(at.list, text)) {
            console.warn("Calendar: couldn’t delete reminder in", at.list);
            reportSaveError(qsTr("Couldn’t delete reminder. Check disk space and permissions."));
            loadReminders();
            return;
        }
        undone = undone.concat([{ kind: "reminder", listId: at.list, uid: at.uid, beforeSnap: beforeSnap, afterSnap: null, selectKey: key }]).slice(-60);
        redone = [];
        chosen = "";
        loadReminders();
        takeKeys();
    }
    function saveReminder(editKey, title, dateStr, timeStr, notes) {
        const cleanDate = /^\d{4}-\d{2}-\d{2}$/.test(dateStr.trim()) ? dateStr.trim() : today;
        const cleanTime = /^\d{2}:\d{2}$/.test(timeStr.trim()) ? timeStr.trim() : "";
        const files = Array.from(App.reminderFiles());
        const now = Date.now();
        if (editKey !== "") {
            const at = Logic.reminderAt(editKey);
            const file = at === null ? undefined : files.find(each => each.id === at.list);
            if (file === undefined)
                return;
            const prevText = file.text;
            const beforeSnap = Logic.reminderSnapshot(prevText, at.list, at.uid, now);
            const text = Logic.reminderUpdated(prevText, at.list, at.uid, {
                title: title, date: cleanDate, time: cleanTime, notes: notes,
            }, now);
            if (text !== "") {
                if (!App.writeReminders(at.list, text)) {
                    console.warn("Calendar: couldn’t update reminder in", at.list);
                    reportSaveError(qsTr("Couldn’t update reminder. Check disk space and permissions."));
                    loadReminders();
                    return;
                }
                const afterSnap = Logic.reminderSnapshot(text, at.list, at.uid, now);
                undone = undone.concat([{ kind: "reminder", listId: at.list, uid: at.uid, beforeSnap: beforeSnap, afterSnap: afterSnap, selectKey: editKey }]).slice(-60);
                redone = [];
            }
            loadReminders();
            chosen = editKey;
        } else {
            const target = files[0];
            const id = target ? target.id : "reminders";
            const prevText = target ? target.text : "";
            const created = Logic.reminderCreated(prevText, id, title, cleanDate, cleanTime, now);
            if (created.text !== "") {
                if (!App.writeReminders(id, created.text)) {
                    console.warn("Calendar: couldn’t create reminder in", id);
                    reportSaveError(qsTr("Couldn’t create reminder. Check disk space and permissions."));
                    loadReminders();
                    return;
                }
                const afterSnap = Logic.reminderSnapshot(created.text, id, created.uid, now);
                undone = undone.concat([{ kind: "reminder", listId: id, uid: created.uid, beforeSnap: null, afterSnap: afterSnap, selectKey: created.key }]).slice(-60);
                redone = [];
            }
            loadReminders();
            chosen = created.key;
        }
        takeKeys();
    }
    // What a day holds, in the calendars shown (for its list, by year).
    function dayItems(onDay) {
        const own = Logic.shown(calendars, onDay, onDay, hidden);
        const withRem = remindersShown ? Logic.withReminders(own, reminderLists, onDay, onDay, Prefs.doneReminders) : own;
        return holidaysShown ? Logic.withHolidays(withRem, onDay, onDay) : withRem;
    }
    // By year, a click on a day: its list, beside it (`rect` in `item`).
    function listDay(onDay, item, rect) {
        choose("");
        listedRect = item.mapToItem(frame, rect.x, rect.y, rect.width, rect.height);
        listed = onDay;
        takeKeys();
    }

    // One of the listed day's, shown in its day and chosen.
    function showListed(key) {
        const onDay = listed;
        if (onDay === "")
            return;
        goTo(onDay, "day");
        choose(key);
    }

    // ---- changes, each undone as one ----

    // Write calendars that gain events (or are newly created) BEFORE calendars
    // that lose events (or are removed) so a crash between two Store.write calls
    // never drops an event during a cross-calendar move or undo.
    function crashSafeWriteOrder(ids, beforeTexts, afterCountFn) {
        const countEvents = (ics) => {
            if (typeof ics !== "string" || ics === "") return 0;
            const m = ics.match(/BEGIN:VEVENT/g);
            return m ? m.length : 0;
        };
        return ids.slice().sort((a, b) => {
            const afterA = afterCountFn(a);
            const afterB = afterCountFn(b);
            const isRemA = afterA < 0 ? 1 : 0;
            const isRemB = afterB < 0 ? 1 : 0;
            if (isRemA !== isRemB) return isRemA - isRemB;
            const deltaA = afterA - countEvents(beforeTexts[a]);
            const deltaB = afterB - countEvents(beforeTexts[b]);
            return deltaB - deltaA;
        });
    }

    // `deed` changes the calendars named (in place, or `calendars`
    // itself); they are written, and what they said before is kept for
    // Undo.
    function change(ids, deed, label) {
        const before = {};
        for (const id of ids)
            before[id] = known[id] === undefined ? null : known[id];
        deed();
        const ordered = crashSafeWriteOrder(ids, before, (id) => {
            const cal = calendarOf(id);
            return cal === null ? -1 : (cal.events ? cal.events.length : 0);
        });
        let ok = true;
        const written = [];
        for (const id of ordered) {
            const calendar = calendarOf(id);
            if (calendar !== null) {
                if (!save(calendar, before)) {
                    ok = false;
                    break;
                }
                written.push(id);
            } else {
                const diskEntry = Array.from(Store.read()).find(each => each.id === id);
                const diskText = diskEntry ? diskEntry.text : null;
                if (diskText !== null && diskText !== before[id]) {
                    reportSaveError(qsTr("Couldn’t remove calendar “%1”: it was changed elsewhere.").arg(id));
                    known[id] = diskText;
                    before[id] = diskText;
                    ok = false;
                    break;
                }
                if (!Store.remove(id)) {
                    console.warn("Calendar: couldn’t remove the calendar", id);
                    reportSaveError(qsTr("Couldn’t remove calendar “%1”. Check permissions.").arg(id));
                    ok = false;
                    break;
                }
                delete known[id];
                written.push(id);
            }
        }
        if (!ok) {
            let next = calendars.slice();
            for (const id of ids) {
                const prev = before[id];
                next = next.filter(each => each.id !== id);
                if (prev === null) {
                    if (written.includes(id) && known[id] !== undefined) {
                        Store.remove(id);
                        delete known[id];
                    }
                } else {
                    if (written.includes(id) && known[id] !== prev && Store.write(id, prev))
                        known[id] = prev;
                    next.push(Logic.parseCalendar(prev, id, Date.now()));
                }
            }
            calendars = next;
            refresh();
            return false;
        }
        refresh();
        const after = {};
        for (const id of ids)
            after[id] = known[id] === undefined ? null : known[id];
        undone = undone.concat([{ before: before, after: after, label: label || "" }]).slice(-60);
        redone = [];
        return true;
    }
    // The calendars put back as they were said; what they said until now
    // is given back, to undo that in turn. If ANY write or remove fails in a
    // multi-calendar restore (e.g. moving an event A->B then undoing when B is
    // read-only), roll back every calendar in `ids` to `inverse` on disk and in
    // memory so the event never ends up in both calendars or in neither.
    function restore(entry) {
        if (entry && entry.kind === "reminder") {
            const curFile = Array.from(App.reminderFiles()).find(each => each.id === entry.listId);
            const curText = curFile ? curFile.text : "";
            const applied = Logic.reminderApplySnapshot(curText, entry.listId, entry.uid, entry.afterSnap, entry.beforeSnap, Date.now());
            if (applied.status === "conflict") {
                reportSaveError(qsTr("Couldn’t undo: this reminder was changed elsewhere."));
                return { kind: "conflict" };
            }
            if (!App.writeReminders(entry.listId, applied.text)) {
                reportSaveError(qsTr("Couldn’t restore reminder. Check disk space and permissions."));
                return null;
            }
            loadReminders();
            if (entry.beforeSnap === null && chosen === entry.selectKey)
                chosen = "";
            else if (entry.beforeSnap !== null && entry.selectKey && Logic.reminderAt(entry.selectKey) !== null)
                chosen = entry.selectKey;
            ++revision;
            settle();
            return {
                kind: "reminder",
                listId: entry.listId,
                uid: entry.uid,
                beforeSnap: entry.afterSnap,
                afterSnap: entry.beforeSnap,
                selectKey: entry.selectKey,
            };
        }
        const ids = Object.keys(entry.before);
        const diskById = {};
        for (const file of Array.from(Store.read()))
            diskById[file.id] = file.text;
        const inverse = {};
        for (const id of ids)
            inverse[id] = Object.prototype.hasOwnProperty.call(diskById, id) ? diskById[id] : null;
        const targets = {};
        const now = Date.now();
        for (const id of ids) {
            if (entry.after !== undefined) {
                const diff = Logic.calendarApplyDiff(inverse[id], id, entry.before[id], entry.after[id], now);
                if (diff.status === "conflict") {
                    reportSaveError(qsTr("Couldn’t undo: this event or calendar was changed elsewhere."));
                    return { kind: "conflict" };
                }
                targets[id] = diff.text;
            } else {
                const memBase = known[id] === undefined ? null : known[id];
                if (inverse[id] !== memBase) {
                    reportSaveError(qsTr("Couldn’t undo: this event or calendar was changed elsewhere."));
                    return { kind: "conflict" };
                }
                targets[id] = entry.before[id];
            }
        }
        const ordered = crashSafeWriteOrder(ids, inverse, (id) => {
            const t = targets[id];
            if (t === null || t === undefined) return -1;
            const m = String(t).match(/BEGIN:VEVENT/g);
            return m ? m.length : 0;
        });
        let ok = true;
        const written = [];
        for (const id of ordered) {
            const text = targets[id];
            if (text === null) {
                if (!Store.remove(id)) {
                    reportSaveError(qsTr("Couldn’t remove calendar “%1” while undoing. Check permissions.").arg(id));
                    ok = false;
                    break;
                }
                delete known[id];
                written.push(id);
            } else {
                if (!Store.write(id, text)) {
                    reportSaveError(qsTr("Couldn’t restore calendar “%1”. Check disk space and permissions.").arg(id));
                    ok = false;
                    break;
                }
                known[id] = text;
                written.push(id);
            }
        }
        let next = calendars.slice();
        if (!ok) {
            for (const id of ids) {
                const prev = inverse[id];
                next = next.filter(each => each.id !== id);
                if (prev === null) {
                    if (written.includes(id) && known[id] !== undefined) {
                        Store.remove(id);
                        delete known[id];
                    }
                } else {
                    if (written.includes(id) && known[id] !== prev && Store.write(id, prev))
                        known[id] = prev;
                    next.push(Logic.parseCalendar(prev, id, now));
                }
            }
            calendars = next;
            ++revision;
            settle();
            return null;
        }
        for (const id of ids) {
            const text = targets[id];
            next = next.filter(each => each.id !== id);
            if (text !== null)
                next.push(Logic.parseCalendar(text, id, now));
        }
        calendars = next;
        ++revision;
        settle();
        return { before: inverse, after: targets, label: entry.label || "" };
    }
    function undo() {
        while (undone.length > 0) {
            const last = undone[undone.length - 1];
            const inv = restore(last);
            if (inv === null)
                return;
            undone = undone.slice(0, -1);
            if (inv.kind === "conflict")
                return;
            if (inv.kind === "drop")
                continue;
            redone = redone.concat([inv]);
            return;
        }
    }
    function redo() {
        while (redone.length > 0) {
            const last = redone[redone.length - 1];
            const inv = restore(last);
            if (inv === null)
                return;
            redone = redone.slice(0, -1);
            if (inv.kind === "conflict")
                return;
            if (inv.kind === "drop")
                continue;
            undone = undone.concat([inv]);
            return;
        }
    }

    // ---- what is shown ----

    function show(next) {
        if (next === view)
            return;
        card = "";
        listed = "";
        view = next;
        if (chosen !== "" && chosenEvent === null)
            chosen = "";
    }
    // (Nothing stays chosen out of sight: Delete would take it unseen.)
    function go(by) {
        card = "";
        chosen = "";
        listed = "";
        day = Logic.stepped(view, day, by, Prefs.scrollBy, today);
    }
    function goTo(to, next) {
        card = "";
        chosen = "";
        picked = "";
        listed = "";
        day = to;
        if (next !== undefined)
            view = next;
    }
    function goToday() {
        now = Date.now();
        goTo(today);
    }
    function goToDate() {
        dateSheet.ask(day);
    }
    // A found event: its day comes into view, and it is chosen.
    function reveal(found) {
        goTo(found.start.date, view === "year" ? "month" : undefined);
        chosen = found.key;
    }
    // The chosen event the next time it comes round, or the time before.
    function goOccurrence(by) {
        const at = find(chosen);
        const next = at === null ? "" : Logic.occurrenceBeside(at.calendar, at.event, at.day, by);
        if (next === "")
            return;
        goTo(Logic.spanOn(at.event, next).start.date, view === "year" ? "month" : undefined);
        chosen = Logic.keyOf(at.calendar, at.event, next);
    }

    // ---- events ----

    function choose(key) {
        if (card !== "" && card !== key)
            card = "";
        chosen = key;
        if (key !== "")
            picked = "";
    }
    // A click on a day where nothing is: no event is chosen, and the day
    // is where a paste goes.
    function pick(onDay) {
        choose("");
        picked = onDay;
        takeKeys();
    }
    // Where the event stands in the view, for its card to stand beside.
    function eventRect(key) {
        const item = view === "month" ? monthView : view === "year" ? null : weekViewLoader.item;
        const at = item === null || item === undefined ? null : item.rectOf(key);
        return at === null ? null : item.mapToItem(frame, at.x, at.y, at.width, at.height);
    }
    function place() {
        if (card !== "")
            cardRect = eventRect(card);
    }
    function openCard(key, named) {
        if (Logic.isReminder(key)) {
            chosen = key;
            reminderSheet.openEdit(key);
            return;
        }
        if (find(key) === null)
            return;
        chosen = key;
        cardNamed = !!named;
        cardRect = eventRect(key);
        card = key;
    }
    function closeCard() {
        card = "";
        takeKeys();
    }
    function showInfo() {
        if (chosen !== "")
            openCard(chosen, false);
        else if (listChosen !== "" && sidebarShown)
            calendarInfo(listChosen);
    }
    function openEventMenu(key) {
        if (!key)
            return;
        choose(key);
        takeKeys();
        eventContextMenu.open();
    }
    function openDayMenu(onDay, atTime) {
        if (!onDay)
            return;
        pick(onDay);
        takeKeys();
        dayContextMenu.targetDay = onDay;
        dayContextMenu.targetTime = atTime || "";
        dayContextMenu.open();
    }
    function editEvent() {
        if (chosen !== "")
            openCard(chosen, true);
    }
    // The calendar a new event goes to: the Settings', else the first
    // shown.
    function defaultCalendar() {
        return calendarOf(Prefs.defaultCalendar) ?? order.find(each => !hidden.includes(each.id)) ?? order[0] ?? null;
    }
    // A new event, its title to be typed: on the day named (else today
    // where today is in view, else the day the view is about), at the
    // time named ("" for the whole day; none: the coming hour today, the
    // hour days start at on another day), as long as said (none: as the
    // Settings have a new event).
    function newEvent(onDay, time, length) {
        const calendar = defaultCalendar();
        if (calendar === null)
            return;
        const inView = span !== null && today >= span[0] && today <= span[1];
        const at = typeof onDay === "string" && onDay !== "" ? onDay : inView || view === "year" ? today : day;
        const from = typeof time === "string" ? time : at === today ? Logic.nextHour(Date.now()) : String(Prefs.dayStart).padStart(2, "0") + ":00";
        const fresh = Logic.freshEvent(Date.now(), at, from, typeof length === "number" ? length : Prefs.duration, { title: qsTr("New Event"), alert: Prefs.alertFor(from === "") });
        change([calendar.id], () => Logic.insert(calendar, fresh), qsTr("New Event"));
        if (hidden.includes(calendar.id))
            Prefs.setHidden(calendar.id, false);
        if (span === null || at < span[0] || at > span[1])
            goTo(at, view === "year" ? "day" : undefined);
        const key = Logic.keyOf(calendar, fresh, at);
        // (Once the view has laid it out: the card stands beside it.)
        Qt.callLater(openCard, key, true);
        chosen = key;
    }
    function openQuickEvent(ax, ay) {
        quickEventPopover.showAt(ax ?? 140, ay ?? Look.toolbar - 2);
    }
    function createQuickEvent(parsed) {
        const calendar = defaultCalendar();
        if (calendar === null || !parsed)
            return;
        const fresh = Logic.freshEvent(Date.now(), parsed.day, parsed.allDay ? "" : parsed.time, parsed.duration, { title: qsTr("New Event"), alert: Prefs.alertFor(parsed.allDay) });
        fresh.title = parsed.title && parsed.title !== "New Event" ? parsed.title : qsTr("New Event");
        if (parsed.location) {
            fresh.location = parsed.location;
            Prefs.noteLocation(parsed.location);
        }
        change([calendar.id], () => Logic.insert(calendar, fresh), qsTr("New Event"));
        if (hidden.includes(calendar.id))
            Prefs.setHidden(calendar.id, false);
        if (span === null || parsed.day < span[0] || parsed.day > span[1])
            goTo(parsed.day, view === "year" ? "day" : undefined);
        const key = Logic.keyOf(calendar, fresh, parsed.day);
        Qt.callLater(openCard, key, false);
        chosen = key;
    }
    // An event that repeats is changed for this time only or from this
    // time on: asked first.
    function askWhich(title, detail, one, future, then, onCancel) {
        alert.ask(title, detail, [{ text: one, role: "one", primary: true }, { text: future, role: "future" }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role !== "cancel")
                          then(role);
                      else if (onCancel)
                          onCancel();
                      else
                          ++revision;
                  });
    }
    function askDiscardEventChanges(onDiscard) {
        alert.ask(
            qsTr("Changes to this event could not be saved."),
            qsTr("Check that the calendar folder is writable and has free space. You can keep editing or discard your unsaved changes."),
            [
                { text: qsTr("Keep Editing"), role: "cancel", primary: true, cancel: true },
                { text: qsTr("Discard Changes"), role: "discard", discard: true }
            ],
            (role) => {
                if (role === "discard" && onDiscard)
                    onDiscard();
            });
    }
    // One event changed by `deed`, which is given it: the event itself,
    // or (one that repeats) the copy that stands for this time, or the
    // one that goes on from this time. `which` says which without asking.
    // Returns true/false synchronously when applied immediately, or "pending"
    // when waiting for the repeating-event scope prompt (in which case
    // `onDone(status)` is called with "ok", "failed", or "cancelled").
    function alter(key, deed, which, onDone, label) {
        const at = find(key);
        if (at === null || !isCalendarWritable(at.calendar)) {
            if (onDone)
                onDone("failed");
            return false;
        }
        const apply = (scope) => {
            const stamp = Date.now();
            let target = at.event;
            const ok = change([at.calendar.id], () => {
                if (at.event.repeat !== null)
                    target = scope === "one" ? Logic.detach(at.calendar, at.event, at.day) : Logic.splitAt(at.calendar, at.event, at.day, stamp);
                deed(target);
                Logic.touch(target, stamp);
            }, label || "Change Event");
            if (!ok)
                return false;
            const next = Logic.keyOf(at.calendar, target, target.start.date);
            if (chosen === key)
                chosen = next;
            if (card === key)
                card = next;
            Qt.callLater(place);
            return true;
        };
        if (at.event.repeat === null) {
            const ok = apply("");
            if (onDone)
                onDone(ok ? "ok" : "failed");
            return ok;
        }
        if (which !== undefined) {
            const ok = apply(which);
            if (onDone)
                onDone(ok ? "ok" : "failed");
            return ok;
        }
        askWhich(qsTr("You’re changing a repeating event."), qsTr("Do you want to change only this occurrence of the event, or this and all future occurrences?"),
                 qsTr("Only This Event"), qsTr("All Future Events"),
                 (role) => {
                     const ok = apply(role);
                     if (onDone)
                         onDone(ok ? "ok" : "failed");
                 },
                 () => {
                     if (onDone)
                         onDone("cancelled");
                     ++revision;
                 });
        return "pending";
    }
    function moveBy(key, days, minutes) {
        if (days === 0 && minutes === 0)
            return;
        if (Logic.isReminder(key)) {
            moveReminder(key, days, minutes);
            return;
        }
        alter(key, (each) => Logic.shift(each, days, minutes), undefined, undefined, "Move Event");
    }
    function resizeBy(key, minutes) {
        if (minutes !== 0)
            alter(key, (each) => Logic.stretch(each, minutes), undefined, undefined, "Resize Event");
    }
    // Drag-to-Sidebar calendar target, Option-drag duplication & Escape cancellation.
    property string dragEventKey: ""
    property string dragHoverCalId: ""
    property bool dragCopyMode: false
    property bool dragAborted: false
    readonly property bool dragActive: dragEventKey !== "" || monthView.dragging !== "" || (weekViewLoader.item !== null && weekViewLoader.item.dragging !== "")

    function isCalendarWritable(cal) {
        return cal !== null && cal !== undefined
            && !cal.readOnly
            && !cal.subscriptionUrl
            && cal.id !== Logic.holidaysId
            && cal.id !== Logic.birthdaysId;
    }
    function canDragEvent(key) {
        if (!key || Logic.isHoliday(key))
            return false;
        if (Logic.isReminder(key))
            return true;
        const at = find(key);
        return at !== null && isCalendarWritable(at.calendar);
    }
    function cancelEventDrag() {
        dragEventKey = "";
        dragHoverCalId = "";
        dragCopyMode = false;
        dragAborted = true;
        monthView.dragging = "";
        monthView.dragTo = "";
        if (weekViewLoader.item !== null) {
            weekViewLoader.item.dragging = "";
            weekViewLoader.item.dragDays = 0;
            weekViewLoader.item.dragMinutes = 0;
            weekViewLoader.item.stretching = false;
        }
    }
    function updateSidebarDrop(fromItem, x, y) {
        if (!sidebar.visible || !fromItem || dragEventKey === "") {
            dragHoverCalId = "";
            return;
        }
        const pt = fromItem.mapToItem(sidebar, x, y);
        const hit = sidebar.calendarAt(pt.x, pt.y);
        if (hit === "") {
            dragHoverCalId = "";
            return;
        }
        const to = calendarOf(hit);
        const at = find(dragEventKey);
        if (!isCalendarWritable(to) || (at !== null && at.calendar.id === hit)) {
            dragHoverCalId = "";
            return;
        }
        dragHoverCalId = hit;
    }
    function finishSidebarDrop(key, copy) {
        const target = dragHoverCalId;
        dragEventKey = "";
        dragHoverCalId = "";
        dragCopyMode = false;
        if (target === "" || key === "" || Logic.isReminder(key))
            return false;
        const at = find(key), to = calendarOf(target);
        if (at === null || to === null || !isCalendarWritable(to) || at.calendar.id === to.id)
            return false;
        if (copy) {
            let dup = null;
            if (!change([to.id], () => {
                dup = Logic.duplicate(to, at.event, at.day, Date.now());
            }, "Duplicate Event"))
                return false;
            card = "";
            if (dup !== null)
                chosen = Logic.keyOf(to, dup, dup.start.date);
            return true;
        }
        if (!isCalendarWritable(at.calendar))
            return false;
        setCalendar(key, target);
        return true;
    }
    function cancelSidebarDrop() {
        dragEventKey = "";
        dragHoverCalId = "";
        dragCopyMode = false;
    }
    function duplicateBy(key, days, minutes) {
        if (days === 0 && minutes === 0)
            return;
        const at = find(key);
        if (at === null || !isCalendarWritable(at.calendar))
            return;
        let copy = null;
        if (!change([at.calendar.id], () => {
            copy = Logic.duplicate(at.calendar, at.event, at.day, Date.now());
            Logic.shift(copy, days, minutes);
        }, "Duplicate Event"))
            return;
        card = "";
        if (copy !== null)
            chosen = Logic.keyOf(at.calendar, copy, copy.start.date);
    }
    function deleteChosen() {
        if (Logic.isReminder(chosen)) {
            deleteReminder(chosen);
            return;
        }
        const at = find(chosen);
        if (at === null)
            return;
        const gone = (deed) => {
            if (!change([at.calendar.id], deed, "Delete Event"))
                return;
            card = "";
            chosen = "";
            takeKeys();
        };
        if (at.event.repeat === null) {
            gone(() => Logic.remove(at.calendar, at.event));
            return;
        }
        askWhich(qsTr("You’re deleting a repeating event."), qsTr("Do you want to delete only this occurrence of the event, or this and all future occurrences?"),
                 qsTr("Delete Only This Event"), qsTr("Delete All Future Events"),
                 (role) => gone(() => role === "one" ? Logic.removeOne(at.calendar, at.event, at.day) : Logic.removeFuture(at.calendar, at.event, at.day)));
    }
    function duplicate() {
        const at = find(chosen);
        if (at === null)
            return;
        let copy = null;
        if (!change([at.calendar.id], () => copy = Logic.duplicate(at.calendar, at.event, at.day, Date.now()), "Duplicate Event"))
            return;
        card = "";
        chosen = Logic.keyOf(at.calendar, copy, copy.start.date);
    }
    // The chosen event taken up, to be put down on another day (and, cut,
    // taken away: one that repeats is asked about as for Delete).
    function copyEvent() {
        const at = find(chosen);
        if (at !== null) {
            const lifted = Logic.lifted(at.event, at.day);
            clip = { calendar: at.calendar.id, event: lifted };
            App.copyText(Logic.exportText(at.calendar, at.event.uid));
        }
    }
    function cutEvent() {
        copyEvent();
        deleteChosen();
    }
    // Put down on the day clicked on; checks system clipboard for an RFC 5545
    // VEVENT when no internal event is staged (or if clipboard changed externally).
    function pasteEvent() {
        let staged = clip;
        const sysText = App.pasteText();
        if (staged === null && sysText !== "") {
            const parsed = Logic.parseClipboardEvent(sysText, Date.now());
            if (parsed !== null)
                staged = { calendar: "", event: parsed };
        }
        const calendar = staged === null ? null : calendarOf(staged.calendar) ?? defaultCalendar();
        if (calendar === null)
            return;
        const inView = span !== null && today >= span[0] && today <= span[1];
        const at = picked !== "" ? picked : inView || view === "year" ? today : day;
        let copy = null;
        if (!change([calendar.id], () => copy = Logic.dropped(calendar, staged.event, at, Date.now()), "Paste Event"))
            return;
        if (hidden.includes(calendar.id))
            Prefs.setHidden(calendar.id, false);
        if (span === null || at < span[0] || at > span[1])
            goTo(at, view === "year" ? "day" : undefined);
        card = "";
        chosen = Logic.keyOf(calendar, copy, copy.start.date);
        picked = "";
    }
    // An event (with its changed copies) put in another calendar.
    function setCalendar(key, id) {
        const at = find(key), to = calendarOf(id);
        if (at === null || to === null || at.calendar === to || !isCalendarWritable(at.calendar) || !isCalendarWritable(to))
            return false;
        const ok = change([to.id, at.calendar.id], () => {
            const moving = at.calendar.events.filter(each => each.uid === at.event.uid);
            at.calendar.events = at.calendar.events.filter(each => each.uid !== at.event.uid);
            to.events = to.events.concat(moving);
        }, "Move Event");
        if (!ok)
            return false;
        const next = Logic.keyOf(to, at.event, at.day);
        if (chosen === key)
            chosen = next;
        if (card === key)
            card = next;
        return true;
    }
    // The next event in view, or the one before.
    function step(by) {
        if (events.length === 0)
            return;
        const at = events.findIndex(each => each.key === chosen);
        choose(events[at < 0 ? (by > 0 ? 0 : events.length - 1) : (at + by + events.length) % events.length].key);
    }

    // ---- calendars ----

    // A new calendar, its name to be typed in the list: in the first
    // color none has yet.
    function newSubscription() {
        subscribeSheet.open();
    }
    function openPublish() {
        tell(qsTr("Publishing calendars isn’t available."),
            qsTr("Publishing a calendar to a remote server is not supported yet. Use File ▸ Export… to save an .ics file."));
    }
    function openSubscriptionInfo(info, cb) {
        subscriptionInfoSheet.open(info, cb);
    }
    function openAddHoliday() {
        addHolidaySheet.open((region) => {
            if (region) {
                const id = addCalendar(region + " Holidays", "#ff3b30");
                sidebarShown = true;
                listChosen = id;
            }
        });
    }
    function openResendInvitations(people, cb) {
        resendInvitationsSheet.open(people, cb, null);
    }
    function openGroupInfo(name, desc, cb) {
        groupInfoSheet.open(name, desc, cb);
    }
    function askAuth(titleText, msgText, cb) {
        authSheet.ask(titleText, msgText, cb);
    }
    function askPassword(desc, reason, cb) {
        passwordSheet.ask(desc, reason, cb);
    }
    function pickTimeZone() {
        timeZoneSheet.open(Prefs.timeZone, Prefs.timeZoneCity);
    }
    function newCalendar() {
        const free = Logic.colors.find(color => !calendars.some(each => each.color === color.value)) ?? Logic.colors[calendars.length % Logic.colors.length];
        const id = addCalendar("Untitled", free.value);
        if (id === "")
            return;
        sidebarShown = true;
        listChosen = id;
        renaming = id;
    }
    function addCalendar(name, color, from) {
        const id = Logic.calendarId(name, calendars.map(each => each.id));
        const made = from ?? Logic.freshCalendar(id, name, color);
        made.id = id;
        made.name = name;
        made.order = calendars.reduce((most, each) => Math.max(most, each.order), 0) + 1;
        if (!change([id], () => calendars = calendars.concat([made]), "New Calendar"))
            return "";
        return id;
    }
    function updateCalendar(id, name, color, description, ignoreAlerts) {
        const calendar = calendarOf(id);
        if (calendar === null)
            return;
        const nextDesc = description !== undefined ? String(description) : (calendar.description ?? "");
        const nextIgnore = ignoreAlerts !== undefined ? Boolean(ignoreAlerts) : Boolean(calendar.ignoreAlerts);
        if (calendar.name === name && calendar.color === color
            && (calendar.description ?? "") === nextDesc && Boolean(calendar.ignoreAlerts) === nextIgnore)
            return;
        change([id], () => {
            calendar.name = name;
            calendar.color = color;
            calendar.description = nextDesc;
            calendar.ignoreAlerts = nextIgnore;
        });
    }
    function renameCalendar(id, name) {
        renaming = "";
        const calendar = calendarOf(id), wanted = name.trim();
        if (calendar !== null && wanted !== "")
            updateCalendar(id, wanted, calendar.color);
    }
    property string birthdayInfoCalId: ""
    function calendarInfo(id) {
        card = "";
        const cal = calendarOf(id);
        if (cal && cal.name.toLowerCase() === "birthdays") {
            birthdayInfoCalId = id;
            birthdaySheet.open(qsTr("“%1” Info").arg(cal.name), !!cal.ignoreAlerts);
        } else {
            calendarSheet.edit(id);
        }
    }
    function openBirthdaysInfo() {
        card = "";
        birthdayInfoCalId = "";
        birthdaySheet.open(qsTr("“Birthdays” Info"), Prefs.birthdaysIgnoreAlerts);
    }
    function openRemindersInfo() {
        card = "";
        remindersCalendarInfoSheet.open("Scheduled Reminders");
    }
    // A calendar goes with its events: asked first when it has any. The
    // last calendar stays.
    function deleteCalendar(id) {
        const calendar = calendarOf(id);
        if (calendar === null || calendars.length < 2)
            return;
        const gone = () => {
            card = "";
            if (!change([id], () => calendars = calendars.filter(each => each.id !== id), "Delete Calendar"))
                return;
            Prefs.setHidden(id, false);
            if (Prefs.defaultCalendar === id)
                Prefs.defaultCalendar = "";
        };
        if (calendar.events.length === 0) {
            gone();
            return;
        }
        alert.ask(qsTr("Are you sure you want to delete the calendar “%1”?").arg(calendar.name), qsTr("If you delete this calendar, all events associated with it will also be deleted."),
                  [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role === "delete")
                          gone();
                  });
    }
    function setShown(id, shown) {
        Prefs.setHidden(id, !shown);
    }
    function setCalendarColor(id, color) {
        const cal = calendarOf(id);
        if (cal !== null)
            updateCalendar(id, cal.name, color);
    }
    function showOnlyCalendar(id) {
        for (const cal of calendars)
            Prefs.setHidden(cal.id, cal.id !== id);
    }
    function showAllCalendars() {
        for (const cal of calendars)
            Prefs.setHidden(cal.id, false);
    }
    function exportCalendarById(id) {
        const cal = calendarOf(id);
        if (cal !== null)
            App.exportTo(win, cal.name, Logic.exportText(cal));
    }
    // Pending invitations (events with ORGANIZER + PARTSTAT=NEEDS-ACTION) for the Inbox popover.
    readonly property var invitations: {
        revision;
        return Logic.pendingInvitations(calendars);
    }
    function respondInvitation(calendarId, uid, response) {
        const cal = calendarOf(calendarId);
        if (cal === null)
            return;
        const ev = cal.events.find(e => e.uid === uid);
        if (!ev)
            return;
        const stamp = Date.now();
        change([cal.id], () => {
            if (Logic.respondInvitation(ev, response))
                Logic.touch(ev, stamp);
        });
    }
    function jumpToInvitation(day, key) {
        if (day)
            goTo(day);
        if (key)
            choose(key);
    }

    // Calendar files from elsewhere ([{ name, text }]): merge into an existing
    // writable calendar (keeping UID/RECURRENCE-ID links, updating duplicates in
    // place, and preserving VTIMEZONE/other components) or create a new calendar.
    property var pendingImportQueue: []

    function importEventsIntoCalendar(targetCal, reads) {
        if (!targetCal) return false;
        const list = Array.isArray(reads) ? reads : [reads];
        let earliest = undefined;
        const ok = change([targetCal.id], () => {
            for (const read of list) {
                if (!read) continue;
                Logic.mergeImportedCalendar(targetCal, read);
                for (const ev of (read.events || [])) {
                    if (ev.start && ev.start.date && (earliest === undefined || ev.start.date < earliest))
                        earliest = ev.start.date;
                }
            }
        });
        if (!ok) return false;
        sidebarShown = true;
        listChosen = targetCal.id;
        const updated = calendarOf(targetCal.id);
        if (updated && earliest !== undefined && view !== "year" && !updated.events.some(each => each.start.date >= span[0] && each.start.date <= span[1]))
            goTo(earliest);
        return true;
    }

    function createCalendarsFromImports(batch) {
        let last = null;
        for (const item of batch) {
            const free = Logic.colors.find(color => !calendars.some(each => each.color === color.value));
            if (!item.text.includes("X-APPLE-CALENDAR-COLOR") && free !== undefined)
                item.read.color = free.value;
            const id = addCalendar(item.read.name, item.read.color, item.read);
            last = calendarOf(id);
        }
        if (last !== null) {
            sidebarShown = true;
            listChosen = last.id;
            const first = last.events.map(each => each.start.date).sort()[0];
            if (first !== undefined && view !== "year" && !last.events.some(each => each.start.date >= span[0] && each.start.date <= span[1]))
                goTo(first);
        }
    }

    function pumpImportQueue() {
        if (addEventsSheet.visible || pendingImportQueue.length === 0)
            return;
        const batch = pendingImportQueue[0];
        pendingImportQueue = pendingImportQueue.slice(1);
        const writable = calendars.filter(c => !c.subscriptionUrl && !c.readOnly);
        if (writable.length === 0) {
            createCalendarsFromImports(batch);
            pumpImportQueue();
            return;
        }
        const choices = writable.map(c => ({ id: c.id, label: c.name }))
            .concat([{ id: "__new__", label: qsTr("New Calendar") }]);
        const totalEvents = batch.reduce((sum, item) => sum + item.read.events.length, 0);
        const msg = batch.length > 1
            ? qsTr("These %1 files contain %2 events. Please select a destination calendar:").arg(batch.length).arg(totalEvents)
            : qsTr("This calendar contains new events. Please select a destination calendar:");
        addEventsSheet.open(choices, (chosenIdx, chosenItem) => {
            const destId = chosenItem && chosenItem.id !== undefined ? chosenItem.id : "";
            const dest = destId !== "__new__" ? calendarOf(destId) : null;
            if (dest)
                importEventsIntoCalendar(dest, batch.map(item => item.read));
            else
                createCalendarsFromImports(batch);
            pumpImportQueue();
        }, () => {
            pumpImportQueue();
        }, msg);
    }

    function takeIn(files) {
        let last = null;
        const interactiveBatch = [];
        const errors = [];
        for (const file of Array.from(files)) {
            if (!file)
                continue;
            if (file.subscribeUrl) {
                subscribeSheet.open(file.subscribeUrl);
                continue;
            }
            if (file.ok === false || typeof file.text !== "string") {
                errors.push(String(file.error || ("“" + (file.name || "Calendar file") + "” could not be read.")));
                continue;
            }
            const rawText = file.text;
            const hasVcal = rawText.indexOf("BEGIN:VCALENDAR") >= 0 && rawText.indexOf("END:VCALENDAR") >= 0;
            const read = hasVcal ? Logic.parseCalendar(rawText, file.name, Date.now()) : { events: [], others: [] };
            if (file.subscriptionUrl)
                read.subscriptionUrl = file.subscriptionUrl;
            if (!hasVcal || (read.events.length === 0 && !file.subscriptionUrl)) {
                errors.push("No valid events were found in “" + (file.name || "Calendar file") + "”. No events have been added to your Calendar.");
                continue;
            }
            const writable = calendars.filter(c => !c.subscriptionUrl && !c.readOnly);
            if (!file.subscriptionUrl && read.events.length > 0 && writable.length > 0) {
                interactiveBatch.push({ read: read, text: rawText });
                continue;
            }
            const free = Logic.colors.find(color => !calendars.some(each => each.color === color.value));
            if (!rawText.includes("X-APPLE-CALENDAR-COLOR") && free !== undefined)
                read.color = free.value;
            const id = addCalendar(read.name, read.color, read);
            last = calendarOf(id);
        }
        if (errors.length > 0)
            tell(qsTr("Calendar can’t read this calendar file."), errors[0]);
        if (interactiveBatch.length > 0) {
            pendingImportQueue = pendingImportQueue.concat([interactiveBatch]);
            pumpImportQueue();
        }
        if (last === null)
            return;
        sidebarShown = true;
        listChosen = last.id;
        // The first thing it holds comes into view.
        const first = last.events.map(each => each.start.date).sort()[0];
        if (first !== undefined && view !== "year" && !last.events.some(each => each.start.date >= span[0] && each.start.date <= span[1]))
            goTo(first);
    }

    Timer {
        id: subscriptionRefreshTimer
        interval: Prefs.refreshInterval === "15" ? 15 * 60 * 1000 : 30 * 60 * 1000
        repeat: true
        running: Prefs.refreshInterval !== "manual"
        onTriggered: win.refreshSubscriptions()
    }

    // View ▸ Refresh Calendars (⌘R): re-fetch every subscribed calendar URL live.
    function refreshSubscriptions() {
        const subs = calendars.filter(c => (c.subscriptionUrl ?? "") !== "");
        for (const sub of subs) {
            const targetId = sub.id;
            const url = String(sub.subscriptionUrl || "").trim().replace(/^webcals?:\/\//i, "https://");
            if (!/^https?:\/\/[^\s]+$/i.test(url))
                continue;
            const xhr = new XMLHttpRequest();
            try {
                xhr.open("GET", url);
            } catch (e) {
                continue;
            }
            xhr.onreadystatechange = function() {
                if (xhr.readyState !== XMLHttpRequest.DONE)
                    return;
                const body = xhr.responseText || "";
                if (xhr.status >= 200 && xhr.status < 300 && body.length > 0 && body.length <= (16 << 20) && body.indexOf("BEGIN:VCALENDAR") >= 0) {
                    const fresh = Logic.parseCalendar(body, targetId, Date.now());
                    const current = calendarOf(targetId);
                    if (!current)
                        return;
                    change([targetId], () => {
                        current.events = fresh.events;
                        current.others = fresh.others;
                    });
                }
            };
            xhr.onerror = function() {};
            xhr.send();
        }
        sync();
    }

    // What File ▸ Export writes: the chosen event alone, else the
    // calendar chosen in the list, else the one new events go to:
    // { name, text }, or null.
    function exportWhat() {
        const at = oneEvent ? find(chosen) : null;
        if (at !== null)
            return { name: at.event.title === "" ? qsTr("Event") : at.event.title, text: Logic.exportText(at.calendar, at.event.uid) };
        const calendar = (sidebarShown ? calendarOf(listChosen) : null) ?? defaultCalendar();
        return calendar === null ? null : { name: calendar.name, text: Logic.exportText(calendar) };
    }
    function shareChosen(target) {
        const ev = chosenEvent;
        if (!ev)
            return;
        const lines = [ev.title || qsTr("Event")];
        const when = [ev.date || ev.day || "", ev.allDay ? qsTr("All-day") : (ev.startTime && ev.endTime ? (ev.startTime + " – " + ev.endTime) : (ev.startTime || ""))].filter(Boolean).join(" · ");
        if (when) lines.push(qsTr("When:") + " " + when);
        if (ev.location) lines.push(qsTr("Location:") + " " + ev.location);
        if (ev.notes) lines.push("", ev.notes);
        App.shareText(target, ev.title || qsTr("Calendar Event"), lines.join("\n"));
    }
    function exportArchiveNow() {
        const entries = Logic.buildArchiveEntries(calendars);
        if (entries.length === 0)
            return;
        App.exportArchive(win, qsTr("Calendar %1").arg(today), entries);
    }
    function printCurrent() {
        const printLabels = {
            weekdays: [qsTr("Sun"), qsTr("Mon"), qsTr("Tue"), qsTr("Wed"), qsTr("Thu"), qsTr("Fri"), qsTr("Sat")],
            allDay: qsTr("All-day"),
            reminders: qsTr("Reminders"),
            locale: Qt.locale(),
        };
        const model = Logic.buildPrintModel(view, day, today, calendars, hidden, reminderLists, remindersShown, Prefs.doneReminders, firstWeekday, App.hour24, Prefs.weekNumbers, qsTr("New Event"), printLabels);
        Printing.show({
            title: model.title || qsTr("Calendar"),
            pdf: true,
            make: (file, size) => App.makePrintPdf(model, file, size)
        }, win);
    }
    // Something said on an alert, with OK under it.
    function tell(title, detail) {
        alert.ask(title, detail, [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], () => {});
    }

    // Each key is also a menu item's shortcut: run once.
    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const stamp = Date.now();
        if (lastAct.name === name && stamp - lastAct.at < 150)
            return;
        lastAct = { name: name, at: stamp };
        run();
    }
    function showSettings() {
        Preferences.show("Calendar", "SettingsWindow");
    }
    function search() {
        toolbar.focusSearch();
    }
    function takeKeys() {
        if (!alert.visible && !calendarSheet.visible && !dateSheet.visible && !subscribeSheet.visible && !reminderSheet.visible)
            keys.forceActiveFocus();
    }
    function toggleZoom() {
        maximized ? showNormal() : showMaximized();
    }
    function toggleSidebar() {
        sidebarShown = !sidebarShown;
    }
    // The field that has the keys, or had them when a menu took them: for
    // Undo, Cut, Copy and Paste (none: null).
    property var field: null
    onActiveFocusItemChanged: {
        const item = activeFocusItem;
        if (item !== null)
            field = item.cut !== undefined && item.selectAll !== undefined ? item : null;
    }
    onViewChanged: {
        if (ready)
            kept.view = view;
        Qt.callLater(place);
    }
    onDayChanged: Qt.callLater(place)
    onWidthChanged: Qt.callLater(place)
    onHeightChanged: Qt.callLater(place)

    width: Look.width
    height: Math.min(Look.height, Screen.height - 150)
    minimumWidth: Look.minWidth
    minimumHeight: Look.minHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    // It opens where it was last, as large (../kit/placing.h).
    property string frameName: "main"
    title: qsTr("Calendar")

    readonly property Appearance appearance: Appearance {}
    MenuBar { calendar: win }

    Timer {
        interval: 30000
        running: win.visible && win.visibility !== Window.Minimized
        repeat: true
        onTriggered: win.now = Date.now()
    }
    onVisibilityChanged: (vis) => { if (visible && vis !== Window.Minimized) now = Date.now(); }
    Connections {
        target: Store
        function onChanged() { win.sync(); }
    }
    Connections {
        target: App
        function onRemindersChanged() { win.loadReminders(); }
        function onExportFailed() { win.tell(qsTr("The calendar couldn’t be exported."), qsTr("The file couldn’t be written there.")); }
        function onClockChanged() {
            Logic.useZones({ here: App.zoneHere, offset: (name, at) => App.zoneOffset(name, at) });
            win.now = Date.now();
            ++win.revision;
        }
    }

    // What is kept from one launch to the next.
    property url sessionLocation: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/calendar.conf"
    Settings {
        id: kept
        location: win.sessionLocation
        category: "window"
        property int winWidth: 0
        property int winHeight: 0
        property bool sidebar: false
        property string view: "month"
        property string listChosen: ""
    }
    property bool ready: false
    Connections {
        target: win
        function onWidthChanged() { if (win.ready && !win.maximized && win.width >= win.minimumWidth) kept.winWidth = Math.round(win.width); }
        function onHeightChanged() { if (win.ready && !win.maximized && win.height >= win.minimumHeight) kept.winHeight = Math.round(win.height); }
        function onSidebarShownChanged() { if (win.ready) kept.sidebar = win.sidebarShown; }
        function onListChosenChanged() { if (win.ready) kept.listChosen = win.listChosen; }
    }
    Component.onDestruction: if (ready) kept.sync()

    Component.onCompleted: {
        const w = Number(kept.winWidth);
        const h = Number(kept.winHeight);
        if (Number.isFinite(w) && w >= Math.max(minimumWidth, 640) && w <= 4096)
            width = Math.round(w);
        if (Number.isFinite(h) && h >= Math.max(minimumHeight, 420) && h <= 2160)
            height = Math.round(h);
        sidebarShown = kept.sidebar;
        const asked = App.askedView();
        view = ["day", "week", "month", "year"].includes(asked) ? asked : ["day", "week", "month", "year"].includes(kept.view) ? kept.view : "month";
        if (/^\d{4}-\d{2}-\d{2}$/.test(App.askedDay()))
            day = App.askedDay();
        // (Before any file is read: a time written for another zone is
        // turned to here by Qt's zones.)
        Logic.useZones({ here: App.zoneHere, offset: (name, at) => App.zoneOffset(name, at) });
        load();
        loadReminders();
        loadBirthdays();
        if (kept.listChosen && calendarOf(kept.listChosen) !== null)
            listChosen = kept.listChosen;
        takeIn(App.takeFiles());
        lastLoadedAt = Date.now();
        ready = true;
        takeKeys();
    }
    property bool closingForSure: false
    readonly property bool alertOpen: alert.visible
    onClosing: (close) => {
        if (closingForSure) {
            closingForSure = false;
            return;
        }
        if (card !== "") {
            const askDiscardAndClose = () => {
                askDiscardEventChanges(() => {
                    win.closingForSure = true;
                    eventCard.dirtyFailed = false;
                    win.closeCard();
                    win.close();
                });
            };
            const res = eventCard.commit((status) => {
                if (status === "ok") {
                    win.closingForSure = true;
                    win.close();
                } else if (status === "failed") {
                    askDiscardAndClose();
                }
            });
            if (res === "pending") {
                close.accepted = false;
                return;
            }
            if (!res) {
                close.accepted = false;
                askDiscardAndClose();
            }
        }
    }

    onVisibleChanged: {
        if (visible) {
            closingForSure = false;
            App.decorate(win, Look.windowRadius);
            Qt.callLater(App.shown, win);
        }
    }

    Item {
        id: frame
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        Rectangle {
            z: 999
            visible: Theme.increaseContrast || Theme.showBorders
            anchors.fill: parent
            radius: win.corner
            color: "transparent"
            border.width: 1
            border.color: Look.dark ? "#9a9a9a" : "#444444"
        }

        Shortcuts { window: win }
        TapHandler { acceptedButtons: Qt.BackButton; onTapped: win.step(-1) }
        TapHandler { acceptedButtons: Qt.ForwardButton; onTapped: win.step(1) }

        // The keys with no field: Delete takes the chosen event away,
        // Return opens its card, Tab goes on to the next.
        Item {
            id: keys
            focus: true
            Keys.onPressed: (event) => {
                const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                if (cmd && !(event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Period) {
                    if (win.listed !== "")
                        win.listed = "";
                    else if (win.card !== "")
                        win.closeCard();
                    else
                        win.chosen = "";
                    event.accepted = true;
                    return;
                }
                if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
                    return;
                switch (event.key) {
                case Qt.Key_Delete:
                case Qt.Key_Backspace: win.deleteChosen(); break;
                case Qt.Key_Return:
                case Qt.Key_Enter: win.editEvent(); break;
                case Qt.Key_PageUp: win.go(-1); break;
                case Qt.Key_PageDown: win.go(1); break;
                case Qt.Key_Home: win.goToday(); break;
                case Qt.Key_Escape:
                    if (win.dragActive)
                        win.cancelEventDrag();
                    else if (win.listed !== "")
                        win.listed = "";
                    else if (win.card !== "")
                        win.closeCard();
                    else
                        win.chosen = "";
                    break;
                case Qt.Key_Tab: win.step(1); break;
                case Qt.Key_Backtab: win.step(-1); break;
                default: return;
                }
                event.accepted = true;
            }
        }

        Shortcut {
            sequences: ["Escape", "Ctrl+.", "Meta+."]
            enabled: (win.dragActive) && !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing)
            onActivated: win.cancelEventDrag()
        }

        Sidebar {
            id: sidebar
            visible: win.sidebarOut > 0
            x: frame.LayoutMirroring.enabled ? (frame.width - win.paneX) : (win.paneX - width)
            width: Look.sidebarWidth
            height: parent.height
            window: win
        }

        // Beside the calendar list: the title and the days, cut to the
        // window's corners (not when drawn off-screen, where a mask draws
        // nothing: a grab's are square).
        Item {
            id: body
            x: frame.LayoutMirroring.enabled ? 0 : win.paneX
            width: parent.width - win.paneX
            height: parent.height
            layer.enabled: !win.maximized && !App.offscreen
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: bodyShape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Rectangle { anchors.fill: parent; color: Look.ground }

            MonthView {
                id: monthView
                visible: win.view === "month"
                y: Look.viewTop
                width: parent.width
                height: parent.height - y
                window: win
            }
            Loader {
                id: weekViewLoader
                active: win.view === "week" || win.view === "day"
                visible: active
                y: Look.viewTop
                width: parent.width
                height: parent.height - y
                sourceComponent: Component {
                    WeekView {
                        window: win
                        days: win.view === "day" ? [win.day] : win.week
                    }
                }
            }
            Loader {
                id: yearViewLoader
                active: win.view === "year"
                visible: active
                y: Look.viewTop
                width: parent.width
                height: parent.height - y
                sourceComponent: Component {
                    YearView {
                        window: win
                    }
                }
            }

            // The title: what is bold and what is regular, side by side.
            Row {
                anchors.left: parent.left
                anchors.leftMargin: Look.titleX
                y: Look.titleY
                height: Look.titleHeight
                spacing: 6
                Label {
                    visible: text !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: win.heading.bold
                    font.pixelSize: Look.titleSize
                    weight: 700
                    font.letterSpacing: 0
                    color: Look.title
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: win.heading.light
                    font.pixelSize: Look.titleSize
                    weight: 300
                    font.letterSpacing: 0
                    color: Look.title
                }
            }

            // Back, Today and on.
            component Nav: Rectangle {
                id: nav
                property string glyph
                property string words
                property string name
                signal clicked()
                y: Look.navY
                width: Look.nav
                height: Look.nav
                radius: height / 2
                color: Look.navFill
                Accessible.role: Accessible.Button
                Accessible.name: name
                Rectangle { anchors.fill: parent; radius: parent.radius; color: Look.pressed; visible: press.pressed }
                Glyph {
                    visible: nav.glyph !== ""
                    anchors.centerIn: parent
                    name: nav.glyph
                    size: 19
                    color: win.looksActive ? Look.glyph : Look.glyphInactive
                }
                Label {
                    visible: nav.words !== ""
                    anchors.centerIn: parent
                    text: nav.words
                    weight: Look.dark ? 500 : 400
                    color: win.looksActive ? Look.text : Look.textInactive
                }
                MouseArea { id: press; anchors.fill: parent; onClicked: nav.clicked() }
            }
            Nav {
                id: onward
                anchors.right: parent.right
                anchors.rightMargin: win.view === "day"
                    ? (parent.width - Math.round(parent.width * Look.dayColumn)) + Look.navEnd
                    : Look.navEnd
                glyph: "chevronRight"
                name: qsTr("Next")
                onClicked: win.go(1)
            }
            Nav {
                id: todayButton
                anchors.right: onward.left
                anchors.rightMargin: Look.navGap
                width: Look.navToday
                words: qsTr("Today")
                name: qsTr("Today")
                onClicked: win.goToday()
            }
            Nav {
                anchors.right: todayButton.left
                anchors.rightMargin: Look.navGap
                glyph: "chevronLeft"
                name: qsTr("Previous")
                onClicked: win.go(-1)
            }

            // What a search found, down the right side: a click shows the
            // event in its day.
            Rectangle {
                visible: win.searching
                anchors.right: parent.right
                y: Look.toolbar
                width: 260
                height: parent.height - y
                color: Look.panel
                Rectangle { anchors.left: parent.left; width: 0.5; height: parent.height; color: Look.sidebarEdge }
                MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onWheel: (wheel) => wheel.accepted = true }
                Label {
                    visible: win.results.length === 0
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 60
                    text: qsTr("No Results")
                    font.pixelSize: 15
                    color: Look.second
                }
                ListView {
                    anchors.fill: parent
                    anchors.topMargin: 6
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: win.results
                    ScrollKeeper { scopeKey: win.query }
                    delegate: Item {
                        id: hit
                        required property var modelData
                        width: ListView.view.width
                        height: 46
                        Accessible.role: Accessible.ListItem
                        Accessible.name: modelData.title
                        Rectangle {
                            x: 8
                            y: 1
                            width: parent.width - 16
                            height: parent.height - 2
                            radius: 8
                            color: Look.sidebarChosen
                            visible: win.chosen === hit.modelData.key
                        }
                        Rectangle {
                            anchors.left: parent.left
                            anchors.leftMargin: 18
                            y: 10
                            width: 4
                            height: parent.height - 20
                            radius: 2
                            color: hit.modelData.color
                        }
                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 30
                            anchors.right: parent.right
                            anchors.rightMargin: 14
                            y: 7
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                            text: hit.modelData.title
                            font.weight: 600
                            color: Look.text
                        }
                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 30
                            anchors.right: parent.right
                            anchors.rightMargin: 14
                            y: 24
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                            text: Logic.dayLabel(hit.modelData.start.date) + (hit.modelData.allDay ? "" : ", " + Logic.timeText(hit.modelData.start.time, App.hour24))
                            font.pixelSize: 11
                            color: Look.second
                        }
                        MouseArea { anchors.fill: parent; onClicked: win.reveal(hit.modelData) }
                    }
                }
            }
        }
        Item {
            id: bodyShape
            width: body.width
            height: body.height
            visible: false
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                topLeftRadius: frame.LayoutMirroring.enabled ? Look.windowRadius : (win.paneX > 0 ? 0 : Look.windowRadius)
                bottomLeftRadius: frame.LayoutMirroring.enabled ? Look.windowRadius : (win.paneX > 0 ? 0 : Look.windowRadius)
                topRightRadius: frame.LayoutMirroring.enabled ? (win.paneX > 0 ? 0 : Look.windowRadius) : Look.windowRadius
                bottomRightRadius: frame.LayoutMirroring.enabled ? (win.paneX > 0 ? 0 : Look.windowRadius) : Look.windowRadius
                color: "black"
            }
        }

        Toolbar {
            id: toolbar
            width: parent.width
            window: win
        }

        EventCard {
            id: eventCard
            anchors.fill: parent
            window: win
        }
        DayCard {
            anchors.fill: parent
            window: win
        }
        QuickEventPopover {
            id: quickEventPopover
            window: win
            defaultDuration: Prefs.duration
            hour24: App.hour24
            onSubmitted: (parsed) => win.createQuickEvent(parsed)
        }
        CalendarSheet {
            id: calendarSheet
            anchors.fill: parent
            window: win
            onPublishRequested: (calendarId) => {
                const cal = win.calendars[calendarId];
                calendarSheet.finish(false);
                publishSheet.open(cal ? cal.name : "Calendar");
            }
        }
        SubscribeSheet {
            id: subscribeSheet
            anchors.fill: parent
            window: win
        }
        AuthSheet {
            id: authSheet
            anchors.fill: parent
            window: win
        }
        TimeZoneSheet {
            id: timeZoneSheet
            anchors.fill: parent
            window: win
            onChosen: (zone, city) => {
                Prefs.timeZone = zone;
                Prefs.timeZoneCity = city;
                Prefs.timeZoneSupport = true;
            }
        }
        BirthdaySheet {
            id: birthdaySheet
            anchors.fill: parent
            window: win
            onOpenContactsRequested: App.openSettings("appleaccount")
            onAccepted: (ignore) => {
                if (win.birthdayInfoCalId !== "") {
                    const cal = win.calendarOf(win.birthdayInfoCalId);
                    if (cal)
                        win.updateCalendar(cal.id, cal.name, cal.color, cal.description, ignore);
                    win.birthdayInfoCalId = "";
                } else {
                    Prefs.birthdaysIgnoreAlerts = ignore;
                }
            }
        }

        Platform.Menu {
            id: eventContextMenu
            onAboutToShow: win.menusOpen += 1
            onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
            Platform.MenuItem {
                text: qsTr("Get Info")
                enabled: win.chosenEvent !== null
                onTriggered: win.showInfo()
            }
            Platform.MenuItem {
                visible: win.oneEvent || win.chosenReminder
                text: win.chosenReminder ? qsTr("Edit Reminder") : qsTr("Edit Event")
                onTriggered: win.editEvent()
            }
            Platform.MenuItem {
                visible: win.chosenReminder
                text: win.chosenEvent && win.chosenEvent.done ? qsTr("Mark Incomplete") : qsTr("Mark Completed")
                onTriggered: win.toggleReminder()
            }
            Platform.MenuSeparator { visible: win.oneEvent }
            Platform.MenuItem { visible: win.oneEvent; text: qsTr("Cut"); onTriggered: win.cutEvent() }
            Platform.MenuItem { visible: win.oneEvent; text: qsTr("Copy"); onTriggered: win.copyEvent() }
            Platform.MenuItem { visible: win.oneEvent; text: qsTr("Duplicate"); onTriggered: win.duplicate() }
            Platform.Menu {
                id: moveCalendarMenu
                visible: win.oneEvent && win.order.length > 1
                title: qsTr("Calendar")
                Instantiator {
                    model: win.order
                    delegate: Platform.MenuItem {
                        required property var modelData
                        text: String(modelData.name ?? "").replace(/&/g, "&&")
                        checkable: true
                        checked: win.oneEvent && (win.find(win.chosen)?.calendar?.id ?? "") === modelData.id
                        onTriggered: win.setCalendar(win.chosen, modelData.id)
                    }
                    onObjectAdded: (idx, item) => moveCalendarMenu.insertItem(idx, item)
                    onObjectRemoved: (idx, item) => moveCalendarMenu.removeItem(item)
                }
            }
            Platform.Menu {
                title: qsTr("Share")
                enabled: win.chosenEvent !== null
                Platform.MenuItem { text: qsTr("Mail"); enabled: win.chosenEvent !== null; onTriggered: win.shareChosen("mail") }
                Platform.MenuItem { text: qsTr("Messages"); enabled: win.chosenEvent !== null; onTriggered: win.shareChosen("messages") }
                Platform.MenuItem { text: qsTr("Notes"); enabled: win.chosenEvent !== null; onTriggered: win.shareChosen("notes") }
            }
            Platform.MenuSeparator { visible: win.oneEvent || win.chosenReminder }
            Platform.MenuItem {
                visible: win.oneEvent || win.chosenReminder
                text: qsTr("Delete")
                onTriggered: win.deleteChosen()
            }
        }

        Platform.Menu {
            id: dayContextMenu
            property string targetDay: ""
            property string targetTime: ""
            onAboutToShow: win.menusOpen += 1
            onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
            Platform.MenuItem {
                text: qsTr("New Event")
                enabled: dayContextMenu.targetDay !== ""
                onTriggered: win.newEvent(dayContextMenu.targetDay, dayContextMenu.targetTime)
            }
            Platform.MenuItem {
                text: qsTr("New Reminder")
                enabled: dayContextMenu.targetDay !== ""
                onTriggered: win.newReminder(dayContextMenu.targetDay, dayContextMenu.targetTime)
            }
            Platform.MenuSeparator {}
            Platform.MenuItem {
                text: qsTr("Paste")
                enabled: win.clip !== null
                onTriggered: win.pasteEvent()
            }
        }
        PublishSheet {
            id: publishSheet
            anchors.fill: parent
            window: win
            activeControls: true
            onPublished: (name, baseUrl, login, password, options) => {
                win.tell(qsTr("Publishing calendars isn’t available."),
                    qsTr("Publishing a calendar to a remote server is not supported yet. Use File ▸ Export… to save an .ics file."));
            }
        }
        PasswordSheet {
            id: passwordSheet
            anchors.fill: parent
            window: win
        }
        SubscriptionInfoSheet {
            id: subscriptionInfoSheet
            anchors.fill: parent
            window: win
        }
        CalendarPublishedSheet {
            id: calendarPublishedSheet
            anchors.fill: parent
            window: win
            onVisitRequested: (url) => App.openUrl(url)
            onMailRequested: (url) => App.shareText("mail", "Calendar Subscription", String(url || ""))
        }
        AddHolidaySheet {
            id: addHolidaySheet
            anchors.fill: parent
            window: win
        }
        ResendInvitationsSheet {
            id: resendInvitationsSheet
            anchors.fill: parent
            window: win
        }
        GroupInfoSheet {
            id: groupInfoSheet
            anchors.fill: parent
            window: win
        }
        OperationProgressSheet {
            id: operationProgressSheet
            anchors.fill: parent
            window: win
        }
        BackupRestoreSheet {
            id: backupRestoreSheet
            anchors.fill: parent
            window: win
        }
        DefaultAppSheet {
            id: defaultAppSheet
            anchors.fill: parent
            window: win
        }
        ImportProgressSheet {
            id: importProgressSheet
            anchors.fill: parent
            window: win
        }
        AddEventsSheet {
            id: addEventsSheet
            objectName: "addEventsSheet"
            anchors.fill: parent
            window: win
            activeControls: true
        }
        InspectorTimeZoneSheet {
            id: inspectorTimeZoneSheet
            anchors.fill: parent
            window: win
        }
        LocalCalendarInfoSheet {
            id: localCalendarInfoSheet
            anchors.fill: parent
            window: win
            onPublishRequested: () => {
                const nm = localCalendarInfoSheet.calendarName || localCalendarInfoSheet.headingText || "Calendar";
                localCalendarInfoSheet.dismiss();
                publishSheet.open(nm);
            }
        }
        RemindersCalendarInfoSheet {
            id: remindersCalendarInfoSheet
            anchors.fill: parent
            window: win
            onOpenRemindersRequested: App.openReminders()
        }
        // In-place Scheduled Reminder creation & editing right from Calendar.
        Rectangle {
            id: reminderSheet
            property string editKey: ""
            property string remTitle: ""
            property string remDate: ""
            property string remTime: ""
            property string remNotes: ""

            function openNew(onDay, atTime) {
                editKey = "";
                remTitle = "";
                remDate = onDay;
                remTime = atTime;
                remNotes = "";
                visible = true;
                remTitleInput.forceActiveFocus();
            }
            function openEdit(key) {
                const at = Logic.reminderAt(key);
                if (at === null)
                    return;
                const list = win.reminderLists.find(each => each.id === at.list);
                const rem = list ? list.reminders.find(each => each.uid === at.uid) : null;
                if (!rem) {
                    App.openReminders();
                    return;
                }
                editKey = key;
                remTitle = rem.title ?? "";
                remDate = rem.due?.date ?? win.today;
                remTime = rem.due?.time ?? "";
                remNotes = rem.notes ?? "";
                visible = true;
                remTitleInput.forceActiveFocus();
                remTitleInput.selectAll();
            }
            function finish(keep) {
                if (!visible)
                    return;
                visible = false;
                if (keep)
                    win.saveReminder(editKey, remTitle, remDate, remTime, remNotes);
                else
                    win.takeKeys();
            }

            anchors.fill: parent
            visible: false
            radius: win.corner
            color: Look.dim
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }
            Rectangle {
                anchors.centerIn: parent
                width: 344
                height: 236
                radius: 16
                color: Look.cardFill
                border.width: 1
                border.color: Look.formRim
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0, 0, Look.dark ? 0.55 : 0.25)
                    shadowBlur: 0.7
                    shadowVerticalOffset: 8
                }
                Column {
                    anchors { fill: parent; margins: 18 }
                    spacing: 10
                    Label {
                        text: reminderSheet.editKey !== "" ? qsTr("Edit Reminder") : qsTr("New Reminder")
                        font.pixelSize: 13
                        font.weight: 600
                        color: Look.text
                    }
                    Rectangle {
                        width: parent.width; height: 26; radius: 6
                        color: Look.field; border.width: 1; border.color: Look.fieldRim
                        TextInput {
                            id: remTitleInput
                            anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                            verticalAlignment: TextInput.AlignVCenter
                            font.family: Theme.uiFont; font.pixelSize: 13; color: Look.text; selectionColor: Theme.textHighlight; selectedTextColor: Look.text; selectByMouse: true; clip: true
                            text: reminderSheet.remTitle
                            onTextEdited: reminderSheet.remTitle = text
                            onAccepted: reminderSheet.finish(true)
                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } reminderSheet.finish(false); }
                        }
                        Label {
                            visible: remTitleInput.text === ""
                            anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                            text: qsTr("Reminder title")
                            font.pixelSize: 13; color: Look.second
                        }
                    }
                    Row {
                        width: parent.width; spacing: 8
                        Rectangle {
                            width: (parent.width - 8) * 0.56; height: 26; radius: 6
                            color: Look.field; border.width: 1; border.color: Look.fieldRim
                            TextInput {
                                anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                                verticalAlignment: TextInput.AlignVCenter
                                font.family: Theme.uiFont; font.pixelSize: 12; color: Look.text; selectionColor: Theme.textHighlight; selectedTextColor: Look.text; selectByMouse: true; clip: true
                                text: reminderSheet.remDate
                                onTextEdited: reminderSheet.remDate = text
                                onAccepted: reminderSheet.finish(true)
                                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } reminderSheet.finish(false); }
                            }
                        }
                        Rectangle {
                            width: (parent.width - 8) * 0.44; height: 26; radius: 6
                            color: Look.field; border.width: 1; border.color: Look.fieldRim
                            TextInput {
                                id: remTimeInput
                                anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                                verticalAlignment: TextInput.AlignVCenter
                                font.family: Theme.uiFont; font.pixelSize: 12; color: Look.text; selectionColor: Theme.textHighlight; selectedTextColor: Look.text; selectByMouse: true; clip: true
                                text: reminderSheet.remTime
                                onTextEdited: reminderSheet.remTime = text
                                onAccepted: reminderSheet.finish(true)
                                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } reminderSheet.finish(false); }
                            }
                            Label {
                                visible: remTimeInput.text === ""
                                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                                text: qsTr("All-day (HH:MM)")
                                font.pixelSize: 11; color: Look.second
                            }
                        }
                    }
                    Rectangle {
                        width: parent.width; height: 54; radius: 6
                        color: Look.field; border.width: 1; border.color: Look.fieldRim
                        clip: true
                        TextEdit {
                            id: remNotesEdit
                            anchors { fill: parent; margins: 6 }
                            wrapMode: TextEdit.Wrap
                            font.family: Theme.uiFont; font.pixelSize: 12; color: Look.text
                            selectionColor: Theme.textHighlight; selectedTextColor: Look.text; selectByMouse: true
                            text: reminderSheet.remNotes
                            onTextChanged: if (activeFocus) reminderSheet.remNotes = text
                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } reminderSheet.finish(false); }
                        }
                        Label {
                            visible: remNotesEdit.text === ""
                            anchors { left: parent.left; leftMargin: 8; top: parent.top; topMargin: 6 }
                            text: qsTr("Notes")
                            font.pixelSize: 12; color: Look.second
                        }
                    }
                    Item {
                        width: parent.width; height: 28
                        PushButton {
                            visible: reminderSheet.editKey !== ""
                            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                            text: qsTr("Open in Reminders")
                            onClicked: {
                                reminderSheet.visible = false;
                                App.openReminders();
                            }
                        }
                        Row {
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            spacing: 8
                            PushButton {
                                text: qsTr("Cancel")
                                onClicked: reminderSheet.finish(false)
                            }
                            PushButton {
                                text: reminderSheet.editKey !== "" ? qsTr("Save") : qsTr("Add")
                                primary: true
                                onClicked: reminderSheet.finish(true)
                            }
                        }
                    }
                }
            }
        }
        // Go to Date: a day asked for on a card.
        Rectangle {
            id: dateSheet
            property string wanted: ""
            function ask(from) {
                wanted = from;
                visible = true;
                dateField.at = 0;
                dateField.forceActiveFocus();
            }
            function finish(keep) {
                if (!visible)
                    return;
                visible = false;
                if (keep)
                    win.goTo(wanted);
                win.takeKeys();
            }
            anchors.fill: parent
            visible: false
            radius: win.corner
            color: Look.dim
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }
            Rectangle {
                id: dateCard
                anchors.centerIn: parent
                width: 288
                height: 126
                radius: 16
                color: Look.cardFill
                border.width: 1
                border.color: Look.formRim
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: "black"
                    shadowOpacity: 0.3
                    shadowBlur: 1
                    shadowVerticalOffset: 8
                    blurMax: 48
                }
                Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dateSheet.finish(false); }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dateSheet.finish(true); }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dateSheet.finish(true); }
                Image {
                    anchors.left: parent.left
                    anchors.leftMargin: 24
                    y: 18
                    width: 64
                    height: 64
                    sourceSize: Qt.size(128, 128)
                    source: App.calendarIcon
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 103
                    y: 17
                    text: qsTr("Go to date")
                    font.pixelSize: 13
                    font.weight: 700
                    color: Look.text
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 103
                    y: 43
                    text: qsTr("Date:")
                    font.pixelSize: 13
                    color: Look.text
                }
                StepField {
                    id: dateField
                    anchors.left: parent.left
                    anchors.leftMargin: 141.5
                    y: 38.5
                    width: 91.5
                    height: 25
                    radius: 6
                    textSize: 13
                    plainSlash: true
                    kind: "date"
                    value: dateSheet.wanted
                    onEdited: (value) => dateSheet.wanted = value
                }
                Rectangle {
                    id: dateStepper
                    anchors.left: parent.left
                    anchors.leftMargin: 236
                    y: 39
                    width: 20
                    height: 24
                    radius: 6
                    color: Look.dark ? "#363636" : "#efefef"
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 2
                        anchors.right: parent.right
                        anchors.rightMargin: 2
                        y: 12
                        height: 0.5
                        color: Look.dark ? "#5b5b5b" : "#d5d5d5"
                    }
                    Canvas {
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d");
                            if (!ctx) return;
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = Look.dark ? "#c4c4c4" : "#444444";
                            ctx.lineWidth = 1.4;
                            ctx.lineCap = "round";
                            ctx.lineJoin = "round";
                            ctx.beginPath();
                            ctx.moveTo(6.5, 8.2); ctx.lineTo(10, 4.7); ctx.lineTo(13.5, 8.2);
                            ctx.moveTo(6.5, 15.8); ctx.lineTo(10, 19.3); ctx.lineTo(13.5, 15.8);
                            ctx.stroke();
                        }
                    }
                    MouseArea {
                        anchors { left: parent.left; right: parent.right; top: parent.top }
                        height: 12
                        onClicked: { dateField.forceActiveFocus(); dateField.step(1); }
                    }
                    MouseArea {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                        height: 12
                        onClicked: { dateField.forceActiveFocus(); dateField.step(-1); }
                    }
                }
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 112
                    y: 83
                    spacing: 12
                    PushButton { text: qsTr("Cancel"); width: 72; height: 24; onClicked: dateSheet.finish(false) }
                    PushButton { text: qsTr("Show"); width: 72; height: 24; primary: true; onClicked: dateSheet.finish(true) }
                }
            }
        }
        Rectangle {
            id: calSaveErrorBanner
            objectName: "calSaveErrorBanner"
            visible: win.saveErrorText !== ""
            z: 95
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            width: Math.min(parent.width - 32, calSaveErrorRow.implicitWidth + 24)
            height: 32
            radius: 10
            clip: true
            color: Look.dark ? "#542222" : "#fdecec"
            border.width: 0.75
            border.color: Look.dark ? "#a84444" : "#d98282"
            Row {
                id: calSaveErrorRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "calSaveErrorLabel"
                    width: Math.min(implicitWidth, Math.max(80, calSaveErrorBanner.parent.width - 120))
                    elide: Text.ElideMiddle
                    text: win.saveErrorText
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Look.dark ? "#ffdede" : "#8a1c1c"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
                Text {
                    text: qsTr("Dismiss")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Look.dark ? "#ffb4b4" : "#a82424"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.saveErrorText = ""
                    }
                }
            }
        }
        Alert {
            id: alert
            anchors.fill: parent
            window: win
        }

        // The window's rim, over everything.
        Rectangle {
            anchors.fill: parent
            radius: win.corner
            color: "transparent"
            border.width: 0.5
            border.color: Look.rim
        }

        DropArea {
            anchors.fill: parent
            keys: ["text/uri-list", "application/x-ambrosia-uri-list"]
            function dropFileUrls(ev) {
                const out = [];
                const raw = ev.urls;
                if (raw && raw.length > 0) {
                    for (let i = 0; i < raw.length; ++i) out.push(String(raw[i] || ""));
                }
                if (out.length === 0 && typeof ev.getDataAsString === "function") {
                    const rawList = String(ev.getDataAsString("text/uri-list") || ev.getDataAsString("application/x-ambrosia-uri-list") || "");
                    const lines = rawList.split(/\r?\n/);
                    for (let i = 0; i < lines.length; ++i) {
                        const s = lines[i].trim();
                        if (s !== "" && !s.startsWith("#")) out.push(s);
                    }
                }
                return out;
            }
            onEntered: function(drag) {
                const fmts = drag.formats || [];
                const hasUri = drag.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                if (!hasUri) { drag.accepted = false; return; }
                const urls = drag.urls || [];
                drag.accepted = urls.length === 0 || urls.some(u => {
                    const s = String(u).toLowerCase();
                    return s.startsWith("file://") && (s.endsWith(".ics") || s.endsWith(".icbu"));
                });
            }
            onDropped: function(drop) {
                const fmts = drop.formats || [];
                const hasUri = drop.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                if (!hasUri) return;
                const batch = [];
                const urls = dropFileUrls(drop);
                for (let i = 0; i < urls.length; ++i) {
                    const u = urls[i];
                    const s = String(u || "").toLowerCase();
                    if (!s.startsWith("file://")) continue;
                    if (s.endsWith(".icbu")) {
                        const archived = App.readArchive(u);
                        if (Array.isArray(archived)) {
                            for (let k = 0; k < archived.length; ++k)
                                if (archived[k] && archived[k].text !== undefined)
                                    batch.push(archived[k]);
                        }
                    } else if (s.endsWith(".ics")) {
                        const one = App.readFile(u);
                        if (one && (one.text !== undefined || one.error !== undefined))
                            batch.push(one);
                    }
                }
                if (batch.length > 0) {
                    win.takeIn(batch);
                    drop.acceptProposedAction();
                }
            }
        }

        // Resizing by the edges and corners.
        Repeater {
            model: win.maximized ? [] : [
                { edges: Qt.LeftEdge, x: 0, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.RightEdge, x: -5, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.TopEdge, x: 8, y: 0, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.BottomEdge, x: 8, y: -5, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.TopEdge | Qt.LeftEdge, x: 0, y: 0, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
                { edges: Qt.TopEdge | Qt.RightEdge, x: -10, y: 0, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.LeftEdge, x: 0, y: -10, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.RightEdge, x: -10, y: -10, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
            ]
            Item {
                required property var modelData
                x: modelData.x < 0 ? frame.width + modelData.x : modelData.x
                y: modelData.y < 0 ? frame.height + modelData.y : modelData.y
                width: modelData.w < 0 ? frame.width + modelData.w : modelData.w
                height: modelData.h < 0 ? frame.height + modelData.h : modelData.h
                HoverHandler { cursorShape: parent.modelData.shape }
                DragHandler {
                    target: null
                    onActiveChanged: if (active) win.startSystemResize(parent.modelData.edges)
                }
            }
        }
    }
}
