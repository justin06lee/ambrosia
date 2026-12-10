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
    // The list whose name is being changed in the sidebar.
    property string renaming: ""
    // Now, for what is due and late: looked at again each while.
    property double now: Date.now()
    // What can be undone and done again: for each, what the lists it
    // changed said before ({ before: { name: text or null }, fresh }).
    property var undone: []
    property var redone: []

    readonly property var order: { revision; return Logic.sorted(lists); }
    readonly property var tally: { revision; return Logic.counts(lists, now); }
    // (The Settings window's pop-up lists them.)
    onOrderChanged: Prefs.listNames = order.map(list => ({ text: list.name, value: list.id }))
    readonly property var smartShown: Logic.smart.filter(each => Prefs.shows(each.key))
    readonly property var parts: {
        revision;
        return Logic.sections(lists, view, now, {
            sort: Prefs.sortBy, showCompleted: Prefs.showCompleted, groupByTime: Prefs.groupByTime, query: query, keep: keep,
            hour24: App.hour24, shortDate: (day) => App.shortDate(day),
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
                out.push({ kind: "heading", key: "h:" + part.key, title: part.title, color: part.color, y: y, height: Look.section });
                y += Look.section;
            }
            for (const row of part.rows) {
                const lines = (row.key === editing || row.note !== "" ? 1 : 0) + (row.info !== "" ? 1 : 0);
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
    readonly property var currentList: { revision; return view.startsWith("list:") ? listOf(view.slice(5)) : null; }
    readonly property var currentSmart: Logic.smart.find(each => each.key === view) ?? null
    // (With every change: a list is changed in place.)
    readonly property string viewTitle: { revision; return searching ? "Search" : currentList !== null ? currentList.name : currentSmart?.name ?? ""; }
    readonly property string viewColor: { revision; return searching ? "" : currentList !== null ? currentList.color : currentSmart?.color ?? ""; }
    // A reminder can be made here: not among what is done or found.
    readonly property bool canAdd: !searching && view !== "completed" && lists.length > 0

    // A window keeps its active look while one of its menus is open, as on
    // a Mac; --active draws it active for grabs.
    property int menusOpen: 0
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml).
    property bool shellOpen: false
    readonly property bool looksActive: active || menusOpen > 0 || shellOpen || App.active
    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int corner: maximized ? 0 : Look.windowRadius
    readonly property real paneX: sidebarShown ? sidebarWidth : 0
    onActiveChanged: {
        if (active) {
            menusOpen = 0;
            now = Date.now();
            sync();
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
        ++revision;
        settle();
    }
    // The files changed (another program's doing, or this one's own):
    // read again only if one says something else than is known. Not while
    // a title is being typed: when that ends.
    property bool stale: false
    function sync() {
        if (editing !== "") {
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
    function save(list) {
        const text = Logic.writeList(list);
        if (known[list.id] === text)
            return;
        if (!Store.write(list.id, text))
            console.warn("Reminders: couldn’t write the list", list.id);
        known[list.id] = text;
    }
    function refresh() {
        lists = lists.slice();
        ++revision;
        settle();
    }
    // What is shown and chosen is always something there is.
    function settle() {
        const gone = view.startsWith("list:") ? listOf(view.slice(5)) === null : !Prefs.shows(view);
        if (gone)
            view = smartShown.length > 0 ? smartShown[0].key : order.length > 0 ? "list:" + order[0].id : "all";
        if (chosen !== "" && !rowKeys.includes(chosen))
            chosen = "";
        if (info !== "" && !rowKeys.includes(info))
            info = "";
        if (editing !== "" && !rowKeys.includes(editing))
            editing = "";
    }

    // ---- changes, each undone as one ----

    // `deed` changes the lists named (in place, or `lists` itself); they
    // are written, and what they said before is kept for Undo. `fresh` is
    // the key of a reminder just made with nothing in it yet.
    function change(ids, deed, fresh) {
        const before = {};
        for (const id of ids)
            before[id] = known[id] === undefined ? null : known[id];
        amend(ids, deed);
        undone = undone.concat([{ before: before, fresh: fresh ?? "" }]).slice(-60);
        redone = [];
    }
    // The same with nothing kept: a part of the change before it.
    function amend(ids, deed) {
        deed();
        for (const id of ids) {
            const list = listOf(id);
            if (list !== null) {
                save(list);
            } else {
                Store.remove(id);
                delete known[id];
            }
        }
        refresh();
    }
    // The lists put back as they were said; what they said until now is
    // given back, to undo that in turn.
    function restore(entry) {
        const inverse = {};
        let next = lists.slice();
        for (const id of Object.keys(entry.before)) {
            inverse[id] = known[id] === undefined ? null : known[id];
            const text = entry.before[id];
            next = next.filter(each => each.id !== id);
            if (text === null) {
                Store.remove(id);
                delete known[id];
            } else {
                Store.write(id, text);
                known[id] = text;
                next.push(Logic.parseList(text, id, Date.now()));
            }
        }
        lists = next;
        ++revision;
        settle();
        return { before: inverse, fresh: "" };
    }
    function undo() {
        commitEdit();
        if (undone.length === 0)
            return;
        const last = undone[undone.length - 1];
        undone = undone.slice(0, -1);
        redone = redone.concat([restore(last)]);
    }
    function redo() {
        commitEdit();
        if (redone.length === 0)
            return;
        const last = redone[redone.length - 1];
        redone = redone.slice(0, -1);
        undone = undone.concat([restore(last)]);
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
        chosen = rowKeys.includes(key) ? key : "";
        if (info !== "" && info !== chosen)
            info = "";
    }
    function step(by) {
        if (rowKeys.length === 0)
            return;
        const at = rowKeys.indexOf(chosen);
        choose(rowKeys[at < 0 ? (by > 0 ? 0 : rowKeys.length - 1) : Math.max(0, Math.min(rowKeys.length - 1, at + by))]);
        pane.reveal(chosen);
    }

    // A new reminder, its title to be typed: after the one named (or, in
    // a list, the chosen one), else at the list's end. In a smart list it
    // goes to the list the Settings name.
    function newReminder(after) {
        const afterKey = typeof after === "string" ? after : "";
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
        const key = Logic.keyOf(list, fresh);
        change([list.id], () => Logic.insert(list, fresh, beside !== null && beside.list === list ? beside.reminder.uid : ""), key);
        chosen = key;
        info = "";
        draft = "";
        draftNotes = "";
        editing = key;
        pane.reveal(key);
    }
    function startEdit(key) {
        if (editing === key)
            return;
        commitEdit();
        const at = find(key);
        if (at === null || !rowKeys.includes(key))
            return;
        chosen = key;
        info = "";
        draft = at.reminder.title;
        draftNotes = at.reminder.notes;
        editing = key;
    }
    // What was typed is kept; a reminder left with no title goes. Says
    // the reminder's key, or nothing when it went (or none was typed).
    function commitEdit() {
        if (editing === "")
            return "";
        const key = editing;
        editing = "";
        const at = find(key);
        let kept = "";
        if (at !== null) {
            const title = draft.trim(), notes = draftNotes.trim();
            const top = undone.length > 0 ? undone[undone.length - 1] : null;
            const fresh = top !== null && top.fresh === key;
            if (title === "") {
                drop(key);
            } else {
                kept = key;
                if (title !== at.reminder.title || notes !== at.reminder.notes) {
                    const deed = () => {
                        at.reminder.title = title;
                        at.reminder.notes = notes;
                        Logic.touch(at.reminder, Date.now());
                    };
                    // (One just made: making it and naming it are one.)
                    if (fresh)
                        amend([at.list.id], deed);
                    else
                        change([at.list.id], deed);
                }
                if (fresh)
                    top.fresh = "";
            }
        }
        if (stale)
            sync();
        return kept;
    }
    // A reminder removed; one just made and never named, without a trace.
    function drop(key) {
        const at = find(key);
        if (at === null)
            return;
        const top = undone.length > 0 ? undone[undone.length - 1] : null;
        if (top !== null && top.fresh === key) {
            amend([at.list.id], () => Logic.remove(at.list, at.reminder.uid));
            undone = undone.slice(0, -1);
        } else {
            change([at.list.id], () => Logic.remove(at.list, at.reminder.uid));
        }
    }
    function deleteChosen() {
        if (chosen === "")
            return;
        if (editing === chosen)
            editing = "";
        const at = rowKeys.indexOf(chosen);
        const next = rowKeys[at + 1] ?? rowKeys[at - 1] ?? "";
        drop(chosen);
        choose(next);
        pane.take();
    }
    // One reminder changed by `deed`, which is given it.
    function alter(key, deed) {
        const at = find(key);
        if (at === null)
            return;
        change([at.list.id], () => {
            deed(at.reminder);
            Logic.touch(at.reminder, Date.now());
        });
    }
    function toggleDone(key) {
        if (editing === key && commitEdit() === "")
            return;
        const at = find(key);
        if (at === null)
            return;
        const done = at.reminder.completed === 0;
        // Ticked, it stays a moment before it goes.
        if (done && !Prefs.showCompleted && view !== "completed") {
            keep = keep.concat([key]);
            leaver.restart();
        } else {
            keep = keep.filter(each => each !== key);
        }
        // (One that repeats stays, due the next time round.)
        change([at.list.id], () => done ? Logic.complete(at.list, at.reminder, Date.now()) : Logic.setCompleted(at.reminder, false, Date.now()));
    }
    function postpone(to) {
        alter(chosen, (reminder) => reminder.due = Logic.postponed(reminder.due, to, Date.now()));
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
    function overdueToToday() {
        const late = lists.filter(list => list.reminders.some(each => Logic.late(each, now) && each.due.date < Logic.dayOf(now)));
        if (late.length > 0)
            change(late.map(list => list.id), () => Logic.overdueToToday(lists, Date.now()));
    }
    function toggleFlag(key) {
        alter(key, (reminder) => reminder.flagged = !reminder.flagged);
    }
    function setPriority(key, name) {
        alter(key, (reminder) => reminder.priority = Logic.priorityValue(name));
    }
    function moveTo(key, id) {
        const at = find(key), target = listOf(id);
        if (at === null || target === null || at.list === target)
            return;
        const moved = Logic.keyOf(target, at.reminder);
        const wasChosen = chosen === key, hadCard = info === key;
        change([at.list.id, target.id], () => {
            Logic.remove(at.list, at.reminder.uid);
            Logic.insert(target, at.reminder);
            Logic.touch(at.reminder, Date.now());
        });
        // Where it is still listed, it stays chosen, its card open.
        if (wasChosen)
            choose(moved);
        if (hadCard && rowKeys.includes(moved))
            info = moved;
    }
    function listInfo(id) {
        commitEdit();
        listSheet.edit(id);
    }
    function showInfo() {
        if (chosen !== "") {
            commitEdit();
            if (rowKeys.includes(chosen)) {
                pane.reveal(chosen);
                info = chosen;
            }
        } else if (currentList !== null) {
            listSheet.edit(currentList.id);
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
        change([id], () => lists = lists.concat([made]));
        show("list:" + id);
    }
    function updateList(id, name, color) {
        const list = listOf(id);
        if (list === null || (list.name === name && list.color === color))
            return;
        change([id], () => {
            list.name = name;
            list.color = color;
        });
    }
    function renameList(id, name) {
        renaming = "";
        const list = listOf(id), wanted = name.trim();
        if (list !== null && wanted !== "")
            updateList(id, wanted, list.color);
    }
    // A list goes with its reminders: asked first when it has any. The
    // last list stays.
    function deleteList(id) {
        const list = listOf(id);
        if (list === null || lists.length < 2)
            return;
        const go = () => {
            change([id], () => lists = lists.filter(each => each.id !== id));
            if (Prefs.defaultList === id)
                Prefs.defaultList = "";
        };
        if (list.reminders.length === 0) {
            go();
            return;
        }
        alert.ask("Delete “" + list.name + "”?", "This will delete all reminders in this list.",
                  [{ text: "Delete", role: "delete", primary: true }, { text: "Cancel", role: "cancel", cancel: true }],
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
    function takeKeys() {
        if (!alert.visible && !listSheet.visible)
            pane.take();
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
    title: "Reminders"

    readonly property Appearance appearance: Appearance {}
    MenuBar { reminders: win }

    Timer {
        id: leaver
        interval: 1600
        onTriggered: win.keep = []
    }
    Timer {
        interval: 20000
        running: win.visible
        repeat: true
        onTriggered: {
            if (win.editing === "" && win.info === "")
                win.now = Date.now();
        }
    }
    Connections {
        target: Store
        function onChanged() { win.sync(); }
    }

    // What is kept from one launch to the next.
    Settings {
        id: kept
        category: "window"
        property bool sidebar: true
        property real sidebarWidth: Look.sidebarWidth
        property string view: "today"
    }
    property bool ready: false
    onSidebarShownChanged: if (ready) kept.sidebar = sidebarShown
    onSidebarWidthChanged: if (ready) kept.sidebarWidth = sidebarWidth
    onViewChanged: if (ready) kept.view = view
    onClosing: commitEdit()

    Component.onCompleted: {
        sidebarShown = kept.sidebar;
        sidebarWidth = Math.max(Look.sidebarMin, Math.min(Look.sidebarMax, kept.sidebarWidth));
        view = kept.view;
        load();
        ready = true;
        takeKeys();
    }
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.windowRadius);
            Qt.callLater(App.shown, win);
        }
    }

    Item {
        id: frame
        anchors.fill: parent

        Shortcuts { window: win }

        Sidebar {
            id: sidebar
            visible: win.sidebarShown
            width: win.sidebarWidth
            height: parent.height
            window: win
        }

        // Beside the sidebar: the list, cut to the window's corners (not
        // when drawn off-screen, where a mask draws nothing: a grab's are
        // square).
        Item {
            id: body
            x: win.paneX
            width: parent.width - x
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
                topLeftRadius: win.sidebarShown ? 0 : Look.windowRadius
                bottomLeftRadius: win.sidebarShown ? 0 : Look.windowRadius
                topRightRadius: Look.windowRadius
                bottomRightRadius: Look.windowRadius
                color: "black"
            }
        }
        // The splitter: a hairline; the sidebar's width drags by it.
        Rectangle {
            visible: win.sidebarShown
            x: win.sidebarWidth - 0.5
            width: 0.5
            height: parent.height
            color: Look.divider
        }
        Item {
            visible: win.sidebarShown
            x: win.sidebarWidth - 3
            y: Look.toolbar
            width: 6
            height: parent.height - y
            HoverHandler { cursorShape: Qt.SplitHCursor }
            DragHandler {
                target: null
                xAxis.onActiveValueChanged: (delta) => win.sidebarWidth = Math.max(Look.sidebarMin, Math.min(Look.sidebarMax, Math.min(win.width - 320, win.sidebarWidth + delta)))
            }
        }

        Toolbar {
            id: toolbar
            width: parent.width
            window: win
        }

        InfoCard {
            id: card
            anchors.fill: parent
            window: win
            rows: pane
        }
        ListSheet {
            id: listSheet
            anchors.fill: parent
            window: win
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
