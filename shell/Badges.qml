pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// What apps say of themselves for the Dock to show on their icons: a
// count (a Mac's red badge) and how far along something is. Apps here
// say it the way the Unity launcher asked for, which Chromium, Electron,
// Telegram, Thunderbird and KDE's own apps all do: a signal,
// com.canonical.Unity.LauncherEntry.Update("application://id.desktop",
// { count, count-visible, progress, progress-visible, urgent }), heard
// through busctl's monitor as lines of JSON (as Hud.qml hears KDE's
// volume display). What an app said goes when it leaves the bus.
Singleton {
    id: badges

    // By app id ("org.ambrosia.reminders"): { count, countVisible,
    // progress (0 to 1), progressVisible, sender }.
    property var entries: Object.create(null)

    // The count to show on an app's icon; 0: none.
    function badgeBlocked(appId) {
        const off = Settings.notificationsNoBadge ?? [];
        if (!off || off.length === 0)
            return false;
        if (off.includes(appId))
            return true;
        const entry = DesktopEntries.byId(appId);
        return !!(entry && entry.name && off.includes(entry.name));
    }
    function count(appId) {
        if (!appId || badgeBlocked(appId))
            return 0;
        const said = Object.prototype.hasOwnProperty.call(entries, appId) ? entries[appId] : undefined;
        return said !== undefined && said.countVisible && said.count > 0 ? said.count : 0;
    }
    // How far along (0 to 1); -1: nothing to show.
    function progress(appId) {
        if (!appId)
            return -1;
        const said = Object.prototype.hasOwnProperty.call(entries, appId) ? entries[appId] : undefined;
        return said !== undefined && said.progressVisible ? Math.max(0, Math.min(1, said.progress)) : -1;
    }
    // What shows now, kept in a file for whoever draws apps' icons outside
    // the shell: ⌘Tab's strip is KWin's, and reads it as it opens (through
    // org.ambrosia.kwin's Apps). { "org.ambrosia.reminders": { "count": 3,
    // "progress": -1 } }, only the apps with something to show.
    function shown() {
        const now = {};
        for (const id of Object.keys(entries)) {
            const each = { count: count(id), progress: progress(id) };
            if (each.count > 0 || each.progress >= 0)
                now[id] = each;
        }
        return now;
    }
    property string kept: ""
    function keep() {
        const now = JSON.stringify(shown());
        if (now === kept)
            return;
        kept = now;
        file.setText(now);
    }
    onEntriesChanged: keep()
    Connections {
        target: Settings
        function onNotificationsNoBadgeChanged() { badges.keep(); }
    }
    // A file left by a shell that ended badly says nothing of this one.
    Component.onCompleted: keep()
    FileView {
        id: file
        path: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ambrosia-badges.json"
        printErrors: false
    }

    // Live Activity Monitor Dock Icon telemetry (written atomically by
    // ambrosia-activity-monitor when View ▸ Dock Icon is not "icon").
    property var activityDock: null
    function parseActivityDock(raw) {
        const s = String(raw ?? "").trim();
        if (s === "" || s.length > (1 << 20)) {
            activityDock = null;
            return;
        }
        try {
            const parsed = JSON.parse(s);
            activityDock = (parsed && typeof parsed === "object" && parsed.mode && parsed.mode !== "icon") ? parsed : null;
        } catch (e) {
            activityDock = null;
        }
    }
    FileView {
        id: activityDockFile
        path: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ambrosia-activity-dock.json"
        watchChanges: true
        printErrors: false
        onLoaded: badges.parseActivityDock(text())
        onFileChanged: reload()
        onLoadFailed: badges.activityDock = null
    }

    // {"type":"signal","sender":":1.52","member":"Update","payload":{"type":"sa{sv}",
    //  "data":["application://org.ambrosia.reminders.desktop",{"count":{"type":"x","data":3},…}]}}
    function heard(line) {
        if (!line || line.length > 65536)
            return;
        let call;
        try {
            call = JSON.parse(line);
        } catch (error) {
            return;
        }
        const said = call?.payload?.data ?? [];
        if (call?.member === "NameOwnerChanged") {
            // A program gone from the bus: what it said goes with it.
            if (said.length === 3 && said[2] === "" && String(said[0]).startsWith(":") && Object.values(entries).some(each => each.sender === said[0])) {
                const left = Object.create(null);
                for (const id of Object.keys(entries)) {
                    if (entries[id].sender !== said[0])
                        left[id] = entries[id];
                }
                entries = left;
            }
            return;
        }
        if (call?.member !== "Update" || typeof said[0] !== "string" || typeof said[1] !== "object" || said[1] === null)
            return;
        const id = said[0].replace(/^application:\/\//, "").replace(/\.desktop$/, "");
        if (id === "" || id === "__proto__" || id === "constructor" || id === "prototype")
            return;
        const hasExisting = Object.prototype.hasOwnProperty.call(entries, id);
        if (!hasExisting && Object.keys(entries).length >= 256)
            return;
        const given = (name) => said[1][name]?.data;
        const prev = hasExisting ? entries[id] : {};
        const now = Object.assign({ count: 0, countVisible: false, progress: 0, progressVisible: false }, prev, { sender: call.sender ?? "" });
        if (given("count") !== undefined) {
            const c = Number(given("count"));
            now.count = Number.isFinite(c) ? Math.max(0, Math.min(999999, Math.trunc(c))) : 0;
        }
        if (given("count-visible") !== undefined)
            now.countVisible = given("count-visible") === true;
        if (given("progress") !== undefined) {
            const p = Number(given("progress"));
            now.progress = Number.isFinite(p) ? p : 0;
        }
        if (given("progress-visible") !== undefined)
            now.progressVisible = given("progress-visible") === true;
        const next = Object.assign(Object.create(null), entries);
        next[id] = now;
        entries = next;
    }

    Process {
        id: listen
        running: true
        command: ["busctl", "--user", "monitor", "--json=short",
                  "--match", "type='signal',interface='com.canonical.Unity.LauncherEntry',member='Update'",
                  "--match", "type='signal',sender='org.freedesktop.DBus',member='NameOwnerChanged',arg2=''"]
        stdout: SplitParser {
            onRead: line => badges.heard(line)
        }
        // The bus went away under it (a session ending): try again later.
        onExited: again.start()
    }
    Timer {
        id: again
        interval: 5000
        onTriggered: listen.running = true
    }
}
