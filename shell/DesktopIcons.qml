import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects
import Qt.labs.folderlistmodel
import Ambrosia
import "desktop_stacks.mjs" as Stacks

// What is in ~/Desktop, as icons on the desktop picture, where a Mac keeps
// them: in columns from the screen's top right corner (or freely placed when
// Sort By is None, with Clean Up to snap back to the grid). Supports marquee
// selection, middle-ellipsis truncation, full keyboard navigation (arrows,
// Return to rename inline, Space for Quick Look, ⌘⌫ to trash, ⌘D duplicate,
// ⌘I Get Info, ⌘O open, ⌘A select all), rich Finder context menus, and file
// drag & drop.
Item {
    id: desk

    property string folder: Quickshell.env("HOME") + "/Desktop"
    // The screen this is on, for the menus it opens.
    property ShellScreen screen: null
    // Room kept clear of icons at each edge: the menu bar, the Dock.
    property real insetTop: 0
    property real insetBottom: 0
    property real insetLeft: 0
    property real insetRight: 0

    // What is there, each { name, path, kind, modified, icon, spare }, mounted
    // external drives, and the paths of the chosen ones.
    property var things: []
    property string rawLsblk: ""
    property string rawMounts: ""
    property var finderPrefs: ({ hardDisks: false, externalDisks: true, optical: true, servers: false, foldersFirstDesktop: false })
    readonly property var drives: Stacks.parseExternalDrives(rawLsblk, finderPrefs, Tr)
        .concat(Stacks.parseNetworkMounts(rawMounts, finderPrefs, Tr))
    property var openStacks: ({})
    property var chosen: []
    // Something about to appear (a folder just made or renamed): chosen once it has.
    property string awaited: ""
    // Path of the item currently being renamed inline ("" when not renaming).
    property string renaming: ""
    property bool draggingIcon: false
    property var stableShown: []
    function syncStableShown() {
        if (renaming === "" && !draggingIcon)
            stableShown = shown;
    }
    onShownChanged: syncStableShown()
    onRenamingChanged: if (renaming === "") syncStableShown()
    onDraggingIconChanged: if (!draggingIcon) syncStableShown()
    Component.onCompleted: stableShown = shown
    // Incremental type-to-select buffer on the Desktop.
    property string typed: ""
    Timer {
        id: clearTyped
        interval: 900
        onTriggered: desk.typed = ""
    }
    // Persisted free-placement positions { "<name>": { x, y } } when Sort By is "none".
    property var customPositions: ({})
    // The right button on the picture itself, at a place in this item.
    signal menuRequested(real x, real y)
    // A plain left click on empty wallpaper (no selection cleared, no drag).
    signal wallpaperClicked()
    // ⇧⌘N on the Desktop creates a new folder and selects it inline.
    signal newFolderRequested()

    focus: chosen.length > 0 && renaming === ""

    FileView {
        id: posFile
        path: Quickshell.statePath("desktop-positions.json")
        printErrors: false
        onLoaded: {
            try {
                const raw = text();
                if (!raw || raw.length > (2 << 20)) return;
                const parsed = JSON.parse(raw);
                if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
                    const clean = Object.create(null);
                    for (const k of Object.keys(parsed)) {
                        if (k === "__proto__" || k === "constructor" || k === "prototype") continue;
                        const pt = parsed[k];
                        if (pt && typeof pt === "object" && typeof pt.x === "number" && typeof pt.y === "number" && Number.isFinite(pt.x) && Number.isFinite(pt.y))
                            clean[k] = { x: pt.x, y: pt.y };
                    }
                    desk.customPositions = clean;
                }
            } catch (e) {}
        }
    }
    function savePositions() {
        posFile.setText(JSON.stringify(customPositions));
    }
    function cleanUp() {
        customPositions = ({});
        savePositions();
    }
    // macOS "Clean Up By": snaps icons to the grid once in the requested order
    // without locking Settings.desktopSort away from free placement ("none").
    function cleanUpBy(by) {
        const ordered = shown.slice();
        if (by === "name")
            ordered.sort((a, b) => a.name.localeCompare(b.name, undefined, { numeric: true, sensitivity: "base" }));
        else if (by === "kind")
            ordered.sort((a, b) => String(a.kind ?? "").localeCompare(String(b.kind ?? "")) || a.name.localeCompare(b.name, undefined, { numeric: true, sensitivity: "base" }));
        else if (by === "date")
            ordered.sort((a, b) => (b.modified ?? 0) - (a.modified ?? 0) || a.name.localeCompare(b.name, undefined, { numeric: true, sensitivity: "base" }));
        else if (by === "tags") {
            const tKey = (x) => (Array.isArray(x.tags) && x.tags.length > 0) ? String(x.tags[0]) : "\uffff";
            ordered.sort((a, b) => tKey(a).localeCompare(tKey(b)) || a.name.localeCompare(b.name, undefined, { numeric: true, sensitivity: "base" }));
        }
        const next = Object.create(null);
        for (let i = 0; i < ordered.length; i++) {
            const k = ordered[i].name;
            if (k === "__proto__" || k === "constructor" || k === "prototype") continue;
            const pt = gridPlace(i);
            next[k] = { x: Math.round(pt.x), y: Math.round(pt.y) };
        }
        Settings.desktopSort = "none";
        customPositions = next;
        savePositions();
    }
    function setCustomPosition(name, px, py) {
        if (!name || name === "__proto__" || name === "constructor" || name === "prototype") return;
        const next = Object.assign(Object.create(null), customPositions);
        const minX = insetLeft + margin;
        const maxX = Math.max(minX, width - insetRight - margin - cellWidth);
        const minY = insetTop + margin;
        const maxY = Math.max(minY, height - insetBottom - margin - cellHeight);
        next[name] = {
            x: Math.round(Math.max(minX, Math.min(maxX, px))),
            y: Math.round(Math.max(minY, Math.min(maxY, py))),
        };
        customPositions = next;
        savePositions();
    }

    function toggleStack(category) {
        if (!category || category === "__proto__" || category === "constructor" || category === "prototype") return;
        const next = Object.assign(Object.create(null), openStacks);
        if (next[category])
            delete next[category];
        else
            next[category] = true;
        openStacks = next;
    }

    readonly property var shown: {
        const byName = (a, b) => a.name.localeCompare(b.name, undefined, { numeric: true, sensitivity: "base" });
        const foldersFirst = Boolean(desk.finderPrefs.foldersFirstDesktop);
        const byFolder = (a, b) => {
            if (!foldersFirst) return 0;
            const af = a.kind === "inode/directory" ? 0 : 1;
            const bf = b.kind === "inode/directory" ? 0 : 1;
            return af - bf;
        };
        const list = things.slice();
        if (Settings.desktopSort === "kind")
            list.sort((a, b) => byFolder(a, b) || a.kind.localeCompare(b.kind) || byName(a, b));
        else if (Settings.desktopSort === "date")
            list.sort((a, b) => byFolder(a, b) || (b.modified - a.modified) || byName(a, b));
        else if (Settings.desktopSort === "tags") {
            const tKey = (x) => (Array.isArray(x.tags) && x.tags.length > 0) ? String(x.tags[0]) : "\uffff";
            list.sort((a, b) => byFolder(a, b) || tKey(a).localeCompare(tKey(b)) || byName(a, b));
        } else
            list.sort((a, b) => byFolder(a, b) || byName(a, b));
        return Stacks.buildDesktopItems(drives, list, Settings.desktopStacks, openStacks, Settings.desktopStackGroup || "kind", Date.now(), Tr);
    }
    Connections {
        target: Settings
        function onDesktopStackGroupChanged() {
            desk.openStacks = ({});
        }
    }

    readonly property int textSize: Settings.desktopTextSize > 0
        ? Math.max(10, Math.min(16, Settings.desktopTextSize))
        : Theme.text.callout.size
    FontMetrics {
        id: labelMetrics
        font.family: Theme.uiFont
        font.pixelSize: desk.textSize
        font.weight: 500
    }
    // Qt's multi-line Text ignores Text.ElideMiddle; compute an exact 2-line
    // middle ellipsis that wraps Line 1 cleanly and always preserves the file
    // extension on Line 2, just like macOS Finder.
    function middleLabel(raw, maxW) {
        if (!raw || maxW <= 0) return "";
        if (labelMetrics.advanceWidth(raw) <= maxW)
            return raw;
        // Find Line 1 break (prefer space, hyphen, or underscore boundary — keeping
        // '-'/'_' on Line 1 — so file extensions never split across lines).
        let breakAt = raw.length;
        let lastBreak = -1;
        for (let i = 0; i < raw.length; i++) {
            if (labelMetrics.advanceWidth(raw.slice(0, i + 1)) > maxW) {
                breakAt = lastBreak > 0 ? lastBreak : Math.max(1, i);
                break;
            }
            const ch = raw[i];
            if (ch === " ") lastBreak = i;
            else if ((ch === "-" || ch === "_") && i + 1 < raw.length) lastBreak = i + 1;
        }
        const line1 = raw.slice(0, breakAt).replace(/\s+$/, "");
        const rest = raw.slice(breakAt).replace(/^\s+/, "");
        if (!rest || labelMetrics.advanceWidth(rest) <= maxW)
            return line1 + (rest ? "\n" + rest : "");
        // Middle-elide Line 2 so head + "…" + tail (with extension) fits strictly in maxW.
        const ell = "…";
        const budget = maxW - labelMetrics.advanceWidth(ell) - 2;
        if (budget <= 0) return line1 + "\n" + ell;
        const tailBudget = Math.max(budget * 0.52, Math.min(budget * 0.72, labelMetrics.advanceWidth(".jpeg") + 22));
        const headBudget = Math.max(8, budget - tailBudget);
        let tail = "";
        for (let i = rest.length - 1; i >= 0; i--) {
            const next = rest[i] + tail;
            if (labelMetrics.advanceWidth(next) > tailBudget) break;
            tail = next;
        }
        let head = "";
        const headLimit = rest.length - tail.length;
        for (let i = 0; i < headLimit; i++) {
            const next = head + rest[i];
            if (labelMetrics.advanceWidth(next) > headBudget) break;
            head = next;
        }
        return line1 + "\n" + head.replace(/\s+$/, "") + ell + tail.replace(/^\s+/, "");
    }
    readonly property int iconSize: Settings.desktopIconSize > 0
        ? Math.max(16, Math.min(128, Settings.desktopIconSize))
        : Theme.size.desktop.icon
    readonly property bool labelRight: Settings.desktopLabelPosition === "right"
    readonly property int iconDelta: iconSize - Theme.size.desktop.icon
    readonly property int spacingDelta: Math.max(-16, Math.min(32, Settings.desktopGridSpacing || 0))
    readonly property int infoExtra: Settings.desktopShowItemInfo ? 16 : 0
    readonly property int cellWidth: labelRight
        ? Math.max(148, iconSize + 108 + spacingDelta)
        : Math.max(76, Theme.size.desktop.cellWidth + iconDelta + spacingDelta)
    readonly property int cellHeight: labelRight
        ? Math.max(44, iconSize + 14 + spacingDelta)
        : Math.max(82, Theme.size.desktop.cellHeight + iconDelta + spacingDelta + infoExtra)
    readonly property int margin: Theme.size.desktop.margin
    readonly property int rows: Math.max(1, Math.floor((height - insetTop - insetBottom - 2 * margin) / cellHeight))
    // Down the first column at the right, then the next to its left (or custom free position when Sort By is None).
    function gridPlace(index) {
        return Qt.point(width - insetRight - margin - (Math.floor(index / rows) + 1) * cellWidth,
            insetTop + margin + (index % rows) * cellHeight);
    }
    function place(index) {
        const item = shown[index];
        if (Settings.desktopSort === "none" && item && Object.prototype.hasOwnProperty.call(customPositions, item.name)) {
            const p = customPositions[item.name];
            if (p && typeof p.x === "number" && typeof p.y === "number")
                return Qt.point(p.x, p.y);
        }
        return gridPlace(index);
    }

    function choose(path, adding) {
        renaming = "";
        if (!adding)
            chosen = [path];
        else if (chosen.includes(path))
            chosen = chosen.filter(other => other !== path);
        else
            chosen = chosen.concat([path]);
        if (chosen.length > 0)
            desk.forceActiveFocus();
    }
    function open() {
        for (const path of chosen) {
            if (!path.startsWith("stack://"))
                Session.open(path);
        }
    }
    function ejectDrive(device, mountPath) {
        const dev = String(device || "");
        const mp = String(mountPath || "");
        if (/[\r\n\0]/.test(dev) || /[\r\n\0]/.test(mp)) return;
        if (dev === "") {
            if (!mp.startsWith("/") || mp === "/") return;
            Quickshell.execDetached(["sh", "-c",
                'fusermount3 -u -- "$1" 2>/dev/null || umount -- "$1" 2>/dev/null || gio mount -u -- "$1" 2>/dev/null || true',
                "sh", mp]);
            drivesTimer.restart();
            return;
        }
        if (!dev.startsWith("/dev/")) return;
        Quickshell.execDetached(["sh", "-c",
            'udisksctl unmount -b "$1" 2>/dev/null || { [ -n "$2" ] && umount -- "$2" 2>/dev/null; }; udisksctl power-off -b "$1" 2>/dev/null || true',
            "sh", dev, mp]);
        drivesTimer.restart();
    }
    function urls() {
        return chosen.filter(p => p && !p.startsWith("stack://")).map(path => FileKinds.url(path));
    }
    function beginRename(path) {
        if (!path || path.startsWith("stack://")) return;
        chosen = [path];
        renaming = path;
    }
    function commitRename(oldPath, newName) {
        renaming = "";
        if (!oldPath || oldPath.startsWith("stack://")) return;
        const clean = String(newName || "").trim().replace(/[/\\\x00\r\n]/g, "");
        if (!clean || clean === "." || clean === "..") return;
        const slash = oldPath.lastIndexOf("/");
        const oldName = slash >= 0 ? oldPath.slice(slash + 1) : oldPath;
        if (clean === oldName) return;
        const newPath = (slash >= 0 ? oldPath.slice(0, slash + 1) : "") + clean;
        if (Object.prototype.hasOwnProperty.call(customPositions, oldName)) {
            const next = Object.assign(Object.create(null), customPositions);
            if (clean !== "__proto__" && clean !== "constructor" && clean !== "prototype")
                next[clean] = next[oldName];
            delete next[oldName];
            customPositions = next;
            savePositions();
        }
        awaited = newPath;
        Quickshell.execDetached(["mv", "-n", "--", oldPath, newPath]);
        reread.restart();
    }
    function duplicate(paths) {
        if (!paths || paths.length === 0) return;
        Quickshell.execDetached(["sh", "-c",
            'for src in "$@"; do'
            + ' dir=$(dirname -- "$src"); base=$(basename -- "$src");'
            + ' if [ ! -d "$src" ]; then case "$base" in ?*.*) stem="${base%.*}"; ext=".${base##*.}";; *) stem="$base"; ext="";; esac; else stem="$base"; ext=""; fi;'
            + ' dst="$dir/${stem} copy${ext}"; n=2;'
            + ' while { [ -e "$dst" ] || [ -L "$dst" ]; } && [ "$n" -lt 10000 ]; do dst="$dir/${stem} copy $n${ext}"; n=$((n + 1)); done;'
            + ' cp -a -- "$src" "$dst"; done', "sh"].concat(paths));
        reread.restart();
    }
    function localDesktopPaths(paths) {
        return (paths || []).filter(p => p && !p.startsWith("stack://") && p.startsWith(desk.folder + "/"));
    }
    function copyPathnames(paths) {
        const list = (paths || []).filter(p => p && !p.startsWith("stack://"));
        if (list.length === 0) return;
        Session.copyText(list.join("\n"));
    }
    function deleteImmediately(paths) {
        const list = localDesktopPaths(paths);
        if (list.length === 0) return;
        const oneName = list.length === 1 ? list[0].slice(list[0].lastIndexOf("/") + 1) : "";
        const title = list.length === 1
            ? Tr.fmt("Are you sure you want to delete “%1”?", oneName)
            : Tr.fmt("Are you sure you want to delete %1 items?", list.length);
        const text = list.length === 1
            ? Tr.t("This item will be deleted immediately. You can’t undo this action.")
            : Tr.t("These items will be deleted immediately. You can’t undo this action.");
        Popups.confirm(desk.screen ?? Quickshell.screens[0], {
            title: title,
            text: text,
            accept: Tr.t("Delete"),
            action: () => {
                Quickshell.execDetached(["rm", "-rf", "--"].concat(list));
                if (Settings.uiSoundEffects) Session.sound("trash-empty");
                desk.chosen = [];
                reread.restart();
            },
        });
    }
    function makeAlias(paths) {
        const list = localDesktopPaths(paths);
        if (list.length === 0) return;
        aliasProc.items = list;
        aliasProc.running = true;
    }
    function createNewFolder() {
        newFolderProc.running = true;
    }
    function compress(paths) {
        const list = localDesktopPaths(paths);
        if (list.length === 0) return;
        compressProc.items = list;
        compressProc.running = true;
    }
    function newFolderWithSelection(paths) {
        const list = localDesktopPaths(paths);
        if (list.length === 0) return;
        folderWithProc.items = list;
        folderWithProc.running = true;
    }
    function typeAhead(ch) {
        const c = String(ch ?? "").trim().toLowerCase();
        if (!c || shown.length === 0) return;
        typed += c;
        clearTyped.restart();
        let idx = shown.findIndex(item => item.name.toLowerCase().startsWith(typed));
        if (idx < 0 && typed.length > 1) {
            typed = c;
            idx = shown.findIndex(item => item.name.toLowerCase().startsWith(typed));
        }
        if (idx >= 0) choose(shown[idx].path, false);
    }
    Process {
        id: compressProc
        property var items: []
        command: ["python3", "-c",
            'import os, sys, zipfile\n'
            + 'desk, items = sys.argv[1], sys.argv[2:]\n'
            + 'if len(items) == 1:\n'
            + '    b = os.path.basename(items[0].rstrip("/"))\n'
            + '    stem = os.path.splitext(b)[0] if os.path.isfile(items[0]) else b\n'
            + '    base = stem or "Archive"\n'
            + 'else:\n'
            + '    base = "Archive"\n'
            + 'out = os.path.join(desk, base + ".zip")\n'
            + 'n = 2\n'
            + 'while os.path.lexists(out) and n < 10000:\n'
            + '    out = os.path.join(desk, f"{base} {n}.zip"); n += 1\n'
            + 'if os.path.lexists(out): raise SystemExit(1)\n'
            + 'tmp = os.path.join(desk, f".{os.path.basename(out)}.{os.getpid()}.tmp")\n'
            + 'try:\n'
            + '    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as zf:\n'
            + '        for p in items:\n'
            + '            root = os.path.basename(p.rstrip("/"))\n'
            + '            if os.path.isdir(p) and not os.path.islink(p):\n'
            + '                for dp, dns, fns in os.walk(p):\n'
            + '                    dns[:] = [d for d in dns if not os.path.islink(os.path.join(dp, d))]\n'
            + '                    rel = os.path.relpath(dp, os.path.dirname(p))\n'
            + '                    added = False\n'
            + '                    for fn in fns:\n'
            + '                        fp = os.path.join(dp, fn)\n'
            + '                        if not os.path.islink(fp) and os.path.isfile(fp):\n'
            + '                            zf.write(fp, os.path.join(rel, fn))\n'
            + '                            added = True\n'
            + '                    if not added:\n'
            + '                        zf.writestr(rel + "/", "")\n'
            + '            elif not os.path.islink(p) and os.path.isfile(p):\n'
            + '                zf.write(p, root)\n'
            + '    os.replace(tmp, out)\n'
            + '    print(out, end="")\n'
            + 'except Exception:\n'
            + '    try:\n'
            + '        if os.path.lexists(tmp): os.remove(tmp)\n'
            + '    except OSError: pass\n'
            + '    raise\n',
            desk.folder].concat(items)
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) return;
                desk.awaited = text;
                if (Settings.uiSoundEffects) Session.sound("complete");
                reread.restart();
            }
        }
    }
    Process {
        id: aliasProc
        property var items: []
        command: ["sh", "-c",
            'desk="$1"; shift; last="";'
            + ' for src in "$@"; do'
            + '   base=$(basename -- "$src");'
            + '   dst="$desk/${base} alias"; n=2;'
            + '   while { [ -e "$dst" ] || [ -L "$dst" ]; } && [ "$n" -lt 10000 ]; do dst="$desk/${base} alias $n"; n=$((n + 1)); done;'
            + '   ln -s -- "$src" "$dst" && last="$dst";'
            + ' done; printf %s "$last"',
            "sh", desk.folder].concat(items)
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) return;
                desk.awaited = text;
                reread.restart();
            }
        }
    }
    Process {
        id: newFolderProc
        command: ["sh", "-c",
            'dir="$1"; mkdir -p -- "$dir" || exit 1; name="untitled folder"; n=2;'
            + ' while { [ -e "$dir/$name" ] || [ -L "$dir/$name" ]; } && [ "$n" -lt 10000 ]; do name="untitled folder $n"; n=$((n + 1)); done;'
            + ' mkdir -p -- "$dir/$name" && printf %s "$dir/$name"',
            "sh", desk.folder]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) return;
                desk.awaited = text;
                desk.renaming = text;
                reread.restart();
            }
        }
    }
    Process {
        id: folderWithProc
        property var items: []
        command: ["sh", "-c",
            'desk="$1"; shift; mkdir -p -- "$desk" || exit 1; name="New Folder With Items"; n=2;'
            + ' while { [ -e "$desk/$name" ] || [ -L "$desk/$name" ]; } && [ "$n" -lt 10000 ]; do name="New Folder With Items $n"; n=$((n + 1)); done;'
            + ' dst="$desk/$name"; mkdir -p -- "$dst" || exit 1;'
            + ' for p in "$@"; do [ "$p" = "$dst" ] && continue; mv -n -- "$p" "$dst/"; done;'
            + ' printf %s "$dst"',
            "sh", desk.folder].concat(items)
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) return;
                desk.awaited = text;
                desk.renaming = text;
                reread.restart();
            }
        }
    }
    function moveSelection(dx, dy) {
        if (shown.length === 0) return;
        const cur = chosen.length > 0 ? shown.findIndex(t => t.path === chosen[chosen.length - 1]) : -1;
        if (cur < 0) {
            choose(shown[0].path, false);
            return;
        }
        let next = cur;
        if (dy !== 0) {
            next = Math.max(0, Math.min(shown.length - 1, cur + dy));
        } else if (dx !== 0) {
            // Columns grow right-to-left: Left moves to next column (+rows), Right moves to previous column (-rows).
            const target = cur - dx * rows;
            if (target >= 0 && target < shown.length)
                next = target;
        }
        choose(shown[next].path, false);
    }

    Keys.onPressed: event => {
        if (renaming !== "") return;
        const cmd = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
        const shift = (event.modifiers & Qt.ShiftModifier) !== 0;
        const alt = (event.modifiers & Qt.AltModifier) !== 0;
        const homeDir = Quickshell.env("HOME") || "";
        if (cmd && event.key === Qt.Key_A) {
            if (shift) { Session.open("applications:/"); event.accepted = true; return; }
            if (alt) { chosen = []; event.accepted = true; return; }
            chosen = shown.map(t => t.path);
            event.accepted = true;
            return;
        }
        if (cmd && event.key === Qt.Key_V) {
            Session.pasteFiles(desk.folder, alt);
            reread.restart();
            event.accepted = true;
            return;
        }
        if (cmd && event.key === Qt.Key_J) {
            Popups.openDesktopViewOptions(desk.screen ?? Quickshell.screens[0]);
            event.accepted = true;
            return;
        }
        if (cmd && shift && event.key === Qt.Key_N) {
            desk.newFolderRequested();
            event.accepted = true;
            return;
        }
        if (cmd && !shift && !alt && !((event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.MetaModifier)) && event.key === Qt.Key_N) {
            Session.run(["ambrosia-files", "--new-window"]);
            event.accepted = true;
            return;
        }
        if (cmd && shift && !alt && homeDir !== "") {
            if (event.key === Qt.Key_H) { Session.open(FileKinds.url(homeDir)); event.accepted = true; return; }
            if (event.key === Qt.Key_O) { Session.open(FileKinds.url(homeDir + "/Documents")); event.accepted = true; return; }
            if (event.key === Qt.Key_D) { Session.open(FileKinds.url(desk.folder)); event.accepted = true; return; }
            if (event.key === Qt.Key_A) { Session.open("applications:/"); event.accepted = true; return; }
            if (event.key === Qt.Key_F) { Session.open("recentlyused:/"); event.accepted = true; return; }
            if (event.key === Qt.Key_C) { Session.open("file:///"); event.accepted = true; return; }
            if (event.key === Qt.Key_K) { Session.open("remote:/"); event.accepted = true; return; }
            if (event.key === Qt.Key_Backspace) {
                const targetScreen = desk.screen ?? ((Quickshell.screens && Quickshell.screens.length > 0) ? Quickshell.screens[0] : null);
                Session.askEmptyTrash(targetScreen, true, false);
                event.accepted = true;
                return;
            }
        }
        if (cmd && shift && alt && event.key === Qt.Key_Backspace) {
            Session.emptyTrash(true);
            event.accepted = true;
            return;
        }
        if (cmd && alt && !shift && event.key === Qt.Key_A) {
            chosen = [];
            event.accepted = true;
            return;
        }
        if (cmd && !shift && !alt && event.key === Qt.Key_Up && homeDir !== "") {
            Session.open(FileKinds.url(homeDir));
            event.accepted = true;
            return;
        }
        if (cmd && alt && !shift && event.key === Qt.Key_L && homeDir !== "") {
            Session.open(FileKinds.url(homeDir + "/Downloads"));
            event.accepted = true;
            return;
        }
        if (cmd && event.key === Qt.Key_Period) {
            chosen = [];
            event.accepted = true;
            return;
        }
        // Arrow navigation, Home/End & incremental type-ahead work even from an empty selection (macOS Finder parity).
        if (!cmd && !alt) {
            if (event.key === Qt.Key_Home && shown.length > 0) {
                choose(shown[0].path, false);
                event.accepted = true;
                return;
            }
            if (event.key === Qt.Key_End && shown.length > 0) {
                choose(shown[shown.length - 1].path, false);
                event.accepted = true;
                return;
            }
            if (chosen.length === 0) {
                if (event.key === Qt.Key_Up || event.key === Qt.Key_Down || event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
                    if (shown.length > 0) choose(shown[0].path, false);
                    event.accepted = true;
                    return;
                }
                if (event.text.length === 1 && event.text.charCodeAt(0) >= 32) {
                    typeAhead(event.text);
                    event.accepted = true;
                    return;
                }
            }
        }
        if (chosen.length === 0) return;
        const one = chosen.length === 1 ? chosen[0] : "";
        switch (event.key) {
        case Qt.Key_Up:
            moveSelection(0, -1);
            event.accepted = true;
            break;
        case Qt.Key_Down:
            if (cmd) open();
            else moveSelection(0, 1);
            event.accepted = true;
            break;
        case Qt.Key_Left:
            moveSelection(-1, 0);
            event.accepted = true;
            break;
        case Qt.Key_Right:
            moveSelection(1, 0);
            event.accepted = true;
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (one !== "") {
                if (one.startsWith("stack://")) toggleStack(one.slice(8));
                else beginRename(one);
            }
            event.accepted = true;
            break;
        case Qt.Key_Space:
            if (one !== "") {
                if (one.startsWith("stack://")) toggleStack(one.slice(8));
                else Session.quickLook(one);
            }
            event.accepted = true;
            break;
        case Qt.Key_Backspace:
            if (cmd) {
                if (event.modifiers & Qt.AltModifier) {
                    deleteImmediately(chosen);
                } else {
                    const u = urls();
                    if (u.length > 0) {
                        Session.trash(u);
                        chosen = [];
                    }
                }
                event.accepted = true;
            }
            break;
        case Qt.Key_Delete: {
            const u = urls();
            if (u.length > 0) {
                Session.trash(u);
                chosen = [];
            }
            event.accepted = true;
            break;
        }
        case Qt.Key_Escape:
            chosen = [];
            event.accepted = true;
            break;
        case Qt.Key_O:
            if (cmd) { open(); event.accepted = true; }
            break;
        case Qt.Key_C:
            if (cmd) {
                const real = chosen.filter(p => p && !p.startsWith("stack://"));
                if (event.modifiers & Qt.AltModifier) copyPathnames(real);
                else if (real.length > 0) Session.copyFiles(real);
                event.accepted = true;
            }
            break;
        case Qt.Key_D:
            if (cmd) { duplicate(localDesktopPaths(chosen)); event.accepted = true; }
            break;
        case Qt.Key_L:
            if (cmd) { makeAlias(chosen); event.accepted = true; }
            break;
        case Qt.Key_Y:
            if (cmd && one !== "" && !one.startsWith("stack://")) { Session.quickLook(one); event.accepted = true; }
            break;
        case Qt.Key_E:
            if (cmd && one !== "") {
                const drv = shown.find(t => t.path === one && t.isDrive && t.ejectable !== false);
                if (drv) { ejectDrive(drv.device, drv.path); event.accepted = true; }
            }
            break;
        case Qt.Key_I:
            if (cmd) {
                const real = chosen.filter(p => p && !p.startsWith("stack://"));
                if (real.length > 0) Session.info(real);
                event.accepted = true;
            }
            break;
        case Qt.Key_J:
            if (cmd) { Popups.openDesktopViewOptions(desk.screen); event.accepted = true; }
            break;
        case Qt.Key_N:
            if ((event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.MetaModifier)) {
                newFolderWithSelection(chosen);
                event.accepted = true;
            } else if (cmd && (event.modifiers & Qt.ShiftModifier)) {
                createNewFolder();
                event.accepted = true;
            }
            break;
        default:
            if (!cmd && !(event.modifiers & Qt.AltModifier) && event.text.length === 1 && event.text.charCodeAt(0) >= 32) {
                typeAhead(event.text);
                event.accepted = true;
            }
            break;
        }
    }

    function toggleTag(paths, tagName) {
        if (!paths || paths.length === 0 || !tagName) return;
        Quickshell.execDetached(["python3", "-c",
            'import os, sys\n'
            + 'tag = sys.argv[1]\n'
            + 'for p in sys.argv[2:]:\n'
            + '  try:\n'
            + '    raw = os.getxattr(p, "user.xdg.tags", follow_symlinks=False).decode("utf-8", "ignore")\n'
            + '  except OSError:\n'
            + '    raw = ""\n'
            + '  cur = [t.strip() for t in raw.split(",") if t.strip()]\n'
            + '  low = [t.lower() for t in cur]\n'
            + '  if tag.lower() in low:\n'
            + '    nxt = [t for t in cur if t.lower() != tag.lower()]\n'
            + '  else:\n'
            + '    nxt = cur + [tag]\n'
            + '  try:\n'
            + '    if nxt: os.setxattr(p, "user.xdg.tags", ",".join(nxt).encode("utf-8"), follow_symlinks=False)\n'
            + '    else: os.removexattr(p, "user.xdg.tags", follow_symlinks=False)\n'
            + '  except OSError: pass\n',
            tagName].concat(paths));
        reread.restart();
    }
    function clearTags(paths) {
        if (!paths || paths.length === 0) return;
        Quickshell.execDetached(["python3", "-c",
            'import os, sys\n'
            + 'for p in sys.argv[1:]:\n'
            + '  try: os.removexattr(p, "user.xdg.tags", follow_symlinks=False)\n'
            + '  except OSError: pass\n'].concat(paths));
        reread.restart();
    }

    function thingMenu() {
        const one = chosen.length === 1 ? chosen[0] : "";
        const item = one !== "" ? shown.find(t => t.path === one) : null;
        if (item && item.isDrive) {
            const rows = [
                { text: Tr.t("Open"), shortcut: "⌘O", action: () => Session.open(item.path) },
            ];
            if (item.ejectable !== false)
                rows.push({ text: Tr.fmt("Eject “%1”", item.name), shortcut: "⌘E", action: () => desk.ejectDrive(item.device, item.path) });
            rows.push(
                { separator: true },
                { text: Tr.t("Get Info"), shortcut: "⌘I", action: () => Session.info([item.path]) },
                { text: Tr.fmt("Copy “%1” as Pathname", item.name), shortcut: "⌥⌘C", action: () => desk.copyPathnames([item.path]) },
                { text: Tr.t("Show in Files"), action: () => Session.reveal(item.path) },
            );
            return rows;
        }
        const oneName = one !== "" ? one.slice(one.lastIndexOf("/") + 1) : "";
        const localSel = localDesktopPaths(desk.chosen);
        const alt = Popups.optionHeld;
        const mime = item ? String(item.kind || "") : "";
        const isImg = mime.startsWith("image/");
        const isPdf = mime === "application/pdf";
        const openWithRows = FileKinds.openWithEntries(one, mime);
        const entries = [
            { text: Tr.t("Open"), shortcut: "⌘O", action: () => desk.open() },
        ];
        if (openWithRows.length > 0)
            entries.push({ text: Tr.t("Open With"), submenu: () => openWithRows });
        if (isImg && one !== "")
            entries.push({ text: Tr.t("Set Desktop Picture"), action: () => FileKinds.setDesktopPicture(one) });
        if (mime === "inode/directory" && one !== "") {
            entries.push({ text: Tr.t("New Terminal at Folder"), action: () => Session.openTerminal(one) });
            const cleanDir = one.replace(/\/+$/, "");
            const pinned = Array.from(Settings.dockFolders ?? []).includes(cleanDir);
            entries.push({
                text: pinned ? Tr.t("Remove from Dock") : Tr.t("Add to Dock"),
                action: () => {
                    if (!cleanDir) return;
                    const cur = Array.from(Settings.dockFolders ?? []);
                    if (cur.includes(cleanDir))
                        Settings.dockFolders = cur.filter(p => p !== cleanDir);
                    else if (cur.length < 32)
                        Settings.dockFolders = cur.concat([cleanDir]);
                }
            });
        }
        if ((isImg || isPdf) && one !== "")
            entries.push({ text: Tr.t("Markup in Preview"), action: () => Session.run(["ambrosia-preview", "--markup", "--", one]) });
        entries.push(
            { separator: true },
            alt
                ? { text: Tr.t("Delete Immediately…"), shortcut: "⌥⌘⌫", enabled: localSel.length > 0, action: () => desk.deleteImmediately(localSel) }
                : { text: Tr.t("Move to Trash"), shortcut: "⌘⌫", action: () => Session.trash(desk.urls()) },
            { separator: true },
            { text: Tr.t("Get Info"), shortcut: "⌘I", action: () => Session.info(desk.chosen) },
            { text: Tr.t("Rename"), enabled: one !== "", action: () => desk.beginRename(one) },
            { text: oneName !== "" ? Tr.fmt("Compress “%1”", oneName) : Tr.fmt("Compress %1 Items", localSel.length), enabled: localSel.length > 0, action: () => desk.compress(localSel) },
            { text: Tr.t("Duplicate"), shortcut: "⌘D", enabled: localSel.length > 0, action: () => desk.duplicate(localSel) },
            { text: Tr.t("Make Alias"), shortcut: "⌘L", enabled: localSel.length > 0, action: () => desk.makeAlias(localSel) },
            { text: localSel.length === 1 ? Tr.fmt("New Folder with Selection (%1 Item)", 1) : Tr.fmt("New Folder with Selection (%1 Items)", localSel.length), shortcut: "⌃⌘N", enabled: localSel.length > 0, action: () => desk.newFolderWithSelection(localSel) },
            alt
                ? { text: oneName !== "" ? Tr.fmt("Copy “%1” as Pathname", oneName) : Tr.fmt("Copy %1 Items as Pathnames", desk.chosen.length), shortcut: "⌥⌘C", action: () => desk.copyPathnames(desk.chosen) }
                : { text: oneName !== "" ? Tr.fmt("Copy “%1”", oneName) : Tr.fmt("Copy %1 Items", desk.chosen.length), shortcut: "⌘C", action: () => Session.copyFiles(desk.chosen) },
            { text: oneName !== "" ? Tr.fmt("Quick Look “%1”", oneName) : Tr.t("Quick Look"), shortcut: "⌘Y", enabled: one !== "", action: () => Session.quickLook(one) },
            {
                text: Tr.t("Share"),
                enabled: one !== "",
                submenu: () => FileKinds.shareEntries(one, mime, () => desk.copyPathnames(desk.chosen))
            },
            {
                text: Tr.t("Quick Actions"),
                enabled: FileKinds.quickActionEntries(localSel, mime, null).length > 0,
                submenu: () => FileKinds.quickActionEntries(localSel, mime, () => reread.restart())
            },
            {
                text: Tr.t("Tags"),
                enabled: localSel.length > 0,
                submenu: () => {
                    const curTags = (item && Array.isArray(item.tags)) ? item.tags.map(t => t.toLowerCase()) : [];
                    const standard = ["Red", "Orange", "Yellow", "Green", "Blue", "Purple", "Gray"];
                    const rows = standard.map(name => ({
                        text: Tr.t(name),
                        checked: curTags.includes(name.toLowerCase()),
                        action: () => desk.toggleTag(localSel, name),
                    }));
                    if (curTags.length > 0) {
                        rows.push({ separator: true });
                        rows.push({ text: Tr.t("Clear Tags"), action: () => desk.clearTags(localSel) });
                    }
                    return rows;
                }
            },
            { separator: true },
            { text: Tr.t("Show in Files"), enabled: one !== "", action: () => Session.reveal(one) }
        );
        return entries;
    }

    // The folder is read again whenever it changes: the model only watches
    // it; `file` says what kind each thing is, for its icon.
    function read() {
        if (list.running)
            list.again = true;
        else
            list.running = true;
    }
    FolderListModel {
        id: watch
        showDirs: true
        showDotAndDotDot: false
        sortField: FolderListModel.Unsorted
        onCountChanged: reread.restart()
        onStatusChanged: reread.restart()
        onDataChanged: reread.restart()
        onLayoutChanged: reread.restart()
        onModelReset: reread.restart()
    }
    Timer {
        id: reread
        interval: 150
        onTriggered: desk.read()
    }
    // The folder is made first, so there is one to watch.
    Process {
        running: true
        command: ["mkdir", "-p", desk.folder]
        onExited: {
            watch.folder = FileKinds.url(desk.folder);
            desk.read();
        }
    }
    function formatItemInfo(sizeBytes, kind) {
        if (kind === "inode/directory") {
            const n = Math.max(0, Math.round(sizeBytes));
            return n === 1 ? Tr.t("1 item") : Tr.fmt("%1 items", n);
        }
        if (sizeBytes < 1000) return sizeBytes + " B";
        if (sizeBytes < 1000000) return Math.round(sizeBytes / 1000) + " KB";
        if (sizeBytes < 1000000000) return (sizeBytes / 1000000).toFixed(1).replace(/\.0$/, "") + " MB";
        if (sizeBytes < 1000000000000) return (sizeBytes / 1000000000).toFixed(1).replace(/\.0$/, "") + " GB";
        return (sizeBytes / 1000000000000).toFixed(1).replace(/\.0$/, "") + " TB";
    }
    // A line a thing: when it changed, its size/item-count, its kind, its name.
    Process {
        id: list
        property bool again: false
        command: ["sh", "-c",
            'cd "$1" 2>/dev/null || exit 0; for name in *; do [ -e "$name" ] || [ -L "$name" ] || continue;'
            + ' mime="$(file -bL --mime-type -- "$name")";'
            + ' if [ "$mime" = "inode/directory" ]; then sz="$(ls -A -- "$name" 2>/dev/null | wc -l | tr -d " ")"; else sz="$(stat -c %s -- "$name" 2>/dev/null || echo 0)"; fi;'
            + ' tags="$(getfattr --only-values -n user.xdg.tags -- "$name" 2>/dev/null | tr "\\n\\t" "  ")";'
            + ' printf "%s\\t%s\\t%s\\t%s\\t%s\\n" "$(stat -c %Y -- "$name" 2>/dev/null || echo 0)" "$sz" "$mime" "$tags" "$name"; done',
            "sh", desk.folder]
        stdout: StdioCollector {
            onStreamFinished: {
                desk.things = text.split("\n").map(line => line.split("\t")).filter(parts => parts.length >= 5).map(parts => {
                    const name = parts.slice(4).join("\t");
                    const path = desk.folder + "/" + name;
                    const kind = parts[2];
                    const sz = Number(parts[1]) || 0;
                    const tags = Stacks.parseTagList(parts[3]);
                    return { name: name, path: path, kind: kind, modified: Number(parts[0]),
                        info: desk.formatItemInfo(sz, kind), tags: tags,
                        icon: FileKinds.iconFor(kind, path), spare: FileKinds.icon(kind) };
                });
                if (desk.awaited && desk.things.some(thing => thing.path === desk.awaited)) {
                    desk.chosen = [desk.awaited];
                    desk.awaited = "";
                } else {
                    desk.chosen = desk.chosen.filter(path => desk.things.some(thing => thing.path === path));
                }
            }
        }
        onExited: {
            if (again) {
                again = false;
                running = true;
            }
        }
    }

    // Live watch on ~/.config/ambrosia/files.conf for Finder Desktop settings
    // (Show Hard disks / External disks / Optical, Keep folders on top on Desktop).
    readonly property bool wantBlockDrives: Boolean(finderPrefs.hardDisks || finderPrefs.externalDisks || finderPrefs.optical)
    readonly property bool wantServerMounts: Boolean(finderPrefs.servers)

    FileView {
        id: filesConf
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ambrosia/files.conf"
        watchChanges: true
        printErrors: false
        onLoaded: {
            const raw = text();
            desk.finderPrefs = (raw && raw.length <= (1 << 20)) ? Stacks.parseFilesConf(raw) : desk.finderPrefs;
            if (desk.visible && desk.wantBlockDrives && !drivesProc.running)
                drivesProc.running = true;
            if (desk.visible && desk.wantServerMounts && !mountsProc.running)
                mountsProc.running = true;
        }
        onFileChanged: reload()
    }

    // Mounted network servers (/proc/mounts) when Finder "Connected servers" is enabled.
    Process {
        id: mountsProc
        running: false
        command: ["cat", "/proc/mounts"]
        stdout: StdioCollector {
            onStreamFinished: desk.rawMounts = text
        }
    }

    // Mounted external/removable/optical/root drives (shown at the top of the right column).
    Process {
        id: drivesProc
        running: desk.visible && desk.wantBlockDrives
        command: ["lsblk", "-J", "-o", "NAME,LABEL,MOUNTPOINT,MOUNTPOINTS,RM,HOTPLUG,TRAN,SIZE,TYPE"]
        stdout: StdioCollector {
            onStreamFinished: desk.rawLsblk = text
        }
    }
    Timer {
        id: drivesTimer
        interval: 8000
        repeat: true
        running: desk.visible && (desk.wantBlockDrives || desk.wantServerMounts)
        onTriggered: {
            if (desk.wantBlockDrives && !drivesProc.running) drivesProc.running = true;
            if (desk.wantServerMounts && !mountsProc.running) mountsProc.running = true;
        }
    }

    // The picture itself: a press lets go of what was chosen, a drag chooses
    // what it crosses, the right button asks for the desktop's menu.
    MouseArea {
        id: ground
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        property point from
        property var before: []
        property bool banding: false
        property bool hadSelection: false
        property bool dragged: false

        onPressed: mouse => {
            desk.renaming = "";
            hadSelection = desk.chosen.length > 0;
            dragged = false;
            const adding = mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.ShiftModifier);
            if (!adding)
                desk.chosen = [];
            if (mouse.button === Qt.RightButton) {
                desk.menuRequested(mouse.x, mouse.y);
                return;
            }
            from = Qt.point(mouse.x, mouse.y);
            before = desk.chosen;
            banding = true;
        }
        onPositionChanged: mouse => {
            if (!banding)
                return;
            if (!dragged && (Math.abs(mouse.x - from.x) >= 4 || Math.abs(mouse.y - from.y) >= 4))
                dragged = true;
            band.x = Math.min(from.x, mouse.x);
            band.y = Math.min(from.y, mouse.y);
            band.width = Math.abs(mouse.x - from.x);
            band.height = Math.abs(mouse.y - from.y);
            const crossed = [];
            for (let i = 0; i < desk.shown.length; i++) {
                const at = desk.place(i);
                if (at.x < band.x + band.width && at.x + desk.cellWidth > band.x
                        && at.y < band.y + band.height && at.y + desk.cellHeight > band.y)
                    crossed.push(desk.shown[i].path);
            }
            desk.chosen = before.filter(path => !crossed.includes(path)).concat(crossed);
        }
        onReleased: mouse => {
            const wasBanding = banding;
            banding = false;
            band.width = band.height = 0;
            if (desk.chosen.length > 0)
                desk.forceActiveFocus();
            else if (wasBanding && !dragged && !hadSelection && mouse.button === Qt.LeftButton)
                desk.wallpaperClicked();
        }
    }

    // Files dragged here from a window move into the folder (or are copied,
    // if that is what the drag asks for).
    DropArea {
        anchors.fill: parent
        keys: ["text/uri-list"]
        onDropped: drop => {
            if (!drop.hasUrls)
                return;
            const here = FileKinds.url(desk.folder) + "/";
            const urls = Array.from(drop.urls ?? [], url => url.toString())
                .filter(url => {
                    if (!url.startsWith("file://")) return false;
                    const trimmed = url.replace(/\/+$/, "");
                    return trimmed.slice(0, trimmed.lastIndexOf("/") + 1) !== here;
                });
            if (urls.length === 0)
                return;
            const copy = drop.proposedAction === Qt.CopyAction;
            drop.accept(copy ? Qt.CopyAction : Qt.MoveAction);
            Quickshell.execDetached(["kioclient", copy ? "copy" : "move", "--"].concat(urls).concat([here]));
        }
    }

    Repeater {
        model: desk.stableShown

        Item {
            id: thing

            required property int index
            required property var modelData
            readonly property bool picked: desk.chosen.includes(modelData.path)
            readonly property bool editing: desk.renaming === modelData.path
            readonly property bool isStack: Boolean(modelData.isStack)
            readonly property bool isDrive: Boolean(modelData.isDrive)
            readonly property bool picture: Settings.desktopShowPreview && !isStack && !isDrive && FileKinds.isPicture(modelData.kind)
            readonly property string infoText: isStack
                ? ((modelData.stackCount ?? 0) === 1 ? Tr.t("1 item") : Tr.fmt("%1 items", modelData.stackCount ?? 0))
                : (isDrive ? String(modelData.size ?? "") : String(modelData.info ?? ""))
            readonly property point at: desk.place(index)
            readonly property int icon: desk.iconSize

            x: at.x
            y: at.y
            width: desk.cellWidth
            height: desk.cellHeight
            Accessible.role: Accessible.ListItem
            Accessible.name: String(thing.modelData.name ?? "")
            Accessible.selected: thing.picked

            // macOS 26 selected icon halo: frosted translucent plate + subtle specular edge.
            Rectangle {
                anchors.centerIn: frame
                width: thing.icon + 2 * Theme.space.s1
                height: width
                radius: 10
                color: Theme.dark ? Qt.rgba(0, 0, 0, 0.28) : Qt.rgba(0, 0, 0, 0.14)
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.5 : 1
                border.color: (Theme.increaseContrast || Theme.showBorders)
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.55) : Qt.rgba(0, 0, 0, 0.42))
                    : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.14))
                visible: thing.picked
            }

            Item {
                id: frame
                x: desk.labelRight ? Theme.space.s1_5 : Math.round((parent.width - width) / 2)
                y: desk.labelRight ? Math.round((parent.height - height) / 2) : Theme.space.s1_5
                width: thing.icon
                height: thing.icon

                // Stacked fanned paper cards behind Desktop Stack icons.
                Repeater {
                    model: thing.isStack ? [
                        { rot: -7, dx: -3, dy: 2 },
                        { rot: 5, dx: 3, dy: 1 },
                    ] : []
                    Rectangle {
                        required property var modelData
                        anchors.centerIn: parent
                        anchors.horizontalCenterOffset: modelData.dx
                        anchors.verticalCenterOffset: modelData.dy
                        width: thing.icon - 8
                        height: thing.icon - 8
                        radius: 6
                        rotation: modelData.rot
                        color: Theme.dark ? "#d8383635" : "#e8f2f2f4"
                        border.width: 1
                        border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.14)
                    }
                }
                // A picture is shown as itself, inside a white edge.
                Rectangle {
                    anchors.centerIn: parent
                    width: art.paintedWidth + 2 * Theme.size.desktop.edge
                    height: art.paintedHeight + 2 * Theme.size.desktop.edge
                    color: "white"
                    visible: thing.picture && art.status === Image.Ready && art.source.toString() === thing.modelData.icon
                    layer.enabled: visible
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: Theme.color.shadow.panel.color
                        shadowOpacity: 0.35
                        shadowBlur: 0.4
                        shadowVerticalOffset: 1
                    }
                }
                Image {
                    id: art
                    readonly property int inset: thing.picture ? Theme.size.desktop.edge : 0
                    anchors.fill: parent
                    anchors.margins: inset
                    source: !Settings.desktopShowPreview && !thing.isStack && !thing.isDrive && FileKinds.isPicture(thing.modelData.kind)
                        ? (thing.modelData.spare || thing.modelData.icon)
                        : thing.modelData.icon
                    sourceSize: Qt.size(2 * thing.icon, 2 * thing.icon)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    // A picture that can't be read wears its kind's icon.
                    onStatusChanged: if (status === Image.Error && thing.modelData.spare) source = thing.modelData.spare
                }
                // Stack item count / expand-collapse pill badge.
                Rectangle {
                    visible: thing.isStack
                    anchors { right: parent.right; bottom: parent.bottom; rightMargin: -2; bottomMargin: -2 }
                    width: Math.max(18, stackBadge.implicitWidth + 8)
                    height: 16
                    radius: 8
                    color: thing.modelData.stackOpen ? Theme.accent.bg : Qt.rgba(0, 0, 0, 0.65)
                    border.width: 0.5
                    border.color: Qt.rgba(1, 1, 1, 0.35)
                    Label {
                        id: stackBadge
                        anchors.centerIn: parent
                        text: thing.modelData.stackOpen ? "▾" : String(thing.modelData.stackCount ?? "")
                        font.pixelSize: 10
                        font.weight: 700
                        color: "#ffffff"
                    }
                }
            }

            // Its name, on at most two lines with middle ellipsis (preserving
            // file extensions, as macOS Finder does): white on the picture, or
            // on the accent pill when chosen.
            Rectangle {
                x: desk.labelRight ? (name.x - Theme.space.s1 - 2) : Math.round((parent.width - width) / 2)
                y: name.y - 1.5
                width: Math.min(name.width, name.contentWidth) + 2 * Theme.space.s1 + 4
                height: name.contentHeight + 3
                radius: 5
                color: Theme.accent.bg
                visible: thing.picked && !thing.editing
            }
            Label {
                id: name
                visible: !thing.editing
                x: desk.labelRight ? (frame.x + frame.width + 8) : Theme.space.s1
                y: desk.labelRight
                    ? Math.round((parent.height - (contentHeight + (Settings.desktopShowItemInfo && thing.infoText !== "" ? 14 : 0))) / 2)
                    : (frame.y + frame.height + Theme.space.s1_5)
                width: desk.labelRight ? Math.max(48, parent.width - (frame.x + frame.width + 12)) : (parent.width - Theme.space.s2)
                horizontalAlignment: desk.labelRight ? Text.AlignLeft : Text.AlignHCenter
                verticalAlignment: Text.AlignTop
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                maximumLineCount: 2
                elide: Text.ElideRight
                lineHeight: Math.round(desk.textSize * 1.33)
                lineHeightMode: Text.FixedHeight
                text: desk.middleLabel((thing.modelData.isStack || thing.modelData.isDrive) ? Tr.t(thing.modelData.name) : thing.modelData.name, width)
                style: Theme.text.callout
                font.pixelSize: desk.textSize
                font.weight: Font.DemiBold
                color: thing.picked ? Theme.accent.fg : "white"
                layer.enabled: !thing.picked
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: "black"
                    shadowOpacity: 0.72
                    shadowBlur: 0.45
                    shadowVerticalOffset: 1
                    blurMax: 12
                }
            }
            Label {
                visible: Settings.desktopShowItemInfo && !thing.editing && thing.infoText !== ""
                x: desk.labelRight ? name.x : Theme.space.s1
                y: name.y + name.contentHeight + 1
                width: name.width
                horizontalAlignment: desk.labelRight ? Text.AlignLeft : Text.AlignHCenter
                elide: Text.ElideRight
                maximumLineCount: 1
                text: thing.infoText
                font.pixelSize: Math.max(9, desk.textSize - 2)
                font.weight: 500
                color: Qt.rgba(0.68, 0.86, 1.0, 0.92)
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: "black"
                    shadowOpacity: 0.8
                    shadowBlur: 0.4
                    shadowVerticalOffset: 1
                }
            }

            // Colored Finder tag dots above the filename (only shown when item has user.xdg.tags).
            Row {
                visible: !thing.editing && Array.isArray(thing.modelData.tags) && thing.modelData.tags.length > 0
                x: desk.labelRight ? name.x : Math.round((parent.width - width) / 2)
                y: desk.labelRight ? Math.max(2, name.y - 8) : (frame.y + frame.height - 4)
                spacing: -2
                z: 4
                Repeater {
                    model: Array.isArray(thing.modelData.tags) ? thing.modelData.tags.slice(0, 3) : []
                    Rectangle {
                        required property string modelData
                        width: 8
                        height: 8
                        radius: 4
                        color: Stacks.tagColor(modelData)
                        border.width: 1
                        border.color: "#ffffff"
                    }
                }
            }

            // Inline macOS Finder rename box (Return on selected icon).
            Rectangle {
                visible: thing.editing
                anchors.horizontalCenter: parent.horizontalCenter
                y: frame.y + frame.height + Theme.space.s1_5 - 2
                width: parent.width - 4
                height: Theme.text.callout.line + 6
                radius: 5
                color: Theme.dark ? "#181818" : "#ffffff"

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -2.5
                    radius: 7.5
                    color: "transparent"
                    border.width: 2.5
                    border.color: Theme.accentName === "blue"
                        ? (Theme.dark ? "#2c6f9d" : "#97b7fb")
                        : Qt.alpha(Theme.accent.bg, Theme.dark ? 0.55 : 0.42)
                }

                TextInput {
                    id: renameInput
                    anchors { fill: parent; leftMargin: 4; rightMargin: 4 }
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    font.family: Theme.uiFont
                    font.pixelSize: Theme.text.callout.size
                    font.weight: 500
                    color: Theme.color.label.primary
                    selectionColor: Theme.textHighlight
                    selectedTextColor: Theme.color.label.primary
                    selectByMouse: true
                    clip: true
                    focus: thing.editing
                    Accessible.role: Accessible.EditableText
                    Accessible.name: Tr.fmt("Rename %1", thing.modelData.name)

                    onVisibleChanged: {
                        if (!visible) return;
                        text = thing.modelData.name;
                        forceActiveFocus();
                        const dot = text.lastIndexOf(".");
                        if (dot > 0 && thing.modelData.kind !== "inode/directory")
                            select(0, dot);
                        else
                            selectAll();
                    }
                    onAccepted: desk.commitRename(thing.modelData.path, text)
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } desk.renaming = ""; }
                    Keys.onPressed: (event) => {
                        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                            desk.renaming = "";
                            event.accepted = true;
                        }
                    }
                    onActiveFocusChanged: {
                        if (!activeFocus && thing.editing)
                            desk.commitRename(thing.modelData.path, text);
                    }
                }
            }

            // What a drag carries away: the chosen things' URLs (when Sort By is active),
            // or repositions freely on the desktop when Sort By is None.
            Item {
                id: carried
                Drag.active: Settings.desktopSort !== "none" && area.drag.active
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.MoveAction | Qt.CopyAction | Qt.LinkAction
                Drag.mimeData: ({ "text/uri-list": desk.urls().join("\r\n") })
                Drag.hotSpot.x: thing.width / 2
                Drag.hotSpot.y: thing.icon / 2
                Drag.onDragFinished: {
                    x = 0;
                    y = 0;
                }
            }

            MouseArea {
                id: area
                anchors.fill: parent
                enabled: !thing.editing
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                drag.target: (pressedButtons & Qt.LeftButton)
                    ? (Settings.desktopSort === "none" ? thing : carried) : null
                // Chosen already: a plain click narrows the choice to it when
                // let go, so that several can be dragged together.
                property bool narrow: false
                property bool movedFree: false
                Connections {
                    target: area.drag
                    function onActiveChanged() {
                        desk.draggingIcon = area.drag.active;
                    }
                }
                Component.onDestruction: if (area.drag.active) desk.draggingIcon = false

                onPressed: mouse => {
                    if (thing.isStack) {
                        if (mouse.button === Qt.LeftButton)
                            desk.toggleStack(thing.modelData.stackCategory);
                        return;
                    }
                    const adding = mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.ShiftModifier);
                    narrow = false;
                    movedFree = false;
                    if (mouse.button === Qt.RightButton) {
                        if (!thing.picked)
                            desk.choose(thing.modelData.path, false);
                        const at = thing.mapToItem(desk, mouse.x, mouse.y);
                        Popups.openMenu(desk.screen ?? Quickshell.screens[0], "desktop", () => desk.thingMenu(),
                            at.x, at.y - Settings.menuBarHeight);
                        return;
                    }
                    if (adding)
                        desk.choose(thing.modelData.path, true);
                    else if (thing.picked)
                        narrow = true;
                    else
                        desk.choose(thing.modelData.path, false);
                    if (Settings.desktopSort !== "none")
                        thing.grabToImage(result => carried.Drag.imageSource = result.url);
                }
                onPositionChanged: {
                    if (Settings.desktopSort === "none" && drag.active)
                        movedFree = true;
                }
                onReleased: {
                    if (movedFree && Settings.desktopSort === "none") {
                        desk.setCustomPosition(thing.modelData.name, thing.x, thing.y);
                        movedFree = false;
                        return;
                    }
                    if (narrow && !drag.active)
                        desk.choose(thing.modelData.path, false);
                }
                onDoubleClicked: mouse => {
                    if (mouse.button === Qt.LeftButton)
                        desk.open();
                }
            }
        }
    }

    // The rectangle a drag over the picture draws (macOS Finder translucent marquee).
    Rectangle {
        id: band
        visible: ground.banding && (width > 2 || height > 2)
        radius: 2
        color: Qt.rgba(1, 1, 1, 0.14)
        border.color: Qt.rgba(1, 1, 1, 0.55)
        border.width: 1
    }
}
