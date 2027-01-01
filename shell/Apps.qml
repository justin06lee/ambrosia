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

    // One row per app: the Dock's pinned apps in order, then its recent
    // ones, then any other that has windows. Rows for apps with windows
    // are groups of them.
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
    property bool activeMaximized: false
    property string activeFullScreenOn: ""
    // Minimized windows across all open apps, for the Dock's right-hand section
    // when System Settings ▸ Desktop & Dock ▸ Minimize windows into application icon is off.
    property var minimizedWindows: []
    // Recent inactive apps for the Stage Manager side strip (StageStrip.qml).
    property var stageApps: []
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

    function refreshMinimized() {
        const out = [];
        for (let row = 0; row < tasksModel.rowCount(); row++) {
            const top = tasksModel.makeModelIndex(row);
            const appId = (get(top, TaskManager.AbstractTasksModel.AppId) ?? "").replace(/\.desktop$/, "");
            const rawApp = get(top, TaskManager.AbstractTasksModel.AppName) || "";
            const entry = entryFor(appId, rawApp);
            const appName = entry?.name || rawApp || appId;
            const icon = entry?.icon ?? "";
            const suffix = appName ? " — " + appName : "";
            const count = tasksModel.rowCount(top);
            if (count === 0) {
                if (get(top, TaskManager.AbstractTasksModel.IsWindow) === true
                    && get(top, TaskManager.AbstractTasksModel.IsMinimized) === true) {
                    let title = String(get(top, Qt.DisplayRole) || appName || "Window");
                    if (suffix && title.endsWith(suffix) && title.length > suffix.length)
                        title = title.slice(0, -suffix.length);
                    out.push({ row: row, child: -1, appId: appId, appName: appName, title: title, icon: icon });
                }
            } else {
                for (let c = 0; c < count; c++) {
                    const idx = tasksModel.makeModelIndex(row, c);
                    if (get(idx, TaskManager.AbstractTasksModel.IsMinimized) !== true) continue;
                    let title = String(get(idx, Qt.DisplayRole) || appName || "Window");
                    if (suffix && title.endsWith(suffix) && title.length > suffix.length)
                        title = title.slice(0, -suffix.length);
                    out.push({ row: row, child: c, appId: appId, appName: appName, title: title, icon: icon });
                }
            }
        }
        minimizedWindows = out;
        refreshStageApps();
    }

    function refreshStageApps() {
        if (!Settings.stageManager) {
            if (stageApps.length > 0)
                stageApps = [];
            return;
        }
        const out = [];
        for (let row = 0; row < tasksModel.rowCount(); row++) {
            if (row === activeRow)
                continue;
            const wins = windowsOf(row);
            if (wins.length === 0)
                continue;
            const top = tasksModel.makeModelIndex(row);
            const appId = (get(top, TaskManager.AbstractTasksModel.AppId) ?? "").replace(/\.desktop$/, "");
            const rawApp = get(top, TaskManager.AbstractTasksModel.AppName) || "";
            const entry = entryFor(appId, rawApp);
            const appName = entry?.name || rawApp || appId || "App";
            const icon = entry?.icon || appId || "";
            let bestTitle = appName;
            let newest = 0;
            for (const w of wins) {
                const ts = Number(get(w, TaskManager.AbstractTasksModel.LastActivated) || 0);
                if (ts >= newest) {
                    newest = ts;
                    const raw = String(get(w, Qt.DisplayRole) || "");
                    if (raw !== "")
                        bestTitle = raw;
                }
            }
            const suffix = appName ? " — " + appName : "";
            if (suffix && bestTitle.endsWith(suffix) && bestTitle.length > suffix.length)
                bestTitle = bestTitle.slice(0, -suffix.length);
            out.push({
                row: row,
                appId: appId,
                appName: appName,
                icon: icon,
                title: bestTitle,
                windowCount: wins.length,
                lastActivated: newest,
            });
        }
        out.sort((a, b) => b.lastActivated - a.lastActivated);
        stageApps = out.slice(0, 5);
    }

    Timer {
        id: stageSettle
        interval: 120
        onTriggered: {
            if (Settings.stageManager)
                apps.hideOthers();
        }
    }

    function switchStage(row, addToCurrent) {
        if (row < 0 || row >= tasksModel.rowCount())
            return;
        activate(row);
        if (!addToCurrent && Settings.stageManager)
            stageSettle.restart();
    }

    function restoreWindow(row, child) {
        if (row < 0 || row >= tasksModel.rowCount()) return;
        const top = tasksModel.makeModelIndex(row);
        const idx = (child >= 0 && child < tasksModel.rowCount(top)) ? tasksModel.makeModelIndex(row, child) : top;
        tasksModel.requestActivate(idx);
    }

    function closeChildWindow(row, child) {
        if (row < 0 || row >= tasksModel.rowCount()) return;
        const top = tasksModel.makeModelIndex(row);
        const idx = (child >= 0 && child < tasksModel.rowCount(top)) ? tasksModel.makeModelIndex(row, child) : top;
        tasksModel.requestClose(idx);
    }

    function update() {
        if (frozen) {
            refreshMinimized();
            return;
        }
        const index = tasksModel.activeTask;
        if (!index.valid) {
            activeName = activeId = menuService = menuPath = "";
            activeRow = activeChild = -1;
            activeFullScreen = false;
            activeMaximized = false;
            activeFullScreenOn = "";
            refreshMinimized();
            return;
        }
        activeFullScreen = get(index, TaskManager.AbstractTasksModel.IsFullScreen) === true;
        activeMaximized = get(index, TaskManager.AbstractTasksModel.IsMaximized) === true;
        const on = get(index, TaskManager.AbstractTasksModel.ScreenGeometry);
        activeFullScreenOn = activeFullScreen && on ? on.x + "," + on.y : "";
        const top = index.parent.valid ? index.parent : index;
        activeRow = top.row;
        activeChild = index.parent.valid ? index.row : -1;
        activeId = get(index, TaskManager.AbstractTasksModel.AppId) ?? "";
        const rawApp = get(index, TaskManager.AbstractTasksModel.AppName) || get(index, Qt.DisplayRole) || "";
        const activeEntry = entryFor(activeId, rawApp);
        activeName = activeEntry?.name || rawApp;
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
        // Update minimized list & Stage Manager strip after activeRow is current.
        refreshMinimized();
        guardPinnedUserApp(activeId);
    }

    // Normalizes an appId / desktop entry id for case-insensitive matching.
    function normAppId(id) {
        return String(id || "").replace(/\.desktop$/, "").trim().toLowerCase();
    }
    readonly property var canonicalNames: ({
        "org.ambrosia.activitymonitor": "Activity Monitor",
        "org.ambrosia.archive": "Archive Utility",
        "org.ambrosia.calculator": "Calculator",
        "org.ambrosia.calendar": "Calendar",
        "org.ambrosia.diskutility": "Disk Utility",
        "org.ambrosia.files": "Files",
        "org.ambrosia.fontbook": "Font Book",
        "org.ambrosia.mail": "Mail",
        "org.ambrosia.messages": "Messages",
        "org.ambrosia.music": "Music",
        "org.ambrosia.notes": "Notes",
        "org.ambrosia.photos": "Photos",
        "org.ambrosia.preview": "Preview",
        "org.ambrosia.reminders": "Reminders",
        "org.ambrosia.settings": "System Settings",
        "org.ambrosia.textedit": "TextEdit",
    })
    function canonicalAppName(appId) {
        const clean = normAppId(appId);
        return canonicalNames[clean] || "";
    }
    function rowOfAppId(id) {
        const want = normAppId(id);
        if (!want) return -1;
        for (let row = 0; row < tasksModel.rowCount(); row++) {
            const top = tasksModel.makeModelIndex(row);
            if (normAppId(get(top, TaskManager.AbstractTasksModel.AppId)) === want && windowsOf(row).length > 0)
                return row;
        }
        return -1;
    }

    // During login session restore (first 90 s), track apps launched by
    // restore-session / ambrosia-files (`restoringApps`) separately from apps
    // the user opened (`pinnedUserApp`), so restored windows never steal focus
    // from an app the user just opened (whether via Dock, Spotlight, Files, or CLI).
    readonly property double shellStartedAt: Date.now()
    property string pinnedUserApp: ""
    property string pinnedUserTitle: ""
    property double pinnedUserUntil: 0
    property int pinnedReclaimCount: 0
    property var appLastMappedAt: ({})
    property var restoringApps: ({ "org.ambrosia.files": Date.now() + 30000 })

    function markRestoringApp(id) {
        const key = normAppId(id);
        if (!key) return;
        // Never demote an app the user already explicitly pinned in front.
        if (pinnedUserApp !== "" && normAppId(pinnedUserApp) === key && Date.now() < pinnedUserUntil)
            return;
        restoringApps[key] = Date.now() + 25000;
    }
    function isRestoringApp(id, now) {
        const key = normAppId(id);
        if (!key) return false;
        const exp = restoringApps[key] || 0;
        if (exp > now) return true;
        if (exp > 0) delete restoringApps[key];
        return false;
    }
    function pinUserApp(id, preferTitle) {
        const clean = String(id || "").replace(/\.desktop$/, "").trim();
        if (!clean) return;
        const key = normAppId(clean);
        if (key) delete restoringApps[key];
        pinnedUserApp = clean;
        pinnedUserTitle = String(preferTitle || "");
        pinnedUserUntil = Date.now() + 35000;
        pinnedReclaimCount = 0;
        reclaimPinned.stop();
    }
    function noteMappedRows(parent, first, last) {
        const now = Date.now();
        if (parent && parent.valid) {
            const pid = normAppId(get(parent, TaskManager.AbstractTasksModel.AppId));
            if (pid) appLastMappedAt[pid] = now;
            return;
        }
        for (let r = first; r <= last; r++) {
            const idx = tasksModel.makeModelIndex(r);
            if (windowsOf(r).length === 0) continue;
            const pid = normAppId(get(idx, TaskManager.AbstractTasksModel.AppId));
            if (pid) appLastMappedAt[pid] = now;
        }
    }
    function guardPinnedUserApp(curActiveId) {
        if (frozen)
            return;
        const now = Date.now();
        if ((now - shellStartedAt) >= 90000) {
            pinnedUserApp = "";
            pinnedUserTitle = "";
            reclaimPinned.stop();
            return;
        }
        const cur = normAppId(curActiveId);
        if (cur === "")
            return;
        const curIsRestoring = isRestoringApp(cur, now);
        // Any non-restoring app that activates during login (e.g. launched directly
        // from a terminal or launcher) becomes the user's pinned front app.
        if (!curIsRestoring) {
            if (pinnedUserApp === "" || normAppId(pinnedUserApp) !== cur) {
                pinUserApp(curActiveId, "");
            } else {
                reclaimPinned.stop();
            }
            return;
        }
        if (pinnedUserApp === "" || now >= pinnedUserUntil) {
            pinnedUserApp = "";
            pinnedUserTitle = "";
            reclaimPinned.stop();
            return;
        }
        const want = normAppId(pinnedUserApp);
        if (cur === want) {
            reclaimPinned.stop();
            return;
        }
        // A restoring app took focus while the user has a pinned app in front:
        // keep the user's app on top unless the user closed/minimized it or
        // explicitly clicked an already-settled window.
        const row = rowOfAppId(pinnedUserApp);
        if (row < 0) {
            if (normAppId(pendingUserApp) !== want) {
                pinnedUserApp = "";
                pinnedUserTitle = "";
                reclaimPinned.stop();
            }
            return;
        }
        const wins = windowsOf(row);
        const hasShown = wins.some(w => get(w, TaskManager.AbstractTasksModel.IsMinimized) !== true);
        if (!hasShown && !reveal.running) {
            pinnedUserApp = "";
            pinnedUserTitle = "";
            reclaimPinned.stop();
            return;
        }
        const mappedAt = appLastMappedAt[cur] || 0;
        if ((mappedAt === 0 || (now - mappedAt) <= 6000) && pinnedReclaimCount < 16) {
            reclaimPinned.restart();
        } else {
            pinnedUserApp = "";
            pinnedUserTitle = "";
            reclaimPinned.stop();
        }
    }
    Timer {
        id: reclaimPinned
        interval: 10
        onTriggered: {
            if (apps.frozen || apps.pinnedUserApp === "") return;
            const row = apps.rowOfAppId(apps.pinnedUserApp);
            if (row < 0) return;
            const wins = apps.windowsOf(row).filter(w => apps.get(w, TaskManager.AbstractTasksModel.IsMinimized) !== true);
            if (wins.length === 0) return;
            apps.pinnedReclaimCount += 1;
            apps.raise(wins, apps.pinnedUserTitle);
        }
    }

    // The windows of an app's row: its children when grouped, else itself.
    function windowsOf(row) {
        if (row < 0 || row >= tasksModel.rowCount()) return [];
        const top = tasksModel.makeModelIndex(row);
        const count = tasksModel.rowCount(top);
        if (count === 0) return get(top, TaskManager.AbstractTasksModel.IsWindow) ? [top] : [];
        const list = [];
        for (let i = 0; i < count; i++) list.push(tasksModel.makeModelIndex(row, i));
        return list;
    }

    // Brings every non-minimized window of the app forward (or un-minimizes
    // its windows if every window of the app is minimized, matching macOS),
    // the one used last (or matching `preferTitle`) on top. Starts it if not running.
    function activate(row, preferTitle) {
        const top = tasksModel.makeModelIndex(row);
        const rowAppId = String(get(top, TaskManager.AbstractTasksModel.AppId) ?? "").replace(/\.desktop$/, "").trim();
        const pref = String(preferTitle || "");
        if (rowAppId)
            pinUserApp(rowAppId, pref);
        const windows = windowsOf(row);
        if (windows.length === 0) {
            tasksModel.requestActivate(top);
            return;
        }
        // An app with every window put away is hidden, or has only minimized
        // windows: its windows come back at once, as on a Mac.
        if (windows.every(window => get(window, TaskManager.AbstractTasksModel.IsMinimized) === true)) {
            kwin("Ambrosia Show Without Motion");
            reveal.appId = rowAppId;
            reveal.row = row;
            reveal.preferTitle = pref;
            reveal.restart();
            return;
        }
        // When the app has both open and minimized windows, bring forward only
        // its non-minimized windows so separately minimized ones stay in the Dock.
        const shown = windows.filter(window => get(window, TaskManager.AbstractTasksModel.IsMinimized) !== true);
        raise(shown.length > 0 ? shown : windows, pref);
    }
    function raise(windows, preferTitle) {
        const pref = String(preferTitle || "");
        const ordered = windows.slice();
        ordered.sort((a, b) => {
            if (pref !== "") {
                const am = windowTitle(a, "") === pref;
                const bm = windowTitle(b, "") === pref;
                if (am !== bm) return am ? 1 : -1;
            }
            return Number(get(a, TaskManager.AbstractTasksModel.LastActivated) || 0)
                - Number(get(b, TaskManager.AbstractTasksModel.LastActivated) || 0);
        });
        for (const window of ordered) tasksModel.requestActivate(window);
    }
    Timer {
        id: reveal
        property string appId: ""
        property int row: -1
        property string preferTitle: ""
        interval: 100
        onTriggered: {
            // Re-resolve by stable appId so concurrent login-restore insertions
            // into tasksModel cannot shift reveal onto a different app (Round AEE).
            const targetRow = appId !== "" ? apps.rowOfAppId(appId) : row;
            if (targetRow >= 0)
                apps.raise(apps.windowsOf(targetRow), preferTitle);
        }
    }
    // Pending user-requested app whose window hasn't finished mapping yet
    // during login restore: once its row appears in tasksModel, bring it forward
    // and pin it ahead of late-arriving restored windows (Round AEE).
    property string pendingUserApp: ""
    property string pendingUserTitle: ""
    property double pendingUserUntil: 0
    function fulfillPendingUserApp() {
        if (pendingUserApp === "") return;
        if (Date.now() > pendingUserUntil) {
            pendingUserApp = "";
            pendingUserTitle = "";
            return;
        }
        const row = rowOfAppId(pendingUserApp);
        if (row >= 0) {
            const title = pendingUserTitle;
            pendingUserApp = "";
            pendingUserTitle = "";
            activate(row, title);
        }
    }
    // Activates a specific window QModelIndex returned by windowsOf(row).
    function activateWindow(windowIndex) {
        if (windowIndex) {
            const wid = String(get(windowIndex, TaskManager.AbstractTasksModel.AppId) ?? "").replace(/\.desktop$/, "").trim();
            if (wid)
                pinUserApp(wid, windowTitle(windowIndex, ""));
            tasksModel.requestActivate(windowIndex);
        }
    }
    function windowTitle(windowIndex, fallback) {
        const t = String(get(windowIndex, Qt.DisplayRole) ?? "").trim();
        return t !== "" ? t : (fallback || "");
    }
    // The app of a desktop entry brought forward (un-minimized if all its
    // windows are minimized), or started if no window of it is open (unless
    // launchIfClosed is false, used when a running app asks the shell to raise it).
    function activateEntry(entryId, launchIfClosed, preferTitle) {
        const id = String(entryId || "").replace(/\.desktop$/, "").trim();
        if (!id) return false;
        pinUserApp(id, preferTitle);
        const row = rowOfAppId(id);
        if (row >= 0) {
            pendingUserApp = "";
            pendingUserTitle = "";
            activate(row, preferTitle);
            return true;
        }
        pendingUserApp = id;
        pendingUserTitle = String(preferTitle || "");
        pendingUserUntil = Date.now() + 8000;
        if (launchIfClosed !== false)
            Session.launch(id);
        return false;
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
            const pid = Number(get(window, TaskManager.AbstractTasksModel.AppPid));
            if (Number.isInteger(pid) && pid > 1 && !pids.includes(String(pid))) pids.push(String(pid));
        }
        if (pids.length > 0) Quickshell.execDetached(["kill", "-KILL", "--"].concat(pids));
    }

    // Hides every window of a specific Dock app row (or shows them if all hidden).
    function hideRow(row) {
        const windows = windowsOf(row);
        if (windows.length === 0)
            return;
        if (windows.every(w => get(w, TaskManager.AbstractTasksModel.IsMinimized))) {
            activate(row);
            return;
        }
        for (const w of windows) {
            if (!get(w, TaskManager.AbstractTasksModel.IsMinimized))
                tasksModel.requestToggleMinimized(w);
        }
    }

    // Brings `row` forward and hides every other running app (Option+Right-Click > Hide Others).
    function hideOthersFor(row) {
        activate(row);
        for (let r = 0; r < tasksModel.rowCount(); r++) {
            if (r === row) continue;
            for (const w of windowsOf(r)) {
                if (!get(w, TaskManager.AbstractTasksModel.IsMinimized))
                    tasksModel.requestToggleMinimized(w);
            }
        }
    }

    // Individual open windows for the top of a Dock app's context menu.
    function dockWindowEntries(row, appName) {
        const windows = windowsOf(row);
        if (windows.length === 0)
            return [];
        const suffix = appName ? " — " + appName : "";
        return windows.map(w => {
            let title = String(get(w, Qt.DisplayRole) || appName || "Window");
            if (suffix && title.endsWith(suffix) && title.length > suffix.length)
                title = title.slice(0, -suffix.length);
            const isActive = get(w, TaskManager.AbstractTasksModel.IsActive) === true;
            const isMin = get(w, TaskManager.AbstractTasksModel.IsMinimized) === true;
            return {
                text: (isMin ? "◇ " : "") + title,
                checked: isActive,
                action: () => tasksModel.requestActivate(w),
            };
        });
    }

    // Open at Login items synced with ${XDG_CONFIG_HOME:-$HOME/.config}/autostart/<id>.desktop.
    property var loginItems: []
    Process {
        id: readLoginItems
        running: true
        command: ["sh", "-c", 'cfg="${XDG_CONFIG_HOME:-$HOME/.config}"; for f in "$cfg/autostart"/*.desktop; do [ -e "$f" ] || continue; basename -- "$f" .desktop; done']
        stdout: StdioCollector {
            onStreamFinished: apps.loginItems = text.split("\n").map(s => s.trim()).filter(Boolean)
        }
    }
    function isLoginItem(id) {
        const clean = String(id || "").replace(/\.desktop$/, "");
        return clean !== "" && loginItems.includes(clean);
    }
    function toggleLoginItem(id) {
        const clean = String(id || "").replace(/\.desktop$/, "");
        if (!clean || clean.includes("/") || clean.includes("\\") || clean.startsWith("-") || clean === "." || clean === "..") return;
        const on = isLoginItem(clean);
        const cfg = Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config");
        if (on) {
            loginItems = loginItems.filter(x => x !== clean);
            Quickshell.execDetached(["rm", "-f", "--", cfg + "/autostart/" + clean + ".desktop"]);
        } else {
            loginItems = loginItems.concat([clean]);
            Quickshell.execDetached(["sh", "-c",
                'cfg="${XDG_CONFIG_HOME:-$HOME/.config}"; mkdir -p -- "$cfg/autostart" || exit 1; '
                + 'for d in "${XDG_DATA_HOME:-$HOME/.local/share}/applications" /usr/local/share/applications /usr/share/applications /var/lib/flatpak/exports/share/applications; do '
                + 'if [ -f "$d/$1.desktop" ]; then ln -sf -- "$d/$1.desktop" "$cfg/autostart/$1.desktop"; exit 0; fi; done',
                "sh", clean]);
        }
    }
    function desktopFilePath(id) {
        const clean = String(id || "").replace(/\.desktop$/, "");
        if (!clean || clean.includes("/") || clean.includes("\\") || clean === "." || clean === "..") return "";
        return "/usr/share/applications/" + clean + ".desktop";
    }

    // Window actions take the window as { row, child }, captured when the
    // menu offering them opened: by the time one runs, the menu has had the
    // keyboard and the window may not have focus back yet.
    function focusedWindow() {
        return { row: activeRow, child: activeChild };
    }
    function focusedGeometry() {
        const index = indexOf(focusedWindow());
        return index ? get(index, TaskManager.AbstractTasksModel.Geometry) : null;
    }
    function indexOf(window) {
        return window.row < 0 ? null : tasksModel.makeModelIndex(window.row, window.child);
    }
    function minimizeWindow(window) {
        const index = indexOf(window);
        if (index && !get(index, TaskManager.AbstractTasksModel.IsMinimized)) tasksModel.requestToggleMinimized(index);
    }
    function minimizeAll(row) {
        if (row < 0) return;
        for (const w of windowsOf(row)) {
            if (!get(w, TaskManager.AbstractTasksModel.IsMinimized))
                tasksModel.requestToggleMinimized(w);
        }
    }
    function zoomWindow(window) {
        const index = indexOf(window);
        if (index) tasksModel.requestToggleMaximized(index);
    }
    function zoomAll(row) {
        if (row < 0) return;
        for (const w of windowsOf(row))
            tasksModel.requestToggleMaximized(w);
    }
    // A Mac's Fill: the window takes the whole desktop with 8 pt macOS margin
    // (handled by ambrosia_tiles so Return to Previous Size can restore it).
    function fillWindow(window) {
        placeWindow(window, "Ambrosia Tile Fill");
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
    function closeAll(row) {
        if (row < 0) return;
        for (const w of windowsOf(row))
            tasksModel.requestClose(w);
    }
    // Sends the window to a half or a quarter of the screen, or its middle:
    // KWin's own action, by the name its shortcut goes by, on the window in
    // front (which this one is made first).
    function placeWindow(window, where) {
        const index = indexOf(window);
        if (!index) return;
        tasksModel.requestActivate(index);
        // Yield briefly so Popups.close() + requestActivate() settle focus on
        // the target window before KWin's ambrosia_tiles reads workspace.activeWindow.
        Quickshell.execDetached(["sh", "-c",
            'sleep 0.06; exec busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component invokeShortcut s "$1"',
            "sh", String(where)]);
    }
    // A menu's rows for where a window can go: a Mac's Move & Resize.
    function placeEntries(window) {
        const any = window.row >= 0;
        const to = (text, where, shortcut) => ({ text: text, shortcut: shortcut ?? "", enabled: any, action: () => apps.placeWindow(window, where) });
        return [
            { text: Tr.t("Halves"), heading: true, enabled: false },
            to(Tr.t("Left"), "Ambrosia Tile Left", "⌃⌥←"),
            to(Tr.t("Right"), "Ambrosia Tile Right", "⌃⌥→"),
            to(Tr.t("Top"), "Ambrosia Tile Top", "⌃⌥↑"),
            to(Tr.t("Bottom"), "Ambrosia Tile Bottom", "⌃⌥↓"),
            { separator: true },
            { text: Tr.t("Quarters"), heading: true, enabled: false },
            to(Tr.t("Top Left"), "Ambrosia Tile Top Left"),
            to(Tr.t("Top Right"), "Ambrosia Tile Top Right"),
            to(Tr.t("Bottom Left"), "Ambrosia Tile Bottom Left"),
            to(Tr.t("Bottom Right"), "Ambrosia Tile Bottom Right"),
            { separator: true },
            { text: Tr.t("Arrange"), heading: true, enabled: false },
            to(Tr.t("Left & Right"), "Ambrosia Arrange Left Right", "⌃⌥⇧←"),
            to(Tr.t("Right & Left"), "Ambrosia Arrange Right Left", "⌃⌥⇧→"),
            to(Tr.t("Top & Bottom"), "Ambrosia Arrange Top Bottom", "⌃⌥⇧↑"),
            to(Tr.t("Bottom & Top"), "Ambrosia Arrange Bottom Top", "⌃⌥⇧↓"),
            to(Tr.t("Left & Quarters"), "Ambrosia Arrange Left Quarters"),
            to(Tr.t("Right & Quarters"), "Ambrosia Arrange Right Quarters"),
            to(Tr.t("Quarters"), "Ambrosia Arrange Quarters"),
            { separator: true },
            to(Tr.t("Fill"), "Ambrosia Tile Fill", "⌃⌥↩"),
            to(Tr.t("Center"), "Ambrosia Tile Center", "⌃⌥C"),
            to(Tr.t("Return to Previous Size"), "Ambrosia Return Previous Size", "⌃⌥⌫"),
        ].concat(Quickshell.screens.length > 1 ? [
            { separator: true },
            to(Tr.t("Move to Next Display"), "Ambrosia Move Next Screen"),
        ] : []);
    }

    // How a Mac's Window menu ends: Bring All to Front, then the app's
    // windows by name (a window's title without the app's), the one in
    // front checked, one in the Dock with a diamond; choosing one brings
    // it forward.
    function windowEntries(includeBringAll) {
        const withBringAll = includeBringAll !== false;
        const row = activeRow;
        const windows = row < 0 ? [] : windowsOf(row);
        if (windows.length === 0) return [];
        const app = activeName;
        // The app's name at a title's end is left out, as the bar calls it
        // or as the app calls itself (Terminal's windows end in Konsole).
        const canonical = canonicalAppName(activeId);
        const quoted = [app, canonical, String(activeId || "").replace(/\.desktop$/, "").split(".").pop()].filter(name => name !== "")
            .map(name => name.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"));
        const tail = quoted.length === 0 ? null : new RegExp("\\s+[—–-]\\s+(" + quoted.join("|") + ")(\\s*<\\d+>)?$", "i");
        const shown = windows.filter(window => !get(window, TaskManager.AbstractTasksModel.IsMinimized));
        // The window in front stays the one in front.
        const front = windows.find(window => get(window, TaskManager.AbstractTasksModel.IsActive) === true);
        const rows = withBringAll ? [
            { text: Tr.t("Bring All to Front"), enabled: shown.length > 0, action: () => {
                apps.raise(shown);
                if (front) tasksModel.requestActivate(front);
            } },
            { separator: true },
        ] : [];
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

    // The Dock's recent apps, as a Mac's "Show suggested and recent apps
    // in Dock": apps not kept in the Dock that are open or were lately,
    // after a line of their own. Three at most, unless more are open; an
    // app newly opened takes the place of the one closed longest ago.
    // Their ids, oldest first, kept across logins.
    property var recentApps: []
    property bool recentsRead: false
    // The kept apps and the recent ones that are installed, as the Dock
    // shows them (a row each, in this order, before any other open app).
    readonly property var pinned: {
        DesktopEntries.applications.values; // re-read once the entries are scanned
        return Settings.dock.filter(id => DesktopEntries.byId(id));
    }
    readonly property var recents: {
        DesktopEntries.applications.values;
        return Settings.dockRecents ? recentApps.filter(id => !isPinned(id) && DesktopEntries.byId(id)) : [];
    }
    function isRecent(id) {
        return recents.indexOf(id) >= 0;
    }
    // Out of the recent apps (Remove from Dock, or dragged off it).
    function forget(id) {
        keepRecents(recentApps.filter(recent => recent !== id));
    }
    // Clears Recent Items applications (Ambrosia ▸ Recent Items ▸ Clear Menu).
    function clearRecents() {
        keepRecents([]);
    }
    function keepRecents(list) {
        if (JSON.stringify(list) === JSON.stringify(recentApps))
            return;
        recentApps = list;
        recentFile.setText(JSON.stringify(list));
    }
    // How many of the first rows are kept apps: the line before the recent
    // ones stands after them (set by arrange()).
    property int keptRows: 0
    function rowId(row) {
        return (get(tasksModel.makeModelIndex(row), TaskManager.AbstractTasksModel.AppId) ?? "").replace(/\.desktop$/, "");
    }
    // Puts the rows in the Dock's order: the kept apps, then the recent
    // ones, then any other. The task model leaves an open app's row where
    // it was when the app stopped being kept or became recent again, and
    // the line between the two parts wants them apart. With recent apps
    // off nothing is moved (an open app taken off the Dock stays in its
    // place until it closes, as on a Mac).
    function arrange() {
        let at = 0;
        const place = ids => {
            for (const id of ids) {
                let found = -1;
                for (let row = at; row < tasksModel.count; row++) {
                    if (rowId(row) === id) {
                        found = row;
                        break;
                    }
                }
                if (found < 0)
                    continue;
                if (found !== at && (!Settings.dockRecents || !tasksModel.move(found, at)))
                    return false;
                at++;
            }
            return true;
        };
        const kept = place(pinned);
        keptRows = at;
        if (kept)
            place(recents);
    }
    // Reads which apps are open: one not kept in the Dock joins the recent
    // ones, and past three the ones closed longest ago leave.
    function noteOpen() {
        noteRecents();
        arrange();
    }
    function noteRecents() {
        if (!recentsRead || !Settings.dockRecents)
            return;
        const open = [];
        for (let row = 0; row < tasksModel.count; row++) {
            const index = tasksModel.makeModelIndex(row);
            if (get(index, TaskManager.AbstractTasksModel.IsWindow) !== true && !(get(index, TaskManager.AbstractTasksModel.ChildCount) > 0))
                continue;
            // Only an app the task model knows by its desktop file: its
            // windows then take the launcher's place.
            const id = (get(index, TaskManager.AbstractTasksModel.AppId) ?? "").replace(/\.desktop$/, "");
            if (id && !isPinned(id) && DesktopEntries.byId(id) && !open.includes(id))
                open.push(id);
        }
        const list = recentApps.filter(id => !isPinned(id));
        for (const id of open) {
            if (!list.includes(id))
                list.push(id);
        }
        while (list.length > 3) {
            const closed = list.findIndex(id => !open.includes(id));
            if (closed < 0)
                break;
            list.splice(closed, 1);
        }
        keepRecents(list);
    }
    Timer {
        id: noteSoon
        interval: 400
        onTriggered: apps.noteOpen()
    }
    Connections {
        target: Settings
        function onDockChanged() { noteSoon.restart(); }
        function onDockRecentsChanged() { noteSoon.restart(); }
        function onStageManagerChanged() {
            apps.refreshStageApps();
            if (!Settings.loaded)
                return;
            if (Settings.stageManager) {
                if (apps.activeRow >= 0)
                    stageSettle.restart();
            } else {
                stageSettle.stop();
                apps.showAll();
            }
        }
    }
    FileView {
        id: recentFile
        path: Quickshell.statePath("dock-recents.json")
        printErrors: false
        onLoaded: {
            let saved = [];
            try {
                const raw = text();
                saved = (raw && raw.length <= (1 << 20)) ? (JSON.parse(raw) ?? []) : [];
            } catch (error) {
                saved = [];
            }
            apps.recentApps = Array.isArray(saved) ? saved.filter(id => typeof id === "string" && id !== "").slice(0, 12) : [];
            apps.recentsRead = true;
            noteSoon.restart();
        }
        onLoadFailed: {
            apps.recentsRead = true;
            noteSoon.restart();
        }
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
        // The kept apps, then the recent ones: a launcher each, which an
        // open app's windows take the place of.
        launcherList: apps.pinned.concat(apps.recents).map(id => `applications:${id}.desktop`)

        onActiveTaskChanged: apps.update()
        onDataChanged: {
            apps.update();
            apps.fulfillPendingUserApp();
            noteSoon.start();
        }
        onRowsInserted: (parent, first, last) => {
            apps.noteMappedRows(parent, first, last);
            apps.update();
            apps.fulfillPendingUserApp();
            noteSoon.restart();
        }
        onRowsRemoved: {
            apps.update();
            noteSoon.restart();
        }
        onModelReset: {
            apps.update();
            noteSoon.restart();
        }
        onLayoutChanged: apps.update()
    }

    // Plasma's app menu service only collects apps' menus while a menu view
    // holds this name on the session bus; ambrosia-menuview.service holds it
    // from plasma-core.target, and this fallback covers standalone shell runs.
    Process {
        running: true
        command: ["sh", "-c", "dbus-send --session --dest=org.freedesktop.DBus --print-reply /org/freedesktop/DBus org.freedesktop.DBus.NameHasOwner string:org.kde.kappmenuview 2>/dev/null | grep -q 'boolean true' || exec dbus-test-tool black-hole --session --name=org.kde.kappmenuview"]
    }
}
