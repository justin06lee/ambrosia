import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Ambrosia
import Reminders
import "reminders.mjs" as Logic

// Reminders' window, laid out as macOS 27's (Look.qml): down its left side
// the smart lists as tiles and the lists under them, beside it the chosen
// one's reminders under its name, under a bar 52 tall. Frameless: it draws
// its own corners and lights (KWin draws the shadow; App.decorate asks for
// it) and is moved by its bar and resized by its edges. Store keeps the
// files, one for each list; what a file says and what a view lists is
// reminders.mjs's. Every change is written as it is made, and can be
// undone: what the changed lists' files said before is kept.
Window {
    id: win

    // The lists as reminders.mjs reads them; what each one's file said
    // when last read or written (by its name); a number that goes up with
    // every change (the lists are changed in place).
    property var lists: []
    property var known: ({})
    property int revision: 0
    // What is shown: a smart list's key, or "list:" and a list's name on
    // disk. The chosen reminder's key, the one whose title is being
    // typed, the one whose info card is open.
    property string view: "today"
    property string chosen: ""
    // Every reminder chosen (the one above among them: the last chosen),
    // and the one a range is taken from.
    property var picked: []
    property string anchor: ""
    // The reminders whose subtasks are put away (their keys), and collapsed section keys ("listId/secId").
    property var folded: []
    property var collapsedSections: []
    property string editingSection: ""
    // Rows are being dragged (ListPane): the files aren't read meanwhile.
    // The sidebar's list they are over.
    property bool dragging: false
    property string dropList: ""
    property string dropSmart: ""
    property string renamingTag: ""
    property string editing: ""
    property string draft: ""
    property string draftNotes: ""
    property string info: ""
    // Just ticked: shown a moment longer.
    property var keep: []
    property string query: ""
    readonly property bool searching: query.trim() !== ""
    property bool sidebarShown: true
    property real sidebarWidth: Look.sidebarWidth
    // The list or group whose name is being changed in the sidebar.
    property string renaming: ""
    property string renamingGroup: ""
    property var collapsedGroups: ({})
    readonly property var groups: Logic.parseGroups(Prefs.groupsJson)
    readonly property var customSmartLists: Logic.parseSmartLists(Prefs.customSmartListsJson)
    function customSmartCount(def) {
        revision;
        return Logic.countCustomSmartList(lists, def, now);
    }
    function newSmartList() {
        commitEdit();
        listSheet.makeSmart();
    }
    function newSmartListFromTags(tagList) {
        commitEdit();
        listSheet.makeSmartFromTags(tagList);
    }
    function editSmartList(id) {
        const def = customSmartLists.find(s => s.id === id);
        if (def) listSheet.editSmart(def);
    }
    function addCustomSmartList(spec) {
        const id = "sm-" + Date.now() + "-" + Math.floor(Math.random() * 10000);
        const next = customSmartLists.concat([Object.assign({ id: id }, spec)]);
        Prefs.customSmartListsJson = Logic.saveSmartLists(next);
        show("smart:" + id);
    }
    function updateCustomSmartList(id, spec) {
        const next = customSmartLists.map(s => s.id === id ? Object.assign({ id: id }, spec) : s);
        Prefs.customSmartListsJson = Logic.saveSmartLists(next);
        ++revision;
    }
    function deleteCustomSmartList(id) {
        const next = customSmartLists.filter(s => s.id !== id);
        Prefs.customSmartListsJson = Logic.saveSmartLists(next);
        if (view === "smart:" + id)
            show("all");
    }
    readonly property var sidebarRows: {
        revision;
        return Logic.sidebarRows(lists, groups, collapsedGroups, tally.lists);
    }
    // Now, for what is due and late: looked at again each while.
    property double now: Date.now()
    // What can be undone and done again: for each, what the lists it
    // changed said before ({ before: { name: text or null }, fresh }).
    property var undone: []
    property var redone: []
    readonly property string undoLabel: undone.length > 0 ? String(undone[undone.length - 1].label ?? "") : ""
    readonly property string redoLabel: redone.length > 0 ? String(redone[redone.length - 1].label ?? "") : ""

    readonly property var order: { if (!ready) return []; revision; return Logic.sorted(lists); }
    readonly property var tally: { if (!ready) return { today: 0, scheduled: 0, all: 0, flagged: 0, completed: 0, lists: Object.create(null) }; revision; return Logic.counts(lists, now); }
    // (The Settings window's pop-up lists them.)
    onOrderChanged: if (ready) Prefs.listNames = order.map(list => ({ text: list.name, value: list.id }))
    readonly property var smartShown: Logic.smart.filter(each => Prefs.shows(each.key))
    // Every tag there is, and the active tag filter (single, multi-tag Any/All, or "*": all).
    readonly property var tags: { if (!ready) return []; revision; return Logic.allTags(lists); }
    readonly property var tagFilter: Logic.parseTagView(view)
    readonly property var selectedTags: {
        if (!tagFilter.isTag || tagFilter.all)
            return [];
        return tagFilter.tags.map(t => tags.find(each => each.toLowerCase() === t.toLowerCase()) ?? "").filter(t => t !== "");
    }
    readonly property string tagMatchMode: tagFilter.mode
    readonly property string tagShown: view === "tags" ? "*" : selectedTags.length > 0 ? selectedTags[0] : ""
    readonly property var parts: {
        if (!ready)
            return [];
        revision;
        const shortDateCache = Object.create(null);
        return Logic.sections(lists, view, now, {
            sort: Prefs.sortBy, showCompleted: Prefs.showCompleted, groupByTime: Prefs.groupByTime, query: query, keep: keep,
            folded: folded, collapsedSections: collapsedSections, hour24: App.hour24,
            shortDate: (day) => (day in shortDateCache) ? shortDateCache[day] : (shortDateCache[day] = App.shortDate(day)),
            customSmartLists: customSmartLists,
        });
    }
    // The headings and rows one under another, each with where it stands
    // and how tall it is: a row is taller by each line under its title,
    // and the one being typed has room for its notes.
    readonly property var flat: {
        const out = [];
        let y = 0;
        for (const part of parts) {
            if (part.title !== "") {
                if (out.length > 0 && out[out.length - 1].kind === "row")
                    y += 8;
                out.push({
                    kind: "heading",
                    key: "h:" + part.key,
                    sectionId: part.sectionId ?? "",
                    collapsible: !!part.collapsible,
                    collapsed: !!part.collapsed,
                    count: part.count ?? 0,
                    title: part.title,
                    color: part.color,
                    y: y,
                    height: Look.section,
                });
                y += Look.section;
            }
            for (const row of part.rows) {
                const lines = (row.key === editing || row.note !== "" ? 1 : 0) + (row.info !== "" || row.tags !== "" || row.url !== "" ? 1 : 0);
                const height = lines === 0 ? Look.row : Look.rowLineY + Look.rowLine * lines + 7;
                out.push(Object.assign({ kind: "row", y: y, height: height }, row));
                y += height;
            }
        }
        return out;
    }
    readonly property real flatHeight: flat.length === 0 ? 0 : flat[flat.length - 1].y + flat[flat.length - 1].height
    readonly property var rowKeys: flat.filter(each => each.kind === "row").map(each => each.key)
    readonly property var chosenRow: rowOf(chosen)
    // The chosen ones, in the order shown.
    readonly property var targets: picked.length < 2 ? picked : rowKeys.filter(key => picked.includes(key))
    // Subtasks stand under their parents here: in a list and in All.
    readonly property bool tree: !searching && (view.startsWith("list:") || view.startsWith("group:") || view === "all")
    readonly property bool canIndent: tree && targets.some(key => indentUnder(key) !== "")
    readonly property bool canOutdent: tree && targets.some(key => (rowOf(key)?.depth ?? 0) === 1)
    readonly property var currentList: { revision; return view.startsWith("list:") ? listOf(view.slice(5)) : null; }
    readonly property var currentGroup: {
        if (!view.startsWith("group:"))
            return null;
        const gid = view.slice(6);
        return groups.find(g => g.id === gid) ?? null;
    }
    readonly property var currentSmart: Logic.smart.find(each => each.key === view) ?? null
    readonly property var currentCustomSmart: view.startsWith("smart:") ? (customSmartLists.find(s => s.id === view.slice(6)) ?? null) : null
    // (With every change: a list is changed in place.)
    readonly property string viewTitle: {
        revision;
        return searching ? "Search"
             : currentList !== null ? currentList.name
             : currentCustomSmart !== null ? currentCustomSmart.name
             : currentGroup !== null ? currentGroup.name
             : tagShown === "*" ? "All Tags"
             : selectedTags.length > 0 ? selectedTags.map(t => "#" + t).join(", ")
             : currentSmart?.name ?? "";
    }
    readonly property string viewColor: { revision; return searching ? "" : currentList !== null ? currentList.color : currentCustomSmart !== null ? currentCustomSmart.color : currentSmart?.color ?? ""; }
    // A reminder can be made here: not among what is done or found.
    readonly property bool canAdd: !searching && view !== "completed" && lists.length > 0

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
    readonly property real paneX: sidebarShown ? sidebarWidth : 0
    property double lastLoadedAt: 0
    onActiveChanged: {
        if (active) {
            menusOpen = 0;
            const t = Date.now();
            if (t - lastLoadedAt >= 500) {
                now = t;
                sync();
            }
        }
    }

    function listOf(id) {
        return lists.find(each => each.id === id) ?? null;
    }
    function find(key) {
        return Logic.locate(lists, key);
    }
    function rowOf(key) {
        return key === "" ? null : flat.find(each => each.kind === "row" && each.key === key) ?? null;
    }

    // ---- the files ----

    // Reads everything kept. With nothing there, a first list is made.
    function load() {
        const made = [], said = {};
        for (const file of Array.from(Store.read())) {
            made.push(Logic.parseList(file.text, file.id, file.stamp));
            said[file.id] = file.text;
        }
        if (made.length === 0) {
            const first = Logic.freshList("reminders", "Reminders", Logic.blue, 0);
            const text = Logic.writeList(first);
            if (Store.write(first.id, text)) {
                made.push(first);
                said[first.id] = text;
            }
        }
        lists = made;
        known = said;
        lastLoadedAt = Date.now();
        if (ready) {
            ++revision;
            settle();
        }
    }
    // The files changed (another program's doing, or this one's own):
    // read again only if one says something else than is known. Not while
    // a title is being typed: when that ends.
    property bool stale: false
    function sync() {
        if (editing !== "" || dragging) {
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
        saveErrorText = String(msg || qsTr("Couldn’t save reminders."));
        remSaveErrorTimer.restart();
    }
    Timer {
        id: remSaveErrorTimer
        interval: 8000
        onTriggered: win.saveErrorText = ""
    }
    function save(list, beforeMap) {
        const text = Logic.writeList(list);
        const base = known[list.id] === undefined ? null : known[list.id];
        if (base === text)
            return true;
        let toWrite = text;
        let mergedFrom = null;
        const diskEntry = Array.from(Store.read()).find(each => each.id === list.id);
        const diskText = diskEntry ? diskEntry.text : null;
        if (diskText !== base) {
            if (base === null) {
                reportSaveError(qsTr("Couldn’t save list “%1”: another list with that name already exists.").arg(list.name || list.id));
                return false;
            }
            const res = Logic.listApplyDiff(diskText, list.id, text, base, Date.now());
            if (res.status !== "ok" || typeof res.text !== "string") {
                reportSaveError(qsTr("Couldn’t save list “%1”: it was changed elsewhere.").arg(list.name || list.id));
                return false;
            }
            toWrite = res.text;
            mergedFrom = diskText;
        }
        if (!Store.write(list.id, toWrite)) {
            console.warn("Reminders: couldn’t write the list", list.id);
            reportSaveError(qsTr("Couldn’t save list “%1”. Check disk space and permissions.").arg(list.name || list.id));
            return false;
        }
        known[list.id] = toWrite;
        if (mergedFrom !== null) {
            if (beforeMap && list.id in beforeMap)
                beforeMap[list.id] = mergedFrom;
            const parsed = Logic.parseList(toWrite, list.id, Date.now());
            lists = lists.map(each => each.id === list.id ? parsed : each);
        }
        return true;
    }
    function refresh() {
        lists = lists.slice();
        ++revision;
        settle();
    }
    // What is shown and chosen is always something there is.
    function settle() {
        const tv = Logic.parseTagView(view);
        if (tv.isTag && !tv.all) {
            const alive = tv.tags.map(t => tags.find(each => each.toLowerCase() === t.toLowerCase()) ?? "").filter(t => t !== "");
            if (alive.length > 0 && alive.length !== tv.tags.length)
                view = Logic.formatTagView(alive, tv.mode);
        }
        const gone = view.startsWith("list:") ? listOf(view.slice(5)) === null
                   : view === "tags" ? tags.length === 0 : tv.isTag ? selectedTags.length === 0 : !Prefs.shows(view);
        if (gone)
            view = smartShown.length > 0 ? smartShown[0].key : order.length > 0 ? "list:" + order[0].id : "all";
        const left = picked.filter(key => rowKeys.includes(key));
        if (left.length !== picked.length)
            picked = left;
        if (chosen !== "" && !rowKeys.includes(chosen))
            chosen = left.length > 0 ? left[left.length - 1] : "";
        if (info !== "" && !rowKeys.includes(info))
            info = "";
        if (editing !== "" && !rowKeys.includes(editing))
            editing = "";
    }

    // ---- changes, each undone as one ----

    // `deed` changes the lists named (in place, or `lists` itself); they
    // are written, and what they said before is kept for Undo. `fresh` is
    // the key of a reminder just made with nothing in it yet.
    function change(ids, deed, fresh, label) {
        const before = {};
        for (const id of ids)
            before[id] = known[id] === undefined ? null : known[id];
        if (!amend(ids, deed, before))
            return false;
        // (Nothing changed: nothing to undo.)
        if (ids.every(id => (known[id] === undefined ? null : known[id]) === before[id]))
            return true;
        const after = {};
        for (const id of ids)
            after[id] = known[id] === undefined ? null : known[id];
        undone = undone.concat([{ before: before, after: after, fresh: fresh ?? "", label: label || "" }]).slice(-60);
        redone = [];
        return true;
    }
    function unique(ids) {
        return ids.filter((id, index) => ids.indexOf(id) === index);
    }
    // Write lists that gain reminders (or are newly created) BEFORE lists
    // that lose reminders (or are removed) so a crash between two Store.write
    // calls never loses a reminder during a cross-list move or undo.
    function crashSafeWriteOrder(ids, beforeTexts, afterCountFn) {
        const countTodos = (ics) => {
            if (typeof ics !== "string" || ics === "") return 0;
            const m = ics.match(/BEGIN:VTODO/g);
            return m ? m.length : 0;
        };
        return ids.slice().sort((a, b) => {
            const afterA = afterCountFn(a);
            const afterB = afterCountFn(b);
            const isRemA = afterA < 0 ? 1 : 0;
            const isRemB = afterB < 0 ? 1 : 0;
            if (isRemA !== isRemB) return isRemA - isRemB;
            const deltaA = afterA - countTodos(beforeTexts[a]);
            const deltaB = afterB - countTodos(beforeTexts[b]);
            return deltaB - deltaA;
        });
    }

    // The same with nothing kept: a part of the change before it.
    function amend(ids, deed, beforeSnapshot) {
        const before = beforeSnapshot || {};
        if (!beforeSnapshot) {
            for (const id of ids)
                before[id] = known[id] === undefined ? null : known[id];
        }
        deed();
        const ordered = crashSafeWriteOrder(ids, before, (id) => {
            const l = listOf(id);
            return l === null ? -1 : (l.reminders ? l.reminders.length : 0);
        });
        let ok = true;
        const written = [];
        for (const id of ordered) {
            const list = listOf(id);
            if (list !== null) {
                if (!save(list, before)) {
                    ok = false;
                    break;
                }
                written.push(id);
            } else {
                const diskEntry = Array.from(Store.read()).find(each => each.id === id);
                const diskText = diskEntry ? diskEntry.text : null;
                if (diskText !== null && diskText !== before[id]) {
                    reportSaveError(qsTr("Couldn’t remove list “%1”: it was changed elsewhere.").arg(id));
                    known[id] = diskText;
                    before[id] = diskText;
                    ok = false;
                    break;
                }
                if (!Store.remove(id)) {
                    reportSaveError(qsTr("Couldn’t remove list “%1”. Check permissions.").arg(id));
                    ok = false;
                    break;
                }
                delete known[id];
                written.push(id);
            }
        }
        if (!ok) {
            let next = lists.slice();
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
                    next.push(Logic.parseList(prev, id, Date.now()));
                }
            }
            lists = next;
            refresh();
            return false;
        }
        refresh();
        return true;
    }
    // The lists put back as they were said; what they said until now is
    // given back, to undo that in turn. Atomic across multiple lists.
    function restore(entry) {
        const ids = Object.keys(entry.before);
        const diskById = {};
        for (const file of Array.from(Store.read()))
            diskById[file.id] = file.text;
        const inverse = {};
        for (const id of ids)
            inverse[id] = Object.prototype.hasOwnProperty.call(diskById, id) ? diskById[id] : null;
        const targets = {};
        const nowTs = Date.now();
        for (const id of ids) {
            if (entry.after !== undefined) {
                const diff = Logic.listApplyDiff(inverse[id], id, entry.before[id], entry.after[id], nowTs);
                if (diff.status === "conflict") {
                    reportSaveError(qsTr("Couldn’t undo: this reminder or list was changed elsewhere."));
                    return { kind: "conflict" };
                }
                targets[id] = diff.text;
            } else {
                const memBase = known[id] === undefined ? null : known[id];
                if (inverse[id] !== memBase) {
                    reportSaveError(qsTr("Couldn’t undo: this reminder or list was changed elsewhere."));
                    return { kind: "conflict" };
                }
                targets[id] = entry.before[id];
            }
        }
        const ordered = crashSafeWriteOrder(ids, inverse, (id) => {
            const t = targets[id];
            if (t === null || t === undefined) return -1;
            const m = String(t).match(/BEGIN:VTODO/g);
            return m ? m.length : 0;
        });
        let ok = true;
        const written = [];
        for (const id of ordered) {
            const text = targets[id];
            if (text === null) {
                if (!Store.remove(id)) {
                    reportSaveError(qsTr("Couldn’t remove list “%1” while undoing. Check permissions.").arg(id));
                    ok = false;
                    break;
                }
                delete known[id];
                written.push(id);
            } else {
                if (!Store.write(id, text)) {
                    reportSaveError(qsTr("Couldn’t restore list “%1”. Check disk space and permissions.").arg(id));
                    ok = false;
                    break;
                }
                known[id] = text;
                written.push(id);
            }
        }
        let next = lists.slice();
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
                    next.push(Logic.parseList(prev, id, nowTs));
                }
            }
            lists = next;
            ++revision;
            settle();
            return null;
        }
        for (const id of ids) {
            const text = targets[id];
            next = next.filter(each => each.id !== id);
            if (text !== null)
                next.push(Logic.parseList(text, id, nowTs));
        }
        lists = next;
        ++revision;
        settle();
        return { before: inverse, after: targets, fresh: "", label: entry.label || "" };
    }
    function undo() {
        commitEdit();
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
        commitEdit();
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

    // ---- reminders ----

    function show(next) {
        if (next === view && !searching)
            return;
        commitEdit();
        query = "";
        keep = [];
        chosen = "";
        info = "";
        view = next;
        settle();
    }
    function choose(key) {
        if (editing !== "" && editing !== key)
            commitEdit();
        const next = rowKeys.includes(key) ? key : "";
        picked = next === "" ? [] : [next];
        chosen = next;
        anchor = next;
        if (info !== "" && info !== chosen)
            info = "";
    }
    // One more chosen or one fewer ("toggle": a click with Command), or
    // all from where the choosing started to here ("range": with Shift).
    function pick(key, how) {
        commitEdit();
        if (!rowKeys.includes(key))
            return;
        info = "";
        if (how === "range" && rowKeys.includes(anchor)) {
            const from = rowKeys.indexOf(anchor), to = rowKeys.indexOf(key);
            picked = rowKeys.slice(Math.min(from, to), Math.max(from, to) + 1);
            chosen = key;
        } else if (how === "toggle" && picked.includes(key)) {
            const rest = picked.filter(each => each !== key);
            picked = rest;
            chosen = rest.length > 0 ? rest[rest.length - 1] : "";
            anchor = key;
        } else if (how === "toggle") {
            picked = picked.concat([key]);
            chosen = key;
            anchor = key;
        } else {
            choose(key);
        }
    }
    // (Chosen by itself, as where a reminder is made: it alone.)
    onChosenChanged: {
        if (chosen === "") {
            if (picked.length > 0)
                picked = [];
        } else if (!picked.includes(chosen)) {
            picked = [chosen];
            anchor = chosen;
        }
    }
    function selectAll() {
        commitEdit();
        if (rowKeys.length === 0)
            return;
        info = "";
        picked = rowKeys.slice();
        if (!picked.includes(chosen))
            chosen = picked[0];
        anchor = picked[0];
    }
    function step(by, extend) {
        if (rowKeys.length === 0)
            return;
        const at = rowKeys.indexOf(chosen);
        const next = rowKeys[at < 0 ? (by > 0 ? 0 : rowKeys.length - 1) : Math.max(0, Math.min(rowKeys.length - 1, at + by))];
        if (extend && at >= 0)
            pick(next, "range");
        else
            choose(next);
        activePane.reveal(chosen);
    }

    // A new reminder, its title to be typed: after the one named (or, in
    // a list, the chosen one), else at the list's end. In a smart list it
    // goes to the list the Settings name.
    function newReminder(after, sectionId) {
        const afterKey = typeof after === "string" ? after : "";
        const targetSec = typeof sectionId === "string" ? sectionId : "";
        commitEdit();
        if (!canAdd)
            return;
        const beside = find(afterKey !== "" ? afterKey : chosen);
        let list = null;
        if (currentList !== null)
            list = currentList;
        else if (beside !== null && (afterKey !== "" || view === "all"))
            list = beside.list;
        else
            list = listOf(Prefs.defaultList) ?? order[0] ?? null;
        if (list === null)
            return;
        const fresh = Logic.freshReminder(Date.now(), Logic.startFor(view, now));
        if (currentCustomSmart !== null) {
            if (currentCustomSmart.tags && currentCustomSmart.tags.length > 0)
                fresh.tags = Logic.cleanTags(fresh.tags.concat(currentCustomSmart.tags));
            if (currentCustomSmart.flaggedOnly)
                fresh.flagged = true;
            if (currentCustomSmart.priority && currentCustomSmart.priority !== "any" && currentCustomSmart.priority !== "none")
                fresh.priority = currentCustomSmart.priority === "high" ? 1 : currentCustomSmart.priority === "medium" ? 5 : 9;
            if ((currentCustomSmart.dateFilter === "today" || currentCustomSmart.dateFilter === "scheduled") && fresh.due === null)
                fresh.due = { date: Logic.dayOf(now), time: "" };
        }
        if (targetSec !== "")
            fresh.section = targetSec;
        else if (beside !== null && beside.list === list && beside.reminder.section)
            fresh.section = beside.reminder.section;
        // (After a subtask: one more under the same reminder.)
        const besideRow = beside === null ? null : rowOf(Logic.keyOf(beside.list, beside.reminder));
        if (besideRow !== null && beside.list === list && besideRow.depth === 1)
            fresh.parent = besideRow.parent;
        const key = Logic.keyOf(list, fresh);
        if (!change([list.id], () => Logic.insert(list, fresh, targetSec === "" && beside !== null && beside.list === list ? beside.reminder.uid : ""), key, "New Reminder"))
            return;
        chosen = key;
        info = "";
        draft = "";
        draftNotes = "";
        skipAutoDate = false;
        editSaveFailed = false;
        editing = key;
        activePane.reveal(key);
    }
    property bool skipAutoDate: false
    property bool editSaveFailed: false
    property bool closingForSure: false
    readonly property bool alertOpen: alert.visible

    function startEdit(key) {
        if (editing === key)
            return;
        commitEdit();
        if (editing !== "" && editSaveFailed)
            return;
        const at = find(key);
        if (at === null || !rowKeys.includes(key))
            return;
        chosen = key;
        info = "";
        draft = at.reminder.title;
        draftNotes = at.reminder.notes;
        skipAutoDate = false;
        editSaveFailed = false;
        editing = key;
    }
    function discardEdit() {
        editSaveFailed = false;
        editing = "";
        draft = "";
        draftNotes = "";
        if (stale)
            sync();
    }
    function askDiscardEditChanges(onDiscard) {
        alert.ask(
            qsTr("Changes to this reminder could not be saved."),
            qsTr("Check that the Reminders folder is writable and has free space. You can keep editing or discard your unsaved changes."),
            [
                { text: qsTr("Keep Editing"), role: "cancel", primary: true, cancel: true },
                { text: qsTr("Discard Changes"), role: "discard", discard: true }
            ],
            (role) => {
                if (role === "discard") {
                    discardEdit();
                    if (onDiscard)
                        onDiscard();
                }
            });
    }
    // What was typed is kept; a reminder left with no title goes. Says
    // the reminder's key, or nothing when it went (or save failed — in
    // which case `editing`, `draft` and `editSaveFailed` are preserved).
    function commitEdit() {
        if (editing === "")
            return "";
        const key = editing;
        const at = find(key);
        let kept = "";
        if (at !== null) {
            // (Words typed with a # before them are its tags; dates/times/recurrences are extracted if not already due.)
            const typed = Logic.takeTags(draft);
            const dated = (!skipAutoDate && at.reminder.due === null) ? Logic.takeDate(typed.title, now) : { title: typed.title, due: null };
            const title = dated.title, notes = draftNotes.trim();
            const top = undone.length > 0 ? undone[undone.length - 1] : null;
            const fresh = top !== null && top.fresh === key;
            if (title === "") {
                if (!drop(key)) {
                    editSaveFailed = true;
                    return "";
                }
            } else {
                if (title !== at.reminder.title || notes !== at.reminder.notes || typed.tags.length > 0 || dated.due !== null) {
                    const deed = () => {
                        at.reminder.title = title;
                        at.reminder.notes = notes;
                        at.reminder.tags = Logic.cleanTags(at.reminder.tags.concat(typed.tags));
                        if (dated.due !== null) {
                            at.reminder.due = dated.due;
                            if (dated.repeat && at.reminder.repeat === "none") {
                                Logic.setRepeat(at.reminder, dated.repeat);
                                if (dated.rule)
                                    at.reminder.rule = dated.rule;
                            }
                        }
                        if (at.list.listType === "groceries" && at.reminder.parent === "") {
                            const aisle = Logic.groceryCategory(title);
                            if (aisle !== "") {
                                const sec = Logic.ensureSection(at.list, aisle, Date.now());
                                if (sec)
                                    at.reminder.section = sec.id;
                            }
                        }
                        Logic.touch(at.reminder, Date.now());
                    };
                    // (One just made: making it and naming it are one.)
                    const ok = fresh ? amend([at.list.id], deed) : change([at.list.id], deed, "", "Edit Reminder");
                    if (!ok) {
                        editSaveFailed = true;
                        return "";
                    }
                    if (fresh && top.after !== undefined)
                        top.after[at.list.id] = known[at.list.id] === undefined ? null : known[at.list.id];
                }
                kept = key;
                if (fresh)
                    top.fresh = "";
            }
        }
        editing = "";
        editSaveFailed = false;
        if (stale)
            sync();
        return kept;
    }
    // A reminder removed; one just made and never named, without a trace.
    function setListType(kind) {
        const list = currentList;
        if (list === null)
            return;
        const next = kind === "groceries" ? "groceries" : "standard";
        if (list.listType === next)
            return;
        change([list.id], () => {
            list.listType = next;
            if (next === "groceries")
                Logic.categorizeGroceries(list, Date.now());
        });
    }
    function categorizeCurrentGroceries() {
        const list = currentList;
        if (list === null)
            return;
        change([list.id], () => {
            Logic.categorizeGroceries(list, Date.now());
        });
    }
    function drop(key) {
        const at = find(key);
        if (at === null)
            return true;
        const top = undone.length > 0 ? undone[undone.length - 1] : null;
        if (top !== null && top.fresh === key) {
            if (!amend([at.list.id], () => Logic.remove(at.list, at.reminder.uid)))
                return false;
            undone = undone.slice(0, -1);
            return true;
        }
        return change([at.list.id], () => Logic.removeWith(at.list, at.reminder.uid), "", "Delete Reminder");
    }
    // The chosen ones go, each with what is under it: asked first where
    // that takes subtasks not chosen themselves.
    function deleteChosen() {
        const keys = targets.slice();
        if (keys.length === 0)
            return;
        const found = keys.map(key => find(key)).filter(at => at !== null);
        const more = found.some(at => Logic.subtasks(at.list, at.reminder.uid).some(kid => !keys.includes(Logic.keyOf(at.list, kid))));
        const go = () => {
            if (keys.includes(editing))
                editing = "";
            const last = rowKeys.indexOf(keys[keys.length - 1]);
            const next = rowKeys.slice(last + 1).find(key => !keys.includes(key)) ?? rowKeys.slice(0, Math.max(0, last)).reverse().find(key => !keys.includes(key)) ?? "";
            if (keys.length === 1)
                drop(keys[0]);
            else
                change(unique(found.map(at => at.list.id)), () => found.forEach(at => Logic.removeWith(at.list, at.reminder.uid)), "", "Delete Reminders");
            choose(next);
            activePane.take();
        };
        if (!more) {
            go();
            return;
        }
        alert.ask(keys.length === 1 ? qsTr("Delete Reminder and Subtasks?") : qsTr("Delete Reminders and Subtasks?"),
                  keys.length === 1 ? qsTr("This will also delete this reminder’s subtasks.") : qsTr("This will also delete these reminders’ subtasks."),
                  [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role === "delete")
                          go();
                  });
    }
    // Reminders changed by `deed`, which is given each: one change.
    function alterAll(keys, deed, label) {
        const found = keys.map(key => find(key)).filter(at => at !== null);
        if (found.length === 0)
            return;
        const stamp = Date.now();
        change(unique(found.map(at => at.list.id)), () => found.forEach(at => {
            deed(at.reminder);
            Logic.touch(at.reminder, stamp);
        }), "", label || "Edit Reminder");
    }
    function alter(key, deed, label) {
        alterAll([key], deed, label);
    }
    function toggleDone(key) {
        if (editing === key && commitEdit() === "")
            return;
        const at = find(key);
        if (at === null)
            return;
        const done = at.reminder.completed === 0;
        // Ticked, it stays a moment before it goes (and what is under
        // it, ticked with it).
        const going = [key].concat(Logic.subtasks(at.list, at.reminder.uid).map(kid => Logic.keyOf(at.list, kid)));
        if (done && !Prefs.showCompleted && view !== "completed") {
            keep = keep.concat(going);
            leaver.restart();
        } else {
            keep = keep.filter(each => each !== key);
        }
        // (One that repeats stays, due the next time round.)
        change([at.list.id], () => done ? Logic.complete(at.list, at.reminder, Date.now()) : Logic.setCompleted(at.reminder, false, Date.now()), "", done ? "Complete Reminder" : "Mark Incomplete");
    }
    // The chosen ones ticked; all of them done already: not done.
    function markDone() {
        const keys = targets.slice();
        if (keys.length < 2) {
            toggleDone(chosen);
            return;
        }
        commitEdit();
        const found = keys.map(key => find(key)).filter(at => at !== null);
        const open = found.filter(at => at.reminder.completed === 0);
        const stamp = Date.now();
        if (open.length > 0 && !Prefs.showCompleted && view !== "completed") {
            let going = [];
            for (const at of open)
                going = going.concat([Logic.keyOf(at.list, at.reminder)], Logic.subtasks(at.list, at.reminder.uid).map(kid => Logic.keyOf(at.list, kid)));
            keep = keep.concat(going);
            leaver.restart();
        }
        change(unique(found.map(at => at.list.id)), () => {
            for (const at of open.length > 0 ? open : found) {
                if (open.length === 0)
                    Logic.setCompleted(at.reminder, false, stamp);
                else if (at.reminder.completed === 0)
                    Logic.complete(at.list, at.reminder, stamp);
            }
        }, "", open.length > 0 ? "Complete Reminders" : "Mark Incomplete");
    }
    function postpone(to) {
        alterAll(targets, (reminder) => reminder.due = Logic.postponed(reminder.due, to, Date.now()));
    }
    function setDue(key, due) {
        alter(key, (reminder) => {
            reminder.due = due;
            // (With no day there is nothing to come round.)
            if (due === null)
                Logic.setRepeat(reminder, "none");
        });
    }
    function setRepeat(key, value) {
        alter(key, (reminder) => Logic.setRepeat(reminder, value));
    }
    function toggleRepeatWeekday(key, dayIndex) {
        alter(key, (reminder) => {
            const cur = Logic.weeklyDaysOf(reminder).slice();
            if (dayIndex < 0 || dayIndex >= 7) return;
            const next = !cur[dayIndex];
            // Keep at least one weekday selected so the weekly rule stays valid.
            if (!next && cur.filter(Boolean).length <= 1) return;
            cur[dayIndex] = next;
            Logic.setWeeklyDays(reminder, cur);
        });
    }
    function setEarly(key, value) {
        alter(key, (reminder) => reminder.early = value);
    }
    readonly property bool hasOverdue: (revision, lists.some(list => list.reminders.some(each => Logic.late(each, now) && each.due.date < Logic.dayOf(now))))
    function overdueToToday() {
        const late = lists.filter(list => list.reminders.some(each => Logic.late(each, now) && each.due.date < Logic.dayOf(now)));
        if (late.length > 0)
            change(late.map(list => list.id), () => Logic.overdueToToday(lists, Date.now()));
    }
    function toggleFlag(key) {
        const was = Boolean(find(key)?.reminder.flagged);
        alter(key, (reminder) => reminder.flagged = !reminder.flagged, was ? "Unflag Reminder" : "Flag Reminder");
    }
    // The chosen ones flagged; all of them flagged already: not.
    function flagPicked() {
        const all = targets.every(key => find(key)?.reminder.flagged ?? true);
        alterAll(targets, (reminder) => reminder.flagged = !all, all ? "Unflag Reminders" : "Flag Reminders");
    }
    function setPriority(key, name) {
        alter(key, (reminder) => reminder.priority = Logic.priorityValue(name), "Change Priority");
    }
    function priorityPicked(name) {
        alterAll(targets, (reminder) => reminder.priority = Logic.priorityValue(name), "Change Priority");
    }
    // Reminders put into another list, last there, each with what is
    // under it. Where they are still listed they stay chosen.
    function moveKeys(keys, id) {
        const target = listOf(id);
        const found = keys.map(key => find(key)).filter(at => at !== null && at.list !== target);
        if (target === null || found.length === 0)
            return;
        const from = found.map(at => Logic.keyOf(at.list, at.reminder));
        const lead = find(chosen), card = find(info);
        change(unique([id].concat(found.map(at => at.list.id))), () => Logic.place(lists, from, { list: id, parent: "", before: "" }, Date.now()), "", found.length === 1 ? "Move Reminder" : "Move Reminders");
        rechoose(found.map(at => Logic.keyOf(target, at.reminder)), lead !== null && found.some(at => at.reminder === lead.reminder) ? Logic.keyOf(target, lead.reminder) : "");
        if (card !== null && rowKeys.includes(Logic.keyOf(target, card.reminder)))
            info = Logic.keyOf(target, card.reminder);
    }
    function moveTo(key, id) {
        moveKeys([key], id);
    }
    function movePicked(id) {
        moveKeys(targets.slice(), id);
    }
    function toggleSection(sectionId) {
        if (currentList === null || !sectionId)
            return;
        const key = currentList.id + "/" + sectionId;
        collapsedSections = collapsedSections.includes(key)
            ? collapsedSections.filter(each => each !== key)
            : collapsedSections.concat([key]);
    }
    function newSection() {
        if (currentList === null)
            return;
        commitEdit();
        let made = null;
        change([currentList.id], () => {
            made = Logic.addSection(currentList, qsTr("New Section"), Date.now());
        });
        if (made !== null)
            editingSection = made.id;
    }
    function renameSection(sectionId, name) {
        editingSection = "";
        if (currentList === null || !sectionId)
            return;
        change([currentList.id], () => Logic.renameSection(currentList, sectionId, name));
    }
    function deleteSection(sectionId) {
        if (editingSection === sectionId)
            editingSection = "";
        if (currentList === null || !sectionId)
            return;
        change([currentList.id], () => Logic.deleteSection(currentList, sectionId));
    }
    function moveToSection(sectionId) {
        alterAll(targets, (reminder) => reminder.section = sectionId ?? "");
    }
    function loadTemplates() {
        const out = [];
        for (const file of Array.from(Store.readTemplates()))
            out.push(Logic.parseList(file.text, file.id, file.stamp));
        return out.sort((a, b) => a.name.localeCompare(b.name, undefined, { sensitivity: "base" }));
    }
    function saveAsTemplate() {
        if (currentList === null)
            return;
        commitEdit();
        templatesSheet.openSave(currentList);
    }
    function showTemplates() {
        commitEdit();
        templatesSheet.openManage(loadTemplates());
    }
    function commitSaveTemplate(name) {
        if (currentList === null)
            return;
        const existing = loadTemplates().map(t => t.id);
        const tid = Logic.listId(name, existing);
        const tmpl = Logic.makeTemplate(currentList, name, tid, Date.now());
        if (!Store.writeTemplate(tid, Logic.writeList(tmpl)))
            reportSaveError(qsTr("Couldn’t save template “%1”. Check disk space and permissions.").arg(name));
    }
    function createListFromTemplate(id) {
        const tmpl = loadTemplates().find(t => t.id === id);
        if (!tmpl)
            return;
        const nextId = Logic.listId(tmpl.name, lists.map(l => l.id));
        const nextOrder = lists.reduce((top, l) => Math.max(top, l.order + 1), 0);
        const made = Logic.instantiateTemplate(tmpl, nextId, tmpl.name, nextOrder, Date.now());
        if (change([nextId], () => lists.push(made)))
            view = "list:" + nextId;
    }
    function deleteTemplateById(id) {
        if (!Store.removeTemplate(id))
            reportSaveError(qsTr("Couldn’t remove template “%1”. Check permissions.").arg(id));
        templatesSheet.templates = loadTemplates();
    }
    function importIcsFiles(files) {
        if (!files || files.length === 0)
            return;
        commitEdit();
        const taken = lists.map(l => l.id);
        let nextOrder = lists.reduce((top, l) => Math.max(top, l.order + 1), 0);
        const imported = [];
        const errors = [];
        const nowMs = Date.now();
        for (const item of files) {
            if (!item)
                continue;
            if (item.ok === false || typeof item.text !== "string") {
                errors.push({ name: String(item.name || "file"), reason: String(item.error || "The file could not be read.") });
                continue;
            }
            const hasVcal = item.text.indexOf("BEGIN:VCALENDAR") >= 0 && item.text.indexOf("END:VCALENDAR") >= 0;
            const made = hasVcal ? Logic.importIcsList(item.text, item.name, taken, nextOrder, nowMs) : null;
            if (!made) {
                errors.push({ name: String(item.name || "file"), reason: "No valid reminders were found in “" + String(item.name || "file") + "”." });
                continue;
            }
            taken.push(made.id);
            nextOrder += 1;
            imported.push(made);
        }
        if (imported.length > 0) {
            change(imported.map(l => l.id), () => {
                for (const l of imported)
                    lists.push(l);
            });
            view = "list:" + imported[imported.length - 1].id;
        }
        if (errors.length > 0) {
            alert.ask(
                qsTr("Reminders can’t open “%1”.").arg(errors[0].name),
                errors[0].reason,
                [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }],
                null
            );
        }
    }
    function exportCurrentListTo(url) {
        if (currentList === null)
            return false;
        commitEdit();
        return App.writeIcsFile(url, Logic.writeList(currentList));
    }
    // These chosen, those of them that are listed; `lead` the one the
    // keys go from.
    function rechoose(keys, lead) {
        const still = rowKeys.filter(key => keys.includes(key));
        picked = still;
        chosen = still.includes(lead) ? lead : still.length > 0 ? still[still.length - 1] : "";
        anchor = chosen;
    }

    // ---- order and subtasks ----

    // Rows dropped (ListPane): into a list, under a reminder or before one.
    function dropRows(keys, to) {
        const target = listOf(to.list);
        const found = keys.map(key => find(key)).filter(at => at !== null);
        if (target === null || found.length === 0)
            return;
        const lead = find(chosen);
        // (Dropped onto one whose subtasks are put away: they come out.)
        if (to.parent !== "")
            folded = folded.filter(key => key !== to.list + "/" + to.parent);
        change(unique(found.map(at => at.list.id).concat([to.list])), () => Logic.place(lists, keys, to, Date.now()));
        rechoose(found.map(at => Logic.keyOf(target, at.reminder)), lead !== null && found.some(at => at.reminder === lead.reminder) ? Logic.keyOf(target, lead.reminder) : "");
    }
    // The sidebar's list at a place in the window; none: "".
    function listUnder(x, y) {
        if (!sidebarShown) return "";
        const sx = x - sidebar.x;
        return sx >= 0 && sx < sidebar.width ? sidebar.listAt(sx, y) : "";
    }
    // The sidebar's smart tile at a place in the window; none: "".
    function smartUnder(x, y) {
        if (!sidebarShown) return "";
        const sx = x - sidebar.x;
        return sx >= 0 && sx < sidebar.width ? sidebar.smartAt(sx, y) : "";
    }
    // Rows dropped onto a smart tile: Today sets today's due date, Flagged flags,
    // Completed marks each done (honoring repeating reminders).
    function dropOnSmart(keys, smart) {
        const found = keys.map(key => find(key)).filter(at => at !== null);
        if (found.length === 0)
            return;
        const stamp = Date.now();
        if (smart === "today") {
            const today = Logic.dayOf(stamp);
            change(unique(found.map(at => at.list.id)), () => {
                for (const at of found) {
                    const prevTime = at.reminder.due ? at.reminder.due.time : "";
                    at.reminder.due = { date: today, time: prevTime };
                    at.reminder.modified = stamp;
                }
            });
        } else if (smart === "flagged") {
            change(unique(found.map(at => at.list.id)), () => {
                for (const at of found) {
                    at.reminder.flagged = true;
                    at.reminder.modified = stamp;
                }
            });
        } else if (smart === "completed") {
            change(unique(found.map(at => at.list.id)), () => {
                for (const at of found) {
                    if (at.reminder.completed === 0)
                        Logic.complete(at.list, at.reminder, stamp);
                }
            });
        }
    }
    // What a reminder would go under, indented: the one above it in its
    // list (not one going too), or that one's own parent. None: "".
    function indentUnder(key) {
        const row = rowOf(key);
        if (row === null || row.depth !== 0)
            return "";
        const rows = flat.filter(each => each.kind === "row" && each.list === row.list);
        let at = rows.findIndex(each => each.key === key) - 1;
        while (at >= 0 && picked.includes(rows[at].key))
            --at;
        return at < 0 ? "" : rows[at].depth === 1 ? rows[at].parent : rows[at].uid;
    }
    function indent() {
        commitEdit();
        if (!tree)
            return;
        const plan = targets.map(key => ({ key: key, list: rowOf(key)?.list ?? "", under: indentUnder(key) })).filter(each => each.under !== "");
        if (plan.length === 0)
            return;
        const stamp = Date.now();
        folded = folded.filter(key => !plan.some(each => each.list + "/" + each.under === key));
        change(unique(plan.map(each => each.list)), () => plan.forEach(each => Logic.place(lists, [each.key], { list: each.list, parent: each.under, before: "" }, stamp)));
    }
    function outdent() {
        commitEdit();
        if (!tree)
            return;
        // (The last first: each stands right after its parent's others.)
        const going = targets.filter(key => (rowOf(key)?.depth ?? 0) === 1).map(key => find(key)).filter(at => at !== null).reverse();
        if (going.length === 0)
            return;
        const stamp = Date.now();
        change(unique(going.map(at => at.list.id)), () => going.forEach(at => Logic.outdent(at.list, at.reminder.uid, stamp)));
    }
    function toggleFold(key) {
        folded = folded.includes(key) ? folded.filter(each => each !== key) : folded.concat([key]);
    }
    // Every reminder's subtasks here put away, or brought out.
    function foldAll(away) {
        const parents = flat.filter(each => each.kind === "row" && each.kids > 0).map(each => each.key);
        folded = away ? unique(folded.concat(parents)) : folded.filter(key => !parents.includes(key));
    }
    onFoldedChanged: {
        settle();
        if (ready)
            kept.folded = JSON.stringify(folded);
    }
    onDraggingChanged: {
        if (!dragging && stale && editing === "")
            sync();
    }

    // ---- tags ----

    function setTags(key, names) {
        alter(key, (reminder) => reminder.tags = Logic.cleanTags(names));
    }
    // A tag on the chosen ones; on all of them already: off them.
    function tagPicked(name) {
        const all = targets.every(key => {
            const at = find(key);
            return at === null || Logic.hasTag(at.reminder, name);
        });
        alterAll(targets, (reminder) => {
            const rest = reminder.tags.filter(each => each.toLowerCase() !== name.toLowerCase());
            reminder.tags = all ? rest : rest.concat([name]);
        });
    }
    // The chosen reminder's card, at its tags.
    function addTag() {
        commitEdit();
        if (chosen === "" || !rowKeys.includes(chosen))
            return;
        picked = [chosen];
        activePane.reveal(chosen);
        info = chosen;
        card.toTags();
    }
    function renameTag(oldName, nextName) {
        renamingTag = "";
        const cleaned = Logic.cleanTags([String(nextName ?? "").replace(/^#+/, "")]);
        if (cleaned.length === 0 || cleaned[0] === oldName)
            return;
        const target = cleaned[0];
        const holding = lists.filter(list => list.reminders.some(each => Logic.hasTag(each, oldName)));
        if (holding.length === 0)
            return;
        change(holding.map(list => list.id), () => Logic.renameTag(lists, oldName, target, Date.now()));
        const tv = Logic.parseTagView(view);
        if (tv.isTag && !tv.all && tv.tags.some(t => t.toLowerCase() === oldName.toLowerCase())) {
            const mapped = tv.tags.map(t => t.toLowerCase() === oldName.toLowerCase() ? target : t);
            view = Logic.formatTagView(mapped, tv.mode);
        }
    }
    function toggleTagFilter(tagName, additive) {
        if (tagName === "") {
            show("tags");
            return;
        }
        const tv = Logic.parseTagView(view);
        if (!additive || !tv.isTag || tv.all) {
            show("tag:" + tagName);
            return;
        }
        const has = tv.tags.some(t => t.toLowerCase() === tagName.toLowerCase());
        const next = has
            ? tv.tags.filter(t => t.toLowerCase() !== tagName.toLowerCase())
            : tv.tags.concat([tagName]);
        show(next.length === 0 ? "tags" : Logic.formatTagView(next, tv.mode));
    }
    function setTagMatchMode(mode) {
        const tv = Logic.parseTagView(view);
        if (tv.isTag && tv.tags.length >= 2)
            show(Logic.formatTagView(tv.tags, mode));
    }
    function printCurrent() {
        commitEdit();
        const model = Logic.buildPrintModel(viewTitle, viewColor, parts);
        Printing.show({
            title: model.title,
            pdf: true,
            make: (file, size) => App.makePrintPdf(model, file, size)
        }, win);
    }
    function deleteTag(name) {
        const holding = lists.filter(list => list.reminders.some(each => Logic.hasTag(each, name)));
        const count = holding.reduce((sum, list) => sum + list.reminders.filter(each => Logic.hasTag(each, name)).length, 0);
        if (count === 0)
            return;
        alert.ask(qsTr("Delete Tag “#%1”?").arg(name),
                  count === 1 ? qsTr("#%1 is used in 1 reminder.").arg(name) : qsTr("#%1 is used in %2 reminders.").arg(name).arg(count),
                  [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role === "delete")
                          change(holding.map(list => list.id), () => Logic.dropTag(lists, name, Date.now()));
                  });
    }

    // ---- cut, copy and paste: rich reminders with subtasks, notes, URL, priority, flag, tags, due ----

    function textForKeys(keys) {
        if (!keys || keys.length === 0)
            return "";
        const pickedSet = new Set(keys);
        const entries = [];
        for (const key of keys) {
            const at = find(key);
            if (at === null)
                continue;
            // Skip a subtask if its parent is already being copied (avoid duplicating it).
            if (at.reminder.parent && pickedSet.has(at.list.id + "/" + at.reminder.parent))
                continue;
            const kids = Logic.subtasks(at.list, at.reminder.uid);
            entries.push({ reminder: at.reminder, subtasks: kids });
        }
        return Logic.formatCopiedReminders(entries);
    }
    function copyPicked() {
        const text = textForKeys(targets);
        if (text !== "")
            App.copyText(text);
    }
    function sharePicked(target) {
        const text = textForKeys(targets);
        if (text === "")
            return;
        const title = chosenRow ? chosenRow.title : (viewTitle || "Reminders");
        App.shareText(target, title, text);
    }
    function cutPicked() {
        copyPicked();
        deleteChosen();
    }
    function duplicatePicked() {
        commitEdit();
        const keys = targets;
        if (keys.length === 0)
            return;
        const pickedSet = new Set(keys);
        const listIds = [];
        const entries = [];
        for (const key of keys) {
            const at = find(key);
            if (at === null)
                continue;
            if (at.reminder.parent && pickedSet.has(at.list.id + "/" + at.reminder.parent))
                continue;
            if (!listIds.includes(at.list.id))
                listIds.push(at.list.id);
            entries.push({ list: at.list, reminder: at.reminder, subtasks: Logic.subtasks(at.list, at.reminder.uid) });
        }
        if (entries.length === 0)
            return;
        const stamp = Date.now();
        const made = [];
        change(listIds, () => {
            for (const entry of entries) {
                const src = entry.reminder;
                const copy = Logic.freshReminder(stamp, null);
                copy.title = src.title;
                copy.notes = src.notes;
                copy.url = src.url;
                copy.due = src.due ? Object.assign({}, src.due) : null;
                copy.repeat = src.repeat ? Object.assign({}, src.repeat) : null;
                copy.early = src.early ?? null;
                copy.flagged = src.flagged;
                copy.priority = src.priority;
                copy.parent = src.parent || "";
                copy.section = src.section || "";
                copy.tags = Logic.cleanTags((src.tags || []).slice());
                let after = src.uid;
                for (const sub of entry.subtasks)
                    after = sub.uid;
                Logic.insert(entry.list, copy, after);
                after = copy.uid;
                made.push(Logic.keyOf(entry.list, copy));
                for (const sub of entry.subtasks) {
                    const kid = Logic.freshReminder(stamp, null);
                    kid.title = sub.title;
                    kid.notes = sub.notes;
                    kid.url = sub.url;
                    kid.due = sub.due ? Object.assign({}, sub.due) : null;
                    kid.repeat = sub.repeat ? Object.assign({}, sub.repeat) : null;
                    kid.early = sub.early ?? null;
                    kid.flagged = sub.flagged;
                    kid.priority = sub.priority;
                    kid.parent = copy.uid;
                    kid.section = copy.section;
                    kid.tags = Logic.cleanTags((sub.tags || []).slice());
                    Logic.insert(entry.list, kid, after);
                    after = kid.uid;
                }
            }
        });
        if (made.length > 0) {
            picked = made;
            chosen = made[made.length - 1];
            anchor = made[0];
        }
    }
    // Parse plain text or rich copied reminders, preserving notes, URL,
    // priority, flag, due date, tags, and subtasks.
    function pasteRows() {
        commitEdit();
        if (!canAdd)
            return;
        const parsed = Logic.parsePastedReminders(App.clipboardText(), now);
        const beside = find(chosen);
        const list = currentList !== null ? currentList : beside !== null && view === "all" ? beside.list : listOf(Prefs.defaultList) ?? order[0] ?? null;
        if (parsed.length === 0 || list === null)
            return;
        const stamp = Date.now();
        const made = [];
        const besideRow = rowOf(chosen);
        const parent = beside !== null && beside.list === list && besideRow !== null && besideRow.depth === 1 ? besideRow.parent : "";
        const section = beside !== null && beside.list === list && beside.reminder.section ? beside.reminder.section : "";
        change([list.id], () => {
            let after = beside !== null && beside.list === list ? beside.reminder.uid : "";
            const baseStart = Logic.startFor(view, now);
            for (const spec of parsed) {
                const fresh = Logic.freshReminder(stamp, baseStart);
                fresh.title = spec.title;
                fresh.notes = spec.notes;
                fresh.url = spec.url;
                if (spec.due !== null) {
                    fresh.due = spec.due;
                    if (spec.repeat && spec.repeat !== "none") {
                        Logic.setRepeat(fresh, spec.repeat);
                        if (spec.rule)
                            fresh.rule = spec.rule;
                    }
                }
                fresh.flagged = fresh.flagged || spec.flagged;
                fresh.priority = spec.priority;
                fresh.completed = spec.completed ? stamp : 0;
                fresh.parent = parent;
                fresh.section = section;
                fresh.tags = Logic.cleanTags(fresh.tags.concat(spec.tags));
                Logic.insert(list, fresh, after);
                after = fresh.uid;
                made.push(Logic.keyOf(list, fresh));
                if (parent === "" && Array.isArray(spec.subtasks)) {
                    for (const sub of spec.subtasks) {
                        const kid = Logic.freshReminder(stamp, null);
                        kid.title = sub.title;
                        kid.notes = sub.notes;
                        kid.url = sub.url;
                        if (sub.due !== null)
                            kid.due = sub.due;
                        kid.flagged = sub.flagged;
                        kid.priority = sub.priority;
                        kid.completed = sub.completed ? stamp : 0;
                        kid.parent = fresh.uid;
                        kid.section = section;
                        kid.tags = Logic.cleanTags(sub.tags);
                        Logic.insert(list, kid, after);
                        after = kid.uid;
                    }
                }
            }
        });
        rechoose(made, made[made.length - 1]);
        activePane.reveal(chosen);
    }
    function listInfo(id) {
        commitEdit();
        listSheet.edit(id);
    }
    function openTimeZonePicker(tz, cb) {
        timeZonePickerSheet.open(tz, cb);
    }
    function openLearnMoreSmartLists() {
        learnMoreSmartListsSheet.open();
    }
    function showInfo() {
        if (chosen !== "") {
            commitEdit();
            if (rowKeys.includes(chosen)) {
                activePane.reveal(chosen);
                info = chosen;
            }
        } else if (currentList !== null) {
            listSheet.edit(currentList.id);
        } else if (currentCustomSmart !== null) {
            listSheet.editSmart(currentCustomSmart);
        }
    }

    // ---- lists ----

    function newList() {
        commitEdit();
        listSheet.make();
    }
    function addList(name, color) {
        const id = Logic.listId(name, lists.map(each => each.id));
        const made = Logic.freshList(id, name, color, lists.reduce((most, each) => Math.max(most, each.order), 0) + 1);
        change([id], () => lists = lists.concat([made]), "", "New List");
        show("list:" + id);
    }
    function updateList(id, name, color) {
        const list = listOf(id);
        if (list === null || (list.name === name && list.color === color))
            return;
        change([id], () => {
            list.name = name;
            list.color = color;
        }, "", "Edit List");
    }
    function renameList(id, name) {
        renaming = "";
        const list = listOf(id), wanted = name.trim();
        if (list !== null && wanted !== "")
            updateList(id, wanted, list.color);
    }
    // ---- list groups ----
    function newGroup() {
        commitEdit();
        const res = Logic.addGroup(groups, "New Group");
        Prefs.groupsJson = Logic.saveGroups(res.groups);
        renamingGroup = res.id;
    }
    function renameGroup(id, name) {
        renamingGroup = "";
        const wanted = name.trim();
        if (wanted !== "")
            Prefs.groupsJson = Logic.saveGroups(Logic.renameGroup(groups, id, wanted));
    }
    function deleteGroup(id) {
        const affected = lists.filter(l => (l.group ?? "") === id).map(l => l.id);
        if (affected.length > 0) {
            change(affected, () => {
                for (const l of lists) {
                    if ((l.group ?? "") === id)
                        l.group = "";
                }
            });
        }
        Prefs.groupsJson = Logic.saveGroups(Logic.removeGroup(groups, id));
        if (view === "group:" + id)
            show("today");
    }
    function moveListToGroup(listId, groupId) {
        const list = listOf(listId);
        if (list === null || (list.group ?? "") === (groupId ?? ""))
            return;
        change([listId], () => { list.group = groupId ?? ""; });
        if (groupId && collapsedGroups[groupId]) {
            const next = Object.assign({}, collapsedGroups);
            delete next[groupId];
            collapsedGroups = next;
        }
    }
    function toggleGroup(id) {
        const next = Object.assign({}, collapsedGroups);
        if (next[id])
            delete next[id];
        else
            next[id] = true;
        collapsedGroups = next;
    }
    // A list goes with its reminders: asked first when it has any. The
    // last list stays.
    function deleteList(id) {
        const list = listOf(id);
        if (list === null || lists.length < 2)
            return;
        const go = () => {
            if (!change([id], () => lists = lists.filter(each => each.id !== id), "", "Delete List"))
                return;
            if (Prefs.defaultList === id)
                Prefs.defaultList = "";
        };
        if (list.reminders.length === 0) {
            go();
            return;
        }
        alert.ask(qsTr("Delete “%1”?").arg(list.name), qsTr("This will delete all reminders in this list."),
                  [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role === "delete")
                          go();
                  });
    }
    function setSmart(key, on) {
        Prefs.setShown(key, on);
        settle();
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
        Preferences.show("Reminders", "SettingsWindow");
    }
    function search() {
        toolbar.focusSearch();
    }
    readonly property bool columnsMode: Prefs.columnsView
    readonly property var activePane: columnsMode ? columnsPane : pane

    function takeKeys() {
        if (!alert.visible && !listSheet.visible)
            activePane.take();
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
    onQueryChanged: settle()

    width: Look.width
    height: Math.min(Look.height, Screen.height - 150)
    minimumWidth: Look.minWidth
    minimumHeight: Look.minHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    // It opens where it was last, as large (../kit/placing.h).
    property string frameName: "main"
    title: qsTr("Reminders")

    readonly property Appearance appearance: Appearance {}
    MenuBar { reminders: win }

    Timer {
        id: leaver
        interval: 1600
        onTriggered: win.keep = []
    }
    Timer {
        interval: 20000
        running: win.visible && win.visibility !== Window.Minimized
        repeat: true
        onTriggered: {
            if (win.editing === "" && win.info === "" && !win.dragging)
                win.now = Date.now();
        }
    }
    onVisibilityChanged: (vis) => { if (visible && vis !== Window.Minimized && editing === "" && info === "" && !dragging) now = Date.now(); }
    Connections {
        target: App
        function onClockChanged() {
            win.now = Date.now();
            ++win.revision;
        }
    }
    Connections {
        target: Store
        function onChanged() { win.sync(); }
    }

    // What is kept from one launch to the next.
    property url sessionLocation: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/reminders.conf"
    Settings {
        id: kept
        location: win.sessionLocation
        category: "window"
        property int winWidth: 0
        property int winHeight: 0
        property bool sidebar: true
        property real sidebarWidth: Look.sidebarWidth
        property string view: "today"
        property string chosen: ""
        // The reminders whose subtasks are put away, as JSON.
        property string folded: "[]"
    }
    property bool ready: false
    Connections {
        target: win
        function onWidthChanged() { if (win.ready && !win.maximized && win.width >= win.minimumWidth) kept.winWidth = Math.round(win.width); }
        function onHeightChanged() { if (win.ready && !win.maximized && win.height >= win.minimumHeight) kept.winHeight = Math.round(win.height); }
        function onSidebarShownChanged() { if (win.ready) kept.sidebar = win.sidebarShown; }
        function onSidebarWidthChanged() { if (win.ready) kept.sidebarWidth = win.sidebarWidth; }
        function onViewChanged() { if (win.ready) kept.view = win.view; }
        function onChosenChanged() { if (win.ready) kept.chosen = win.chosen; }
    }
    Component.onDestruction: if (ready) kept.sync()
    onClosing: (close) => {
        if (closingForSure) {
            closingForSure = false;
            return;
        }
        if (editing !== "") {
            commitEdit();
            if (editing !== "" || editSaveFailed) {
                close.accepted = false;
                askDiscardEditChanges(() => {
                    win.closingForSure = true;
                    win.close();
                });
            }
        }
    }

    Component.onCompleted: {
        const w = Number(kept.winWidth);
        const h = Number(kept.winHeight);
        if (Number.isFinite(w) && w >= Math.max(minimumWidth, 560) && w <= 4096)
            width = Math.round(w);
        if (Number.isFinite(h) && h >= Math.max(minimumHeight, 400) && h <= 2160)
            height = Math.round(h);
        sidebarShown = kept.sidebar;
        sidebarWidth = Math.max(Look.sidebarMin, Math.min(Look.sidebarMax, kept.sidebarWidth));
        view = kept.view;
        try {
            const put = JSON.parse(kept.folded);
            folded = Array.isArray(put) ? put.filter(each => typeof each === "string") : [];
        } catch (error) {
            folded = [];
        }
        const wantChosen = String(kept.chosen || "");
        load();
        ready = true;
        settle();
        if (wantChosen !== "" && rowKeys.includes(wantChosen))
            choose(wantChosen);
        takeKeys();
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

        Sidebar {
            id: sidebar
            visible: win.sidebarShown
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: win.sidebarWidth
            window: win
        }

        // Beside the sidebar: the list, cut to the window's corners (not
        // when drawn off-screen, where a mask draws nothing: a grab's are
        // square).
        Item {
            id: body
            anchors.left: win.sidebarShown ? sidebar.right : parent.left
            anchors.right: parent.right
            height: parent.height
            layer.enabled: !win.maximized && !App.offscreen
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: bodyShape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            ListPane {
                id: pane
                visible: !win.columnsMode
                anchors.fill: parent
                window: win
            }

            ColumnsPane {
                id: columnsPane
                visible: win.columnsMode
                anchors.fill: parent
                window: win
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
                topLeftRadius: frame.LayoutMirroring.enabled ? Look.windowRadius : (win.sidebarShown ? 0 : Look.windowRadius)
                bottomLeftRadius: frame.LayoutMirroring.enabled ? Look.windowRadius : (win.sidebarShown ? 0 : Look.windowRadius)
                topRightRadius: frame.LayoutMirroring.enabled ? (win.sidebarShown ? 0 : Look.windowRadius) : Look.windowRadius
                bottomRightRadius: frame.LayoutMirroring.enabled ? (win.sidebarShown ? 0 : Look.windowRadius) : Look.windowRadius
                color: "black"
            }
        }
        // The splitter: a hairline; the sidebar's width drags by it.
        Rectangle {
            visible: win.sidebarShown
            anchors.right: sidebar.right
            width: 0.5
            height: parent.height
            color: Look.divider
        }
        Item {
            visible: win.sidebarShown
            anchors.horizontalCenter: sidebar.right
            y: Look.toolbar
            width: 6
            height: parent.height - y
            HoverHandler { cursorShape: Qt.SplitHCursor }
            DragHandler {
                target: null
                xAxis.onActiveValueChanged: (delta) => {
                    const signed = frame.LayoutMirroring.enabled ? -delta : delta;
                    win.sidebarWidth = Math.max(Look.sidebarMin, Math.min(Look.sidebarMax, Math.min(win.width - 320, win.sidebarWidth + signed)));
                }
            }
        }

        Toolbar {
            id: toolbar
            width: parent.width
            window: win
        }

        // What is dragged, by the pointer (over the sidebar too).
        Rectangle {
            visible: pane.dragging
            x: Math.max(4, Math.min(parent.width - width - 4, body.x + pane.dragX + 14))
            y: Math.max(4, Math.min(parent.height - height - 4, pane.dragY + 12))
            width: Math.min(240, carried.implicitWidth + 22 + (pane.dragKeys.length > 1 ? 24 : 0))
            height: 26
            radius: 8
            color: Look.cardFill
            border.width: 0.5
            border.color: Look.rim
            opacity: 0.94
            Label {
                id: carried
                x: 11
                width: parent.width - 22 - (pane.dragKeys.length > 1 ? 24 : 0)
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: win.rowOf(pane.dragKeys[0] ?? "")?.title ?? ""
            }
            Rectangle {
                visible: pane.dragKeys.length > 1
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(18, count.implicitWidth + 10)
                height: 18
                radius: 9
                color: Look.red
                Label {
                    id: count
                    anchors.centerIn: parent
                    text: pane.dragKeys.length
                    font.pixelSize: 11
                    font.weight: 600
                    color: "white"
                }
            }
        }

        InfoCard {
            id: card
            anchors.fill: parent
            window: win
            rows: win.activePane
        }
        ListSheet {
            id: listSheet
            anchors.fill: parent
            window: win
        }
        TemplatesSheet {
            id: templatesSheet
            anchors.fill: parent
            window: win
            onSaveRequested: (name) => win.commitSaveTemplate(name)
            onCreateFromTemplate: (id) => win.createListFromTemplate(id)
            onDeleteTemplate: (id) => win.deleteTemplateById(id)
        }
        TimeZonePickerSheet {
            id: timeZonePickerSheet
            anchors.fill: parent
            window: win
        }
        LearnMoreSmartListsSheet {
            id: learnMoreSmartListsSheet
            anchors.fill: parent
            window: win
        }
        LearnMoreTagsSheet {
            id: learnMoreTagsSheet
            anchors.fill: parent
            window: win
            onOpenSmartListsGuide: learnMoreSmartListsSheet.open()
        }
        Rectangle {
            id: remSaveErrorBanner
            objectName: "remSaveErrorBanner"
            visible: win.saveErrorText !== ""
            z: 95
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            width: Math.min(parent.width - 32, remSaveErrorRow.implicitWidth + 24)
            height: 32
            radius: 10
            clip: true
            color: Look.dark ? "#542222" : "#fdecec"
            border.width: 0.75
            border.color: Look.dark ? "#a84444" : "#d98282"
            Row {
                id: remSaveErrorRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "remSaveErrorLabel"
                    width: Math.min(implicitWidth, Math.max(80, remSaveErrorBanner.parent.width - 120))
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
                    return s.startsWith("file://") && s.endsWith(".ics");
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
                    if (!s.startsWith("file://") || !s.endsWith(".ics")) continue;
                    const one = App.readIcsFile(u);
                    if (one && (one.text || one.error))
                        batch.push(one);
                }
                if (batch.length > 0) {
                    win.importIcsFiles(batch);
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
