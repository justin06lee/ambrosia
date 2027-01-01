import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import QtQuick
import Ambrosia
import org.ambrosia.glass
import "recent_docs.mjs" as RecentDocs
import "menubar_ink.mjs" as MenubarInk

// The menu bar: the Ambrosia menu, the focused app's name and its own menus
// on the left; apps' own status items, then status, search, the control
// center and the clock on the right; the clock opens Notification Center. Menus open on press, and once one is open, moving along the titles
// switches to theirs. Thin glass: the material's tint over the compositor's
// blur, or none. Which status items show, how the clock reads and whether the
// bar hides are Settings'; hiding, it slides off and the top edge brings it
// back. Under a full-screen window KWin covers it, unless it's told never to
// hide, on the layer above.
PanelWindow {
    id: bar

    // The focused app's menus, as it publishes them over DBus. Apps that
    // don't get a Window menu of ours.
    readonly property var appEntries: appMenu.item?.entries ?? []
    readonly property bool hasAppMenu: Apps.activeName !== "" && appEntries.length > 0
    // Match canonical menu titles across languages so per-app AMBROSIA_LANG overrides
    // never cause duplicate Window/Help entries or skip Edit/Window composition.
    function isKnownMenuTitle(text, canonical) {
        if (text === canonical || text === Tr.t(canonical))
            return true;
        if (canonical === "Window")
            return text === "윈도우" || text === "نافذة";
        if (canonical === "Help")
            return text === "도움말" || text === "مساعدة";
        if (canonical === "Edit")
            return text === "편집" || text === "تحرير" || text === "تعديل";
        return false;
    }
    // Help is the last title on a Mac, after Window, for every app: an
    // app's own, where it is its last, gives the rows under our field.
    readonly property var appHelp: hasAppMenu && bar.isKnownMenuTitle(appEntries[appEntries.length - 1]?.text, "Help") ? appEntries[appEntries.length - 1] : null
    readonly property var appTitles: !hasAppMenu ? [] : appEntries.filter(entry => entry !== appHelp && entry !== lifted.own)
    readonly property bool appHasWindowMenu: appTitles.some(entry => bar.isKnownMenuTitle(entry.text, "Window"))

    // Adaptive menu bar ink matching macOS 27.3: adapts to the top-strip luminance
    // behind the transparent menu bar (white over medium/dark wallpapers such as
    // Nectar Day, dark over very bright/white wallpapers or a frosted light bar).
    property real sampledTopLuminance: -1
    readonly property string sampledWallpaperUrl: {
        const wp = String(Settings.wallpaper || "").trim();
        if (wp.startsWith("/")) return FileKinds.url(wp);
        if (wp === "" || wp === "nectar")
            return FileKinds.url(Quickshell.shellDir + "/../wallpapers/nectar-" + (Theme.dark ? "night" : "day") + ".png");
        return "";
    }
    onSampledWallpaperUrlChanged: {
        sampledTopLuminance = -1;
        if (sampledWallpaperUrl !== "") {
            wpSampleCanvas.unloadImage(wpSampleCanvas.loadedUrl);
            wpSampleCanvas.loadedUrl = sampledWallpaperUrl;
            wpSampleCanvas.loadImage(sampledWallpaperUrl);
        }
    }
    readonly property bool lightInk: MenubarInk.useLightInk({
        dark: Theme.dark,
        menuBarBackground: Settings.menuBarBackground,
        reduceTransparency: Theme.reduceTransparency,
        wallpaper: Settings.wallpaper,
        sampledLuminance: bar.sampledTopLuminance,
    })
    readonly property color inkColor: lightInk ? "#ffffff" : Theme.color.label.primary

    Canvas {
        id: wpSampleCanvas
        visible: false
        width: 32
        height: 4
        property string loadedUrl: ""
        onImageLoaded: requestPaint()
        Component.onCompleted: {
            if (bar.sampledWallpaperUrl !== "") {
                loadedUrl = bar.sampledWallpaperUrl;
                loadImage(loadedUrl);
            }
        }
        onPaint: {
            const ctx = getContext("2d");
            if (!ctx || loadedUrl === "" || !isImageLoaded(loadedUrl)) return;
            ctx.clearRect(0, 0, width, height);
            try {
                // Draw the full image scaled into 32x64 so y=0..3 samples the top ~6% strip.
                ctx.drawImage(loadedUrl, 0, 0, width, 64);
                const img = ctx.getImageData(0, 0, width, height);
                if (img && img.data)
                    bar.sampledTopLuminance = MenubarInk.rgbaStripLuminance(img.data);
            } catch (e) {}
        }
    }

    // Over a full-screen window the bar is away and comes down when the
    // pointer reaches the top of the screen, as a Mac's. "desktop" hides on
    // the desktop and stays shown in full screen; "always" hides everywhere.
    readonly property bool onFull: Apps.fullScreenOn(bar.screen)
    readonly property bool overFull: (Settings.menuBarAutohide === "always" || Settings.menuBarAutohide === "fullscreen") && onFull
    readonly property bool hides: Settings.menuBarAutohide === "always"
        || (Settings.menuBarAutohide === "desktop" && !onFull)
        || overFull
    readonly property bool awake: !hides || hover.hovered || Popups.kind !== "" || Popups.searchOpen
    property bool asleep: false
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
        onTriggered: bar.asleep = true
    }
    HoverHandler { id: hover }
    // Asleep, only the top edge of the screen takes the pointer.
    Item {
        id: topEdge
        width: parent.width
        height: 2
    }

    anchors { top: true; left: true; right: true }
    implicitHeight: Settings.menuBarHeight
    // (Over a full-screen window it keeps no room of its own: on the layer
    // above, room kept would push that window down by as much.)
    exclusiveZone: hides ? 0 : Settings.menuBarHeight
    color: "transparent"
    WlrLayershell.layer: (Settings.menuBarAutohide === "never" || onFull) ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.namespace: "ambrosia-menubar"
    mask: Region { item: bar.asleep ? topEdge : sliding }
    BackgroundEffect.blurRegion: Region { item: Settings.menuBarBackground ? glass : null }

    function shows(owner) {
        return !(Settings.menuBarHidden ?? []).includes(owner);
    }
    // Focus, Sound and Now Playing show while they've something to say, or always.
    function always(owner) {
        return (Settings.menuBarAlways ?? []).includes(owner);
    }
    // ⌘-dragged status item reordering / dragging off the bar to hide (as on macOS).
    readonly property var defaultStatusOrder: ["input", "battery", "wifi", "bluetooth", "airdrop", "mirror", "display", "nowplaying", "sound", "hearing", "focus", "search"]
    readonly property var statusOrder: {
        const base = Array.from(Settings.menuBarOrder || []);
        const out = base.filter(k => defaultStatusOrder.includes(k));
        for (let i = 0; i < defaultStatusOrder.length; i++) {
            const k = defaultStatusOrder[i];
            if (out.includes(k)) continue;
            let insertAt = out.length;
            for (let j = i + 1; j < defaultStatusOrder.length; j++) {
                const idx = out.indexOf(defaultStatusOrder[j]);
                if (idx >= 0) { insertAt = idx; break; }
            }
            out.splice(insertAt, 0, k);
        }
        return out;
    }
    function moveStatusItem(key, delta) {
        const list = statusOrder.slice();
        const at = list.indexOf(key);
        const to = at + delta;
        if (at < 0 || to < 0 || to >= list.length) return;
        list.splice(at, 1);
        list.splice(to, 0, key);
        Settings.menuBarOrder = list;
    }
    function hideStatusItem(key) {
        const cur = [];
        const src = Settings.menuBarHidden ?? [];
        for (let i = 0; i < src.length; i++) cur.push(src[i]);
        if (!cur.includes(key))
            Settings.menuBarHidden = cur.concat([key]);
    }

    Loader {
        id: appMenu
        source: "file://" + Quickshell.shellDir + "/AppMenu.qml"
        onLoaded: {
            item.service = Qt.binding(() => Apps.menuService);
            item.path = Qt.binding(() => Apps.menuPath);
            item.appName = Qt.binding(() => Apps.activeName);
            item.appNameAlt = Qt.binding(() => Tr.t(Apps.activeName));
            item.appNameCanonical = Qt.binding(() => Apps.canonicalAppName(Apps.activeId));
        }
    }
    // The app's About, settings and Quit rows ({ about, settings, quit },
    // found by AppMenu.qml): they are shown in the menu named for the app,
    // and this bar's menus leave them out (Overlay.qml hands MenuView these).
    readonly property var lifted: hasAppMenu ? appMenu.item?.lifted ?? ({}) : ({})
    // While anything of ours is open over this screen (a menu, the control
    // center, a confirmation), an app that publishes a menu of its own name
    // is told that menu is open: our apps draw their own frames, and keep
    // them looking active while a menu of theirs is, as a Mac's front window
    // stays lit under the Apple menu or Control Center.
    QsMenuOpener { menu: Popups.kind !== "" && Popups.screen === bar.screen ? bar.lifted.own ?? null : null }

    property var recentDocs: []
    FileView {
        id: recentDocsFile
        path: (Quickshell.env("XDG_DATA_HOME") || (Quickshell.env("HOME") + "/.local/share")) + "/recently-used.xbel"
        watchChanges: true
        printErrors: false
        onLoaded: {
            const raw = text();
            bar.recentDocs = (raw && raw.length <= (8 << 20)) ? RecentDocs.parseRecentXbel(raw, 50) : [];
        }
        onFileChanged: reload()
        onLoadFailed: bar.recentDocs = []
    }

    // The shortcuts beside our own rows are the Mac-first keyboard's
    // (docs/keyboard.md): only chords that do the row's thing are named.
    function ambrosiaMenu() {
        const alt = Popups.optionHeld;
        const activeApp = Apps.activeName;
        const activeRow = Apps.activeRow;
        return [
            alt
                ? { text: Tr.t("System Information…"), icon: "computer", action: () => Session.launch("org.kde.kinfocenter") }
                : { text: Tr.t("About This Computer"), icon: "computer", action: () => Session.settings("about") },
            { separator: true },
            { text: Tr.t("System Settings…"), icon: "gear", action: () => Session.settings() },
            { text: Tr.t("App Store"), icon: "appstore", action: () => Session.launch("org.kde.discover") },
            { separator: true },
            {
                text: Tr.t("Recent Items"),
                submenu: () => {
                    const subAlt = Popups.optionHeld;
                    const out = [{ text: Tr.t("Applications"), heading: true, enabled: false }];
                    const limit = Math.max(0, Number(Settings.recentItemsLimit) || 0);
                    const list = Apps.recents ?? [];
                    const appCount = Math.min(limit, list.length);
                    if (appCount === 0) {
                        out.push({ text: Tr.t("None"), enabled: false });
                    } else {
                        for (let i = 0; i < appCount; i++) {
                            const id = list[i];
                            const entry = Apps.entryFor(id, "");
                            const fallback = id.replace(/\.desktop$/, "").split(".").pop();
                            const nice = entry?.name || (fallback.length > 0 ? fallback[0].toUpperCase() + fallback.slice(1) : id);
                            out.push(subAlt
                                ? { text: Tr.fmt("Show “%1” in Files", nice), action: () => Session.revealDesktop(id) }
                                : { text: nice, action: () => Apps.activateEntry(id) });
                        }
                    }
                    out.push({ separator: true });
                    out.push({ text: Tr.t("Documents"), heading: true, enabled: false });
                    const docs = bar.recentDocs ?? [];
                    const docCount = Math.min(limit, docs.length);
                    if (docCount === 0) {
                        out.push({ text: Tr.t("None"), enabled: false });
                    } else {
                        for (let i = 0; i < docCount; i++) {
                            const doc = docs[i];
                            out.push(subAlt
                                ? { text: Tr.fmt("Show “%1” in Files", doc.name), action: () => Session.reveal(doc.path) }
                                : { text: doc.name, action: () => Session.open(doc.path) });
                        }
                    }
                    out.push({ separator: true });
                    out.push({
                        text: Tr.t("Clear Menu"),
                        enabled: list.length > 0 || docs.length > 0,
                        action: () => {
                            Apps.clearRecents();
                            bar.recentDocs = [];
                            recentDocsFile.setText('<?xml version="1.0" encoding="UTF-8"?>\n<xbel version="1.0"/>\n');
                        }
                    });
                    return out;
                }
            },
            { separator: true },
            alt && activeApp !== "" && activeRow >= 0
                ? { text: Tr.fmt("Force Quit %1", activeApp), shortcut: "⇧⌥⌘⎋", action: () => Apps.forceQuit(activeRow) }
                : { text: Tr.t("Force Quit…"), shortcut: "⌥⌘⎋", action: () => Popups.toggleForceQuit(bar.screen) },
            { separator: true },
            { text: Tr.t("Sleep"), action: () => Session.sleep() },
            alt
                ? { text: Tr.t("Restart"), action: () => Session.restart() }
                : { text: Tr.t("Restart…"), action: () => Session.askRestart(bar.screen) },
            alt
                ? { text: Tr.t("Shut Down"), action: () => Session.shutDown() }
                : { text: Tr.t("Shut Down…"), action: () => Session.askShutDown(bar.screen) },
            { separator: true },
            { text: Tr.t("Lock Screen"), shortcut: "⌃⌘Q", action: () => Session.lock() },
            alt
                ? { text: Tr.fmt("Log Out %1", Session.userName), shortcut: "⌥⇧⌘Q", action: () => Session.logOut() }
                : { text: Tr.fmt("Log Out %1…", Session.userName), shortcut: "⇧⌘Q", action: () => Session.askLogOut(bar.screen) },
        ];
    }

    // The bold menu named for the app. With nothing focused it's the file
    // manager's, as the Mac shows Finder's.
    function appNameMenu() {
        const alt = Popups.optionHeld;
        if (Apps.activeName === "") return [
            { text: Tr.t("About Files"), action: () => Session.run(["ambrosia-files"]) },
            { separator: true },
            { text: Tr.t("New Window"), shortcut: "⌘N", action: () => Session.run(["ambrosia-files", "--new-window"]) },
            { separator: true },
            { text: Tr.t("Settings…"), shortcut: "⌘,", action: () => Session.settings() },
            { separator: true },
            (alt || !Session.warnEmptyTrash)
                ? {
                    text: Tr.t("Empty Trash"),
                    shortcut: alt ? "⌥⇧⌘⌫" : "⇧⌘⌫",
                    action: () => Session.emptyTrash(true)
                }
                : {
                    text: Tr.t("Empty Trash…"),
                    shortcut: "⇧⌘⌫",
                    action: () => Session.askEmptyTrash(bar.screen, true, false)
                },
            { separator: true },
            { text: Tr.t("Services"), submenu: () => bar.servicesMenu() },
            { separator: true },
            { text: Tr.t("Hide Others"), shortcut: "⌥⌘H", action: () => Apps.hideOthers() },
            { text: Tr.t("Show All"), action: () => Apps.showAll() },
        ];
        // The app's own About, settings and Quit are here, as on a Mac, by
        // a Mac's names and with the app's own shortcut; choosing one
        // chooses the app's row. An app with no Quit of its own has its
        // windows asked to close.
        const row = Apps.activeRow;
        const own = bar.lifted;
        const list = [];
        // An app's own menu of its name, row for row, read as it stands
        // now (a submenu in it is not shown).
        for (const item of own.own?.loadedChildren?.values ?? []) {
            if (item.isSeparator) list.push({ separator: true });
            else if (!item.hasChildren) list.push({ text: item.text, shortcut: item.shortcut, enabled: item.enabled,
                checked: item.checkState === Qt.Checked, action: () => item.triggered() });
        }
        if (list.length > 0) list.push({ separator: true });
        if (own.about) list.push(
            { text: Tr.fmt("About %1", Apps.activeName), enabled: own.about.enabled, action: () => own.about.triggered() },
            { separator: true });
        if (own.settings) list.push(
            { text: Tr.t("Settings…"), shortcut: own.settings.shortcut, enabled: own.settings.enabled, action: () => own.settings.triggered() },
            { separator: true });
        return list.concat([
            { text: Tr.t("Services"), submenu: () => bar.servicesMenu() },
            { separator: true },
            { text: Tr.fmt("Hide %1", Apps.activeName), shortcut: "⌘H", action: () => Apps.hideFront() },
            { text: Tr.t("Hide Others"), shortcut: "⌥⌘H", action: () => Apps.hideOthers() },
            { text: Tr.t("Show All"), action: () => Apps.showAll() },
            { separator: true },
            Popups.optionHeld
                ? { text: Tr.fmt("Force Quit %1", Apps.activeName), shortcut: "⌥⌘Q", action: () => Apps.forceQuit(row) }
                : { text: Tr.fmt("Quit %1", Apps.activeName), shortcut: "⌘Q", action: () => own.quit ? own.quit.triggered() : Apps.quit(row) },
        ]);
    }

    function servicesMenu() {
        return [
            { text: Tr.t("New Note"), action: () => Session.run(["ambrosia-notes", "--new"]) },
            { text: Tr.t("New Note from Clipboard"), action: () => Quickshell.execDetached(["sh", "-c",
                'umask 077; txt=$(wl-paste --no-newline 2>/dev/null | head -c 32000); '
                + 'if [ -n "$txt" ]; then dir="${XDG_RUNTIME_DIR:-/tmp}"; out=$(mktemp "$dir/ambrosia-note-XXXXXX.txt") || exit 1; printf "%s\\n" "$txt" > "$out"; ambrosia-notes -- "$out" >/dev/null 2>&1 & '
                + 'else ambrosia-notes --new >/dev/null 2>&1 & fi']) },
            { text: Tr.t("New TextEdit Document"), action: () => Session.run(["ambrosia-textedit", "--new"]) },
            { text: Tr.t("Open URL from Clipboard"), action: () => Quickshell.execDetached(["sh", "-c",
                'url=$(wl-paste --no-newline 2>/dev/null | head -n 1 | tr -d "\\r\\n" | sed "s/^[[:space:]]*//;s/[[:space:]]*$//"); '
                + 'case "$url" in http://*|https://*) xdg-open "$url" >/dev/null 2>&1 & ;; esac']) },
            { text: Tr.t("New Email from Clipboard"), action: () => Quickshell.execDetached(["sh", "-c",
                'body=$(wl-paste --no-newline 2>/dev/null | head -c 4000); '
                + 'enc=$(python3 -c "import sys,urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=\\"\\"))" "$body" 2>/dev/null) || exit 0; '
                + 'ambrosia-mail -- "mailto:?body=$enc" >/dev/null 2>&1 &']) },
            { text: Tr.t("Open Image from Clipboard in Preview"), action: () => Quickshell.execDetached(["sh", "-c",
                'umask 077; dir="${XDG_RUNTIME_DIR:-/tmp}"; '
                + 'for spec in "image/png:png" "image/jpeg:jpg" "image/webp:webp"; do '
                + 'mime=${spec%%:*}; ext=${spec#*:}; out=$(mktemp "$dir/ambrosia-clip-XXXXXX.$ext") || exit 1; '
                + 'if wl-paste --type "$mime" > "$out" 2>/dev/null && [ -s "$out" ]; then ambrosia-preview -- "$out" >/dev/null 2>&1 & exit 0; fi; '
                + 'rm -f -- "$out"; done; ambrosia-preview >/dev/null 2>&1 &']) },
            { text: Tr.t("Speak Clipboard Text"), action: () => Session.speakClipboard() },
            { text: Tr.t("Stop Speaking"), action: () => Session.stopSpeaking() },
            { text: Tr.t("Search Web for Clipboard"), action: () => Quickshell.execDetached(["sh", "-c",
                'q=$(wl-paste --no-newline 2>/dev/null | head -c 400 | tr "\\r\\n" " "); [ -n "$q" ] || exit 0; '
                + 'enc=$(python3 -c "import sys,urllib.parse; print(urllib.parse.quote_plus(sys.argv[1].strip()))" "$q" 2>/dev/null); [ -n "$enc" ] || exit 0; '
                + 'xdg-open "https://www.google.com/search?q=$enc" >/dev/null 2>&1 &']) },
            { separator: true },
            { text: Tr.t("Capture Screen…"), shortcut: "⇧⌘5", action: () => Session.run(["ambrosia", "screenshot", "bar"]) },
            { text: Tr.t("Extract Text from Screen"), action: () => Session.extractTextFromScreen() },
            { text: Tr.t("Pick Screen Color"), action: () => Session.pickScreenColor() },
            { text: Tr.t("Search with Spotlight"), shortcut: "⌘Space", action: () => Popups.toggleSearch(bar.screen) },
            { separator: true },
            { text: Tr.t("Services Settings…"), action: () => Session.settings("keyboard") },
        ];
    }

    function windowMenu() {
        const window = Apps.focusedWindow();
        const any = window.row >= 0;
        const alt = Popups.optionHeld;
        return [
            alt
                ? { text: Tr.t("Minimize All"), shortcut: "⌥⌘M", enabled: any, action: () => Apps.minimizeAll(window.row) }
                : { text: Tr.t("Minimize"), shortcut: "⌘M", enabled: any, action: () => Apps.minimizeWindow(window) },
            alt
                ? { text: Tr.t("Zoom All"), enabled: any, action: () => Apps.zoomAll(window.row) }
                : { text: Tr.t("Zoom"), enabled: any, action: () => Apps.zoomWindow(window) },
            { text: Tr.t("Fill"), shortcut: "⌃⌥↩", enabled: any, action: () => Apps.fillWindow(window) },
            { text: Tr.t("Center"), shortcut: "⌃⌥C", enabled: any, action: () => Apps.placeWindow(window, "Ambrosia Tile Center") },
            { separator: true },
            { text: Tr.t("Move & Resize"), enabled: any, submenu: () => Apps.placeEntries(window) },
            { text: Apps.activeFullScreen ? Tr.t("Exit Full Screen") : Tr.t("Enter Full Screen"), shortcut: "⌃⌘F", enabled: any, action: () => Apps.fullScreenWindow(window) },
            { separator: true },
            alt
                ? { text: Tr.t("Close All"), shortcut: "⌥⌘W", enabled: any, action: () => Apps.closeAll(window.row) }
                : { text: Tr.t("Close Window"), enabled: any, action: () => Apps.closeWindow(window) },
        ].concat(bar.windowsEnd(true));
    }
    // The end of any Window menu: a rule, then Apps.windowEntries.
    function windowsEnd(includeBringAll) {
        const rows = Apps.windowEntries(includeBringAll);
        return rows.length > 0 ? [{ separator: true }].concat(rows) : [];
    }
    // An app's own Window menu with what a Mac's has around the app's
    // rows: Fill and Center after its Zoom and Move & Resize under them,
    // and its windows at the end.
    function appWindowMenu(own) {
        const window = Apps.focusedWindow();
        const any = window.row >= 0;
        const alt = Popups.optionHeld;
        const list = [];
        let placed = false;
        let hasBringAll = false;
        for (const item of own) {
            if (!item) continue;
            const title = !item.isSeparator ? (item.text ?? "").trim() : "";
            if (title === "Bring All to Front") hasBringAll = true;
            if (alt && (title === "Minimize" || title === Tr.t("Minimize"))) {
                list.push({ text: Tr.t("Minimize All"), shortcut: "⌥⌘M", enabled: any, action: () => Apps.minimizeAll(window.row) });
                continue;
            }
            if (alt && (title === "Zoom" || title === Tr.t("Zoom"))) {
                list.push({ text: Tr.t("Zoom All"), enabled: any, action: () => Apps.zoomAll(window.row) });
            } else {
                list.push(item);
            }
            if (!placed && (title === "Zoom" || title === Tr.t("Zoom"))) {
                placed = true;
                list.push(
                    { text: Tr.t("Fill"), shortcut: "⌃⌥↩", enabled: any, action: () => Apps.fillWindow(window) },
                    { text: Tr.t("Center"), shortcut: "⌃⌥C", enabled: any, action: () => Apps.placeWindow(window, "Ambrosia Tile Center") },
                    { separator: true },
                    { text: Tr.t("Move & Resize"), enabled: any, submenu: () => Apps.placeEntries(window) },
                    { separator: true });
            }
        }
        const tail = bar.windowsEnd(!hasBringAll);
        if (any && !hasBringAll && tail.length === 0)
            list.push({ text: Tr.t("Bring All to Front"), enabled: any, action: () => Apps.activate(window.row) });
        return list.concat(tail);
    }

    // An app's own Edit menu ends as a Mac's does, with Start Dictation and Emoji & Symbols.
    function appEditMenu(own) {
        return Array.from(own).filter(item => item).concat([
            { separator: true },
            { text: Tr.t("Start Dictation…"), action: () => Session.settings("keyboard") },
            { text: Tr.t("Emoji & Symbols"), shortcut: "⌃⌘Space", action: () => Popups.toggleEmoji(bar.screen) },
        ]);
    }

    // Built-in Ambrosia Help Topics: searchable from every app's Help menu
    // alongside Menu Items, matching macOS's Help Topics section.
    readonly property var helpTopics: [
        { enTitle: "Tile Windows Side-by-Side", title: Tr.t("Tile Windows Side-by-Side"), keywords: ["tile", "split", "window", "resize", "arrange", "half", "quarter", "green"],
          body: Tr.t("Hover the green window button to open Move & Resize, drag a window to a screen edge, or press ⌃⌥←/→/↑/↓ (halves), ⌃⌥↩ (Fill), ⌃⌥C (Center), and ⌃⌥⌫ (Previous Size).") },
        { enTitle: "Use Split View in Mission Control", title: Tr.t("Use Split View in Mission Control"), keywords: ["split view", "mission control", "spaces", "desktop", "drag"],
          body: Tr.t("Open Mission Control (⌃↑ or 3-finger swipe up), then drag any window directly onto another window until the Split View badge appears to tile both side-by-side on a new Space.") },
        { enTitle: "Take a Screenshot or Screen Recording", title: Tr.t("Take a Screenshot or Screen Recording"), keywords: ["screenshot", "capture", "record", "video", "screen", "markup"],
          body: Tr.t("Press ⇧⌘3 for the full screen, ⇧⌘4 for a selection, or ⇧⌘5 for the Screenshot & Recording toolbar. Click the floating thumbnail to open Markup in Preview.") },
        { enTitle: "Spotlight Search & Quick Keys", title: Tr.t("Spotlight Search & Quick Keys"), keywords: ["spotlight", "search", "convert", "math", "currency", "weather", "timezone", "quick key"],
          body: Tr.t("Press ⌘Space to open Spotlight. Type math, currency or unit conversions, weather, timezone conversions (e.g. 3pm pst in kst), or Quick Keys like dm (Dark Mode), lk (Lock), sc (Screenshot), and fq (Force Quit).") },
        { enTitle: "Pin Folders & Stacks to the Dock", title: Tr.t("Pin Folders & Stacks to the Dock"), keywords: ["dock", "stack", "folder", "downloads", "pin", "fan", "grid", "list"],
          body: Tr.t("Right-click any Desktop folder and choose Add to Dock, or right-click the Dock divider ▸ Pinned Folders. Right-click any stack to switch between Fan, Grid, List, and Automatic views.") },
        { enTitle: "Customize Appearance, Accent & Liquid Glass", title: Tr.t("Customize Appearance, Accent & Liquid Glass"), keywords: ["dark", "light", "appearance", "accent", "glass", "tinted", "clear", "wallpaper"],
          body: Tr.t("Open System Settings ▸ Appearance to choose Light, Dark, or Auto, Accent Color, and Clear or Tinted Liquid Glass. Right-click any image on the Desktop, Dock Stack, or Files to Set Desktop Picture."),
          settingsPane: "appearance" },
        { enTitle: "Manage Control Center & Menu Bar Icons", title: Tr.t("Manage Control Center & Menu Bar Icons"), keywords: ["control center", "menu bar", "wifi", "bluetooth", "sound", "battery", "clock", "status"],
          body: Tr.t("Hold ⌘ and drag status icons to reorder the Menu Bar (or drag off to hide). Hold ⌥ while clicking Wi‑Fi, Battery, or Bluetooth for live diagnostics, or right-click any Control Center module to pin it."),
          settingsPane: "menubar" },
        { enTitle: "Force Quit an Unresponsive App", title: Tr.t("Force Quit an Unresponsive App"), keywords: ["force quit", "kill", "frozen", "hang", "relaunch", "escape"],
          body: Tr.t("Press ⌥⌘Esc or choose Ambrosia ▸ Force Quit… to inspect running apps, Relaunch Files, or force quit an unresponsive app.") },
        { enTitle: "Emoji, Symbols & Globe Key", title: Tr.t("Emoji, Symbols & Globe Key"), keywords: ["emoji", "symbols", "unicode", "character", "globe", "input", "keyboard"],
          body: Tr.t("Press ⌃⌘Space to open Emoji & Symbols (long-press or right-click for skin tones; click › for Unicode Symbols). Configure the Globe key in System Settings ▸ Keyboard."),
          settingsPane: "keyboard" },
        { enTitle: "Accessibility, Zoom & Reduce Motion", title: Tr.t("Accessibility, Zoom & Reduce Motion"), keywords: ["accessibility", "zoom", "invert", "contrast", "motion", "transparency", "mono", "audio"],
          body: Tr.t("Open System Settings ▸ Accessibility to enable Reduce Transparency, Increase Contrast, Reduce Motion, Invert Colors, Color Filters, Mono Audio, or Differentiate Without Color."),
          settingsPane: "accessibility" },
        { enTitle: "Stage Manager, Hot Corners & Desktop View Options", title: Tr.t("Stage Manager, Hot Corners & Desktop View Options"), keywords: ["stage manager", "hot corners", "desktop", "view options", "stacks", "quick note"],
          body: Tr.t("Enable Stage Manager in Control Center or System Settings ▸ Desktop & Dock to keep recent apps in a floating glass side strip. Right-click the Desktop or press ⌘J for Desktop View Options, and configure Hot Corners for Mission Control, Quick Note, Notification Center, or Sleep Display."),
          settingsPane: "dock" },
        { enTitle: "Customize Keyboard Shortcuts & Full Keyboard Access", title: Tr.t("Customize Keyboard Shortcuts & Full Keyboard Access"), keywords: ["keyboard", "shortcuts", "tab", "focus", "full keyboard access", "custom"],
          body: Tr.t("Open System Settings ▸ Keyboard ▸ Keyboard Shortcuts to record custom shortcuts or reset defaults. Use Tab, Shift-Tab, Space, and ⌘. to navigate buttons, alerts, and pop-up menus from the keyboard."),
          settingsPane: "keyboard" },
    ]

    function showHelpTopic(topic) {
        if (!topic) return;
        const opts = {
            glyph: "scoop",
            title: topic.title,
            text: topic.body,
            accept: topic.settingsPane ? Tr.t("Open Settings…") : Tr.t("Done"),
            alone: !topic.settingsPane,
            action: () => { if (topic.settingsPane) Session.settings(topic.settingsPane); },
        };
        Popups.confirm(bar.screen, opts);
    }

    function showAppHelp(appName) {
        const who = appName || "Ambrosia";
        const tips = {
            "Files": Tr.t("⌘N New Window · ⌘T New Tab · ⌥⌘N Smart Folder · Space Quick Look · ⌘I Get Info · ⇧⌘G Go to Folder · ⌘⌫ Move to Trash · ⌥⌘C Copy as Pathname."),
            "System Settings": Tr.t("⌘F Search Settings · ⌘[ / ⌘] Back & Forward · ⌘? Contextual Help for the current pane."),
            "Notes": Tr.t("⌘N New Note · ⌘F Find · ⌘3 Attachments · ⇧⌘L Checklist · ⌘K Add Link · ⌘P Print · ⇧⌘E Export PDF."),
            "TextEdit": Tr.t("⌘T Show Fonts · ⇧⌘C Show Colors · ⇧⌘T Plain/Rich Text · ⌘L Select Line · ⌘P Print · Edit ▸ Speech to read aloud."),
            "Preview": Tr.t("⇧⌘A Markup Toolbar · ⇧⌘F Slideshow · ` Loupe · ⌃⌘H Highlight · ⌘L/⌘R Rotate · ⌘0 Actual Size · ⌘9 Zoom to Fit."),
            "Photos": Tr.t("Space Open Viewer · ⌘E Auto Enhance · ⌘R Rotate Left · ⌘I Info · File ▸ Set Desktop Picture."),
            "Calendar": Tr.t("⌘N New Event · ⌘T Today · ⌘1/2/3/4 Day/Week/Month/Year · ⌘P Print."),
            "Reminders": Tr.t("⌘N New Reminder · ⌘I Show Info / Edit Smart List · ⌘F Search · ⌘P Print."),
            "Mail": Tr.t("⌘N New Message · ⌘R Reply · ⇧⌘R Reply All · ⇧⌘F Forward · ⇧⌘S Save As · ⌘P Print."),
            "Messages": Tr.t("⌘N New Message · ⌘1–4 Filter Senders · ⌘F Search Conversations · ⇧⌘S Export Transcript · ⌘P Print."),
            "Music": Tr.t("Space Play/Pause · ⌘←/→ Previous/Next · ⌘T Visualizer · ⇧⌘F Full-Screen Player · ⌥⌘N Smart Playlist · ⌘I Get Info."),
            "Calculator": Tr.t("⌘1 Basic · ⌘2 Scientific · ⌘3 Programmer · ⌘4 Math Notes · ⌥⌘C Convert · ⌃⌘S History · ⇧⌘S Save History."),
            "Activity Monitor": Tr.t("⌘1–4 Monitor Windows · ⌘I Inspect Process · ⌘R Refresh · ⌥⌘Q Quit Process · ⌘S Export Process List."),
            "Disk Utility": Tr.t("⌘1 Volumes / ⌘2 All Devices · ⇧⌘S Snapshots · ⇧⌘F First Aid · ⌘I Get Info · ⌘N Blank Image · ⌘E Eject."),
            "Font Book": Tr.t("⌘1 Grid · ⌘2 Samples · ⌘3 List · ⌘O Add Fonts · ⇧⌘E Export Fonts · ⌘I Info Pane · ⌘P Print."),
        };
        Popups.confirm(bar.screen, {
            glyph: "scoop",
            title: Tr.fmt("%1 Help", Tr.t(who)),
            text: Object.prototype.hasOwnProperty.call(tips, who)
                ? tips[who]
                : Tr.t("Type in the Help search field to find any menu command or Ambrosia Help Topic. Press ⌘Space for Spotlight or ⌃↑ for Mission Control."),
            accept: Tr.t("Done"),
            alone: true,
            action: () => {},
        });
    }

    function findHelpTopics(words) {
        const hits = [];
        for (const t of bar.helpTopics) {
            const hay = (t.title + " " + (t.enTitle || "") + " " + (t.keywords || []).join(" ") + " " + t.body).toLowerCase();
            if (words.every(w => hay.includes(w)))
                hits.push(t);
        }
        return hits.slice(0, 6).map(topic => ({
            text: topic.title,
            icon: "lightbulb",
            action: () => bar.showHelpTopic(topic),
        }));
    }

    // Help: a field that finds the rows of the menus, as a Mac's does, over
    // the app's own Help rows and built-in Ambrosia Help Topics.
    function helpMenu(own) {
        const words = Popups.query.trim().toLowerCase().split(/\s+/).filter(word => word !== "");
        if (words.length === 0) {
            const base = Array.from(own ?? []).filter(item => item);
            const hasOwnHelp = base.some(item => !item.isSeparator && !item.separator && /help$/i.test(String(item.text ?? "").trim()));
            if (hasOwnHelp) return base;
            const appName = Apps.activeName || Tr.t("Files");
            const extra = [
                { text: Tr.fmt("%1 Help", Tr.t(appName)), icon: "lightbulb", action: () => bar.showAppHelp(appName) },
                { text: Tr.t("Ambrosia Keyboard Shortcuts"), icon: "lightbulb", action: () => bar.showHelpTopic(bar.helpTopics[0]) },
            ];
            return base.length > 0 ? base.concat([{ separator: true }], extra) : extra;
        }
        const menuHits = bar.findRows(words);
        const topicHits = bar.findHelpTopics(words);
        if (menuHits.length === 0 && topicHits.length === 0)
            return [{ text: Tr.t("No Results"), enabled: false }];
        const out = [];
        if (menuHits.length > 0) {
            out.push({ text: Tr.t("Menu Items"), heading: true, enabled: false });
            for (const h of menuHits) out.push(h);
        }
        if (topicHits.length > 0) {
            if (out.length > 0) out.push({ separator: true });
            out.push({ text: Tr.t("Help Topics"), heading: true, enabled: false });
            for (const h of topicHits) out.push(h);
        }
        return out;
    }
    // Every row of every menu of the bar that does something, ours and the
    // app's, as { text, path, item }. An app's are read from what it has
    // sent (`loadedChildren`): a menu it fills only as it opens isn't in.
    function menuRows() {
        const all = [];
        const own = bar.lifted;
        const walk = (items, path) => {
            for (const item of items ?? []) {
                if (!item || item.isSeparator === true || item.separator === true || item.heading === true) continue;
                if (item === own.about || item === own.settings || item === own.quit) continue;
                const text = (item.text ?? "").trim();
                if (text === "") continue;
                if (item.hasChildren === true) {
                    if (path.length < 4) walk(item.loadedChildren?.values, path.concat([text]));
                } else if (typeof item.submenu === "function") {
                    if (path.length < 4) walk(item.submenu(), path.concat([text]));
                } else {
                    all.push({ text: text, path: path, item: item });
                }
            }
        };
        walk(bar.appNameMenu(), [Apps.activeName || Tr.t("Files")]);
        for (const top of bar.appTitles) {
            if (bar.isKnownMenuTitle(top.text, "Window")) walk(bar.appWindowMenu(top.loadedChildren?.values ?? []), [top.text]);
            else if (bar.isKnownMenuTitle(top.text, "Edit")) walk(bar.appEditMenu(top.loadedChildren?.values ?? []), [top.text]);
            else walk(top.loadedChildren?.values, [top.text]);
        }
        if (fileTitle.visible) walk(bar.desktopFileMenu(), ["File"]);
        if (editTitle.visible) walk(bar.desktopEditMenu(), ["Edit"]);
        if (viewTitle.visible) walk(bar.desktopViewMenu(), ["View"]);
        if (goTitle.visible) walk(bar.goMenu(), ["Go"]);
        if (windowTitle.visible) walk(bar.windowMenu(), ["Window"]);
        return all;
    }
    // The rows every word typed is found in, best first: a name that
    // starts with it, a word of the name that does, then anywhere in it.
    function findRows(words) {
        const found = [];
        for (const row of bar.menuRows()) {
            const name = row.text.toLowerCase();
            const parts = name.split(/[\s/&-]+/);
            let total = 0;
            for (const word of words) {
                const score = name.startsWith(word) ? 3 : parts.some(part => part.startsWith(word)) ? 2 : name.includes(word) ? 1 : 0;
                if (score === 0) {
                    total = 0;
                    break;
                }
                total += score;
            }
            if (total > 0) found.push({ row: row, score: total, at: found.length });
        }
        found.sort((a, b) => (b.score - a.score) || (a.at - b.at));
        return found.slice(0, 12).map(each => {
            const item = each.row.item;
            const entry = {
                text: each.row.text,
                shortcut: each.row.path.join(" ▸ "),
                menuPath: each.row.path,
                menuResult: true,
                enabled: item.enabled !== false,
            };
            // An app's row is chosen as its own menu would choose it.
            if (typeof item.triggered === "function") entry.triggered = () => item.triggered();
            else entry.action = item.action;
            return entry;
        });
    }

    function helpTargetFor(path) {
        if (!Array.isArray(path) || path.length === 0) return null;
        const top = path[0];
        if (top === (Apps.activeName || Tr.t("Files"))) return appName;
        for (let i = 0; i < titles.count; i++) {
            const item = titles.itemAt(i);
            if (item && item.text === top) return item;
        }
        if (fileTitle.visible && top === "File") return fileTitle;
        if (editTitle.visible && top === "Edit") return editTitle;
        if (viewTitle.visible && top === "View") return viewTitle;
        if (goTitle.visible && top === "Go") return goTitle;
        if (windowTitle.visible && top === "Window") return windowTitle;
        return null;
    }

    function timerMenu() {
        const heading = Timers.label !== "" ? `${Timers.label} — ${Timers.formatted}` : Tr.fmt("Timer — %1", Timers.formatted);
        return [
            { text: heading, enabled: false },
            { separator: true },
            { text: Timers.paused ? Tr.t("Resume") : Tr.t("Pause"), action: () => Timers.togglePause() },
            { text: Tr.t("Add 1 Minute"), action: () => Timers.addMinute() },
            { separator: true },
            { text: Tr.t("Cancel Timer"), action: () => Timers.cancel() },
        ];
    }

    function inputMenu() {
        const items = InputSources.layouts.map(layout => ({
            text: layout.longName,
            checked: layout.index === InputSources.current,
            action: () => InputSources.select(layout.index),
        }));
        if (items.length === 0) items.push({ text: InputSources.active.longName, checked: true, enabled: false });
        items.push({ separator: true });
        items.push({ text: Tr.t("Open Keyboard Settings…"), action: () => Session.settings("keyboard") });
        return items;
    }

    function desktopFileMenu() {
        const home = Quickshell.env("HOME") || "";
        const desk = home ? (home + "/Desktop") : "";
        return [
            { text: Tr.t("New Files Window"), shortcut: "⌘N", action: () => Session.run(["ambrosia-files", "--new-window"]) },
            { text: Tr.t("New Folder"), shortcut: "⇧⌘N", action: () => {
                if (!desk) return;
                Quickshell.execDetached(["sh", "-c",
                    'dir="$1"; mkdir -p -- "$dir" || exit 1; name="untitled folder"; n=2;'
                    + ' while { [ -e "$dir/$name" ] || [ -L "$dir/$name" ]; } && [ "$n" -lt 10000 ]; do name="untitled folder $n"; n=$((n + 1)); done;'
                    + ' if [ -e "$dir/$name" ] || [ -L "$dir/$name" ]; then exit 1; fi; mkdir -p -- "$dir/$name"', "sh", desk]);
            } },
            { text: Tr.t("New Smart Folder"), action: () => Session.run(["ambrosia-files", "--search"]) },
            { separator: true },
            { text: Tr.t("Open Desktop in Files"), action: () => { if (desk) Session.open(desk); } },
            { text: Tr.t("Get Info"), shortcut: "⌘I", action: () => { if (desk) Session.run(["ambrosia-files", "--info", desk]); } },
            { separator: true },
            { text: Tr.t("Find"), shortcut: "⌘F", action: () => Popups.toggleSearch(bar.screen) },
        ];
    }

    function desktopEditMenu() {
        return [
            { text: Tr.t("Undo"), shortcut: "⌘Z", enabled: false },
            { text: Tr.t("Redo"), shortcut: "⇧⌘Z", enabled: false },
            { separator: true },
            { text: Tr.t("Cut"), shortcut: "⌘X", enabled: false },
            { text: Tr.t("Copy"), shortcut: "⌘C", enabled: false },
            { text: Tr.t("Paste"), shortcut: "⌘V", enabled: false },
            { text: Tr.t("Select All"), shortcut: "⌘A", enabled: false },
            { separator: true },
            { text: Tr.t("Show Clipboard"), action: () => Popups.toggleSearch(bar.screen) },
            { separator: true },
            { text: Tr.t("Start Dictation…"), action: () => Session.settings("keyboard") },
            { text: Tr.t("Emoji & Symbols"), shortcut: "⌃⌘Space", action: () => Popups.toggleEmoji(bar.screen) },
        ];
    }

    function desktopViewMenu() {
        const stacks = Settings.desktopStacks;
        const grp = Settings.desktopStackGroup || "kind";
        const sort = Settings.desktopSort || "name";
        return [
            { text: Tr.t("Use Stacks"), shortcut: "⌃⌘0", checked: stacks, action: () => { Settings.desktopStacks = !Settings.desktopStacks; } },
            {
                text: Tr.t("Group Stacks By"),
                enabled: stacks,
                submenu: () => [
                    { text: Tr.t("Kind"), checked: grp === "kind", action: () => { Settings.desktopStackGroup = "kind"; } },
                    { text: Tr.t("Date Last Opened"), checked: grp === "opened", action: () => { Settings.desktopStackGroup = "opened"; } },
                    { text: Tr.t("Date Added"), checked: grp === "added", action: () => { Settings.desktopStackGroup = "added"; } },
                    { text: Tr.t("Date Modified"), checked: grp === "date" || grp === "modified", action: () => { Settings.desktopStackGroup = "date"; } },
                    { text: Tr.t("Date Created"), checked: grp === "created", action: () => { Settings.desktopStackGroup = "created"; } },
                    { text: Tr.t("Tags"), checked: grp === "tags", action: () => { Settings.desktopStackGroup = "tags"; } },
                ],
            },
            { separator: true },
            {
                text: Tr.t("Sort By"),
                submenu: () => [
                    { text: Tr.t("None"), checked: sort === "none", action: () => { Settings.desktopSort = "none"; } },
                    { separator: true },
                    { text: Tr.t("Name"), checked: sort === "name", action: () => { Settings.desktopSort = "name"; } },
                    { text: Tr.t("Kind"), checked: sort === "kind", action: () => { Settings.desktopSort = "kind"; } },
                    { text: Tr.t("Date Modified"), checked: sort === "date", action: () => { Settings.desktopSort = "date"; } },
                    { text: Tr.t("Size"), checked: sort === "size", action: () => { Settings.desktopSort = "size"; } },
                ],
            },
            { separator: true },
            { text: Tr.t("Show View Options"), shortcut: "⌘J", action: () => Popups.openDesktopViewOptions(bar.screen) },
        ];
    }

    function goMenu() {
        const home = Quickshell.env("HOME");
        const items = [
            { text: Tr.t("Home"), shortcut: "⇧⌘H", action: () => Session.open(home) },
            { text: Tr.t("Desktop"), shortcut: "⇧⌘D", action: () => Session.open(home + "/Desktop") },
            { text: Tr.t("Documents"), shortcut: "⇧⌘O", action: () => Session.open(home + "/Documents") },
            { text: Tr.t("Downloads"), shortcut: "⌥⌘L", action: () => Session.open(home + "/Downloads") },
            { text: Tr.t("Pictures"), action: () => Session.open(home + "/Pictures") },
            { text: Tr.t("Music"), action: () => Session.open(home + "/Music") },
        ];
        if (Popups.optionHeld)
            items.push({ text: Tr.t("Library"), action: () => Session.open(home + "/.local/share") });
        items.push(
            { separator: true },
            { text: Tr.t("Applications"), shortcut: "⇧⌘A", action: () => Session.open("/usr/share/applications") },
            { separator: true },
            { text: Tr.t("Trash"), action: () => Session.open("trash:/") },
        );
        return items;
    }

    readonly property var wifiDevice: Networking.devices.values.find(device => device.type === DeviceType.Wifi) ?? null

    // Look for networks while the Wi-Fi popover or menu is open; the list fills in.
    Binding {
        when: bar.wifiDevice !== null
        target: bar.wifiDevice
        property: "scannerEnabled"
        value: (Popups.menuOpen || Popups.kind === "statusPopover") && Popups.owner === "wifi" && Popups.screen === bar.screen
    }

    function wifiMenu() {
        const items = [{
            text: Tr.t("Wi-Fi"), checked: Networking.wifiEnabled,
            action: () => Networking.wifiEnabled = !Networking.wifiEnabled,
        }];
        if (Networking.wifiEnabled && wifiDevice) {
            const networks = wifiDevice.networks.values.slice()
                .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
                .slice(0, 10);
            if (networks.length > 0) items.push({ separator: true });
            for (const network of networks) items.push({
                text: network.name, checked: network.connected,
                action: () => bar.join(network),
            });
        }
        items.push({ separator: true });
        items.push({ text: Tr.t("Network Settings…"), action: () => Session.settings("network") });
        return items;
    }

    // Known and open networks connect at once; others ask for the password.
    function join(network) {
        if (network.connected) return;
        if (network.known || network.security === WifiSecurityType.Open) {
            network.connect();
            return;
        }
        Popups.confirm(bar.screen, {
            title: Tr.fmt("Enter the password for “%1”", network.name),
            accept: Tr.t("Join"), password: true,
            action: password => network.connectWithPsk(password),
        });
    }

    function batteryMenu() {
        const device = UPower.displayDevice;
        const pct = Math.round(Math.max(0, Math.min(1, Number(device?.percentage) || 0)) * 100);
        return [
            { text: Tr.fmt("Battery: %1%", pct), enabled: false },
            { separator: true },
            { text: Tr.t("Battery Settings…"), action: () => Session.settings("battery") },
        ];
    }

    function bluetoothMenu() {
        const adapter = Bluetooth.defaultAdapter;
        const items = [{
            text: Tr.t("Bluetooth"), checked: adapter?.enabled ?? false, enabled: !!adapter,
            action: () => { if (adapter) adapter.enabled = !adapter.enabled; },
        }];
        const connected = (Bluetooth.devices?.values ?? []).filter(device => device && device.connected);
        if (connected.length > 0) items.push({ separator: true });
        for (const device of connected) items.push({ text: device.name, checked: true, action: () => device.connected = false });
        items.push({ separator: true });
        items.push({ text: Tr.t("Bluetooth Settings…"), action: () => Session.settings("bluetooth") });
        return items;
    }

    function focusMenu() {
        return [
            { text: Tr.t("Do Not Disturb"), checked: Settings.doNotDisturb, action: () => Settings.doNotDisturb = !Settings.doNotDisturb },
            { separator: true },
            { text: Tr.t("Focus Settings…"), action: () => Session.settings("focus") },
        ];
    }

    function soundMenu() {
        const sinks = (Pipewire.nodes?.values ?? []).filter(node => node && node.isSink && !node.isStream && node.audio);
        const items = sinks.map(node => ({
            text: node.description || node.nickname || node.name,
            checked: node === Pipewire.defaultAudioSink,
            action: () => Pipewire.preferredDefaultAudioSink = node,
        }));
        if (items.length > 0) items.push({ separator: true });
        items.push({ text: Tr.t("Sound Settings…"), action: () => Session.settings("sound") });
        return items;
    }

    readonly property var player: (Mpris.players?.values ?? []).find(each => each && each.isPlaying) ?? (Mpris.players?.values ?? [])[0] ?? null
    // Active PipeWire microphone & camera capture apps (drives macOS green/orange/purple privacy dot beside Control Center).
    readonly property var micApps: {
        const out = [];
        for (const node of Pipewire.nodes?.values ?? []) {
            if (!node || !node.isStream || node.isSink || !node.audio) continue;
            const nm = String(node.properties?.["application.name"] || node.nickname || node.description || node.name || "").trim();
            if (!nm || /monitor|ambrosia/i.test(nm)) continue;
            if (!out.includes(nm)) out.push(nm);
        }
        return out;
    }
    readonly property var cameraApps: {
        const out = [];
        for (const node of Pipewire.nodes?.values ?? []) {
            if (!node || !node.isStream || node.isSink || node.audio) continue;
            const mc = String(node.properties?.["media.class"] || "");
            if (mc !== "Stream/Input/Video") continue;
            const nm = String(node.properties?.["application.name"] || node.nickname || node.description || node.name || "").trim();
            if (!nm || /ambrosia|spectacle|kwin/i.test(nm)) continue;
            if (!out.includes(nm)) out.push(nm);
        }
        return out;
    }
    readonly property bool micInUse: micApps.length > 0
    readonly property bool cameraInUse: cameraApps.length > 0
    readonly property bool privacyActive: cameraInUse || micInUse || Popups.recordingActive
    readonly property color privacyDotColor: cameraInUse ? "#30d158" : micInUse ? "#ff9500" : "#af52de"
    function nowPlayingMenu() {
        const player = bar.player;
        if (!player) return [{ text: Tr.t("Not Playing"), enabled: false }];
        const items = [
            { text: player.trackTitle || player.identity, enabled: false },
            { separator: true },
            { text: player.isPlaying ? Tr.t("Pause") : Tr.t("Play"), enabled: player.canTogglePlaying, action: () => player.togglePlaying() },
            { text: Tr.t("Next"), enabled: player.canGoNext, action: () => player.next() },
            { text: Tr.t("Previous"), enabled: player.canGoPrevious, action: () => player.previous() },
        ];
        return items;
    }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    readonly property string clockDatePart: ((Settings.clockWeekday ? "ddd " : "") + (Settings.clockDate ? "MMM d" : "")).trim()
    readonly property string clockFormat: {
        const time = (Settings.clock24 ? "HH:mm" : "h:mm") + (Settings.clockSeconds ? ":ss" : "")
            + (!Settings.clock24 && Settings.clockAmPm ? "\u202FAP" : "");
        return clockDatePart === "" ? time : clockDatePart + "  " + time;
    }
    readonly property string clockDisplayText: {
        const loc = Qt.locale();
        if (Settings.clockAnalog)
            return clockDatePart === "" ? "" : loc.toString(clock.date, clockDatePart);
        const formatted = loc.toString(clock.date, clockFormat);
        if (Settings.clockFlash && (clock.date.getSeconds() % 2 === 1))
            return formatted.replace(/:/g, "\u2008");
        return formatted;
    }

    // Opens the menu of a menu bar item, or closes it if it's the one open.
    function openFor(item, toggle) {
        if (toggle && Popups.menuOpen && Popups.owner === item.owner) {
            Popups.close();
            return;
        }
        const source = item.menu;
        if (!source) return;
        const x = Tr.isRtl
            ? Math.min(bar.width - 5, item.mapToItem(null, item.width, 0).x + 4)
            : Math.max(5, item.mapToItem(null, 0, 0).x - 4);
        Popups.openMenu(bar.screen, item.owner, source, x, 1, Tr.isRtl);
    }

    // The menus in order, for moving between them with the arrow keys.
    function menuItems() {
        const list = [logo, appName];
        for (let i = 0; i < titles.count; i++) list.push(titles.itemAt(i));
        if (fileTitle.visible) list.push(fileTitle);
        if (editTitle.visible) list.push(editTitle);
        if (viewTitle.visible) list.push(viewTitle);
        if (goTitle.visible) list.push(goTitle);
        if (windowTitle.visible) list.push(windowTitle);
        if (helpTitle.visible) list.push(helpTitle);
        return list.filter(item => item);
    }

    Connections {
        target: Popups
        function onOpenMenuBar(screen) {
            if (screen !== bar.screen) return;
            bar.openFor(logo, true);
        }
        function onStep(direction) {
            if (Popups.screen !== bar.screen) return;
            const items = bar.menuItems();
            const at = items.findIndex(item => item.owner === Popups.owner);
            if (at < 0) return;
            bar.openFor(items[(at + direction + items.length) % items.length], false);
        }
        function onHelpHover(path, text) {
            if (Popups.screen !== bar.screen) return;
            const target = bar.helpTargetFor(path);
            if (!target || !target.menu) {
                Popups.clearHelpPreview();
                return;
            }
            const x = Tr.isRtl ? target.mapToItem(null, target.width, 0).x : target.mapToItem(null, 0, 0).x;
            Popups.setHelpPreview(target.owner, target.menu, x, Theme.space.s0_5, text, Tr.isRtl);
        }
    }

    Item {
    id: sliding
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true
    width: parent.width
    height: parent.height
    y: bar.asleep ? -height : 0
    Behavior on y { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base; easing.type: Easing.InOutQuad } }

    Rectangle {
        id: glass
        anchors.fill: parent
        visible: Settings.menuBarBackground || Theme.reduceTransparency
        color: Theme.reduceTransparency ? (Theme.dark ? "#242322" : "#ececec") : (barPane.whole ? "transparent" : Theme.color.material.thin.tint)

        GlassPane {
            id: barPane
            anchors.fill: parent
            visible: !Theme.reduceTransparency
            material: Theme.dark && whole ? "thin_dark" : "thin"
        }

        // Subtle bottom separator when menuBarBackground is enabled, or crisp 1px edge in Increase Contrast / Show Borders.
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
            color: Theme.increaseContrast
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : Theme.showBorders
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.22))
                    : (Theme.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.06))
        }
    }

    // Crisp bottom hairline when Increase Contrast or Show Borders is active without menuBarBackground.
    Rectangle {
        visible: !glass.visible && (Theme.increaseContrast || Theme.showBorders)
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 1
        color: Theme.increaseContrast
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.22))
    }

    // A click on the empty bar closes an open menu.
    MouseArea {
        anchors.fill: parent
        onPressed: Popups.close()
    }

    Row {
        anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
        Accessible.role: Accessible.MenuBar
        Accessible.name: Tr.t("Application menu bar")

        MenuBarItem { id: logo; owner: "ambrosia"; accessibleName: Tr.t("Ambrosia"); icon: "scoop"; iconSize: 18; padding: 12; lightInk: bar.lightInk; inkColor: bar.inkColor; menu: bar.ambrosiaMenu }
        MenuBarItem { id: appName; owner: "app"; text: (!Apps.activeName || Apps.activeName === "Files" || Apps.activeName === "System Settings") ? Tr.t(Apps.activeName || "Files") : Apps.activeName; bold: true; leftPadding: 6; lightInk: bar.lightInk; inkColor: bar.inkColor; menu: bar.appNameMenu }
        Repeater {
            id: titles
            model: bar.appTitles

            MenuBarItem {
                required property var modelData
                required property int index
                owner: "menu:" + index
                text: modelData.text
                lightInk: bar.lightInk
                inkColor: bar.inkColor
                menu: bar.isKnownMenuTitle(modelData.text, "Window") ? ({ handle: modelData, compose: bar.appWindowMenu })
                    : bar.isKnownMenuTitle(modelData.text, "Edit") ? ({ handle: modelData, compose: bar.appEditMenu }) : modelData
            }
        }
        readonly property bool showDesktopMenus: Apps.activeName === "" || ((Apps.normAppId(Apps.activeId) === "org.ambrosia.files" || Apps.activeName === "Files") && bar.appTitles.length === 0)
        MenuBarItem { id: fileTitle; owner: "file"; visible: parent.showDesktopMenus; text: Tr.t("File"); lightInk: bar.lightInk; inkColor: bar.inkColor; menu: bar.desktopFileMenu }
        MenuBarItem { id: editTitle; owner: "edit"; visible: parent.showDesktopMenus; text: Tr.t("Edit"); lightInk: bar.lightInk; inkColor: bar.inkColor; menu: bar.desktopEditMenu }
        MenuBarItem { id: viewTitle; owner: "view"; visible: parent.showDesktopMenus; text: Tr.t("View"); lightInk: bar.lightInk; inkColor: bar.inkColor; menu: bar.desktopViewMenu }
        MenuBarItem { id: goTitle; owner: "go"; visible: parent.showDesktopMenus; text: Tr.t("Go"); lightInk: bar.lightInk; inkColor: bar.inkColor; menu: bar.goMenu }
        MenuBarItem { id: windowTitle; owner: "window"; visible: !bar.appHasWindowMenu; text: Tr.t("Window"); lightInk: bar.lightInk; inkColor: bar.inkColor; menu: bar.windowMenu }
        MenuBarItem {
            id: helpTitle
            owner: "menu:help"
            text: Tr.t("Help")
            lightInk: bar.lightInk
            inkColor: bar.inkColor
            menu: bar.appHelp ? ({ search: true, handle: bar.appHelp, compose: bar.helpMenu })
                : ({ search: true, build: () => bar.helpMenu([]) })
        }
    }

    Row {
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        Accessible.role: Accessible.ToolBar
        Accessible.name: Tr.t("System status bar")

        // Apps' own status items, left of ours as on a Mac. One is a menu
        // there: a press opens the app's menu where it has one, and does
        // what the app does on a click where it has none (the middle button
        // always does). An item its app calls passive has nothing to say.
        Repeater {
            model: SystemTray.items
            MenuBarItem {
                required property var modelData
                owner: "extra:" + modelData.id
                image: modelData.icon
                lightInk: bar.lightInk
                inkColor: bar.inkColor
                visible: modelData.status !== Status.Passive && bar.shows(owner)
                menu: modelData.hasMenu ? modelData.menu : null
                onPressed: modelData.activate()
                onMiddlePressed: modelData.secondaryActivate()
                // Held open, so the app's menu is read before the first press
                // and not during it.
                QsMenuOpener { menu: modelData.hasMenu ? modelData.menu : null }
                // Settings lists the items seen, to hide one by.
                Component.onCompleted: {
                    const id = modelData.id;
                    if (id && !Settings.menuBarExtras.some(each => each.split("\t")[0] === id))
                        Settings.menuBarExtras = Settings.menuBarExtras.concat([`${id}\t${modelData.tooltipTitle || modelData.title || id}`]);
                }
            }
        }
        // Live Screen Recording Stop indicator (0 px when idle; click to stop recording, matching macOS).
        // Stop button MUST stay visible whenever recording is active even if Screenshot Live Activity is off;
        // liveActivityScreenshot toggles the live elapsed-time counter readout.
        Item {
            id: recItem
            objectName: "menuBarRecordingStop"
            visible: Popups.recordingActive
            width: visible ? recRow.implicitWidth + (Settings.liveActivityScreenshot ? 14 : 10) : 0
            height: bar.height
            Accessible.role: Accessible.Button
            Accessible.name: Tr.t("Stop Screen Recording")

            Rectangle {
                anchors { fill: parent; topMargin: 3; bottomMargin: 3 }
                radius: 5
                color: recMa.containsMouse ? Qt.rgba(1, 0.23, 0.19, 0.26) : Qt.rgba(1, 0.23, 0.19, 0.14)
            }
            Row {
                id: recRow
                anchors.centerIn: parent
                spacing: 5
                Rectangle {
                    width: 14
                    height: 14
                    radius: 7
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#ff3b30"
                    Rectangle {
                        anchors.centerIn: parent
                        width: 5
                        height: 5
                        radius: 1
                        color: "#ffffff"
                    }
                }
                Label {
                    objectName: "menuBarRecordingTimer"
                    visible: Settings.liveActivityScreenshot
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        const s = Math.max(0, Popups.recordingSeconds);
                        const m = Math.floor(s / 60);
                        const r = s % 60;
                        return m + ":" + (r < 10 ? "0" : "") + r;
                    }
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.features: ({ "tnum": 1 })
                    color: bar.inkColor
                }
            }
            MouseArea {
                id: recMa
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        const x = recItem.mapToItem(null, recItem.width / 2, 0).x;
                        Popups.openMenu(bar.screen, "recording", [
                            { text: Tr.t("Stop Screen Recording"), action: () => Popups.stopRecording() },
                            { separator: true },
                            { text: Tr.t("Screenshot Options…"), action: () => Session.run(["ambrosia", "screenshot", "bar"]) },
                        ], x - 100, 0);
                    } else {
                        Popups.stopRecording();
                    }
                }
            }
        }
        // Live countdown timer pill (only visible while a Spotlight timer is active).
        MenuBarItem {
            owner: "timer"
            visible: Timers.active
            icon: "clock"
            iconSize: 14
            text: Timers.formatted
            lightInk: bar.lightInk
            inkColor: bar.inkColor
            textOpacity: Timers.paused ? 0.55 : 1
            iconOpacity: Timers.paused ? 0.55 : 1
            leftPadding: 8
            padding: 8
            menu: bar.timerMenu
            onMiddlePressed: Timers.togglePause()
        }
        // Reorderable macOS status items (⌘-drag left/right to reorder, ⌘-drag down to hide).
        Repeater {
            model: bar.statusOrder
            MenuBarItem {
                required property string modelData
                owner: modelData
                accessibleName: modelData === "input" ? Tr.t("Input Sources")
                    : modelData === "battery" ? Tr.t("Battery")
                    : modelData === "wifi" ? Tr.t("Wi-Fi")
                    : modelData === "bluetooth" ? Tr.t("Bluetooth")
                    : modelData === "airdrop" ? Tr.t("AirDrop")
                    : modelData === "mirror" ? Tr.t("Screen Mirroring")
                    : modelData === "display" ? Tr.t("Display")
                    : modelData === "nowplaying" ? Tr.t("Now Playing")
                    : modelData === "sound" ? Tr.t("Sound")
                    : modelData === "hearing" ? Tr.t("Hearing")
                    : modelData === "focus" ? Tr.t("Focus")
                    : Tr.t("Spotlight")
                reorderable: true
                badge: modelData === "input"
                lightInk: bar.lightInk
                inkColor: bar.inkColor
                iconSize: modelData === "wifi" ? 18 : Theme.size.menubar.icon
                leftPadding: modelData === "search" ? 9 : modelData === "wifi" ? 9 : 9.5
                padding: modelData === "search" ? 10 : modelData === "wifi" ? 9 : 9.5
                text: modelData === "input" ? InputSources.active.badge : ""
                leadingText: (modelData === "battery" && Settings.batteryPercentage)
                    ? `${Math.round(UPower.displayDevice.percentage * 100)}%` : ""
                icon: modelData === "input" ? ""
                    : modelData === "battery" ? "battery"
                    : modelData === "wifi" ? "wifi"
                    : modelData === "bluetooth" ? "bluetooth"
                    : modelData === "airdrop" ? "airdrop"
                    : modelData === "mirror" ? "screenMirroring"
                    : modelData === "display" ? "display"
                    : modelData === "nowplaying" ? (bar.player?.isPlaying ? "pause" : "play")
                    : modelData === "sound" ? (Pipewire.defaultAudioSink?.audio?.muted ? "speakerOff" : "speaker")
                    : modelData === "hearing" ? "headphones"
                    : modelData === "focus" ? "moon"
                    : "search"
                readonly property string popoverKind: modelData === "mirror" ? "displays" : modelData
                readonly property bool popoverItem: modelData === "wifi" || modelData === "bluetooth"
                    || modelData === "airdrop" || modelData === "mirror" || modelData === "display"
                    || modelData === "sound" || modelData === "hearing" || modelData === "battery" || modelData === "focus"
                    || modelData === "nowplaying"
                menu: modelData === "input" ? bar.inputMenu : null
                visible: {
                    if (!bar.shows(modelData)) return false;
                    if (modelData === "input") return bar.always("input") || InputSources.multiple;
                    if (modelData === "battery") return UPower.displayDevice.isLaptopBattery;
                    if (modelData === "wifi") return bar.wifiDevice !== null;
                    if (modelData === "bluetooth") return !!Bluetooth.defaultAdapter;
                    if (modelData === "airdrop") return bar.always("airdrop");
                    if (modelData === "mirror") return bar.always("mirror") || Quickshell.screens.length > 1;
                    if (modelData === "display") return bar.always("display") || Appearance.nightLight;
                    if (modelData === "nowplaying") return bar.always("nowplaying") || (Settings.liveActivityNowPlaying && bar.player !== null);
                    if (modelData === "sound") return bar.always("sound") || (Pipewire.nodes?.values ?? []).some(node => node && node.isStream && node.audio);
                    if (modelData === "hearing") return bar.always("hearing") || Settings.bgSoundsEnabled;
                    if (modelData === "focus") return bar.always("focus") || Settings.doNotDisturb;
                    return true;
                }
                iconOpacity: modelData === "wifi" ? (Networking.wifiEnabled && bar.wifiDevice?.connected ? 1 : 0.4)
                    : modelData === "bluetooth" ? (Bluetooth.defaultAdapter?.enabled ? 1 : 0.4)
                    : modelData === "airdrop" ? (Settings.airdrop !== "off" ? 1 : 0.45)
                    : modelData === "hearing" ? (Settings.bgSoundsEnabled ? 1 : 0.45) : 1
                active: modelData === "search" ? Popups.searchOpen
                    : ((Popups.menuOpen || Popups.kind === "statusPopover") && Popups.owner === popoverKind && Popups.screen === QsWindow.window?.screen)
                onPressed: {
                    if (modelData === "search") Popups.toggleSearch(bar.screen);
                    else if (popoverItem) Popups.toggleStatusPopover(bar.screen, popoverKind, mapToItem(null, width / 2, 0).x);
                }
                onAltPressed: {
                    if (modelData === "wifi" || modelData === "bluetooth" || modelData === "sound" || modelData === "battery" || modelData === "focus") {
                        Popups.close();
                        Session.settings(modelData);
                    } else if (modelData === "airdrop") {
                        Popups.close();
                        Session.settings("sharing");
                    } else if (modelData === "mirror" || modelData === "display") {
                        Popups.close();
                        Session.settings("displays");
                    } else if (modelData === "hearing") {
                        Popups.close();
                        Session.settings("accessibility");
                    } else if (modelData === "input") {
                        InputSources.next();
                    } else if (modelData === "search") {
                        Popups.toggleSearch(bar.screen);
                    } else if (popoverItem) {
                        Popups.toggleStatusPopover(bar.screen, popoverKind, mapToItem(null, width / 2, 0).x);
                    }
                }
                onMiddlePressed: {
                    if (modelData === "sound" && Pipewire.defaultAudioSink?.audio) {
                        Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted;
                    } else if (modelData === "nowplaying" && bar.player?.canTogglePlaying) {
                        bar.player.togglePlaying();
                    } else if (modelData === "focus") {
                        Settings.doNotDisturb = !Settings.doNotDisturb;
                        if (!Settings.doNotDisturb) Settings.dndUntil = 0;
                    } else if (modelData === "wifi") {
                        Networking.wifiEnabled = !Networking.wifiEnabled;
                    } else if (modelData === "bluetooth" && Bluetooth.defaultAdapter) {
                        Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
                    } else if (modelData === "airdrop") {
                        Settings.airdrop = Settings.airdrop === "off" ? "contacts" : "off";
                    } else if (modelData === "display") {
                        Appearance.setNightLight(!Appearance.nightLight);
                    } else if (modelData === "hearing") {
                        Settings.bgSoundsEnabled = !Settings.bgSoundsEnabled;
                    } else if (modelData === "input") {
                        InputSources.next();
                    }
                }
                onRightPressed: {
                    const items = [];
                    const paneMap = { wifi: "wifi", bluetooth: "bluetooth", airdrop: "sharing", mirror: "displays", display: "displays", sound: "sound", hearing: "accessibility", battery: "battery", focus: "focus", input: "keyboard", search: "spotlight", nowplaying: "sound" };
                    const labelMap = {
                        wifi: Tr.t("Wi‑Fi Settings…"),
                        bluetooth: Tr.t("Bluetooth Settings…"),
                        airdrop: Tr.t("AirDrop & Handoff Settings…"),
                        mirror: Tr.t("Display Settings…"),
                        display: Tr.t("Display Settings…"),
                        sound: Tr.t("Sound Settings…"),
                        hearing: Tr.t("Audio Settings…"),
                        battery: Tr.t("Battery Settings…"),
                        focus: Tr.t("Focus Settings…"),
                        input: Tr.t("Keyboard Settings…"),
                        search: Tr.t("Spotlight Settings…"),
                        nowplaying: Tr.t("Sound Settings…"),
                    };
                    if (modelData === "wifi") {
                        items.push({ text: Networking.wifiEnabled ? Tr.t("Turn Wi‑Fi Off") : Tr.t("Turn Wi‑Fi On"), action: () => { Networking.wifiEnabled = !Networking.wifiEnabled; } });
                        items.push({ separator: true });
                    } else if (modelData === "bluetooth" && Bluetooth.defaultAdapter) {
                        items.push({ text: Bluetooth.defaultAdapter.enabled ? Tr.t("Turn Bluetooth Off") : Tr.t("Turn Bluetooth On"), action: () => { Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled; } });
                        items.push({ separator: true });
                    } else if (modelData === "airdrop") {
                        items.push({ text: Tr.t("Receiving Off"), checked: Settings.airdrop === "off", action: () => { Settings.airdrop = "off"; } });
                        items.push({ text: Tr.t("Contacts Only"), checked: Settings.airdrop === "contacts", action: () => { Settings.airdrop = "contacts"; } });
                        items.push({ text: Tr.t("Everyone"), checked: Settings.airdrop === "everyone", action: () => { Settings.airdrop = "everyone"; } });
                        items.push({ separator: true });
                    } else if (modelData === "display") {
                        items.push({ text: Tr.t("Dark Mode"), checked: Settings.dark, action: () => Appearance.setDark(!Settings.dark) });
                        items.push({ text: Tr.t("Night Shift"), checked: Appearance.nightLight, action: () => Appearance.setNightLight(!Appearance.nightLight) });
                        items.push({ separator: true });
                    } else if (modelData === "nowplaying" && bar.player) {
                        if (bar.player.canTogglePlaying)
                            items.push({ text: bar.player.isPlaying ? Tr.t("Pause") : Tr.t("Play"), action: () => bar.player.togglePlaying() });
                        if (bar.player.canGoNext)
                            items.push({ text: Tr.t("Next Track"), action: () => bar.player.next() });
                        if (bar.player.canGoPrevious)
                            items.push({ text: Tr.t("Previous Track"), action: () => bar.player.previous() });
                        if (items.length > 0)
                            items.push({ separator: true });
                    } else if (modelData === "battery") {
                        items.push({ text: Tr.t("Show Percentage"), checked: Settings.batteryPercentage, action: () => { Settings.batteryPercentage = !Settings.batteryPercentage; } });
                        items.push({ separator: true });
                    } else if (modelData === "sound" && Pipewire.defaultAudioSink?.audio) {
                        items.push({ text: Pipewire.defaultAudioSink.audio.muted ? Tr.t("Unmute") : Tr.t("Mute"), action: () => { Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted; } });
                        items.push({ separator: true });
                    } else if (modelData === "hearing") {
                        items.push({ text: Settings.bgSoundsEnabled ? Tr.t("Turn Off Background Sounds") : Tr.t("Play Background Sounds"), action: () => { Settings.bgSoundsEnabled = !Settings.bgSoundsEnabled; } });
                        items.push({
                            text: Tr.t("Sound"),
                            submenu: () => [
                                { key: "Rain", label: Tr.t("Rain") },
                                { key: "Ocean", label: Tr.t("Ocean") },
                                { key: "Stream", label: Tr.t("Stream") },
                                { key: "Fire", label: Tr.t("Fire") },
                                { key: "Night", label: Tr.t("Night") },
                                { key: "Balanced Noise", label: Tr.t("Balanced Noise") },
                                { key: "Bright Noise", label: Tr.t("Bright Noise") },
                                { key: "Dark Noise", label: Tr.t("Dark Noise") },
                            ].map(s => ({
                                text: s.label,
                                checked: Settings.bgSoundKind === s.key,
                                action: () => { Settings.bgSoundKind = s.key; Settings.bgSoundsEnabled = true; }
                            }))
                        });
                        items.push({ separator: true });
                    } else if (modelData === "focus") {
                        items.push({ text: Tr.t("Do Not Disturb"), checked: Settings.doNotDisturb, action: () => { Settings.doNotDisturb = !Settings.doNotDisturb; if (!Settings.doNotDisturb) Settings.dndUntil = 0; } });
                        items.push({ separator: true });
                    }
                    if (paneMap[modelData])
                        items.push({ text: labelMap[modelData], action: () => Session.settings(paneMap[modelData]) });
                    items.push({ text: Tr.t("Menu Bar Settings…"), action: () => Session.settings("menubar") });
                    if (modelData !== "search") {
                        items.push({ separator: true });
                        items.push({ text: Tr.t("Hide from Menu Bar"), action: () => bar.hideStatusItem(modelData) });
                    }
                    const x = Math.max(8, Math.min(bar.width - 210, mapToItem(null, 0, 0).x));
                    Popups.openMenu(bar.screen, "status-ctx-" + modelData, items, x, 0);
                }
                onWheelStepped: delta => {
                    if (modelData === "sound" && Pipewire.defaultAudioSink?.audio) {
                        const a = Pipewire.defaultAudioSink.audio;
                        a.muted = false;
                        a.volume = Math.max(0, Math.min(1, a.volume + delta * 0.05));
                        Session.sound("audio-volume-change");
                    } else if (modelData === "display" && Brightness.available) {
                        Brightness.set(Math.max(0.05, Math.min(1, Brightness.value + delta * 0.05)));
                    } else if (modelData === "hearing") {
                        Settings.bgSoundVolume = Math.max(0, Math.min(1, Settings.bgSoundVolume + delta * 0.05));
                    }
                }
                onReordered: delta => bar.moveStatusItem(modelData, delta)
                onDraggedOff: bar.hideStatusItem(modelData)
            }
        }
        MenuBarItem {
            id: ccMenuItem
            owner: "controlCenter"; accessibleName: Tr.t("Control Center"); icon: "controls"; iconSize: 16; leftPadding: 10.5; padding: 10.5
            lightInk: bar.lightInk
            inkColor: bar.inkColor
            active: Popups.kind === "controlCenter" && Popups.screen === bar.screen
            onPressed: Popups.toggleControlCenter(bar.screen)
            onAltPressed: { Popups.close(); Session.settings("menubar"); }
            onRightPressed: {
                const items = [];
                if (bar.cameraInUse)
                    items.push({ text: Tr.fmt("Camera: %1", bar.cameraApps.join(", ")), enabled: false });
                if (bar.micInUse)
                    items.push({ text: Tr.fmt("Microphone: %1", bar.micApps.join(", ")), enabled: false });
                if (Popups.recordingActive) {
                    items.push({ text: Tr.t("Screen Recording Active"), enabled: false });
                    items.push({ text: Tr.t("Stop Screen Recording"), action: () => Popups.stopRecording() });
                }
                if (bar.privacyActive) {
                    items.push({ text: Tr.t("Privacy & Security Settings…"), action: () => Session.settings("privacy") });
                    items.push({ separator: true });
                }
                items.push(
                    { text: Tr.t("Edit Widgets…"), action: () => Popups.openEditWidgets(bar.screen) },
                    { text: Tr.t("Reset Menu Bar Order"), action: () => { Settings.menuBarOrder = bar.defaultStatusOrder.slice(); } },
                    { separator: true },
                    { text: Tr.t("Menu Bar Settings…"), action: () => Session.settings("menubar") },
                    { text: Tr.t("System Settings…"), action: () => Session.settings() }
                );
                Popups.openMenu(bar.screen, "cc-ctx", items, Math.max(8, Math.min(bar.width - 210, mapToItem(null, 0, 0).x)), 0);
            }
            onWheelStepped: delta => {
                if (Brightness.available)
                    Brightness.set(Math.max(0.05, Math.min(1, Brightness.value + delta * 0.05)));
            }
            // macOS privacy indicator dot (green = camera, orange = mic, purple = screen capture; 0 px when idle).
            // With Differentiate Without Color: mic becomes a square and screen capture a diamond.
            Rectangle {
                visible: bar.privacyActive
                anchors { right: parent.right; rightMargin: 4; top: parent.top; topMargin: 4 }
                width: 5
                height: 5
                radius: Theme.differentiateWithoutColor && !bar.cameraInUse ? 0.8 : 2.5
                rotation: Theme.differentiateWithoutColor && !bar.cameraInUse && !bar.micInUse ? 45 : 0
                color: bar.privacyDotColor
            }
        }
        // The clock opens Notification Center; Option-click or middle-click toggles Do Not Disturb (and dims while active, as on macOS).
        MenuBarItem {
            owner: "clock"
            active: Popups.kind === "notificationCenter" && Popups.screen === bar.screen
            lightInk: bar.lightInk
            inkColor: bar.inkColor
            textOpacity: Settings.doNotDisturb ? 0.55 : 1
            onPressed: Popups.toggleNotificationCenter(bar.screen)
            onAltPressed: {
                Settings.doNotDisturb = !Settings.doNotDisturb;
                if (!Settings.doNotDisturb)
                    Settings.dndUntil = 0;
            }
            onMiddlePressed: {
                Settings.doNotDisturb = !Settings.doNotDisturb;
                if (!Settings.doNotDisturb)
                    Settings.dndUntil = 0;
            }
            onRightPressed: {
                const items = [
                    { text: Tr.t("Do Not Disturb"), checked: Settings.doNotDisturb, action: () => { Settings.doNotDisturb = !Settings.doNotDisturb; if (!Settings.doNotDisturb) Settings.dndUntil = 0; } },
                    { text: Tr.t("Copy Date & Time"), action: () => Session.copyText(Qt.formatDateTime(clock.date, bar.clockFormat)) },
                    { separator: true },
                    { text: Tr.t("Analog Clock"), checked: Settings.clockAnalog, action: () => { Settings.clockAnalog = !Settings.clockAnalog; } },
                    { text: Tr.t("Show Seconds"), checked: Settings.clockSeconds, enabled: !Settings.clockAnalog, action: () => { Settings.clockSeconds = !Settings.clockSeconds; } },
                    { text: Tr.t("Flash Time Separators"), checked: Settings.clockFlash, enabled: !Settings.clockAnalog, action: () => { Settings.clockFlash = !Settings.clockFlash; } },
                    { text: Tr.t("Use 24-Hour Clock"), checked: Settings.clock24, enabled: !Settings.clockAnalog, action: () => { Settings.clock24 = !Settings.clock24; } },
                    { text: Tr.t("Show Date"), checked: Settings.clockDate, action: () => { Settings.clockDate = !Settings.clockDate; } },
                    { text: Tr.t("Show Day of Week"), checked: Settings.clockWeekday, action: () => { Settings.clockWeekday = !Settings.clockWeekday; } },
                    { separator: true },
                    { text: Tr.t("Edit Widgets…"), action: () => Popups.openEditWidgets(bar.screen) },
                    { text: Tr.t("Date & Time Settings…"), action: () => Session.settings("datetime") },
                    { text: Tr.t("Menu Bar Settings…"), action: () => Session.settings("menubar") },
                ];
                Popups.openMenu(bar.screen, "clock-ctx", items, Math.max(8, Math.min(bar.width - 210, mapToItem(null, 0, 0).x)), 0);
            }
            analogClock: Settings.clockAnalog
            clockDate: clock.date
            text: bar.clockDisplayText
            leftPadding: 10
            padding: 10
        }
    }
    }

    SystemClock {
        id: clock
        precision: (Settings.clockSeconds || Settings.clockFlash) ? SystemClock.Seconds : SystemClock.Minutes
    }
}
