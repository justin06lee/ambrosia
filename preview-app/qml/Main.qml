import QtQuick
import Preview
import "view.mjs" as View

// Preview itself: no window of its own, one for each document. The
// pictures of one launch open together in a window (or each in its own:
// Preview's Settings), each PDF in its own;
// a file already open comes to the front instead. Started with nothing to
// open, it asks with the Open panel, as a Mac's does, and leaves if that
// is cancelled. The windows open when the session ended are open again
// when it is next started, as a Mac's are after logging back in.
QtObject {
    id: main

    property var windows: []
    property Component maker: Component { PreviewWindow {} }
    property Component settingsMaker: Component { SettingsWindow {} }
    property var settingsWindow: null

    function canonicalKey(url) {
        const raw = String(url || "");
        if (raw === "")
            return "";
        if (typeof App.canonicalUrl === "function") {
            const c = String(App.canonicalUrl(url) || "");
            if (c !== "")
                return c;
        }
        return raw;
    }
    function findWindowHolding(url) {
        const target = canonicalKey(url);
        if (target === "")
            return null;
        return windows.find(w => !w.closingForSure && w.files.some(f => canonicalKey(f) === target)) ?? null;
    }
    function isOpenElsewhere(url, exceptWin) {
        const target = canonicalKey(url);
        if (target === "")
            return false;
        return windows.some(w => w !== exceptWin && !w.closingForSure && w.files.some(f => canonicalKey(f) === target));
    }

    function open(files, wantMarkup) {
        const showMarkup = Boolean(wantMarkup) || App.markup;
        for (const group of View.groups(files, file => App.isPdf(file), Prefs.separate)) {
            const fresh = [];
            const seenInFresh = {};
            const ownerHits = [];
            let activated = null;
            for (const file of group) {
                const key = String(file || "");
                if (key === "")
                    continue;
                const canonKey = canonicalKey(key);
                const owner = findWindowHolding(key);
                if (owner) {
                    const idx = owner.files.findIndex(f => canonicalKey(f) === canonKey);
                    let rec = ownerHits.find(h => h.owner === owner);
                    if (!rec) {
                        rec = { owner: owner, indices: [] };
                        ownerHits.push(rec);
                    }
                    if (idx >= 0 && rec.indices.indexOf(idx) < 0)
                        rec.indices.push(idx);
                    if (wantMarkup && owner.canMarkup)
                        owner.markupShown = true;
                    activated = owner;
                    continue;
                }
                if (seenInFresh[canonKey])
                    continue;
                seenInFresh[canonKey] = true;
                fresh.push(file);
            }
            for (const hit of ownerHits) {
                if (!hit.owner.pdf && hit.indices.length > 0 && hit.indices.indexOf(hit.owner.index) < 0)
                    hit.owner.index = hit.indices[0];
            }
            if (activated)
                App.activate(activated);
            if (fresh.length === 0)
                continue;
            // A PDF's window opens where that PDF's last did, as large; a
            // picture's is fitted to the picture each time, where KWin puts it.
            const made = maker.createObject(null, {
                files: fresh,
                app: main,
                frameName: App.isPdf(fresh[0]) ? App.frameFor(fresh[0]) : "",
                markupShown: showMarkup,
            });
            if (!made) {
                console.warn("Preview: no window for", fresh, maker.errorString());
                continue;
            }
            windows = windows.concat([made]);
            App.noteRecent(fresh);
            // (A window with changes says no and asks first: its own
            // handler has run by now.)
            made.closing.connect((close) => {
                if (close.accepted)
                    main.closed(made);
            });
        }
    }
    function closed(which) {
        // Closed by the session on its way out: open again at the next
        // login.
        if (App.leaving())
            App.keep(which.files);
        windows = windows.filter(w => w !== which);
        which.destroy(200);
    }

    // Quit: each window with changes asks first, one after another;
    // Cancel in any of them calls it off.
    function quit() {
        const changed = windows.find(w => w.changedOnes().length > 0);
        if (!changed) {
            Qt.quit();
            return;
        }
        App.activate(changed);
        changed.askClose(() => main.quit());
    }

    property Connections app: Connections {
        target: App
        function onOpenRequested(files) {
            main.open(files, false);
        }
        function onOpenMarkupRequested(files) {
            main.open(files, true);
        }
        function onChooseCancelled() {
            if (main.windows.length === 0)
                Qt.quit();
        }
    }

    // What it was started for, then the windows the last session ended
    // with, each as it was; the Open panel if there is neither.
    Component.onCompleted: {
        if (App.settings !== "") {
            const idx = App.settings === "images" ? 1 : App.settings === "pdf" ? 2 : 0;
            settingsWindow = settingsMaker.createObject(null, { current: idx });
            if (settingsWindow) {
                settingsWindow.visible = true;
                Qt.callLater(App.shown, settingsWindow);
            }
            return;
        }
        if (App.files.length > 0)
            open(App.files);
        for (const kept of App.takeKept())
            open(kept);
        if (windows.length === 0)
            App.chooseFiles();
    }
}
