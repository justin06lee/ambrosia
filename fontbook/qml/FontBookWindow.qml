import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import FontBook
import "fontbook.mjs" as Book
import "undo.mjs" as Undo

// Font Book's window, measured from macOS 27's (Look.qml): the sidebar of
// places down its left side, the toolbar 52 tall over the typefaces as
// cards, samples or a list, a typeface's own page, and the info pane on
// the right when asked for. Frameless: it draws its own corners and lights
// (KWin draws the shadow; App.decorate asks for it) and is moved by its
// toolbar and resized by its edges. The Library reads the fonts; what is
// listed, in what order and in what words is fontbook.mjs's.
Window {
    id: win

    // The place listed, how, and at what size in each view (0 to 1).
    property string section: "all"
    property string view: "grid"
    property var sizes: ({ grid: 0.5, samples: 0.46, list: 0, page: 0.34 })
    property bool infoShown: false
    property bool sidebarShown: true
    // Filter Bar (View ▸ Show Filter Bar, ⌥⌘F)
    property bool filterShown: false
    property string filterSource: "all"
    property string filterFormat: "all"
    property string filterStatus: "all"
    property bool filterMono: false
    readonly property bool hasActiveFilter: filterSource !== "all" || filterFormat !== "all" || filterStatus !== "all" || filterMono
    function resetFilters() {
        filterSource = "all";
        filterFormat = "all";
        filterStatus = "all";
        filterMono = false;
    }
    // The chosen typeface's name; the one whose page is open, with the
    // style shown there and how.
    property string selected: ""
    property string opened: ""
    property int openedStyle: 0
    property string pageMode: "specimen"
    // The list view's opened typefaces.
    property var expanded: []
    // { name: [family] }, user Smart Collections, and the one being renamed in the sidebar.
    property var collections: ({})
    property var smartCollections: []
    property string renaming: ""
    // Custom sample text typed by the user ("": use each typeface's native sample).
    property string customSample: ""
    // In-window typeface drag-to-collection state.
    property string dragFamily: ""
    property point dragPos: Qt.point(0, 0)
    function beginFamilyDrag(family, pt) {
        if (!family)
            return;
        dragPos = pt;
        dragFamily = family;
    }
    function updateFamilyDrag(pt) {
        dragPos = pt;
    }
    function endFamilyDrag() {
        if (dragFamily === "")
            return;
        dragGhost.Drag.drop();
        dragFamily = "";
    }
    function dropFamilyOnCollection(family, name) {
        if (!family || !name)
            return;
        if (collectionsCorrupt) {
            promptCorruptKey(false);
            return;
        }
        collections = Book.withMember(collections, name, family);
    }

    readonly property var families: {
        const src = Library.families;
        if (!src || typeof src.length !== "number") return [];
        const out = [];
        for (let i = 0; i < src.length; i++) out.push(src[i]);
        return out;
    }
    readonly property var listedFamilies: {
        const list = Book.listed(families, {
            section: section,
            search: toolbar.search.text,
            collections: collections,
            smartCollections: smartCollections,
            filter: hasActiveFilter ? { source: filterSource, format: filterFormat, status: filterStatus, mono: filterMono } : null
        });
        if (toolbar.search.text.trim() !== "" && Prefs.maxSearchResults > 0 && list.length > Prefs.maxSearchResults)
            return list.slice(0, Prefs.maxSearchResults);
        return list;
    }
    readonly property var selectedFamily: selected === "" ? null : (families.find(family => family.family === selected) ?? null)
    readonly property var openedFamily: opened === "" ? null : (families.find(family => family.family === opened) ?? null)
    readonly property var infoFamily: opened !== "" ? openedFamily : selectedFamily
    readonly property bool canRemove: infoFamily !== null && infoFamily.user && !toolbar.search.editing
    readonly property bool canToggleActive: infoFamily !== null && !toolbar.search.editing
    readonly property bool selectedDisabled: Boolean(infoFamily?.disabled)
    readonly property string sizeKey: opened !== "" ? "page" : view
    readonly property real size: sizes[sizeKey] ?? 0.5
    readonly property var pane: view === "grid" ? gridPane.item : view === "samples" ? samplesPane.item : listPane.item

    function formatStyles(count) {
        return count === 1 ? qsTr("1 style") : qsTr("%1 styles").arg(count);
    }
    function formatTypefaces(count) {
        return count === 1 ? qsTr("1 typeface") : qsTr("%1 typefaces").arg(count);
    }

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
    onActiveChanged: if (active) menusOpen = 0

    // The plainest of a typeface's styles (the Library puts the upright,
    // regular ones first): the one its samples are drawn in.
    function plain(family) {
        const styles = family?.styles ?? [];
        return styles.find(style => style.slant === 0 && style.width === 100 && style.weight === 80)
            ?? styles.find(style => style.slant === 0 && style.width === 100 && style.weight >= 80)
            ?? styles.find(style => style.slant === 0) ?? styles[0] ?? { name: "", file: "" };
    }
    function go(key) {
        if (section !== key) {
            section = key;
            selected = "";
        }
        opened = "";
        takeKeys();
    }
    function select(family) {
        selected = family;
        takeKeys();
    }
    function setView(which) {
        opened = "";
        view = which;
    }
    function setSize(to) {
        const sizes = Object.assign({}, win.sizes);
        sizes[sizeKey] = Math.max(0, Math.min(1, to));
        win.sizes = sizes;
    }
    function open(family) {
        const item = families.find(entry => entry.family === family);
        if (!item)
            return;
        selected = family;
        openedStyle = Math.max(0, item.styles.indexOf(plain(item)));
        opened = family;
        takeKeys();
    }
    function openStyle(family, style) {
        open(family);
        const at = openedFamily?.styles.findIndex(entry => entry.name === style) ?? -1;
        if (at >= 0)
            openedStyle = at;
    }
    // A typeface asked for from outside (a font file opened, one just
    // installed): its page, in a place that lists it.
    function show(family) {
        toolbar.search.text = "";
        if (!listedFamilies.some(entry => entry.family === family))
            section = "all";
        open(family);
    }
    function back() {
        const was = opened;
        opened = "";
        const at = listedFamilies.findIndex(entry => entry.family === was);
        if (at >= 0 && pane)
            pane.reveal(at);
        takeKeys();
    }
    // The typeface before or after the one whose page is open.
    function step(by) {
        const at = listedFamilies.findIndex(entry => entry.family === opened);
        const to = at + by;
        if (at >= 0 && to >= 0 && to < listedFamilies.length)
            open(listedFamilies[to].family);
    }
    function copySelected() {
        if (!infoFamily)
            return;
        if (opened !== "" && openedFamily && openedFamily.styles[openedStyle])
            App.copyText(openedFamily.family + " " + openedFamily.styles[openedStyle].name);
        else
            App.copyText(infoFamily.family);
    }
    function copySampleText() {
        if (customSample !== "") {
            App.copyText(customSample);
            return;
        }
        if (infoFamily) {
            App.copyText(opened === "" && view === "samples" ? Book.line(infoFamily) : Book.specimen(infoFamily));
            return;
        }
        App.copyText("ABCDEFGHIJKLMNOPQRSTUVWXYZ\nabcdefghijklmnopqrstuvwxyz\n1234567890");
    }
    function move(by) {
        if (listedFamilies.length === 0)
            return;
        const at = listedFamilies.findIndex(entry => entry.family === selected);
        const to = Math.max(0, Math.min(listedFamilies.length - 1, at < 0 ? (by > 0 ? 0 : listedFamilies.length - 1) : at + by));
        selected = listedFamilies[to].family;
        if (pane)
            pane.reveal(to);
    }
    function toggleExpanded(family) {
        expanded = expanded.includes(family) ? expanded.filter(name => name !== family) : expanded.concat([family]);
    }
    function find() {
        toolbar.search.focusField();
    }
    function addFonts() {
        App.chooseFonts();
    }
    function install(files) {
        const done = Library.install(files, Prefs.installLocation);
        if (done.installed.length > 0) {
            toolbar.search.text = "";
            opened = "";
            section = done.scope === "system" ? "all" : "mine";
            selected = done.installed[0];
            const at = listedFamilies.findIndex(entry => entry.family === selected);
            if (at >= 0 && pane)
                Qt.callLater(pane.reveal, at);
        }
        if (done.failed.length > 0)
            say(done.failed.length === 1 ? qsTr("“%1” isn’t a font Font Book can read.").arg(done.failed[0]) : qsTr("%1 of the files aren’t fonts Font Book can read.").arg(done.failed.length), done.failed.length === 1 ? "" : done.failed.join(", "));
    }
    function revealSelected() {
        if (infoFamily !== null)
            App.reveal(opened !== "" ? (infoFamily.styles[openedStyle]?.file ?? "") : plain(infoFamily).file);
    }
    function exportSelected() {
        const targets = infoFamily !== null ? [infoFamily] : listedFamilies;
        const files = [];
        for (const fam of targets) {
            for (const st of (fam.styles ?? [])) {
                if (st.file && !files.includes(st.file))
                    files.push(st.file);
            }
        }
        if (files.length === 0)
            return;
        const label = infoFamily !== null ? infoFamily.family : qsTr("Fonts");
        App.exportFonts(win, label, files);
    }
    function printCurrent() {
        const focus = infoFamily;
        const styleName = focus ? (opened !== "" ? (focus.styles[openedStyle]?.name ?? "") : plain(focus).name) : "";
        const model = Book.buildPrintModel(
            focus,
            styleName,
            listedFamilies,
            customSample,
            section.startsWith("collection:") ? section.slice(11) : qsTr("Font Book"),
            { localizeStyles: (count) => count === 1 ? qsTr("1 style") : qsTr("%1 styles").arg(count) }
        );
        Printing.show({
            title: model.title || qsTr("Font Book"),
            pdf: true,
            make: (file, size) => App.makePrintPdf(model, file, size)
        }, win);
    }
    function removeFamily(family) {
        const item = families.find(entry => entry.family === family);
        if (!item || !item.user)
            return;
        alert.ask(qsTr("Are you sure you want to remove the “%1” family?").arg(family),
            qsTr("Its font files will be moved to the Trash."),
            [{ text: qsTr("Remove"), role: "remove", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role !== "remove")
                    return;
                if (Library.remove(family) === 0) {
                    say(qsTr("The “%1” family couldn’t be removed.").arg(family), "");
                    return;
                }
                if (opened === family)
                    opened = "";
                if (selected === family)
                    selected = "";
            });
    }
    function removeSelected() {
        if (canRemove)
            removeFamily(infoFamily.family);
    }
    readonly property bool hasDuplicates: Book.findDuplicates(families).length > 0
    readonly property bool hasSampleText: customSample !== "" || infoFamily !== null

    // Undo/Redo stack for Deactivate/Activate font, Delete Collection, Delete Smart Collection.
    property var fontUndoState: Undo.createState(50)
    readonly property bool canUndoFontAction: Undo.canUndo(fontUndoState)
    readonly property bool canRedoFontAction: Undo.canRedo(fontUndoState)
    readonly property string undoFontActionLabel: Undo.undoLabel(fontUndoState)
    readonly property string redoFontActionLabel: Undo.redoLabel(fontUndoState)

    function pushFontUndo(entry) {
        fontUndoState = Undo.push(fontUndoState, entry);
    }
    function applyFontUndoEntry(entry, direction) {
        const reverse = direction === "undo";
        if (!entry) return "gone";
        if (entry.kind === "active") {
            if (!(families || []).some(f => f && f.family === entry.family))
                return "gone";
            const want = reverse ? Boolean(entry.from) : Boolean(entry.to);
            if (!Library.setFamilyEnabled(entry.family, want)) {
                say(want ? qsTr("Couldn’t activate “%1”.").arg(entry.family) : qsTr("Couldn’t deactivate “%1”.").arg(entry.family), qsTr("Check that your fontconfig directory is writable."));
                return "refused";
            }
            return "ok";
        }
        if (entry.kind === "activeBatch") {
            const list = Array.isArray(entry.families) ? entry.families : [];
            const live = list.filter(name => (families || []).some(f => f && f.family === name));
            if (live.length === 0)
                return "gone";
            const want = reverse ? Boolean(entry.from) : Boolean(entry.to);
            let failed = 0;
            for (const famName of live) {
                if (!Library.setFamilyEnabled(famName, want))
                    failed++;
            }
            if (failed > 0) {
                const colName = entry.name || qsTr("collection");
                say(want ? qsTr("Couldn’t activate all fonts in “%1”.").arg(colName) : qsTr("Couldn’t deactivate all fonts in “%1”.").arg(colName), qsTr("Check that your fontconfig directory is writable."));
                return failed === live.length ? "refused" : "ok";
            }
            return "ok";
        }
        if (entry.kind === "collection") {
            if (collectionsCorrupt) {
                promptCorruptKey(false);
                return "conflict";
            }
            if (reverse) {
                if (Object.prototype.hasOwnProperty.call(collections || {}, entry.name)) {
                    say(qsTr("Couldn’t undo deleting “%1”.").arg(entry.name), qsTr("A collection with that name already exists."));
                    return "conflict";
                }
                const next = Object.assign({}, collections || {});
                next[entry.name] = entry.members.slice();
                collections = next;
                return "ok";
            }
            if (!Object.prototype.hasOwnProperty.call(collections || {}, entry.name))
                return "gone";
            collections = Book.withoutCollection(collections, entry.name);
            if (section === "collection:" + entry.name) section = "all";
            return "ok";
        }
        if (entry.kind === "smartCollection") {
            if (smartCollectionsCorrupt) {
                promptCorruptKey(true);
                return "conflict";
            }
            if (reverse) {
                if ((smartCollections || []).some(sc => sc.id === entry.id))
                    return "conflict";
                const next = (smartCollections || []).slice();
                const at = Math.max(0, Math.min(next.length, entry.index));
                next.splice(at, 0, Object.assign({}, entry.item));
                smartCollections = next;
                return "ok";
            }
            if (!(smartCollections || []).some(sc => sc.id === entry.id))
                return "gone";
            smartCollections = Book.withoutSmartCollection(smartCollections, entry.id);
            if (section === "smart:" + entry.id) section = "all";
            return "ok";
        }
        return "gone";
    }
    function undoFontAction() {
        const res = Undo.undo(fontUndoState, applyFontUndoEntry);
        fontUndoState = res.state;
        return res.applied;
    }
    function redoFontAction() {
        const res = Undo.redo(fontUndoState, applyFontUndoEntry);
        fontUndoState = res.state;
        return res.applied;
    }

    function setFamilyActive(family, active) {
        if (!family)
            return;
        if (!Library.setFamilyEnabled(family, active)) {
            say(active ? qsTr("Couldn’t activate “%1”.").arg(family) : qsTr("Couldn’t deactivate “%1”.").arg(family), qsTr("Check that your fontconfig directory is writable."));
            return;
        }
        pushFontUndo({ kind: "active", label: active ? qsTr("Activate Font") : qsTr("Deactivate Font"), family: family, from: !active, to: active });
    }
    function toggleSelectedActive() {
        if (canToggleActive)
            setFamilyActive(infoFamily.family, selectedDisabled);
    }
    function say(title, detail) {
        alert.ask(title, detail, [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
    }
    function menuFor(family) {
        familyMenu.family = family;
        familyMenu.open();
    }

    function promptCorruptKey(isSmart) {
        const keyName = isSmart ? "window/smartCollections" : "window/collections";
        const heading = isSmart ? qsTr("Couldn’t save smart collections.") : qsTr("Couldn’t save collections.");
        const detail = isSmart
            ? qsTr("Saved smart collections (key “window/smartCollections”) couldn’t be read and were left unchanged. You can back up that value beside Font Book’s settings file and reset only that key without affecting your other settings.")
            : qsTr("Saved font collections (key “window/collections”) couldn’t be read and were left unchanged. You can back up that value beside Font Book’s settings file and reset only that key without affecting your other settings.");
        alert.ask(
            heading,
            detail,
            [
                { text: qsTr("Leave As Is"), role: "cancel", primary: true, cancel: true },
                { text: qsTr("Reset Key"), role: "reset" },
            ],
            function (role) {
                if (role !== "reset")
                    return;
                const rawVal = isSmart ? String(kept.smartCollections || "") : String(kept.collections || "");
                const bak = typeof App.backupCorruptKey === "function" ? App.backupCorruptKey(keyName, rawVal) : "";
                if (!bak || bak === "") {
                    win.say(qsTr("Couldn’t back up corrupt key."), qsTr("The backup file couldn’t be written beside Font Book’s settings file, so key “%1” was left unchanged.").arg(keyName));
                    return;
                }
                if (isSmart) {
                    smartCollectionsCorrupt = false;
                    kept.smartCollections = "[]";
                    smartCollections = [];
                } else {
                    collectionsCorrupt = false;
                    kept.collections = "{}";
                    collections = ({});
                }
            }
        );
    }

    // Collections.
    function newCollection(member) {
        if (collectionsCorrupt) {
            promptCorruptKey(false);
            return;
        }
        const name = Book.freshName(collections, "");
        let made = Book.withCollection(collections, name);
        if (typeof member === "string" && member !== "")
            made = Book.withMember(made, name, member);
        collections = made;
        sidebarShown = true;
        if (typeof member !== "string" || member === "") {
            opened = "";
            section = "collection:" + name;
            selected = "";
        }
        renaming = name;
    }
    function finishRenaming(from, to) {
        if (renaming !== from)
            return;
        renaming = "";
        if (collectionsCorrupt) {
            promptCorruptKey(false);
            takeKeys();
            return;
        }
        const made = Book.renamed(collections, from, to);
        if (made !== collections) {
            collections = made;
            if (section === "collection:" + from)
                section = "collection:" + to.trim();
        }
        takeKeys();
    }
    function deleteCollection(name) {
        if (collectionsCorrupt) {
            promptCorruptKey(false);
            return;
        }
        if (!Object.prototype.hasOwnProperty.call(collections || {}, name))
            return;
        const members = Array.isArray(collections[name]) ? collections[name].slice() : [];
        collections = Book.withoutCollection(collections, name);
        if (section === "collection:" + name)
            section = "all";
        pushFontUndo({ kind: "collection", label: qsTr("Delete Collection"), name: name, members: members });
    }
    function newSmartCollection() {
        smartSheet.openNew();
    }
    function editSmartCollection(id) {
        const found = smartCollections.find(sc => sc.id === id);
        if (found)
            smartSheet.openEdit(found);
    }
    function saveSmartCollection(id, name, match, rules) {
        if (smartCollectionsCorrupt) {
            promptCorruptKey(true);
            return false;
        }
        const res = Book.saveSmartCollection(smartCollections, id, name, match, rules);
        smartCollections = res.list;
        smartSheet.dismiss();
        sidebarShown = true;
        opened = "";
        section = "smart:" + res.saved.id;
        selected = "";
        return true;
    }
    function deleteSmartCollection(id) {
        if (smartCollectionsCorrupt) {
            promptCorruptKey(true);
            return;
        }
        const list = smartCollections || [];
        const idx = list.findIndex(sc => sc.id === id);
        if (idx < 0) return;
        const item = Object.assign({}, list[idx]);
        smartCollections = Book.withoutSmartCollection(list, id);
        if (section === "smart:" + id)
            section = "all";
        pushFontUndo({ kind: "smartCollection", label: qsTr("Delete Smart Collection"), id: id, item: item, index: idx });
    }
    function familiesInSection(sectionKey) {
        return Book.listed(families, {
            section: sectionKey,
            search: "",
            collections: collections,
            smartCollections: smartCollections,
            filter: null
        });
    }
    function filesForFamilies(targets) {
        const files = [];
        for (const fam of targets) {
            for (const st of (fam?.styles ?? [])) {
                if (st.file && !files.includes(st.file))
                    files.push(st.file);
            }
        }
        return files;
    }
    function collectionAllDisabled(name) {
        const list = familiesInSection("collection:" + name);
        return list.length > 0 && list.every(f => Boolean(f.disabled));
    }
    function setCollectionActive(name, active) {
        const list = familiesInSection("collection:" + name);
        let failed = 0;
        const changed = [];
        for (const fam of list) {
            if (Boolean(fam.disabled) === !active)
                continue;
            if (!Library.setFamilyEnabled(fam.family, active))
                failed++;
            else
                changed.push(fam.family);
        }
        if (changed.length > 0)
            pushFontUndo({ kind: "activeBatch", label: active ? qsTr("Activate Collection") : qsTr("Deactivate Collection"), name: name, families: changed, from: !active, to: active });
        if (failed > 0)
            say(active ? qsTr("Couldn’t activate all fonts in “%1”.").arg(name) : qsTr("Couldn’t deactivate all fonts in “%1”.").arg(name), qsTr("Check that your fontconfig directory is writable."));
    }
    function validateSection(sectionKey) {
        const files = filesForFamilies(familiesInSection(sectionKey));
        if (files.length === 0)
            return;
        validationSheet.openValidation(Library.validate(files));
    }
    function exportSection(sectionKey, label) {
        const files = filesForFamilies(familiesInSection(sectionKey));
        if (files.length === 0)
            return;
        App.exportFonts(win, label || qsTr("Fonts"), files);
    }
    function validateFamily(family) {
        const item = families.find(entry => entry.family === family);
        if (!item)
            return;
        const files = filesForFamilies([item]);
        if (files.length > 0)
            validationSheet.openValidation(Library.validate(files));
    }
    function exportFamily(family) {
        const item = families.find(entry => entry.family === family);
        if (!item)
            return;
        const files = filesForFamilies([item]);
        if (files.length > 0)
            App.exportFonts(win, family, files);
    }
    function validateSelected() {
        const targets = infoFamily !== null ? [infoFamily] : listedFamilies;
        validationSheet.openValidation(Library.validate(filesForFamilies(targets)));
    }
    function showDuplicates() {
        validationSheet.openDuplicates(Book.findDuplicates(families));
    }
    function resolveDuplicates(files) {
        if (Prefs.trashDuplicates) {
            const gone = Library.removeFiles(files);
            say(gone === 1 ? qsTr("1 duplicate font file was moved to the Trash.")
                           : qsTr("%1 duplicate font files were moved to the Trash.").arg(gone), "");
        } else {
            const off = Library.disableFiles(files);
            say(off === 1 ? qsTr("1 duplicate font file was deactivated.")
                          : qsTr("%1 duplicate font files were deactivated.").arg(off), "");
        }
    }
    function removeValidatedFiles(files) {
        if (!Array.isArray(files) || files.length === 0)
            return;
        const gone = Library.removeFiles(files);
        if (gone === 0)
            say(qsTr("No font files could be moved to the Trash."), qsTr("System fonts and read-only locations cannot be removed."));
        else
            say(gone === 1 ? qsTr("1 font file was moved to the Trash.")
                           : qsTr("%1 font files were moved to the Trash.").arg(gone), "");
    }

    // A key that is also a menu item's shortcut is handed to one of the two
    // in turn, the window's own marked ambiguous: either way it runs, once.
    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const now = Date.now();
        if (lastAct.name === name && now - lastAct.at < 150)
            return;
        lastAct = { name: name, at: now };
        run();
    }
    function takeKeys() {
        keys.forceActiveFocus();
    }
    function toggleZoom() {
        maximized ? showNormal() : showMaximized();
    }
    // Letters typed one after another choose the first typeface whose name
    // begins with them.
    property string typed: ""
    property real typedAt: 0
    function keyPressed(event) {
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        const page = opened !== "";
        if (cmd && !(event.modifiers & Qt.AltModifier)) {
            if (event.key === Qt.Key_Period) {
                if (page) back();
                else if (toolbar.search.text !== "") toolbar.search.text = "";
                else selected = "";
                event.accepted = true;
                return;
            }
            if (event.key === Qt.Key_BracketLeft && page) {
                back();
                event.accepted = true;
                return;
            }
        }
        if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
            return;
        switch (event.key) {
        case Qt.Key_Left:
            if (page) step(-1);
            else if (view === "grid") move(-1);
            else if (view === "list" && expanded.includes(selected)) toggleExpanded(selected);
            break;
        case Qt.Key_Right:
            if (page) step(1);
            else if (view === "grid") move(1);
            else if (view === "list" && selected !== "" && !expanded.includes(selected)) toggleExpanded(selected);
            break;
        case Qt.Key_Up:
            if (page) openedStyle = Math.max(0, openedStyle - 1);
            else move(-(pane?.perRow ?? 1));
            break;
        case Qt.Key_Down:
            if (page) openedStyle = Math.min((openedFamily?.styles.length ?? 1) - 1, openedStyle + 1);
            else move(pane?.perRow ?? 1);
            break;
        case Qt.Key_PageUp: if (!page) move(-(pane?.perRow ?? 1) * (pane?.pageRows ?? 1)); else return; break;
        case Qt.Key_PageDown: if (!page) move((pane?.perRow ?? 1) * (pane?.pageRows ?? 1)); else return; break;
        case Qt.Key_Home:
            if (page) openedStyle = 0;
            else move(-listedFamilies.length);
            break;
        case Qt.Key_End:
            if (page) openedStyle = Math.max(0, (openedFamily?.styles.length ?? 1) - 1);
            else move(listedFamilies.length);
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (!page && selected !== "") open(selected);
            break;
        case Qt.Key_Escape:
            if (page)
                back();
            else if (toolbar.search.text !== "")
                toolbar.search.text = "";
            else
                selected = "";
            break;
        case Qt.Key_Backspace:
        case Qt.Key_Delete:
            removeSelected();
            break;
        default: {
            if (page || event.text.length !== 1 || event.text < " ")
                return;
            const now = Date.now();
            typed = (now - typedAt < 900 ? typed : "") + event.text.toLowerCase();
            typedAt = now;
            const at = listedFamilies.findIndex(entry => entry.family.toLowerCase().startsWith(typed));
            if (at >= 0) {
                selected = listedFamilies[at].family;
                if (pane)
                    pane.reveal(at);
            }
        }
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
    title: qsTr("Font Book")

    readonly property Appearance appearance: Appearance {}
    MenuBar { book: win }

    // What is kept from one launch to the next (not for grabs, which ask
    // for a view).
    Settings {
        id: kept
        category: "window"
        property string view: "grid"
        property string sizes: ""
        property bool info: false
        property bool sidebar: true
        property string section: "all"
        property string collections: "{}"
        property string smartCollections: "[]"
        property string customSample: ""
    }
    readonly property bool remembers: App.view === "" && App.family === ""
    property bool ready: false
    property bool collectionsCorrupt: false
    property bool smartCollectionsCorrupt: false
    onViewChanged: if (remembers && ready) kept.view = view
    onSizesChanged: if (remembers && ready) kept.sizes = JSON.stringify(sizes)
    onInfoShownChanged: if (remembers && ready) kept.info = infoShown
    onSidebarShownChanged: if (remembers && ready) kept.sidebar = sidebarShown
    onSectionChanged: if (remembers && ready) kept.section = section
    onCollectionsChanged: {
        if (!ready) return;
        if (collectionsCorrupt) {
            promptCorruptKey(false);
            return;
        }
        kept.collections = JSON.stringify(collections);
    }
    onSmartCollectionsChanged: {
        if (!ready) return;
        if (smartCollectionsCorrupt) {
            promptCorruptKey(true);
            return;
        }
        kept.smartCollections = JSON.stringify(smartCollections);
    }
    onCustomSampleChanged: if (ready) kept.customSample = customSample

    Connections {
        target: Library
        // A typeface that is gone isn't chosen or open any more.
        function onChanged() {
            if (win.selected !== "" && win.selectedFamily === null)
                win.selected = "";
            if (win.opened !== "" && win.openedFamily === null)
                win.opened = "";
        }
    }
    Connections {
        target: App
        function onAddRequested(files) {
            win.install(files);
        }
        function onExportFinished(copied, folder) {
            if (copied <= 0) {
                win.say(qsTr("Couldn’t export fonts."), folder ? qsTr("Check that “%1” is writable.").arg(folder) : qsTr("Check that the destination folder is writable."));
            } else {
                win.say(copied === 1 ? qsTr("Exported 1 font file.") : qsTr("Exported %1 font files.").arg(copied), folder ? qsTr("Saved to “%1”.").arg(folder) : "");
            }
        }
    }

    Component.onCompleted: {
        const rawCols = String(kept.collections || "").trim();
        if (rawCols !== "") {
            try {
                const parsed = JSON.parse(rawCols);
                collectionsCorrupt = !(parsed && typeof parsed === "object" && !Array.isArray(parsed));
            } catch (e) {
                collectionsCorrupt = true;
            }
        }
        const rawSmart = String(kept.smartCollections || "").trim();
        if (rawSmart !== "") {
            try {
                const parsed = JSON.parse(rawSmart);
                smartCollectionsCorrupt = !Array.isArray(parsed);
            } catch (e) {
                smartCollectionsCorrupt = true;
            }
        }
        collections = Book.parseCollections(kept.collections);
        smartCollections = Book.parseSmartCollections(kept.smartCollections);
        customSample = kept.customSample || "";
        if (remembers) {
            if (["grid", "samples", "list"].includes(kept.view))
                view = kept.view;
            try {
                const read = JSON.parse(kept.sizes || "{}");
                const sizes = Object.assign({}, win.sizes);
                for (const key of ["grid", "samples", "list", "page"]) {
                    if (typeof read[key] === "number")
                        sizes[key] = Math.max(0, Math.min(1, read[key]));
                }
                win.sizes = sizes;
            } catch (error) {
            }
            infoShown = kept.info;
            sidebarShown = kept.sidebar;
            // A collection that is gone, or a language no longer read,
            // lists nothing: All Fonts then.
            if (Book.sections(Library.languages, collections, smartCollections).some(part => part.items.some(item => item.key === kept.section)))
                section = kept.section;
        } else {
            if (["grid", "samples", "list"].includes(App.view))
                view = App.view;
            infoShown = App.info;
            if (App.family !== "")
                open(App.family);
        }
        ready = true;
        takeKeys();
    }
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.windowRadius);
            Qt.callLater(App.shown, win, false);
        }
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.act("close", win.close); onActivatedAmbiguously: win.act("close", win.close) }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", win.showMinimized); onActivatedAmbiguously: win.act("minimize", win.showMinimized) }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: win.act("quit", Qt.quit); onActivatedAmbiguously: win.act("quit", Qt.quit) }
    Shortcut { sequences: ["Ctrl+N", "Meta+N"]; onActivated: win.act("newCollection", win.newCollection); onActivatedAmbiguously: win.act("newCollection", win.newCollection) }
    Shortcut { sequences: ["Ctrl+Alt+N", "Meta+Alt+N"]; onActivated: win.act("newSmartCollection", win.newSmartCollection); onActivatedAmbiguously: win.act("newSmartCollection", win.newSmartCollection) }
    Shortcut { sequences: ["Ctrl+O", "Meta+O"]; onActivated: win.act("add", win.addFonts); onActivatedAmbiguously: win.act("add", win.addFonts) }
    Shortcut { sequences: ["Ctrl+Shift+E", "Meta+Shift+E"]; onActivated: win.act("exportFonts", win.exportSelected); onActivatedAmbiguously: win.act("exportFonts", win.exportSelected) }
    Shortcut { sequences: ["Ctrl+P", "Meta+P"]; onActivated: win.act("print", win.printCurrent); onActivatedAmbiguously: win.act("print", win.printCurrent) }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; onActivated: win.act("reveal", win.revealSelected); onActivatedAmbiguously: win.act("reveal", win.revealSelected) }
    Shortcut { sequences: ["Ctrl+F", "Meta+F"]; onActivated: win.act("search", win.find); onActivatedAmbiguously: win.act("search", win.find) }
    Shortcut { sequences: ["Ctrl+[", "Meta+[", "Alt+Left"]; enabled: win.opened !== ""; onActivated: win.act("back", win.back); onActivatedAmbiguously: win.act("back", win.back) }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: win.act("grid", () => win.setView("grid")); onActivatedAmbiguously: win.act("grid", () => win.setView("grid")) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.act("samples", () => win.setView("samples")); onActivatedAmbiguously: win.act("samples", () => win.setView("samples")) }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; onActivated: win.act("list", () => win.setView("list")); onActivatedAmbiguously: win.act("list", () => win.setView("list")) }
    Shortcut { sequences: ["Ctrl++", "Meta++", "Ctrl+=", "Meta+="]; onActivated: win.act("larger", () => win.setSize(win.size + 0.1)); onActivatedAmbiguously: win.act("larger", () => win.setSize(win.size + 0.1)) }
    Shortcut { sequences: ["Ctrl+-", "Meta+-"]; onActivated: win.act("smaller", () => win.setSize(win.size - 0.1)); onActivatedAmbiguously: win.act("smaller", () => win.setSize(win.size - 0.1)) }
    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; onActivated: win.act("info", () => win.infoShown = !win.infoShown); onActivatedAmbiguously: win.act("info", () => win.infoShown = !win.infoShown) }
    function activeTextField() {
        const f = win.activeFocusItem;
        return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
    }
    function isSecretField(f) {
        return !!(f && (f.echoMode === TextInput.Password || f.echoMode === TextInput.PasswordEchoOnEdit));
    }

    Shortcut { sequences: ["Ctrl+C", "Meta+C"]; enabled: (win.activeFocusItem, win.activeTextField() === null) && !toolbar.search.editing && win.infoFamily !== null; onActivated: win.act("copy", win.copySelected); onActivatedAmbiguously: win.act("copy", win.copySelected) }
    Shortcut { sequences: ["Ctrl+Z", "Meta+Z"]; enabled: (win.activeFocusItem, win.activeTextField() === null) && win.canUndoFontAction; onActivated: win.act("undo", win.undoFontAction); onActivatedAmbiguously: win.act("undo", win.undoFontAction) }
    Shortcut { sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]; enabled: (win.activeFocusItem, win.activeTextField() === null) && win.canRedoFontAction; onActivated: win.act("redo", win.redoFontAction); onActivatedAmbiguously: win.act("redo", win.redoFontAction) }
    Shortcut { sequences: ["Ctrl+Shift+C", "Meta+Shift+C"]; enabled: !toolbar.search.editing && win.hasSampleText; onActivated: win.act("copySample", win.copySampleText); onActivatedAmbiguously: win.act("copySample", win.copySampleText) }
    Shortcut { sequences: ["Ctrl+Alt+S", "Meta+Alt+S"]; onActivated: win.act("sidebar", () => win.sidebarShown = !win.sidebarShown); onActivatedAmbiguously: win.act("sidebar", () => win.sidebarShown = !win.sidebarShown) }
    Shortcut { sequences: ["Ctrl+Alt+Right", "Meta+Alt+Right"]; enabled: win.opened !== ""; onActivated: win.act("nextFace", () => win.step(1)); onActivatedAmbiguously: win.act("nextFace", () => win.step(1)) }
    Shortcut { sequences: ["Ctrl+Alt+Left", "Meta+Alt+Left"]; enabled: win.opened !== ""; onActivated: win.act("prevFace", () => win.step(-1)); onActivatedAmbiguously: win.act("prevFace", () => win.step(-1)) }
    Shortcut { sequences: ["Ctrl+,", "Meta+,"]; onActivated: win.act("settings", () => Preferences.show("FontBook", "SettingsWindow")); onActivatedAmbiguously: win.act("settings", () => Preferences.show("FontBook", "SettingsWindow")) }
    Shortcut { sequences: ["Ctrl+Shift+D", "Meta+Shift+D"]; enabled: win.canToggleActive; onActivated: win.act("toggleActive", win.toggleSelectedActive); onActivatedAmbiguously: win.act("toggleActive", win.toggleSelectedActive) }
    Shortcut { sequences: ["Ctrl+0", "Meta+0"]; onActivated: win.act("actualSize", () => win.setSize(({ grid: 0.5, samples: 0.46, list: 0, page: 0.34 })[win.sizeKey] ?? 0.5)); onActivatedAmbiguously: win.act("actualSize", () => win.setSize(({ grid: 0.5, samples: 0.46, list: 0, page: 0.34 })[win.sizeKey] ?? 0.5)) }
    Shortcut { sequences: ["Ctrl+Alt+F", "Meta+Alt+F"]; onActivated: win.act("filterBar", () => win.filterShown = !win.filterShown); onActivatedAmbiguously: win.act("filterBar", () => win.filterShown = !win.filterShown) }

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
        TapHandler { acceptedButtons: Qt.BackButton; onTapped: if (win.opened !== "") win.back() }

        Item {
            id: keys
            focus: true
            Keys.onPressed: (event) => win.keyPressed(event)
        }

        Sidebar {
            id: sidebar
            visible: win.sidebarShown
            anchors.left: parent.left
            height: parent.height
            window: win
        }

        // Under the toolbar, beside the sidebar: the views and the info
        // pane, cut to the window's bottom corners (not when drawn
        // off-screen, where a mask draws nothing: a grab's are square).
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

            Rectangle { anchors.fill: parent; color: Look.ground }

            Item {
                id: views
                anchors.left: parent.left
                anchors.right: win.infoShown ? infoPane.left : parent.right
                height: parent.height

                // Filter Bar strip (View ▸ Show Filter Bar, ⌥⌘F)
                Rectangle {
                    id: filterBar
                    visible: win.filterShown && win.opened === ""
                    width: parent.width
                    height: visible ? 34 : 0
                    color: win.view === "list" && win.opened === "" ? Look.toolbarFill : Look.ground
                    z: 2

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 0.5
                        color: Look.hairline
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        Repeater {
                            model: [
                                { group: "source", key: "all", label: qsTr("All") },
                                { group: "source", key: "user", label: qsTr("User") },
                                { group: "source", key: "system", label: qsTr("System") },
                                { group: "sep", key: "s1", label: "" },
                                { group: "format", key: "otf", label: qsTr("OpenType") },
                                { group: "format", key: "ttf", label: qsTr("TrueType") },
                                { group: "format", key: "variable", label: qsTr("Variable") },
                                { group: "sep", key: "s2", label: "" },
                                { group: "mono", key: "mono", label: qsTr("Fixed Width") },
                                { group: "status", key: "disabled", label: qsTr("Deactivated") },
                            ]
                            Loader {
                                required property var modelData
                                anchors.verticalCenter: parent.verticalCenter
                                sourceComponent: modelData.group === "sep" ? sepChip : filterChip
                                property var chipData: modelData
                            }
                        }

                        Component {
                            id: sepChip
                            Rectangle { width: 1; height: 14; color: Look.hairline }
                        }
                        Component {
                            id: filterChip
                            Rectangle {
                                readonly property var d: parent.chipData
                                readonly property bool active: d.group === "source" ? win.filterSource === d.key
                                    : d.group === "format" ? win.filterFormat === d.key
                                    : d.group === "status" ? win.filterStatus === d.key
                                    : win.filterMono
                                width: chipLbl.implicitWidth + 14
                                height: 22
                                radius: 11
                                color: active ? Theme.accent.bg : (chipMouse.containsMouse ? Look.pressed : (Look.dark ? "#353433" : "#eaeae9"))
                                Label {
                                    id: chipLbl
                                    anchors.centerIn: parent
                                    text: parent.d.label
                                    font.pixelSize: 11
                                    font.weight: parent.active ? 600 : 500
                                    color: parent.active ? Theme.accent.fg : Look.text
                                }
                                MouseArea {
                                    id: chipMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (parent.d.group === "source")
                                            win.filterSource = parent.d.key;
                                        else if (parent.d.group === "format")
                                            win.filterFormat = win.filterFormat === parent.d.key ? "all" : parent.d.key;
                                        else if (parent.d.group === "status")
                                            win.filterStatus = win.filterStatus === parent.d.key ? "all" : parent.d.key;
                                        else if (parent.d.group === "mono")
                                            win.filterMono = !win.filterMono;
                                    }
                                }
                            }
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: win.formatTypefaces(win.listedFamilies.length)
                            font.pixelSize: 11
                            color: Look.note
                        }
                        Rectangle {
                            visible: win.hasActiveFilter
                            anchors.verticalCenter: parent.verticalCenter
                            width: resetLbl.implicitWidth + 12
                            height: 20
                            radius: 5
                            color: resetMouse.containsMouse ? Look.pressed : "transparent"
                            Label {
                                id: resetLbl
                                anchors.centerIn: parent
                                text: qsTr("Reset")
                                font.pixelSize: 11
                                font.weight: 600
                                color: Theme.accent.bg
                            }
                            MouseArea {
                                id: resetMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: win.resetFilters()
                            }
                        }
                    }
                }

                // A view is made when first shown and kept, so each holds
                // its place while another is looked at.
                Loader {
                    id: gridPane
                    property bool used: false
                    readonly property bool current: win.view === "grid" && win.opened === ""
                    onCurrentChanged: if (current) used = true
                    Component.onCompleted: if (current) used = true
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: filterBar.bottom
                    anchors.bottom: parent.bottom
                    active: used
                    visible: current
                    sourceComponent: GridPane { window: win; gridFocused: !sidebar.sidebarFocused }
                }
                Loader {
                    id: samplesPane
                    property bool used: false
                    readonly property bool current: win.view === "samples" && win.opened === ""
                    onCurrentChanged: if (current) used = true
                    Component.onCompleted: if (current) used = true
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: filterBar.bottom
                    anchors.bottom: parent.bottom
                    active: used
                    visible: current
                    sourceComponent: SamplesPane { window: win }
                }
                Loader {
                    id: listPane
                    property bool used: false
                    readonly property bool current: win.view === "list" && win.opened === ""
                    onCurrentChanged: if (current) used = true
                    Component.onCompleted: if (current) used = true
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: filterBar.bottom
                    anchors.bottom: parent.bottom
                    active: used
                    visible: current
                    sourceComponent: ListPane { window: win; listFocused: !sidebar.sidebarFocused }
                }
                Loader {
                    anchors.fill: parent
                    active: win.opened !== ""
                    sourceComponent: TypefacePage { window: win }
                }

                // Nothing to list: why.
                Column {
                    visible: win.opened === "" && win.listedFamilies.length === 0
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 60, 320)
                    spacing: 6
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: toolbar.search.text !== "" ? qsTr("No Results") : qsTr("No Fonts")
                        style: Theme.text.title3
                        font.weight: 700
                        color: Look.heading
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        text: toolbar.search.text !== "" ? qsTr("No typeface here has “%1” in its name.").arg(toolbar.search.text)
                            : win.section === "mine" ? qsTr("Fonts you add appear here. Choose File > Add Fonts to Current User…, or drop font files on this window.")
                            : win.section.startsWith("collection:") ? qsTr("Drag typefaces onto this collection in the sidebar, or add them from a typeface’s menu.")
                            : qsTr("No typeface on this computer belongs here.")
                        color: Look.note
                    }
                }
            }
            InfoPane {
                id: infoPane
                visible: win.infoShown
                anchors.right: parent.right
                height: parent.height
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
                readonly property bool rtl: frame.LayoutMirroring.enabled
                bottomLeftRadius: rtl ? Look.windowRadius : (win.sidebarShown ? 0 : Look.windowRadius)
                bottomRightRadius: rtl ? (win.sidebarShown ? 0 : Look.windowRadius) : Look.windowRadius
                color: "black"
            }
        }

        Rectangle {
            anchors.left: win.sidebarShown ? sidebar.right : parent.left
            anchors.right: parent.right
            height: Look.toolbar
            readonly property bool rtl: frame.LayoutMirroring.enabled
            topLeftRadius: rtl ? win.corner : (win.sidebarShown ? 0 : win.corner)
            topRightRadius: rtl ? (win.sidebarShown ? 0 : win.corner) : win.corner
            color: win.view === "list" && win.opened === "" ? Look.toolbarFill : Look.ground

            // The window moves by its toolbar; two clicks zoom it.
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler {
                onTapped: win.takeKeys()
                onDoubleTapped: App.titleBarDoubleClick(win)
            }
        }
        Toolbar {
            id: toolbar
            width: parent.width
            window: win
        }

        // Font files dropped on the window are added.
        DropArea {
            anchors.fill: parent
            keys: ["text/uri-list"]
            onDropped: (drop) => {
                if (!drop.hasUrls)
                    return;
                const local = Array.from(drop.urls ?? []).filter(u => u.toString().startsWith("file://"));
                if (local.length > 0) {
                    win.install(local);
                    drop.accept();
                }
            }
        }

        Alert {
            id: alert
            z: 80
            anchors.fill: parent
            window: win
        }
        SmartCollectionSheet {
            id: smartSheet
            anchors.fill: parent
            window: win
            onSaved: (id, name, match, rules) => win.saveSmartCollection(id, name, match, rules)
        }
        ValidationSheet {
            id: validationSheet
            anchors.fill: parent
            window: win
            onResolveRequested: (files) => win.resolveDuplicates(files)
            onRemoveCheckedRequested: (files) => win.removeValidatedFiles(files)
        }

        // Floating typeface drag pill for dragging families onto sidebar collections.
        Item {
            id: dragGhost
            z: 90
            visible: win.dragFamily !== ""
            x: win.dragPos.x
            y: win.dragPos.y
            width: 1
            height: 1
            Drag.active: win.dragFamily !== ""
            Drag.keys: ["fontbook/family"]
            Drag.hotSpot: Qt.point(0, 0)

            Rectangle {
                x: 12
                y: -14
                width: Math.min(220, ghostLabel.implicitWidth + 22)
                height: 28
                radius: 8
                color: Look.dark ? "#e8343332" : "#f2ffffff"
                border.width: 1
                border.color: Theme.accent.bg
                Text {
                    id: ghostLabel
                    anchors.centerIn: parent
                    width: parent.width - 18
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: win.dragFamily
                    textFormat: Text.PlainText
                    font.family: win.dragFamily
                    font.pixelSize: 13
                    color: Look.text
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

    // A typeface's own menu (a right click on it).
    Platform.Menu {
        id: familyMenu
        property string family
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        readonly property var item: win.families.find(entry => entry.family === family) ?? null
        readonly property string inCollection: win.section.startsWith("collection:") ? win.section.slice(11) : ""

        Platform.MenuItem { text: qsTr("Open"); onTriggered: win.open(familyMenu.family) }
        Platform.MenuItem {
            text: qsTr("Get Info")
            onTriggered: {
                win.select(familyMenu.family);
                win.infoShown = true;
            }
        }
        Platform.MenuItem { text: qsTr("Copy “%1”").arg(String(familyMenu.family ?? "").replace(/&/g, "&&")); onTriggered: App.copyText(familyMenu.family) }
        Platform.MenuItem { text: qsTr("Show in Files"); onTriggered: App.reveal(win.plain(familyMenu.item).file) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Validate “%1”…").arg(String(familyMenu.family ?? "").replace(/&/g, "&&")); onTriggered: win.validateFamily(familyMenu.family) }
        Platform.MenuItem { text: qsTr("Export “%1”…").arg(String(familyMenu.family ?? "").replace(/&/g, "&&")); onTriggered: win.exportFamily(familyMenu.family) }
        Platform.MenuSeparator {}
        Platform.Menu {
            id: addTo
            title: qsTr("Add to Collection")
            Platform.MenuItem { text: qsTr("New Collection"); onTriggered: win.newCollection(familyMenu.family) }
            Platform.MenuSeparator { visible: Book.collectionNames(win.collections).length > 0 }
            Instantiator {
                model: Book.collectionNames(win.collections)
                delegate: Platform.MenuItem {
                    required property string modelData
                    text: modelData.replace(/&/g, "&&")
                    onTriggered: {
                        if (win.collectionsCorrupt) { win.promptCorruptKey(false); return; }
                        win.collections = Book.withMember(win.collections, modelData, familyMenu.family);
                    }
                }
                onObjectAdded: (index, object) => addTo.insertItem(index + 2, object)
                onObjectRemoved: (index, object) => addTo.removeItem(object)
            }
        }
        Platform.MenuItem {
            visible: familyMenu.inCollection !== ""
            text: qsTr("Remove from “%1”").arg(String(familyMenu.inCollection ?? "").replace(/&/g, "&&"))
            onTriggered: {
                if (win.collectionsCorrupt) { win.promptCorruptKey(false); return; }
                win.collections = Book.withoutMember(win.collections, familyMenu.inCollection, familyMenu.family);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: (familyMenu.item?.disabled ? qsTr("Activate “%1”") : qsTr("Deactivate “%1”")).arg(String(familyMenu.family ?? "").replace(/&/g, "&&"))
            onTriggered: win.setFamilyActive(familyMenu.family, Boolean(familyMenu.item?.disabled))
        }
        Platform.MenuItem {
            text: qsTr("Remove “%1” Family…").arg(String(familyMenu.family ?? "").replace(/&/g, "&&"))
            enabled: familyMenu.item?.user ?? false
            onTriggered: win.removeFamily(familyMenu.family)
        }
    }
}
