pragma Singleton
import Quickshell
import QtQuick

// What transient UI is open, and on which screen: menus, the control center,
// a confirmation, the notification center, the search window. Each screen's Overlay draws whatever is
// open on it; only one thing is open at a time.
Singleton {
    id: popups

    // "" (nothing), "menu", "tile", "controlCenter", "notificationCenter", "stack",
    // "forceQuit", "emoji" or "confirm".
    property string kind: ""
    property ShellScreen screen: null

    // Open menus, outermost first: { entries | build | handle, x, y }, with x
    // and y relative to the screen. `entries` is a list of plain items (see
    // MenuView); `build` a function returning one, re-run while the menu is
    // open as what it reads changes (the Wi-Fi networks); `handle` an app's
    // own menu (QsMenuHandle).
    property var levels: []
    // True while Option (Alt) is held with a menu or popover open, flipping
    // macOS alternate menu rows (e.g. Restart… -> Restart, Quit -> Force Quit).
    property bool optionHeld: false
    // The menu bar title or Dock app whose menu is open.
    property string owner: ""
    // What is typed into the open menu's field, where it has one (Help's:
    // a level with `search`); the menu's rows are made from it.
    property string query: ""
    onQueryChanged: if (query.trim() === "") helpPreview = null
    // When hovering/selecting a Help search result, the target menu opens
    // simultaneously with an animated blue pointer arrow at `targetText`.
    property var helpPreview: null
    signal helpHover(var path, string text)

    // The open confirmation: { title, text, accept, action }.
    property var confirmation: null
    // The Dock stack that is open, while kind is "stack" (see toggleStack).
    property var stack: null
    // The green-light tiling popover, while kind is "tile".
    property var tile: null
    // The Menu Bar / Control Center status popover ("sound"|"wifi"|"bluetooth"|"battery"|"focus").
    property var statusPopover: null

    property bool searchOpen: false
    signal searchType(string text)
    signal searchBackspace()
    signal searchSubmit()
    signal searchFocus()
    property bool ncEditWidgets: false
    property bool forceQuitOpen: false
    property ShellScreen forceQuitScreen: null
    // Active screen recording state (driven by Screenshot.qml, rendered in MenuBar.qml).
    property bool recordingActive: false
    property int recordingSeconds: 0
    signal stopRecordingRequested()
    function stopRecording() { stopRecordingRequested(); }
    // A new account's welcome (Welcome.qml), which covers the first screen.
    property bool welcomeOpen: false
    // The live image's installer (Installer.qml), which covers it too.
    property bool installerOpen: false
    property ShellScreen searchScreen: null

    readonly property bool menuOpen: kind === "menu"

    // Left or right arrow in an open menu: the menu bar opens its neighbor.
    signal step(int direction)
    // Ctrl+F2 / `ambrosia menu-bar`: open the menu bar for keyboard-only use.
    signal openMenuBar(var screen)

    // What a menu is made of: rows of ours (a list, or a function that
    // builds one as it opens), an app's own menu (its handle), or an
    // app's menu with rows of ours among its own ({ handle, compose }:
    // `compose` takes the app's rows and gives back the menu's). Said the
    // long way ({ build } or { handle, compose }) it may have `search`: a
    // field over its rows, what is typed there in `query`.
    function levelFor(source) {
        if (typeof source === "function") return { build: source };
        if (Array.isArray(source)) return { entries: source };
        if (source && typeof source.build === "function") return { build: source.build, search: source.search === true };
        if (source && typeof source.compose === "function")
            return { handle: source.handle, compose: source.compose, search: source.search === true };
        return { handle: source };
    }

    function openTilePopover(screen, window, x, y) {
        const target = defaultScreen(screen);
        if (!target) return;
        searchOpen = false;
        query = "";
        popups.screen = target;
        popups.owner = "places";
        levels = [];
        popups.tile = { window: window, x: x, y: y };
        kind = "tile";
    }

    function toggleStatusPopover(screen, statusKind, x) {
        const target = defaultScreen(screen);
        if (!target) return;
        if (kind === "statusPopover" && owner === statusKind && popups.screen === target) {
            close();
            return;
        }
        searchOpen = false;
        query = "";
        helpPreview = null;
        popups.screen = target;
        popups.owner = statusKind;
        levels = [];
        popups.statusPopover = { kind: statusKind, x: x };
        kind = "statusPopover";
    }

    function openMenu(screen, owner, source, x, y, alignRight) {
        const target = defaultScreen(screen);
        if (!target) return;
        const level = levelFor(source);
        level.x = x;
        level.y = y;
        level.alignRight = alignRight === true;
        searchOpen = false;
        query = "";
        helpPreview = null;
        popups.screen = target;
        popups.owner = owner;
        levels = [level];
        kind = "menu";
    }
    function setHelpPreview(owner, source, x, y, targetText, alignRight) {
        const level = levelFor(source);
        level.x = x;
        level.y = y;
        level.alignRight = alignRight === true;
        helpPreview = { owner: owner, level: level, targetText: targetText };
    }
    function clearHelpPreview() {
        helpPreview = null;
    }
    // Opens a submenu beside the row that holds it, closing deeper ones.
    function openSubmenu(depth, source, x, y, fromKeyboard) {
        const level = levelFor(source);
        level.x = x;
        level.y = y;
        level.fromKeyboard = fromKeyboard;
        levels = levels.slice(0, depth + 1).concat([level]);
    }
    function closeSubmenus(depth) {
        if (levels.length > depth + 1) levels = levels.slice(0, depth + 1);
    }

    // A Dock stack: { folder, edge: the Dock's side of the screen, x, y: the
    // point of the Overlay's frame the grid grows away from }.
    function toggleStack(screen, stack) {
        if (kind === "stack") {
            close();
            return;
        }
        const target = defaultScreen(screen);
        if (!target) return;
        searchOpen = false;
        popups.screen = target;
        owner = "dock";
        levels = [];
        popups.stack = stack;
        kind = "stack";
    }

    function toggleControlCenter(screen) {
        if (kind === "controlCenter") {
            close();
            return;
        }
        const target = defaultScreen(screen);
        if (!target) return;
        searchOpen = false;
        popups.screen = target;
        owner = "controlCenter";
        levels = [];
        kind = "controlCenter";
    }

    function toggleNotificationCenter(screen) {
        if (kind === "notificationCenter") {
            close();
            return;
        }
        const target = defaultScreen(screen);
        if (!target) return;
        searchOpen = false;
        popups.screen = target;
        owner = "notificationCenter";
        levels = [];
        kind = "notificationCenter";
    }

    function defaultScreen(screen) {
        if (screen) return screen;
        return (Quickshell.screens && Quickshell.screens.length > 0) ? Quickshell.screens[0] : null;
    }

    function openEditWidgets(screen) {
        const target = defaultScreen(screen);
        if (!target) return;
        searchOpen = false;
        popups.screen = target;
        owner = "notificationCenter";
        levels = [];
        ncEditWidgets = true;
        kind = "notificationCenter";
    }

    function openDesktopViewOptions(screen) {
        const target = defaultScreen(screen);
        if (!target) return;
        if (kind === "desktopViewOptions" && popups.screen === target) {
            close();
            return;
        }
        searchOpen = false;
        query = "";
        helpPreview = null;
        popups.screen = target;
        owner = "desktop";
        levels = [];
        kind = "desktopViewOptions";
    }

    function confirm(screen, confirmation) {
        if (!confirmation) return;
        const target = defaultScreen(screen);
        if (!target) return;
        // Taking its place refuses the one before.
        const before = refusal;
        refusal = null;
        searchOpen = false;
        popups.screen = target;
        popups.confirmation = confirmation;
        owner = "";
        levels = [];
        kind = "confirm";
        refusal = confirmation.cancel ?? null;
        if (before) before();
    }

    // A confirmation may say what to do when it is put away unanswered
    // (`cancel`): by its Cancel, Escape, a click beside it, or something
    // else opening in its place.
    property var refusal: null
    onKindChanged: {
        const refuse = refusal;
        refusal = null;
        if (refuse) refuse();
    }
    // One that stays up after its button is pressed (`hold`) is told its
    // answer was wrong, and shakes, or is put away by whoever opened it.
    signal refused()
    function finish() {
        if (kind !== "confirm") return;
        refusal = null;
        close();
    }

    // Force Quit Applications (ForceQuit.qml), floating independently of the grabbing Overlay.
    onWelcomeOpenChanged: if (welcomeOpen) forceQuitOpen = false
    onInstallerOpenChanged: if (installerOpen) forceQuitOpen = false
    function toggleForceQuit(screen) {
        if (forceQuitOpen) {
            forceQuitOpen = false;
            return;
        }
        const target = defaultScreen(screen);
        if (!target) return;
        searchOpen = false;
        close();
        forceQuitScreen = target;
        forceQuitOpen = true;
    }

    // The emoji picker (EmojiPicker.qml).
    function toggleEmoji(screen) {
        if (kind === "emoji") {
            close();
            return;
        }
        const target = defaultScreen(screen);
        if (!target) return;
        searchOpen = false;
        popups.screen = target;
        owner = "";
        levels = [];
        kind = "emoji";
    }

    function toggleSearch(screen) {
        if (searchOpen) {
            searchOpen = false;
            return;
        }
        const target = defaultScreen(screen);
        if (!target) return;
        close();
        searchScreen = target;
        searchOpen = true;
    }

    function close() {
        kind = "";
        owner = "";
        levels = [];
        optionHeld = false;
        ncEditWidgets = false;
        helpPreview = null;
        confirmation = null;
        stack = null;
        tile = null;
        statusPopover = null;
    }
}
