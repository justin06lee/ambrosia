import Quickshell
import Quickshell.Io
import QtQuick
import Ambrosia

// A Dock stack open on the Overlay: what Downloads shows when clicked.
// Switches cleanly between macOS 26's curved Fan view (StackFan), Grid
// view (StackGrid), and List view (StackList) according to Settings.stackView
// ("fan", "grid", "list", or "automatic": Fan for <= 9 items, Grid for > 9).
// Sorts by Settings.stackSort ("date", "name", or "kind"), supports drag-out
// and right-click actions.
Item {
    id: stack

    // Popups.stack: { folder, edge, x, y }.
    property var request: null
    property var navStack: []
    property var items: []
    property bool loading: false
    property int selectedIndex: -1
    property string typeBuffer: ""

    readonly property string currentFolder: navStack.length > 0 ? navStack[navStack.length - 1] : (request?.folder ?? "")
    readonly property string folderName: {
        const parts = currentFolder.split("/").filter(Boolean);
        return parts.length > 0 ? parts[parts.length - 1] : "Folder";
    }
    readonly property bool canGoBack: navStack.length > 0
    readonly property string edge: request?.edge ?? "bottom"
    readonly property bool useList: Settings.stackView === "list"
    readonly property bool useFan: !useList && navStack.length === 0 && (Settings.stackView === "fan"
        || (Settings.stackView === "automatic" && items.length <= 9))
    readonly property int visibleCount: useFan ? Math.min(items.length, fanView.maxShown) : items.length
    readonly property real anchorX: useFan ? fanView.anchorX : width / 2
    readonly property Region gridBlurArea: Region { item: gridView; radius: 22 }
    readonly property Region listBlurArea: Region { item: listView; radius: 16 }
    readonly property Region blurArea: useFan ? null : (useList ? listBlurArea : gridBlurArea)

    implicitWidth: useFan ? fanView.implicitWidth : (useList ? listView.implicitWidth : gridView.implicitWidth)
    implicitHeight: useFan ? fanView.implicitHeight : (useList ? listView.implicitHeight : gridView.implicitHeight)

    Timer {
        id: typeReset
        interval: 700
        onTriggered: stack.typeBuffer = ""
    }
    Timer {
        id: rereadTimer
        interval: 350
        onTriggered: if (stack.visible) stack.readFolder()
    }

    function readFolder() {
        selectedIndex = -1;
        typeBuffer = "";
        if (!visible || !currentFolder) return;
        items = [];
        loading = true;
        if (list.running) {
            list.pendingReload = true;
        } else {
            list.requestFolder = currentFolder;
            list.running = true;
        }
    }
    function read() {
        navStack = [];
        readFolder();
    }
    function goBack() {
        if (navStack.length === 0) return false;
        navStack = navStack.slice(0, navStack.length - 1);
        readFolder();
        return true;
    }
    onVisibleChanged: read()
    onRequestChanged: read()

    Connections {
        target: Settings
        function onStackSortChanged() {
            if (stack.visible) stack.readFolder();
        }
    }

    function selectIndex(idx) {
        if (visibleCount <= 0) {
            selectedIndex = -1;
            return;
        }
        selectedIndex = Math.max(0, Math.min(visibleCount - 1, idx));
        if (useList) listView.ensureVisible(selectedIndex);
        else if (!useFan) gridView.ensureVisible(selectedIndex);
    }
    function move(dx, dy) {
        if (useList && dx < 0 && canGoBack) {
            goBack();
            return;
        }
        if (visibleCount <= 0) return;
        if (useFan) {
            // Fan rises upward from index 0 (closest to Dock) to visibleCount - 1.
            const step = dy !== 0 ? -dy : dx;
            if (selectedIndex < 0) selectIndex(step >= 0 ? 0 : visibleCount - 1);
            else selectIndex(selectedIndex + step);
            return;
        }
        if (useList) {
            if (dx > 0) {
                if (selectedIndex >= 0 && items[selectedIndex]?.kind === "inode/directory")
                    openItem(selectedIndex, false);
                return;
            }
            if (dy !== 0) {
                if (selectedIndex < 0) selectIndex(dy > 0 ? 0 : visibleCount - 1);
                else selectIndex(selectedIndex + dy);
            }
            return;
        }
        const cols = gridView.columns;
        if (selectedIndex < 0) {
            selectIndex(0);
            return;
        }
        selectIndex(selectedIndex + dx + dy * cols);
    }
    function jump(toStart) {
        if (visibleCount <= 0) return;
        if (useFan) selectIndex(toStart ? visibleCount - 1 : 0);
        else selectIndex(toStart ? 0 : visibleCount - 1);
    }
    function typeAhead(ch) {
        if (visibleCount <= 0) return;
        const c = String(ch ?? "").trim().toLowerCase();
        if (!c) return;
        const next = typeReset.running ? (typeBuffer + c) : c;
        typeBuffer = next;
        typeReset.restart();
        const find = (prefix, start) => {
            for (let i = 0; i < visibleCount; i++) {
                const idx = (start + i) % visibleCount;
                const name = String(items[idx]?.name ?? "").toLowerCase();
                if (name.startsWith(prefix)) return idx;
            }
            return -1;
        };
        const start = selectedIndex >= 0 ? (selectedIndex + (next.length === 1 ? 1 : 0)) % visibleCount : 0;
        let hit = find(next, start);
        if (hit < 0 && next.length > 1) {
            typeBuffer = c;
            hit = find(c, (selectedIndex + 1) % visibleCount);
        }
        if (hit >= 0) selectIndex(hit);
    }

    function openItem(index, revealOnly) {
        const item = items[index];
        if (!item) return;
        if (revealOnly) {
            Popups.close();
            Session.reveal(item.path);
            return;
        }
        if (!useFan && item.kind === "inode/directory") {
            navStack = navStack.concat([item.path]);
            readFolder();
            return;
        }
        Popups.close();
        Session.open(item.path);
    }
    function openSelected() {
        if (selectedIndex >= 0 && selectedIndex < visibleCount)
            openItem(selectedIndex, false);
    }
    function quickLookSelected() {
        const item = selectedIndex >= 0 ? items[selectedIndex] : null;
        if (!item) return;
        Popups.close();
        Session.quickLook(item.path);
    }
    function copySelected(asPathname) {
        const item = selectedIndex >= 0 ? items[selectedIndex] : null;
        if (!item) return;
        Popups.close();
        if (asPathname) Session.copyText(item.path);
        else Session.copyFiles([item.path]);
    }
    function infoSelected() {
        const item = selectedIndex >= 0 ? items[selectedIndex] : null;
        if (!item) return;
        Popups.close();
        Session.info([item.path]);
    }
    function revealSelected() {
        const item = selectedIndex >= 0 ? items[selectedIndex] : null;
        if (!item) return;
        Popups.close();
        Session.reveal(item.path);
    }
    function trashSelected() {
        const item = selectedIndex >= 0 ? items[selectedIndex] : null;
        if (!item) return;
        Popups.close();
        Session.trash([FileKinds.url(item.path)]);
    }
    function duplicateSelected() {
        const item = selectedIndex >= 0 ? items[selectedIndex] : null;
        if (!item) return;
        duplicateItem(item.path);
    }
    function deleteSelectedImmediately() {
        const item = selectedIndex >= 0 ? items[selectedIndex] : null;
        if (!item) return;
        deleteItemImmediately(item.path, item.name);
    }
    function openFolder() {
        const folder = currentFolder;
        Popups.close();
        if (folder) Session.open(folder);
    }
    function duplicateItem(path) {
        if (!path || path === "/" || path.includes("\0")) return;
        Quickshell.execDetached(["sh", "-c",
            'src="$1"; dir=$(dirname -- "$src"); base=$(basename -- "$src");'
            + ' if [ ! -d "$src" ]; then case "$base" in ?*.*) stem="${base%.*}"; ext=".${base##*.}";; *) stem="$base"; ext="";; esac; else stem="$base"; ext=""; fi;'
            + ' dst="$dir/${stem} copy${ext}"; n=2;'
            + ' while { [ -e "$dst" ] || [ -L "$dst" ]; } && [ "$n" -lt 10000 ]; do dst="$dir/${stem} copy $n${ext}"; n=$((n + 1)); done;'
            + ' if [ -e "$dst" ] || [ -L "$dst" ]; then exit 1; fi;'
            + ' cp -a -- "$src" "$dst"',
            "sh", path]);
        rereadTimer.restart();
    }
    function compressItem(path) {
        if (!path || path === "/" || path.includes("\0")) return;
        Quickshell.execDetached(["python3", "-c",
            'import os, sys, zipfile\n'
            + 'p = sys.argv[1]; d = os.path.dirname(p.rstrip("/")); b = os.path.basename(p.rstrip("/"))\n'
            + 'stem = os.path.splitext(b)[0] if os.path.isfile(p) else b\n'
            + 'base = stem or "Archive"; out = os.path.join(d, base + ".zip"); n = 2\n'
            + 'while os.path.lexists(out) and n < 10000: out = os.path.join(d, f"{base} {n}.zip"); n += 1\n'
            + 'if os.path.lexists(out): raise SystemExit(1)\n'
            + 'tmp = os.path.join(d, f".{os.path.basename(out)}.{os.getpid()}.tmp")\n'
            + 'try:\n'
            + '    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as zf:\n'
            + '        if os.path.isdir(p) and not os.path.islink(p):\n'
            + '            for dp, dns, fns in os.walk(p):\n'
            + '                dns[:] = [sub for sub in dns if not os.path.islink(os.path.join(dp, sub))]\n'
            + '                rel = os.path.relpath(dp, d)\n'
            + '                added = False\n'
            + '                for fn in fns:\n'
            + '                    fp = os.path.join(dp, fn)\n'
            + '                    if not os.path.islink(fp) and os.path.isfile(fp):\n'
            + '                        zf.write(fp, os.path.join(rel, fn)); added = True\n'
            + '                if not added: zf.writestr(rel + "/", "")\n'
            + '        elif not os.path.islink(p) and os.path.isfile(p): zf.write(p, b)\n'
            + '    os.replace(tmp, out)\n'
            + 'except Exception:\n'
            + '    try:\n'
            + '        if os.path.lexists(tmp): os.remove(tmp)\n'
            + '    except OSError: pass\n'
            + '    raise\n',
            path]);
        if (Settings.uiSoundEffects) Session.sound("complete");
        rereadTimer.restart();
    }
    function deleteItemImmediately(path, name) {
        const base = String(currentFolder ?? "").replace(/\/+$/, "");
        if (!path || path === "/" || !base || path.includes("\0") || path.includes("/../") || path.endsWith("/..") || !path.startsWith(base + "/")) return;
        const scr = Popups.screen ?? (Quickshell.screens && Quickshell.screens.length > 0 ? Quickshell.screens[0] : null);
        if (!scr) return;
        Popups.confirm(scr, {
            title: Tr.fmt("Are you sure you want to delete “%1”?", name),
            text: Tr.t("This item will be deleted immediately. You can’t undo this action."),
            accept: Tr.t("Delete"),
            action: () => {
                Quickshell.execDetached(["rm", "-rf", "--", path]);
                if (Settings.uiSoundEffects) Session.sound("trash-empty");
                rereadTimer.restart();
            }
        });
    }
    function showItemMenu(index, gx, gy) {
        const item = items[index];
        if (!item) return;
        selectedIndex = index;
        const p = item.path;
        const itemName = item.name;
        const mime = String(item.kind || "");
        const isDir = mime === "inode/directory";
        const isImg = mime.startsWith("image/");
        const isPdf = mime === "application/pdf";
        const openWithRows = FileKinds.openWithEntries(p, mime);
        const scr = Popups.screen ?? (Quickshell.screens && Quickshell.screens.length > 0 ? Quickshell.screens[0] : null);
        if (!scr) return;
        Popups.openMenu(scr, "stack-item", () => {
            const alt = Popups.optionHeld;
            const entries = [];
            if (isDir) {
                entries.push({ text: Tr.t("Browse in Stack"), action: () => { stack.navStack = stack.navStack.concat([p]); stack.readFolder(); } });
                entries.push({ text: Tr.t("Open in Files"), action: () => Session.open(p) });
                entries.push({ text: Tr.t("New Terminal at Folder"), action: () => Session.openTerminal(p) });
            } else {
                entries.push({ text: Tr.t("Open"), action: () => Session.open(p) });
            }
            if (openWithRows.length > 0)
                entries.push({ text: Tr.t("Open With"), submenu: () => openWithRows });
            if (isImg)
                entries.push({ text: Tr.t("Set Desktop Picture"), action: () => FileKinds.setDesktopPicture(p) });
            if (isImg || isPdf)
                entries.push({ text: Tr.t("Markup in Preview"), action: () => Session.run(["ambrosia-preview", "--markup", "--", p]) });
            entries.push({ text: Tr.t("Quick Look"), shortcut: "Space", action: () => Session.quickLook(p) });
            entries.push({ separator: true });
            entries.push({ text: Tr.t("Get Info"), shortcut: "⌘I", action: () => Session.info([p]) });
            entries.push({ text: Tr.fmt("Compress “%1”", itemName), action: () => stack.compressItem(p) });
            entries.push({ text: Tr.t("Duplicate"), shortcut: "⌘D", action: () => stack.duplicateItem(p) });
            entries.push(alt
                ? { text: Tr.t("Copy as Pathname"), shortcut: "⌥⌘C", action: () => Session.copyText(p) }
                : { text: Tr.t("Copy"), shortcut: "⌘C", action: () => Session.copyFiles([p]) });
            entries.push({ text: Tr.t("Share"), submenu: () => FileKinds.shareEntries(p, mime, () => Session.copyText(p)) });
            const qaRows = FileKinds.quickActionEntries([p], mime, () => rereadTimer.restart());
            if (qaRows.length > 0)
                entries.push({ text: Tr.t("Quick Actions"), submenu: () => qaRows });
            entries.push({ separator: true });
            entries.push({ text: Tr.t("Show in Files"), shortcut: "⌘R", action: () => Session.reveal(p) });
            entries.push({ separator: true });
            entries.push(alt
                ? { text: Tr.t("Delete Immediately…"), shortcut: "⌥⌘⌫", action: () => stack.deleteItemImmediately(p, itemName) }
                : { text: Tr.t("Move to Trash"), shortcut: "⌘⌫", action: () => { Session.trash([FileKinds.url(p)]); rereadTimer.restart(); } });
            return entries;
        }, gx, gy);
    }

    StackFan {
        id: fanView
        visible: stack.useFan
        items: stack.items
        loading: stack.loading
        edge: stack.edge
        folderName: stack.folderName
        selectedIndex: stack.selectedIndex
        onHovered: index => stack.selectedIndex = index
        onOpened: (index, revealOnly) => stack.openItem(index, revealOnly)
        onFolderOpened: stack.openFolder()
        onItemMenuRequested: (index, gx, gy) => stack.showItemMenu(index, gx, gy)
    }

    StackGrid {
        id: gridView
        visible: !stack.useFan && !stack.useList
        items: stack.items
        loading: stack.loading
        folderName: stack.folderName
        canGoBack: stack.canGoBack
        selectedIndex: stack.selectedIndex
        onHovered: index => stack.selectedIndex = index
        onOpened: (index, revealOnly) => stack.openItem(index, revealOnly)
        onBackRequested: stack.goBack()
        onFolderOpened: stack.openFolder()
        onItemMenuRequested: (index, gx, gy) => stack.showItemMenu(index, gx, gy)
    }

    StackList {
        id: listView
        visible: stack.useList
        items: stack.items
        loading: stack.loading
        folderName: stack.folderName
        canGoBack: stack.canGoBack
        selectedIndex: stack.selectedIndex
        onHovered: index => stack.selectedIndex = index
        onOpened: (index, revealOnly) => stack.openItem(index, revealOnly)
        onBackRequested: stack.goBack()
        onFolderOpened: stack.openFolder()
        onItemMenuRequested: (index, gx, gy) => stack.showItemMenu(index, gx, gy)
    }

    // A line a thing: its kind, a tab, its name.
    // Supports all 5 macOS Dock Stack sort orders: name, date (Date Added / ctime),
    // modified (mtime), created (btime with mtime fallback), and kind (MIME + name).
    Process {
        id: list
        property string requestFolder: ""
        property bool pendingReload: false
        command: ["sh", "-c",
            'cd "$1" 2>/dev/null || exit 0;'
            + ' case "$3" in'
            + '   name|kind) ls -1 | head -n "$2";;'
            + '   modified) ls -t | head -n "$2";;'
            + '   created) for f in *; do [ -e "$f" ] || [ -L "$f" ] || continue;'
            + '     t=$(stat -c "%W" -- "$f" 2>/dev/null);'
            + '     [ -z "$t" ] || [ "$t" -le 0 ] 2>/dev/null && t=$(stat -c "%Y" -- "$f" 2>/dev/null || echo 0);'
            + '     printf "%012d\\t%s\\n" "$t" "$f"; done | sort -r | head -n "$2" | cut -f2-;;'
            + '   *) ls -tc | head -n "$2";;'
            + ' esac'
            + ' | while IFS= read -r name; do [ -e "$name" ] || [ -L "$name" ] || continue;'
            + ' printf "%s\\t%s\\n" "$(file -b --mime-type -- "$name")" "$name"; done',
            "sh", requestFolder || stack.currentFolder, String(Theme.size.stack.newest), Settings.stackSort]
        stdout: StdioCollector {
            onStreamFinished: {
                if (list.requestFolder !== stack.currentFolder) return;
                const folder = list.requestFolder.replace(/\/+$/, "");
                const parsed = text.split("\n").filter(line => line.includes("\t")).map(line => {
                    const tab = line.indexOf("\t");
                    const name = line.slice(tab + 1);
                    const kind = line.slice(0, tab);
                    if (!name || name === "." || name === ".." || name.includes("/") || name.includes("\0")) return null;
                    const path = folder + "/" + name;
                    return { name: name, path: path, kind: kind, url: FileKinds.url(path),
                        icon: FileKinds.iconFor(kind, path), spare: FileKinds.icon(kind, path) };
                }).filter(Boolean);
                if (Settings.stackSort === "kind")
                    parsed.sort((a, b) => a.kind.localeCompare(b.kind) || a.name.localeCompare(b.name));
                stack.items = parsed;
                stack.loading = false;
            }
        }
        onExited: {
            if (pendingReload) {
                pendingReload = false;
                if (stack.visible && stack.currentFolder) {
                    requestFolder = stack.currentFolder;
                    running = true;
                }
            }
        }
    }
}
