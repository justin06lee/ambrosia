import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Ambrosia
import Notes
import "notes.mjs" as Logic
import "undo.mjs" as Undo

// Notes' window, measured from macOS 27's (Look.qml): the folders down its
// left side, the list of the chosen folder's notes, and the chosen note,
// under a bar 52 tall. Frameless: it draws its own corners and lights (KWin
// draws the shadow; App.decorate asks for it) and is moved by its bar and
// resized by its edges. Store keeps the files and the Editor the text;
// what a note's file says, what it is called and where it is listed is
// notes.mjs's. A note is written a moment after it was last changed, and
// when it is left; one left with nothing in it is not kept. A note may
// also be open in a window of its own (NoteWindow.qml; `windows`): this
// window still keeps the list and does the writing for them, and what is
// written in one is shown in the other.
Window {
    id: win

    // Every note, as the list knows it (notes.mjs entry(), with `key`:
    // folder/id); the folders' names; the sidebar's chosen folder; the
    // chosen note's key and the note itself.
    property var rows: []
    property var folderNames: []
    property var smartFolders: []
    property var collapsedFolders: []
    property bool smartSheetOpen: false
    property bool importConfirmOpen: false
    property var importPendingFiles: []
    property bool importProgressOpen: false
    property var importQueue: []
    property int importTotal: 0
    property int importDone: 0
    property bool importPreserveFolders: true
    property var importFailures: []
    property string importLastKey: ""
    property var importLastNote: null
    property int importStampOffset: 0
    property string folder: Logic.home
    property string chosen: ""
    property var open: null
    property double openStamp: 0
    property bool dirty: false
    // Session-unlocked passwords keyed by note key (folder/id); cleared on Close All Locked Notes.
    property var unlockedPasswords: ({})
    readonly property bool isChosenLocked: rowOf(chosen)?.locked ?? false
    readonly property bool isChosenUnlocked: isChosenLocked && !!unlockedPasswords[chosen]
    readonly property bool isLockedCover: isChosenLocked && !isChosenUnlocked
    readonly property bool hasUnlockedLockedNotes: Object.keys(unlockedPasswords).length > 0
    property string query: ""
    property bool searching: false
    property bool sidebarShown: true
    property string viewMode: "list"
    property var selectedTags: []
    property bool allTagsMode: false
    property bool formatShown: false
    // The Find bar is over the note.
    property bool finding: false
    property bool pinnedShut: false
    // A note being dragged from the list: its key, where the pointer is
    // in the window, and the folder under it that would take the note.
    property string dragged: ""
    property point dragAt: Qt.point(0, 0)
    readonly property string dropFolder: dragged !== "" && sidebarShown ? sidebar.folderAt(dragAt.x - sidebar.x, dragAt.y, rowOf(dragged)?.folder ?? "") : ""
    // The folder whose name is being changed in the sidebar.
    property string renaming: ""
    // Now, for the list's dates: looked at again each half minute.
    property double now: Date.now()

    readonly property var side: ready ? Logic.sidebar(folderNames, rows, smartFolders, collapsedFolders) : []
    readonly property var allTags: ready ? Logic.allTags(rows) : []
    readonly property bool found: searching && query.trim() !== ""
    readonly property var listed: {
        if (!ready)
            return [];
        const base = found ? Logic.found(Logic.inFolder(rows, Logic.everything), query) : Logic.inFolder(rows, folder, smartFolders, now);
        if (allTagsMode)
            return base.filter(r => (r.tags ?? []).length > 0);
        return Logic.filterByTags(base, selectedTags);
    }
    readonly property var parts: ready ? Logic.sections(listed, now, folder === Logic.deleted && !found ? "edited" : Prefs.sortBy, Prefs.grouped, folder !== Logic.deleted || found) : []
    // The keys in the order listed.
    readonly property var order: {
        const keys = [];
        for (const part of parts) {
            if (part.key === "pinned" && pinnedShut)
                continue;
            for (const row of part.rows)
                keys.push(row.key);
        }
        return keys;
    }
    readonly property string before: {
        const at = order.indexOf(chosen);
        return at > 0 ? order[at - 1] : "";
    }
    readonly property string folderTitle: side.find(entry => entry.key === folder)?.name ?? Logic.home
    readonly property string countTitle: found
        ? (listed.length === 0 ? qsTr("No Results") : listed.length === 1 ? qsTr("1 Found") : qsTr("%1 Found").arg(listed.length))
        : (listed.length === 0 ? qsTr("No Notes") : listed.length === 1 ? qsTr("1 note") : qsTr("%1 notes").arg(listed.length))
    readonly property bool inDeleted: chosen.startsWith(Logic.deleted + "/")
    // The note can be changed: one is open, not deleted, and not behind a lock cover.
    readonly property bool editable: open !== null && !inDeleted && !isLockedCover
    readonly property var edit: pane.edit
    readonly property string currentKind: open !== null ? hands.kind : ""
    readonly property bool currentQuote: open !== null && hands.quote
    readonly property bool currentChecked: open !== null && hands.checked
    readonly property string currentLink: open !== null ? hands.link : ""
    readonly property bool inTable: open !== null && hands.inTable
    // The date over the note: when it was changed, or made if the list is
    // in that order.
    readonly property double shownDate: open === null ? 0 : Prefs.sortBy === "created" ? open.created : open.modified

    // (For the menu bar, which a note's own window shares: this is the
    // main window, here to be seen, and its note can have a window.)
    readonly property bool mainShown: visible
    readonly property bool canWindow: open !== null

    readonly property real listX: sidebarShown ? Look.sidebarWidth : 0
    readonly property real listWidth: width >= 820 ? Look.listWidth : Math.min(Look.listWidth, Math.max(180, Math.round((width - listX) * 0.40)))
    readonly property real noteX: listX + listWidth + 1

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
    property double lastLoadedAt: 0
    onActiveChanged: {
        if (active) {
            menusOpen = 0;
            if (Date.now() - lastLoadedAt >= 500)
                sync();
        } else {
            flush();
        }
    }

    readonly property var rowByKey: {
        const m = Object.create(null);
        for (let i = 0; i < rows.length; ++i)
            m[rows[i].key] = rows[i];
        return m;
    }
    function keyOf(folder, id) {
        return folder + "/" + id;
    }
    function rowOf(key) {
        return (key && rowByKey[key]) ? rowByKey[key] : null;
    }
    function makeRow(folder, id, note) {
        const row = Logic.entry(folder, id, note);
        row.key = keyOf(folder, id);
        return row;
    }
    function dateOf(row) {
        return Prefs.sortBy === "created" && row.folder !== Logic.deleted ? row.created : row.modified;
    }
    // An id no note in a folder has yet.
    function freeId(folder, id) {
        let free = id;
        for (let n = 2; rowOf(keyOf(folder, free)) !== null; ++n)
            free = id + "-" + n;
        return free;
    }
    function fresh() {
        const stamp = Date.now();
        return { created: stamp, modified: stamp, pinned: false, deleted: 0, from: "", extra: [], paragraphs: [Logic.paragraph(Prefs.firstLine, "")] };
    }

    // Reads everything kept; what was deleted thirty days ago goes.
    function load() {
        const made = [], stamp = Date.now();
        let items = [];
        if (typeof Store.readSummariesJson === "function") {
            try {
                const parsed = JSON.parse(Store.readSummariesJson());
                items = Array.isArray(parsed) ? parsed : [];
            } catch (e) {
                items = typeof Store.readSummaries === "function" ? Array.from(Store.readSummaries()) : Array.from(Store.read());
            }
        } else {
            items = typeof Store.readSummaries === "function" ? Array.from(Store.readSummaries()) : Array.from(Store.read());
        }
        const used = [];
        for (let i = 0; i < items.length; ++i) {
            const file = items[i];
            const row = (file.text !== undefined && (file.fallback || file.title === undefined))
                ? Logic.entryFromText(file.folder, file.id, file.text, file.stamp)
                : file;
            if (row.key === undefined)
                row.key = keyOf(file.folder, file.id);
            if (row.stamp === undefined)
                row.stamp = file.stamp;
            if (row.created === undefined)
                row.created = row.stamp;
            if (row.modified === undefined)
                row.modified = row.stamp;
            if (row.folder === Logic.deleted && Logic.expired([row], stamp).length > 0) {
                Store.remove(file.folder, file.id);
            } else {
                made.push(row);
                const pics = row.pictures;
                if (pics && pics.length > 0) {
                    for (let p = 0; p < pics.length; ++p)
                        used.push(pics[p]);
                }
            }
        }
        folderNames = Array.from(Store.folders());
        smartFolders = Array.from(Store.smartFolders());
        rows = made;
        lastLoadedAt = Date.now();
        // Pictures no note shows any more go.
        Store.prune(used);
        if (ready)
            settle();
    }
    // What is kept, looked at again (the Store says its directories
    // changed, or the window came forward): notes another program made,
    // changed or took away are listed, read again and dropped. The note
    // being written in here stays as it is here until it is saved.
    function sync() {
        if (!ready)
            return;
        const seen = Object.create(null);
        for (const file of Array.from(Store.stamps()))
            seen[keyOf(file.folder, file.id)] = file;
        const made = [];
        let changed = false, shown = null, gone = false;
        const reread = [];
        for (const row of rows) {
            const file = seen[row.key];
            delete seen[row.key];
            const mine = row.key === chosen;
            if (row.unsaved || (mine && dirty) || windowOf(row.key)?.dirty || (file !== undefined && file.stamp === row.stamp)) {
                made.push(row);
                continue;
            }
            const note = file !== undefined ? read(row) : null;
            changed = true;
            if (note === null) {
                gone = gone || mine;
                windowOf(row.key)?.gone();
                continue;
            }
            const again = makeRow(row.folder, row.id, note);
            again.stamp = file.stamp;
            made.push(again);
            if (mine)
                shown = note;
            reread.push(row.key);
        }
        for (const key of Object.keys(seen)) {
            const file = seen[key];
            const note = read(file);
            if (note === null)
                continue;
            const row = makeRow(file.folder, file.id, note);
            row.stamp = file.stamp;
            made.push(row);
            changed = true;
        }
        const names = Array.from(Store.folders());
        if (names.join("/") !== folderNames.join("/"))
            folderNames = names;
        if (folder !== Logic.everything && folder !== Logic.deleted && !folder.startsWith(Logic.smartPrefix) && !names.includes(folder))
            folder = Logic.home;
        if (!changed)
            return;
        if (gone) {
            chosen = "";
            open = null;
        }
        rows = made;
        if (shown !== null)
            putBack(shown);
        for (const key of reread)
            echo(key);
        settle();
    }
    // The note in the editor, as it now is on disk: the insertion point
    // where it was, as near as can be.
    function putBack(note) {
        const at = pane.edit.cursorPosition, top = pane.scrolled;
        open = note;
        const r = rowOf(chosen);
        openStamp = (note && note._diskStamp) ? note._diskStamp : (r ? (r.stamp || 0) : 0);
        hands.setParagraphs(note.paragraphs);
        pane.edit.cursorPosition = Math.min(at, pane.edit.length);
        pane.scrolled = top;
        if (finding)
            pane.recount();
    }

    // The notes open in windows of their own.
    property var windows: []
    function windowOf(key) {
        return windows.find(each => each.key === key) ?? null;
    }
    // A note in a window of its own (two clicks in the list, Window ▸
    // Open Note in New Window): made, or brought forward if it has one.
    function openWindow(key) {
        const row = rowOf(key);
        if (!row)
            return;
        if (row.locked && !unlockedPasswords[key]) {
            choose(key);
            return;
        }
        const has = windowOf(key);
        if (has) {
            App.activate(has);
            return;
        }
        // What is being written here is on disk first: the window reads
        // it from there.
        if (key === chosen) {
            if (!flush())
                return;
            if (row.unsaved && open && !keep(row, open, false))
                return;
        }
        const made = noteMaker.createObject(null, { main: win, key: key, frameName: App.frameFor(key) });
        if (!made)
            return;
        windows = windows.concat([made]);
        made.visible = true;
        App.activate(made);
    }
    // A window's note, written: listed anew, and shown here as it now is
    // if it is the one chosen. Returns false if disk write failed or conflicted.
    function keepFrom(from) {
        const row = rowOf(from.key);
        if (!row)
            return false;
        const expected = (from.openStamp && from.openStamp > 0) ? from.openStamp : (row.stamp || 0);
        if (!keep(row, from.open, false, false, false, expected, from))
            return false;
        const updated = rowOf(from.key);
        if (updated && from.openStamp !== undefined)
            from.openStamp = updated.stamp || 0;
        if (from.key === chosen && !dirty) {
            const note = read(row);
            if (note)
                putBack(note);
        }
        return true;
    }
    // What was written here (or changed on disk) shown in the note's own
    // window too; a note that goes by another key now keeps its window.
    function echo(key) {
        const has = windowOf(key);
        if (has && !has.dirty)
            has.reread();
    }
    property var pendingUndoRekeys_: null
    function rekeyUndoState(rekeyKey, remapFolder) {
        const mapEntry = (e) => {
            if (!e) return e;
            const out = Object.assign({}, e);
            if (out.key) out.key = rekeyKey(out.key);
            if (out.currentKey) out.currentKey = rekeyKey(out.currentKey);
            if (out.restoredKey) out.restoredKey = rekeyKey(out.restoredKey);
            if (out.trashKey) out.trashKey = rekeyKey(out.trashKey);
            if (remapFolder) {
                if (out.fromFolder) out.fromFolder = remapFolder(out.fromFolder);
                if (out.toFolder) out.toFolder = remapFolder(out.toFolder);
            }
            return out;
        };
        noteUndoState = {
            undo: (noteUndoState.undo || []).map(mapEntry),
            redo: (noteUndoState.redo || []).map(mapEntry),
            limit: noteUndoState.limit,
        };
    }
    function rekey(from, to) {
        if (from !== to) {
            if (pendingUndoRekeys_ !== null)
                pendingUndoRekeys_.push({ from: from, to: to });
            else
                rekeyUndoState((k) => k === from ? to : k, null);
        }
        const has = windowOf(from);
        if (!has)
            return;
        has.key = to;
        has.reread();
    }
    // A window closed. One left holding a note with nothing in it takes
    // the note with it, unless it is the one chosen here. With this
    // window closed too, the last to go ends Notes.
    function closed(from, key) {
        windows = windows.filter(each => each !== from);
        const row = key !== "" && key !== chosen ? rowOf(key) : null;
        if (row && row.folder !== Logic.deleted) {
            const note = read(row);
            if (note && Logic.isEmpty(note)) {
                Store.remove(row.folder, row.id);
                rows = rows.filter(entry => entry.key !== key);
            }
        }
        from.destroy(1000);
        if (!visible && windows.length === 0)
            Qt.callLater(Qt.quit);
    }
    // This window back (closed while notes had windows of their own).
    function showMain() {
        closingForSure = false;
        visible = true;
        App.activate(win);
    }
    function toggleFolders() {
        sidebarShown = !sidebarShown;
    }
    property bool closingForSure: false
    readonly property bool alertOpen: alert.visible
    readonly property bool sketchOpen: pane.sketchOpen
    readonly property bool canUndoSketch: pane.canUndoSketch
    function undoSketchStroke() { pane.undoSketchStroke(); }
    function quit() {
        for (const each of windows) {
            if (!each.flush() || (each.pane && each.pane.sketchOpen && each.pane.hasSketchStrokes)) {
                App.activate(each);
                each.close();
                return;
            }
        }
        guardLeave(() => {
            win.closingForSure = true;
            Qt.quit();
        });
    }
    function read(row) {
        const file = Store.one(row.folder, row.id);
        if (file.text === undefined)
            return null;
        const parsed = Logic.parse(file.text, file.stamp);
        parsed._diskStamp = file.stamp || 0;
        if (parsed.locked && parsed.lockPayload) {
            const pw = unlockedPasswords[keyOf(row.folder, row.id)];
            if (pw) {
                const res = Store.decryptNote(parsed.lockPayload, pw);
                if (res && res.ok) {
                    const plain = Logic.parse(res.text, file.stamp);
                    plain.created = parsed.created;
                    plain.modified = parsed.modified;
                    plain.pinned = parsed.pinned;
                    plain.deleted = parsed.deleted;
                    plain.from = parsed.from;
                    plain.lockHint = parsed.lockHint;
                    plain.locked = false;
                    plain._diskStamp = file.stamp || 0;
                    return plain;
                }
            }
        }
        return parsed;
    }

    // The note in the editor, written if it was changed. Returns false if saving failed.
    function flush() {
        saver.stop();
        return dirty ? save() : true;
    }
    function reportSaveError(msg) {
        notesSaveErrorBanner.message = String(msg || "Couldn’t save changes. Check that the Notes folder is writable.");
        notesSaveErrorTimer.restart();
    }
    function save() {
        const row = rowOf(chosen);
        if (!row || !open || isLockedCover) {
            dirty = false;
            return true;
        }
        open.paragraphs = Array.from(hands.paragraphs());
        open.modified = Date.now();
        const expected = openStamp > 0 ? openStamp : (row.stamp || 0);
        if (keep(row, open, false, false, false, expected, null)) {
            const updated = rowOf(row.key);
            openStamp = updated ? (updated.stamp || 0) : 0;
            dirty = false;
            openChanged();
            echo(row.key);
            return true;
        }
        dirty = true;
        return false;
    }
    function promptNoteConflict(row, note, fromWindow) {
        const key = keyOf(row.folder, row.id);
        const title = row.title || Logic.titleOf(note) || qsTr("Untitled");
        const tag = "noteConflict:" + key;
        const isMain = !fromWindow && key === chosen;
        saver.stop();
        alert.ask(
            qsTr("The note “%1” has been changed outside this window.").arg(title),
            qsTr("Another application or window saved newer changes to this note. You can keep both versions as separate notes, overwrite the version on disk, or revert to the version on disk."),
            [
                { text: qsTr("Keep Both"), role: "both", primary: true },
                { text: qsTr("Overwrite"), role: "overwrite", discard: true },
                { text: qsTr("Revert to Disk"), role: "revert", cancel: true }
            ],
            (role) => {
                const curRow = rowOf(key) || row;
                if (role === "both") {
                    const copyId = freeId(curRow.folder, curRow.id + "-conflict");
                    const copyRow = { folder: curRow.folder, id: copyId, stamp: 0, lockHint: curRow.lockHint || "" };
                    if (keep(copyRow, note, false, false, true, 0, null)) {
                        const diskNote = read(curRow);
                        if (diskNote) {
                            const refreshed = makeRow(curRow.folder, curRow.id, diskNote);
                            refreshed.stamp = Store.stampOf(curRow.folder, curRow.id);
                            rows = rows.map(e => e.key === key ? refreshed : e);
                            if (isMain) {
                                dirty = false;
                                putBack(diskNote);
                            }
                            echo(key);
                        }
                        if (fromWindow && typeof fromWindow.reread === "function")
                            fromWindow.reread();
                    }
                } else if (role === "overwrite") {
                    if (keep(curRow, note, false, false, true, 0, fromWindow)) {
                        const updated = rowOf(key);
                        if (isMain) {
                            openStamp = updated ? (updated.stamp || 0) : 0;
                            dirty = false;
                            openChanged();
                        }
                        if (fromWindow) {
                            if (fromWindow.openStamp !== undefined)
                                fromWindow.openStamp = updated ? (updated.stamp || 0) : 0;
                            fromWindow.dirty = false;
                        }
                        echo(key);
                    }
                } else if (role === "revert") {
                    const diskNote = read(curRow);
                    if (diskNote) {
                        const refreshed = makeRow(curRow.folder, curRow.id, diskNote);
                        refreshed.stamp = Store.stampOf(curRow.folder, curRow.id);
                        rows = rows.map(e => e.key === key ? refreshed : e);
                        if (isMain) {
                            dirty = false;
                            putBack(diskNote);
                        }
                        if (fromWindow && typeof fromWindow.reread === "function")
                            fromWindow.reread();
                        echo(key);
                    }
                }
            },
            tag);
    }
    // A note put on disk and in the list. If the note is unlocked in memory
    // (has an entry in unlockedPasswords), re-encrypt before writing so plaintext
    // never touches disk while locked. Returns false if disk write fails or conflicts.
    function keep(row, note, unsaved, alreadyWritten, forceOverwrite, expectedStamp, fromWindow) {
        const key = keyOf(row.folder, row.id);
        if (!unsaved && !alreadyWritten && !forceOverwrite && expectedStamp !== undefined && expectedStamp > 0) {
            if (typeof Store.stampOf === "function") {
                const liveStamp = Store.stampOf(row.folder, row.id);
                if (liveStamp > 0 && liveStamp !== expectedStamp) {
                    promptNoteConflict(row, note, fromWindow || null);
                    return false;
                }
            }
        }
        let toStore = note;
        const pw = unlockedPasswords[key];
        if (!unsaved && pw && note && !note.locked) {
            const payload = Store.encryptNote(Logic.serialize(note), pw);
            if (payload !== "")
                toStore = Logic.lockedNote(note, payload, note.lockHint || row.lockHint || "");
        }
        if (!unsaved && !alreadyWritten && !Store.write(row.folder, row.id, Logic.serialize(toStore))) {
            console.warn("Notes: couldn’t write", key);
            reportSaveError(qsTr("Couldn’t save note. Check that the Notes folder is writable."));
            return false;
        }
        const made = makeRow(row.folder, row.id, toStore);
        made.unsaved = unsaved;
        // When its file was written, as the disk has it: sync() tells by
        // this what another program changed.
        made.stamp = unsaved ? 0 : Store.stampOf(row.folder, row.id);
        rows = rows.some(entry => entry.key === made.key) ? rows.map(entry => entry.key === made.key ? made : entry) : [made].concat(rows);
        return true;
    }
    function lockNote(key) {
        const targetKey = key || chosen;
        const row = rowOf(targetKey);
        if (!row || row.folder === Logic.deleted || row.locked)
            return;
        const mine = targetKey === chosen;
        windowOf(targetKey)?.flush();
        if (mine)
            flush();
        const note = mine ? open : read(row);
        if (!note)
            return;
        lockSheet.askSet(row.title, (pw, hint) => {
            const payload = Store.encryptNote(Logic.serialize(note), pw);
            if (payload === "")
                return false;
            const locked = Logic.lockedNote(note, payload, hint);
            if (!keep(row, locked, false))
                return false;
            const own = windowOf(targetKey);
            if (own)
                own.gone();
            if (mine)
                show(targetKey, locked);
            return true;
        });
    }
    function unlockChosen(password) {
        if (!isLockedCover || !open || !open.lockPayload)
            return;
        const res = Store.decryptNote(open.lockPayload, password);
        if (!res || !res.ok) {
            lockedView.fail("Incorrect password. Try again.");
            return;
        }
        const next = Object.assign({}, unlockedPasswords);
        next[chosen] = password;
        unlockedPasswords = next;
        const row = rowOf(chosen);
        const plain = row ? read(row) : null;
        if (plain) {
            show(chosen, plain);
            focusNote();
        }
    }
    function removeLock(key) {
        const targetKey = key || chosen;
        const row = rowOf(targetKey);
        if (!row || !row.locked)
            return;
        const mine = targetKey === chosen;
        windowOf(targetKey)?.flush();
        if (mine)
            flush();
        lockSheet.askRemove(row.title, (pw) => {
            const file = Store.one(row.folder, row.id);
            if (file.text === undefined)
                return false;
            const raw = Logic.parse(file.text, file.stamp);
            if (!raw.locked || !raw.lockPayload)
                return false;
            const res = Store.decryptNote(raw.lockPayload, pw);
            if (!res || !res.ok)
                return false;
            const plain = Logic.parse(res.text, file.stamp);
            plain.created = raw.created;
            plain.modified = Date.now();
            plain.pinned = raw.pinned;
            plain.deleted = raw.deleted;
            plain.from = raw.from;
            plain.locked = false;
            plain.lockTitle = "";
            plain.lockHint = "";
            plain.lockPayload = "";
            if (!keep(row, plain, false))
                return false;
            const next = Object.assign({}, unlockedPasswords);
            delete next[targetKey];
            unlockedPasswords = next;
            if (mine) {
                show(targetKey, plain);
                focusNote();
            }
            echo(targetKey);
            return true;
        });
    }
    function closeAllLockedNotes() {
        flush();
        const keys = Object.keys(unlockedPasswords);
        for (const k of keys) {
            const own = windowOf(k);
            if (own) {
                own.flush();
                own.gone();
            }
        }
        unlockedPasswords = ({});
        if (chosen !== "" && isChosenLocked) {
            const row = rowOf(chosen);
            const locked = row ? read(row) : null;
            if (locked)
                show(chosen, locked);
        }
    }
    // Leaving the chosen note: written, or forgotten if nothing is in it.
    function finishLeave() {
        pane.forceCloseSketch();
        const row = rowOf(chosen);
        if (row && open && !dirty && row.folder !== Logic.deleted && Logic.isEmpty(open) && !windowOf(row.key)) {
            Store.remove(row.folder, row.id);
            rows = rows.filter(entry => entry.key !== row.key);
        }
        dirty = false;
        chosen = "";
        open = null;
    }
    function guardLeave(onProceed) {
        if (pane.sketchOpen && pane.hasSketchStrokes) {
            pane.requestCloseSketch(() => guardLeave(onProceed));
            return false;
        }
        pane.forceCloseSketch();
        if (!flush()) {
            const title = rowOf(chosen)?.title || qsTr("Untitled");
            alert.ask(
                qsTr("The note “%1” could not be saved.").arg(title),
                qsTr("Check that the Notes folder is writable and has free space. You can stay on this note, export a copy elsewhere, or discard your unsaved changes."),
                [
                    { text: qsTr("Stay"), role: "cancel", primary: true, cancel: true },
                    { text: qsTr("Export Copy…"), role: "export" },
                    { text: qsTr("Discard Changes"), role: "discard", discard: true }
                ],
                (role) => {
                    if (role === "export") {
                        win.exportMarkdown();
                    } else if (role === "discard") {
                        win.dirty = false;
                        finishLeave();
                        if (onProceed)
                            onProceed();
                    }
                });
            return false;
        }
        finishLeave();
        if (onProceed)
            onProceed();
        return true;
    }
    function leave() {
        return guardLeave(null);
    }
    function show(key, note) {
        chosen = key;
        open = note;
        const r = rowOf(key);
        openStamp = (note && note._diskStamp) ? note._diskStamp : (r ? (r.stamp || 0) : 0);
        dirty = false;
        hands.setParagraphs(note && !note.locked ? note.paragraphs : []);
        pane.toTop();
        if (note && note.locked)
            lockedView.reset(Logic.titleOf(note), note.lockHint || "");
        if (finding)
            pane.recount();
    }
    function choose(key) {
        if (key === chosen)
            return;
        formatShown = false;
        guardLeave(() => {
            const row = rowOf(key);
            const note = row ? read(row) : null;
            if (row && note)
                show(key, note);
            else
                show("", null);
        });
    }
    // What is chosen is always something listed: when it isn't (another
    // folder, a search, a note gone), the first that is.
    function settle() {
        if (chosen !== "" && order.includes(chosen))
            return;
        // (A note being written in that a search no longer finds stays.)
        if (found && chosen !== "" && rowOf(chosen) !== null && pane.edit.activeFocus)
            return;
        if (order.length > 0)
            choose(order[0]);
        else if (chosen !== "")
            choose("");
    }
    function step(by) {
        if (order.length === 0)
            return;
        const at = order.indexOf(chosen);
        choose(order[Math.max(0, Math.min(order.length - 1, at < 0 ? 0 : at + by))]);
    }
    function chooseFolder(key) {
        if (found)
            endSearch();
        if (folder === key && selectedTags.length === 0 && !allTagsMode)
            return;
        const apply = () => {
            selectedTags = [];
            allTagsMode = false;
            folder = key;
            settle();
        };
        if (chosen !== "" && ((pane.sketchOpen && pane.hasSketchStrokes) || dirty)) {
            guardLeave(apply);
            return;
        }
        apply();
    }
    function toggleTag(name) {
        if (found)
            endSearch();
        if (name === "") {
            allTagsMode = !allTagsMode;
            selectedTags = [];
            settle();
            return;
        }
        allTagsMode = false;
        const low = name.toLowerCase();
        const has = selectedTags.some(t => t.toLowerCase() === low);
        selectedTags = has ? selectedTags.filter(t => t.toLowerCase() !== low) : selectedTags.concat([name]);
        settle();
    }
    function applyTagEdit(oldTag, newTag) {
        const low = String(oldTag || "").toLowerCase();
        if (!low)
            return;
        flush();
        for (const each of windows)
            each.flush();
        const targets = rows.filter(r => r.folder !== Logic.deleted && !r.locked && (r.tags || []).some(t => t.toLowerCase() === low));
        for (const row of targets) {
            const mine = row.key === chosen;
            const note = mine ? open : read(row);
            if (!note)
                continue;
            if (!Logic.replaceTagInNote(note, oldTag, newTag))
                continue;
            note.modified = Date.now();
            if (!keep(row, note, false))
                continue;
            if (mine)
                putBack(note);
            echo(row.key);
        }
        if (newTag === "") {
            selectedTags = selectedTags.filter(t => t.toLowerCase() !== low);
        } else {
            selectedTags = selectedTags.map(t => t.toLowerCase() === low ? newTag : t);
        }
        settle();
    }
    function renameTag(oldTag) {
        if (!oldTag)
            return;
        renameSheet.ask(oldTag, (wanted) => {
            const clean = String(wanted || "").replace(/^#+/, "").trim();
            if (!/^[A-Za-z][A-Za-z0-9_-]*$/.test(clean)) {
                alert.ask(qsTr("Invalid Tag Name"), qsTr("Tags must start with a letter and use only letters, numbers, hyphens, or underscores."),
                    [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
                return;
            }
            if (clean === oldTag)
                return;
            applyTagEdit(oldTag, clean);
        }, "Rename Tag");
    }
    function deleteTag(tag) {
        if (!tag)
            return;
        alert.ask(qsTr("Delete “#%1”?").arg(tag), qsTr("This tag will be removed from all notes that contain it."),
            [{ text: qsTr("Delete Tag"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role === "delete")
                    applyTagEdit(tag, "");
            });
    }
    function setViewMode(mode) {
        viewMode = (mode === "gallery" || mode === "attachments") ? mode : "list";
        if (ready && viewMode !== "attachments")
            kept.viewMode = viewMode;
    }
    function openFromGallery(key) {
        choose(key);
        setViewMode("list");
        focusNote();
    }
    onFolderChanged: if (ready) kept.folder = folder
    onFormatShownChanged: if (!formatShown && !alert.visible) focusNote()
    onListedChanged: Qt.callLater(win.settle)
    onPinnedShutChanged: {
        if (ready)
            kept.pinnedShut = pinnedShut;
        Qt.callLater(win.settle);
    }

    function newNote() {
        endSearch();
        formatShown = false;
        guardLeave(() => {
            if (folder === Logic.deleted || folder.startsWith(Logic.smartPrefix))
                folder = Logic.home;
            const target = folder === Logic.everything ? Logic.home : folder;
            const note = fresh();
            const row = { folder: target, id: freeId(target, Logic.newId(note.created)) };
            keep(row, note, true);
            show(keyOf(row.folder, row.id), note);
            focusNote();
        });
    }
    function quickNote() {
        endSearch();
        formatShown = false;
        if (Prefs.resumeQuickNote && Prefs.lastQuickNote !== "") {
            const existing = rowOf(Prefs.lastQuickNote);
            if (existing && existing.folder !== Logic.deleted) {
                folder = existing.folder;
                choose(existing.key);
                focusNote();
                return;
            }
        }
        newNote();
        Prefs.lastQuickNote = chosen;
    }
    function duplicateNote(key) {
        const k = key || chosen;
        const srcRow = rowOf(k);
        if (!srcRow || srcRow.folder === Logic.deleted || srcRow.locked)
            return;
        if (k === chosen)
            flush();
        const own = windowOf(k);
        if (own)
            own.flush();
        const raw = Store.one(srcRow.folder, srcRow.id);
        if (raw.text === undefined)
            return;
        const stamp = Date.now();
        const copy = Logic.parse(raw.text, stamp);
        copy.created = stamp;
        copy.modified = stamp;
        copy.pinned = false;
        copy.deleted = 0;
        if (copy.paragraphs && copy.paragraphs.length > 0 && copy.paragraphs[0].runs && copy.paragraphs[0].runs.length > 0) {
            const lastRun = copy.paragraphs[0].runs[copy.paragraphs[0].runs.length - 1];
            if (typeof lastRun.text === "string" && lastRun.text.trim() !== "")
                lastRun.text = lastRun.text + " copy";
        }
        const target = srcRow.folder;
        const newRow = { folder: target, id: freeId(target, Logic.newId(stamp)) };
        keep(newRow, copy, true);
        show(keyOf(newRow.folder, newRow.id), copy);
        focusNote();
    }
    // Into Recently Deleted; from there, for good (asked first).
    function deleteAllInTrash() {
        const trashed = notes.filter(n => n.folder === Logic.deleted);
        if (trashed.length === 0)
            return;
        const msg = trashed.length === 1
            ? qsTr("Are you sure you want to permanently delete 1 note in Recently Deleted?")
            : qsTr("Are you sure you want to permanently delete all %1 notes in Recently Deleted?").arg(trashed.length);
        alert.ask(msg, qsTr("You can’t undo this action."),
            [{ text: qsTr("Delete All"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role !== "delete")
                    return;
                for (const item of trashed)
                    drop(item.key, true);
            });
    }
    function deleteNote(key) {
        const row = rowOf(key);
        if (!row)
            return;
        if (row.folder === Logic.deleted) {
            alert.ask(qsTr("Are you sure you want to delete this note permanently?"), qsTr("You can’t undo this action."),
                [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                (role) => {
                    if (role === "delete")
                        drop(key, true);
                });
            return;
        }
        drop(key, false);
    }
    // Note-level Undo/Redo stack (Delete to Recently Deleted, Move to folder, Pin/Unpin).
    // Permanent deletes from Recently Deleted are not undoable and never pushed.
    property var noteUndoState: Undo.createState(50)
    readonly property bool canUndoNoteAction: Undo.canUndo(noteUndoState)
    readonly property bool canRedoNoteAction: Undo.canRedo(noteUndoState)
    readonly property string undoNoteActionLabel: Undo.undoLabel(noteUndoState)
    readonly property string redoNoteActionLabel: Undo.redoLabel(noteUndoState)

    function pushNoteUndo(entry) {
        noteUndoState = Undo.push(noteUndoState, entry);
    }
    function applyNoteUndoEntry(rawEntry, direction) {
        if (!rawEntry) return "gone";
        const entry = Object.assign({}, rawEntry);
        if (direction === "undo") {
            if (entry.kind === "delete") {
                const row = rowOf(entry.trashKey);
                if (!row || row.folder !== Logic.deleted) return "gone";
                const note = row.key === chosen ? open : read(row);
                if (!note) return "gone";
                const target = entry.fromFolder && folderNames.includes(entry.fromFolder) && entry.fromFolder !== Logic.deleted
                    ? entry.fromFolder : Logic.home;
                const restored = Object.assign({}, note, { deleted: 0, from: "", pinned: Boolean(entry.wasPinned) });
                const back = { folder: target, id: freeId(target, row.id) };
                if (!keep(back, restored, false)) {
                    reportSaveError(qsTr("Couldn’t undo delete into “%1”. The note remains in Recently Deleted.").arg(target));
                    return "refused";
                }
                if (!Store.remove(row.folder, row.id))
                    return "refused";
                const backKey = keyOf(back.folder, back.id);
                rows = rows.filter(r => r.key !== row.key);
                rekey(row.key, backKey);
                entry.restoredKey = backKey;
                if (chosen === row.key) { chosen = ""; open = null; }
                if (folder !== target) chooseFolder(target);
                choose(backKey);
                return { status: "ok", entry: entry };
            }
            if (entry.kind === "move") {
                const row = rowOf(entry.currentKey);
                if (!row) return "gone";
                if (!folderNames.includes(entry.fromFolder) && entry.fromFolder !== Logic.deleted) return "gone";
                const movedKey = moveNote(entry.currentKey, entry.fromFolder, false, entry.wasDeleted, entry.wasFrom);
                if (!movedKey) return "refused";
                entry.currentKey = movedKey;
                if (folder !== entry.fromFolder) chooseFolder(entry.fromFolder);
                choose(movedKey);
                return { status: "ok", entry: entry };
            }
            if (entry.kind === "pin") {
                const row = rowOf(entry.key);
                if (!row || row.folder === Logic.deleted) return "gone";
                const mine = entry.key === chosen;
                const note = mine ? open : read(row);
                if (!note) return "gone";
                const prev = Boolean(note.pinned);
                note.pinned = Boolean(entry.from);
                if (!keep(row, note, false)) { note.pinned = prev; return "refused"; }
                if (mine) openChanged();
                echo(entry.key);
                return "ok";
            }
            return "gone";
        }
        if (entry.kind === "delete") {
            const row = rowOf(entry.restoredKey);
            if (!row || row.folder === Logic.deleted) return "gone";
            const trashKey = drop(entry.restoredKey, false, false);
            if (!trashKey) return "refused";
            entry.trashKey = trashKey;
            return { status: "ok", entry: entry };
        }
        if (entry.kind === "move") {
            const row = rowOf(entry.currentKey);
            if (!row) return "gone";
            if (!folderNames.includes(entry.toFolder) && entry.toFolder !== Logic.deleted) return "gone";
            const movedKey = moveNote(entry.currentKey, entry.toFolder, false);
            if (!movedKey) return "refused";
            entry.currentKey = movedKey;
            return { status: "ok", entry: entry };
        }
        if (entry.kind === "pin") {
            const row = rowOf(entry.key);
            if (!row || row.folder === Logic.deleted) return "gone";
            const mine = entry.key === chosen;
            const note = mine ? open : read(row);
            if (!note) return "gone";
            const prev = Boolean(note.pinned);
            note.pinned = Boolean(entry.to);
            if (!keep(row, note, false)) { note.pinned = prev; return "refused"; }
            if (mine) openChanged();
            echo(entry.key);
            return "ok";
        }
        return "gone";
    }
    function undoNoteAction() {
        pendingUndoRekeys_ = [];
        const res = Undo.undo(noteUndoState, applyNoteUndoEntry);
        const rekeys = pendingUndoRekeys_;
        pendingUndoRekeys_ = null;
        noteUndoState = res.state;
        for (const rk of rekeys)
            rekeyUndoState((k) => k === rk.from ? rk.to : k, null);
        return res.applied;
    }
    function redoNoteAction() {
        pendingUndoRekeys_ = [];
        const res = Undo.redo(noteUndoState, applyNoteUndoEntry);
        const rekeys = pendingUndoRekeys_;
        pendingUndoRekeys_ = null;
        noteUndoState = res.state;
        for (const rk of rekeys)
            rekeyUndoState((k) => k === rk.from ? rk.to : k, null);
        return res.applied;
    }

    function drop(key, forGood, recordUndo) {
        const shouldRecord = recordUndo !== false;
        const at = order.indexOf(key);
        const next = at >= 0 ? (order[at + 1] ?? order[at - 1] ?? "") : "";
        const mine = key === chosen;
        // Flush any edits in the note's own window or main pane BEFORE deleting anything;
        // if saving fails, abort without destroying the secondary window or losing edits.
        const own = windowOf(key);
        if (own && !own.flush())
            return "";
        if (mine && !flush())
            return "";
        const row = rowOf(key);
        if (!row)
            return "";
        const note = mine ? open : read(row);
        const origFolder = row.folder;
        const wasPinned = Boolean(note?.pinned);
        let trashKey = "";
        let trashRow = null;
        if (!forGood && note && !Logic.isEmpty(note)) {
            // Write the Recently Deleted copy BEFORE removing the original so a read-only
            // .deleted folder or full disk never destroys the note.
            const trashed = Object.assign({}, note, { deleted: Date.now(), from: origFolder, pinned: false });
            trashRow = { folder: Logic.deleted, id: freeId(Logic.deleted, row.id) };
            if (!keep(trashRow, trashed, false)) {
                reportSaveError(qsTr("Couldn’t move note to Recently Deleted. The original note was kept."));
                return "";
            }
            trashKey = keyOf(trashRow.folder, trashRow.id);
        }
        if (!Store.remove(row.folder, row.id)) {
            if (trashRow) {
                Store.remove(trashRow.folder, trashRow.id);
                rows = rows.filter(entry => entry.key !== trashKey);
            }
            reportSaveError(qsTr("Couldn’t delete note. Check that the folder is writable."));
            return "";
        }
        if (own)
            own.gone();
        if (mine) {
            chosen = "";
            open = null;
        }
        if (unlockedPasswords[key]) {
            const nextPw = Object.assign({}, unlockedPasswords);
            delete nextPw[key];
            unlockedPasswords = nextPw;
        }
        rows = rows.filter(entry => entry.key !== key);
        if (shouldRecord && trashKey !== "") {
            pushNoteUndo({
                kind: "delete",
                label: qsTr("Delete Note"),
                fromFolder: origFolder,
                wasPinned: wasPinned,
                trashKey: trashKey,
                restoredKey: "",
            });
        }
        if (mine) {
            if (next !== "" && rowOf(next))
                choose(next);
            else
                settle();
        }
        return trashKey;
    }
    // A deleted note back where it was, or in Notes if that is gone.
    function recover(key) {
        const row = rowOf(key);
        if (!row || row.folder !== Logic.deleted)
            return;
        const mine = key === chosen;
        windowOf(key)?.flush();
        const note = mine ? open : read(row);
        if (!note)
            return;
        const target = note.from !== "" && folderNames.includes(note.from) && note.from !== Logic.deleted ? note.from : Logic.home;
        const restored = Object.assign({}, note, { deleted: 0, from: "" });
        const back = { folder: target, id: freeId(target, row.id) };
        // Write into destination folder BEFORE removing from Recently Deleted.
        if (!keep(back, restored, false)) {
            reportSaveError(qsTr("Couldn’t recover note to “%1”. It remains in Recently Deleted.").arg(target));
            return;
        }
        Store.remove(row.folder, row.id);
        if (mine) {
            chosen = "";
            open = null;
        }
        rows = rows.filter(entry => entry.key !== key);
        rekey(key, keyOf(back.folder, back.id));
        settle();
    }
    function togglePin(key, recordUndo) {
        const shouldRecord = recordUndo !== false;
        const row = rowOf(key);
        if (!row || row.folder === Logic.deleted)
            return false;
        const mine = key === chosen;
        windowOf(key)?.flush();
        if (mine)
            flush();
        const note = mine ? open : read(row);
        if (!note)
            return false;
        const wasPinned = Boolean(note.pinned);
        note.pinned = !wasPinned;
        if (!keep(row, note, false)) {
            note.pinned = wasPinned;
            return false;
        }
        if (shouldRecord) {
            pushNoteUndo({
                kind: "pin",
                label: note.pinned ? qsTr("Pin Note") : qsTr("Unpin Note"),
                key: key,
                from: wasPinned,
                to: !wasPinned,
            });
        }
        if (mine)
            openChanged();
        echo(key);
        return true;
    }
    function moveNote(key, target, recordUndo, restoreDeletedAt, restoreFrom) {
        const shouldRecord = recordUndo !== false;
        const row = rowOf(key);
        if (!row || row.folder === target || (target !== Logic.deleted && !folderNames.includes(target)))
            return "";
        const mine = key === chosen;
        const own = windowOf(key);
        if (own && !own.flush())
            return "";
        if (mine && !flush())
            return "";
        const note = mine ? open : read(row);
        if (!note)
            return "";
        const origFolder = row.folder;
        const copyNote = target === Logic.deleted
            ? Object.assign({}, note, { deleted: restoreDeletedAt || Date.now(), from: restoreFrom || origFolder, pinned: false })
            : (origFolder === Logic.deleted
                ? Object.assign({}, note, { deleted: 0, from: "" })
                : Object.assign({}, note));
        const moved = { folder: target, id: freeId(target, row.id) };
        const movedKey = keyOf(moved.folder, moved.id);
        const pw = unlockedPasswords[key];
        if (pw) {
            const next = Object.assign({}, unlockedPasswords);
            next[movedKey] = pw;
            unlockedPasswords = next;
        }
        // Write to target folder BEFORE removing source note so a read-only target never loses the note.
        if (!keep(moved, copyNote, false)) {
            if (pw) {
                const rollback = Object.assign({}, unlockedPasswords);
                delete rollback[movedKey];
                unlockedPasswords = rollback;
            }
            reportSaveError(qsTr("Couldn’t move note to “%1”. The original note was kept.").arg(target));
            return "";
        }
        if (!Store.remove(row.folder, row.id)) {
            Store.remove(moved.folder, moved.id);
            rows = rows.filter(entry => entry.key !== movedKey);
            if (pw) {
                const rollback = Object.assign({}, unlockedPasswords);
                delete rollback[movedKey];
                unlockedPasswords = rollback;
            }
            reportSaveError(qsTr("Couldn’t remove original note from “%1”. The move was rolled back.").arg(origFolder));
            return "";
        }
        if (pw) {
            const clean = Object.assign({}, unlockedPasswords);
            delete clean[key];
            unlockedPasswords = clean;
        }
        rows = rows.filter(entry => entry.key !== key);
        rekey(key, movedKey);
        if (shouldRecord) {
            pushNoteUndo({
                kind: "move",
                label: qsTr("Move Note"),
                fromFolder: origFolder,
                toFolder: target,
                currentKey: movedKey,
                wasDeleted: origFolder === Logic.deleted ? (note.deleted || 0) : 0,
                wasFrom: origFolder === Logic.deleted ? (note.from || "") : "",
            });
        }
        if (mine) {
            // It stays open if it is still listed; else the next is.
            chosen = movedKey;
            Qt.callLater(win.settle);
        }
        return movedKey;
    }

    // The drag let go: over a folder, the note goes there (into Recently
    // Deleted as Delete does it).
    function dropDragged() {
        const key = dragged, target = dropFolder;
        dragged = "";
        if (key === "" || target === "")
            return;
        if (target === Logic.deleted)
            deleteNote(key);
        else
            moveNote(key, target);
    }
    function newFolder() {
        endSearch();
        const suggested = Logic.freeName(folderNames);
        folderSheet.ask(qsTr("New Folder"), suggested, (wanted) => {
            const fault = Logic.nameFault(wanted, folderNames);
            if (fault !== "") {
                alert.ask(wanted === "" ? qsTr("A folder needs a name.") : qsTr("The name “%1” can’t be used.").arg(wanted),
                    fault === "That name is taken." ? qsTr("Choose a different name.") : "",
                    [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
                return;
            }
            if (!Store.createFolder(wanted)) {
                reportSaveError(qsTr("Couldn’t create folder “%1”. Check that the Notes folder is writable.").arg(wanted));
                return;
            }
            folderNames = Array.from(Store.folders());
            sidebarShown = true;
            chooseFolder(wanted);
        });
    }
    function askRenameFolder() {
        if (!folderNames.includes(folder))
            return;
        const from = folder;
        renameSheet.ask(from, (wanted) => renameFolder(from, wanted), "Rename");
    }
    function askRenameAttachment(currentName, cb) {
        attachmentRenameSheet.open(currentName, cb);
    }
    function showImportErrors(msg, log) {
        importErrorSheet.open(msg, log);
    }
    function openLearnMoreSmartFolders() {
        learnMoreSmartFoldersSheet.open();
    }
    function openLearnMoreTags() {
        learnMoreTagsSheet.open();
    }
    function openSharedNotesNotify(cb) {
        sharedNotesNotifySheet.open(cb);
    }
    function toggleFolderCollapsed(key) {
        collapsedFolders = collapsedFolders.includes(key)
            ? collapsedFolders.filter(k => k !== key)
            : collapsedFolders.concat([key]);
    }
    function newSubfolder(parentKey) {
        if (!parentKey || !folderNames.includes(parentKey) || parentKey === Logic.home || parentKey === Logic.deleted)
            return;
        endSearch();
        const siblings = folderNames.filter(n => Logic.folderParent(n) === parentKey).map(Logic.folderLeaf);
        const suggested = Logic.freeName(siblings);
        folderSheet.ask(qsTr("New Subfolder"), suggested, (wanted) => {
            const leaf = String(wanted).trim();
            const fault = Logic.subfolderFault(leaf, parentKey, folderNames);
            if (fault !== "") {
                alert.ask(leaf === "" ? qsTr("A folder needs a name.") : qsTr("The name “%1” can’t be used.").arg(leaf),
                    fault === "That name is taken." ? qsTr("Choose a different name.") : "",
                    [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
                return;
            }
            const full = parentKey + "/" + leaf;
            if (!Store.createFolder(full)) {
                reportSaveError(qsTr("Couldn’t create folder “%1”. Check that the parent folder is writable.").arg(leaf));
                return;
            }
            collapsedFolders = collapsedFolders.filter(k => k !== parentKey);
            folderNames = Array.from(Store.folders());
            sidebarShown = true;
            chooseFolder(full);
        });
    }
    function newSmartFolder() {
        endSearch();
        smartComposer.editingId = "";
        smartComposer.folderName = qsTr("New Smart Folder");
        smartComposer.makeSmart = true;
        smartComposer.matchMode = "all";
        smartComposer.rules = [{ kind: "tags", value: "" }];
        smartSheetOpen = true;
    }
    function newSmartFolderFromTags(tagList) {
        endSearch();
        const clean = (Array.isArray(tagList) ? tagList : [tagList])
            .map(t => String(t || "").replace(/^#+/, "").trim())
            .filter(Boolean);
        smartComposer.editingId = "";
        smartComposer.folderName = clean.length > 0
            ? clean.map(t => t.charAt(0).toUpperCase() + t.slice(1)).join(" & ")
            : qsTr("New Smart Folder");
        smartComposer.makeSmart = true;
        smartComposer.matchMode = "all";
        smartComposer.rules = [{ kind: "tags", value: clean.join(", ") }];
        smartSheetOpen = true;
    }
    function editSmartFolder(id) {
        const sf = smartFolders.find(s => s.id === id);
        if (!sf)
            return;
        smartComposer.editingId = sf.id;
        smartComposer.folderName = sf.name || "Smart Folder";
        smartComposer.makeSmart = true;
        smartComposer.matchMode = sf.matchMode || "all";
        smartComposer.rules = (sf.rules && sf.rules.length > 0)
            ? sf.rules.map(r => ({ kind: r.kind || "tags", value: r.value ?? "" }))
            : [{ kind: "tags", value: "" }];
        smartSheetOpen = true;
    }
    function saveSmartFolder(id, name, smart, matchMode, rules) {
        const cleanName = String(name || "").trim() || qsTr("New Smart Folder");
        if (!smart) {
            const fault = Logic.nameFault(cleanName, folderNames);
            if (fault !== "") {
                reportSaveError(fault === "A folder needs a name." ? qsTr("A folder needs a name.")
                    : fault === "That name can’t be used." ? qsTr("That name can’t be used.")
                    : fault === "That name is taken." ? qsTr("That name is taken.") : fault);
                return;
            }
            if (!Store.createFolder(cleanName)) {
                reportSaveError(qsTr("Couldn’t create folder “%1”. Check that your Notes folder is writable.").arg(cleanName));
                return;
            }
            smartSheetOpen = false;
            folderNames = Array.from(Store.folders());
            sidebarShown = true;
            chooseFolder(cleanName);
            return;
        }
        const cleanRules = (rules || []).map(r => ({ kind: String(r.kind || "tags"), value: String(r.value ?? "") }));
        const finalId = id && id !== "" ? id : ("sf-" + Date.now().toString(36));
        const entry = { id: finalId, name: cleanName, matchMode: matchMode === "any" ? "any" : "all", rules: cleanRules };
        const exists = smartFolders.some(s => s.id === finalId);
        const prev = smartFolders;
        const next = exists ? smartFolders.map(s => s.id === finalId ? entry : s) : smartFolders.concat([entry]);
        if (!Store.saveSmartFolders(next)) {
            reportSaveError(qsTr("Couldn’t save smart folders: .smart-folders.json is corrupt or unwritable and was left unchanged."));
            smartFolders = prev;
            return;
        }
        smartSheetOpen = false;
        smartFolders = next;
        sidebarShown = true;
        chooseFolder(Logic.smartPrefix + finalId);
    }
    function deleteSmartFolder(id) {
        const prev = smartFolders;
        const next = smartFolders.filter(s => s.id !== id);
        if (!Store.saveSmartFolders(next)) {
            reportSaveError(qsTr("Couldn’t save smart folders: .smart-folders.json is corrupt or unwritable and was left unchanged."));
            smartFolders = prev;
            return;
        }
        smartFolders = next;
        if (folder === Logic.smartPrefix + id)
            chooseFolder(Logic.home);
    }
    function renameFolder(from, to) {
        renaming = "";
        const leaf = String(to).trim();
        const parent = Logic.folderParent(from);
        const wanted = leaf.includes("/") ? leaf : (parent !== "" ? parent + "/" + leaf : leaf);
        if (wanted === from || !folderNames.includes(from))
            return;
        const fault = Logic.subfolderFault(Logic.folderLeaf(wanted), Logic.folderParent(wanted), folderNames.filter(name => name !== from));
        if (fault !== "") {
            alert.ask(leaf === "" ? qsTr("A folder needs a name.") : qsTr("The name “%1” can’t be used.").arg(leaf), fault === "That name is taken." ? qsTr("Choose a different name.") : "",
                [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
            return;
        }
        flush();
        for (const each of windows)
            each.flush();
        if (!Store.renameFolder(from, wanted)) {
            reportSaveError(qsTr("Couldn’t rename folder “%1”. Check that the Notes folder is writable.").arg(from));
            return;
        }
        const remapFolder = (f) => f === from ? wanted : (f.startsWith(from + "/") ? wanted + f.slice(from.length) : f);
        const remapKey = (k) => (k === from || k.startsWith(from + "/")) ? wanted + k.slice(from.length) : k;
        for (const each of windows) {
            if (each.key.startsWith(from + "/"))
                each.key = wanted + each.key.slice(from.length);
        }
        if (Object.keys(unlockedPasswords).some(k => k.startsWith(from + "/"))) {
            const nextPw = {};
            for (const k of Object.keys(unlockedPasswords))
                nextPw[remapKey(k)] = unlockedPasswords[k];
            unlockedPasswords = nextPw;
        }
        rekeyUndoState(remapKey, remapFolder);
        const was = chosen;
        rows = rows.map(row => {
            const nf = remapFolder(row.folder);
            if (nf === row.folder)
                return row;
            const made = Object.assign({}, row);
            made.folder = nf;
            made.key = keyOf(nf, row.id);
            return made;
        });
        if (was.startsWith(from + "/"))
            chosen = wanted + was.slice(from.length);
        folderNames = Array.from(Store.folders());
        if (folder === from || folder.startsWith(from + "/"))
            folder = remapFolder(folder);
    }
    function deleteFolder(name) {
        if (name === Logic.home || name === Logic.deleted || !folderNames.includes(name))
            return;
        const inside = rows.filter(row => row.folder === name || row.folder.startsWith(name + "/"));
        const subdirs = folderNames.filter(n => n === name || n.startsWith(name + "/")).sort((a, b) => b.length - a.length);
        const go = () => {
            for (const row of inside) {
                if (drop(row.key, false) === "") {
                    reportSaveError(qsTr("Couldn’t move all notes out of “%1”; folder was kept.").arg(Logic.folderLeaf(name)));
                    return;
                }
            }
            for (const dir of subdirs) {
                if (!Store.removeFolder(dir))
                    reportSaveError(qsTr("Couldn’t remove folder “%1”. Check folder permissions.").arg(Logic.folderLeaf(dir)));
            }
            folderNames = Array.from(Store.folders());
            if (folder === name || folder.startsWith(name + "/"))
                chooseFolder(Logic.home);
        };
        if (inside.length === 0 && subdirs.length === 1) {
            go();
            return;
        }
        alert.ask(qsTr("Are you sure you want to delete “%1”?").arg(Logic.folderLeaf(name)), qsTr("Its notes and subfolders will be moved to Recently Deleted."),
            [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role === "delete")
                    go();
            });
    }

    function search() {
        toolbar.focusSearch();
    }
    function endSearch() {
        if (!searching)
            return;
        query = "";
        searching = false;
        if (toolbar.activeFocus || !pane.edit.activeFocus)
            focusList();
    }
    // What is done to the note in the pane is Editing.qml's, the same
    // here and in a note's own window.
    function find(replacing) { deeds.find(replacing); }
    function findNext(direction) { deeds.findNext(direction); }
    function endFind() { deeds.endFind(); }
    function findSelection() { deeds.findSelection(); }
    function jump() { deeds.jump(); }
    function checkSpelling() { deeds.checkSpelling(); }
    function showSpelling() {
        if (open === null)
            return;
        spellingWindow.active = true;
        spellingWindow.item.show();
        spellingWindow.item.raise();
        spellingWindow.item.requestActivate();
        spellingWindow.item.findNext();
    }
    function showSubstitutions() {
        if (open === null)
            return;
        substitutionsWindow.active = true;
        substitutionsWindow.item.show();
        substitutionsWindow.item.raise();
        substitutionsWindow.item.requestActivate();
    }
    function changeCase(how) { deeds.changeCase(how); }
    function startSpeaking() { deeds.startSpeaking(); }
    function stopSpeaking() { deeds.stopSpeaking(); }
    function insertDateTime() { deeds.insertDateTime(); }
    function exportPdf() { deeds.exportPdf(); }
    function exportMarkdown() { deeds.exportMarkdown(); }
    function shareNote(target) { deeds.shareNote(target); }
    function parentImportFolderName(filePath, fallback) {
        let p = String(filePath || "").trim();
        if (p.startsWith("file://"))
            p = p.slice(7);
        const parts = p.split("/").filter(s => s.length > 0);
        if (parts.length < 2)
            return fallback;
        const dir = parts[parts.length - 2].trim();
        if (dir === "" || dir === "." || dir === ".." || dir.startsWith(".") || dir.indexOf("/") >= 0 || dir.indexOf("\\") >= 0)
            return fallback;
        return dir;
    }
    function importNotes() { App.chooseImportFiles(); }
    function importExternalFiles(paths) {
        if (!paths || paths.length === 0)
            return;
        endSearch();
        formatShown = false;
        leave();
        const toImport = [];
        let openedKey = "";
        for (const p of paths) {
            const stored = Logic.resolveStoredNotePath(p, Store.root);
            if (stored !== null) {
                const candidate = keyOf(stored.folder, stored.id);
                if (rowOf(candidate) === null)
                    sync();
                const hit = rowOf(candidate);
                if (hit !== null) {
                    selectedTags = [];
                    allTagsMode = false;
                    folder = hit.folder;
                    openedKey = hit.key;
                    continue;
                }
            }
            toImport.push(p);
        }
        if (toImport.length === 0) {
            if (openedKey !== "") {
                setViewMode("list");
                choose(openedKey);
                App.activate(win);
                focusNote();
            }
            return;
        }
        importPendingFiles = toImport;
        // Loose files default to importing into the currently open folder
        // (preserveFolders is opt-in so a file from ~/Documents doesn't create a "Documents" folder).
        importAccessory.preserveFolders = false;
        importConfirmOpen = true;
    }
    function cancelImportConfirm() {
        importConfirmOpen = false;
        importPendingFiles = [];
        focusNote();
    }
    function startImportBatch(files, preserveFolders) {
        importConfirmOpen = false;
        if (!files || files.length === 0)
            return;
        if (folder === Logic.deleted || folder.startsWith(Logic.smartPrefix))
            folder = Logic.home;
        importQueue = files.slice();
        importTotal = files.length;
        importDone = 0;
        importPreserveFolders = Boolean(preserveFolders);
        importFailures = [];
        importLastKey = "";
        importLastNote = null;
        importStampOffset = 0;
        importProgressOpen = true;
        importStepTimer.start();
    }
    function stopImportBatch() {
        importStepTimer.stop();
        importQueue = [];
        importProgressOpen = false;
        const failed = importFailures.slice();
        const importedCount = Math.max(0, importDone - failed.length);
        if (importLastKey !== "" && importLastNote !== null) {
            setViewMode("list");
            show(importLastKey, importLastNote);
        }
        if (failed.length > 0) {
            const impLabel = importedCount === 1 ? "1 note" : (importedCount + " notes");
            const failLabel = failed.length === 1 ? "1 file could not be imported." : (failed.length + " files could not be imported.");
            win.showImportErrors("Stopped after importing " + impLabel + ". " + failLabel, failed.join("\n"));
        } else {
            focusNote();
        }
    }
    function processNextImport() {
        if (!importProgressOpen || importQueue.length === 0) {
            importStepTimer.stop();
            importProgressOpen = false;
            if (importLastKey !== "" && importLastNote !== null) {
                setViewMode("list");
                show(importLastKey, importLastNote);
                focusNote();
            }
            if (importFailures.length > 0) {
                win.showImportErrors(
                    importFailures.length === 1
                        ? qsTr("1 file could not be imported.")
                        : qsTr("%1 files could not be imported.").arg(importFailures.length),
                    importFailures.join("\n")
                );
            }
            return;
        }
        const p = importQueue[0];
        importQueue = importQueue.slice(1);
        const fallbackTarget = folder === Logic.everything ? Logic.home : folder;
        const read = Store.readExternalFile(p);
        if (!read || !read.ok) {
            importFailures = importFailures.concat([String(p) + ": " + String((read && read.error) ? read.error : qsTr("couldn’t read file"))]);
        } else {
            let destFolder = fallbackTarget;
            let folderOk = true;
            if (importPreserveFolders) {
                const candidate = parentImportFolderName(p, fallbackTarget);
                if (candidate !== fallbackTarget && folderNames.indexOf(candidate) < 0) {
                    if (Store.createFolder(candidate)) {
                        folderNames = folderNames.concat([candidate]);
                        destFolder = candidate;
                    } else {
                        folderOk = false;
                        importFailures = importFailures.concat([String(p) + ": " + qsTr("couldn't create folder “%1”").arg(candidate)]);
                    }
                } else {
                    destFolder = candidate;
                }
            }
            if (folderOk) {
                const stamp = Date.now() + (importStampOffset++);
                let text = String(read.text ?? "").trim();
                if (text === "")
                    text = "# " + (read.name || qsTr("Imported Note"));
                else if (!text.startsWith("#"))
                    text = "# " + (read.name || qsTr("Imported Note")) + "\n\n" + text;
                const parsed = Logic.parse(text, stamp);
                const row = { folder: destFolder, id: freeId(destFolder, Logic.newId(stamp)) };
                const written = Logic.serialize(parsed);
                if (Store.write(row.folder, row.id, written)) {
                    keep(row, parsed, false, true);
                    importLastKey = keyOf(row.folder, row.id);
                    importLastNote = parsed;
                } else {
                    importFailures = importFailures.concat([String(p) + ": " + qsTr("couldn't save note")]);
                }
            }
        }
        importDone = importDone + 1;
        if (importQueue.length === 0)
            processNextImport();
    }
    Timer {
        id: importStepTimer
        interval: 15
        repeat: true
        onTriggered: win.processNextImport()
    }
    Connections {
        target: App
        function onImportFilesChosen(paths) { win.importExternalFiles(paths); }
    }
    function printOut() { deeds.printOut(); }
    function addLink() { deeds.addLink(); }
    function table(what) { deeds.table(what); }
    function removeLink(found) { deeds.removeLink(found); }
    function openLink(link) {
        if (Logic.isNoteLink(link)) {
            const target = Logic.resolveNoteLink(rows, link);
            if (target !== null) {
                flush();
                if (!listed.some(r => r.key === target.key)) {
                    selectedTags = [];
                    search = "";
                    folder = target.folder;
                }
                choose(target.key);
                App.activate(win);
                return;
            }
        }
        if (Logic.isSafeExternalUrl(link))
            Qt.openUrlExternally(link);
    }
    function attach() { deeds.attach(); }
    function toggleSketch() { pane.toggleSketch(); }
    function addPictures(files) { deeds.addPictures(files); }
    function format(what, stay) { deeds.format(what, stay); }
    function clip(what) { deeds.clip(what); }
    function paste() { deeds.paste(); }
    function act(name, run) { deeds.act(name, run); }
    function showSettings() {
        Preferences.show("Notes", "SettingsWindow");
    }

    function takeKeys() {
        if (alert.visible || linkCard.visible)
            return;
        if (open !== null)
            focusNote();
        else
            focusList();
    }
    function focusNote() {
        if (open !== null)
            pane.edit.forceActiveFocus();
    }
    function focusList() {
        list.take();
    }
    function focusSidebar() {
        keys.forceActiveFocus();
    }
    function toggleZoom() {
        maximized ? showNormal() : showMaximized();
    }
    // The sidebar's keys.
    function keyPressed(event) {
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        if (cmd && !(event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Period) {
            if (renaming !== "") {
                renaming = "";
                event.accepted = true;
            }
            return;
        }
        if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
            return;
        const at = side.findIndex(entry => entry.key === folder);
        switch (event.key) {
        case Qt.Key_Up: if (side.length > 0) chooseFolder(side[Math.max(0, at - 1)].key); break;
        case Qt.Key_Down: if (side.length > 0) chooseFolder(side[Math.min(side.length - 1, at + 1)].key); break;
        case Qt.Key_Home: if (side.length > 0) chooseFolder(side[0].key); break;
        case Qt.Key_End: if (side.length > 0) chooseFolder(side[side.length - 1].key); break;
        case Qt.Key_Right:
        case Qt.Key_Tab:
            focusList();
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (at >= 0 && !side[at].fixed)
                renaming = folder;
            break;
        case Qt.Key_Backspace:
        case Qt.Key_Delete:
            deleteFolder(folder);
            break;
        case Qt.Key_Escape:
            if (renaming !== "") renaming = "";
            else return;
            break;
        default:
            return;
        }
        event.accepted = true;
    }

    width: Look.width
    height: Math.min(Look.height, Screen.height - 150)
    minimumWidth: Look.minWidth
    minimumHeight: Look.minHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    // It opens where it was last, as large (../kit/placing.h).
    property string frameName: "main"
    title: qsTr("Notes")

    readonly property Appearance appearance: Appearance {}
    MenuBar { notes: win }
    Editor {
        id: hands
        document: pane.edit.textDocument
        monoFamily: Theme.monoFont
        linkColor: Look.tint
        dark: Look.noteDark
        textScale: Look.noteTextScale
        sortCheckedItems: Prefs.sortCheckedItems
        attachments: Store.attachments
        cursorPosition: pane.edit.cursorPosition
        selectionStart: pane.edit.selectionStart
        selectionEnd: pane.edit.selectionEnd
        onEdited: {
            if (win.editable) {
                win.dirty = true;
                saver.restart();
            }
            if (win.finding)
                pane.recount();
        }
    }
    // A note is written a moment after the typing stops.
    Timer {
        id: saver
        interval: 500
        onTriggered: if (win.dirty) win.save()
    }
    Timer {
        interval: 30000
        repeat: true
        running: win.visible && win.visibility !== Window.Minimized
        onTriggered: win.now = Date.now()
    }
    onVisibilityChanged: (vis) => { if (visible && vis !== Window.Minimized) now = Date.now(); }
    Connections {
        target: Store
        function onChanged() {
            win.sync();
        }
    }
    Editing {
        id: deeds
        window: win
        pane: pane
        hands: hands
        alert: alert
        linkCard: linkCard
    }
    Loader {
        id: spellingWindow
        active: false
        sourceComponent: SpellingWindow {
            owner: win
            edit: pane.edit
            spelling: pane.spelling
            readOnly: !win.editable
            revealFn: () => pane.reveal(true)
            transientParent: win
        }
    }
    Loader {
        id: substitutionsWindow
        active: false
        sourceComponent: SubstitutionsWindow {
            owner: win
            smartDashes: Prefs.smartDashes
            smartLinks: Prefs.smartLinks
            textReplacement: Prefs.textReplacement
            smartQuotes: Prefs.smartQuotes
            doubleQuoteStyle: pane.typist.doubleQuoteStyle
            singleQuoteStyle: pane.typist.singleQuoteStyle
            transientParent: win
            onSmartDashesToggled: (v) => Prefs.smartDashes = v
            onSmartLinksToggled: (v) => Prefs.smartLinks = v
            onTextReplacementToggled: (v) => Prefs.textReplacement = v
            onSmartQuotesToggled: (v) => Prefs.smartQuotes = v
            onDoubleQuoteStyleSelected: (v) => pane.typist.doubleQuoteStyle = v
            onSingleQuoteStyleSelected: (v) => pane.typist.singleQuoteStyle = v
            onReplaceAllRequested: pane.applySubstitutions(false)
            onReplaceInSelectionRequested: pane.applySubstitutions(true)
            onTextSettingsRequested: win.showSettings()
        }
    }
    Component {
        id: noteMaker
        NoteWindow {}
    }
    // What is kept from one launch to the next.
    property url sessionLocation: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/notes.conf"
    Settings {
        id: kept
        location: win.sessionLocation
        category: "window"
        property int winWidth: 0
        property int winHeight: 0
        property bool sidebar: true
        property string folder: "Notes"
        property bool pinnedShut: false
        property string viewMode: "list"
        property string chosen: ""
    }
    property bool ready: false
    onWidthChanged: if (ready && !maximized && width >= minimumWidth) kept.winWidth = Math.round(width)
    onHeightChanged: if (ready && !maximized && height >= minimumHeight) kept.winHeight = Math.round(height)
    onSidebarShownChanged: if (ready) kept.sidebar = sidebarShown
    onChosenChanged: if (ready) kept.chosen = chosen
    Component.onDestruction: if (ready) kept.sync()
    onClosing: (close) => {
        if (closingForSure) {
            closingForSure = false;
            return;
        }
        if (pane.sketchOpen && pane.hasSketchStrokes) {
            close.accepted = false;
            guardLeave(() => {
                win.closingForSure = true;
                win.close();
            });
            return;
        }
        pane.forceCloseSketch();
        if (dirty && !flush()) {
            close.accepted = false;
            guardLeave(() => {
                win.closingForSure = true;
                win.close();
            });
            return;
        }
        finishLeave();
    }

    Component.onCompleted: {
        const w = Number(kept.winWidth);
        const h = Number(kept.winHeight);
        if (Number.isFinite(w) && w >= Math.max(minimumWidth, 640) && w <= 4096)
            width = Math.round(w);
        if (Number.isFinite(h) && h >= Math.max(minimumHeight, 400) && h <= 2160)
            height = Math.round(h);
        sidebarShown = kept.sidebar;
        pinnedShut = kept.pinnedShut;
        viewMode = kept.viewMode === "gallery" ? "gallery" : "list";
        load();
        folder = kept.folder === Logic.everything || folderNames.includes(kept.folder) ? kept.folder : Logic.home;
        const wantChosen = String(kept.chosen || "");
        ready = true;
        if (!side.some(entry => entry.key === folder))
            folder = Logic.home;
        settle();
        if (wantChosen !== "" && listed.some(row => row.key === wantChosen))
            choose(wantChosen);
        takeKeys();
        if (App.show === "format")
            formatShown = true;
        // The notes that had windows of their own when the session ended.
        for (const key of App.takeKept())
            openWindow(key);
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

        Item {
            id: keys
            Keys.onPressed: (event) => win.keyPressed(event)
        }
        Shortcuts { window: win }

        Sidebar {
            id: sidebar
            visible: win.sidebarShown
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            window: win
        }

        // Under the bar, beside the sidebar: the list and the note, cut to
        // the window's bottom corners (not when drawn off-screen, where a
        // mask draws nothing: a grab's are square).
        Item {
            id: body
            anchors.left: win.sidebarShown ? sidebar.right : parent.left
            anchors.right: parent.right
            y: Look.toolbar
            height: parent.height - Look.toolbar
            layer.enabled: !win.maximized && !App.offscreen
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: bodyShape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            NoteList {
                id: list
                visible: win.viewMode === "list"
                anchors.left: parent.left
                width: win.listWidth
                height: parent.height
                window: win
            }
            Rectangle {
                visible: win.viewMode === "list"
                anchors.left: list.right
                width: 1
                height: parent.height
                color: Look.divider
            }
            NotePane {
                id: pane
                visible: win.viewMode === "list" && !win.isLockedCover
                anchors.left: list.right
                anchors.leftMargin: 1
                anchors.right: parent.right
                height: parent.height
                window: win
                hands: hands
                alert: alert
            }
            LockedNoteView {
                id: lockedView
                visible: win.viewMode === "list" && win.isLockedCover
                anchors.left: list.right
                anchors.leftMargin: 1
                anchors.right: parent.right
                height: parent.height
                onUnlockRequested: (pw) => win.unlockChosen(pw)
            }
            NoteGallery {
                id: gallery
                visible: win.viewMode === "gallery"
                anchors.fill: parent
                window: win
            }
            AttachmentsBrowser {
                id: attachmentsBrowser
                visible: win.viewMode === "attachments"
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
                bottomLeftRadius: frame.LayoutMirroring.enabled ? Look.windowRadius : (win.sidebarShown ? 0 : Look.windowRadius)
                bottomRightRadius: frame.LayoutMirroring.enabled ? (win.sidebarShown ? 0 : Look.windowRadius) : Look.windowRadius
                color: "black"
            }
        }

        // The bar's ground over the list and over the note; the window
        // moves by it, and two clicks zoom it.
        Rectangle {
            id: listBarBg
            anchors.left: win.sidebarShown ? sidebar.right : parent.left
            width: win.listWidth + 1
            height: Look.toolbar
            topLeftRadius: !frame.LayoutMirroring.enabled && !win.sidebarShown ? win.corner : 0
            topRightRadius: frame.LayoutMirroring.enabled && !win.sidebarShown ? win.corner : 0
            color: Look.listBar
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }
        }
        Rectangle {
            anchors.left: listBarBg.right
            anchors.right: parent.right
            height: Look.toolbar
            topLeftRadius: frame.LayoutMirroring.enabled ? win.corner : 0
            topRightRadius: frame.LayoutMirroring.enabled ? 0 : win.corner
            color: Look.noteBar
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }
        }
        Rectangle {
            visible: win.viewMode === "list"
            anchors.left: listBarBg.right
            anchors.leftMargin: -1
            y: 0
            width: 1
            height: Look.toolbar
            color: Look.divider
        }
        Toolbar {
            id: toolbar
            width: parent.width
            window: win
        }

        FormatMenu {
            anchors.fill: parent
            window: win
            hands: hands
            center: toolbar.formatCenter
        }

        // The note being dragged: its name on a card beside the pointer
        // (below and right of it: what is under the pointer stays seen).
        Rectangle {
            visible: win.dragged !== ""
            x: Math.max(4, Math.min(frame.width - width - 4, win.dragAt.x + 14))
            y: Math.max(4, Math.min(frame.height - height - 4, win.dragAt.y + 12))
            width: Math.min(220, ghost.implicitWidth + 28)
            height: 30
            radius: 8
            color: Look.chosenNoteQuiet
            opacity: 0.9
            border.width: 0.5
            border.color: Look.rim
            Label {
                id: ghost
                x: 14
                width: parent.width - 28
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: win.rowOf(win.dragged)?.title ?? ""
                font.weight: 700
                color: Look.text
            }
        }

        LinkCard {
            id: linkCard
            anchors.fill: parent
            window: win
        }
        LockSheet {
            id: lockSheet
            anchors.fill: parent
            window: win
            dark: Look.dark
        }
        FolderSheet {
            id: folderSheet
            anchors.fill: parent
            window: win
        }
        RenameSheet {
            id: renameSheet
            anchors.fill: parent
            window: win
        }
        AttachmentRenameSheet {
            id: attachmentRenameSheet
            anchors.fill: parent
            window: win
        }
        ImportErrorSheet {
            id: importErrorSheet
            objectName: "notesImportErrorSheet"
            anchors.fill: parent
            window: win
        }
        Item {
            id: importConfirmOverlay
            objectName: "notesImportConfirmOverlay"
            visible: win.importConfirmOpen
            anchors.fill: parent
            z: 36
            Shortcut {
                sequences: ["Escape", "Ctrl+.", "Meta+."]
                enabled: (win.importConfirmOpen) && !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing)
                onActivated: win.cancelImportConfirm()
            }
            Shortcut {
                sequences: ["Return", "Enter"]
                enabled: win.importConfirmOpen
                onActivated: win.startImportBatch(win.importPendingFiles, importAccessory.preserveFolders)
            }
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, Look.dark ? 0.45 : 0.25)
                MouseArea { anchors.fill: parent; onClicked: win.cancelImportConfirm() }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 420
                height: 146
                radius: 14
                clip: true
                color: Look.dark ? "#242222" : "#ffffff"
                border.width: 1
                border.color: Look.rim
                MouseArea { anchors.fill: parent }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 20
                    anchors.right: parent.right; anchors.rightMargin: 20
                    y: 18
                    text: win.importPendingFiles.length === 1
                        ? qsTr("Import 1 file into Notes?")
                        : qsTr("Import %1 files into Notes?").arg(win.importPendingFiles.length)
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: Look.dark ? "#fafafa" : "#060606"
                    renderType: Text.NativeRendering
                }
                ImportNotesAccessory {
                    id: importAccessory
                    objectName: "notesImportAccessory"
                    anchors.left: parent.left; anchors.leftMargin: 8
                    anchors.right: parent.right; anchors.rightMargin: 8
                    y: 44
                    height: 38
                    dark: Look.dark
                }
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 16
                    spacing: 10
                    Rectangle {
                        objectName: "notesImportCancelBtn"
                        width: 72; height: 24; radius: 6
                        color: Look.dark ? "#353333" : "#ebebeb"
                        Text { anchors.centerIn: parent; text: qsTr("Cancel"); font.family: Theme.uiFont; font.pixelSize: 13; color: Look.dark ? "#e0e0e0" : "#242424"; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.cancelImportConfirm() }
                    }
                    Rectangle {
                        objectName: "notesImportOkBtn"
                        width: 72; height: 24; radius: 6
                        color: Theme.accent.bg
                        Text { anchors.centerIn: parent; text: qsTr("Import"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: "#ffffff"; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.startImportBatch(win.importPendingFiles, importAccessory.preserveFolders) }
                    }
                }
            }
        }
        Item {
            id: importProgressOverlay
            objectName: "notesImportProgressOverlay"
            visible: win.importProgressOpen
            anchors.fill: parent
            z: 37
            Shortcut {
                sequences: ["Escape", "Ctrl+.", "Meta+."]
                enabled: (win.importProgressOpen) && !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing)
                onActivated: win.stopImportBatch()
            }
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, Look.dark ? 0.45 : 0.25)
                MouseArea { anchors.fill: parent }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 480
                height: 116
                radius: 14
                clip: true
                color: Look.dark ? "#242222" : "#ffffff"
                border.width: 1
                border.color: Look.rim
                NoteProgressSheet {
                    id: noteProgressSheet
                    objectName: "notesProgressSheet"
                    visible: win.importProgressOpen
                    hostedInSheet: true
                    anchors.fill: parent
                    dark: Look.dark
                    statusText: win.importTotal > 0
                        ? qsTr("Importing %1 of %2\u2026").arg(Math.min(win.importDone + 1, win.importTotal)).arg(win.importTotal)
                        : qsTr("Importing notes\u2026")
                    progress: win.importTotal > 0 ? (win.importDone / win.importTotal) : 0
                    onStopClicked: win.stopImportBatch()
                }
            }
        }
        // Save / disk failure banner (shown when Store.write / move / folder ops fail)
        Rectangle {
            id: notesSaveErrorBanner
            objectName: "notesSaveErrorBanner"
            property string message: ""
            visible: message !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            width: Math.min(parent.width - 40, notesErrRow.implicitWidth + 28)
            height: 34
            radius: 17
            clip: true
            z: 60
            color: Look.dark ? "#ee3a2424" : "#f6fff2f2"
            border.width: 1
            border.color: Look.dark ? "#90ff453a" : "#80d9382e"
            Row {
                id: notesErrRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "notesSaveErrorText"
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, Math.max(80, notesSaveErrorBanner.parent.width - 130))
                    elide: Text.ElideMiddle
                    text: notesSaveErrorBanner.message
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: Look.dark ? "#ffd6d4" : "#9c1d16"
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Dismiss")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Theme.accent.bg
                    renderType: Text.NativeRendering
                    MouseArea {
                        objectName: "notesSaveErrorDismiss"
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: notesSaveErrorBanner.message = ""
                    }
                }
            }
        }
        Timer {
            id: notesSaveErrorTimer
            interval: 6000
            onTriggered: notesSaveErrorBanner.message = ""
        }

        LearnMoreSmartFoldersSheet {
            id: learnMoreSmartFoldersSheet
            anchors.fill: parent
            window: win
            onOpenLearnMoreTags: learnMoreTagsSheet.open()
        }
        LearnMoreTagsSheet {
            id: learnMoreTagsSheet
            anchors.fill: parent
            window: win
            onOpenLearnMoreSmartFolders: learnMoreSmartFoldersSheet.open()
        }
        SharedNotesNotifySheet {
            id: sharedNotesNotifySheet
            anchors.fill: parent
            window: win
        }
        NewFolderNameSheet {
            id: newFolderNameSheet
            anchors.fill: parent
            window: win
        }
        Item {
            visible: win.smartSheetOpen
            anchors.fill: parent
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, Look.dark ? 0.45 : 0.25)
                MouseArea { anchors.fill: parent; onClicked: win.smartSheetOpen = false }
            }
            Rectangle {
                anchors.centerIn: parent
                width: Math.min(parent.width - 40, smartComposer.implicitWidth)
                height: smartComposer.implicitHeight
                radius: 12
                clip: true
                color: smartComposer.ground
                border.width: 1
                border.color: Look.rim
                SmartFolderComposerSheet {
                    id: smartComposer
                    anchors.fill: parent
                    dark: Look.dark
                    onCancelled: win.smartSheetOpen = false
                    onSaved: (id, name, smart, matchMode, rules) => win.saveSmartFolder(id, name, smart, matchMode, rules)
                }
            }
        }
        Alert {
            id: alert
            anchors.fill: parent
            window: win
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
