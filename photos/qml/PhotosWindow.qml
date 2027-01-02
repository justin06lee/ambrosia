import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Photos
import "photos.mjs" as Logic
import "undo.mjs" as Undo

// Photos' window, in the frame Calendar's and Reminders' were measured to
// (Look.qml): a bar 52 tall over everything, the sidebar down the left,
// and beside it the pictures of the row chosen there: a grid, a hair
// apart, running to the window's top under the bar; for the library also
// by months and by years, on cards; and one picture large, when it is
// opened. Frameless: it draws its own corners and lights (KWin draws the
// shadow; App.decorate asks for it) and is moved by its bar and resized by
// its edges. The pictures are the files under the pictures folder, found
// and kept track of by the Library (src/library.h); what the window says
// and where it puts things is photos.mjs's.
Window {
    id: win

    // What is shown: a sidebar row's pictures ("library", "favorites",
    // "recents", "screenshots", "videos", "hidden", "album:ID",
    // "folder:PATH"); the
    // library by "years", "months" or "all"; how large a grid's pictures
    // are (a step of the slider).
    property string source: "library"
    property string view: "all"
    property int zoom: 2
    property string query: ""
    readonly property bool searching: query.trim() !== ""
    property bool sidebarShown: true
    // The chosen pictures, by path (changed in place: bindings read
    // pickRevision); the row the keys move from, and the one a Shift
    // click reaches from.
    property var picked: ({})
    property int pickedCount: 0
    property int pickRevision: 0
    property int cursor: -1
    property int anchor: -1
    property bool closingConfirmed: false
    onClosing: (close) => {
        const busy = Boolean(Library.hasActiveJobs || Library.preparingEdits);
        if (!busy || win.closingConfirmed) {
            close.accepted = true;
            return;
        }
        close.accepted = false;
        const what = Library.exportingSlideshow
            ? qsTr("Photos is exporting a slideshow.")
            : (Library.prepareLabel === "export"
                ? qsTr("Photos is exporting photos.")
                : qsTr("Photos is preparing photos for an action."));
        alert.ask(
            what,
            qsTr("If you quit now, the active job and any queued jobs will be canceled."),
            [
                { text: qsTr("Keep Running"), role: "keep", primary: true, cancel: true },
                { text: qsTr("Cancel & Quit"), role: "quit" }
            ],
            role => {
                if (role !== "quit")
                    return;
                if (typeof Library.cancelAllJobsAndWait === "function")
                    Library.cancelAllJobsAndWait();
                else
                    Library.cancelPrepareEdits();
                alert.clearQueue();
                win.closingConfirmed = true;
                win.close();
            },
            "quit",
            () => {
                if (Boolean(Library.hasActiveJobs || Library.preparingEdits))
                    return true;
                // Jobs finished before this queued quit prompt reached the front: close as requested.
                alert.clearQueue();
                win.closingConfirmed = true;
                Qt.callLater(() => win.close());
                return false;
            }
        );
    }
    // The row open large (-1: none), and its path (the rows may change
    // under it).
    property int showing: -1
    property string showingPath: ""
    readonly property bool viewing: showing >= 0
    // The album whose name is being changed in the sidebar.
    property string renaming: ""
    // The library by years or by months: cards, not a grid.
    readonly property bool cards: source === "library" && !searching && !viewing && (view === "years" || view === "months")
    readonly property bool duplicatesMode: source === "duplicates" && !searching && !viewing
    property bool hiddenUnlocked: false
    property bool hiddenAuthPending: false
    readonly property bool hiddenLocked: source === "hidden" && Prefs.requirePassword && !hiddenUnlocked
    onHiddenLockedChanged: {
        if (hiddenLocked) {
            showing = -1;
            picked = ({});
            ++pickRevision;
        }
    }
    onSourceChanged: {
        if (source !== "hidden") {
            hiddenUnlocked = false;
            hiddenAuthPending = false;
        }
    }
    Connections {
        target: App
        function onHiddenAuthResult(ok) {
            win.hiddenAuthPending = false;
            if (ok)
                win.hiddenUnlocked = true;
        }
    }

    readonly property string sourceName: {
        Library.revision;
        switch (source) {
        case "library": return qsTr("Library");
        case "favorites": return qsTr("Favorites");
        case "recents": return qsTr("Recently Saved");
        case "screenshots": return qsTr("Screenshots");
        case "videos": return qsTr("Videos");
        case "hidden": return qsTr("Hidden");
        case "duplicates": return qsTr("Duplicates");
        }
        if (source.startsWith("album:"))
            return Library.albumName(source.slice(6));
        if (source.startsWith("smart:"))
            return Library.smartAlbumName(source.slice(6));
        if (source.startsWith("albumFolder:"))
            return Library.albumFolderName(source.slice(12));
        return source.slice(source.lastIndexOf("/") + 1);
    }
    function formatCounts(count, videos) {
        const safeVideos = Math.max(0, Number(videos) || 0);
        const photos = Math.max(0, (Number(count) || 0) - safeVideos);
        const films = safeVideos === 1 ? qsTr("1 Video") : qsTr("%1 Videos").arg(Logic.grouped(safeVideos));
        if (safeVideos > 0 && photos <= 0)
            return films;
        const pics = photos === 1 ? qsTr("1 Photo") : qsTr("%1 Photos").arg(Logic.grouped(photos));
        return safeVideos > 0 ? qsTr("%1, %2").arg(pics).arg(films) : pics;
    }

    // Over the pictures' top: the days in view (the library's), a row's
    // name, or how many a search found.
    readonly property string heading: {
        shelf.revision;
        Library.revision;
        if (viewing || cards || shelf.count === 0)
            return "";
        if (searching)
            return formatCounts(shelf.count, shelf.videos);
        if (source === "library")
            return Logic.localeRangeTitle(shelf.stampAt(grid.firstRow), shelf.stampAt(grid.lastRow));
        return sourceName;
    }
    // What a deed is done to: the picture open large, else the chosen.
    readonly property int targetCount: viewing ? 1 : pickedCount
    readonly property bool targetFavorite: {
        Library.revision;
        pickRevision;
        const all = targets();
        return all.length > 0 && all.every(path => Library.isFavorite(path));
    }

    // What a deed's menu row and question call what it is done to:
    // "Photo", "Video", or "Item" where there are both (`named` writes it
    // into a row's or a question's words in place of Photo or photo).
    readonly property string targetNoun: {
        Library.revision;
        pickRevision;
        const all = targets();
        const films = shelf.videosAmong(all);
        return films === 0 ? "Photo" : films === all.length ? "Video" : "Item";
    }
    function named(words) {
        return words.replace("Photo", targetNoun).replace("photo", targetNoun.toLowerCase());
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
    // How far the sidebar is out (it slides), and where the rest starts.
    property real sidebarOut: sidebarShown ? 1 : 0
    Behavior on sidebarOut { enabled: win.ready && !Theme.reduceMotion; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
    readonly property real paneX: Math.round(Look.sidebarWidth * sidebarOut)
    onActiveChanged: {
        if (active) {
            menusOpen = 0;
            // (What changed while it was away shows.)
            Library.rescan();
        }
    }

    Shelf {
        id: shelf
        // A search looks through the whole library.
        source: win.searching ? "library" : win.source
        query: win.query.trim()
        // The rows were made again: what is chosen and what is open are
        // found among them, or let go.
        onRefilled: win.settle()
    }

    // ---- choosing ----

    function clearPicked() {
        picked = ({});
        pickedCount = 0;
        cursor = -1;
        anchor = -1;
        ++pickRevision;
    }
    function pickOnly(row) {
        const path = shelf.pathAt(row);
        if (path === "")
            return clearPicked();
        const next = {};
        next[path] = true;
        picked = next;
        pickedCount = 1;
        cursor = row;
        anchor = row;
        ++pickRevision;
    }
    function toggle(row) {
        const path = shelf.pathAt(row);
        if (path === "")
            return;
        if (picked[path]) {
            delete picked[path];
            --pickedCount;
        } else {
            picked[path] = true;
            ++pickedCount;
        }
        cursor = row;
        anchor = row;
        ++pickRevision;
    }
    // With Shift: all from where the choosing started to here.
    function pickTo(row) {
        const next = {};
        let count = 0;
        for (const path of shelf.paths(anchor >= 0 ? anchor : row, row)) {
            next[path] = true;
            ++count;
        }
        picked = next;
        pickedCount = count;
        if (anchor < 0)
            anchor = row;
        cursor = row;
        ++pickRevision;
    }
    function pickAll() {
        if (viewing || cards || hiddenLocked)
            return;
        const next = {};
        const all = shelf.paths(0, shelf.count - 1);
        for (const path of all)
            next[path] = true;
        picked = next;
        pickedCount = all.length;
        ++pickRevision;
    }
    function click(row, modifiers) {
        takeKeys();
        if (row < 0)
            return clearPicked();
        if (modifiers & (Qt.ControlModifier | Qt.MetaModifier))
            toggle(row);
        else if (modifiers & Qt.ShiftModifier)
            pickTo(row);
        else
            pickOnly(row);
    }
    function isPicked(path) {
        return picked[path] === true;
    }
    // A rectangle dragged over the pictures: what it has chosen so far.
    function pickSet(next, count) {
        picked = next;
        pickedCount = count;
        ++pickRevision;
    }
    // The chosen, in the order they lie in.
    function pickedPaths() {
        return Object.keys(picked).map(path => ({ path: path, row: shelf.rowOf(path) })).filter(each => each.row >= 0)
            .sort((a, b) => a.row - b.row).map(each => each.path);
    }
    function targets() {
        if (hiddenLocked)
            return [];
        return viewing ? [shelf.pathAt(showing)].filter(path => path !== "") : pickedPaths();
    }
    function settle() {
        const kept = {};
        let count = 0, first = -1;
        for (const path of Object.keys(picked)) {
            const row = shelf.rowOf(path);
            if (row < 0)
                continue;
            kept[path] = true;
            ++count;
            if (first < 0 || row < first)
                first = row;
        }
        picked = kept;
        pickedCount = count;
        cursor = count > 0 ? first : -1;
        anchor = cursor;
        ++pickRevision;
        if (viewing) {
            // The picture open large: itself where it still is, else the
            // one that took its place, else the grid. If the edited photo
            // was deleted externally, exit Edit mode before switching.
            const row = shelf.rowOf(showingPath);
            if (row >= 0) {
                showing = row;
            } else {
                if (viewer && viewer.editing)
                    viewer.editing = false;
                if (shelf.count === 0)
                    showing = -1;
                else
                    showing = Math.min(showing, shelf.count - 1);
            }
            showingPath = shelf.pathAt(showing);
        }
    }
    onShowingChanged: showingPath = showing >= 0 ? shelf.pathAt(showing) : ""
    // A search shows what it finds in the grid.
    onQueryChanged: {
        if (searching && viewing)
            showing = -1;
    }

    // ---- moving about ----

    function go(next) {
        showing = -1;
        clearPicked();
        if (searching)
            toolbar.closeSearch();
        source = next;
        takeKeys();
    }
    function show(next) {
        showing = -1;
        if (searching)
            toolbar.closeSearch();
        if (source !== "library") {
            clearPicked();
            source = "library";
        }
        // (A card is not chosen: nothing stays chosen behind the cards.)
        if (next !== "all")
            clearPicked();
        view = next;
        takeKeys();
    }
    // From a year's card to its months, from a month's to its days.
    function openGroup(group) {
        if (view === "years") {
            view = "months";
            Qt.callLater(cardsView.goTo, String(group.year));
        } else {
            view = "all";
            Qt.callLater(grid.toTop, group.row);
        }
    }
    function move(key, extend) {
        if (viewing) {
            if (key === "left")
                stepViewer(-1);
            else if (key === "right")
                stepViewer(1);
            return;
        }
        if (cards)
            return;
        const next = Logic.step(cursor, key, grid.columns, shelf.count);
        if (next < 0)
            return;
        extend ? pickTo(next) : pickOnly(next);
        grid.reveal(next);
    }
    function open(row) {
        if (hiddenLocked || row < 0 || row >= shelf.count)
            return;
        pickOnly(row);
        showing = row;
        takeKeys();
    }
    function closeViewer() {
        if (!viewing)
            return;
        const row = showing;
        showing = -1;
        pickOnly(row);
        Qt.callLater(grid.reveal, row);
        takeKeys();
    }
    // Space: a film open large plays or stops; else the chosen picture
    // opens large, or the open one closes.
    function spacePressed() {
        if (viewing && viewer.film)
            viewer.togglePlay();
        else
            toggleViewer();
    }
    readonly property bool filmOpen: viewing && viewer.film
    readonly property bool filmPlaying: viewer.playing
    property bool pipActive: false
    property string pipPath: ""
    function openPip(url, path, pos, shouldPlay, muted, vol, rate) {
        pipLoader.active = true;
        pipLoader.item.muted = muted;
        pipLoader.item.volume = vol;
        pipLoader.item.playbackRate = rate;
        pipActive = true;
        pipPath = path;
        pipLoader.item.openVideo(url, path, pos, shouldPlay);
    }
    function exitPip() {
        if (pipLoader.item && pipActive)
            pipLoader.item.restoreBack();
    }
    function togglePip() {
        if (pipActive && (!filmOpen || pipPath === (viewer.photo.path ?? ""))) {
            exitPip();
        } else if (filmOpen) {
            viewer.enterPip();
        }
    }
    function togglePlay() {
        if (filmOpen)
            viewer.togglePlay();
    }
    function toggleViewer() {
        if (viewing)
            closeViewer();
        else if (!cards && cursor >= 0)
            open(cursor);
    }
    function stepViewer(by) {
        const next = showing + by;
        if (next >= 0 && next < shelf.count)
            showing = next;
    }
    function zoomIn() {
        if (viewing)
            viewer.zoomBy(1.5);
        else
            zoom = Math.min(Logic.zooms.length - 1, zoom + 1);
    }
    function zoomOut() {
        if (viewing)
            viewer.zoomBy(1 / 1.5);
        else
            zoom = Math.max(0, zoom - 1);
    }
    function zoomReset() {
        if (viewing)
            viewer.toggleActual();
        else
            zoom = 2;
    }

    // ---- deeds ----

    // Photo action Undo/Redo stack (Rotate, Favorite, Hide, Add/Remove from Album).
    // Moving to OS Trash is irreversible here and is never pushed onto photoUndoState.
    property var photoUndoState: Undo.createState(50)
    readonly property var photoUndoStack: photoUndoState.undo
    readonly property bool canUndoPhotoAction: Undo.canUndo(photoUndoState)
    readonly property bool canRedoPhotoAction: Undo.canRedo(photoUndoState)
    readonly property string undoPhotoActionLabel: Undo.undoLabel(photoUndoState)
    readonly property string redoPhotoActionLabel: Undo.redoLabel(photoUndoState)

    function pushPhotoUndo(entry) {
        photoUndoState = Undo.push(photoUndoState, entry);
    }
    function albumExists(id) {
        return (Library.albums || []).some(a => String(a?.id || "") === String(id || ""));
    }
    function photoExists(path) {
        if (!path) return false;
        const inf = Library.info(path);
        return Boolean(inf && (inf.path || inf.name || inf.title));
    }
    function applyPhotoUndoEntry(entry, direction) {
        const reverse = direction === "undo";
        if (!entry) return "gone";
        if (entry.kind === "rotate") {
            const live = (entry.paths || []).filter(p => photoExists(p));
            if (live.length === 0) return "gone";
            const left = reverse ? !entry.left : entry.left;
            return Library.rotatePaths(live, left).length > 0 ? "ok" : "refused";
        }
        if (entry.kind === "favorite") {
            if (reverse) {
                const live = (entry.prevStates || []).filter(s => photoExists(s.path));
                if (live.length === 0) return "gone";
                const toOn = live.filter(s => s.on).map(s => s.path);
                const toOff = live.filter(s => !s.on).map(s => s.path);
                if (toOn.length > 0) Library.setFavorite(toOn, true);
                if (toOff.length > 0) Library.setFavorite(toOff, false);
                return live.every(s => Boolean(Library.isFavorite(s.path)) === s.on) ? "ok" : "refused";
            }
            const live = (entry.paths || []).filter(p => photoExists(p));
            if (live.length === 0) return "gone";
            Library.setFavorite(live, entry.nextOn);
            return live.every(p => Boolean(Library.isFavorite(p)) === entry.nextOn) ? "ok" : "refused";
        }
        if (entry.kind === "hidden") {
            if (reverse) {
                const live = (entry.prevStates || []).filter(s => photoExists(s.path));
                if (live.length === 0) return "gone";
                const toOn = live.filter(s => s.on).map(s => s.path);
                const toOff = live.filter(s => !s.on).map(s => s.path);
                if (toOn.length > 0) Library.setHidden(toOn, true);
                if (toOff.length > 0) Library.setHidden(toOff, false);
                return live.every(s => Boolean(Library.isHidden(s.path)) === s.on) ? "ok" : "refused";
            }
            const live = (entry.paths || []).filter(p => photoExists(p));
            if (live.length === 0) return "gone";
            Library.setHidden(live, entry.nextOn);
            return live.every(p => Boolean(Library.isHidden(p)) === entry.nextOn) ? "ok" : "refused";
        }
        if (entry.kind === "removeFromAlbum") {
            if (!albumExists(entry.albumId)) return "gone";
            const ok = reverse
                ? Library.insertIntoAlbumAt(entry.albumId, entry.entries)
                : Library.removeFromAlbum(entry.albumId, entry.entries.map(e => e.path));
            return ok ? "ok" : "refused";
        }
        if (entry.kind === "addToAlbum") {
            if (!albumExists(entry.albumId)) return "gone";
            const ok = reverse
                ? Library.removeFromAlbum(entry.albumId, entry.paths)
                : Library.addToAlbum(entry.albumId, entry.paths);
            return ok ? "ok" : "refused";
        }
        return "gone";
    }
    function undoPhotoAction() {
        const res = Undo.undo(photoUndoState, applyPhotoUndoEntry);
        photoUndoState = res.state;
        return res.applied;
    }
    function redoPhotoAction() {
        const res = Undo.redo(photoUndoState, applyPhotoUndoEntry);
        photoUndoState = res.state;
        return res.applied;
    }

    function say(title, detail) {
        alert.ask(title, detail, [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
    }
    function toggleFavorite() {
        const all = targets();
        if (all.length === 0)
            return;
        const prevStates = all.map(p => ({ path: p, on: Boolean(Library.isFavorite(p)) }));
        const nextOn = !prevStates.every(s => s.on);
        Library.setFavorite(all, nextOn);
        if (all.every(p => Boolean(Library.isFavorite(p)) === nextOn))
            pushPhotoUndo({ kind: "favorite", label: nextOn ? qsTr("Favorite") : qsTr("Unfavorite"), paths: all, prevStates: prevStates, nextOn: nextOn });
    }
    property var adjustTargets: []
    function openAdjustDateTime() {
        const all = targets();
        win.adjustTargets = all;
        const first = all.length > 0 ? all[0] : "";
        const baseName = first ? first.split("/").pop() : qsTr("Selected Photo");
        const label = all.length > 1 ? qsTr("%1 (+%2 more)").arg(baseName).arg(all.length - 1) : baseName;
        const meta = first ? Library.info(first) : ({});
        const takenMs = Number(meta.taken || 0);
        adjustDateTimeSheet.open(label, first ? ("image://photo/" + encodeURIComponent(first)) : "", "", takenMs);
    }
    function rotate(left) {
        const all = targets();
        if (all.length === 0)
            return;
        const turnedPaths = Array.from(Library.rotatePaths(all, left) || []);
        if (turnedPaths.length > 0)
            pushPhotoUndo({ kind: "rotate", label: left ? qsTr("Rotate Left") : qsTr("Rotate Right"), paths: turnedPaths, left: left });
        if (turnedPaths.length < all.length) {
            const reason = (typeof Library.lastRotateError === "function") ? String(Library.lastRotateError() || "") : "";
            const failedCount = all.length - turnedPaths.length;
            const rotTitle = all.length === 1
                ? (targetNoun === "Video" ? qsTr("The video couldn’t be rotated.")
                   : targetNoun === "Item" ? qsTr("The item couldn’t be rotated.")
                   : qsTr("The photo couldn’t be rotated."))
                : (targetNoun === "Video" ? qsTr("%1 videos couldn’t be rotated.").arg(failedCount)
                   : targetNoun === "Item" ? qsTr("%1 items couldn’t be rotated.").arg(failedCount)
                   : qsTr("%1 photos couldn’t be rotated.").arg(failedCount));
            say(rotTitle,
                reason !== "" ? reason : qsTr("Photos turns JPEG, PNG, TIFF, BMP and WebP pictures that it is allowed to change, and no videos."));
        }
    }
    property var copiedAdjustments: null
    function copyAdjustments() {
        const all = targets();
        if (all.length === 0)
            return;
        copiedAdjustments = Library.editParams(all[0]);
    }
    function pasteAdjustments() {
        if (!copiedAdjustments)
            return;
        const all = targets();
        for (const p of all)
            Library.applyEdits(p, copiedAdjustments);
    }
    function duplicatePicked() {
        const all = targets();
        if (all.length === 0)
            return;
        Library.duplicate(all);
    }
    function autoEnhancePicked() {
        const all = targets();
        for (const p of all)
            Library.autoEnhance(p);
    }
    function revertEditsPicked() {
        const all = targets();
        for (const p of all)
            Library.revertEdits(p);
    }
    function toggleEditMode() {
        if (!viewing && !cards && cursor >= 0)
            open(cursor);
        if (viewing && !viewer.film && !viewer.animated)
            viewer.editing = !viewer.editing;
    }
    function setHidden(hide) {
        const all = targets();
        if (all.length === 0)
            return;
        const prevStates = all.map(p => ({ path: p, on: Boolean(Library.isHidden(p)) }));
        Library.setHidden(all, hide);
        if (all.every(p => Boolean(Library.isHidden(p)) === hide))
            pushPhotoUndo({ kind: "hidden", label: hide ? qsTr("Hide") : qsTr("Unhide"), paths: all, prevStates: prevStates, nextOn: hide });
    }
    // Delete: out of an album, when one is shown; else to the Trash, asked
    // first. With Command, to the Trash from anywhere.
    function deletePicked(always) {
        const all = targets();
        if (all.length === 0)
            return;
        if (!always && !searching && source.startsWith("album:")) {
            const albumId = source.slice(6);
            const cur = Array.from(Library.albumPhotos(albumId) || []);
            const removedEntries = [];
            for (let i = 0; i < cur.length; ++i) {
                if (all.includes(cur[i]))
                    removedEntries.push({ path: cur[i], index: i });
            }
            if (removedEntries.length > 0 && Library.removeFromAlbum(albumId, removedEntries.map(e => e.path)))
                pushPhotoUndo({ kind: "removeFromAlbum", label: qsTr("Remove from Album"), albumId: albumId, entries: removedEntries });
            return;
        }
        alert.ask(all.length === 1 ? qsTr("Are you sure you want to delete this photo?") : qsTr("Are you sure you want to delete these %1 photos?").arg(all.length),
                  all.length === 1 ? qsTr("Its file will be moved to the Trash.") : qsTr("Their files will be moved to the Trash."),
                  [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role !== "delete")
                          return;
                      const gone = Library.trash(all);
                      if (gone < all.length) {
                          say(all.length - gone === 1 ? qsTr("A photo couldn’t be moved to the Trash.") : qsTr("%1 photos couldn’t be moved to the Trash.").arg(all.length - gone),
                              qsTr("Their files can’t be changed, or lie where there is no Trash."));
                      }
                  });
    }
    function newAlbum() {
        const all = viewing ? [] : pickedPaths();
        const id = Library.newAlbum(Logic.freshName(Library.albums.map(album => album.name), qsTr("Untitled Album")), all);
        if (id === "")
            return;
        if (source.startsWith("albumFolder:"))
            Library.moveAlbumToFolder(id, source.slice(12));
        sidebarShown = true;
        go("album:" + id);
        renaming = id;
    }
    function newAlbumFolder() {
        const id = Library.newAlbumFolder(Logic.freshName(Library.albumFolders.map(f => f.name), qsTr("Untitled Folder")));
        if (id === "")
            return;
        sidebarShown = true;
        go("albumFolder:" + id);
        renaming = "af:" + id;
    }
    function renameAlbumFolder(id, name) {
        renaming = "";
        if (name.trim() !== "")
            Library.renameAlbumFolder(id, name);
    }
    function deleteAlbumFolder(id) {
        alert.ask(qsTr("Are you sure you want to delete the folder “%1”?").arg(Library.albumFolderName(id)),
            qsTr("Albums inside this folder will be moved to the top level of Albums."),
            [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role !== "delete")
                    return;
                Library.deleteAlbumFolder(id);
                if (source === "albumFolder:" + id && !(Library.albumFolders || []).some(f => String(f?.id || "") === String(id || "")))
                    go("library");
            });
    }
    function addTo(id) {
        const all = targets();
        if (all.length === 0)
            return;
        const existing = Array.from(Library.albumPhotos(id) || []);
        const reallyNew = all.filter(p => !existing.includes(p));
        if (reallyNew.length > 0 && Library.addToAlbum(id, reallyNew))
            pushPhotoUndo({ kind: "addToAlbum", label: qsTr("Add to Album"), albumId: id, paths: reallyNew });
    }
    function openAddToAlbumPicker() {
        const all = targets();
        if (all.length === 0)
            return;
        const albums = (Library.albums || []).map(a => ({ id: String(a.id || ""), name: String(a.name || "Untitled Album") }));
        collectionPickerOverlay.targetPaths = all;
        collectionPickerOverlay.albumTargets = albums;
        collectionPickerSheet.heading = all.length === 1 ? "Add 1 Photo to Album" : ("Add " + all.length + " Photos to Album");
        collectionPickerSheet.itemLabel = "Album:";
        collectionPickerSheet.nameLabel = "Album Name:";
        collectionPickerSheet.items = albums.map(a => a.name).concat(["New Album…"]);
        collectionPickerSheet.newItemIndex = albums.length;
        collectionPickerSheet.currentIndex = 0;
        collectionPickerSheet.itemName = "";
        collectionPickerSheet.errorText = "";
        collectionPickerSheet.menuOpen = false;
        collectionPickerOverlay.visible = true;
    }
    function renameAlbum(id, name) {
        renaming = "";
        if (name.trim() !== "")
            Library.renameAlbum(id, name);
    }
    function deleteAlbum(id) {
        alert.ask(qsTr("Are you sure you want to delete the album “%1”?").arg(Library.albumName(id)),
                  qsTr("The photos in it stay in your library."),
                  [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role !== "delete")
                          return;
                      Library.deleteAlbum(id);
                      if (source === "album:" + id && !albumExists(id))
                          go("library");
                  });
    }
    function duplicateAlbum(id) {
        const base = Library.albumName(id) || "Album";
        const items = Library.albumPhotos(id);
        const copyId = Library.newAlbum(base + " copy", items);
        if (copyId !== "")
            go("album:" + copyId);
    }
    function mergeAllDuplicatesConfirmed() {
        const n = Library.countOf("duplicates");
        if (n <= 0)
            return;
        alert.ask(qsTr("Merge all duplicate items?"),
                  qsTr("The highest quality version of each duplicate set will be kept and the extra copies moved to Trash."),
                  [{ text: qsTr("Merge All"), role: "merge", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role === "merge")
                          Library.mergeAllDuplicates();
                  });
    }
    property var pendingPrepareJobs: ({})

    function formatFailedPhotoNames(names) {
        const list = (names || []).map(p => {
            const s = String(p || "");
            const idx = s.lastIndexOf("/");
            return idx >= 0 ? s.slice(idx + 1) : s;
        }).filter(Boolean);
        if (list.length === 0)
            return "";
        const shown = list.slice(0, 5).join(", ");
        return list.length > 5 ? qsTr("%1… and %2 more").arg(shown).arg(list.length - 5) : shown;
    }

    function runWithPreparedEdits(all, verb, actionFn) {
        if (!all || all.length === 0)
            return;
        if (typeof Library.prepareEditedFiles !== "function") {
            actionFn(all, []);
            return;
        }
        const jid = Library.prepareEditedFiles(all, verb);
        const next = Object.assign({}, pendingPrepareJobs);
        next[String(jid)] = { verb: verb, callback: actionFn };
        pendingPrepareJobs = next;
    }

    function copyPicked() {
        const all = targets();
        runWithPreparedEdits(all, "copy", (ready, failed) => {
            if (ready.length > 0)
                Library.copy(ready);
            const allFailed = failed.concat(typeof Library.lastActionFailures === "function" ? (Library.lastActionFailures() || []) : []);
            if (allFailed.length > 0) {
                const n = allFailed.length;
                win.say(n === 1 ? qsTr("1 photo couldn’t be copied.") : qsTr("%1 photos couldn’t be copied.").arg(n),
                        qsTr("Failed: %1.").arg(formatFailedPhotoNames(allFailed)));
            }
        });
    }
    function copySubjectPicked() {
        const all = targets();
        if (all.length === 1 && !filmOpen) {
            runWithPreparedEdits(all, "copy subject", (ready, failed) => {
                if (ready.length > 0)
                    App.copySubject(ready[0]);
                else if (failed.length > 0)
                    win.say(qsTr("1 photo couldn’t be prepared."), qsTr("Failed: %1.").arg(formatFailedPhotoNames(failed)));
            });
        }
    }
    function copyLiveTextPicked() {
        const all = targets();
        if (all.length === 1 && !filmOpen) {
            runWithPreparedEdits(all, "copy text", (ready, failed) => {
                if (ready.length > 0)
                    App.copyLiveText(ready[0]);
                else if (failed.length > 0)
                    win.say(qsTr("1 photo couldn’t be prepared."), qsTr("Failed: %1.").arg(formatFailedPhotoNames(failed)));
            });
        }
    }
    function reveal() {
        const all = targets();
        if (all.length > 0)
            App.reveal(all[0]);
    }
    function setDesktopPicture() {
        const all = targets();
        if (all.length === 1 && !filmOpen) {
            runWithPreparedEdits(all, "wallpaper", (ready, failed) => {
                if (ready.length > 0) {
                    if (!App.setDesktopPicture(ready[0])) {
                        win.say(qsTr("Desktop picture couldn’t be set."),
                                qsTr("Check that your settings folder is writable and has free disk space."));
                    }
                } else if (failed.length > 0) {
                    win.say(qsTr("1 photo couldn’t be set as desktop picture."), qsTr("Failed: %1.").arg(formatFailedPhotoNames(failed)));
                }
            });
        }
    }
    function sharePicked(target) {
        const all = targets();
        if (all.length === 0)
            return;
        runWithPreparedEdits(all, "sharing", (ready, failed) => {
            if (ready.length > 0)
                App.share(target, ready);
            const allFailed = failed.concat(typeof Library.lastActionFailures === "function" ? (Library.lastActionFailures() || []) : []);
            if (allFailed.length > 0) {
                const n = allFailed.length;
                win.say(n === 1 ? qsTr("1 photo couldn’t be shared.") : qsTr("%1 photos couldn’t be shared.").arg(n),
                        qsTr("Failed: %1.").arg(formatFailedPhotoNames(allFailed)));
            }
        });
    }
    function bringIn(files) {
        if (files.length > 0)
            Library.bringIn(files, Prefs.copyOnImport);
    }
    function importFiles() {
        importer.open();
    }
    function exportPicked() {
        if (targetCount > 0)
            exportSheet.open();
    }
    function exportOriginals() {
        if (targetCount > 0) {
            exporter.pendingOptions = { unmodified: true };
            exporter.open();
        }
    }
    function printPicked() {
        const all = targets();
        if (all.length === 0)
            return;
        runWithPreparedEdits(all, "printing", (ready, failed) => {
            if (failed.length > 0) {
                const n = failed.length;
                win.say(n === 1 ? qsTr("1 photo couldn’t be prepared for printing.") : qsTr("%1 photos couldn’t be prepared for printing.").arg(n),
                        qsTr("Failed: %1.").arg(formatFailedPhotoNames(failed)));
            }
            if (ready.length === 0)
                return;
            const title = ready.length === 1
                ? (Library.title(ready[0]) || ready[0].split("/").pop().replace(/\.[^.]+$/, ""))
                : qsTr("%1 Photos").arg(ready.length);
            Printing.show({
                title: title,
                pdf: true,
                make: (file, size) => Library.makePrintPdf(ready, file, size)
            }, win);
        });
    }
    function newSmartAlbum() {
        smartAlbumSheet.open();
    }
    function editSmartAlbum(id) {
        const found = Library.smartAlbums.find(s => s.id === id);
        if (found)
            smartAlbumSheet.openEdit(found);
    }
    function deleteSmartAlbum(id) {
        Library.deleteSmartAlbum(id);
        if (source === "smart:" + id && !(Library.smartAlbums || []).some(s => String(s?.id || "") === String(id || "")))
            go("library");
    }
    function recentLibraryList() {
        let list = [];
        try {
            const parsed = JSON.parse(Prefs.recentLibraries || "[]");
            if (Array.isArray(parsed))
                list = parsed.filter(p => typeof p === "string" && p.length > 0);
        } catch (e) {}
        const cur = Library.root || "";
        if (cur !== "" && list.indexOf(cur) < 0)
            list.unshift(cur);
        return list;
    }
    function switchLibrary(rawPath) {
        let clean = String(rawPath ?? "").trim();
        if (clean.startsWith("file://")) {
            try { clean = decodeURIComponent(clean.slice(7)); } catch (e) { clean = clean.slice(7); }
        }
        if (clean === "")
            return;
        Prefs.library = clean;
        Library.setRoot(clean);
        const next = [clean].concat(recentLibraryList().filter(p => p !== clean)).slice(0, 10);
        Prefs.recentLibraries = JSON.stringify(next);
        win.go("library");
    }
    function openLibraryChooser() {
        const cur = Library.root || "";
        const paths = recentLibraryList();
        libraryChooserSheet.libraries = paths.map((p) => {
            const base = p.replace(/\/+$/, "").split("/").pop() || qsTr("Pictures");
            return {
                name: p === cur ? qsTr("%1 (Current)").arg(base) : base,
                path: p,
                modified: p === cur ? qsTr("Active") : qsTr("Saved")
            };
        });
        libraryChooserSheet.open();
    }
    function askDuplicate(impName, impSrc, exName, exSrc, cb) {
        duplicatePhotoSheet.ask(impName, impSrc, exName, exSrc, cb);
    }
    function showExportResults(title, msg, tblMsg, failures, revealCb) {
        exportResultsSheet.open(title, msg, tblMsg, failures, revealCb);
    }
    function showUnreadableFiles(unreadableList) {
        unreadableFilesSheet.open(unreadableList);
    }
    function openPrintCaptionOptions(cb) {
        printCaptionOptionsSheet.open(cb);
    }
    function openLibraryRepair() {
        libraryRepairSheet.open();
    }
    function openLibraryUpgrade(title, detail, altText, confText, cbAlt, cbConf) {
        libraryUpgradeSheet.open(title, detail, altText, confText, cbAlt, cbConf);
    }
    function showInfo() {
        info.visible ? info.close() : info.show();
    }
    // Play Slideshow: the chosen pictures when there are several, else
    // all of the row shown, from the one open or chosen (none: the first
    // in view).
    readonly property bool canPlay: !cards && !hiddenLocked && shelf.count > 0
    property bool slideshowAuthorOpen: false
    property int slideshowAuthorTab: 0
    property bool slideshowFitToMusic: Prefs.slideshowFitToMusic
    property real slideshowCustomDuration: Prefs.slideshowCustomDuration // ~4.5s (1..10s)
    property bool slideshowTransitionEnabled: Prefs.slideshowTransitionEnabled
    property string slideshowTransitionName: Prefs.slideshowTransitionName || "Dissolve"
    property real slideshowSpeedValue: Prefs.slideshowSpeedValue // ~1.0s (0.25..2.0s)
    property int slideshowDirectionIndex: Prefs.slideshowDirectionIndex // 0=U, 1=D, 2=L, 3=R
    property bool slideshowLibraryExpanded: true
    property int slideshowMusicLibraryIndex: 0
    property string slideshowMusicQuery: ""
    property var slideshowLibraryTracks: []
    property bool slideshowMusicScanning: false
    property bool slideshowMusicTruncated: false
    property int slideshowMusicTotal: 0
    property var slideshowSelectedTrack: {
        const p = String(Prefs.slideshowMusicPath || "").trim();
        if (!p) return null;
        const base = p.split("/").pop().replace(/\.[^.]+$/, "");
        return { title: base || p, path: p };
    }
    readonly property var slideshowDirNames: ["U", "D", "L", "R"]

    function syncSlideshowSettings() {
        slideshow.fitToMusic = slideshowFitToMusic;
        slideshow.hold = Math.round(1000 + slideshowCustomDuration * 9000);
        slideshow.fade = Math.round(250 + slideshowSpeedValue * 1750);
        slideshow.transitionStyle = slideshowTransitionEnabled ? slideshowTransitionName : "None";
        slideshow.transitionDirection = slideshowDirNames[Math.max(0, Math.min(3, slideshowDirectionIndex))] || "R";
        const mp = slideshowSelectedTrack && slideshowSelectedTrack.path ? String(slideshowSelectedTrack.path) : "";
        slideshow.musicPath = mp;
        // Persist across launches via Prefs (photos.conf)
        Prefs.slideshowFitToMusic = slideshowFitToMusic;
        Prefs.slideshowCustomDuration = slideshowCustomDuration;
        Prefs.slideshowTransitionEnabled = slideshowTransitionEnabled;
        Prefs.slideshowTransitionName = slideshowTransitionName;
        Prefs.slideshowSpeedValue = slideshowSpeedValue;
        Prefs.slideshowDirectionIndex = slideshowDirectionIndex;
        Prefs.slideshowMusicPath = mp;
    }
    function openSlideshowAuthor() {
        if (!canPlay)
            return;
        if (slideshow.musicPath && (!slideshowSelectedTrack || slideshowSelectedTrack.path !== slideshow.musicPath)) {
            const base = String(slideshow.musicPath).split("/").pop().replace(/\.[^.]+$/, "");
            slideshowSelectedTrack = { title: base || slideshow.musicPath, path: slideshow.musicPath };
        }
        syncSlideshowSettings();
        slideshowAuthorOpen = true;
        if (App.startMusicLibraryScan) {
            slideshowMusicScanning = true;
            App.startMusicLibraryScan();
        }
    }
    function closeSlideshowAuthor() {
        slideshowAuthorOpen = false;
        takeKeys();
    }
    function playSlideshow() {
        if (!canPlay || slideshow.visible)
            return;
        slideshowAuthorOpen = false;
        syncSlideshowSettings();
        const chosen = viewing ? [] : pickedPaths();
        if (chosen.length > 1)
            slideshow.play(chosen, 0);
        else
            slideshow.play(null, viewing ? showing : cursor >= 0 ? cursor : grid.firstRow);
    }
    property var pendingSlideshowPaths: []
    property string pendingSlideshowThumb: ""
    function exportSlideshow() {
        if (!canPlay)
            return;
        const chosen = viewing ? [] : pickedPaths();
        const slidePaths = chosen.length > 1 ? chosen : shelf.paths(0, shelf.count - 1);
        if (slidePaths.length === 0)
            return;
        const row = viewing ? showing : cursor >= 0 ? cursor : grid.firstRow;
        const info = row >= 0 ? shelf.get(row) : null;
        pendingSlideshowPaths = slidePaths;
        pendingSlideshowThumb = info && info.key ? ("image://photo/" + info.key) : "";
        App.chooseSlideshowTarget(Logic.slideshowTargetName(sourceTitle));
    }
    Connections {
        target: App
        function onMusicChosen(path) {
            if (!path)
                return;
            const base = String(path).split("/").pop().replace(/\.[^.]+$/, "");
            win.slideshowSelectedTrack = { title: base || path, path: path };
            win.syncSlideshowSettings();
        }
        function onMusicLibraryScanned(tracks, truncated, totalFound) {
            win.slideshowMusicScanning = false;
            win.slideshowLibraryTracks = Array.isArray(tracks) ? tracks : [];
            win.slideshowMusicTruncated = Boolean(truncated);
            win.slideshowMusicTotal = Number(totalFound) || win.slideshowLibraryTracks.length;
        }
        function onSlideshowTargetChosen(outputPath) {
            if (!outputPath || win.pendingSlideshowPaths.length === 0)
                return;
            const paths = win.pendingSlideshowPaths;
            win.pendingSlideshowPaths = [];
            win.syncSlideshowSettings();
            const sec = slideshow.hold / 1000.0;
            const fit = Boolean(slideshow.fitToMusic && slideshow.musicPath !== "");
            const hasTrans = slideshow.transitionStyle !== "None";
            const note = (fit ? ", Fit to Music" : "") + (hasTrans ? " — cuts only; transitions apply to live playback" : "");
            exportSlideshowSheet.start(win.pendingSlideshowThumb, "Exporting Slideshow (" + paths.length + " items" + note + ")…", null, null, true);
            if (!Library.exportSlideshow(paths, outputPath, sec, slideshow.musicPath, fit))
                exportSlideshowSheet.finishLive(false);
        }
    }
    Connections {
        target: Library
        function onSlideshowExported(ok, outputPath) {
            exportSlideshowSheet.finishLive(ok);
            if (ok && outputPath)
                App.reveal(outputPath);
        }
    }

    // Pictures dragged out of the window: the chosen (the one the drag
    // began on with them), as their files' addresses, for whatever takes
    // them: Files copies them where they are let go, an album's row here
    // takes them in (Sidebar.qml). Offered as copies only: nothing that
    // takes them may move a picture away. What goes with the pointer is
    // Carried.qml, drawn to a picture first; a press let go before that
    // is no drag.
    property bool dragging: false
    property bool dragWanted: false
    property var dragPaths: []
    property var dragPicture: null
    function startDrag(row) {
        const path = shelf.pathAt(row);
        if (dragging || path === "")
            return;
        if (!isPicked(path))
            pickOnly(row);
        dragPaths = pickedPaths();
        carried.front = shelf.get(row);
        carried.under = dragPaths.filter(other => other !== path).slice(0, 2).map(other => shelf.get(shelf.rowOf(other)).key ?? "");
        carried.count = dragPaths.length;
        dragWanted = true;
        dragSoon.tries = 0;
        dragSoon.restart();
    }
    Timer {
        id: dragSoon
        // (Until the picture on top is read: at once from the grid, where
        // it is shown already; not for ever.)
        property int tries: 0
        interval: 40
        onTriggered: {
            if (!win.dragWanted)
                return;
            if (!carried.ready && ++tries < 12)
                return restart();
            carried.grabToImage((result) => {
                if (!win.dragWanted || win.dragging)
                    return;
                win.dragPicture = result;
                dragItem.Drag.imageSource = result.url;
                win.dragging = true;
                dragItem.Drag.active = true;
            });
        }
    }
    Item {
        id: dragItem
        Drag.dragType: Drag.Automatic
        Drag.supportedActions: Qt.CopyAction
        Drag.proposedAction: Qt.CopyAction
        Drag.mimeData: ({ "text/uri-list": Library.addresses(win.dragPaths).join("\r\n") })
        Drag.hotSpot.x: carried.width / 2
        Drag.hotSpot.y: carried.height / 2
        Drag.onDragFinished: {
            win.dragging = false;
            win.dragWanted = false;
            win.dragPicture = null;
        }
    }
    function cancelDrag() {
        dragSoon.stop();
        dragWanted = false;
        dragging = false;
        dragItem.Drag.active = false;
        dragPaths = [];
        dragPicture = null;
    }
    // Dropped on an album's row.
    function dropOnAlbum(id) {
        if (dragPaths.length > 0 && id && source !== "album:" + id)
            Library.addToAlbum(id, dragPaths);
    }
    // Dropped on a sidebar folder row: copies unmodified files into that folder off-thread.
    function dropOnFolder(folderPath) {
        if (dragPaths.length > 0 && folderPath) {
            const url = "file://" + String(folderPath).split("/").map(encodeURIComponent).join("/");
            if (typeof Library.sendOutAsync === "function")
                Library.sendOutAsync(dragPaths, url, { unmodified: true });
            else
                Library.sendOut(dragPaths, url, { unmodified: true });
        }
    }

    function menuAt(row) {
        if (row >= 0 && !isPicked(shelf.pathAt(row)))
            pickOnly(row);
        if (row >= 0)
            photoMenu.open();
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
        Preferences.show("Photos", "SettingsWindow");
    }
    function loadKeywordCatalog() {
        let items = [];
        try {
            const parsed = JSON.parse(Prefs.keywordCatalog || "[]");
            if (Array.isArray(parsed)) items = parsed.filter(e => e && typeof e.name === "string" && e.name.trim() !== "");
        } catch (e) { items = []; }
        const seen = {};
        const usedShortcuts = {};
        const deduped = [];
        for (let i = 0; i < items.length; ++i) {
            const name = String(items[i].name).trim();
            const low = name.toLowerCase();
            if (name === "" || seen[low]) continue;
            seen[low] = true;
            let sc = String(items[i].shortcut || "").trim().slice(0, 1).toUpperCase();
            if (sc !== "" && usedShortcuts[sc]) sc = "";
            if (sc !== "") usedShortcuts[sc] = true;
            deduped.push({ name: name, shortcut: sc });
        }
        // Load every keyword in the entire library, not only the selected photos.
        const libAll = Library.allKeywords ? (Library.allKeywords() ?? []) : [];
        for (let j = 0; j < libAll.length; ++j) {
            const name = String(libAll[j]).trim();
            const low = name.toLowerCase();
            if (name !== "" && !seen[low]) {
                seen[low] = true;
                deduped.push({ name: name, shortcut: "" });
            }
        }
        return deduped;
    }
    function toggleKeywordOnSelection(name) {
        const clean = String(name || "").trim();
        if (clean === "") return;
        const list = win.targets();
        if (list.length === 0) return;
        const allHave = list.every(p => (Library.keywords(p) ?? []).some(k => String(k).toLowerCase() === clean.toLowerCase()));
        for (let i = 0; i < list.length; ++i) {
            const cur = (Library.keywords(list[i]) ?? []).slice();
            if (allHave) {
                Library.setKeywords(list[i], cur.filter(k => String(k).toLowerCase() !== clean.toLowerCase()));
            } else if (!cur.some(k => String(k).toLowerCase() === clean.toLowerCase())) {
                cur.push(clean);
                Library.setKeywords(list[i], cur);
            }
        }
    }
    function saveKeywordCatalog(items) {
        Prefs.keywordCatalog = JSON.stringify(items);
        keywordsSheet.keywords = items;
    }
    function openKeywordsManager() {
        const items = loadKeywordCatalog();
        keywordsSheet.keywords = items;
        keywordsSheet.selectedIndex = items.length > 0 ? 0 : -1;
        keywordsSheet.editingMode = "";
        keywordsSheet.editingText = "";
        keywordsOverlay.visible = true;
    }
    // Close: the Info panel while it is in front (it carries these menus
    // and keys), else the window, and Photos with it.
    function closeFront() {
        if (info.visible && info.active)
            info.close();
        else
            close();
    }
    function search() {
        toolbar.focusSearch();
    }
    function takeKeys() {
        if (!alert.visible)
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

    width: Look.width
    height: Math.min(Look.height, Screen.height - 150)
    minimumWidth: Look.minWidth
    minimumHeight: Look.minHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    // It opens where it was last, as large (../kit/placing.h).
    property string frameName: "main"
    title: qsTr("Photos")

    readonly property Appearance appearance: Appearance {}
    MenuBar { photos: win }

    Connections {
        target: Library
        // An import came in: its pictures show, in the folder they went to.
        function onBrought(count) {
            if (count > 0)
                win.go("folder:" + Library.root + "/Imports");
            else
                win.say(qsTr("No photos were imported."), qsTr("The files chosen are in the library already, or aren’t pictures Photos can show."));
        }
    }

    Platform.FileDialog {
        id: importer
        title: qsTr("Import")
        fileMode: Platform.FileDialog.OpenFiles
        nameFilters: ["Pictures and videos (*.jpg *.jpeg *.png *.heic *.heif *.webp *.gif *.tif *.tiff *.bmp *.avif *.mp4 *.m4v *.mov *.mkv *.webm *.avi)", "All files (*)"]
        onAccepted: win.bringIn(files)
    }
    Platform.FolderDialog {
        id: libraryFolderDialog
        title: qsTr("Choose Photo Library")
        acceptLabel: qsTr("Choose")
        onAccepted: win.switchLibrary(folder)
    }
    Platform.FolderDialog {
        id: exporter
        property var pendingOptions: ({})
        title: qsTr("Export")
        acceptLabel: qsTr("Export")
        onAccepted: {
            const all = win.targets();
            const opts = Object.assign({}, pendingOptions);
            const destFolder = folder;
            if (typeof Library.sendOutAsync === "function") {
                Library.sendOutAsync(all, destFolder, opts);
                return;
            }
            const written = Library.sendOut(all, destFolder, opts);
            const sendFailed = typeof Library.lastActionFailures === "function" ? (Library.lastActionFailures() || []) : [];
            if (written < all.length || sendFailed.length > 0) {
                const n = sendFailed.length > 0 ? sendFailed.length : (all.length - written);
                win.say(n === 1 ? qsTr("1 photo couldn’t be exported.") : qsTr("%1 photos couldn’t be exported.").arg(n),
                        sendFailed.length > 0
                            ? qsTr("Failed: %1. Check that the destination folder is writable and the selected format is available.").arg(win.formatFailedPhotoNames(sendFailed))
                            : qsTr("The folder chosen can’t be written to or the selected format isn’t available."));
            }
        }
    }

    // A picture's shortcut menu (a row's is the sidebar's).
    Platform.Menu {
        id: photoMenu
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Get Info"); onTriggered: info.show() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Edit Photo"); visible: !win.filmOpen; onTriggered: win.toggleEditMode() }
        Platform.MenuItem { text: qsTr("Auto Enhance"); visible: !win.filmOpen; onTriggered: win.autoEnhancePicked() }
        Platform.MenuItem { text: qsTr("Copy Adjustments"); visible: !win.filmOpen; onTriggered: win.copyAdjustments() }
        Platform.MenuItem { text: qsTr("Paste Adjustments"); visible: !win.filmOpen && win.copiedAdjustments !== null; onTriggered: win.pasteAdjustments() }
        Platform.MenuItem { text: qsTr("Revert to Original"); visible: !win.filmOpen; onTriggered: win.revertEditsPicked() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: win.targetFavorite ? qsTr("Unfavorite") : qsTr("Favorite"); onTriggered: win.toggleFavorite() }
        Platform.MenuItem { text: qsTr("Rotate Left"); onTriggered: win.rotate(true) }
        Platform.MenuItem { text: qsTr("Rotate Right"); onTriggered: win.rotate(false) }
        Platform.MenuItem { text: win.targetCount === 1 ? qsTr("Duplicate 1 Photo") : qsTr("Duplicate %1 Photos").arg(win.targetCount); onTriggered: win.duplicatePicked() }
        Platform.MenuSeparator {}
        Platform.Menu {
            id: addMenu
            title: qsTr("Add to")
            Instantiator {
                model: Library.albums
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    onTriggered: win.addTo(modelData.id)
                }
                onObjectAdded: (index, object) => addMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => addMenu.removeItem(object)
            }
            Platform.MenuSeparator { visible: Library.albums.length > 0 }
            Platform.MenuItem { text: qsTr("Choose Album…"); onTriggered: win.openAddToAlbumPicker() }
            Platform.MenuItem { text: qsTr("New Album"); onTriggered: win.newAlbum() }
        }
        Platform.MenuItem {
            visible: win.source.startsWith("album:") && !win.searching
            text: qsTr("Remove from Album")
            onTriggered: win.deletePicked(false)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Copy"); onTriggered: win.copyPicked() }
        Platform.MenuItem { text: qsTr("Copy Subject"); visible: win.targetCount === 1 && !win.filmOpen; onTriggered: win.copySubjectPicked() }
        Platform.MenuItem { text: qsTr("Copy Live Text"); visible: win.targetCount === 1 && !win.filmOpen; onTriggered: win.copyLiveTextPicked() }
        Platform.Menu {
            title: qsTr("Share")
            Platform.MenuItem { text: qsTr("Mail"); onTriggered: win.sharePicked("mail") }
            Platform.MenuItem { text: qsTr("Messages"); onTriggered: win.sharePicked("messages") }
            Platform.MenuItem { text: qsTr("Notes"); onTriggered: win.sharePicked("notes") }
        }
        Platform.MenuItem { text: win.targetCount === 1 ? qsTr("Export 1 Photo…") : qsTr("Export %1 Photos…").arg(win.targetCount); onTriggered: win.exportPicked() }
        Platform.MenuItem { text: qsTr("Set Desktop Picture"); visible: win.targetCount === 1 && !win.filmOpen; onTriggered: win.setDesktopPicture() }
        Platform.MenuItem { text: qsTr("Play Slideshow"); visible: win.canPlay; onTriggered: win.playSlideshow() }
        Platform.MenuItem { text: qsTr("Show in Files"); onTriggered: win.reveal() }
        Platform.MenuItem { text: qsTr("Print…"); onTriggered: win.printPicked() }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: win.source === "hidden" ? (win.targetCount === 1 ? qsTr("Unhide Photo") : qsTr("Unhide %1 Photos").arg(win.targetCount))
                                          : (win.targetCount === 1 ? qsTr("Hide Photo") : qsTr("Hide %1 Photos").arg(win.targetCount))
            onTriggered: win.setHidden(win.source !== "hidden")
        }
        Platform.MenuItem {
            text: win.targetCount === 1 ? qsTr("Delete Photo") : qsTr("Delete %1 Photos").arg(win.targetCount)
            onTriggered: win.deletePicked(true)
        }
    }

    // What is kept from one launch to the next.
    property url sessionLocation: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/photos.conf"
    Settings {
        id: kept
        location: win.sessionLocation
        category: "window"
        property int winWidth: 0
        property int winHeight: 0
        property bool sidebar: true
        property string view: "all"
        property int zoom: 2
        property string source: "library"
    }
    property bool ready: false
    Connections {
        target: win
        function onWidthChanged() { if (win.ready && !win.maximized && win.width >= win.minimumWidth) kept.winWidth = Math.round(win.width); }
        function onHeightChanged() { if (win.ready && !win.maximized && win.height >= win.minimumHeight) kept.winHeight = Math.round(win.height); }
        function onSidebarShownChanged() { if (win.ready) kept.sidebar = win.sidebarShown; }
        function onViewChanged() { if (win.ready) kept.view = win.view; }
        function onZoomChanged() { if (win.ready) kept.zoom = win.zoom; }
        function onSourceChanged() { if (win.ready) kept.source = win.source; }
    }
    Component.onDestruction: if (ready) kept.sync()

    function isValidSavedSource(s) {
        if (!s || typeof s !== "string") return false;
        if (["library", "favorites", "recents", "screenshots", "videos", "duplicates"].includes(s))
            return true;
        if (s.startsWith("album:"))
            return (Library.albums || []).some(a => a && a.id === s.slice(6));
        if (s.startsWith("smart:"))
            return (Library.smartAlbums || []).some(a => a && a.id === s.slice(6));
        return false;
    }

    Component.onCompleted: {
        const w = Number(kept.winWidth);
        const h = Number(kept.winHeight);
        if (Number.isFinite(w) && w >= Math.max(minimumWidth, 640) && w <= 4096)
            width = Math.round(w);
        if (Number.isFinite(h) && h >= Math.max(minimumHeight, 420) && h <= 2160)
            height = Math.round(h);
        sidebarShown = kept.sidebar;
        const asked = App.askedView();
        view = ["years", "months", "all"].includes(asked) ? asked : ["years", "months", "all"].includes(kept.view) ? kept.view : "all";
        zoom = Math.max(0, Math.min(Logic.zooms.length - 1, kept.zoom));
        if (isValidSavedSource(kept.source))
            source = kept.source;
        bringIn(App.takeFiles());
        ready = true;
        takeKeys();
    }
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.windowRadius);
            Qt.callLater(App.shown, win);
        }
    }

    InfoWindow {
        id: info
        window: win
    }
    Slideshow {
        id: slideshow
        shelf: shelf
        onEnded: {
            win.requestActivate();
            win.takeKeys();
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
        TapHandler { acceptedButtons: Qt.BackButton; onTapped: if (win.viewing) win.stepViewer(-1) }
        TapHandler { acceptedButtons: Qt.ForwardButton; onTapped: if (win.viewing) win.stepViewer(1) }

        // What a drag carries, behind everything (the sidebar and the
        // pictures' ground cover it): only the grab sees it.
        Carried {
            id: carried
            x: 64
            y: 96
            z: -1
            tier: grid.tier
            pixels: grid.pixels
        }

        // The keys with no field: the arrows move the choice (with Shift
        // it grows), Space and Return open the chosen picture large and
        // close it again, Delete takes the chosen away, a period makes
        // them favorites.
        Item {
            id: keys
            focus: true
            Keys.onPressed: (event) => {
                const extend = (event.modifiers & Qt.ShiftModifier) !== 0;
                const command = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                switch (event.key) {
                case Qt.Key_Left: win.move("left", extend); break;
                case Qt.Key_Right: win.move("right", extend); break;
                case Qt.Key_Up: win.move("up", extend); break;
                case Qt.Key_Down: win.move("down", extend); break;
                case Qt.Key_Home: win.move("home", extend); break;
                case Qt.Key_End: win.move("end", extend); break;
                case Qt.Key_Space: win.spacePressed(); break;
                case Qt.Key_Return:
                case Qt.Key_Enter: win.toggleViewer(); break;
                case Qt.Key_Delete:
                case Qt.Key_Backspace: win.deletePicked(command); break;
                case Qt.Key_Escape:
                    if (win.viewing)
                        win.closeViewer();
                    else
                        win.clearPicked();
                    break;
                case Qt.Key_Period:
                    if (command) {
                        if (win.viewing)
                            win.closeViewer();
                        else
                            win.clearPicked();
                    } else {
                        win.toggleFavorite();
                    }
                    break;
                case Qt.Key_Z:
                    if (command || !win.viewing)
                        return;
                    viewer.toggleActual();
                    break;
                case Qt.Key_M:
                    if (command || !win.viewing || viewer.editedSource.toString() === "")
                        return;
                    viewer.comparing = !viewer.comparing;
                    break;
                default: return;
                }
                event.accepted = true;
            }
        }

        Sidebar {
            id: sidebar
            visible: win.sidebarOut > 0
            x: frame.LayoutMirroring.enabled ? (frame.width - win.paneX) : (win.paneX - width)
            width: Look.sidebarWidth
            height: parent.height
            window: win
        }

        // Beside the sidebar: the pictures, cut to the window's corners
        // (not when drawn off-screen, where a mask draws nothing: a grab's
        // are square).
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

            PhotoGrid {
                id: grid
                anchors.fill: parent
                visible: !win.cards && !win.duplicatesMode && !win.hiddenLocked && viewer.opacity < 1
                window: win
                shelf: shelf
            }
            Item {
                id: hiddenLockOverlay
                anchors.fill: parent
                visible: win.hiddenLocked
                Column {
                    anchors.centerIn: parent
                    spacing: 12
                    width: Math.min(parent.width - 48, 320)
                    Glyph {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: "hidden"
                        size: 36
                        color: Look.second
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: qsTr("This Album is Locked")
                        style: Theme.text.headline
                        font.weight: 600
                        color: Look.text
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        text: qsTr("Authenticate to view your hidden photos.")
                        style: Theme.text.body
                        color: Look.second
                    }
                    PushButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: win.hiddenAuthPending ? qsTr("Authenticating…") : qsTr("View Album")
                        primary: true
                        enabled: !win.hiddenAuthPending
                        onClicked: {
                            win.hiddenAuthPending = true;
                            App.authenticateHidden();
                        }
                    }
                }
            }
            DuplicatesView {
                id: duplicatesView
                anchors.fill: parent
                visible: win.duplicatesMode && viewer.opacity < 1
                window: win
                shelf: shelf
                onMergeGroupRequested: (key) => Library.mergeDuplicateGroup(key)
                onMergeAllRequested: {
                    const extra = duplicatesView.totalExtras;
                    if (extra <= 0)
                        return;
                    alert.ask(
                        extra === 1 ? qsTr("Merge 1 Duplicate?") : qsTr("Merge %1 Duplicates?").arg(extra),
                        qsTr("Photos will keep the highest quality version of each group, combine favorites, titles, captions, keywords, edits, and albums, and move redundant copies to the Trash."),
                        [{ text: qsTr("Merge All"), role: "merge", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                        (role) => {
                            if (role === "merge")
                                Library.mergeAllDuplicates();
                        }
                    );
                }
                onOpenPhotoRequested: (path) => {
                    const row = shelf.rowOf(path);
                    if (row >= 0) {
                        win.pickOnly(row);
                        win.open(row);
                    }
                }
            }
            Cards {
                id: cardsView
                anchors.fill: parent
                visible: win.cards
                window: win
                shelf: shelf
            }

            // With nothing to show: why.
            Column {
                visible: shelf.count === 0 && !win.viewing
                anchors.centerIn: parent
                width: Math.min(parent.width - 80, 360)
                spacing: 6
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: win.searching ? qsTr("No Results") : Library.scanning ? qsTr("Looking for Photos…") : win.source === "library" ? qsTr("No Photos") : qsTr("No Photos in “%1”").arg(win.sourceName)
                    font.pixelSize: 20
                    font.weight: 700
                    color: Look.second
                }
                Label {
                    width: parent.width
                    visible: !win.searching && !Library.scanning && win.source === "library"
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: qsTr("The pictures in your Pictures folder show here. To bring in others, drop them on this window or choose File ▸ Import.")
                    color: Look.faint
                }
            }

            // Over the pictures' top the ground, thinned out downwards:
            // the lights, the bar's controls and the title stay readable
            // over any picture.
            Rectangle {
                width: parent.width
                height: Look.scrim
                opacity: win.viewing ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 160 } }
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.alpha(Look.ground, 0.94) }
                    GradientStop { position: 0.46; color: Qt.alpha(Look.ground, 0.72) }
                    GradientStop { position: 1; color: Qt.alpha(Look.ground, 0) }
                }
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.titleX
                anchors.right: parent.right
                anchors.rightMargin: Look.titleX
                y: Look.titleY
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: win.heading
                font.pixelSize: Look.titleSize
                font.weight: 700
                color: Look.title
                opacity: win.heading !== "" ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 160 } }
            }

            Viewer {
                id: viewer
                anchors.fill: parent
                visible: opacity > 0
                opacity: win.viewing ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 180; easing.type: Easing.OutCubic } }
                window: win
                shelf: shelf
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

        // Pictures dropped on the window are imported (not its own, being
        // dragged out: those are in the library, and fall through to the
        // albums' rows).
        Shortcut {
            sequences: ["Escape", "Ctrl+.", "Meta+."]
            enabled: (win.dragWanted || win.dragging) && !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing)
            onActivated: win.cancelDrag()
        }
        DropArea {
            id: externalDropArea
            objectName: "photosExternalDropArea"
            anchors.fill: parent
            enabled: !win.dragging
            onDropped: (drop) => {
                if (!drop.hasUrls)
                    return;
                const local = Array.from(drop.urls ?? []).filter(u => u.toString().startsWith("file://"));
                if (local.length > 0) {
                    win.bringIn(local);
                    drop.accept();
                }
            }
        }

        Toolbar {
            id: toolbar
            width: parent.width
            window: win
            viewer: viewer
        }

        Alert {
            id: alert
            objectName: "photosAlert"
            anchors.fill: parent
            window: win
        }
        AdjustDateTimeSheet {
            id: adjustDateTimeSheet
            anchors.fill: parent
            window: win
            onDateTimeAdjusted: (deltaMs, zone, city) => {
                if (win.adjustTargets.length > 0 && Number.isFinite(deltaMs) && deltaMs !== 0)
                    Library.adjustDateTime(win.adjustTargets, Math.round(deltaMs));
                win.adjustTargets = [];
            }
        }
        ExportSheet {
            id: exportSheet
            anchors.fill: parent
            window: win
            activeControls: true
            onConfirmed: (opts) => {
                exporter.pendingOptions = opts;
                exporter.open();
            }
        }
        SmartAlbumSheet {
            id: smartAlbumSheet
            anchors.fill: parent
            window: win
            onCreated: (name, matchMode, rules) => {
                const id = Library.newSmartAlbum(name, matchMode, rules);
                if (id) {
                    win.sidebarShown = true;
                    win.go("smart:" + id);
                }
            }
            onUpdated: (id, name, matchMode, rules) => {
                Library.updateSmartAlbum(id, name, matchMode, rules);
            }
        }
        LibraryChooserSheet {
            id: libraryChooserSheet
            anchors.fill: parent
            window: win
            activeControls: true
            onChosen: (path) => win.switchLibrary(path)
            onRequestOtherLibrary: () => {
                libraryFolderDialog.title = "Choose Photo Library";
                libraryFolderDialog.acceptLabel = "Choose";
                libraryFolderDialog.open();
            }
            onRequestCreateNew: () => {
                libraryFolderDialog.title = "Create New Photo Library Folder";
                libraryFolderDialog.acceptLabel = "Choose";
                libraryFolderDialog.open();
            }
        }
        DuplicatePhotoSheet {
            id: duplicatePhotoSheet
            anchors.fill: parent
            window: win
        }
        ExportSlideshowSheet {
            id: exportSlideshowSheet
            anchors.fill: parent
            window: win
        }
        ExportResultsSheet {
            id: exportResultsSheet
            anchors.fill: parent
            window: win
        }
        UnreadableFilesSheet {
            id: unreadableFilesSheet
            anchors.fill: parent
            window: win
        }
        PrintCaptionOptionsSheet {
            id: printCaptionOptionsSheet
            anchors.fill: parent
            window: win
        }
        LibraryRepairSheet {
            id: libraryRepairSheet
            anchors.fill: parent
            window: win
        }
        LibraryUpgradeSheet {
            id: libraryUpgradeSheet
            anchors.fill: parent
            window: win
        }
        ActionProgressSheet {
            id: actionProgressSheet
            anchors.fill: parent
            window: win
        }
        StoryExportOptionsSheet {
            id: storyExportOptionsSheet
            anchors.fill: parent
            window: win
        }

        // macOS Photos Window ▸ Keyword Manager (⌘K)
        Item {
            id: keywordsOverlay
            objectName: "keywordsManagerOverlay"
            anchors.fill: parent
            visible: false
            z: 80

            Rectangle {
                anchors.fill: parent
                radius: win.corner
                color: Qt.rgba(0, 0, 0, Look.dark ? 0.35 : 0.16)
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    onClicked: {}
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: keywordsSheet.implicitWidth
                height: keywordsSheet.implicitHeight
                radius: 12
                clip: true
                color: Look.dark ? "#242222" : "#ffffff"
                border.width: 0.5
                border.color: Look.dark ? "#4a4848" : "#d0d0d0"

                KeywordsManagerSheet {
                    id: keywordsSheet
                    objectName: "keywordsManagerSheet"
                    anchors.fill: parent
                    dark: Look.dark
                    onAddRequested: {
                        editingMode = "add";
                        editingText = "";
                    }
                    onRenameRequested: {
                        if (selectedIndex >= 0 && selectedIndex < keywords.length) {
                            editingMode = "rename";
                            editingText = keywords[selectedIndex].name || "";
                        }
                    }
                    onShortcutRequested: {
                        if (selectedIndex >= 0 && selectedIndex < keywords.length) {
                            editingMode = "shortcut";
                            editingText = keywords[selectedIndex].shortcut || "";
                        }
                    }
                    onKeywordToggled: (name) => win.toggleKeywordOnSelection(name)
                    onRemoveRequested: {
                        if (selectedIndex < 0 || selectedIndex >= keywords.length) return;
                        const removedName = String(keywords[selectedIndex].name || "");
                        const next = keywords.slice();
                        next.splice(selectedIndex, 1);
                        selectedIndex = Math.min(selectedIndex, next.length - 1);
                        win.saveKeywordCatalog(next);
                        Library.removeKeywordEverywhere(removedName);
                    }
                    onEditCommitted: (mode, value) => {
                        const next = keywords.slice();
                        if (mode === "add") {
                            const name = value.trim();
                            if (name === "") return;
                            const exists = next.findIndex(e => String(e.name).toLowerCase() === name.toLowerCase());
                            if (exists < 0) {
                                next.push({ name: name, shortcut: "" });
                                selectedIndex = next.length - 1;
                            } else {
                                selectedIndex = exists;
                            }
                            // Matches macOS Edit Keywords: Add adds to the keyword list without tagging selected photos.
                            win.saveKeywordCatalog(next);
                        } else if (mode === "rename" && selectedIndex >= 0 && selectedIndex < next.length) {
                            const newName = value.trim();
                            if (newName === "") return;
                            const oldName = String(next[selectedIndex].name || "");
                            const oldShortcut = String(next[selectedIndex].shortcut || "");
                            const existingIdx = next.findIndex((e, idx) => idx !== selectedIndex && String(e.name).toLowerCase() === newName.toLowerCase());
                            if (existingIdx >= 0) {
                                // Merge into existing target row, preserving shortcut if target had none.
                                if (!next[existingIdx].shortcut && oldShortcut)
                                    next[existingIdx] = { name: next[existingIdx].name, shortcut: oldShortcut };
                                next.splice(selectedIndex, 1);
                                selectedIndex = existingIdx > selectedIndex ? existingIdx - 1 : existingIdx;
                            } else {
                                next[selectedIndex] = { name: newName, shortcut: oldShortcut };
                            }
                            win.saveKeywordCatalog(next);
                            Library.renameKeywordEverywhere(oldName, newName);
                        } else if (mode === "shortcut" && selectedIndex >= 0 && selectedIndex < next.length) {
                            const key = value.trim().slice(0, 1).toUpperCase();
                            // Ensure shortcut letter is unique across the catalog.
                            if (key !== "") {
                                for (let i = 0; i < next.length; ++i) {
                                    if (i !== selectedIndex && String(next[i].shortcut || "").toUpperCase() === key)
                                        next[i] = { name: next[i].name, shortcut: "" };
                                }
                            }
                            next[selectedIndex] = { name: next[selectedIndex].name, shortcut: key };
                            win.saveKeywordCatalog(next);
                        }
                    }
                    onAccepted: keywordsOverlay.visible = false
                }
            }
        }

        Rectangle {
            id: collectionPickerOverlay
            objectName: "photosCollectionPickerOverlay"
            property var targetPaths: []
            property var albumTargets: []
            anchors.fill: parent
            z: 96
            visible: false
            color: Qt.rgba(0, 0, 0, Look.dark ? 0.42 : 0.20)
            MouseArea { anchors.fill: parent; onClicked: {} }
            Rectangle {
                anchors.centerIn: parent
                width: collectionPickerSheet.implicitWidth
                height: collectionPickerSheet.implicitHeight
                radius: 14
                clip: true
                color: Look.dark ? "#242222" : "#ffffff"
                border.width: 0.5
                border.color: Look.rim
                CollectionPickerSheet {
                    id: collectionPickerSheet
                    objectName: "photosCollectionPickerSheet"
                    anchors.fill: parent
                    dark: Look.dark
                    onCancelled: collectionPickerOverlay.visible = false
                    onAccepted: (index, name) => {
                        const paths = collectionPickerOverlay.targetPaths || [];
                        const albums = collectionPickerOverlay.albumTargets || [];
                        if (paths.length === 0) {
                            collectionPickerOverlay.visible = false;
                            return;
                        }
                        if (index >= 0 && index < albums.length) {
                            const ok = Library.addToAlbum(albums[index].id, paths);
                            if (ok === false) {
                                collectionPickerSheet.errorText = qsTr("Couldn't add photos to the album.");
                                return;
                            }
                            collectionPickerOverlay.visible = false;
                        } else {
                            const clean = String(name || "").trim();
                            if (clean === "") {
                                collectionPickerSheet.errorText = qsTr("Enter a name for the new album.");
                                return;
                            }
                            const madeId = Library.newAlbum(clean, paths);
                            if (!madeId || String(madeId) === "") {
                                collectionPickerSheet.errorText = qsTr("Couldn't create the new album.");
                                return;
                            }
                            collectionPickerOverlay.visible = false;
                        }
                    }
                }
            }
        }

        // Slideshow Author inspector drawer (File ▸ Slideshow Settings…):
        // hosts SlideshowAuthorSidebar with Themes (Duration + Transition) & Music (Selected + MusicPickerPane).
        Item {
            id: slideshowAuthorDrawer
            objectName: "slideshowAuthorDrawer"
            visible: win.slideshowAuthorOpen
            anchors.top: parent.top
            anchors.topMargin: Look.toolbar
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            width: 239
            z: 50

            Shortcut {
                sequences: ["Escape", "Ctrl+.", "Meta+."]
                enabled: win.slideshowAuthorOpen
                onActivated: {
                    if (slideshowTransitionPane.menuOpen)
                        slideshowTransitionPane.menuOpen = false;
                    else if (slideshowMusicPicker.menuOpen)
                        slideshowMusicPicker.menuOpen = false;
                    else
                        win.closeSlideshowAuthor();
                }
            }
            Shortcut {
                sequences: ["Return", "Enter"]
                enabled: win.slideshowAuthorOpen && !slideshowTransitionPane.menuOpen && !slideshowMusicPicker.menuOpen
                onActivated: win.playSlideshow()
            }

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 1
                z: 5
                color: Look.dark ? "#474646" : "#dedede"
            }

            SlideshowAuthorSidebar {
                id: slideshowAuthorSidebar
                objectName: "slideshowAuthorSidebar"
                anchors.fill: parent
                dark: Look.dark
                hosted: true
                activeTab: win.slideshowAuthorTab
                onTabChanged: (index) => {
                    slideshowTransitionPane.menuOpen = false;
                    slideshowMusicPicker.menuOpen = false;
                    win.slideshowAuthorTab = index;
                }
                onPlayClicked: win.playSlideshow()

                bodyContent: [
                    Flickable {
                        visible: win.slideshowAuthorTab === 0
                        anchors.fill: parent
                        clip: true
                        contentWidth: width
                        contentHeight: themesCol.implicitHeight + 24
                        Column {
                            id: themesCol
                            anchors.left: parent.left; anchors.leftMargin: 22
                            anchors.right: parent.right; anchors.rightMargin: 22
                            y: 12
                            spacing: 12
                            SlideshowDurationPane {
                                id: slideshowDurationPane
                                objectName: "slideshowDurationPane"
                                dark: Look.dark
                                hosted: true
                                fitToMusic: win.slideshowFitToMusic
                                customDuration: win.slideshowCustomDuration
                                onFitToMusicRequested: (fit) => {
                                    win.slideshowFitToMusic = fit;
                                    win.syncSlideshowSettings();
                                }
                                onCustomDurationRequested: (value) => {
                                    win.slideshowCustomDuration = value;
                                    win.syncSlideshowSettings();
                                }
                            }
                            SlideshowTransitionPane {
                                id: slideshowTransitionPane
                                objectName: "slideshowTransitionPane"
                                dark: Look.dark
                                hosted: true
                                transitionEnabled: win.slideshowTransitionEnabled
                                transitionName: win.slideshowTransitionName
                                speedValue: win.slideshowSpeedValue
                                directionIndex: win.slideshowDirectionIndex
                                onTransitionEnabledRequested: (enabled) => {
                                    win.slideshowTransitionEnabled = enabled;
                                    win.syncSlideshowSettings();
                                }
                                onTransitionNameRequested: (name) => {
                                    win.slideshowTransitionName = name;
                                    win.syncSlideshowSettings();
                                }
                                onSpeedValueRequested: (speed) => {
                                    win.slideshowSpeedValue = speed;
                                    win.syncSlideshowSettings();
                                }
                                onDirectionIndexRequested: (idx) => {
                                    win.slideshowDirectionIndex = idx;
                                    win.syncSlideshowSettings();
                                }
                            }
                        }
                    },
                    SlideshowMusicSettingsPane {
                        id: slideshowMusicSettingsPane
                        objectName: "slideshowMusicSettingsPane"
                        visible: win.slideshowAuthorTab === 1
                        anchors.fill: parent
                        dark: Look.dark
                        hosted: true
                        selectedTracks: win.slideshowSelectedTrack ? [win.slideshowSelectedTrack] : []
                        libraryTracks: win.slideshowLibraryTracks
                        libraryExpanded: win.slideshowLibraryExpanded
                        onToggleLibraryClicked: win.slideshowLibraryExpanded = !win.slideshowLibraryExpanded
                        onTrackRemoved: (index) => {
                            if (index === 0) {
                                win.slideshowSelectedTrack = null;
                                win.syncSlideshowSettings();
                            }
                        }
                        libraryContent: [
                            MusicPickerPane {
                                id: slideshowMusicPicker
                                objectName: "slideshowMusicPicker"
                                anchors.fill: parent
                                dark: Look.dark
                                hosted: true
                                libraries: [qsTr("Music Library"), qsTr("Choose Audio File…")]
                                currentLibrary: win.slideshowMusicLibraryIndex
                                query: win.slideshowMusicQuery
                                placeholder: qsTr("Search Music")
                                tracks: win.slideshowLibraryTracks
                                scanning: win.slideshowMusicScanning
                                truncated: win.slideshowMusicTruncated
                                totalTracks: win.slideshowMusicTotal
                                selectedTrack: {
                                    if (!win.slideshowSelectedTrack)
                                        return -1;
                                    for (let i = 0; i < win.slideshowLibraryTracks.length; ++i)
                                        if (win.slideshowLibraryTracks[i].path === win.slideshowSelectedTrack.path)
                                            return i;
                                    return -1;
                                }
                                onLibrarySelected: (idx) => {
                                    if (idx === 1) {
                                        App.chooseMusicFile();
                                    } else {
                                        win.slideshowMusicLibraryIndex = idx;
                                        if (App.startMusicLibraryScan) {
                                            win.slideshowMusicScanning = true;
                                            App.startMusicLibraryScan();
                                        }
                                    }
                                }
                                onQueryEdited: (text) => { win.slideshowMusicQuery = text; }
                                onTrackObjectChosen: (track) => {
                                    if (!track || !track.path)
                                        return;
                                    win.slideshowSelectedTrack = track;
                                    win.syncSlideshowSettings();
                                }
                            }
                        ]
                    }
                ]
            }
        }

        // Off-thread edit-render preparation progress pill with Cancel button
        Rectangle {
            id: prepareEditsBanner
            objectName: "photosPrepareEditsBanner"
            visible: Boolean(Library.preparingEdits)
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: saveErrorBanner.visible ? 62 : 20
            width: Math.min(parent.width - 40, prepRow.implicitWidth + 28)
            height: 36
            radius: 18
            clip: true
            z: 61
            color: Look.dark ? "#ee2c2c2e" : "#f6ffffff"
            border.width: 1
            border.color: Look.dark ? "#44ffffff" : "#22000000"
            Row {
                id: prepRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "photosPrepareEditsText"
                    anchors.verticalCenter: parent.verticalCenter
                    text: (Library.prepareLabel === "export"
                          ? "Exporting photos"
                          : ("Preparing edited photos" + (Library.prepareLabel ? (" for " + Library.prepareLabel) : "")))
                          + "… (" + Number(Library.prepareDone || 0) + "/" + Math.max(1, Number(Library.prepareTotal || 1)) + ")"
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: Look.dark ? "#f0f0f0" : "#1d1d1f"
                    renderType: Text.NativeRendering
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 84
                    height: 5
                    radius: 2.5
                    color: Look.dark ? "#33ffffff" : "#22000000"
                    Rectangle {
                        width: Math.round(parent.width * Math.max(0, Math.min(1, Number(Library.prepareDone || 0) / Math.max(1, Number(Library.prepareTotal || 1)))))
                        height: parent.height
                        radius: parent.radius
                        color: Theme.accent.bg
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Cancel")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Theme.accent.bg
                    renderType: Text.NativeRendering
                    MouseArea {
                        objectName: "photosPrepareEditsCancel"
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Library.cancelPrepareEdits()
                    }
                }
            }
        }

        // Library save failure banner (shown whenever Library::save() fails for any change)
        Rectangle {
            id: saveErrorBanner
            objectName: "photosSaveErrorBanner"
            property string message: ""
            visible: message !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20
            width: Math.min(parent.width - 40, saveErrRow.implicitWidth + 28)
            height: 34
            radius: 17
            clip: true
            z: 60
            color: Look.dark ? "#ee3a2424" : "#f6fff2f2"
            border.width: 1
            border.color: Look.dark ? "#90ff453a" : "#80d9382e"
            Row {
                id: saveErrRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "photosSaveErrorText"
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, Math.max(80, saveErrorBanner.parent.width - 130))
                    elide: Text.ElideMiddle
                    text: saveErrorBanner.message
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
                        objectName: "photosSaveErrorDismiss"
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: saveErrorBanner.message = ""
                    }
                }
            }
        }
        Connections {
            target: Library
            function onSaveError(msg) {
                saveErrorBanner.message = String(msg || "Couldn’t save library changes.");
                saveErrTimer.restart();
            }
            function onEditsPrepared(jobId, readyPaths, failedPaths, canceled) {
                const key = String(jobId);
                const entry = win.pendingPrepareJobs[key];
                if (!entry)
                    return;
                const next = Object.assign({}, win.pendingPrepareJobs);
                delete next[key];
                win.pendingPrepareJobs = next;
                if (canceled) {
                    const verb = String(entry.verb || "");
                    if (verb === "copy")
                        win.say(qsTr("Copy canceled."), qsTr("No photos were copied."));
                    else if (verb === "sharing")
                        win.say(qsTr("Sharing canceled."), qsTr("No photos were shared."));
                    else if (verb === "printing")
                        win.say(qsTr("Printing canceled."), qsTr("Nothing was sent to the printer."));
                    else if (verb === "copy subject")
                        win.say(qsTr("Copy Subject canceled."), qsTr("The photo subject wasn’t copied."));
                    else if (verb === "copy text")
                        win.say(qsTr("Copy Text canceled."), qsTr("The photo text wasn’t copied."));
                    else if (verb === "wallpaper")
                        win.say(qsTr("Desktop picture canceled."), qsTr("Your desktop picture wasn’t changed."));
                    else
                        win.say(qsTr("Action canceled."), qsTr("The pending photo action was canceled."));
                    return;
                }
                if (!entry.callback)
                    return;
                entry.callback(readyPaths || [], failedPaths || []);
            }
            function onExportFinished(jobId, written, total, failedNames, canceled) {
                if (canceled) {
                    const detail = written === 0
                        ? qsTr("No photos were exported.")
                        : (written === 1 ? qsTr("1 photo was exported before canceling.") : qsTr("%1 photos were exported before canceling.").arg(written));
                    win.say(qsTr("Export canceled."), detail);
                    return;
                }
                const failed = failedNames || [];
                if (failed.length > 0 || written < total) {
                    const n = failed.length > 0 ? failed.length : (total - written);
                    win.say(n === 1 ? qsTr("1 photo couldn’t be exported.") : qsTr("%1 photos couldn’t be exported.").arg(n),
                            failed.length > 0
                                ? qsTr("Failed: %1. Check that the destination folder is writable and the selected format is available.").arg(win.formatFailedPhotoNames(failed))
                                : qsTr("Check that the destination folder is writable and the selected format is available."));
                }
            }
        }
        Timer {
            id: saveErrTimer
            interval: 6000
            onTriggered: saveErrorBanner.message = ""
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

    Loader {
        id: pipLoader
        active: false
        sourceComponent: Component {
            PipWindow {
                onClosedPip: {
                    win.pipActive = false;
                    win.pipPath = "";
                }
                onReturnToPhotos: (path, pos, wasPlaying) => {
                    win.pipActive = false;
                    win.pipPath = "";
                    win.raise();
                    win.requestActivate();
                    const idx = shelf.indexOfPath ? shelf.indexOfPath(path) : -1;
                    if (idx >= 0) {
                        win.showing = idx;
                    }
                    if (win.viewing && (viewer.photo.path ?? "") === path) {
                        viewer.resumeFromPip(pos, wasPlaying);
                    }
                }
            }
        }
    }
}
