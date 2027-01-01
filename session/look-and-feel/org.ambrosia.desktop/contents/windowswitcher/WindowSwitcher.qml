import QtCore
import QtQuick
import QtQuick.Window
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami
import org.ambrosia.kwin as AmbrosiaKWin
import Ambrosia

// ⌘Tab: the running apps as a row of icons in the middle of the screen, as
// on a Mac. KWin's own switcher does the keys (hold, Tab on, let go to
// switch) and gives the list; the session's kwinrc has it show one window an
// app and names this layout (KWin looks for it in the look-and-feel package
// first). While it is up: ← and → move, Q quits the chosen app (every window
// of it is asked to close), H hides/unhides it (dims its icon), the pointer chooses what it moves over, a click
// switches. An app's icon wears what the Dock's does: its count on a red
// badge and how far along something is.
KWin.TabBoxSwitcher {
    id: tabBox

    Binding { target: Theme; property: "reduceMotion"; value: Kirigami.Units.longDuration === 0 }
    property string savedAccent: ""
    property var snapshotWindows: []
    property var snapshotSaid: ({})

    function loadA11yPrefs() {
        try {
            const base = StandardPaths.writableLocation(StandardPaths.GenericConfigLocation);
            if (!base) return;
            const url = base + "/ambrosia/settings.json";
            const xhr = new XMLHttpRequest();
            xhr.open("GET", url);
            xhr.onreadystatechange = function() {
                if (xhr.readyState !== XMLHttpRequest.DONE || !xhr.responseText || xhr.responseText.length > (8 << 20)) return;
                try {
                    const data = JSON.parse(xhr.responseText);
                    if (!data || typeof data !== "object") return;
                    if (typeof data.reduceTransparency === "boolean") Theme.reduceTransparency = data.reduceTransparency;
                    if (typeof data.increaseContrast === "boolean") Theme.increaseContrast = data.increaseContrast;
                    if (typeof data.showBorders === "boolean") Theme.showBorders = data.showBorders;
                    if (typeof data.glassTint === "number" && Number.isFinite(data.glassTint))
                        Theme.glassTint = Math.max(0, Math.min(1, data.glassTint));
                    if (typeof data.accent === "string") {
                        const a = data.accent.toLowerCase();
                        if (["blue", "purple", "pink", "red", "orange", "honey", "green", "graphite"].includes(a))
                            tabBox.savedAccent = a;
                    }
                } catch (e) {}
            };
            xhr.send();
        } catch (e) {}
    }
    onVisibleChanged: {
        if (visible) {
            snapshotWindows = KWin.Workspace.windows;
            snapshotSaid = tabBox.badges();
            loadA11yPrefs();
        }
    }
    Component.onCompleted: loadA11yPrefs()

    // Asks our module about a desktop file: its app's "name" or "icon". A
    // KWin still running from before an upgrade may hold a module without
    // Apps, or with less of it: then "".
    function ask(what, file) {
        const apps = AmbrosiaKWin.Apps;
        return apps && typeof apps[what] === "function" ? apps[what](file) : "";
    }

    // KWin's window for a row of its list.
    function windowOf(windows, windowId) {
        const id = String(windowId);
        return windows.find(w => String(w.internalId) === id);
    }

    // An app's name, from its window. KWin's list has the window's title,
    // which is the document's; the window knows its desktop file's name
    // (org.kde.konsole), and that file has the app's.
    function appName(windows, windowId, caption) {
        const window = windowOf(windows, windowId);
        const file = window?.desktopFileName ?? "";
        const name = tabBox.ask("name", file);
        if (name) return name;
        // No desktop file: the last word of what the window calls itself.
        const word = (file || window?.resourceClass || "").replace(/\.desktop$/, "").split(".").pop();
        return word ? word.charAt(0).toUpperCase() + word.slice(1) : caption;
    }

    // Whether an app's icon is one of ours, drawn on its tile: by the icon
    // its desktop file names, or by the file's own name where that can't be
    // asked.
    function tiled(windows, windowId) {
        const file = windowOf(windows, windowId)?.desktopFileName ?? "";
        return Theme.tileIcons.includes(tabBox.ask("icon", file) || file);
    }

    // What apps say of themselves just now, by desktop file's name (the
    // shell hears them and keeps it; our module reads that). {} from a
    // module without it.
    function badges() {
        const apps = AmbrosiaKWin.Apps;
        return apps && typeof apps.badges === "function" ? apps.badges() : {};
    }

    // Every window of the app a row stands for: a Mac's Q quits the app.
    // KWin's list has one window an app; the rest are told by their class,
    // as hiding an app tells them (the session's ambrosia_windows effect).
    function quit(windows, windowId) {
        const window = windowOf(windows, windowId);
        if (!window) return false;
        const app = window.resourceClass;
        windows.filter(other => other.resourceClass === app && !other.deleted && (other.normalWindow || other.dialog))
            .forEach(other => other.closeWindow());
        return true;
    }

    // W closes just the highlighted window of the chosen app (whereas Q quits every window).
    function closeOne(windows, windowId) {
        const window = windowOf(windows, windowId);
        if (!window || window.deleted) return false;
        window.closeWindow();
        return true;
    }

    // M toggles minimizing just the highlighted window.
    function toggleMinimizeOne(windows, windowId) {
        const window = windowOf(windows, windowId);
        if (!window || window.deleted) return false;
        window.minimized = !window.minimized;
        return true;
    }

    // H toggles hiding (minimizing) every window of the chosen app, as on macOS.
    function toggleHide(windows, windowId) {
        const window = windowOf(windows, windowId);
        if (!window) return false;
        const app = window.resourceClass;
        const list = windows.filter(other => other.resourceClass === app && !other.deleted && (other.normalWindow || other.dialog));
        if (list.length === 0) return false;
        const allHidden = list.every(other => other.minimized);
        list.forEach(other => other.minimized = !allHidden);
        return true;
    }
    function isHidden(windows, windowId) {
        const window = windowOf(windows, windowId);
        if (!window) return false;
        const app = window.resourceClass;
        const list = windows.filter(other => other.resourceClass === app && !other.deleted && (other.normalWindow || other.dialog));
        return list.length > 0 && list.every(other => other.minimized);
    }

    // Survives Instantiator teardown when TabBox closes after ↑/↓ activates an app.
    Timer {
        id: exposeTimer
        interval: 45
        onTriggered: {
            const apps = AmbrosiaKWin.Apps;
            if (apps && typeof apps.invokeKWin === "function")
                apps.invokeKWin("Ambrosia App Windows");
        }
    }

    Instantiator {
        active: tabBox.visible

        delegate: Window {
            // Room round the strip for its shadow.
            readonly property int room: 64
            // KWin's windows & badges snapshotted synchronously on tabBox.onVisibleChanged
            // (avoiding a QML binding warning on non-bindable KWin.Workspace.windows)
            // so SwitcherStrip resolves app names ("Files") and badges on frame 0.
            property var windows: tabBox.snapshotWindows
            property var said: tabBox.snapshotSaid
            property int badgeRev: 0
            Timer {
                interval: 800
                repeat: true
                running: tabBox.visible
                onTriggered: {
                    windows = KWin.Workspace.windows;
                    said = tabBox.badges();
                    badgeRev++;
                }
            }
            function saidBy(windowId) {
                badgeRev;
                const key = tabBox.windowOf(windows, windowId)?.desktopFileName ?? "";
                return (key && said && Object.prototype.hasOwnProperty.call(said, key)) ? said[key] : undefined;
            }

            visible: true
            flags: Qt.ToolTip | Qt.FramelessWindowHint
            color: "transparent"
            width: strip.width + 2 * room
            height: strip.height + 2 * room
            x: tabBox.screenGeometry.x + Math.round((tabBox.screenGeometry.width - width) / 2)
            y: tabBox.screenGeometry.y + Math.round((tabBox.screenGeometry.height - height) / 2)

            // KWin's colors are the color scheme's: dark when its window
            // color is, accent from highlight. (Here, not above: the switcher takes one child.)
            SystemPalette { id: system }
            Binding { target: Theme; property: "dark"; value: system.window.hslLightness < 0.5 }
            Binding {
                target: Theme
                property: "accentName"
                value: {
                    if (tabBox.savedAccent !== "")
                        return tabBox.savedAccent;
                    const want = system.highlight;
                    let best = "blue", distance = 1e9;
                    for (const name of ["blue", "purple", "pink", "red", "orange", "honey", "green", "graphite"]) {
                        const c = Theme.lightColors.accents[name].bg;
                        const d = (c.r - want.r) ** 2 + (c.g - want.g) ** 2 + (c.b - want.b) ** 2;
                        if (d < distance) { distance = d; best = name; }
                    }
                    return best;
                }
            }

            // KWin blurs behind its own windows only where it is told to
            // (the shell's glass asks as a Wayland client; this can't).
            AmbrosiaKWin.BlurBehind {
                item: strip
                radius: strip.radius
                material: Theme.dark ? "clear_dark" : "clear"
                whole: true
            }

            SwitcherStrip {
                id: strip
                compositorWhole: true

                function step(by) {
                    if (count > 0) tabBox.currentIndex = (tabBox.currentIndex + by + count) % count;
                }

                anchors.centerIn: parent
                focus: true
                model: tabBox.model
                currentIndex: tabBox.currentIndex
                maxWidth: tabBox.screenGeometry.width * 0.9
                nameOf: entry => { badgeRev; return tabBox.appName(windows, entry.windowId, entry.caption); }
                tiledOf: entry => { badgeRev; return tabBox.tiled(windows, entry.windowId); }
                badgeOf: entry => saidBy(entry.windowId)?.count ?? 0
                progressOf: entry => saidBy(entry.windowId)?.progress ?? -1
                // macOS Cmd-Tab renders running apps at full opacity even when minimised.
                hiddenOf: entry => false
                icon: Kirigami.Icon {
                    anchors.fill: parent
                    // (A row on its way out has no entry any more.)
                    source: parent && parent.entry ? parent.entry.icon : ""
                }
                function quitCurrent() {
                    // KWin's own close shuts the one window in its list.
                    windows = KWin.Workspace.windows;
                    if (!tabBox.quit(windows, currentEntry?.windowId)) tabBox.model.close(tabBox.currentIndex);
                }
                function closeCurrentWindow() {
                    windows = KWin.Workspace.windows;
                    if (!tabBox.closeOne(windows, currentEntry?.windowId)) tabBox.model.close(tabBox.currentIndex);
                }
                function hideCurrent() {
                    windows = KWin.Workspace.windows;
                    if (tabBox.toggleHide(windows, currentEntry?.windowId)) strip.hiddenRev++;
                }
                function minimizeCurrent() {
                    windows = KWin.Workspace.windows;
                    if (tabBox.toggleMinimizeOne(windows, currentEntry?.windowId)) strip.hiddenRev++;
                }
                function exposeCurrent() {
                    const apps = AmbrosiaKWin.Apps;
                    if (apps && typeof apps.invokeKWin === "function")
                        exposeTimer.restart();
                    tabBox.model.activate(tabBox.currentIndex);
                }
                onPointed: index => tabBox.currentIndex = index
                onChosen: index => tabBox.model.activate(index)
                onStepped: by => strip.step(by)
                onMiddleClicked: index => {
                    tabBox.currentIndex = index;
                    strip.quitCurrent();
                }
                onRightClicked: index => {
                    tabBox.currentIndex = index;
                    strip.hideCurrent();
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_QuoteLeft || event.key === Qt.Key_AsciiTilde) step(-1);
                    else if (event.key === Qt.Key_Left) step(strip.isArabic ? 1 : -1);
                    else if (event.key === Qt.Key_Right) step(strip.isArabic ? -1 : 1);
                    else if (event.key === Qt.Key_Home && count > 0) tabBox.currentIndex = 0;
                    else if (event.key === Qt.Key_End && count > 0) tabBox.currentIndex = count - 1;
                    else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                        const idx = event.key - Qt.Key_1;
                        if (idx < count) tabBox.currentIndex = idx;
                    }
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) tabBox.model.activate(tabBox.currentIndex);
                    else if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) tabBox.visible = false;
                    else if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) strip.exposeCurrent();
                    else if (event.key === Qt.Key_Q) strip.quitCurrent();
                    else if (event.key === Qt.Key_W) strip.closeCurrentWindow();
                    else if (event.key === Qt.Key_H) strip.hideCurrent();
                    else if (event.key === Qt.Key_M) strip.minimizeCurrent();
                }
            }

            onSceneGraphError: () => {
                // As KWin's own layout does: left empty, or Qt Quick may end
                // KWin over a graphics reset.
            }
        }
    }
}
