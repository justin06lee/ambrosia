pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick
import Ambrosia

// Every notification the shell has heard, for the banners and the
// notification center. The shell is the session's notification server
// (plasmashell, which would be, doesn't run in Ambrosia).
//
// A notification stays with its app after its banner leaves, as GNOME keeps
// it and as a Mac keeps it in Notification Center: its actions still work
// from there, and it closes only when it's clicked, cleared, or its app takes
// it back. Expiring it when the banner left would tell the app it was
// refused (bluedevil takes that as Cancel). Only transient ones, and the
// oldest past a limit, are let go when their banner leaves.
//
// Focus (Do Not Disturb) holds back the banners of all but urgent ones; they
// still reach the center. An app turned off in Settings is held back whatever
// it says, and kept nowhere. Settings' list of apps is those heard from here.
// The center's list outlives the shell (statePath, notifications.json); after
// a restart its entries have no app on the other end, and a click opens the
// app instead.
Singleton {
    id: store

    // What the center lists, newest first: { key, nid, app, entry, icon,
    // plain, summary, body, time, urgent }. nid is the live notification's id, or
    // -1 once it's gone (it came from before a restart, or was let go).
    property var history: []
    // The notifications with a banner up, newest first, as { nid }.
    readonly property ListModel banners: ListModel {}
    // The center's history by app, the app heard from last first:
    // { app, entry, icon, records (newest first), time }.
    readonly property var groups: {
        const byApp = new Map();
        for (const record of history) {
            const name = record.app || "Notification";
            if (!byApp.has(name))
                byApp.set(name, { app: name, entry: record.entry, icon: record.icon, records: [], time: record.time });
            byApp.get(name).records.push(record);
        }
        return Array.from(byApp.values());
    }
    readonly property bool centerOpen: Popups.kind === "notificationCenter"

    property int nextKey: 1
    property double lastChimeMs: 0
    property var mutedUntil: Object.create(null)
    property bool screenLocked: false
    readonly property int keepLive: 32
    readonly property int keepRecords: 100

    Timer {
        interval: 10000
        repeat: true
        running: !Settings.notificationsWhenLocked
        onTriggered: {
            if (!lockStateProbe.running)
                lockStateProbe.running = true;
        }
    }
    Process {
        id: lockStateProbe
        command: ["sh", "-c", "qdbus6 org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.GetActive 2>/dev/null || qdbus org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.GetActive 2>/dev/null || echo false"]
        stdout: StdioCollector {
            onStreamFinished: {
                store.screenLocked = text.trim() === "true";
            }
        }
    }

    function isAppMuted(app) {
        if (!app) return false;
        const until = Object.prototype.hasOwnProperty.call(mutedUntil, app) ? mutedUntil[app] : 0;
        return until > Date.now();
    }
    function muteApp(app, durationMs) {
        if (!app || app === "__proto__" || app === "constructor" || app === "prototype" || !Number.isFinite(durationMs) || durationMs <= 0) return;
        const next = Object.assign(Object.create(null), mutedUntil);
        next[app] = Date.now() + durationMs;
        mutedUntil = next;
    }
    function unmuteApp(app) {
        if (!app || !Object.prototype.hasOwnProperty.call(mutedUntil, app)) return;
        const next = Object.assign(Object.create(null), mutedUntil);
        delete next[app];
        mutedUntil = next;
    }
    function muteAppForToday(app) {
        const now = new Date();
        const midnight = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1, 0, 0, 0, 0);
        muteApp(app, Math.max(60 * 1000, midnight.getTime() - now.getTime()));
    }
    function toggleDeliverQuietly(app) {
        if (!app) return;
        const cur = Array.from(Settings.notificationsQuiet ?? []);
        Settings.notificationsQuiet = cur.includes(app) ? cur.filter(x => x !== app) : cur.concat([app]);
    }
    function appMenuEntries(app, onSilence) {
        if (!app) return [];
        const items = [];
        if (isAppMuted(app)) {
            items.push({ text: Tr.fmt("Unmute “%1”", app), action: () => unmuteApp(app) });
        } else {
            items.push({ text: Tr.t("Mute for 1 Hour"), action: () => { muteApp(app, 3600 * 1000); if (onSilence) onSilence(); } });
            items.push({ text: Tr.t("Mute for Today"), action: () => { muteAppForToday(app); if (onSilence) onSilence(); } });
        }
        const isQuiet = (Settings.notificationsQuiet ?? []).includes(app);
        items.push({
            text: isQuiet ? Tr.t("Deliver Prominently") : Tr.t("Deliver Quietly"),
            action: () => { toggleDeliverQuietly(app); if (!isQuiet && onSilence) onSilence(); }
        });
        if (!(Settings.notificationsOff ?? []).includes(app)) {
            items.push({
                text: Tr.fmt("Turn Off Notifications from “%1”", app),
                action: () => {
                    Settings.notificationsOff = Array.from(Settings.notificationsOff ?? []).concat([app]);
                    if (onSilence) onSilence();
                }
            });
        }
        return items;
    }

    readonly property NotificationServer server: NotificationServer {
        keepOnReload: true
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: notification => store.heard(notification)
    }

    // The live notification with this id, or null.
    function live(nid) {
        if (nid < 0) return null;
        return server.trackedNotifications.values.find(n => n.id === nid) ?? null;
    }

    function entryOf(notification) {
        const id = notification.desktopEntry;
        return (id && DesktopEntries.byId(id)) || DesktopEntries.heuristicLookup(notification.appName) || null;
    }

    // The notification's own picture, else its app's icon, as a source URL.
    function iconOf(notification, entry) {
        const icon = String(notification.appIcon ?? "");
        if (notification.image) return notification.image;
        if (icon.startsWith("/")) return FileKinds.url(icon);
        if (icon.startsWith("file://") || icon.startsWith("image://")) return icon;
        if (icon.includes("://")) return Quickshell.iconPath(Apps.iconName(entry?.icon ?? ""), "dialog-information");
        // (Calendar's says today's date: Apps.iconName.)
        return (icon ? Quickshell.iconPath(Apps.iconName(icon), true) : "") || Quickshell.iconPath(Apps.iconName(entry?.icon ?? ""), "dialog-information");
    }

    // Whether that is an icon by name with no tile of its own, to be set on
    // a plain one (AppTile). A picture, the notification's or a file, is not.
    function plainOf(notification, entry) {
        const icon = String(notification.appIcon ?? "");
        // notify-send hands an icon's name over as the picture.
        if (notification.image) return plainSource(notification.image);
        if (icon.startsWith("/") || icon.includes("://")) return false;
        const name = icon && Quickshell.iconPath(icon, true) ? icon : entry?.icon ?? "";
        return !Theme.tileIcons.includes(name);
    }

    // The same from a source alone, for what was heard before `plain` was
    // kept: Quickshell's source for an icon by name is image://icon/<name>.
    function plainSource(source) {
        const themed = "image://icon/";
        const str = String(source ?? "");
        if (!str.startsWith(themed)) return false;
        const name = str.slice(themed.length).split("?")[0].replace(/^(org\.ambrosia\.calendar)-\d+$/, "$1");
        // A file's path comes the same way: a picture.
        return !name.startsWith("/") && !Theme.tileIcons.includes(name);
    }

    // KWin's word that apps are still open ten seconds into a log out
    // (one asking about unsaved changes): its notification, with Cancel
    // Logout and Log Out Anyway, says it logs out anyway in two minutes,
    // and it does, whatever wasn't saved. A Mac's log out times out
    // instead and everything stays as it is. So the notification is let
    // go (which KWin takes as Cancel Logout) a hundred seconds after it
    // came, ten before KWin would go ahead, and its last line says so.
    function stillOpen(notification) {
        return (notification.hints ?? {})["x-kde-eventId"] === "cancellogout"
            || (notification.actions ?? []).some(action => action.text === "Cancel Logout");
    }
    function summaryOf(notification) {
        return stillOpen(notification) ? "Log out is waiting" : String(notification.summary ?? "");
    }
    function bodyOf(notification) {
        const body = String(notification.body ?? "");
        return stillOpen(notification)
            ? body.replace(/Logging out anyway in 2 minutes\.?/, "Log out is called off in 2 minutes if they stay open.")
            : body;
    }
    property int waitingNid: -1
    readonly property Timer callOff: Timer {
        interval: 100 * 1000
        onTriggered: {
            const waiting = store.live(store.waitingNid);
            if (!waiting) return;
            // KWin lists them a line each, after a bullet.
            const apps = String(waiting.body ?? "").split("\n").filter(line => line.startsWith("• ")).map(line => line.slice(2).trim());
            waiting.dismiss();
            Session.timedOut(apps);
        }
    }

    function heard(notification) {
        if (!notification) return;
        const entry = entryOf(notification);
        if (stillOpen(notification)) {
            waitingNid = notification.id;
            callOff.restart();
        }
        const app = notification.appName || entry?.name || "";
        if (app !== "") {
            const appsList = Array.from(Settings.notificationApps ?? []);
            const known = appsList.some(each => each.split("\t")[0] === app);
            if (!known)
                Settings.notificationApps = appsList.concat([`${app}\t${entry?.icon ?? notification.appIcon ?? ""}`]);
            if ((Settings.notificationsOff ?? []).includes(app)) return;
        }
        const urgent = notification.urgency === NotificationUrgency.Critical;
        // Focus (DND), mirroring/lock suppression, per-app temporary mute, or "Deliver Quietly" hold back banners & sounds while still keeping non-transient items in Notification Center.
        const mirroringQuiet = Quickshell.screens.length > 1 && Settings.notificationsWhenMirroring !== "allow";
        const lockedQuiet = store.screenLocked && !Settings.notificationsWhenLocked;
        const quiet = (Settings.doNotDisturb || mirroringQuiet || lockedQuiet || isAppMuted(app) || (Settings.notificationsQuiet ?? []).includes(app)) && !urgent;
        if (quiet && notification.transient) return;

        notification.tracked = true;
        const nid = notification.id;
        notification.closed.connect(reason => store.gone(nid, reason));

        if (!notification.transient) {
            const record = {
                key: nextKey++, nid: nid, app: app, entry: entry?.id ?? notification.desktopEntry ?? "",
                icon: iconOf(notification, entry), plain: plainOf(notification, entry), summary: summaryOf(notification), body: bodyOf(notification),
                time: Date.now(), urgent: urgent,
            };
            history = [record].concat(history).slice(0, keepRecords);
            letGoOldest();
            saveSoon.restart();
        }
        // In the center already when it's open, unless it needs an answer or uses persistent Alerts style.
        const isAlert = (Settings.notificationsAlerts ?? []).includes(app);
        const waits = urgent || isAlert || notification.expireTimeout === 0;
        if (!quiet && (!centerOpen || waits))
            banners.insert(0, { nid: nid });
        const hints = notification.hints ?? {};
        const soundMuted = (Settings.notificationsMuteSound ?? []).includes(app);
        if (!quiet && !soundMuted && !hints["suppress-sound"]) {
            const now = Date.now();
            if (now - lastChimeMs >= 900) {
                lastChimeMs = now;
                const wanted = String(hints["sound-name"] ?? "");
                const allowedSounds = ["bell", "message-new-instant", "complete", "power-plug", "message-sent-email"];
                Session.sound(allowedSounds.includes(wanted) ? wanted : "message-new-instant");
            }
        }
    }

    // Its app closed it, or it was clicked or cleared: out of the center
    // too. Let go (expired) by us, it stays listed.
    function gone(nid, reason) {
        if (nid === waitingNid) {
            waitingNid = -1;
            callOff.stop();
        }
        dropBanner(nid);
        if (reason === NotificationCloseReason.Expired) {
            history = history.map(r => r.nid === nid ? Object.assign({}, r, { nid: -1 }) : r);
        } else {
            history = history.filter(r => r.nid !== nid);
        }
        saveSoon.restart();
    }

    function dropBanner(nid) {
        for (let i = 0; i < banners.count; i++) {
            if (banners.get(i).nid === nid) {
                banners.remove(i);
                return;
            }
        }
    }

    // A banner's time is up: it goes, the notification stays in the center
    // (a transient one goes altogether).
    function bannerDone(nid) {
        dropBanner(nid);
        const notification = live(nid);
        if (notification && (notification.transient || !history.some(r => r.nid === nid)))
            notification.expire();
    }

    // Past keepLive, the oldest are let go: still listed, no longer live.
    function letGoOldest() {
        const liveOnes = history.filter(r => r.nid >= 0);
        for (const record of liveOnes.slice(keepLive)) {
            if (bannerUp(record.nid)) continue;
            live(record.nid)?.expire();
        }
    }

    function bannerUp(nid) {
        for (let i = 0; i < banners.count; i++) {
            if (banners.get(i).nid === nid) return true;
        }
        return false;
    }

    // A click on a notification: its default action if its app still
    // listens, else its app brought forward (or started), as a Mac opens it.
    function open(record) {
        if (!record) return;
        const notification = live(record.nid);
        const action = (notification?.actions ?? []).find(a => a.identifier === "default") ?? null;
        if (action) {
            action.invoke();
            if (notification.resident) dismissOne(record);
            return;
        }
        if (record.entry) Apps.activateEntry(record.entry);
        dismissOne(record);
    }

    // A click on a banner: the same, for one the center may not list.
    function openLive(nid) {
        const record = history.find(r => r.nid === nid);
        if (record) {
            dropBanner(nid);
            open(record);
            return;
        }
        const notification = live(nid);
        const action = (notification?.actions ?? []).find(a => a.identifier === "default") ?? null;
        if (action) action.invoke();
        else if (notification) notification.dismiss();
    }

    function dismissOne(record) {
        const notification = live(record.nid);
        history = history.filter(r => r.key !== record.key);
        if (notification) notification.dismiss();
        saveSoon.restart();
    }
    function clearApp(app) {
        const going = history.filter(r => (r.app || "Notification") === app);
        history = history.filter(r => (r.app || "Notification") !== app);
        for (const record of going) live(record.nid)?.dismiss();
        saveSoon.restart();
    }
    function clearAll() {
        const going = history;
        history = [];
        for (const record of going) live(record.nid)?.dismiss();
        saveSoon.restart();
    }
    function clearBanners() {
        const ids = [];
        for (let i = 0; i < banners.count; i++) ids.push(banners.get(i).nid);
        for (const nid of ids) bannerDone(nid);
    }

    // Opening the center takes the banners in, but for those waiting on an answer.
    onCenterOpenChanged: {
        if (!centerOpen) return;
        for (let i = banners.count - 1; i >= 0; i--) {
            const notification = live(banners.get(i).nid);
            const app = notification ? (notification.appName || entryOf(notification)?.name || "") : "";
            const isAlert = app !== "" && (Settings.notificationsAlerts ?? []).includes(app);
            const waits = notification && (notification.urgency === NotificationUrgency.Critical || isAlert || notification.expireTimeout === 0);
            if (!waits) banners.remove(i);
        }
    }

    // Kept across restarts; what's read back has no app on the other end.
    FileView {
        id: file
        path: Quickshell.statePath("notifications.json")
        printErrors: false
        onLoaded: {
            const raw = text();
            if (!raw || raw.length > (8 << 20)) return;
            let saved = [];
            try {
                saved = JSON.parse(raw) ?? [];
            } catch (e) {
                saved = [];
            }
            if (!Array.isArray(saved)) return;
            const restored = saved
                .slice(0, store.keepRecords)
                .filter(r => r && typeof r === "object")
                .map(r => Object.assign({}, r, { nid: -1, key: store.nextKey++ }));
            store.history = store.history.concat(restored).slice(0, store.keepRecords);
        }
    }
    Timer {
        id: saveSoon
        interval: 1000
        onTriggered: {
            // What a live one says now: apps update theirs in place.
            const records = store.history.map(r => {
                const notification = store.live(r.nid);
                return notification ? Object.assign({}, r, { summary: notification.summary, body: notification.body }) : r;
            });
            file.setText(JSON.stringify(records));
        }
    }
}
