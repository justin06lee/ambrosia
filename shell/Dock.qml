import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Qt.labs.folderlistmodel
import Ambrosia
import "icons.js" as Icons

// The Dock: pinned apps, then the others that have windows, then Downloads
// and the Trash, which shows full while the trash has anything in it and
// takes files dropped on it. A dot marks running apps. Click to open or bring forward;
// right-click for New Window, Keep in Dock and Quit. Windows maximize clear of
// it. Its size, magnification, side of the screen, hiding, bouncing and dots
// are Settings'. The window is deeper than the Dock to make room for the name
// tooltip and magnified icons, but only the Dock itself takes clicks.
PanelWindow {
    id: dock

    readonly property int preferredIcon: Math.max(16, Math.min(128, Settings.dockSize || 52))
    readonly property int totalDockSlots: appCount + minCount + folderCount + 2
    // Auto-shrink icons to fit narrow screens (e.g. 1366x768 or 1.5x scale)
    // just like macOS, so the Dock never clips off screen edges.
    readonly property int icon: {
        const pref = preferredIcon;
        const avail = length - 16;
        if (avail <= 0 || totalDockSlots <= 0)
            return pref;
        const baseProp = pref / Theme.size.dock.icon;
        const need = totalDockSlots * (pref + Math.round(Theme.size.dock.gap * baseProp))
            + dividerSlot + 2 * Math.round(18 * baseProp)
            + (lineSlot >= 0 ? dividerSlot + Math.round(Theme.size.dock.gap * baseProp) : 0);
        if (need <= avail)
            return pref;
        return Math.max(16, Math.floor(pref * (avail / need)));
    }
    // Padding, gaps and corners keep their proportion to the icons.
    readonly property real proportion: icon / Theme.size.dock.icon
    readonly property int pad: Math.round((Theme.size.dock.padding + 1) * proportion)
    // macOS 27.3 Golden Gate measured Dock padding at 52pt tile: 18pt left/right end pad, 17pt top/bottom.
    readonly property int endPad: Math.round(18 * proportion)
    readonly property int gap: Math.round(Theme.size.dock.gap * proportion)
    // macOS 27.3 Golden Gate measured Dock corner radius (27pt at 86pt thickness -> continuous turn-in).
    readonly property real corner: 27 * proportion
    // macOS 27.3 Golden Gate measured bottom screen margin: 5.5pt (11px @ 2x; rounded 5pt integer).
    readonly property int margin: 5
    readonly property int thickness: icon + 2 * pad
    // macOS 27.3 Dock separator: 72/100 of Dock thickness, soft translucent cut-glass divider.
    readonly property int dividerLength: thickness - Math.round(24 * proportion)
    readonly property int dividerSlot: 9
    readonly property color dividerColor: Theme.increaseContrast
        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.56) : Qt.rgba(0, 0, 0, 0.48))
        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.25) : Qt.rgba(0, 0, 0, 0.14))

    readonly property string side: Settings.dockPosition
    readonly property bool vertical: side !== "bottom"
    // The room for a magnified icon and, past it, the name tooltip.
    readonly property real swell: Settings.dockMagnification
    readonly property int swellRoom: Math.ceil(swell * icon)
    readonly property int tipRoom: vertical ? 240 : 40
    readonly property real length: vertical ? height : width

    anchors { bottom: true; top: vertical; left: side !== "right"; right: side !== "left" }
    implicitHeight: vertical ? 0 : thickness + margin + swellRoom + tipRoom
    implicitWidth: vertical ? thickness + margin + swellRoom + tipRoom : 0
    exclusiveZone: Settings.dockAutohide ? 0 : thickness + margin
    color: "transparent"
    // Over a full-screen window the Dock is away and comes back at the
    // screen's edge, as a Mac's: on the layer above such a window then.
    readonly property bool overFull: Apps.fullScreenOn(dock.screen)
    readonly property bool hides: Settings.dockAutohide || overFull
    WlrLayershell.layer: overFull ? WlrLayer.Overlay : WlrLayer.Top
    // KWin reads a layer surface's kind from its namespace: "dock" makes
    // this a panel, which is how the Genie knows which way to pour a window
    // (without it, a Dock at a side got a window poured downwards).
    WlrLayershell.namespace: "dock"
    mask: Region { item: dock.asleep ? edge : hit }
    BackgroundEffect.blurRegion: Region { item: body; radius: dock.corner }

    // Hidden, the Dock is off the edge, and reaching the edge brings it back.
    property int activeDrops: 0
    readonly property bool awake: !hides || hover.hovered || Popups.menuOpen || Popups.kind === "stack"
        || dropArea.containsDrag || dlDrop.containsDrag || activeDrops > 0 || dragWake.running
    property bool asleep: false
    property real slide: asleep ? thickness + margin : 0
    Behavior on slide { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base; easing.type: Easing.InOutQuad } }
    onAwakeChanged: {
        if (awake) {
            sleepSoon.stop();
            asleep = false;
        } else {
            sleepSoon.restart();
        }
    }
    Component.onCompleted: asleep = !awake
    Timer {
        id: sleepSoon
        interval: 350
        onTriggered: dock.asleep = true
    }
    // A drag reaching the edge brings it back for long enough to reach the Trash.
    Timer {
        id: dragWake
        interval: 3000
    }

    HoverHandler {
        id: hover
        // Where the pointer is along the Dock, in the window.
        property real along: 0
        onPointChanged: along = dock.vertical ? point.position.y : point.position.x
    }

    // Where each icon's middle sits at rest, in the window; the pointer's
    // distance from there is what magnifies it, so that the Dock's growing
    // doesn't feed back into it. An icon past the apps is past the separator.
    readonly property int appCount: appRepeater.count
    readonly property var minimizedList: Settings.dockMinimizeToApp ? [] : (Apps.minimizedWindows ?? [])
    readonly property int minCount: minimizedList.length
    readonly property var pinnedFolders: Array.from(Settings.dockFolders ?? []).filter(p => p && p !== dock.downloadsDir)
    readonly property int folderCount: pinnedFolders.length
    // The apps that aren't kept come after a line of their own, as a Mac's
    // recent apps do (Apps.recents, and whatever else is open): the row
    // that line stands before, or -1 with none to show or the setting off.
    readonly property int lineSlot: Settings.dockRecents && Apps.keptRows > 0 && Apps.keptRows < appCount
        ? Apps.keptRows : -1
    readonly property real restLength: (appCount + minCount + folderCount + 2) * (icon + gap) + dividerSlot + 2 * endPad + (lineSlot >= 0 ? dividerSlot + gap : 0)
    function restMiddle(slot) {
        return (length - restLength) / 2 + endPad + slot * (icon + gap) + icon / 2
            + (lineSlot >= 0 && slot >= lineSlot ? dividerSlot + gap : 0) + (slot >= appCount ? dividerSlot + gap : 0);
    }

    // An app dragged along the Dock, as on a Mac: the slot it came from,
    // the one it would land in (the others make room), and whether it's been
    // pulled out far enough to come off. Dropped in a new place it's kept
    // there (a running or recent app's tile becomes a pin); a pin pulled
    // out is removed, and so is a recent app that isn't open. The pins are
    // saved in order in Settings.dock.
    property int dragFrom: -1
    property int dragTo: -1
    property bool dragOut: false
    readonly property real step: icon + gap
    function dragShift(slot) {
        if (dragFrom < 0 || slot === dragFrom) return 0;
        if (dragOut) return slot > dragFrom ? -step : 0;
        if (slot > dragFrom && slot <= dragTo) return -step;
        if (slot < dragFrom && slot >= dragTo) return step;
        return 0;
    }
    function dropApp() {
        const from = dragFrom, to = dragTo, out = dragOut;
        dragFrom = dragTo = -1;
        dragOut = false;
        const ids = [];
        for (let row = 0; row < appCount; row++) ids.push(appRepeater.itemAt(row)?.appId ?? "");
        if (from < 0 || from >= ids.length) return;
        const id = ids[from];
        if (!id) return;
        if (out) {
            if (Apps.isPinned(id)) Apps.unpin(id);
            else Apps.forget(id);
            return;
        }
        if (to === from || to < 0 || to >= ids.length) return;
        ids.splice(to, 0, ids.splice(from, 1)[0]);
        const order = ids.filter(each => each === id || Apps.isPinned(each));
        // Pins not on show (their app isn't installed) keep their place at the end.
        const saved = Array.from(Settings.dock ?? []);
        Settings.dock = order.concat(saved.filter(each => !order.includes(each)));
    }

    // Icons drawn on a whole Dock tile, as macOS draws its own (the Trash,
    // and every app icon of ours: the theme says which names those are), are
    // shown that much bigger than the icon size: an app icon's body is 208/256
    // of the tile canvas.
    readonly property real tileArt: 256 / 208
    readonly property var tileIcons: Theme.tileIcons

    // What's in the trash, watched, so the Trash fills and empties with it.
    // The folder is made first, so there's one to watch.
    readonly property string trashDir: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/Trash/files"
    property bool trashWatched: false
    readonly property bool trashFull: trashWatched && trashFiles.count > 0
    FolderListModel {
        id: trashFiles
        showHidden: true
        showDirs: true
        showDotAndDotDot: false
        sortField: FolderListModel.Unsorted
    }
    Process {
        running: true
        command: ["mkdir", "-p", "--", dock.trashDir]
        onExited: {
            trashFiles.folder = FileKinds.url(dock.trashDir);
            dock.trashWatched = true;
        }
    }

    // What's in ~/Downloads, newest first, so the Dock's Downloads stack icon
    // shows the newest file's icon / fanned stack (or folder-download when empty),
    // matching macOS 26's Downloads Stack instead of a generic glyph tile.
    readonly property string downloadsDir: Quickshell.env("HOME") + "/Downloads"
    readonly property int stackSortField: Settings.stackSort === "name" ? FolderListModel.Name
        : Settings.stackSort === "kind" ? FolderListModel.Type : FolderListModel.Time
    FolderListModel {
        id: downloadsFiles
        folder: FileKinds.url(dock.downloadsDir)
        showHidden: false
        showDirs: true
        showDotAndDotDot: false
        sortField: dock.stackSortField
        sortReversed: false
    }
    function stackIconFor(name, path, isDir) {
        if (isDir) return Quickshell.iconPath("folder", "inode-directory");
        const lower = String(name || "").toLowerCase();
        const dot = lower.lastIndexOf(".");
        const ext = dot > 0 ? lower.slice(dot + 1) : "";
        if (["png", "jpg", "jpeg", "webp", "gif", "bmp", "svg"].includes(ext))
            return FileKinds.url(path);
        const byExt = {
            pdf: "application-pdf",
            zip: "application-zip", tar: "application-x-tar", gz: "application-gzip", xz: "application-x-xz",
            txt: "text-plain", md: "text-markdown", rtf: "text-rtf",
            html: "text-html", css: "text-css", js: "text-javascript", ts: "text-x-typescript",
            py: "text-x-python", json: "application-json",
            mp3: "audio-mpeg", wav: "audio-x-wav", flac: "audio-flac",
            mp4: "video-mp4", mov: "video-quicktime", mkv: "video-x-matroska",
        };
        const iconName = ext && Object.prototype.hasOwnProperty.call(byExt, ext) ? byExt[ext] : "text-x-generic";
        return Quickshell.iconPath(iconName, "text-x-generic");
    }
    function folderNameFor(path) {
        const clean = String(path || "").replace(/\/+$/, "");
        if (!clean) return "Folder";
        const home = Quickshell.env("HOME") || "";
        if (clean === home) return "Home";
        return clean.slice(clean.lastIndexOf("/") + 1) || "Folder";
    }
    function folderIconFor(path) {
        const clean = String(path || "").replace(/\/+$/, "");
        const home = Quickshell.env("HOME") || "";
        if (clean === home) return Quickshell.iconPath("user-home", "folder");
        const base = clean.slice(clean.lastIndexOf("/") + 1).toLowerCase();
        let named = "";
        switch (base) {
        case "documents": named = "folder-documents"; break;
        case "desktop": named = "user-desktop"; break;
        case "pictures": named = "folder-pictures"; break;
        case "music": named = "folder-music"; break;
        case "videos": named = "folder-videos"; break;
        case "downloads": named = "folder-download"; break;
        }
        return Quickshell.iconPath(named || "folder", "folder");
    }
    function togglePinnedFolder(path) {
        const clean = String(path || "").replace(/\/+$/, "");
        if (!clean || clean === dock.downloadsDir) return;
        const cur = Array.from(Settings.dockFolders ?? []);
        if (cur.includes(clean))
            Settings.dockFolders = cur.filter(p => p !== clean);
        else if (cur.length < 32)
            Settings.dockFolders = cur.concat([clean]);
    }
    Process {
        id: pinFolderProbe
        property var candidatePaths: []
        command: ["sh", "-c", 'for p in "$@"; do [ -d "$p" ] && printf "%s\\n" "$p"; done', "sh"].concat(candidatePaths)
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split(/\r?\n/).map(s => s.replace(/\/+$/, "")).filter(s => s && s !== dock.downloadsDir);
                if (lines.length === 0) return;
                const cur = Array.from(Settings.dockFolders ?? []);
                let changed = false;
                for (let i = 0; i < lines.length && cur.length < 32; i++) {
                    if (!cur.includes(lines[i])) {
                        cur.push(lines[i]);
                        changed = true;
                    }
                }
                if (changed) Settings.dockFolders = cur;
            }
        }
    }
    function pinDroppedUrls(urls) {
        if (!urls || urls.length === 0) return;
        const paths = [];
        for (let i = 0; i < urls.length && paths.length < 32; i++) {
            const raw = String(urls[i] || "");
            if (raw.startsWith("file://")) {
                const stripped = raw.replace(/^file:\/\/(?:localhost)?/, "").replace(/[?#].*$/, "");
                let decoded = stripped;
                try {
                    decoded = decodeURIComponent(stripped);
                } catch (e) {
                    decoded = stripped;
                }
                if (decoded.startsWith("/") && !decoded.includes("\0") && !/[\r\n]/.test(decoded))
                    paths.push(decoded);
            }
        }
        if (paths.length === 0 || pinFolderProbe.running) return;
        pinFolderProbe.candidatePaths = paths;
        pinFolderProbe.running = true;
    }

    Item {
        id: body
        x: dock.side === "left" ? dock.margin - dock.slide
            : dock.side === "right" ? dock.width - dock.margin - width + dock.slide
            : (dock.width - width) / 2
        y: dock.vertical ? (dock.height - height) / 2 : dock.height - dock.margin - height + dock.slide
        width: dock.vertical ? dock.thickness : apps.width + 2 * dock.endPad
        height: dock.vertical ? apps.height + 2 * dock.endPad : dock.thickness

        Glass {
            anchors.fill: parent
            material: "clear"
            // Over colorful wallpapers, real macOS 27.3 Dock glass is crystal-clear
            // in both Dark and Light with luminous specular cut-glass meniscus and no dark Light hairline.
            tint: Theme.dark ? Qt.rgba(0.10, 0.10, 0.11, 0.16) : Qt.rgba(1, 1, 1, 0.12)
            rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.32) : Qt.rgba(1, 1, 1, 0.48)
            edgeColor: Theme.dark ? Qt.rgba(0, 0, 0, 0.30) : Qt.rgba(0, 0, 0, 0.12)
            radius: dock.corner
            shadow: null
            ring: true
        }

        Grid {
            id: apps
            anchors.centerIn: parent
            columns: dock.vertical ? 1 : 1000
            spacing: dock.gap
            horizontalItemAlignment: Grid.AlignHCenter
            verticalItemAlignment: Grid.AlignVCenter

            Repeater {
                id: appRepeater
                model: Apps.tasks

                // A row: its icon and, before the first app that isn't
                // kept, the line the recent apps come after.
                Grid {
                    id: cell
                    required property var model
                    required property int index
                    readonly property alias appId: appItem.appId
                    readonly property alias anchored: appItem.anchored

                    // (A Grid of two columns keeps the gap for the second
                    // even when it is empty.)
                    columns: dock.vertical || !line.visible ? 1 : 2
                    spacing: dock.gap
                    horizontalItemAlignment: Grid.AlignHCenter
                    verticalItemAlignment: Grid.AlignVCenter
                    z: appItem.z

                    Item {
                        id: line
                        visible: cell.index === dock.lineSlot
                        width: dock.vertical ? dock.dividerLength : dock.dividerSlot
                        height: dock.vertical ? dock.dividerSlot : dock.dividerLength
                        Rectangle {
                            anchors.centerIn: parent
                            width: dock.vertical ? dock.dividerLength : 1
                            height: dock.vertical ? 1 : dock.dividerLength
                            color: dock.dividerColor
                        }
                    }

                DockItem {
                    id: appItem
                    readonly property var model: cell.model
                    readonly property int index: cell.index
                    readonly property var entry: Apps.entryFor(model.AppId, model.AppName)
                    readonly property string iconName: entry?.icon ?? ""
                    readonly property string appId: entry?.id ?? (model.AppId ?? "").replace(/\.desktop$/, "")

                    // Files in the first place stays there, as Finder does: it
                    // isn't dragged or removed, and nothing is put before it.
                    readonly property bool anchored: index === 0 && appId === "org.ambrosia.files"

                    slot: index
                    draggable: !anchored
                    removable: !anchored && (Apps.isPinned(appId) || (Apps.isRecent(appId) && !running))
                    onDragMoved: (along, across) => {
                        const first = appRepeater.itemAt(0)?.anchored ? 1 : 0;
                        dock.dragFrom = index;
                        dock.dragTo = Math.max(first, Math.min(dock.appCount - 1, Math.round(index + along / dock.step)));
                        dock.dragOut = removable && across > dock.icon;
                    }
                    onDragEnded: dock.dropApp()
                    name: model.AppName || entry?.name || ""
                    iconSource: Quickshell.iconPath(Apps.iconName(iconName), "application-x-executable")
                    art: dock.tileArt
                    plain: !dock.tileIcons.includes(iconName)
                    badge: Badges.count(appId)
                    progress: Badges.progress(appId)
                    liveGraph: (appId === "org.ambrosia.activitymonitor" && hasWindows && Badges.activityDock && Badges.activityDock.mode && Badges.activityDock.mode !== "icon") ? Badges.activityDock : null
                    readonly property bool hasWindows: model.IsWindow === true || (model.ChildCount ?? 0) > 0
                    readonly property bool allMinimized: hasWindows && model.IsMinimized === true
                    // Finder (Files) always carries its running indicator dot on macOS.
                    running: anchored || hasWindows
                    // macOS never fades Dock icons for minimised apps (nor hidden apps by default).
                    dimmed: false
                    attention: model.IsDemandingAttention === true
                    starting: model.IsStartup === true
                    highlighted: appDrop.containsDrag
                    onClicked: modifiers => {
                        const cmd = (modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                        const alt = (modifiers & Qt.AltModifier) !== 0;
                        const id = (entry?.id ?? model.AppId ?? "").replace(/\.desktop$/, "");
                        if (cmd && alt) {
                            Apps.activate(index);
                            Apps.hideOthersFor(index);
                        } else if (cmd && id !== "") {
                            Session.revealDesktop(id);
                        } else if (alt && !cmd) {
                            if (index === Apps.activeRow) {
                                Apps.hideRow(index);
                            } else {
                                if (Apps.activeRow >= 0) Apps.hideRow(Apps.activeRow);
                                Apps.activate(index);
                            }
                        } else {
                            Apps.activate(index);
                        }
                    }
                    onMiddleClicked: {
                        if (appItem.hasWindows) Apps.newWindow(index);
                        else Apps.activate(index);
                    }

                    // Dragging files onto any Dock app icon opens them in that app (macOS Dock).
                    DropArea {
                        id: appDrop
                        anchors.fill: parent
                        onContainsDragChanged: dock.activeDrops = Math.max(0, dock.activeDrops + (containsDrag ? 1 : -1))
                        onEntered: drag => {
                            if (!drag.hasUrls) {
                                drag.accepted = false;
                                return;
                            }
                            drag.accept(Qt.CopyAction);
                            tip.over = appItem;
                        }
                        onExited: if (tip.over === appItem) tip.over = null
                        onDropped: drop => {
                            if (tip.over === appItem) tip.over = null;
                            if (!drop.hasUrls) return;
                            const id = (entry?.id ?? model.AppId ?? "").replace(/\.desktop$/, "");
                            if (id === "") return;
                            const urls = Array.from(drop.urls ?? [], url => url.toString()).filter(u => /^(?:file|https?):\/\//i.test(u));
                            if (urls.length === 0) return;
                            Session.openWith(id, urls);
                            drop.accept(Qt.CopyAction);
                        }
                    }
                    onMenuRequested: (x, y, alt) => {
                        const row = index;
                        const id = (entry?.id ?? model.AppId ?? "").replace(/\.desktop$/, "");
                        const running = appItem.hasWindows;
                        const anchored = appItem.anchored;
                        const allMinimized = appItem.allMinimized;
                        const appName = appItem.name;
                        dock.openMenu(appItem, () => {
                            const showAlt = alt || Popups.optionHeld;
                            const items = [];
                            if (running) {
                                const winRows = Apps.dockWindowEntries(row, appName);
                                if (winRows.length > 0) {
                                    for (const w of winRows)
                                        items.push(w);
                                    items.push({ separator: true });
                                }
                                items.push({ text: Tr.t("New Window"), action: () => Apps.newWindow(row) });
                            } else {
                                items.push({ text: Tr.t("Open"), action: () => Apps.activate(row) });
                            }
                            if (id === "org.ambrosia.files") {
                                const home = Quickshell.env("HOME") || "";
                                items.push({
                                    text: Tr.t("Go to Folder"),
                                    submenu: () => [
                                        { text: Tr.t("Desktop"), action: () => Session.run(["ambrosia-files", "--", home + "/Desktop"]) },
                                        { text: Tr.t("Documents"), action: () => Session.run(["ambrosia-files", "--", home + "/Documents"]) },
                                        { text: Tr.t("Downloads"), action: () => Session.run(["ambrosia-files", "--", home + "/Downloads"]) },
                                        { text: Tr.t("Pictures"), action: () => Session.run(["ambrosia-files", "--", home + "/Pictures"]) },
                                        { text: Tr.t("Home"), action: () => Session.run(["ambrosia-files", "--", home]) },
                                    ]
                                });
                            } else if (id === "org.ambrosia.music") {
                                const players = Mpris.players.values ?? [];
                                const player = players.find(p => /music/i.test(String(p.identity || p.dbusName || "")))
                                    ?? players.find(p => p.isPlaying)
                                    ?? players[0]
                                    ?? null;
                                if (player) {
                                    items.push({ separator: true });
                                    items.push({ text: player.isPlaying ? Tr.t("Pause") : Tr.t("Play"), action: () => player.togglePlaying() });
                                    if (player.canGoNext)
                                        items.push({ text: Tr.t("Next Track"), action: () => player.next() });
                                    if (player.canGoPrevious)
                                        items.push({ text: Tr.t("Previous Track"), action: () => player.previous() });
                                }
                            } else if (id === "org.ambrosia.notes") {
                                items.push({ text: Tr.t("Quick Note"), action: () => Session.run(["ambrosia-notes", "--quicknote"]) });
                                items.push({ text: Tr.t("New Note"), action: () => Session.run(["ambrosia-notes", "--new"]) });
                            } else if (id === "org.ambrosia.mail") {
                                items.push({ text: Tr.t("New Message"), action: () => Session.run(["ambrosia-mail", "--", "mailto:"]) });
                            } else if (id === "org.ambrosia.messages") {
                                items.push({ text: Tr.t("New Message"), action: () => Session.run(["ambrosia-messages", "--new"]) });
                            } else if (id === "org.ambrosia.calendar") {
                                items.push({ text: Tr.t("New Event"), action: () => Session.run(["ambrosia-calendar", "--new"]) });
                            } else if (id === "org.ambrosia.reminders") {
                                items.push({ text: Tr.t("New Reminder"), action: () => Session.run(["ambrosia-reminders", "--new"]) });
                            } else if (id === "org.ambrosia.textedit") {
                                items.push({ text: Tr.t("New Document"), action: () => Session.run(["ambrosia-textedit", "--new"]) });
                            } else if (id === "org.ambrosia.preview") {
                                items.push({
                                    text: Tr.t("Take Screenshot"),
                                    submenu: () => [
                                        { text: Tr.t("From Selection…"), action: () => Session.run(["ambrosia", "screenshot", "region"]) },
                                        { text: Tr.t("From Window…"), action: () => Session.run(["ambrosia", "screenshot", "window"]) },
                                        { text: Tr.t("From Entire Screen"), action: () => Session.run(["ambrosia", "screenshot", "screen"]) },
                                    ]
                                });
                            } else if (id === "org.ambrosia.activitymonitor" && running) {
                                const curMode = Badges.activityDock?.mode ?? "icon";
                                const setMode = (mode) => Session.run(["busctl", "--user", "call", "org.ambrosia.activitymonitor", "/org/ambrosia/activitymonitor", "org.ambrosia.ActivityMonitor", "SetDockIcon", "s", mode]);
                                items.push({
                                    text: Tr.t("Dock Icon"),
                                    submenu: () => [
                                        { text: Tr.t("Show CPU Usage"), checked: curMode === "cpu-usage", action: () => setMode("cpu-usage") },
                                        { text: Tr.t("Show CPU History"), checked: curMode === "cpu-history", action: () => setMode("cpu-history") },
                                        { text: Tr.t("Show Network Usage"), checked: curMode === "network", action: () => setMode("network") },
                                        { text: Tr.t("Show Disk Activity"), checked: curMode === "disk", action: () => setMode("disk") },
                                        { separator: true },
                                        { text: Tr.t("Show Application Icon"), checked: curMode === "icon", action: () => setMode("icon") },
                                    ]
                                });
                            } else if (id === "org.ambrosia.settings") {
                                items.push({
                                    text: Tr.t("Open Pane"),
                                    submenu: () => [
                                        { text: Tr.t("Appearance"), action: () => Session.settings("appearance") },
                                        { text: Tr.t("Desktop & Dock"), action: () => Session.settings("dock") },
                                        { text: Tr.t("Displays"), action: () => Session.settings("displays") },
                                        { text: Tr.t("Sound"), action: () => Session.settings("sound") },
                                        { text: Tr.t("Wi-Fi"), action: () => Session.settings("wifi") },
                                        { text: Tr.t("Bluetooth"), action: () => Session.settings("bluetooth") },
                                        { text: Tr.t("Wallpaper"), action: () => Session.settings("wallpaper") },
                                    ]
                                });
                            }
                            const optRows = [];
                            if (!anchored) {
                                optRows.push({
                                    text: Tr.t("Keep in Dock"), checked: Apps.isPinned(id),
                                    action: () => Apps.isPinned(id) ? Apps.unpin(id) : Apps.pin(id),
                                });
                                if (!running && !Apps.isPinned(id) && Apps.isRecent(id))
                                    optRows.push({ text: Tr.t("Remove from Dock"), action: () => Apps.forget(id) });
                            }
                            if (id !== "") {
                                optRows.push({
                                    text: Tr.t("Open at Login"), checked: Apps.isLoginItem(id),
                                    action: () => Apps.toggleLoginItem(id),
                                });
                                optRows.push({
                                    text: Tr.t("Show in Files"),
                                    action: () => Session.revealDesktop(id),
                                });
                            }
                            if (optRows.length > 0) {
                                items.push({ separator: true });
                                items.push({ text: Tr.t("Options"), submenu: () => optRows });
                            }
                            if (running) {
                                items.push({ separator: true });
                                items.push({ text: Tr.t("Show All Windows"), action: () => Apps.showWindows(row) });
                                if (showAlt) {
                                    items.push({ text: Tr.t("Hide Others"), action: () => Apps.hideOthersFor(row) });
                                    if (id === "org.ambrosia.files") {
                                        items.push({ text: Tr.t("Relaunch"), action: () => { Apps.forceQuit(row); Quickshell.execDetached(["sh", "-c", "sleep 0.35 && exec ambrosia-files"]); } });
                                    } else {
                                        items.push({ text: Tr.t("Force Quit"), action: () => Apps.forceQuit(row) });
                                    }
                                } else {
                                    items.push({ text: allMinimized ? Tr.t("Show") : Tr.t("Hide"), action: () => Apps.hideRow(row) });
                                    items.push({ text: Tr.t("Quit"), action: () => Apps.quit(row) });
                                }
                            }
                            return items;
                        });
                    }

                    // Where the app's windows minimize to, the icon at rest.
                    function publish() {
                        if (hover.hovered || dock.asleep)
                            return;
                        const rect = mapToItem(null, 0, 0, width, height);
                        Apps.tasks.requestPublishDelegateGeometry(Apps.tasks.makeModelIndex(index),
                            Qt.rect(rect.x, rect.y, rect.width, rect.height), appItem);
                    }
                    Timer {
                        id: publishSoon
                        interval: 300
                        onTriggered: appItem.publish()
                    }
                    onXChanged: publishSoon.restart()
                    onYChanged: publishSoon.restart()
                    // (Its own place is within its row: the row is what moves.)
                    Connections {
                        target: cell
                        function onXChanged() { publishSoon.restart(); }
                        function onYChanged() { publishSoon.restart(); }
                    }
                    onRunningChanged: publishSoon.restart()
                    Component.onCompleted: publishSoon.restart()
                }
                }
            }

            Item {
                id: dividerItem
                width: dock.vertical ? dock.dividerLength : dock.dividerSlot
                height: dock.vertical ? dock.dividerSlot : dock.dividerLength
                Rectangle {
                    id: dividerLine
                    anchors.centerIn: parent
                    width: dock.vertical ? dock.dividerLength : (dividerDrop.containsDrag ? 3 : 1)
                    height: dock.vertical ? (dividerDrop.containsDrag ? 3 : 1) : dock.dividerLength
                    radius: dividerDrop.containsDrag ? 1.5 : 0
                    color: dividerDrop.containsDrag ? Theme.accent.bg : dock.dividerColor
                }
                Rectangle {
                    visible: !Theme.dark && !dividerDrop.containsDrag
                    x: dock.vertical ? dividerLine.x : dividerLine.x + 1
                    y: dock.vertical ? dividerLine.y + 1 : dividerLine.y
                    width: dock.vertical ? dock.dividerLength : 0.5
                    height: dock.vertical ? 0.5 : dock.dividerLength
                    color: Qt.rgba(1, 1, 1, 0.28)
                }
                DropArea {
                    id: dividerDrop
                    anchors.fill: parent
                    anchors.margins: -8
                    onContainsDragChanged: dock.activeDrops = Math.max(0, dock.activeDrops + (containsDrag ? 1 : -1))
                    onEntered: drag => {
                        if (!drag.hasUrls) { drag.accepted = false; return; }
                        drag.accept(Qt.CopyAction);
                    }
                    onDropped: drop => {
                        if (!drop.hasUrls) return;
                        const urls = Array.from(drop.urls ?? [], url => url.toString()).filter(u => u.startsWith("file://"));
                        if (urls.length === 0) return;
                        dock.pinDroppedUrls(urls);
                        drop.accept(Qt.CopyAction);
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: dock.vertical ? Qt.SizeHorCursor : Qt.SizeVerCursor
                    property real startPos: 0
                    property real startSize: 52
                    onPressed: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            const pos = (label, key) => ({ text: Tr.t(label), checked: Settings.dockPosition === key, action: () => Settings.dockPosition = key });
                            dock.openMenu(dividerItem, () => [
                                { text: Settings.dockAutohide ? Tr.t("Turn Hiding Off") : Tr.t("Turn Hiding On"), action: () => Settings.dockAutohide = !Settings.dockAutohide },
                                { text: Settings.dockMagnification > 0 ? Tr.t("Turn Magnification Off") : Tr.t("Turn Magnification On"), action: () => Settings.dockMagnification = Settings.dockMagnification > 0 ? 0 : 0.65 },
                                { text: Tr.t("Position on Screen"), submenu: () => [
                                    pos("Left", "left"),
                                    pos("Bottom", "bottom"),
                                    pos("Right", "right"),
                                ] },
                                { text: Tr.t("Minimize Windows Using"), submenu: () => [
                                    { text: Tr.t("Genie Effect"), checked: Session.minimizeEffect === "genie", action: () => Session.setMinimizeEffect("genie") },
                                    { text: Tr.t("Scale Effect"), checked: Session.minimizeEffect === "scale", action: () => Session.setMinimizeEffect("scale") },
                                ] },
                                { text: Tr.t("Minimize Windows into Application Icon"), checked: Settings.dockMinimizeToApp, action: () => Settings.dockMinimizeToApp = !Settings.dockMinimizeToApp },
                                { text: Tr.t("Pinned Folders"), submenu: () => {
                                    const home = Quickshell.env("HOME") || "";
                                    const cur = Array.from(Settings.dockFolders ?? []);
                                    const row = (label, path) => ({ text: Tr.t(label), checked: cur.includes(path), action: () => dock.togglePinnedFolder(path) });
                                    return [
                                        row("Documents", home + "/Documents"),
                                        row("Desktop", home + "/Desktop"),
                                        row("Pictures", home + "/Pictures"),
                                        row("Music", home + "/Music"),
                                        row("Home", home),
                                    ];
                                } },
                                { separator: true },
                                { text: Settings.stageManager ? Tr.t("Turn Stage Manager Off") : Tr.t("Turn Stage Manager On"), action: () => Settings.stageManager = !Settings.stageManager },
                                { text: Tr.t("Dock Settings…"), action: () => Session.settings("dock") },
                            ]);
                            return;
                        }
                        const pt = mapToItem(null, mouse.x, mouse.y);
                        startPos = dock.vertical ? pt.x : pt.y;
                        startSize = Settings.dockSize;
                    }
                    onDoubleClicked: mouse => {
                        if (mouse.button === Qt.LeftButton)
                            Settings.dockSize = 52;
                    }
                    onPositionChanged: mouse => {
                        if (!(mouse.buttons & Qt.LeftButton)) return;
                        const pt = mapToItem(null, mouse.x, mouse.y);
                        if (mouse.modifiers & Qt.ShiftModifier) {
                            const sw = dock.screen?.width ?? dock.width;
                            const sh = dock.screen?.height ?? dock.height;
                            const gx = dock.side === "right" ? (sw - dock.width + pt.x) : pt.x;
                            const gy = dock.vertical ? pt.y : (sh - dock.height + pt.y);
                            if (gx < sw * 0.22 && Settings.dockPosition !== "left")
                                Settings.dockPosition = "left";
                            else if (gx > sw * 0.78 && Settings.dockPosition !== "right")
                                Settings.dockPosition = "right";
                            else if (gy > sh * 0.78 && gx >= sw * 0.22 && gx <= sw * 0.78 && Settings.dockPosition !== "bottom")
                                Settings.dockPosition = "bottom";
                            return;
                        }
                        const cur = dock.vertical ? pt.x : pt.y;
                        const delta = dock.side === "left" ? (cur - startPos)
                            : dock.side === "right" ? (startPos - cur)
                            : (startPos - cur);
                        const next = Math.round(Math.max(28, Math.min(96, startSize + delta)));
                        if (next !== Settings.dockSize)
                            Settings.dockSize = next;
                    }
                }
            }

            // Minimized windows (shown between the Dock divider and Downloads
            // whenever "Minimize windows into application icon" is off).
            Repeater {
                model: dock.minimizedList

                DockItem {
                    id: minItem
                    required property int index
                    required property var modelData
                    slot: dock.appCount + index
                    name: modelData.title || modelData.appName
                    minimizedCard: true
                    badgeIcon: Quickshell.iconPath(Apps.iconName(modelData.icon), "application-x-executable")
                    onClicked: Apps.restoreWindow(modelData.row, modelData.child)
                    onMiddleClicked: Apps.closeChildWindow(modelData.row, modelData.child)
                    onMenuRequested: (x, y, alt) => dock.openMenu(minItem, () => [
                        { text: Tr.t("Show"), action: () => Apps.restoreWindow(modelData.row, modelData.child) },
                        { text: Tr.t("Close Window"), action: () => Apps.closeChildWindow(modelData.row, modelData.child) },
                        { separator: true },
                        (alt || Popups.optionHeld)
                            ? { text: Tr.fmt("Force Quit %1", modelData.appName || Tr.t("App")), action: () => Apps.forceQuit(modelData.row) }
                            : { text: Tr.fmt("Quit %1", modelData.appName || Tr.t("App")), action: () => Apps.quit(modelData.row) },
                    ])
                }
            }

            // Custom user-pinned folders (Stacks) between minimized windows and Downloads.
            Repeater {
                model: dock.pinnedFolders

                DockItem {
                    id: folderTile
                    required property int index
                    required property string modelData
                    readonly property string folder: modelData
                    readonly property bool showStack: Settings.stackDisplay !== "folder" && folderFiles.count > 0
                    slot: dock.appCount + dock.minCount + index
                    name: dock.folderNameFor(folder)
                    stackCount: showStack ? folderFiles.count : 0
                    iconSource: showStack
                        ? dock.stackIconFor(folderFiles.get(0, "fileName"), folderFiles.get(0, "filePath"), folderFiles.get(0, "fileIsDir"))
                        : dock.folderIconFor(folder)
                    stackBack1: showStack && folderFiles.count > 1
                        ? dock.stackIconFor(folderFiles.get(1, "fileName"), folderFiles.get(1, "filePath"), folderFiles.get(1, "fileIsDir"))
                        : ""
                    stackBack2: showStack && folderFiles.count > 2
                        ? dock.stackIconFor(folderFiles.get(2, "fileName"), folderFiles.get(2, "filePath"), folderFiles.get(2, "fileIsDir"))
                        : ""
                    art: showStack ? dock.tileArt : 1.06
                    highlighted: folderDrop.containsDrag
                    FolderListModel {
                        id: folderFiles
                        folder: FileKinds.url(folderTile.folder)
                        showHidden: false
                        showDirs: true
                        showDotAndDotDot: false
                        sortField: dock.stackSortField
                        sortReversed: false
                    }
                    onClicked: modifiers => {
                        if ((modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0)
                            Session.open(folderTile.folder);
                        else
                            dock.openStack(folderTile, folderTile.folder);
                    }
                    onMiddleClicked: Session.open(folderTile.folder)
                    DropArea {
                        id: folderDrop
                        anchors.fill: parent
                        onContainsDragChanged: dock.activeDrops = Math.max(0, dock.activeDrops + (containsDrag ? 1 : -1))
                        onEntered: drag => {
                            if (!drag.hasUrls) { drag.accepted = false; return; }
                            drag.accept(drag.supportedActions & Qt.MoveAction ? Qt.MoveAction : Qt.CopyAction);
                            tip.over = folderTile;
                        }
                        onExited: if (tip.over === folderTile) tip.over = null
                        onDropped: drop => {
                            if (tip.over === folderTile) tip.over = null;
                            if (!drop.hasUrls) return;
                            const urls = Array.from(drop.urls ?? [], url => url.toString()).filter(u => u.startsWith("file://"));
                            if (urls.length === 0) return;
                            const copyOnly = !(drop.supportedActions & Qt.MoveAction);
                            Session.dropIntoFolder(urls, folderTile.folder, copyOnly);
                            drop.accept(copyOnly ? Qt.CopyAction : Qt.MoveAction);
                        }
                    }
                    onMenuRequested: {
                        const sort = (label, key) => ({ text: label, checked: Settings.stackSort === key, action: () => Settings.stackSort = key });
                        const display = (label, key) => ({ text: label, checked: Settings.stackDisplay === key, action: () => Settings.stackDisplay = key });
                        const viewAs = (label, key) => ({ text: label, checked: Settings.stackView === key, action: () => Settings.stackView = key });
                        dock.openMenu(folderTile, () => [
                            { text: Tr.t("Sort by"), heading: true },
                            sort("Name", "name"),
                            sort("Date Added", "date"),
                            sort("Date Modified", "modified"),
                            sort("Date Created", "created"),
                            sort("Kind", "kind"),
                            { separator: true },
                            { text: Tr.t("Display as"), heading: true },
                            display("Folder", "folder"),
                            display("Stack", "stack"),
                            { separator: true },
                            { text: Tr.t("View content as"), heading: true },
                            viewAs("Fan", "fan"),
                            viewAs("Grid", "grid"),
                            viewAs("List", "list"),
                            viewAs("Automatic", "automatic"),
                            { separator: true },
                            { text: Tr.t("Open in Files"), action: () => Session.open(folderTile.folder) },
                            { text: Tr.t("New Terminal at Folder"), action: () => Session.openTerminal(folderTile.folder) },
                            { text: Tr.t("Remove from Dock"), action: () => dock.togglePinnedFolder(folderTile.folder) },
                        ]);
                    }
                }
            }

            // Downloads: a macOS-style stack showing the newest file's icon / fanned stack
            // (or Downloads folder when empty). Clicked, opens the stack grid over the Dock.
            DockItem {
                id: downloads
                readonly property string folder: dock.downloadsDir
                readonly property bool showStack: Settings.stackDisplay !== "folder" && downloadsFiles.count > 0
                slot: dock.appCount + dock.minCount + dock.folderCount
                name: Tr.t("Downloads")
                stackCount: showStack ? downloadsFiles.count : 0
                iconSource: showStack
                    ? dock.stackIconFor(downloadsFiles.get(0, "fileName"), downloadsFiles.get(0, "filePath"), downloadsFiles.get(0, "fileIsDir"))
                    : Quickshell.iconPath("folder-download", "folder")
                stackBack1: showStack && downloadsFiles.count > 1
                    ? dock.stackIconFor(downloadsFiles.get(1, "fileName"), downloadsFiles.get(1, "filePath"), downloadsFiles.get(1, "fileIsDir"))
                    : ""
                stackBack2: showStack && downloadsFiles.count > 2
                    ? dock.stackIconFor(downloadsFiles.get(2, "fileName"), downloadsFiles.get(2, "filePath"), downloadsFiles.get(2, "fileIsDir"))
                    : ""
                art: showStack ? dock.tileArt : 1.06
                highlighted: dlDrop.containsDrag
                onClicked: modifiers => {
                    if ((modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0)
                        Session.open(downloads.folder);
                    else
                        dock.openStack(downloads, folder);
                }
                onMiddleClicked: Session.open(downloads.folder)
                DropArea {
                    id: dlDrop
                    anchors.fill: parent
                    onContainsDragChanged: dock.activeDrops = Math.max(0, dock.activeDrops + (containsDrag ? 1 : -1))
                    onEntered: drag => {
                        if (!drag.hasUrls) {
                            drag.accepted = false;
                            return;
                        }
                        drag.accept(drag.supportedActions & Qt.MoveAction ? Qt.MoveAction : Qt.CopyAction);
                        tip.over = downloads;
                    }
                    onExited: if (tip.over === downloads) tip.over = null
                    onDropped: drop => {
                        if (tip.over === downloads) tip.over = null;
                        if (!drop.hasUrls) return;
                        const urls = Array.from(drop.urls ?? [], url => url.toString()).filter(u => u.startsWith("file://"));
                        if (urls.length === 0) return;
                        const copyOnly = !(drop.supportedActions & Qt.MoveAction);
                        Session.dropIntoFolder(urls, downloads.folder, copyOnly);
                        drop.accept(copyOnly ? Qt.CopyAction : Qt.MoveAction);
                    }
                }
                onMenuRequested: {
                    const sort = (label, key) => ({ text: label, checked: Settings.stackSort === key, action: () => Settings.stackSort = key });
                    const display = (label, key) => ({ text: label, checked: Settings.stackDisplay === key, action: () => Settings.stackDisplay = key });
                    const viewAs = (label, key) => ({ text: label, checked: Settings.stackView === key, action: () => Settings.stackView = key });
                    dock.openMenu(downloads, () => [
                        { text: Tr.t("Sort by"), heading: true },
                        sort("Name", "name"),
                        sort("Date Added", "date"),
                        sort("Date Modified", "modified"),
                        sort("Date Created", "created"),
                        sort("Kind", "kind"),
                        { separator: true },
                        { text: Tr.t("Display as"), heading: true },
                        display("Folder", "folder"),
                        display("Stack", "stack"),
                        { separator: true },
                        { text: Tr.t("View content as"), heading: true },
                        viewAs("Fan", "fan"),
                        viewAs("Grid", "grid"),
                        viewAs("List", "list"),
                        viewAs("Automatic", "automatic"),
                        { separator: true },
                        { text: Tr.t("Open in Files"), action: () => Session.open(downloads.folder) },
                        { text: Tr.t("New Terminal at Folder"), action: () => Session.openTerminal(downloads.folder) },
                    ]);
                }
            }

            DockItem {
                id: trash
                slot: dock.appCount + dock.minCount + dock.folderCount + 1
                name: Tr.t("Trash")
                iconSource: `file://${Quickshell.shellDir}/trash-${dock.trashFull ? "full" : "empty"}.svg`
                art: dock.tileArt
                highlighted: dropArea.containsDrag
                onClicked: Session.open("trash:/")
                onMiddleClicked: Session.open("trash:/")
                onMenuRequested: (x, y, alt) => dock.openMenu(trash, () => [
                    { text: Tr.t("Open"), action: () => Session.open("trash:/") },
                    { separator: true },
                    (alt || Popups.optionHeld || !Session.warnEmptyTrash)
                        ? { text: Tr.t("Empty Trash"), enabled: dock.trashFull, action: () => Session.emptyTrash(dock.trashFull) }
                        : { text: Tr.t("Empty Trash…"), enabled: dock.trashFull, action: () => Session.askEmptyTrash(dock.screen, dock.trashFull, false) },
                ])

                // Files dragged onto it go to the trash; it darkens and shows
                // its name while they're over it. Not what is offered only
                // as a copy (a picture out of Photos, a browser's): that
                // isn't the dragger's to throw away.
                DropArea {
                    id: dropArea
                    anchors.fill: parent
                    onContainsDragChanged: dock.activeDrops = Math.max(0, dock.activeDrops + (containsDrag ? 1 : -1))
                    onEntered: drag => {
                        if (!drag.hasUrls || !(drag.supportedActions & Qt.MoveAction)) {
                            drag.accepted = false;
                            return;
                        }
                        drag.accept(Qt.MoveAction);
                        tip.over = trash;
                    }
                    onExited: if (tip.over === trash) tip.over = null
                    onDropped: drop => {
                        if (tip.over === trash) tip.over = null;
                        if (!drop.hasUrls || !(drop.supportedActions & Qt.MoveAction)) return;
                        const urls = Array.from(drop.urls ?? [], url => url.toString()).filter(u => u.startsWith("file://"));
                        if (urls.length === 0) return;
                        Session.trash(urls);
                        drop.accept(Qt.MoveAction);
                    }
                }
            }
        }
    }

    // What takes clicks: the Dock, the room a magnified icon reaches into while
    // the pointer's on it, and, when it hides, down to the screen's edge so
    // that the pointer can leave it that way without it going.
    Item {
        readonly property real beyond: hover.hovered ? dock.swellRoom : 0
        readonly property real below: dock.hides ? dock.margin : 0
        id: hit
        x: dock.side === "left" ? body.x - below : dock.side === "right" ? body.x - beyond : body.x
        y: dock.vertical ? body.y : body.y - beyond
        width: dock.vertical ? body.width + beyond + below : body.width
        height: dock.vertical ? body.height : body.height + beyond + below
    }
    // The strip along the edge that wakes it.
    Item {
        id: edge
        x: dock.side === "right" ? dock.width - 2 : dock.vertical ? 0 : (dock.width - width) / 2
        y: dock.vertical ? (dock.height - height) / 2 : dock.height - 2
        width: dock.vertical ? 2 : body.width
        height: dock.vertical ? body.height : 2
        DropArea {
            anchors.fill: parent
            onEntered: dragWake.restart()
        }
    }

    // The tooltip: the name of the app under the pointer, above it or beside
    // it. It fades in where it's needed, then follows the pointer from icon to
    // icon.
    Item {
        id: tip
        property Item over: null
        // The item it points at, kept while it fades out.
        property Item at: null
        readonly property bool shown: over !== null && Popups.kind === "" && !Popups.searchOpen && dock.dragFrom < 0

        onOverChanged: {
            if (!over) return;
            followX.enabled = followY.enabled = !Settings.reduceMotion && opacity > 0;
            at = over;
            followX.enabled = followY.enabled = !Settings.reduceMotion;
        }

        // How far the icon it's on reaches past the Dock (macOS 26 measured:
        // capsule bottom 10pt above Dock top -> 6.5pt caret tip sits 3.5pt above Dock;
        // when magnified, rides cleanly above the enlarged icon top).
        readonly property real reach: 10.0 + Math.max(0, ((at?.zoom ?? 1) - 1) * dock.icon - dock.pad + 12)
        readonly property real settle: shown ? 0 : 4
        x: dock.side === "left" ? body.x + body.width + reach - settle
            : dock.side === "right" ? body.x - width - reach + settle
            : at ? at.mapToItem(dock.contentItem, at.width / 2, 0).x - width / 2 : 0
        y: !dock.vertical ? body.y - height - reach + settle
            : at ? at.mapToItem(dock.contentItem, 0, at.height / 2).y - height / 2 : 0
        width: Math.max(height, Math.round(tipLabel.implicitWidth + 27))
        height: 26
        opacity: shown ? 1 : 0
        visible: opacity > 0

        Behavior on x { id: followX; enabled: !Settings.reduceMotion; SpringAnimation { spring: 8; damping: 0.5 } }
        Behavior on y { id: followY; enabled: !Settings.reduceMotion; SpringAnimation { spring: 8; damping: 0.5 } }
        Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.fast } }

        // Unified macOS 26 Liquid Glass speech-bubble capsule + smooth 18x6.5pt
        // S-curve caret drawn as ONE continuous closed shape (zero seam line).
        readonly property string bubblePath: {
            const w = tip.width, h = tip.height, r = h / 2;
            const cx = w / 2, cy = h / 2;
            if (dock.side === "left") {
                return `M${r} 0 L${w - r} 0 A${r} ${r} 0 0 1 ${w - r} ${h} L${r} ${h} ` +
                    `A${r} ${r} 0 0 1 0 ${cy + 9} ` +
                    `C0 ${cy + 5.5} -6.0 ${cy + 3.0} -6.0 ${cy} ` +
                    `C-6.0 ${cy - 3.0} 0 ${cy - 5.5} 0 ${cy - 9} ` +
                    `A${r} ${r} 0 0 1 ${r} 0 Z`;
            }
            if (dock.side === "right") {
                return `M${r} 0 L${w - r} 0 A${r} ${r} 0 0 1 ${w} ${cy - 9} ` +
                    `C${w} ${cy - 5.5} ${w + 6.0} ${cy - 3.0} ${w + 6.0} ${cy} ` +
                    `C${w + 6.0} ${cy + 3.0} ${w} ${cy + 5.5} ${w} ${cy + 9} ` +
                    `A${r} ${r} 0 0 1 ${w - r} ${h} L${r} ${h} ` +
                    `A${r} ${r} 0 0 1 ${r} 0 Z`;
            }
            return `M${r} 0 L${w - r} 0 A${r} ${r} 0 0 1 ${w - r} ${h} ` +
                `L${cx + 9} ${h} ` +
                `C${cx + 5.5} ${h} ${cx + 3.0} ${h + 6.0} ${cx} ${h + 6.0} ` +
                `C${cx - 3.0} ${h + 6.0} ${cx - 5.5} ${h} ${cx - 9} ${h} ` +
                `L${r} ${h} A${r} ${r} 0 0 1 ${r} 0 Z`;
        }

        Item {
            anchors.fill: parent
            anchors.margins: -16
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, Theme.dark ? 0.24 : 0.10)
                shadowBlur: 0.35
                shadowVerticalOffset: 2
                shadowHorizontalOffset: 0
            }

            Shape {
                x: 16
                y: 16
                width: tip.width
                height: tip.height
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(1, 1, 1, 0.72)
                    strokeWidth: 0.75
                    joinStyle: ShapePath.RoundJoin
                    fillGradient: LinearGradient {
                        y1: 0; y2: tip.height + 6.0
                        GradientStop { position: 0; color: Theme.reduceTransparency ? (Theme.dark ? "#2c2b2a" : "#f5f5f5") : (Theme.dark ? Qt.rgba(0.20, 0.20, 0.22, 0.56) : Qt.rgba(1.0, 1.0, 1.0, 0.74)) }
                        GradientStop { position: 1; color: Theme.reduceTransparency ? (Theme.dark ? "#282726" : "#efefef") : (Theme.dark ? Qt.rgba(0.16, 0.16, 0.18, 0.58) : Qt.rgba(0.97, 0.97, 0.99, 0.68)) }
                    }
                    PathSvg { path: tip.bubblePath }
                }
            }
        }

        Label {
            id: tipLabel
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: tip.at?.name ?? ""
            font.pixelSize: 14
            font.weight: Font.Normal
            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.95) : Qt.rgba(0, 0, 0, 0.88)
        }
    }

    // A menu above an item, or beside it, opened on the Overlay of this screen.
    function openMenu(item, items) {
        // Match MenuView.qml's exact measured macOS 26 heights (padding 5, row 24, separator 11).
        const resolved = typeof items === "function" ? items() : items;
        const menuHeight = resolved.reduce((h, entry) => h + (entry.separator ? 11 : 24), 10);
        if (dock.vertical) {
            const point = item.mapToItem(dock.contentItem, 0, item.height / 2);
            const x = dock.side === "left" ? body.x + body.width + Theme.space.s2
                : dock.screen.width - dock.width + body.x - 236 - Theme.space.s2;
            // A window down this side starts at the Overlay's top, too.
            Popups.openMenu(dock.screen, "dock", items, x, point.y - menuHeight / 2);
            return;
        }
        // Over the middle of the item, cleanly clear of the Dock's glass rim.
        const point = item.mapToItem(dock.contentItem, item.width / 2, 0);
        const top = dock.screen.height - dock.height + body.y;
        Popups.openMenu(dock.screen, "dock", items, point.x - 118, top - Settings.menuBarHeight - menuHeight - Theme.space.s2);
    }

    // Opens a stack beside the Dock, in the Overlay's frame (it starts
    // below the menu bar): from the middle of the tile, a little clear of
    // the Dock's glass.
    function openStack(item, folder) {
        if (dock.vertical) {
            const point = item.mapToItem(dock.contentItem, 0, item.height / 2);
            const x = dock.side === "left" ? body.x + body.width + Theme.space.s2
                : dock.screen.width - dock.width + body.x - Theme.space.s2;
            Popups.toggleStack(dock.screen, { folder: folder, edge: dock.side, x: x, y: point.y });
            return;
        }
        const point = item.mapToItem(dock.contentItem, item.width / 2, 0);
        const top = dock.screen.height - dock.height + body.y;
        Popups.toggleStack(dock.screen, { folder: folder, edge: "bottom", x: point.x, y: top - Settings.menuBarHeight - Theme.space.s2 });
    }

    component DockItem: Item {
        id: item

        property string name
        Accessible.role: Accessible.Button
        Accessible.name: item.running ? Tr.fmt("%1, running", item.name) : item.name
        property string iconSource
        property string glyph
        property color glyphColor: Theme.color.label.secondary
        property bool running
        property bool dimmed: false
        property bool attention
        property bool starting
        // Lifted and darkened, as under a drag that can drop on it.
        property bool highlighted
        // The image's size against the icon's, for art drawn past it.
        property real art: 1
        // An icon with no tile of its own: set on a plain one.
        property bool plain: false
        // Downloads stack preview: number of items + up to 2 back-layer icons fanned behind the top item.
        property int stackCount: 0
        property string stackBack1: ""
        property string stackBack2: ""
        // What the app says of itself (Badges.qml): a count on a red
        // badge at the icon's corner (0: none), and how far along
        // something is on a bar across its foot (-1: none).
        property int badge: 0
        property real progress: -1
        property var liveGraph: null
        property bool minimizedCard: false
        property string badgeIcon: ""
        // Its place along the Dock, and how big the pointer's nearness makes it.
        property int slot: 0
        property real hop: 0
        // Dragged along the Dock (apps only), and pulled out of it how far.
        property bool draggable: false
        property bool removable: false
        readonly property bool dragged: dock.dragFrom === slot && draggable
        property real dragAlong: 0
        property real dragAcross: 0
        signal dragMoved(real along, real across)
        signal dragEnded
        // Making room for one dragged past it.
        readonly property real shift: draggable ? dock.dragShift(slot) : 0
        property real shiftBy: shift
        Behavior on shiftBy { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.spring.smooth.duration; easing.type: Easing.OutQuart } }
        z: dragged ? 10 : 0
        transform: Translate {
            readonly property real along: item.shiftBy + (item.dragged ? item.dragAlong : 0)
            // Away from the Dock's edge, at most what its window has room for.
            readonly property real across: item.dragged ? Math.min(item.dragAcross, dock.icon + dock.tipRoom) : 0
            x: dock.vertical ? (dock.side === "left" ? across : -across) : along
            y: dock.vertical ? along : -across
        }
        readonly property real zoomTarget: {
            if (dock.swell <= 0 || !hover.hovered || dock.dragFrom >= 0)
                return 1;
            // macOS 26 measured magnification wave (raised cosine across +-3 slots:
            // slot 0 = 1.00, +-1 = 0.78, +-2 = 0.32, +-3 = 0.02).
            const dist = Math.abs(hover.along - dock.restMiddle(slot));
            const t = Math.min(1, dist / (3.25 * dock.step));
            return 1 + dock.swell * (1 + Math.cos(Math.PI * t)) / 2;
        }
        property real zoom: zoomTarget
        Behavior on zoom { enabled: !Settings.reduceMotion; SmoothedAnimation { duration: 90; velocity: -1 } }
        signal clicked(int modifiers)
        signal middleClicked
        signal menuRequested(real x, real y, bool alt)

        width: dock.vertical ? dock.icon : dock.icon * zoom
        height: dock.vertical ? dock.icon * zoom : dock.icon

        Item {
            id: lift
            // macOS 26 icons stay flush on hover (no jump when magnification is off);
            // only drag-drop highlight lifts slightly.
            readonly property real raised: item.highlighted ? 4 : 0
            property real raisedBy: raised
            Behavior on raisedBy { enabled: !Settings.reduceMotion; SpringAnimation { spring: 5; damping: 0.35 } }
            width: dock.icon
            height: dock.icon
            // In the middle of its slot; it grows from the Dock's edge outwards.
            x: (parent.width - width) / 2 + (dock.side === "left" ? raisedBy : dock.side === "right" ? -raisedBy : 0)
            y: (parent.height - height) / 2 - (dock.vertical ? 0 : raisedBy)
            transformOrigin: dock.side === "left" ? Item.Left : dock.side === "right" ? Item.Right : Item.Bottom
            property real pressScale: (!Settings.reduceMotion && area.pressed) ? 0.94 : 1
            Behavior on pressScale { enabled: !Settings.reduceMotion; SpringAnimation { spring: 8; damping: 0.5 } }
            scale: pressScale * item.zoom
            opacity: item.dimmed ? 0.56 : 1.0
            Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.fast } }

            // Fanned back layers for a Dock stack (Downloads with 2+ items), peeking
            // softly behind the newest item's icon just like macOS's Dock Stack.
            Item {
                visible: item.stackCount > 1 && item.stackBack2 !== ""
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -4 * dock.proportion
                width: parent.width * 0.84
                height: parent.height * 0.84
                rotation: -6
                opacity: 0.72
                IconImage { anchors.fill: parent; source: item.stackBack2 }
            }
            Item {
                visible: item.stackCount > 1 && item.stackBack1 !== ""
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -2 * dock.proportion
                width: parent.width * 0.91
                height: parent.height * 0.91
                rotation: 4
                opacity: 0.88
                IconImage { anchors.fill: parent; source: item.stackBack1 }
            }

            AppTile {
                visible: item.glyph === "" && !item.minimizedCard
                // Drawn as large as it will ever show, and scaled down from there.
                readonly property real most: 1 + dock.swell
                x: (parent.width - width) / 2
                y: (parent.height - height) / 2
                width: parent.width * item.art * most
                height: parent.height * item.art * most
                scale: 1 / most
                tiled: !item.plain
                iconStyle: Settings.iconStyle
                accentColor: Theme.accent.bg
                squircleRim: item.draggable
                IconImage {
                    visible: item.liveGraph === null
                    anchors.fill: parent
                    source: item.iconSource
                }
                // Live macOS Activity Monitor Dock Icon graph (0 px when inactive).
                Canvas {
                    id: liveGraphCanvas
                    visible: item.liveGraph !== null
                    anchors.fill: parent
                    readonly property var payload: item.liveGraph
                    onPayloadChanged: if (visible) requestPaint()
                    onVisibleChanged: if (visible) requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        const w = width, h = height;
                        if (!ctx || w <= 0 || h <= 0) return;
                        ctx.clearRect(0, 0, w, h);
                        const g = item.liveGraph;
                        if (!g) return;
                        // Inset matching our squircle tile art inside the icon canvas.
                        const pad = Math.round(w * 0.08);
                        const rx = pad, ry = pad, rw = w - 2 * pad, rh = h - 2 * pad;
                        const cr = Math.round(rw * 0.22);
                        const rounded = (x, y, ww, hh, r) => {
                            ctx.beginPath();
                            ctx.moveTo(x + r, y);
                            ctx.lineTo(x + ww - r, y);
                            ctx.quadraticCurveTo(x + ww, y, x + ww, y + r);
                            ctx.lineTo(x + ww, y + hh - r);
                            ctx.quadraticCurveTo(x + ww, y + hh, x + ww - r, y + hh);
                            ctx.lineTo(x + r, y + hh);
                            ctx.quadraticCurveTo(x, y + hh, x, y + hh - r);
                            ctx.lineTo(x, y + r);
                            ctx.quadraticCurveTo(x, y, x + r, y);
                            ctx.closePath();
                        };
                        ctx.save();
                        rounded(rx, ry, rw, rh, cr);
                        ctx.clip();
                        const bg = ctx.createLinearGradient(0, ry, 0, ry + rh);
                        bg.addColorStop(0, "#1c1d21");
                        bg.addColorStop(1, "#0d0e10");
                        ctx.fillStyle = bg;
                        ctx.fillRect(rx, ry, rw, rh);

                        const inset = Math.max(4, Math.round(rw * 0.10));
                        const gx = rx + inset, gy = ry + inset, gw = rw - 2 * inset, gh = rh - 2 * inset;

                        if (g.mode === "cpu-usage" && Array.isArray(g.cores) && g.cores.length > 0) {
                            const n = g.cores.length;
                            const gap = Math.max(1.5, gw * 0.04);
                            const bw = Math.max(2, (gw - gap * (n - 1)) / n);
                            const segs = 10;
                            const sGap = Math.max(1, gh * 0.025);
                            const sh = Math.max(1.5, (gh - sGap * (segs - 1)) / segs);
                            for (let i = 0; i < n; ++i) {
                                if (!Array.isArray(g.cores[i])) continue;
                                const u = Math.max(0, Math.min(1, Number(g.cores[i][0]) || 0));
                                const s = Math.max(0, Math.min(1, Number(g.cores[i][1]) || 0));
                                const uSegs = Math.round(u * segs);
                                const tSegs = Math.min(segs, Math.round((u + s) * segs));
                                const bx = gx + i * (bw + gap);
                                for (let k = 0; k < segs; ++k) {
                                    const by = gy + gh - (k + 1) * sh - k * sGap;
                                    if (k < uSegs) ctx.fillStyle = "#34c759";
                                    else if (k < tSegs) ctx.fillStyle = "#ff453a";
                                    else ctx.fillStyle = "rgba(255,255,255,0.11)";
                                    ctx.fillRect(bx, by, bw, sh);
                                }
                            }
                        } else if (g.mode === "cpu-history" && Array.isArray(g.history)) {
                            const data = g.history;
                            const slots = 24;
                            const step = gw / slots;
                            const offset = Math.max(0, slots - data.length);
                            for (let i = 0; i < data.length; ++i) {
                                const u = Math.max(0, Math.min(1, Number(data[i][0]) || 0));
                                const s = Math.max(0, Math.min(1, Number(data[i][1]) || 0));
                                const x = gx + (offset + i) * step;
                                const uh = u * gh;
                                const sh = Math.min(gh - uh, s * gh);
                                if (uh > 0.3) {
                                    ctx.fillStyle = "#34c759";
                                    ctx.fillRect(x, gy + gh - uh, Math.max(1, step - 0.6), uh);
                                }
                                if (sh > 0.3) {
                                    ctx.fillStyle = "#ff453a";
                                    ctx.fillRect(x, gy + gh - uh - sh, Math.max(1, step - 0.6), sh);
                                }
                            }
                        } else if ((g.mode === "network" || g.mode === "disk") && Array.isArray(g.series)) {
                            const data = g.series;
                            const slots = 24;
                            const step = gw / slots;
                            const mid = gy + gh / 2;
                            const half = gh / 2 - 1;
                            const offset = Math.max(0, slots - data.length);
                            ctx.fillStyle = "rgba(255,255,255,0.18)";
                            ctx.fillRect(gx, mid - 0.5, gw, 1);
                            const upCol = g.mode === "network" ? "#32ade6" : "#0a84ff";
                            for (let i = 0; i < data.length; ++i) {
                                const up = Math.max(0, Math.min(1, Number(data[i][0]) || 0));
                                const dn = Math.max(0, Math.min(1, Number(data[i][1]) || 0));
                                const x = gx + (offset + i) * step;
                                if (up > 0.01) {
                                    ctx.fillStyle = upCol;
                                    ctx.fillRect(x, mid - up * half, Math.max(1, step - 0.6), up * half);
                                }
                                if (dn > 0.01) {
                                    ctx.fillStyle = "#ff453a";
                                    ctx.fillRect(x, mid + 0.5, Math.max(1, step - 0.6), dn * half);
                                }
                            }
                        }
                        ctx.restore();
                        // Crisp glass rim around the live monitor tile.
                        rounded(rx + 0.5, ry + 0.5, rw - 1, rh - 1, cr);
                        ctx.strokeStyle = "rgba(255,255,255,0.22)";
                        ctx.lineWidth = Math.max(1, w * 0.015);
                        ctx.stroke();
                    }
                }
                layer.enabled: item.highlighted
                layer.effect: MultiEffect { brightness: -0.3 }
                transform: Translate {
                    x: dock.side === "left" ? item.hop : dock.side === "right" ? -item.hop : 0
                    y: dock.vertical ? 0 : -item.hop
                }
            }
            // What the app says of itself: its count on a red badge at the
            // icon's corner, and how far along something is across its foot.
            Badge {
                count: item.badge
                icon: dock.icon
            }
            IconProgress {
                progress: item.progress
                icon: dock.icon
            }
            // A launching app bounces until its window appears.
            SequentialAnimation {
                running: item.starting && Settings.dockBounce && !Settings.reduceMotion
                loops: Animation.Infinite
                alwaysRunToEnd: true
                NumberAnimation { target: item; property: "hop"; to: 16; duration: 300; easing.type: Easing.OutQuad }
                NumberAnimation { target: item; property: "hop"; to: 0; duration: 300; easing.type: Easing.InQuad }
            }

            // Minimized window preview card (macOS right-hand Dock section):
            // rounded Liquid Glass mini-window with traffic lights & bottom-right app badge.
            Item {
                visible: item.minimizedCard
                anchors.fill: parent

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.90
                    height: parent.height * 0.72
                    radius: Math.max(4, Math.round(5 * dock.proportion))
                    color: Theme.dark ? "#2c2b2a" : "#f7f7f7"
                    border.width: 0.75
                    border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.22)
                    clip: true

                    // Mini titlebar strip + 3 traffic lights.
                    Rectangle {
                        width: parent.width
                        height: Math.max(6, Math.round(8 * dock.proportion))
                        color: Theme.dark ? "#3a3837" : "#ececeb"
                        Row {
                            x: Math.max(3, Math.round(4 * dock.proportion))
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Math.max(1.5, 2 * dock.proportion)
                            Repeater {
                                model: [Theme.windowControls.close, Theme.windowControls.minimize, Theme.windowControls.zoom]
                                Rectangle {
                                    required property color modelData
                                    width: Math.max(2.5, 3 * dock.proportion)
                                    height: width
                                    radius: width / 2
                                    color: modelData
                                }
                            }
                        }
                    }

                    // Subtle content bars representing the minimized window body.
                    Column {
                        x: Math.max(4, Math.round(5 * dock.proportion))
                        y: Math.max(10, Math.round(13 * dock.proportion))
                        width: parent.width - 2 * x
                        spacing: Math.max(2.5, Math.round(3.5 * dock.proportion))
                        Repeater {
                            model: [0.76, 0.92, 0.64]
                            Rectangle {
                                required property real modelData
                                width: parent.width * modelData
                                height: Math.max(2, Math.round(2.5 * dock.proportion))
                                radius: height / 2
                                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.12)
                            }
                        }
                    }
                }

                // Bottom-right app badge identifying the minimized window's owner.
                IconImage {
                    visible: item.badgeIcon !== ""
                    anchors { right: parent.right; bottom: parent.bottom; rightMargin: -1; bottomMargin: 1 }
                    width: Math.max(16, Math.round(parent.width * 0.44))
                    height: width
                    source: item.badgeIcon
                }
            }

            // Folders in the Dock: a glyph on a frosted tile, the app icon's
            // superellipse, ringed with light that's brightest along the top.
            Shape {
                visible: item.glyph !== ""
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: "transparent"
                    fillGradient: LinearGradient {
                        y2: dock.icon
                        GradientStop { position: 0; color: Qt.rgba(1, 1, 1, Theme.dark ? 0.22 : 0.55) }
                        GradientStop { position: 1; color: Qt.rgba(1, 1, 1, Theme.dark ? 0.08 : 0.2) }
                    }
                    PathSvg { path: Icons.squircle(0, 0, dock.icon) }
                }
                ShapePath {
                    strokeColor: "transparent"
                    fillRule: ShapePath.OddEvenFill
                    fillGradient: LinearGradient {
                        y2: dock.icon
                        GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.85) }
                        GradientStop { position: 0.45; color: Qt.rgba(1, 1, 1, 0.2) }
                        GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.45) }
                    }
                    PathSvg { path: Icons.squircle(0, 0, dock.icon) + Icons.squircle(1.3, 1.3, dock.icon - 2.6) }
                }

                Icon {
                    anchors.centerIn: parent
                    name: item.glyph
                    size: 28 * dock.proportion
                    weight: 1.75
                    color: item.glyphColor
                }
            }
        }

        // Running-app dot: macOS 26 measured 4 pt circle centered vertically in the
        // bottom margin between icon bottom and Dock outer edge (6 pt from edge at 52 pt icon).
        Rectangle {
            visible: item.running && Settings.dockIndicators
            readonly property real edgeInset: Math.round((dock.pad - Theme.size.dock.indicator) / 2)
            x: dock.side === "left" ? -dock.pad + edgeInset
                : dock.side === "right" ? parent.width + dock.pad - edgeInset - width
                : (parent.width - width) / 2
            y: dock.vertical ? (parent.height - height) / 2 : parent.height + dock.pad - edgeInset - height
            width: Theme.size.dock.indicator
            height: width
            radius: width / 2
            color: item.attention ? Theme.color.palette.orange
                : Theme.dark ? Qt.rgba(1, 1, 1, 0.80) : Qt.rgba(0, 0, 0, 0.68)
        }

        MouseArea {
            id: area
            // Over the magnified icon, past the Dock.
            readonly property real past: (item.zoom - 1) * dock.icon
            anchors.fill: parent
            anchors.topMargin: dock.vertical ? 0 : -past
            anchors.rightMargin: dock.side === "left" ? -past : 0
            anchors.leftMargin: dock.side === "right" ? -past : 0
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onContainsMouseChanged: {
                if (containsMouse) tip.over = item;
                else if (tip.over === item) tip.over = null;
            }
            onClicked: mouse => {
                if (moving) {
                    moving = false;
                    return;
                }
                if (mouse.button === Qt.RightButton) item.menuRequested(mouse.x, mouse.y, (mouse.modifiers & Qt.AltModifier) !== 0);
                else if (mouse.button === Qt.MiddleButton) item.middleClicked();
                else item.clicked(mouse.modifiers);
            }
            onPressAndHold: if (!moving) item.menuRequested(mouseX, mouseY, false)

            // A press that moves past a few pixels drags the app.
            property point start
            property bool moving: false
            onPressed: mouse => {
                start = mapToItem(null, mouse.x, mouse.y);
                moving = false;
            }
            onPositionChanged: mouse => {
                if (!pressed || !item.draggable || !(mouse.buttons & Qt.LeftButton)) return;
                const at = mapToItem(null, mouse.x, mouse.y);
                const dx = at.x - start.x, dy = at.y - start.y;
                if (!moving && Math.hypot(dx, dy) < 6) return;
                moving = true;
                item.dragAlong = dock.vertical ? dy : dx;
                item.dragAcross = dock.side === "left" ? dx : dock.side === "right" ? -dx : -dy;
                item.dragMoved(item.dragAlong, item.dragAcross);
            }
            onReleased: {
                if (!moving) return;
                item.dragEnded();
                item.dragAlong = item.dragAcross = 0;
            }
            onCanceled: {
                if (!moving) return;
                moving = false;
                dock.dragFrom = dock.dragTo = -1;
                dock.dragOut = false;
                item.dragAlong = item.dragAcross = 0;
            }
        }

        // Pulled out of the Dock: it comes off when let go.
        Rectangle {
            visible: item.dragged && dock.dragOut
            anchors.horizontalCenter: lift.horizontalCenter
            y: lift.y - height - Theme.space.s2
            width: removeLabel.implicitWidth + 2 * 10
            height: removeLabel.implicitHeight + 2 * 3
            radius: Theme.radius.tooltip
            color: Theme.color.bg.elevated
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
            border.color: (Theme.increaseContrast || Theme.showBorders)
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : Theme.color.glass.edge

            Label {
                id: removeLabel
                anchors.centerIn: parent
                text: Tr.t("Remove")
                style: Theme.text.callout
            }
        }
    }
}
