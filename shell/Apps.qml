pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import org.kde.taskmanager as TaskManager

// The apps and windows KWin knows about, through Plasma's task manager model
// (KWin hands its window list only to clients its desktop files allow; see
// session/org.ambrosia.shell.desktop). Feeds the Dock and the menu bar.
Singleton {
    id: apps

    // One row per app: the Dock's pinned apps in order, then the others
    // that have windows. Rows for apps with windows are groups of them.
    readonly property TaskManager.TasksModel tasks: tasksModel

    // The focused app, for the menu bar; empty when no window has focus.
    // Held still while a menu is open (`frozen`), since the menu takes the
    // keyboard from the app.
    property bool frozen: false
    property string activeName: ""
    property string activeId: ""
    // Where the focused window publishes its menus (com.canonical.dbusmenu).
    property string menuService: ""
    property string menuPath: ""
    property int activeRow: -1
    property int activeChild: -1
    // The window in front fills its screen (full screen): the menu bar and
    // the Dock then hide over it and come back at the screen's edge.
    // `activeFullScreenOn` is that screen's place, "x,y".
    property bool activeFullScreen: false
    property string activeFullScreenOn: ""
    // Which keyboard layer the focused app has (from KeyLayer.qml): menus
    // write a terminal's shortcuts by it.
    property string keyLayer: "default"

    function get(index, role) {
        return tasksModel.data(index, role);
    }

    // An app's icon as it shows today: Calendar's says the day of the
    // month, as a Mac's does (the theme has its tile for each day,
    // org.ambrosia.calendar-10; one without them gives the plain tile).
    readonly property int monthDay: clock.date.getDate()
    function iconName(name) {
        return name === "org.ambrosia.calendar" ? name + "-" + monthDay : name;
    }
    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }

    function update() {
        if (frozen) return;
        const index = tasksModel.activeTask;
        if (!index.valid) {
            activeName = activeId = menuService = menuPath = "";
            activeRow = activeChild = -1;
            activeFullScreen = false;
            return;
        }
        activeFullScreen = get(index, TaskManager.AbstractTasksModel.IsFullScreen) === true;
        const on = get(index, TaskManager.AbstractTasksModel.ScreenGeometry);
        activeFullScreenOn = activeFullScreen && on ? on.x + "," + on.y : "";
        const top = index.parent.valid ? index.parent : index;
        activeRow = top.row;
        activeChild = index.parent.valid ? index.row : -1;
        activeId = get(index, TaskManager.AbstractTasksModel.AppId) ?? "";
        activeName = get(index, TaskManager.AbstractTasksModel.AppName) || get(index, Qt.DisplayRole) || "";
        menuService = get(index, TaskManager.AbstractTasksModel.ApplicationMenuServiceName) ?? "";
        menuPath = get(index, TaskManager.AbstractTasksModel.ApplicationMenuObjectPath) ?? "";
        // A window with no menus of its own (an About panel, an inspector)
        // keeps its app's, as on a Mac, where menus are the app's: those of
        // another of the app's windows.
        if (menuService === "") {
            for (const window of windowsOf(activeRow)) {
                const service = get(window, TaskManager.AbstractTasksModel.ApplicationMenuServiceName) ?? "";
                if (service === "") continue;
                menuService = service;
                menuPath = get(window, TaskManager.AbstractTasksModel.ApplicationMenuObjectPath) ?? "";
                break;
            }
        }
    }

    // The windows of an app's row: its children when grouped, else itself.
    function windowsOf(row) {
        const top = tasksModel.makeModelIndex(row);
        const count = tasksModel.rowCount(top);
        if (count === 0) return get(top, TaskManager.AbstractTasksModel.IsWindow) ? [top] : [];
        const list = [];
        for (let i = 0; i < count; i++) list.push(tasksModel.makeModelIndex(row, i));
        return list;
    }

    // Brings every window of the app forward, the one used last on top, as
    // clicking an app in the Dock does on a Mac. Starts it if it isn't running.
    function activate(row) {
        const windows = windowsOf(row);
        if (windows.length === 0) {
            tasksModel.requestActivate(tasksModel.makeModelIndex(row));
            return;
        }
        // An app with every window put away is hidden, or as good as: its
        // windows come back at once, as a hidden app's do on a Mac, not one
        // by one out of the Dock. KWin is told first and given a moment.
        if (windows.every(window => get(window, TaskManager.AbstractTasksModel.IsMinimized))) {
            kwin("Ambrosia Show Without Motion");
            reveal.row = row;
            reveal.restart();
            return;
        }
        raise(windows);
    }
    function raise(windows) {
        windows.sort((a, b) => get(a, TaskManager.AbstractTasksModel.LastActivated) - get(b, TaskManager.AbstractTasksModel.LastActivated));
        for (const window of windows) tasksModel.requestActivate(window);
    }
    Timer {
        id: reveal
        property int row: -1
        interval: 100
        onTriggered: apps.raise(apps.windowsOf(row))
    }
    // The app of a desktop entry brought forward, or started if no window of
    // it is open (a notification's app, clicked in the center).
    function activateEntry(entryId) {
        const id = entryId.replace(/\.desktop$/, "");
        for (let row = 0; row < tasksModel.rowCount(); row++) {
            const appId = (get(tasksModel.makeModelIndex(row), TaskManager.AbstractTasksModel.AppId) ?? "").replace(/\.desktop$/, "");
            if (appId === id && windowsOf(row).length > 0) {
                activate(row);
                return;
            }
        }
        Session.launch(id);
    }
    function newWindow(row) {
        tasksModel.requestNewInstance(tasksModel.makeModelIndex(row));
    }
    // One of KWin's actions, by the name its shortcut goes by: its own, or
    // one of our effect's (session/kwin-effects/ambrosia_windows).
    function kwin(action) {
        Quickshell.execDetached(["busctl", "--user", "call", "org.kde.kglobalaccel", "/component/kwin",
            "org.kde.kglobalaccel.Component", "invokeShortcut", "s", action]);
    }
    // Hiding is that effect's: the app in front, every other app, and all
    // of them back. Its windows are put away at once, with no motion.
    function hideFront() {
        kwin("Ambrosia Hide App");
    }
    function hideOthers() {
        kwin("Ambrosia Hide Others");
    }
    function showAll() {
        kwin("Ambrosia Show All");
    }
    // Mission Control, and an app's windows spread out with the rest put
    // away: our KWin effect's too (session/kwin-effects/ambrosia_mission).
    // It spreads the windows of whichever app is in front, so the app
    // comes forward first.
    function missionControl() {
        kwin("Ambrosia Mission Control");
    }
    function showWindows(row) {
        activate(row);
        spread.restart();
    }
    Timer {
        id: spread
        interval: 250
        onTriggered: apps.kwin("Ambrosia App Windows")
    }
    // Quits the app: asks each of its windows to close.
    function quit(row) {
        tasksModel.requestClose(tasksModel.makeModelIndex(row));
    }
    // Ends the app without asking it: its windows' processes are killed.
    function forceQuit(row) {
        const pids = [];
        for (const window of windowsOf(row)) {
            const pid = get(window, TaskManager.AbstractTasksModel.AppPid);
            if (pid > 0 && !pids.includes(String(pid))) pids.push(String(pid));
        }
        if (pids.length > 0) Quickshell.execDetached(["kill", "-KILL"].concat(pids));
    }

    // Window actions take the window as { row, child }, captured when the
    // menu offering them opened: by the time one runs, the menu has had the
    // keyboard and the window may not have focus back yet.
    function focusedWindow() {
        return { row: activeRow, child: activeChild };
    }
    function indexOf(window) {
        return window.row < 0 ? null : tasksModel.makeModelIndex(window.row, window.child);
    }
    function minimizeWindow(window) {
        const index = indexOf(window);
        if (index && !get(index, TaskManager.AbstractTasksModel.IsMinimized)) tasksModel.requestToggleMinimized(index);
    }
    function zoomWindow(window) {
        const index = indexOf(window);
        if (index) tasksModel.requestToggleMaximized(index);
    }
    // A Mac's Fill: the window takes the whole desktop, and stays so
    // when asked again (Zoom goes back and forth).
    function fillWindow(window) {
        const index = indexOf(window);
        if (index && !tasksModel.data(index, TaskManager.AbstractTasksModel.IsMaximized)) tasksModel.requestToggleMaximized(index);
    }
    // Whether the window in front is full screen on this screen.
    function fullScreenOn(screen) {
        return activeFullScreen && (activeFullScreenOn === "" || activeFullScreenOn === screen.x + "," + screen.y);
    }
    function fullScreenWindow(window) {
        const index = indexOf(window);
        if (index) tasksModel.requestToggleFullScreen(index);
    }
    function closeWindow(window) {
        const index = indexOf(window);
        if (index) tasksModel.requestClose(index);
    }
    // Sends the window to a half or a quarter of the screen, or its middle:
    // KWin's own action, by the name its shortcut goes by, on the window in
    // front (which this one is made first).
    function placeWindow(window, where) {
        const index = indexOf(window);
        if (!index) return;
        tasksModel.requestActivate(index);
        kwin(where);
    }
    // A menu's rows for where a window can go: a Mac's Move & Resize.
    function placeEntries(window) {
        const any = window.row >= 0;
        const to = (text, where) => ({ text: text, enabled: any, action: () => apps.placeWindow(window, where) });
        return [
            { text: "Halves", heading: true, enabled: false },
            to("Left", "Window Quick Tile Left"),
            to("Right", "Window Quick Tile Right"),
            to("Top", "Window Quick Tile Top"),
            to("Bottom", "Window Quick Tile Bottom"),
            { separator: true },
            { text: "Quarters", heading: true, enabled: false },
            to("Top Left", "Window Quick Tile Top Left"),
            to("Top Right", "Window Quick Tile Top Right"),
            to("Bottom Left", "Window Quick Tile Bottom Left"),
            to("Bottom Right", "Window Quick Tile Bottom Right"),
        ];
    }

    // How a Mac's Window menu ends: Bring All to Front, then the app's
    // windows by name (a window's title without the app's), the one in
    // front checked, one in the Dock with a diamond; choosing one brings
    // it forward.
    function windowEntries() {
        const row = activeRow;
        const windows = row < 0 ? [] : windowsOf(row);
        if (windows.length === 0) return [];
        const app = activeName;
        // The app's name at a title's end is left out, as the bar calls it
        // or as the app calls itself (Terminal's windows end in Konsole).
        const quoted = [app, activeId.split(".").pop()].filter(name => name !== "")
            .map(name => name.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"));
        const tail = quoted.length === 0 ? null : new RegExp("\\s+[—–-]\\s+(" + quoted.join("|") + ")(\\s*<\\d+>)?$", "i");
        const shown = windows.filter(window => !get(window, TaskManager.AbstractTasksModel.IsMinimized));
        // The window in front stays the one in front.
        const front = windows.find(window => get(window, TaskManager.AbstractTasksModel.IsActive) === true);
        const rows = [
            { text: "Bring All to Front", enabled: shown.length > 0, action: () => {
                apps.raise(shown);
                if (front) tasksModel.requestActivate(front);
            } },
            { separator: true },
        ];
        for (const window of windows) {
            const title = String(get(window, Qt.DisplayRole) ?? "");
            const name = (tail ? title.replace(tail, "") : title).trim();
            rows.push({
                text: name !== "" ? name : app,
                checked: get(window, TaskManager.AbstractTasksModel.IsActive) === true,
                mark: get(window, TaskManager.AbstractTasksModel.IsMinimized) === true ? "◆" : "",
                action: () => tasksModel.requestActivate(window),
            });
        }
        return rows;
    }

    // The desktop entry for an app id as the task model gives it: running
    // apps' ids are bare (org.kde.dolphin), pinned ones end in .desktop.
    function entryFor(appId, name) {
        DesktopEntries.applications.values; // re-read once the entries are scanned
        const id = (appId ?? "").replace(/\.desktop$/, "");
        return (id && (DesktopEntries.byId(id) ?? DesktopEntries.heuristicLookup(id)))
            || (name && DesktopEntries.heuristicLookup(name)) || null;
    }

    function isPinned(id) {
        return Settings.dock.indexOf(id) >= 0;
    }
    function pin(id) {
        if (!isPinned(id)) Settings.dock = Settings.dock.concat([id]);
    }
    function unpin(id) {
        Settings.dock = Settings.dock.filter(pinned => pinned !== id);
    }

    // After a menu closes, give the app a moment to get focus back before
    // reading which app is focused, so the menu bar doesn't flicker to Files.
    onFrozenChanged: if (!frozen) settle.restart()
    Timer {
        id: settle
        interval: 150
        onTriggered: apps.update()
    }

    TaskManager.TasksModel {
        id: tasksModel
        groupMode: TaskManager.TasksModel.GroupApplications
        groupInline: false
        sortMode: TaskManager.TasksModel.SortManual
        // A pinned app's windows take its launcher's place, as on a Mac.
        // (launchInPlace only works with the launchers kept separate.)
        separateLaunchers: true
        launchInPlace: true
        filterByVirtualDesktop: false
        filterByScreen: false
        filterByActivity: false
        // Re-read when the desktop files are (re)scanned.
        launcherList: {
            DesktopEntries.applications.values;
            return Settings.dock.filter(id => DesktopEntries.byId(id)).map(id => `applications:${id}.desktop`);
        }

        onActiveTaskChanged: apps.update()
        onDataChanged: apps.update()
        onRowsInserted: apps.update()
        onRowsRemoved: apps.update()
        onModelReset: apps.update()
        onLayoutChanged: apps.update()
    }

    // Plasma's app menu service only collects apps' menus while a menu view
    // holds this name on the session bus; the menu bar is that view.
    Process {
        running: true
        command: ["dbus-test-tool", "black-hole", "--session", "--name=org.kde.kappmenuview"]
    }
}
