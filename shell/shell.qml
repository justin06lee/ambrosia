// The Ambrosia shell, run by Quickshell: on every screen a wallpaper, the
// menu bar, Search and a layer for menus and the control center; the Dock,
// notification banners and the volume and brightness keys' display on the
// first screen. Everything visual comes
// from the generated `Ambrosia` Theme module.
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import Ambrosia

ShellRoot {
    id: root
    // The installed shell doesn't reload itself when its files change:
    // pacman replaces them one at a time, and a reload partway through finds
    // no shell.qml and stays down. After an upgrade a pacman hook restarts it
    // instead (session/ambrosia-shell-restart). Run from a checkout, it still
    // reloads as you edit.
    settings.watchFiles: !Quickshell.shellDir.startsWith("/usr/")

    // A trackpad's momentum and rubber band in the shell's lists, where the
    // module that brings it is installed (Scrolling.qml).
    Loader { source: "Scrolling.qml" }

    // The shell's look follows its settings.
    Binding { target: Theme; property: "dark"; value: Settings.dark }
    Binding { target: Theme; property: "accentName"; value: Settings.accent }
    Binding { target: Theme; property: "highlightName"; value: Settings.highlightColor }
    Binding { target: Theme; property: "reduceTransparency"; value: Settings.reduceTransparency }
    Binding { target: Theme; property: "reduceMotion"; value: Settings.reduceMotion }
    Binding { target: Theme; property: "increaseContrast"; value: Settings.increaseContrast }
    Binding { target: Theme; property: "showBorders"; value: Settings.showBorders }
    Binding { target: Theme; property: "differentiateWithoutColor"; value: Settings.differentiateWithoutColor }
    Binding { target: Theme; property: "glassTint"; value: Settings.glassTint }
    // Up from the start: it applies them and follows the night.
    readonly property bool nightLight: Appearance.nightLight
    // Keep Spotlight's rolling clipboard history active from session start.
    readonly property int clipboardCount: ClipboardHistory.count

    // Search takes the keyboard, and with it focus, from the app; menus keep
    // the app active, but its window may change under them. Either way the
    // menu bar keeps showing the app it opened on.
    Binding { target: Apps; property: "frozen"; value: Popups.kind !== "" || Popups.searchOpen }

    // Hold menu bar, Dock, and systemd session restore (Type=notify) until
    // the primary wallpaper has decoded and painted its first frame, with a
    // safety fallback so login never stalls on headless/missing wallpaper.
    property bool wallpaperReady: false
    property bool notifiedReady: false
    function markWallpaperReady() {
        if (!wallpaperReady) wallpaperReady = true;
        if (!notifiedReady) readyNotifyTimer.start();
    }
    Timer {
        id: readyNotifyTimer
        interval: 120
        onTriggered: {
            if (root.notifiedReady) return;
            root.notifiedReady = true;
            Quickshell.execDetached(["systemd-notify", "--ready"]);
        }
    }
    Timer {
        id: readyFallbackTimer
        interval: 4500
        running: !root.notifiedReady
        onTriggered: root.markWallpaperReady()
    }

    Variants {
        model: Quickshell.screens

        Scope {
            id: perScreen
            required property ShellScreen modelData

            Wallpaper {
                screen: perScreen.modelData
                onFirstPainted: root.markWallpaperReady()
            }
            MenuBar { id: bar; screen: perScreen.modelData; visible: root.wallpaperReady }
            Overlay { home: perScreen.modelData; bar: bar }
            Search { screen: perScreen.modelData; home: perScreen.modelData }
        }
    }

    // Made afresh when the first screen changes, as the menu bar is above: a
    // window whose screen went away doesn't come back on its own.
    Variants {
        model: Quickshell.screens.slice(0, 1)

        Dock {
            required property ShellScreen modelData
            screen: modelData
            visible: root.wallpaperReady
        }
    }
    // Stage Manager side strip (Settings.stageManager).
    Variants {
        model: Quickshell.screens.slice(0, 1)

        StageStrip {
            required property ShellScreen modelData
            screen: modelData
        }
    }
    // A new account's first minutes: a welcome, and the look it wants.
    Variants {
        model: Quickshell.screens.slice(0, 1)

        Welcome {
            required property ShellScreen modelData
            home: modelData
        }
    }
    // Install Ambrosia: the live image's assistant.
    Variants {
        model: Quickshell.screens.slice(0, 1)

        Installer {
            required property ShellScreen modelData
            home: modelData
        }
    }
    Notifications {}
    // What the volume and brightness keys show.
    Hud {}
    // ⇧⌘3 and ⇧⌘4: the picture to the Desktop, its thumbnail in the corner.
    Screenshot { id: shots }
    // Which keyboard layer the focused app gets (the Mac-first keyboard).
    KeyLayer {}
    // Accessibility ▸ Audio ▸ Background Sounds procedural ambient synthesizer.
    BackgroundSounds {}

    // Programs' requests for the password (polkit).
    Authorization {}

    // Floating independent Force Quit Applications window (⌥⌘Esc): stays open
    // on outside clicks and can be dragged anywhere on the screen.
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: fqWin
            required property ShellScreen modelData
            readonly property bool shown: Popups.forceQuitOpen && (Popups.forceQuitScreen === modelData || (!Popups.forceQuitScreen && modelData === Quickshell.screens[0]))
            property real offsetX: 0
            property real offsetY: 0
            // Float on WlrLayer.Overlay with Exclusive keyboard focus while open
            // and unobstructed so KWin immediately delivers Up/Down/Return/Escape
            // on ⌥⌘Esc / `ambrosia force-quit` with zero clicks; drop to WlrLayer.Top
            // + KeyboardFocus.None whenever any Overlay dialog (ConfirmDialog,
            // EmojiPicker, ControlCenter, Menu) or Spotlight opens so modal dialogs
            // sit cleanly above Force Quit and own keyboard focus.
            readonly property bool wantsFocus: Popups.kind === "" && !Popups.searchOpen && !Popups.welcomeOpen && !Popups.installerOpen
            property bool asking: false
            readonly property bool hasKeyboard: fqKeys.Window.active

            screen: modelData
            visible: shown
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: wantsFocus ? WlrLayer.Overlay : WlrLayer.Top
            WlrLayershell.namespace: "ambrosia-force-quit"
            WlrLayershell.keyboardFocus: (wantsFocus && asking) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            BackgroundEffect.blurRegion: fqPanel.blurArea
            mask: Region { item: fqPanel }

            onHasKeyboardChanged: {
                if (shown && wantsFocus && hasKeyboard) {
                    fqEnsureFocus.stop();
                    fqKeys.forceActiveFocus();
                } else if (shown && wantsFocus && asking && !hasKeyboard) {
                    fqEnsureFocus.restart();
                }
            }
            onWantsFocusChanged: {
                if (shown && wantsFocus) {
                    asking = true;
                    fqEnsureFocus.restart();
                    Qt.callLater(() => { if (fqWin.shown && fqWin.wantsFocus) fqKeys.forceActiveFocus(); });
                } else {
                    fqEnsureFocus.stop();
                    fqAskAgain.stop();
                }
            }
            Timer {
                id: fqEnsureFocus
                interval: 120
                onTriggered: {
                    if (fqWin.shown && fqWin.wantsFocus && fqWin.asking && !fqWin.hasKeyboard) {
                        fqWin.asking = false;
                        fqAskAgain.restart();
                    }
                }
            }
            Timer {
                id: fqAskAgain
                interval: 35
                onTriggered: {
                    fqWin.asking = true;
                    if (fqWin.shown && fqWin.wantsFocus)
                        fqKeys.forceActiveFocus();
                }
            }

            onShownChanged: {
                asking = shown;
                if (shown) {
                    offsetX = 0;
                    offsetY = 0;
                    fqEnsureFocus.restart();
                    Qt.callLater(() => { if (fqWin.shown) fqKeys.forceActiveFocus(); });
                } else {
                    fqEnsureFocus.stop();
                    fqAskAgain.stop();
                }
            }
            onVisibleChanged: {
                if (visible && shown) {
                    fqEnsureFocus.restart();
                    Qt.callLater(() => { if (fqWin.shown) fqKeys.forceActiveFocus(); });
                }
            }

            // Force a Wayland surface commit whenever `asking` or `wantsFocus` toggles
            // so KWin receives the updated zwlr_layer_surface_v1.set_keyboard_interactivity.
            Rectangle {
                width: 1
                height: 1
                color: (fqWin.wantsFocus && fqWin.asking) ? "#01000000" : "#02000000"
            }

            Item {
                id: fqKeys
                anchors.fill: parent
                focus: fqWin.shown
                Keys.onPressed: event => {
                    const shift = (event.modifiers & Qt.ShiftModifier) !== 0;
                    const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                    const alt = (event.modifiers & Qt.AltModifier) !== 0;
                    if (event.key === Qt.Key_Escape || (cmd && (event.key === Qt.Key_W || event.key === Qt.Key_Period))) { Popups.forceQuitOpen = false; event.accepted = true; }
                    else if (cmd && event.key === Qt.Key_A) { fqPanel.selectAll(); event.accepted = true; }
                    else if (event.key === Qt.Key_Up) { fqPanel.move(-1, shift); event.accepted = true; }
                    else if (event.key === Qt.Key_Down) { fqPanel.move(1, shift); event.accepted = true; }
                    else if (event.key === Qt.Key_Home) { fqPanel.jump(0, shift); event.accepted = true; }
                    else if (event.key === Qt.Key_End) { fqPanel.jump(fqPanel.running.length - 1, shift); event.accepted = true; }
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { fqPanel.accept(alt); event.accepted = true; }
                    else if (event.text.length === 1 && event.text.charCodeAt(0) >= 32 && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
                        fqPanel.typeAhead(event.text);
                        event.accepted = true;
                    }
                }
            }

            ForceQuit {
                id: fqPanel
                x: Math.max(8, Math.min(fqWin.width - width - 8, Math.round((fqWin.width - width) / 2 + fqWin.offsetX)))
                y: Math.max(Settings.menuBarHeight + 8, Math.min(fqWin.height - height - 8, Math.round((fqWin.height - height) / 2 - fqWin.height / 6 + fqWin.offsetY)))
                onDragMoved: (dx, dy) => {
                    fqWin.offsetX += dx;
                    fqWin.offsetY += dy;
                }
            }
        }
    }

    // Main-thread Spotlight acknowledgment file (Round AEU): written directly
    // from quickshell's Qt event loop when a `search\t<seq>` command arrives so
    // KWin's GlassEffect can distinguish an alive-but-slow shell (1–4 s open)
    // from a deadlocked shell (0 CPU progress and no main-thread ack).
    FileView {
        id: searchAckFile
        path: String(Quickshell.env("XDG_RUNTIME_DIR") || "") !== ""
            ? (Quickshell.env("XDG_RUNTIME_DIR") + "/ambrosia-search.ack") : ""
        printErrors: false
    }
    property bool searchDelayPending: false
    Timer {
        id: searchDelayTimer
        repeat: false
        onTriggered: {
            if (!root.searchDelayPending) return;
            root.searchDelayPending = false;
            shellIpc.search();
        }
    }

    // Fast private FIFO command channel ($XDG_RUNTIME_DIR/ambrosia-shell.cmd, 0600)
    // so /usr/bin/ambrosia and running native apps can invoke shell actions (Search,
    // activateApp, Control Center, etc.) in <2 ms without cold-starting a 70 MB
    // quickshell ipc client process.
    Process {
        id: cmdFifo
        running: String(Quickshell.env("XDG_RUNTIME_DIR") || "") !== ""
        command: ["sh", "-c",
            'umask 077; rt="${XDG_RUNTIME_DIR:-}"; [ -n "$rt" ] && [ -d "$rt" ] || exit 0; '
            + "fifo=\"$rt/ambrosia-shell.cmd\"; trap 'rm -f -- \"$fifo\"' EXIT INT TERM HUP PIPE; "
            + 'rm -f -- "$fifo"; mkfifo -m 600 -- "$fifo" || exit 0; '
            + 'exec 3<>"$fifo"; while IFS= read -r line <&3; do printf "%s\\n" "$line" || break; done']
        stdout: SplitParser {
            onRead: line => {
                const raw = String(line ?? "");
                if (raw === "" || raw.length > 1024) return;
                const parts = raw.split("\t");
                const cmd = parts[0] || "";
                if (cmd === "search") {
                    const seq = parts[1] || "";
                    if (seq !== "" && searchAckFile.path !== "")
                        searchAckFile.setText("ack:" + seq + "\n");
                    const delayMs = Math.max(0, Math.min(5000, parseInt(Quickshell.env("AMBROSIA_SEARCH_DELAY_MS") || "0", 10) || 0));
                    if (delayMs > 0 && !Popups.searchOpen) {
                        root.searchDelayPending = true;
                        searchDelayTimer.interval = delayMs;
                        searchDelayTimer.restart();
                    } else {
                        root.searchDelayPending = false;
                        searchDelayTimer.stop();
                        shellIpc.search();
                    }
                }
                else if (cmd === "searchClose") {
                    root.searchDelayPending = false;
                    searchDelayTimer.stop();
                    Popups.searchOpen = false;
                }
                else if (cmd === "searchType") { if (Popups.searchOpen && parts.length > 1) Popups.searchType(parts.slice(1).join("\t")); }
                else if (cmd === "searchBackspace") { if (Popups.searchOpen) Popups.searchBackspace(); }
                else if (cmd === "searchSubmit") { if (Popups.searchOpen) Popups.searchSubmit(); }
                else if (cmd === "searchFocus") { if (Popups.searchOpen) Popups.searchFocus(); }
                else if (cmd === "menuBar") shellIpc.menuBar();
                else if (cmd === "controlCenter") shellIpc.controlCenter();
                else if (cmd === "notificationCenter") shellIpc.notificationCenter();
                else if (cmd === "quickNote") shellIpc.quickNote();
                else if (cmd === "sleepDisplay") shellIpc.sleepDisplay();
                else if (cmd === "forceQuit") shellIpc.forceQuit();
                else if (cmd === "logOut") shellIpc.logOut();
                else if (cmd === "emoji") shellIpc.emoji();
                else if (cmd === "inputSwitch") shellIpc.inputSwitch();
                else if (cmd === "globe") shellIpc.globe();
                else if (cmd === "accessibilityShortcut") shellIpc.accessibilityShortcut();
                else if (cmd === "welcome") shellIpc.welcome();
                else if (cmd === "install") shellIpc.install();
                else if (cmd === "quit") shellIpc.quit();
                else if (cmd === "screenshot") shellIpc.screenshot(parts[1] || "screen");
                else if (cmd === "windowMenu") shellIpc.windowMenu(parseInt(parts[1] || "0", 10) || 0, parseInt(parts[2] || "0", 10) || 0);
                else if (cmd === "windowMenuLocal") shellIpc.windowMenuLocal(parseInt(parts[1] || "0", 10) || 0, parseInt(parts[2] || "0", 10) || 0);
                else if (cmd === "activateApp") shellIpc.activateApp(parts[1] || "", parts[2] || "");
                else if (cmd === "restoringApp") Apps.markRestoringApp(parts[1] || "");
            }
        }
    }

    // `ambrosia search`, `ambrosia control-center`, `ambrosia force-quit`
    // and the rest (see session/ambrosia): what the keyboard shortcuts run.
    IpcHandler {
        id: shellIpc
        target: "shell"

        function primaryScreen() {
            return (Quickshell.screens && Quickshell.screens.length > 0) ? Quickshell.screens[0] : null;
        }
        function search(): void {
            const s = primaryScreen();
            if (s) Popups.toggleSearch(s);
        }
        function menuBar(): void {
            const s = primaryScreen();
            if (s) Popups.openMenuBar(s);
        }
        function controlCenter(): void {
            const s = primaryScreen();
            if (s) Popups.toggleControlCenter(s);
        }
        function notificationCenter(): void {
            const s = primaryScreen();
            if (s) Popups.toggleNotificationCenter(s);
        }
        function quickNote(): void {
            Session.run(["ambrosia-notes", "--quicknote"]);
        }
        function sleepDisplay(): void {
            Quickshell.execDetached(["kscreen-doctor", "--dpms", "off"]);
        }
        function forceQuit(): void {
            const s = primaryScreen();
            if (s) Popups.toggleForceQuit(s);
        }
        // ⇧⌘Q: the Ambrosia menu's Log Out…, asked the same way.
        function logOut(): void {
            const s = primaryScreen();
            if (s) Session.askLogOut(s);
        }
        // ⌃⌘Space: the emoji picker, on the screen the app in front is on.
        function emoji(): void {
            const s = primaryScreen();
            if (s) Popups.toggleEmoji(s);
        }
        // ⌃Space / Hangul key: switch to next configured keyboard input source.
        function inputSwitch(): void {
            InputSources.next();
        }
        // Globe / Fn key (System Settings ▸ Keyboard ▸ "Press 🌐 key to").
        function globe(): void {
            const act = Settings.globeKeyAction;
            if (act === "emoji") {
                const s = primaryScreen();
                if (s) Popups.toggleEmoji(s);
            } else if (act === "input") InputSources.next();
            else if (act === "dictation") Session.settings("keyboard");
        }
        // ⌥⌘F5 (System Settings ▸ Accessibility ▸ Shortcut): toggles the chosen real feature.
        function accessibilityShortcut(): void {
            if (!Settings.a11yShortcut) return;
            const feat = String(Settings.a11yShortcutFeature || "invertColors");
            if (feat === "increaseContrast") {
                Settings.increaseContrast = !Settings.increaseContrast;
            } else if (feat === "reduceTransparency") {
                Settings.reduceTransparency = !Settings.reduceTransparency;
            } else if (feat === "reduceMotion") {
                const next = !Settings.reduceMotion;
                Settings.reduceMotion = next;
                Quickshell.execDetached(["kwriteconfig6", "--file", "kdeglobals", "--group", "KDE", "--key", "AnimationDurationFactor", next ? "0" : "1", "--notify"]);
            } else if (feat === "zoom") {
                Quickshell.execDetached(["sh", "-c", "if qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded zoom 2>/dev/null | grep -qx true; then qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect zoom; kwriteconfig6 --file kwinrc --group Plugins --key zoomEnabled false --notify; else kwriteconfig6 --file kwinrc --group Plugins --key zoomEnabled true --notify; qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect zoom; fi"]);
            } else if (feat === "colorFilters") {
                Quickshell.execDetached(["sh", "-c", "if qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded colorblindnesscorrection 2>/dev/null | grep -qx true; then qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect colorblindnesscorrection; kwriteconfig6 --file kwinrc --group Plugins --key colorblindnesscorrectionEnabled false --notify; else kwriteconfig6 --file kwinrc --group Plugins --key colorblindnesscorrectionEnabled true --notify; qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect colorblindnesscorrection; fi"]);
            } else if (feat === "invertColors") {
                Quickshell.execDetached(["sh", "-c", "if qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded invert 2>/dev/null | grep -qx true; then qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect invert; kwriteconfig6 --file kwinrc --group Plugins --key invertEnabled false --notify; else kwriteconfig6 --file kwinrc --group Plugins --key invertEnabled true --notify; qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect invert; qdbus6 org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut Invert; fi"]);
            }
        }
        // The welcome a new account gets, again.
        function welcome(): void {
            Popups.welcomeOpen = true;
        }
        // Install Ambrosia (the live image's /usr/local/bin/ambrosia-install asks).
        function install(): void {
            Popups.installerOpen = true;
        }
        // ⌘Q for an app with no Quit of its own on Ctrl+Q: every window of
        // the app in front is asked to close.
        function quit(): void {
            if (Apps.activeRow >= 0) Apps.quit(Apps.activeRow);
        }
        function screenshot(kind: string): void {
            shots.take(kind);
        }
        // The green light of a window's frame, with the pointer resting on
        // it: opens the visual macOS 26 Liquid Glass Move & Resize tile popover.
        function windowMenu(x: int, y: int): void {
            const window = Apps.focusedWindow();
            const screens = Quickshell.screens ?? [];
            const screen = screens.find(s => x >= s.x && x < s.x + s.width && y >= s.y && y < s.y + s.height) ?? primaryScreen();
            if (!screen) return;
            Popups.openTilePopover(screen, window, x - screen.x, y - screen.y - Settings.menuBarHeight);
        }
        // Frameless Wayland native apps don't know their global window origin,
        // so they pass the green light's window-local (lx, ly) and the shell
        // adds the focused window's compositor geometry.
        function windowMenuLocal(lx: int, ly: int): void {
            const g = Apps.focusedGeometry();
            const gx = (g ? g.x : 0) + lx;
            const gy = (g ? g.y : 0) + ly;
            windowMenu(gx, gy);
        }
        // Brings an already-running app forward (un-minimising it if all its
        // windows are minimised), without re-launching if it has no windows.
        function activateApp(entryId: string, title: string): void {
            if (Popups.searchOpen) return;
            Apps.activateEntry(entryId, false, title);
        }
    }
}
