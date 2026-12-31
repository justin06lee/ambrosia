import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Preview
import "view.mjs" as View

// A Preview window, measured from macOS 27's (Look.qml): the toolbar 52
// tall over the document on its dark ground, the sidebar flush down the
// left when it shows. One PDF, or one or more pictures. Frameless: it draws
// its own corners and lights (KWin draws the shadow; App.decorate asks for
// it) and is moved by its toolbar and resized by its edges.
Window {
    id: win

    // What it shows: one PDF, or pictures (`index` says which is up).
    required property var files
    // The name its place and size are kept under (Main.qml gives a PDF's
    // window one, from the PDF): the window opens where that one's last
    // did, as large.
    property string frameName: ""
    property int index: 0
    readonly property bool pdf: files.length === 1 && App.isPdf(files[0])
    readonly property Document doc: document
    readonly property var view: viewLoader.item
    // There is something to zoom, turn and list: not a locked PDF, nor a
    // file that couldn't be read.
    readonly property bool showsDocument: pdf ? document.pageCount > 0 : files.length > 1 || !(view?.failed ?? true)
    readonly property bool unreadable: pdf ? document.failed : (view?.failed ?? false)

    // "none", "thumbnails", "outline" (a PDF's table of contents) or "contact" (Contact Sheet).
    property string sidebarMode: "none"
    property string preContactSidebarMode: "thumbnails"
    readonly property bool contactSheet: sidebarMode === "contact" && showsDocument
    readonly property bool showingSearch: pdf && document.find !== "" && showsDocument
    readonly property bool sidebarShown: ((sidebarMode !== "none" && sidebarMode !== "contact") || showingSearch) && showsDocument
    function toggleContactSheet() {
        if (!showsDocument)
            return;
        if (sidebarMode === "contact") {
            sidebarMode = preContactSidebarMode;
        } else {
            preContactSidebarMode = sidebarMode;
            sidebarMode = "contact";
        }
        takeKeys();
    }
    function exitContactSheet() {
        if (sidebarMode === "contact")
            sidebarMode = preContactSidebarMode;
        takeKeys();
    }
    function openThumbMenu(pageIdx) {
        if (!showsDocument)
            return;
        if (view && pageIdx >= 0)
            view.goToPage(pageIdx);
        takeKeys();
        thumbContextMenu.open();
    }
    // View ▸ Slideshow (⇧⌘F): macOS Preview full-screen presentation with
    // floating translucent HUD, auto-advance timer, and keyboard navigation.
    property bool slideshowActive: false
    property bool slideshowPlaying: false
    property bool slideshowFit: true
    property bool slideshowHudVisible: true
    property int slideshowPreVisibility: Window.Windowed
    readonly property int slideshowCount: pdf ? document.pageCount : files.length
    readonly property int slideshowCurrent: pdf ? (view?.currentPage ?? 0) : index
    function revealSlideshowHud() {
        slideshowHudVisible = true;
        if (slideshowActive && slideshowPlaying)
            slideshowHudHide.restart();
        else
            slideshowHudHide.stop();
    }
    function startSlideshow() {
        if (!showsDocument || slideshowCount <= 0)
            return;
        if (sidebarMode === "contact")
            sidebarMode = preContactSidebarMode;
        slideshowPreVisibility = visibility;
        slideshowActive = true;
        slideshowPlaying = slideshowCount > 1;
        slideshowFit = true;
        revealSlideshowHud();
        showFullScreen();
        takeKeys();
    }
    function stopSlideshow() {
        if (!slideshowActive)
            return;
        slideshowActive = false;
        slideshowPlaying = false;
        slideshowHudHide.stop();
        if (slideshowPreVisibility === Window.FullScreen)
            showFullScreen();
        else if (slideshowPreVisibility === Window.Maximized)
            showMaximized();
        else
            showNormal();
        takeKeys();
    }
    function toggleSlideshow() {
        if (slideshowActive)
            stopSlideshow();
        else
            startSlideshow();
    }
    function slideshowJump(target) {
        if (slideshowCount <= 0)
            return;
        const clamped = Math.max(0, Math.min(slideshowCount - 1, target));
        if (view && view.goToPage)
            view.goToPage(clamped);
        else if (!pdf)
            index = clamped;
        revealSlideshowHud();
    }
    function slideshowStep(delta) {
        if (slideshowCount <= 1)
            return;
        const next = (slideshowCurrent + delta + slideshowCount) % slideshowCount;
        slideshowJump(next);
    }
    function slideshowTogglePlay() {
        if (slideshowCount <= 1)
            return;
        slideshowPlaying = !slideshowPlaying;
        revealSlideshowHud();
    }
    function slideshowOpenIndexSheet() {
        stopSlideshow();
        if (sidebarMode !== "contact")
            toggleContactSheet();
    }
    readonly property real side: sidebarShown ? Look.sidebarWidth : 0
    readonly property bool hasOutline: pdf && document.outline.length > 0
    readonly property bool canFind: pdf && document.pageCount > 0
    readonly property string activeFile: files[pdf ? 0 : index] ?? ""
    readonly property var currentBookmarks: pdf ? (Prefs.bookmarks, Prefs.bookmarksFor(activeFile)) : []
    readonly property var currentHighlights: pdf ? (Prefs.highlights, Prefs.highlightsFor(activeFile)) : []
    readonly property bool currentPageBookmarked: pdf && view ? (Prefs.bookmarks, Prefs.isBookmarked(activeFile, view.currentPage)) : false
    function toggleBookmark() {
        if (!pdf || !showsDocument || !view)
            return;
        const page = view.currentPage;
        let label = qsTr("Page %1").arg(page + 1);
        for (let i = 0; i < document.outline.length && document.outline[i].page <= page; ++i)
            label = qsTr("%1 (Page %2)").arg(document.outline[i].title).arg(page + 1);
        Prefs.toggleBookmark(activeFile, page, label);
    }
    // Main, which made this window: Quit asks every window through it.
    property var app: null
    // The picture in view has changes Save would write (cropped, sized,
    // flipped or turned): the title says Edited.
    readonly property bool edited: !pdf && (view?.edited ?? false)
    readonly property bool editable: !pdf && (view?.editable ?? false)
    // View ▸ Show Markup Toolbar: the bar of drawing tools under the
    // toolbar (a picture's; a PDF is never written here).
    property bool markupShown: App.markup
    readonly property bool canMarkup: editable
    readonly property bool markupUp: markupShown && canMarkup
    function toggleMarkup() {
        if (!canMarkup && !markupShown)
            return;
        markupShown = !markupShown;
        if (!markupShown && view)
            view.tool = "";
    }
    function annotate(kind) {
        if (canMarkup)
            view.addMark(kind);
    }
    property bool closingForSure: false

    function pageLabelFor(page) {
        const p = Math.max(0, Number(page) || 0);
        if (pdf && Prefs.logicalPages && document.pageCount > 0) {
            const lbl = document.pageLabel(p);
            if (lbl && lbl.length > 0)
                return lbl;
        }
        return String(p + 1);
    }

    readonly property string name: App.name(files[pdf ? 0 : index] ?? "")
    readonly property string subtitle: {
        if (!pdf)
            return files.length > 1 ? qsTr("%1 documents, %2 total pages").arg(files.length).arg(files.length) : "";
        const n = document.pageCount;
        if (n === 1)
            return qsTr("1 page");
        if (n <= 0)
            return "";
        if ((view?.across ?? 1) > 1 && view.shownPages[1] > view.shownPages[0]) {
            const l0 = pageLabelFor(view.shownPages[0]);
            const l1 = pageLabelFor(view.shownPages[1]);
            return qsTr("Pages %1–%2 of %3").arg(l0).arg(l1).arg(n);
        }
        const cur = view?.currentPage ?? 0;
        const lbl = pageLabelFor(cur);
        if (Prefs.logicalPages && lbl !== String(cur + 1))
            return qsTr("Page %1 (%2 of %3)").arg(lbl).arg(cur + 1).arg(n);
        return qsTr("Page %1 of %2").arg(cur + 1).arg(n);
    }

    // A window keeps its active look while one of its menus is open, as on
    // a Mac; --active draws it active for grabs.
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml). Yes or no, not a count: a missed word from
    // the bar must not leave the window lit for good.
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int corner: maximized ? 0 : Look.windowRadius
    onActiveChanged: if (active) menusOpen = 0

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
    // The keys go to the document; to the password field while a locked
    // PDF waits for one.
    function takeKeys() {
        if (pdf && document.locked)
            password.forceActiveFocus();
        else
            keys.forceActiveFocus();
    }
    function toggleZoom() {
        maximized ? showNormal() : showMaximized();
    }

    // Which of the window's pictures have changes, by their place in it.
    function changedOnes() {
        if (pdf || !view)
            return [];
        const ones = [];
        for (let i = 0; i < files.length; ++i) {
            if (App.edited(files[i]) || (view.turns[i] ?? 0) !== 0 || (view.marksBy[i] ?? []).length > 0)
                ones.push(i);
        }
        return ones;
    }
    function safeDecode(s) {
        try { return decodeURIComponent(s); } catch (e) { return s; }
    }
    // File ▸ Rename… and File ▸ Move To… (Round 144): relocates the active
    // document on disk and updates the window's file list & recent items.
    function relocateDocument(mode) {
        const at = pdf ? 0 : index;
        const cur = files[at] ?? "";
        if (!cur || !showsDocument)
            return;
        const local = String(cur).replace(/^file:\/\//, "");
        const decoded = safeDecode(local);
        const slash = decoded.lastIndexOf("/");
        const dir = slash > 0 ? decoded.slice(0, slash) : "/";
        const base = slash >= 0 ? decoded.slice(slash + 1) : decoded;
        const dot = base.lastIndexOf(".");
        const ext = dot > 0 ? base.slice(dot) : "";
        const stem = dot > 0 ? base.slice(0, dot) : base;
        Saving.show({
            title: mode === "rename" ? qsTr("Rename") : qsTr("Move To"),
            prompt: mode === "rename" ? qsTr("Rename:") : qsTr("Move To:"),
            acceptText: mode === "rename" ? qsTr("Rename") : qsTr("Move"),
            name: stem,
            folder: dir,
            extension: ext,
            save: (path) => {
                const targetUrl = String(Places.url(path));
                const err = App.relocate(cur, targetUrl);
                if (err !== "") {
                    alert.ask(mode === "rename" ? qsTr("Could not rename document.") : qsTr("Could not move document."),
                              err, [{ text: qsTr("OK"), role: "ok", primary: true }], () => {});
                    return;
                }
                const next = files.slice();
                next[at] = targetUrl;
                win.files = next;
                App.noteRecent(next);
            },
        }, win);
    }
    function renameDocument() { relocateDocument("rename"); }
    function moveDocument() { relocateDocument("move"); }
    property bool titlePopoverOpen: false
    function openTitlePopover() {
        const at = pdf ? 0 : index;
        const cur = files[at] ?? "";
        if (!cur || !showsDocument || edited)
            return;
        const local = safeDecode(String(cur).replace(/^file:\/\//, ""));
        const slash = local.lastIndexOf("/");
        const dir = slash > 0 ? local.slice(0, slash) : "/";
        const base = slash >= 0 ? local.slice(slash + 1) : local;
        const dot = base.lastIndexOf(".");
        const stem = dot > 0 ? base.slice(0, dot) : base;
        const folderName = dir === "/" ? "/" : dir.slice(dir.lastIndexOf("/") + 1);
        titlePopover.documentName = stem;
        const existingTags = Places.readTags(local);
        titlePopover.tags = Array.isArray(existingTags) ? existingTags.join(", ") : "";
        titlePopover.locationLabel = folderName;
        titlePopover.locked = Places.isLocked(local);
        win.titlePopoverOpen = true;
        Qt.callLater(titlePopover.focusName);
    }
    function commitTitlePopover() {
        win.titlePopoverOpen = false;
        const at = pdf ? 0 : index;
        const cur = files[at] ?? "";
        if (!cur || !showsDocument || edited)
            return;
        const local = safeDecode(String(cur).replace(/^file:\/\//, ""));
        const slash = local.lastIndexOf("/");
        const dir = slash > 0 ? local.slice(0, slash) : "/";
        const base = slash >= 0 ? local.slice(slash + 1) : local;
        const dot = base.lastIndexOf(".");
        const ext = dot > 0 ? base.slice(dot) : "";
        const stem = dot > 0 ? base.slice(0, dot) : base;
        const wantedStem = titlePopover.documentName.trim().replace(/\//g, ":");
        let finalPath = local;
        if (wantedStem !== "" && wantedStem !== stem) {
            const targetPath = (dir === "/" ? "" : dir) + "/" + wantedStem + ext;
            const targetUrl = String(Places.url(targetPath));
            const err = App.relocate(cur, targetUrl);
            if (err !== "") {
                alert.ask(qsTr("Could not rename document."), err, [{ text: qsTr("OK"), role: "ok", primary: true }], () => {});
                return;
            }
            const next = files.slice();
            next[at] = targetUrl;
            win.files = next;
            App.noteRecent(next);
            finalPath = targetPath;
        }
        const rawTags = titlePopover.tags.trim();
        const tagList = rawTags === "" ? [] : rawTags.split(",").map(s => s.trim()).filter(s => s !== "");
        Places.applyTags(finalPath, tagList);
        takeKeys();
    }
    function duplicateDocument() {
        const at = pdf ? 0 : index;
        const cur = files[at] ?? "";
        if (!cur || !showsDocument)
            return;
        const dup = App.duplicateFile(cur);
        if (String(dup) === "") {
            alert.ask(qsTr("Could not duplicate document."), qsTr("Check permissions on the destination folder."),
                      [{ text: qsTr("OK"), role: "ok", primary: true }], () => {});
            return;
        }
        App.noteRecent([String(dup)]);
        if (win.app)
            win.app.open([String(dup)]);
    }
    function trashDocument() {
        const at = pdf ? 0 : index;
        const cur = files[at] ?? "";
        if (!cur || !showsDocument)
            return;
        if (!App.moveToTrash(cur)) {
            alert.ask(qsTr("Could not move document to Trash."), qsTr("The file could not be trashed."),
                      [{ text: qsTr("OK"), role: "ok", primary: true }], () => {});
            return;
        }
        if (pdf || files.length <= 1) {
            win.close();
            return;
        }
        if (view && view.removedAt)
            view.removedAt(at);
        const next = files.slice();
        next.splice(at, 1);
        win.files = next;
        if (win.index >= next.length)
            win.index = next.length - 1;
    }
    function revealDocument() {
        const at = pdf ? 0 : index;
        const cur = files[at] ?? "";
        if (cur && showsDocument)
            App.reveal(cur);
    }
    function setDesktopPicture() {
        const cur = files[index] ?? "";
        if (cur && showsDocument && !pdf)
            App.setDesktopPicture(cur);
    }
    function shareDocument(target) {
        const at = pdf ? 0 : index;
        const cur = files[at] ?? "";
        if (cur && showsDocument)
            App.share(target, cur);
    }

    // File ▸ Save: each changed picture written over its file (App.save
    // says so itself when one can't be). True when all were. Only pictures
    // that actually saved have their turns and undo history cleared so a
    // failed/read-only save never destroys the user's Undo stack.
    property var diskStamps: ({})
    function captureDiskStamps() {
        if (typeof App.fileStamp !== "function")
            return;
        const next = Object.assign({}, diskStamps);
        for (let i = 0; i < files.length; ++i) {
            const u = String(files[i] || "");
            if (u !== "" && !(u in next))
                next[u] = String(App.fileStamp(files[i]) || "");
        }
        diskStamps = next;
    }
    onFilesChanged: captureDiskStamps()

    function save(approvedStamps, then) {
        const dirty = changedOnes();
        const priorApproved = (approvedStamps && typeof approvedStamps === "object")
            ? approvedStamps
            : ({});
        const unrecoverableSet = {};
        const unrecoverableMissingNames = [];
        if (approvedStamps !== true && typeof App.fileStamp === "function") {
            const missingNames = [];
            const changedNames = [];
            const conflictStamps = {};
            for (const i of dirty) {
                const u = String(files[i] || "");
                const orig = String(diskStamps[u] || "");
                if (orig === "")
                    continue;
                const cur = String(App.fileStamp(files[i]) || "");
                const isMissing = (cur === "missing");
                const isChanged = (!isMissing && cur !== "" && cur !== orig);
                if (!isMissing && !isChanged)
                    continue;
                if (isMissing && !App.edited(files[i])) {
                    unrecoverableSet[i] = true;
                    unrecoverableMissingNames.push("“" + App.name(u) + "”");
                    continue;
                }
                if ((u in priorApproved) && String(priorApproved[u]) === cur)
                    continue;
                conflictStamps[u] = cur;
                if (isMissing)
                    missingNames.push("“" + App.name(u) + "”");
                else
                    changedNames.push("“" + App.name(u) + "”");
            }
            const totalConflicts = missingNames.length + changedNames.length;
            if (totalConflicts > 0) {
                let heading = "";
                let detail = "";
                let actionLabel = qsTr("Overwrite");
                if (totalConflicts === 1 && missingNames.length === 1) {
                    heading = qsTr("The document %1 was moved or deleted.").arg(missingNames[0]);
                    detail = qsTr("Another application moved or deleted this file. Do you want to save a new copy at the original location?");
                    actionLabel = qsTr("Save Again");
                } else if (totalConflicts === 1 && changedNames.length === 1) {
                    heading = qsTr("The document %1 has been changed by another application.").arg(changedNames[0]);
                    detail = qsTr("Saving will overwrite the changes made on disk since you opened or last saved it.");
                    actionLabel = qsTr("Overwrite");
                } else {
                    heading = missingNames.length === 0
                        ? qsTr("%1 documents have been changed by another application.").arg(changedNames.length)
                        : changedNames.length === 0
                            ? qsTr("%1 documents were moved or deleted.").arg(missingNames.length)
                            : qsTr("%1 documents were changed or removed on disk.").arg(totalConflicts);
                    const parts = [];
                    if (changedNames.length > 0)
                        parts.push(qsTr("Changed on disk: %1.").arg(changedNames.join(", ")));
                    if (missingNames.length > 0)
                        parts.push(qsTr("Moved or deleted: %1.").arg(missingNames.join(", ")));
                    parts.push(qsTr("Saving will overwrite or recreate every listed file."));
                    detail = parts.join(" ");
                    actionLabel = changedNames.length > 0 ? qsTr("Overwrite All") : qsTr("Save All");
                }
                const nextApproved = Object.assign({}, priorApproved, conflictStamps);
                addSaveContinuation(then);
                alert.ask(heading,
                          detail,
                          [{ text: actionLabel, role: "overwrite", primary: true },
                           { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                          (role) => {
                              if (role === "overwrite") {
                                  const run = takeSaveContinuations();
                                  win.save(nextApproved, run);
                              } else {
                                  clearSaveContinuations();
                              }
                          },
                          "diskConflict",
                          () => {
                              if (typeof App.fileStamp !== "function")
                                  return false;
                              for (const u of Object.keys(conflictStamps)) {
                                  if (String(App.fileStamp(u) || "") !== String(conflictStamps[u])) {
                                      const run = takeSaveContinuations();
                                      Qt.callLater(() => win.save(priorApproved, run));
                                      return false;
                                  }
                              }
                              return true;
                          });
                return false;
            }
        }
        let all = true;
        let savedAny = false;
        const burnFailed = {};
        if (view && view.burn) {
            for (const i of dirty) {
                if (unrecoverableSet[i]) {
                    all = false;
                    continue;
                }
                if (!view.burn(i)) {
                    burnFailed[i] = true;
                    all = false;
                }
            }
        }
        const turns = Object.assign({}, view?.turns ?? {});
        const nextStamps = Object.assign({}, diskStamps);
        for (const i of dirty) {
            if (unrecoverableSet[i]) {
                all = false;
                continue;
            }
            if (burnFailed[i])
                continue;
            if (App.save(files[i], turns[i] ?? 0)) {
                turns[i] = 0;
                if (typeof App.fileStamp === "function")
                    nextStamps[String(files[i] || "")] = String(App.fileStamp(files[i]) || "");
                if (view && view.forgetAt)
                    view.forgetAt(i);
                savedAny = true;
            } else {
                all = false;
            }
        }
        diskStamps = nextStamps;
        if (view) {
            view.turns = turns;
            if (savedAny) {
                view.clearSelection();
                Qt.callLater(view.refit);
            }
        }
        if (unrecoverableMissingNames.length > 0) {
            clearSaveContinuations();
            const heading = unrecoverableMissingNames.length === 1
                ? qsTr("The document %1 was moved or deleted and cannot be saved again.").arg(unrecoverableMissingNames[0])
                : qsTr("%1 documents were moved or deleted and cannot be saved again.").arg(unrecoverableMissingNames.length);
            const detail = unrecoverableMissingNames.length === 1
                ? qsTr("The original file is gone and Preview has no edited pixel copy in memory to recreate it.")
                : qsTr("The original files are gone and Preview has no edited pixel copy in memory to recreate them: %1.").arg(unrecoverableMissingNames.join(", "));
            alert.ask(heading,
                      detail,
                      [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }],
                      null,
                      "diskMissingUnrecoverable");
        }
        if (all && then)
            then();
        return all;
    }
    // File ▸ Revert to Saved: reload changed pictures from disk. Only refresh
    // diskStamps and drop in-memory edits for files whose reload actually
    // succeeded; if a file was deleted or is unreadable, keep its old stamp
    // and edits and tell the user it couldn't be reverted.
    function revert() {
        const dirty = changedOnes();
        const nextStamps = Object.assign({}, diskStamps);
        const turns = Object.assign({}, view?.turns ?? {});
        const failedNames = [];
        let revertedAny = false;
        for (const i of dirty) {
            const u = String(files[i] || "");
            const liveStamp = (typeof App.fileStamp === "function") ? String(App.fileStamp(files[i]) || "") : "";
            const ok = (liveStamp !== "missing") && (App.revert(files[i]) !== false);
            if (!ok) {
                failedNames.push("“" + App.name(u) + "”");
                continue;
            }
            revertedAny = true;
            turns[i] = 0;
            if (u !== "" && liveStamp !== "")
                nextStamps[u] = liveStamp;
            if (view) {
                if (view.dropMarksAt)
                    view.dropMarksAt(i);
                if (view.forgetAt)
                    view.forgetAt(i);
            }
        }
        diskStamps = nextStamps;
        if (view && revertedAny) {
            view.turns = turns;
            view.clearSelection();
            Qt.callLater(view.refit);
        }
        if (failedNames.length > 0) {
            const heading = failedNames.length === 1
                ? qsTr("The document %1 could not be reverted.").arg(failedNames[0])
                : qsTr("%1 documents could not be reverted.").arg(failedNames.length);
            const detail = failedNames.length === 1
                ? qsTr("The file could not be read from disk. It may have been moved, deleted, or made unreadable.")
                : qsTr("Could not read from disk: %1.").arg(failedNames.join(", "));
            alert.ask(heading, detail, [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
        }
    }
    // Discard edits when closing a window ("Revert Changes"): drop in-memory
    // edits unconditionally unless another open window still holds the file.
    function discardAll() {
        for (const i of changedOnes()) {
            const shared = win.app && typeof win.app.isOpenElsewhere === "function"
                && win.app.isOpenElsewhere(files[i], win);
            if (!shared)
                App.revert(files[i], true);
        }
        if (view) {
            view.dropMarks();
            view.turns = {};
            view.forget();
            view.clearSelection();
        }
    }
    // Closing with changes asks first, as TextEdit's windows do.
    // Pending continuations combine repeat calls (e.g. Close followed by Quit)
    // so each runs at most once on Save/Discard and Cancel cancels all of them.
    property var closeContinuations: []
    property var saveContinuations: []
    function addCloseContinuation(fn) {
        if (typeof fn === "function" && closeContinuations.indexOf(fn) < 0)
            closeContinuations = closeContinuations.concat([fn]);
    }
    function clearCloseContinuations() {
        closeContinuations = [];
    }
    function takeCloseContinuations() {
        const list = closeContinuations.slice();
        closeContinuations = [];
        let ran = false;
        return () => {
            if (ran)
                return;
            ran = true;
            for (let i = 0; i < list.length; ++i)
                list[i]();
        };
    }
    function addSaveContinuation(fn) {
        if (typeof fn === "function" && saveContinuations.indexOf(fn) < 0)
            saveContinuations = saveContinuations.concat([fn]);
    }
    function clearSaveContinuations() {
        saveContinuations = [];
    }
    function takeSaveContinuations() {
        const list = saveContinuations.slice();
        saveContinuations = [];
        let ran = false;
        return () => {
            if (ran)
                return;
            ran = true;
            for (let i = 0; i < list.length; ++i)
                list[i]();
        };
    }
    onClosing: (close) => {
        if (!closingForSure && changedOnes().length > 0) {
            close.accepted = false;
            askClose(null);
        }
    }
    function askClose(then) {
        addCloseContinuation(then);
        const ones = changedOnes();
        alert.ask(ones.length === 1 ? qsTr("Do you want to save the changes made to the document “%1”?").arg(App.name(files[ones[0]]))
                                    : qsTr("Do you want to save the changes made to %1 documents?").arg(ones.length),
                  qsTr("Your changes will be lost if you don’t save them."),
                  [{ text: qsTr("Save"), role: "save", primary: true },
                   { text: qsTr("Revert Changes"), role: "discard", discard: true },
                   { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role === "save") {
                          const run = takeCloseContinuations();
                          win.save(false, () => win.finish(run));
                      } else if (role === "discard") {
                          const run = takeCloseContinuations();
                          win.discardAll();
                          win.finish(run);
                      } else {
                          clearCloseContinuations();
                      }
                  },
                  "close",
                  () => {
                      if (win.changedOnes().length > 0 && !win.closingForSure)
                          return true;
                      if (!win.closingForSure) {
                          const run = takeCloseContinuations();
                          Qt.callLater(() => win.finish(run));
                      }
                      return false;
                  });
    }
    function finish(then) {
        const extra = takeCloseContinuations();
        clearSaveContinuations();
        alert.clearQueue();
        closingForSure = true;
        close();
        if (then)
            then();
        extra();
    }
    // Tools ▸ Show Inspector (⌘I): macOS 26 270 pt right-hand inspector pane
    // embedded inside the window body.
    property bool inspecting: false
    readonly property real inspectorWidth: inspecting ? 270 : 0
    function inspect() {
        if (showsDocument || inspecting)
            inspecting = !inspecting;
    }
    // Go ▸ Go to Page…
    function goTo() {
        if (showsDocument && view.pageCount > 1)
            goCard.ask(pageLabelFor(view.currentPage), view.pageCount, (page) => view.jump(page - 1));
    }
    // Tools ▸ Adjust Color…
    function adjustColor() {
        if (editable)
            adjustColorCard.visible ? adjustColorCard.dismiss() : adjustColorCard.open();
    }
    // Tools ▸ Assign Profile…
    function assignProfile() {
        if (editable)
            profileCard.open(App.colorProfile(view.source));
    }
    // Tools ▸ Adjust Size…
    function adjustSize() {
        if (editable)
            sizeCard.ask(Qt.size(view.shown.width, view.shown.height),
                         (width, height, dpi, resample) => view.resize(width, height, dpi, resample),
                         App.imageDpi(view.source),
                         App.fileSize(view.source));
    }
    // View ▸ Scale…
    function askScale() {
        if (!showsDocument || !view)
            return;
        const pct = (view.zoom ?? 1) * 100;
        scaleSheet.open(pct, (nextPct) => {
            if (view.setZoom) view.setZoom(nextPct / 100);
            else view.zoom = Math.max(0.1, Math.min(16, nextPct / 100));
        });
    }
    function showPrintPasswordWarning() {
        printPasswordWarningSheet.open();
    }
    function showMultiErrors(list, otherText, cbOther, cbOk) {
        multiErrorSheet.open(list, otherText, cbOther, cbOk);
    }
    readonly property bool textInputFocused: toolbar.search.editing
        || (activeFocusItem !== null && typeof activeFocusItem.insert === "function" && !activeFocusItem.readOnly)
    readonly property bool anyFieldFocused: toolbar.search.editing
        || (activeFocusItem !== null && typeof activeFocusItem.copy === "function" && typeof activeFocusItem.selectAll === "function")
    property bool magnifierOn: false
    property real magnifierZoom: 2.5
    property real magnifierX: 320
    property real magnifierY: 260
    function toggleMagnifier() {
        if (!showsDocument || contactSheet || slideshowActive) {
            magnifierOn = false;
            return;
        }
        magnifierOn = !magnifierOn;
        if (magnifierOn) {
            magnifierX = viewLoader.width / 2;
            magnifierY = viewLoader.height / 2;
        }
        takeKeys();
    }
    function stepMagnifierZoom(delta) {
        magnifierZoom = Math.max(1.5, Math.min(6.0, Math.round((magnifierZoom + delta) * 2) / 2));
    }

    function openSidebarAnnotationsOptions() {
        sidebarAnnotationsSheet.open();
    }
    function copy() {
        if (!toolbar.search.editing)
            view?.copy();
    }
    function quit() {
        if (app)
            app.quit();
        else
            Qt.quit();
    }
    function selectAll() {
        if (!toolbar.search.editing)
            view?.selectAll();
    }
    function find() {
        if (canFind)
            toolbar.search.focusField();
    }
    property int searchSortMode: 0 // 0 = Search Rank (most hits per page first), 1 = Page Order
    function sortedMatchSummaries() {
        const src = document.matchSummaries || [];
        const list = [];
        for (let i = 0; i < src.length; ++i)
            list.push(src[i]);
        if (searchSortMode === 1) {
            list.sort((a, b) => (a.page - b.page) || (a.index - b.index));
            return list;
        }
        const counts = Object.create(null);
        for (let i = 0; i < list.length; ++i) {
            const p = String(list[i].page);
            counts[p] = (counts[p] || 0) + 1;
        }
        list.sort((a, b) => {
            const diff = (counts[String(b.page)] || 0) - (counts[String(a.page)] || 0);
            if (diff !== 0) return diff;
            return (a.page - b.page) || (a.index - b.index);
        });
        return list;
    }
    function findNext(direction) {
        if (canFind)
            view.findNext(direction);
    }
    function keyPressed(event) {
        if (!view || !showsDocument)
            return;
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        if (cmd && !(event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Period) {
            if (slideshowActive) stopSlideshow();
            else if (contactSheet) exitContactSheet();
            else if (magnifierOn) magnifierOn = false;
            else if (toolbar.search.text !== "") toolbar.search.text = "";
            else view.clearSelection();
            event.accepted = true;
            return;
        }
        if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
            return;
        if (slideshowActive) {
            switch (event.key) {
            case Qt.Key_Escape: stopSlideshow(); event.accepted = true; return;
            case Qt.Key_Space: slideshowTogglePlay(); event.accepted = true; return;
            case Qt.Key_Left:
            case Qt.Key_Up:
            case Qt.Key_PageUp: slideshowStep(-1); event.accepted = true; return;
            case Qt.Key_Right:
            case Qt.Key_Down:
            case Qt.Key_PageDown: slideshowStep(1); event.accepted = true; return;
            case Qt.Key_Home: slideshowJump(0); event.accepted = true; return;
            case Qt.Key_End: slideshowJump(slideshowCount - 1); event.accepted = true; return;
            case Qt.Key_A: slideshowFit = !slideshowFit; revealSlideshowHud(); event.accepted = true; return;
            }
            return;
        }
        if (contactSheet) {
            switch (event.key) {
            case Qt.Key_Left: contactSheetView.step(-1, 0); event.accepted = true; return;
            case Qt.Key_Right: contactSheetView.step(1, 0); event.accepted = true; return;
            case Qt.Key_Up: contactSheetView.step(0, -1); event.accepted = true; return;
            case Qt.Key_Down: contactSheetView.step(0, 1); event.accepted = true; return;
            case Qt.Key_Home: contactSheetView.step(-100000, 0); event.accepted = true; return;
            case Qt.Key_End: contactSheetView.step(100000, 0); event.accepted = true; return;
            case Qt.Key_Return:
            case Qt.Key_Enter: contactSheetView.openSelected(); event.accepted = true; return;
            case Qt.Key_Escape: exitContactSheet(); event.accepted = true; return;
            }
        }
        if (event.key === Qt.Key_QuoteLeft && !textInputFocused) {
            toggleMagnifier();
            event.accepted = true;
            return;
        }
        if (magnifierOn) {
            if (event.key === Qt.Key_Escape) { magnifierOn = false; event.accepted = true; return; }
            if (event.key === Qt.Key_Plus || event.key === Qt.Key_Equal) { stepMagnifierZoom(0.5); event.accepted = true; return; }
            if (event.key === Qt.Key_Minus) { stepMagnifierZoom(-0.5); event.accepted = true; return; }
        }
        // A chosen mark's keys are Markup's.
        if (!pdf && view.markKey(event)) {
            event.accepted = true;
            return;
        }
        switch (event.key) {
        case Qt.Key_Up: view.arrow(0, -1); break;
        case Qt.Key_Down: view.arrow(0, 1); break;
        case Qt.Key_Left: view.arrow(-1, 0); break;
        case Qt.Key_Right: view.arrow(1, 0); break;
        case Qt.Key_Space: view.pageStep(event.modifiers & Qt.ShiftModifier ? -1 : 1); break;
        case Qt.Key_PageUp: view.pageStep(-1); break;
        case Qt.Key_PageDown: view.pageStep(1); break;
        case Qt.Key_Home: view.toStart(); break;
        case Qt.Key_End: view.toEnd(); break;
        case Qt.Key_Escape:
            if (toolbar.search.text !== "")
                toolbar.search.text = "";
            else
                view.clearSelection();
            break;
        default: return;
        }
        event.accepted = true;
    }

    // The window a document opens in (view.mjs): a picture at its own size
    // with a little ground above and below, a PDF's first page at actual
    // size beside the sidebar, either as far as the screen has room.
    function arrange() {
        if (!files || files.length === 0)
            return;
        const screen = { width: Screen.width - 2 * Look.screenSide, height: Screen.height - Look.screenTop - Look.screenBottom };
        const chrome = (side) => ({ side: side, toolbar: Look.toolbar, margin: Look.pictureMargin, beside: Look.pagesBeside, minWidth: Look.minWidth, minHeight: Look.minHeight });
        if (pdf) {
            if (document.pageCount === 0)
                return;
            sidebarMode = App.sidebar !== "" ? App.sidebar : document.pageCount > 1 ? "thumbnails" : "none";
            const pages = View.layout(document.pageSizes, {}, 1, Look.pageGap).height;
            const opened = View.pagesWindow(document.pageSizes[0], pages, screen, chrome(sidebarMode !== "none" ? Look.sidebarWidth : 0));
            width = opened.width;
            height = opened.height;
        } else {
            sidebarMode = App.sidebar === "none" || App.sidebar === "thumbnails" ? App.sidebar : files.length > 1 ? "thumbnails" : "none";
            const size = App.imageSize(files[0]);
            if (size.width <= 0 || size.height <= 0)
                return;
            const opened = View.pictureWindow(size, screen, chrome(sidebarMode !== "none" ? Look.sidebarWidth : 0));
            width = opened.width;
            height = opened.height;
        }
    }

    width: 640
    height: 480
    minimumWidth: Look.minWidth
    minimumHeight: Look.minHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: name

    readonly property Appearance appearance: Appearance {}
    MenuBar { preview: win }
    Document {
        id: document
        source: win.pdf ? win.files[0] : ""
    }

    Component.onCompleted: {
        captureDiskStamps();
        arrange();
        visible = true;
        takeKeys();
        if (App.zoom > 0 && view) {
            Qt.callLater(() => {
                view.fitting = "";
                view.setZoom(App.zoom);
            });
        }
        if (App.find !== "" && canFind)
            toolbar.search.text = App.find;
    }
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.windowRadius);
            Qt.callLater(App.shown, win);
        }
    }

    // What's typed in the search field is looked for a moment after the
    // typing stops.
    Connections {
        target: toolbar.search
        function onTextChanged() {
            findDelay.restart();
        }
    }
    Timer {
        id: findDelay
        interval: 150
        onTriggered: document.find = toolbar.search.text
    }
    Timer {
        id: slideshowTimer
        interval: 4000
        repeat: true
        running: win.slideshowActive && win.slideshowPlaying && win.slideshowCount > 1
        onTriggered: win.slideshowStep(1)
    }
    Timer {
        id: slideshowHudHide
        interval: 2500
        onTriggered: if (win.slideshowActive && win.slideshowPlaying) win.slideshowHudVisible = false
    }

    Shortcut { sequences: ["Ctrl+N", "Meta+N"]; enabled: App.clipboardHasImage; onActivated: win.act("newFromClipboard", App.newFromClipboard); onActivatedAmbiguously: win.act("newFromClipboard", App.newFromClipboard) }
    Shortcut { sequences: ["Ctrl+O", "Meta+O"]; onActivated: win.act("open", () => App.chooseFiles()); onActivatedAmbiguously: win.act("open", () => App.chooseFiles()) }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.act("close", win.close); onActivatedAmbiguously: win.act("close", win.close) }
    Shortcut { sequences: ["Ctrl+P", "Meta+P"]; enabled: win.showsDocument; onActivated: win.act("print", win.printOut); onActivatedAmbiguously: win.act("print", win.printOut) }

    // The Print panel, over this window (kit/Printing.qml): a PDF as it
    // is, its pages fitted to the paper; pictures as a PDF made for the
    // paper, a page each.
    function printOut() {
        if (!showsDocument)
            return;
        const title = name.replace(/\.[^.]+$/, "");
        if (pdf) {
            Printing.show({ title: title, file: files[0] }, win);
        } else {
            view.burnAll();
            Printing.show({ title: title, pdf: false, make: (file, size) => App.picturesPdf(files, file, size) }, win);
        }
    }
    // File > Export…: the Save sheet with the kinds it can be written as
    // and each kind's own choices, as a Mac's: a JPEG's quality, whether a
    // PNG keeps what is see-through, a TIFF's compression, how many pixels
    // to the inch a PDF's page is drawn at, and how large the file will
    // be, worked out again as the choices change. Export as PDF…, the same
    // with no choice.
    property var exportSet: null
    property int exportAsked: 0
    function sizeWords(bytes) {
        return bytes < 0 ? "" : bytes < 1000 ? bytes + " bytes"
            : bytes < 999500 ? Math.round(bytes / 1000) + " KB"
            : bytes < 999950000 ? (bytes / 1e6).toFixed(1).replace(/\.0$/, "") + " MB"
            : (bytes / 1e9).toFixed(2) + " GB";
    }
    Connections {
        target: App
        function onExportMeasured(asked, bytes) {
            if (asked === win.exportAsked && win.exportSet)
                win.exportSet("size", win.sizeWords(bytes));
        }
        function onRecentsCorrupt(path) {
            alert.ask(qsTr("Recent items couldn’t be updated."),
                      qsTr("“%1” is unreadable or corrupt and was left unchanged. Choose File ▸ Open Recent ▸ Clear Menu (or move that file aside) to reset it.").arg(path),
                      [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null, "recentsCorrupt");
        }
    }
    function exportAs(onlyPdf) {
        if (!showsDocument)
            return;
        const fromPdf = pdf;
        if (!pdf)
            view.burn(index);
        const source = files[pdf ? 0 : index];
        const page = pdf ? (view?.currentPage ?? 0) : 0;
        const turns = pdf ? 0 : (view?.quarter ?? 0);
        const can = App.exportFormats();
        const kinds = [{ text: "JPEG", value: "jpeg" }, { text: "PDF", value: "pdf" }, { text: "PNG", value: "png" }, { text: "TIFF", value: "tiff" }]
            .filter(kind => kind.value === "pdf" || can.includes(kind.value));
        const suffix = (name.match(/\.([^.]+)$/)?.[1] ?? "").toLowerCase();
        const now = pdf ? "pdf" : ({ jpg: "jpeg", jpeg: "jpeg", png: "png", tif: "tiff", tiff: "tiff" }[suffix] ?? "png");
        const endings = { jpeg: ".jpg", png: ".png", tiff: ".tiff", pdf: ".pdf" };
        const seeThrough = !fromPdf && App.hasAlpha(source);
        const picture = (values) => values.format !== "pdf";
        const done = () => {
            win.exportSet = null;
            App.forgetExport();
        };
        const quartzFilters = [
            { text: qsTr("None"), value: "none" },
            { text: qsTr("Black & White"), value: "bw" },
            { text: qsTr("Gray Tone"), value: "gray" },
            { text: qsTr("Sepia Tone"), value: "sepia" },
            { text: qsTr("Lightness Increase"), value: "lighter" },
            { text: qsTr("Lightness Decrease"), value: "darker" },
            { text: qsTr("Reduce File Size"), value: "reduce" },
        ];
        Saving.show({
            name: name.replace(/\.[^.]+$/, ""),
            prompt: qsTr("Export As:"),
            extension: (values) => onlyPdf ? ".pdf" : (endings[values.format] ?? ""),
            rows: onlyPdf ? [
                { key: "quartzFilter", label: qsTr("Quartz Filter:"), items: quartzFilters, current: "none" },
                { key: "encrypt", kind: "check", text: qsTr("Encrypt"), current: false },
                { key: "password", kind: "password", label: qsTr("Password:"), current: "", shown: (values) => !!values.encrypt },
                { key: "verify", kind: "password", label: qsTr("Verify:"), current: "", shown: (values) => !!values.encrypt },
            ] : [
                { key: "format", label: qsTr("Format:"), items: kinds, current: kinds.some(kind => kind.value === now) ? now : "pdf" },
                { key: "quartzFilter", label: qsTr("Quartz Filter:"), items: quartzFilters, current: "none" },
                { key: "encrypt", kind: "check", text: qsTr("Encrypt"), current: false, shown: (values) => values.format === "pdf" },
                { key: "password", kind: "password", label: qsTr("Password:"), current: "", shown: (values) => values.format === "pdf" && !!values.encrypt },
                { key: "verify", kind: "password", label: qsTr("Verify:"), current: "", shown: (values) => values.format === "pdf" && !!values.encrypt },
                { key: "quality", kind: "slider", label: qsTr("Quality:"), least: qsTr("Least"), most: qsTr("Best"), current: 0.85, shown: (values) => values.format === "jpeg" },
                { key: "alpha", kind: "check", text: qsTr("Alpha"), current: true, shown: (values) => seeThrough && (values.format === "png" || values.format === "tiff") },
                { key: "compression", label: qsTr("Compression:"), items: [{ text: qsTr("None"), value: "none" }, { text: "LZW", value: "lzw" }], current: "none", shown: (values) => values.format === "tiff" },
                { key: "resolution", kind: "field", label: qsTr("Resolution:"), unit: "", least: 7, most: 1200, current: 150, shown: (values) => fromPdf && picture(values) },
                { key: "resUnit", label: qsTr("Units:"), items: [{ text: qsTr("pixels/inch"), value: "inch" }, { text: qsTr("pixels/cm"), value: "cm" }], current: "inch", shown: (values) => fromPdf && picture(values) },
                { key: "size", kind: "words", label: qsTr("File Size:"), current: "", shown: picture },
            ],
            changed: (values, set) => {
                if (onlyPdf || !picture(values))
                    return;
                win.exportSet = set;
                win.exportAsked = App.measureExport(source, page, turns, values.format, values);
            },
            save: (path, values) => {
                done();
                App.exportAs(source, page, turns, Places.url(path), onlyPdf ? "pdf" : values.format, values);
            },
            cancel: done,
        }, win);
    }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", win.showMinimized); onActivatedAmbiguously: win.act("minimize", win.showMinimized) }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: win.act("quit", win.quit); onActivatedAmbiguously: win.act("quit", win.quit) }
    Shortcut { sequences: ["Ctrl+Z", "Meta+Z"]; enabled: !win.anyFieldFocused && (win.view?.canUndo ?? false); onActivated: win.act("undo", () => win.view.undo()); onActivatedAmbiguously: win.act("undo", () => win.view.undo()) }
    Shortcut { sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]; enabled: !win.anyFieldFocused && (win.view?.canRedo ?? false); onActivated: win.act("redo", () => win.view.redo()); onActivatedAmbiguously: win.act("redo", () => win.view.redo()) }
    Shortcut { sequences: ["Ctrl+X", "Meta+X"]; enabled: !win.anyFieldFocused && win.editable && (win.view?.selected ?? false); onActivated: win.act("cut", () => win.view.cut()); onActivatedAmbiguously: win.act("cut", () => win.view.cut()) }
    Shortcut { sequences: ["Ctrl+Shift+I", "Meta+Shift+I"]; enabled: win.editable && (win.view?.selected ?? false); onActivated: win.act("invertSelection", () => win.view.invertSelection()); onActivatedAmbiguously: win.act("invertSelection", () => win.view.invertSelection()) }
    Shortcut { sequences: ["Ctrl+Alt+G", "Meta+Alt+G"]; enabled: win.showsDocument; onActivated: win.act("goTo", win.goTo); onActivatedAmbiguously: win.act("goTo", win.goTo) }
    Shortcut { sequences: ["Ctrl+[", "Meta+[", "Alt+Left"]; enabled: win.view?.canGoBack ?? false; onActivated: win.act("back", () => win.view.back()); onActivatedAmbiguously: win.act("back", () => win.view.back()) }
    Shortcut { sequences: ["Ctrl+]", "Meta+]", "Alt+Right"]; enabled: win.view?.canGoForward ?? false; onActivated: win.act("forward", () => win.view.forward()); onActivatedAmbiguously: win.act("forward", () => win.view.forward()) }
    Shortcut { sequences: ["Ctrl+S", "Meta+S"]; enabled: win.edited; onActivated: win.act("save", win.save); onActivatedAmbiguously: win.act("save", win.save) }
    Shortcut { sequences: ["Ctrl+Shift+S", "Meta+Shift+S"]; enabled: win.showsDocument; onActivated: win.act("duplicate", win.duplicateDocument); onActivatedAmbiguously: win.act("duplicate", win.duplicateDocument) }
    Shortcut { sequences: ["Ctrl+Backspace", "Meta+Backspace"]; enabled: win.showsDocument && !win.edited; onActivated: win.act("trash", win.trashDocument); onActivatedAmbiguously: win.act("trash", win.trashDocument) }
    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; onActivated: win.act("inspect", win.inspect); onActivatedAmbiguously: win.act("inspect", win.inspect) }
    Shortcut { sequences: ["Ctrl+Alt+C", "Meta+Alt+C"]; enabled: win.editable; onActivated: win.act("adjustColor", win.adjustColor); onActivatedAmbiguously: win.act("adjustColor", win.adjustColor) }
    Shortcut { sequences: ["Ctrl+Shift+A", "Meta+Shift+A"]; enabled: win.canMarkup || win.markupShown; onActivated: win.act("markup", win.toggleMarkup); onActivatedAmbiguously: win.act("markup", win.toggleMarkup) }
    Shortcut { sequences: ["Ctrl+K", "Meta+K"]; enabled: win.editable; onActivated: win.act("crop", () => win.view.crop()); onActivatedAmbiguously: win.act("crop", () => win.view.crop()) }
    Shortcut { sequences: ["Ctrl+Shift+K", "Meta+Shift+K"]; enabled: win.editable; onActivated: win.act("removeBackground", () => win.view.removeBackground()); onActivatedAmbiguously: win.act("removeBackground", () => win.view.removeBackground()) }
    Shortcut { sequences: ["Ctrl+,", "Meta+,"]; onActivated: win.act("settings", () => Preferences.show("Preview", "SettingsWindow")); onActivatedAmbiguously: win.act("settings", () => Preferences.show("Preview", "SettingsWindow")) }
    Shortcut { sequences: ["Ctrl+C", "Meta+C"]; enabled: !win.anyFieldFocused; onActivated: win.act("copy", win.copy); onActivatedAmbiguously: win.act("copy", win.copy) }
    Shortcut { sequences: ["Ctrl+A", "Meta+A"]; enabled: !win.anyFieldFocused; onActivated: win.act("selectAll", win.selectAll); onActivatedAmbiguously: win.act("selectAll", win.selectAll) }
    Shortcut { sequences: ["Ctrl+F", "Meta+F"]; onActivated: win.act("find", win.find); onActivatedAmbiguously: win.act("find", win.find) }
    Shortcut { sequences: ["Ctrl+G", "Meta+G"]; onActivated: win.act("findNext", () => win.findNext(1)); onActivatedAmbiguously: win.act("findNext", () => win.findNext(1)) }
    Shortcut { sequences: ["Ctrl+Shift+G", "Meta+Shift+G"]; onActivated: win.act("findPrevious", () => win.findNext(-1)); onActivatedAmbiguously: win.act("findPrevious", () => win.findNext(-1)) }
    Shortcut { sequences: ["Ctrl+Alt+1", "Meta+Alt+1"]; enabled: win.showsDocument; onActivated: win.act("sidebarNone", () => win.sidebarMode = "none"); onActivatedAmbiguously: win.act("sidebarNone", () => win.sidebarMode = "none") }
    Shortcut { sequences: ["Ctrl+Alt+2", "Meta+Alt+2"]; enabled: win.showsDocument; onActivated: win.act("sidebarThumbnails", () => win.sidebarMode = "thumbnails"); onActivatedAmbiguously: win.act("sidebarThumbnails", () => win.sidebarMode = "thumbnails") }
    Shortcut { sequences: ["Ctrl+Alt+3", "Meta+Alt+3"]; enabled: win.hasOutline; onActivated: win.act("sidebarOutline", () => win.sidebarMode = "outline"); onActivatedAmbiguously: win.act("sidebarOutline", () => win.sidebarMode = "outline") }
    Shortcut { sequences: ["Ctrl+Alt+4", "Meta+Alt+4"]; enabled: win.canFind; onActivated: win.act("sidebarHighlights", () => win.sidebarMode = "highlights"); onActivatedAmbiguously: win.act("sidebarHighlights", () => win.sidebarMode = "highlights") }
    Shortcut { sequences: ["Ctrl+Alt+5", "Meta+Alt+5"]; enabled: win.canFind; onActivated: win.act("sidebarBookmarks", () => win.sidebarMode = "bookmarks"); onActivatedAmbiguously: win.act("sidebarBookmarks", () => win.sidebarMode = "bookmarks") }
    Shortcut { sequences: ["Ctrl+D", "Meta+D"]; enabled: win.canFind; onActivated: win.act("bookmark", win.toggleBookmark); onActivatedAmbiguously: win.act("bookmark", win.toggleBookmark) }
    Shortcut { sequences: ["Meta+Ctrl+H"]; enabled: win.pdf && (win.view?.selectedText ?? "") !== ""; onActivated: win.act("highlightText", () => win.view.highlightSelection("yellow")); onActivatedAmbiguously: win.act("highlightText", () => win.view.highlightSelection("yellow")) }
    Shortcut { sequences: ["Ctrl+Alt+6", "Meta+Alt+6"]; enabled: win.showsDocument; onActivated: win.act("contactSheet", win.toggleContactSheet); onActivatedAmbiguously: win.act("contactSheet", win.toggleContactSheet) }
    Shortcut { sequences: ["Ctrl+Shift+F", "Meta+Shift+F"]; enabled: win.showsDocument; onActivated: win.act("slideshow", win.toggleSlideshow); onActivatedAmbiguously: win.act("slideshow", win.toggleSlideshow) }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; enabled: win.canFind; onActivated: win.act("continuous", () => win.view.setMode("continuous")); onActivatedAmbiguously: win.act("continuous", () => win.view.setMode("continuous")) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; enabled: win.canFind; onActivated: win.act("single", () => win.view.setMode("single")); onActivatedAmbiguously: win.act("single", () => win.view.setMode("single")) }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; enabled: win.canFind; onActivated: win.act("two", () => win.view.setMode("two")); onActivatedAmbiguously: win.act("two", () => win.view.setMode("two")) }
    Shortcut { sequences: ["Ctrl+0", "Meta+0"]; enabled: win.showsDocument; onActivated: win.act("actualSize", () => win.view.actualSize()); onActivatedAmbiguously: win.act("actualSize", () => win.view.actualSize()) }
    Shortcut { sequences: ["Ctrl+9", "Meta+9"]; enabled: win.showsDocument; onActivated: win.act("zoomToFit", () => win.view.zoomToFit()); onActivatedAmbiguously: win.act("zoomToFit", () => win.view.zoomToFit()) }
    Shortcut { sequences: ["Ctrl++", "Ctrl+=", "Meta++", "Meta+="]; enabled: win.showsDocument; onActivated: win.act("zoomIn", () => win.view.zoomIn()); onActivatedAmbiguously: win.act("zoomIn", () => win.view.zoomIn()) }
    Shortcut { sequences: ["Ctrl+-", "Meta+-"]; enabled: win.showsDocument; onActivated: win.act("zoomOut", () => win.view.zoomOut()); onActivatedAmbiguously: win.act("zoomOut", () => win.view.zoomOut()) }
    Shortcut { sequences: ["Ctrl+L", "Meta+L"]; enabled: win.showsDocument; onActivated: win.act("rotateLeft", () => win.view.rotate(-1)); onActivatedAmbiguously: win.act("rotateLeft", () => win.view.rotate(-1)) }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; enabled: win.showsDocument; onActivated: win.act("rotateRight", () => win.view.rotate(1)); onActivatedAmbiguously: win.act("rotateRight", () => win.view.rotate(1)) }
    Shortcut { sequences: ["Alt+Up"]; enabled: win.showsDocument; onActivated: win.act("previous", () => win.view.goToPage(win.view.currentPage - 1)); onActivatedAmbiguously: win.act("previous", () => win.view.goToPage(win.view.currentPage - 1)) }
    Shortcut { sequences: ["Alt+Down"]; enabled: win.showsDocument; onActivated: win.act("next", () => win.view.goToPage(win.view.currentPage + 1)); onActivatedAmbiguously: win.act("next", () => win.view.goToPage(win.view.currentPage + 1)) }
    Shortcut { sequences: ["Ctrl+Alt+Up", "Meta+Alt+Up"]; enabled: win.showsDocument && (win.view?.currentPage ?? 0) > 0; onActivated: win.act("firstPage", () => win.view.goToPage(0)); onActivatedAmbiguously: win.act("firstPage", () => win.view.goToPage(0)) }
    Shortcut { sequences: ["Ctrl+Alt+Down", "Meta+Alt+Down"]; enabled: win.showsDocument && (win.view?.currentPage ?? 0) < (win.view?.pageCount ?? 0) - 1; onActivated: win.act("lastPage", () => win.view.goToPage(win.view.pageCount - 1)); onActivatedAmbiguously: win.act("lastPage", () => win.view.goToPage(win.view.pageCount - 1)) }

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
            focus: true
            Keys.onPressed: (event) => win.keyPressed(event)
        }
        TapHandler { acceptedButtons: Qt.BackButton; onTapped: if (win.view?.canGoBack) win.view.back() }
        TapHandler { acceptedButtons: Qt.ForwardButton; onTapped: if (win.view?.canGoForward) win.view.forward() }

        Platform.Menu {
            id: thumbContextMenu
            onAboutToShow: win.menusOpen += 1
            onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
            Platform.MenuItem { text: qsTr("Rotate Left"); enabled: win.showsDocument; onTriggered: if (win.view) win.view.rotate(-1) }
            Platform.MenuItem { text: qsTr("Rotate Right"); enabled: win.showsDocument; onTriggered: if (win.view) win.view.rotate(1) }
            Platform.MenuItem { visible: win.editable; text: qsTr("Flip Horizontal"); onTriggered: if (win.view) win.view.flip(true) }
            Platform.MenuItem { visible: win.editable; text: qsTr("Flip Vertical"); onTriggered: if (win.view) win.view.flip(false) }
            Platform.MenuItem {
                visible: win.canFind
                text: win.currentPageBookmarked ? qsTr("Remove Bookmark") : qsTr("Add Bookmark")
                onTriggered: win.toggleBookmark()
            }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Export…"); enabled: win.showsDocument; onTriggered: win.exportAs(false) }
            Platform.MenuItem { text: qsTr("Export as PDF…"); enabled: win.showsDocument; onTriggered: win.exportAs(true) }
            Platform.MenuItem { visible: win.editable; text: qsTr("Copy Subject"); onTriggered: if (win.view) win.view.copySubject() }
            Platform.MenuItem { visible: win.editable; text: qsTr("Copy Live Text"); onTriggered: if (win.view) win.view.copyLiveText() }
            Platform.MenuItem { visible: win.editable; text: qsTr("Remove Background"); onTriggered: if (win.view) win.view.removeBackground() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Show in Files"); enabled: win.showsDocument; onTriggered: win.revealDocument() }
            Platform.MenuItem { visible: !win.pdf; text: qsTr("Set Desktop Picture"); enabled: win.showsDocument; onTriggered: win.setDesktopPicture() }
            Platform.MenuItem { text: win.inspecting ? qsTr("Hide Inspector") : qsTr("Show Inspector"); enabled: win.showsDocument; onTriggered: win.inspect() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Duplicate"); enabled: win.showsDocument; onTriggered: win.duplicateDocument() }
            Platform.MenuItem { text: qsTr("Move to Trash"); enabled: win.showsDocument && !win.edited; onTriggered: win.trashDocument() }
        }

        // Under the toolbar: the document on its ground and the sidebar,
        // cut to the window's bottom corners.
        Item {
            id: body
            y: Look.toolbar
            width: parent.width
            height: parent.height - Look.toolbar
            layer.enabled: !win.maximized && !App.offscreen
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: bodyShape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Rectangle { anchors.fill: parent; color: Prefs.ground !== "" ? Prefs.ground : Look.ground }

            Loader {
                id: viewLoader
                visible: !win.contactSheet
                anchors.left: parent.left
                anchors.leftMargin: win.side
                anchors.right: parent.right
                anchors.rightMargin: win.inspectorWidth
                y: win.markupUp ? Look.markupBar : 0
                height: parent.height - y
                sourceComponent: win.pdf ? pdfView : imageView
            }
            ContactSheetView {
                id: contactSheetView
                visible: win.contactSheet
                anchors.left: parent.left
                anchors.leftMargin: win.side
                anchors.right: parent.right
                anchors.rightMargin: win.inspectorWidth
                y: 0
                height: parent.height
                window: win
            }
            // The Markup toolbar, flush beneath the toolbar and beside the sidebar.
            MarkupBar {
                visible: win.markupUp
                anchors.left: parent.left
                anchors.leftMargin: win.side
                anchors.right: parent.right
                anchors.rightMargin: win.inspectorWidth
                y: 0
                window: win
            }
            // macOS 26 270 pt right-hand Inspector pane.
            Loader {
                id: inspector
                active: win.inspecting
                anchors.right: parent.right
                y: 0
                width: 270
                height: parent.height
                sourceComponent: InspectorWindow { window: win }
            }

            // macOS Preview Tools ▸ Show Magnifier (`) circular glass loupe (0 px when off).
            Item {
                id: magnifierOverlay
                visible: win.magnifierOn && win.showsDocument && !win.contactSheet && !win.slideshowActive
                x: viewLoader.x
                y: viewLoader.y
                width: viewLoader.width
                height: viewLoader.height
                z: 45

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.BlankCursor
                    onPositionChanged: (mouse) => {
                        win.magnifierX = Math.max(0, Math.min(parent.width, mouse.x));
                        win.magnifierY = Math.max(0, Math.min(parent.height, mouse.y));
                    }
                    onWheel: (wheel) => {
                        win.stepMagnifierZoom(wheel.angleDelta.y > 0 ? 0.5 : -0.5);
                        wheel.accepted = true;
                    }
                    onClicked: {
                        win.magnifierOn = false;
                        win.takeKeys();
                    }
                }

                Item {
                    id: loupeMask
                    visible: false
                    width: 164
                    height: 164
                    layer.enabled: true
                    Rectangle { anchors.fill: parent; radius: 82; color: "black" }
                }

                Item {
                    id: loupeLens
                    readonly property int diameter: 164
                    readonly property real sampleSpan: diameter / win.magnifierZoom
                    width: diameter
                    height: diameter
                    x: Math.round(win.magnifierX - width / 2)
                    y: Math.round(win.magnifierY - height / 2)

                    MultiEffect {
                        source: loupeDisc
                        anchors.fill: loupeDisc
                        shadowEnabled: true
                        shadowColor: Qt.rgba(0, 0, 0, Look.dark ? 0.65 : 0.35)
                        shadowBlur: 0.75
                        shadowVerticalOffset: 8
                        shadowHorizontalOffset: 0
                    }

                    Item {
                        id: loupeDisc
                        anchors.fill: parent
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: loupeMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1.0
                        }
                        Rectangle { anchors.fill: parent; color: Look.ground }
                        ShaderEffectSource {
                            anchors.fill: parent
                            sourceItem: viewLoader
                            live: magnifierOverlay.visible
                            hideSource: false
                            smooth: true
                            sourceRect: Qt.rect(
                                win.magnifierX - loupeLens.sampleSpan / 2,
                                win.magnifierY - loupeLens.sampleSpan / 2,
                                loupeLens.sampleSpan,
                                loupeLens.sampleSpan
                            )
                        }
                        // Crisp center crosshair reticle
                        Rectangle { anchors.centerIn: parent; width: 12; height: 1; color: Qt.rgba(0.15, 0.55, 1.0, 0.75) }
                        Rectangle { anchors.centerIn: parent; width: 1; height: 12; color: Qt.rgba(0.15, 0.55, 1.0, 0.75) }
                    }

                    // Specular glass bezel ring
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: "transparent"
                        border.width: 2
                        border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.55) : Qt.rgba(0, 0, 0, 0.28)
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: width / 2
                        color: "transparent"
                        border.width: 0.75
                        border.color: Qt.rgba(1, 1, 1, 0.40)
                    }

                    // Magnification readout capsule below loupe rim
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height + 6
                        width: zoomLbl.implicitWidth + 14
                        height: 20
                        radius: 10
                        color: Look.dark ? Qt.rgba(0.14, 0.14, 0.15, 0.88) : Qt.rgba(0.12, 0.12, 0.13, 0.78)
                        border.width: 0.5
                        border.color: Qt.rgba(1, 1, 1, 0.25)
                        Text {
                            id: zoomLbl
                            anchors.centerIn: parent
                            text: win.magnifierZoom.toFixed(1) + "×"
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            font.features: ({ "tnum": 1 })
                            color: "#ffffff"
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }
            Component { id: pdfView; PdfView { window: win; doc: document; visible: win.showsDocument } }
            Component { id: imageView; ImageView { window: win } }

            // A file that couldn't be read says so, in a Mac's words.
            Column {
                visible: win.unreadable
                anchors.centerIn: viewLoader
                width: Math.min(viewLoader.width - 48, 420)
                spacing: 6
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: qsTr("The file “%1” could not be opened.").arg(win.name)
                    style: Theme.text.headline
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: qsTr("It may be damaged or use a file format that Preview doesn’t recognize.")
                    style: Theme.text.footnote
                    color: Theme.color.label.secondary
                }
            }

            // A PDF with a password asks for it here, where its pages go.
            Column {
                id: lockPrompt
                visible: win.pdf && document.locked
                anchors.centerIn: viewLoader
                width: 300
                spacing: 10
                property bool wrong: false
                onVisibleChanged: {
                    if (!visible) {
                        password.text = "";
                        wrong = false;
                    }
                }

                Glyph {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: "lock"
                    size: 56
                    color: Theme.color.label.secondary
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("This PDF is password protected.")
                    style: Theme.text.headline
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: lockPrompt.wrong ? qsTr("That password didn’t open it. Try again.") : qsTr("Enter the password to open it.")
                    style: Theme.text.footnote
                    color: Theme.color.label.secondary
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 220
                    height: 28
                    radius: 6
                    color: Theme.dark ? "#181818" : "#ffffff"
                    border.width: 1
                    border.color: password.activeFocus ? "transparent" : (Theme.dark ? "#313030" : "#eeeeee")
                    Rectangle {
                        visible: password.activeFocus
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: parent.radius + 3
                        color: "transparent"
                        border.width: 3
                        border.color: Theme.accentName === "blue" ? (Theme.dark ? "#2c6f9e" : "#97b7fb") : Qt.alpha(Theme.accent.bg, Theme.dark ? 0.55 : 0.42)
                    }
                    TextInput {
                        id: password
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        Accessible.role: Accessible.EditableText
                        Accessible.name: qsTr("PDF Password")
                        Accessible.passwordEdit: true
                        font.family: Theme.uiFont
                        font.pixelSize: Theme.text.body.size
                        color: Theme.color.label.primary
                        selectionColor: Theme.textHighlight
                        selectedTextColor: Theme.color.label.primary
                        selectByMouse: true
                        clip: true
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => {
                                password.forceActiveFocus();
                                pdfPwdMenu.open();
                                mouse.accepted = true;
                            }
                        }
                        Platform.Menu {
                            id: pdfPwdMenu
                            onAboutToShow: win.menusOpen += 1
                            onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                            Platform.MenuItem { text: qsTr("Paste"); enabled: password.canPaste; onTriggered: password.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Select All"); enabled: password.length > 0; onTriggered: password.selectAll() }
                            Platform.MenuItem { text: qsTr("Clear"); enabled: password.length > 0; onTriggered: password.text = "" }
                        }
                        onAccepted: {
                            if (document.unlock(text)) {
                                text = "";
                                win.arrange();
                                win.takeKeys();
                            } else {
                                lockPrompt.wrong = true;
                                selectAll();
                            }
                        }
                    }
                }
            }

            Rectangle {
                visible: win.sidebarShown
                anchors.left: parent.left
                width: Look.sidebarWidth
                height: parent.height
                color: Look.sidebarFill
            }
            Sidebar {
                visible: win.sidebarShown
                anchors.left: parent.left
                width: Look.sidebarWidth
                height: parent.height
                window: win
            }
            Rectangle {
                visible: win.sidebarShown
                anchors.left: parent.left
                anchors.leftMargin: Look.sidebarWidth - 0.5
                width: 0.5
                height: parent.height
                color: Look.sidebarRule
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
                bottomLeftRadius: Look.windowRadius
                bottomRightRadius: Look.windowRadius
                color: "black"
            }
        }

        // The toolbar's band, the sidebar's color where it runs up beside
        // it, and the hairline under the band.
        Rectangle {
            width: parent.width
            height: Look.toolbar
            topLeftRadius: win.corner
            topRightRadius: win.corner
            color: Look.toolbarFill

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
        Rectangle {
            visible: win.sidebarShown
            anchors.left: parent.left
            width: Look.sidebarWidth
            height: Look.toolbar
            topLeftRadius: frame.LayoutMirroring.enabled ? 0 : win.corner
            topRightRadius: frame.LayoutMirroring.enabled ? win.corner : 0
            color: Look.sidebarFill
        }
        Rectangle {
            visible: !win.markupUp
            anchors.left: parent.left
            anchors.leftMargin: win.side
            anchors.right: parent.right
            y: Look.toolbar
            height: 0.5
            color: Look.hairline
        }
        Rectangle {
            visible: win.sidebarShown
            anchors.left: parent.left
            anchors.leftMargin: Look.sidebarWidth - 0.5
            width: 0.5
            height: Look.toolbar
            color: Look.sidebarRule
        }

        Toolbar {
            id: toolbar
            width: parent.width
            window: win
        }

        // PDF search results banner (⌘F) directly below the toolbar.
        SearchBanner {
            id: searchBanner
            objectName: "searchBanner"
            visible: win.showingSearch
            anchors.left: parent.left
            anchors.leftMargin: win.side
            anchors.right: parent.right
            y: Look.toolbar
            z: 10
            sortMode: win.searchSortMode
            onSortModeChanged: if (win.searchSortMode !== sortMode) win.searchSortMode = sortMode
            matchSummary: document.searching
                ? qsTr("Searching…")
                : (document.matchCount === 0
                    ? qsTr("No matches")
                    : (document.matchCount === 1 ? qsTr("1 match") : qsTr("%1 matches").arg(document.matchCount)))
            onPrevMatch: win.findNext(-1)
            onNextMatch: win.findNext(1)
            onDoneClicked: {
                toolbar.search.text = "";
                win.takeKeys();
            }
        }

        // What asks over the window: before changes are lost, and for a
        // picture's new size.
        Alert {
            id: alert
            anchors.fill: parent
            window: win
        }
        SizeCard {
            id: sizeCard
            anchors.fill: parent
            window: win
        }
        AdjustColorCard {
            id: adjustColorCard
            objectName: "adjustColorCard"
            anchors.fill: parent
            window: win
        }
        ProfileCard {
            id: profileCard
            anchors.fill: parent
            window: win
            onAssigned: (profileName) => {
                if (win.view && win.view.assignProfile)
                    win.view.assignProfile(profileName);
            }
        }
        GoCard {
            id: goCard
            anchors.fill: parent
            window: win
        }
        ScaleSheet {
            id: scaleSheet
            anchors.fill: parent
            window: win
        }
        PrintPasswordWarningSheet {
            id: printPasswordWarningSheet
            anchors.fill: parent
            window: win
        }
        MultiErrorSheet {
            id: multiErrorSheet
            anchors.fill: parent
            window: win
        }
        SidebarAnnotationsSheet {
            id: sidebarAnnotationsSheet
            anchors.fill: parent
            window: win
        }
        ActivityMonitorSheet {
            id: activityMonitorSheet
            anchors.fill: parent
            window: win
        }
        SearchPanelSheet {
            id: searchPanelSheet
            anchors.fill: parent
            window: win
        }

        // Document Titlebar Rename/Tags/Move popover (click document title).
        Item {
            visible: win.titlePopoverOpen
            anchors.fill: parent
            z: 80
            MouseArea {
                anchors.fill: parent
                onPressed: {
                    win.titlePopoverOpen = false;
                    win.takeKeys();
                }
            }
            TitlebarRenamePopover {
                id: titlePopover
                x: Math.max(12, Math.min(parent.width - width - 12, toolbar.titleLeft - 14))
                y: Look.toolbar + 2
                canMove: win.showsDocument && !win.edited
                onCommitted: win.commitTitlePopover()
                onCancelled: {
                    win.titlePopoverOpen = false;
                    win.takeKeys();
                }
                onLocationClicked: {
                    win.titlePopoverOpen = false;
                    win.moveDocument();
                }
                onLockToggled: (isLocked) => {
                    const at = win.pdf ? 0 : win.index;
                    const cur = win.files[at] ?? "";
                    if (!cur) return;
                    const local = win.safeDecode(String(cur).replace(/^file:\/\//, ""));
                    if (Places.setLocked(local, isLocked)) {
                        titlePopover.locked = Places.isLocked(local);
                    } else {
                        titlePopover.locked = Places.isLocked(local);
                        win.titlePopoverOpen = false;
                        alert.ask(qsTr("Could not change lock state."),
                                  qsTr("Check permissions for “%1”.").arg(win.name),
                                  [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], () => {});
                    }
                }
            }
        }

        // Full-screen Slideshow overlay (View ▸ Slideshow, ⇧⌘F).
        Item {
            id: slideshowOverlay
            anchors.fill: parent
            visible: win.slideshowActive
            z: 90

            Rectangle {
                anchors.fill: parent
                color: "#000000"
            }

            readonly property int quarter: win.pdf ? 0 : (win.view?.turns[win.index] ?? 0)
            readonly property size pdfNatural: win.pdf
                ? (document.pageSizes[win.slideshowCurrent] ?? Qt.size(612, 792))
                : Qt.size(1, 1)
            readonly property real pdfScale: win.pdf && pdfNatural.width > 0 && pdfNatural.height > 0
                ? (win.slideshowFit
                    ? Math.min((width - 48) / pdfNatural.width, (height - 48) / pdfNatural.height)
                    : 1)
                : 1

            // PDF slide canvas
            Rectangle {
                visible: win.slideshowActive && win.pdf
                anchors.centerIn: parent
                width: Math.max(1, Math.round(slideshowOverlay.pdfNatural.width * slideshowOverlay.pdfScale))
                height: Math.max(1, Math.round(slideshowOverlay.pdfNatural.height * slideshowOverlay.pdfScale))
                color: "#ffffff"
                clip: true

                PageImage {
                    anchors.fill: parent
                    base: win.slideshowActive && win.pdf ? ("image://page/" + document.id + "/" + win.slideshowCurrent) : ""
                    pixelWidth: Math.round(parent.width * Screen.devicePixelRatio)
                    pixelHeight: Math.round(parent.height * Screen.devicePixelRatio)
                }
            }

            // Picture slide canvas
            Item {
                visible: win.slideshowActive && !win.pdf
                anchors.centerIn: parent
                width: slideshowOverlay.quarter % 2 !== 0 ? parent.height : parent.width
                height: slideshowOverlay.quarter % 2 !== 0 ? parent.width : parent.height
                rotation: slideshowOverlay.quarter * 90

                Image {
                    anchors.fill: parent
                    anchors.margins: win.slideshowFit ? 24 : 0
                    source: win.slideshowActive && !win.pdf && App.revision >= 0 ? App.shownAs(win.files[win.index] ?? "") : ""
                    sourceSize: Qt.size(3840, 2160)
                    fillMode: win.slideshowFit ? Image.PreserveAspectFit : Image.Pad
                    smooth: true
                    mipmap: true
                    asynchronous: true
                    autoTransform: true
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: win.revealSlideshowHud()
                onClicked: {
                    win.revealSlideshowHud();
                    win.takeKeys();
                }
                onDoubleClicked: win.slideshowTogglePlay()
            }

            // Floating translucent dark macOS Preview Slideshow HUD pill.
            Rectangle {
                id: slideshowHud
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 34
                width: hudRow.implicitWidth + 28
                height: 46
                radius: 23
                color: Qt.rgba(0.13, 0.13, 0.14, 0.84)
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.16)
                opacity: win.slideshowHudVisible ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 200 } }

                component HudBtn: Item {
                    id: btn
                    property string glyphName: ""
                    property string tip: ""
                    property bool toggled: false
                    property bool canUse: true
                    signal activated()
                    width: 34
                    height: 34
                    Rectangle {
                        anchors.fill: parent
                        radius: 17
                        color: btn.toggled ? Qt.rgba(1, 1, 1, 0.22)
                            : (btnMouse.pressed ? Qt.rgba(1, 1, 1, 0.24)
                            : (btnMouse.containsMouse && btn.canUse ? Qt.rgba(1, 1, 1, 0.13) : "transparent"))
                    }
                    Glyph {
                        anchors.centerIn: parent
                        name: btn.glyphName
                        size: 18
                        color: btn.canUse ? "#f5f5f7" : Qt.rgba(1, 1, 1, 0.35)
                    }
                    MouseArea {
                        id: btnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: btn.canUse
                        cursorShape: Qt.PointingHandCursor
                        onEntered: win.revealSlideshowHud()
                        onClicked: {
                            win.revealSlideshowHud();
                            btn.activated();
                            win.takeKeys();
                        }
                    }
                }

                Row {
                    id: hudRow
                    anchors.centerIn: parent
                    spacing: 6

                    HudBtn {
                        glyphName: "chevronLeft"
                        canUse: win.slideshowCount > 1
                        onActivated: win.slideshowStep(-1)
                    }
                    HudBtn {
                        glyphName: win.slideshowPlaying ? "pause" : "play"
                        canUse: win.slideshowCount > 1
                        onActivated: win.slideshowTogglePlay()
                    }
                    HudBtn {
                        glyphName: "chevronRight"
                        canUse: win.slideshowCount > 1
                        onActivated: win.slideshowStep(1)
                    }
                    Rectangle { width: 1; height: 20; anchors.verticalCenter: parent.verticalCenter; color: Qt.rgba(1, 1, 1, 0.18) }
                    HudBtn {
                        glyphName: "indexSheet"
                        onActivated: win.slideshowOpenIndexSheet()
                    }
                    HudBtn {
                        glyphName: "zoomActual"
                        toggled: !win.slideshowFit
                        onActivated: win.slideshowFit = !win.slideshowFit
                    }
                    Rectangle { width: 1; height: 20; anchors.verticalCenter: parent.verticalCenter; color: Qt.rgba(1, 1, 1, 0.18) }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: 4
                        rightPadding: 6
                        text: (win.slideshowCurrent + 1) + " / " + Math.max(1, win.slideshowCount) + "  ·  " + (win.pdf ? qsTr("Page %1").arg(win.slideshowCurrent + 1) : win.name)
                        style: Theme.text.footnote
                        color: Qt.rgba(1, 1, 1, 0.88)
                        elide: Text.ElideMiddle
                        maximumLineCount: 1
                        width: Math.min(implicitWidth, 240)
                    }
                    Rectangle { width: 1; height: 20; anchors.verticalCenter: parent.verticalCenter; color: Qt.rgba(1, 1, 1, 0.18) }
                    HudBtn {
                        glyphName: "cross"
                        onActivated: win.stopSlideshow()
                    }
                }
            }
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
                drag.accepted = urls.length === 0 || urls.some(u => String(u).startsWith("file://"));
            }
            onDropped: function(drop) {
                const fmts = drop.formats || [];
                const hasUri = drop.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                if (!hasUri) return;
                const localUrls = [];
                const urls = dropFileUrls(drop);
                for (let i = 0; i < urls.length; ++i) {
                    const u = urls[i];
                    if (u.startsWith("file://"))
                        localUrls.push(u);
                }
                if (localUrls.length > 0 && win.app) {
                    win.app.open(localUrls);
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
