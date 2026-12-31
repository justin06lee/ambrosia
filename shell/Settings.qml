pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "focus_schedule.mjs" as FocusSched
import "settings_sync.mjs" as SettingsSync

// The shell's settings, kept in ~/.config/ambrosia/settings.json, which the
// Settings app reads and writes too: a change from either reaches the other.
// Writes preserve any extra keys written by Settings (Preferences.set) so
// shell updates never clobber System Settings preferences.
Singleton {
    id: settings

    // Desktop file ids pinned to the Dock, in order. Pins for apps that
    // aren't installed are skipped.
    property alias dock: adapter.dock
    property alias dockFolders: adapter.dockFolders
    // "auto", "light" or "dark"; dark is what it comes to (Appearance.qml).
    property alias appearance: adapter.appearance
    property alias dark: adapter.dark
    property alias accent: adapter.accent
    property alias accentMode: adapter.accentMode
    property alias glassTint: adapter.glassTint
    property alias highlightColor: adapter.highlightColor
    property alias folderColor: adapter.folderColor
    property alias sidebarIconSize: adapter.sidebarIconSize
    property alias iconStyle: adapter.iconStyle
    property alias scrollBarVisibility: adapter.scrollBarVisibility
    property alias doNotDisturb: adapter.doNotDisturb
    property alias dndUntil: adapter.dndUntil
    property alias focusMode: adapter.focusMode
    property alias focusSchedules: adapter.focusSchedules
    property alias focusCustomList: adapter.focusCustomList
    property string focusAutoActive: ""
    property string focusDismissedSchedule: ""
    property alias airdrop: adapter.airdrop
    property alias stageManager: adapter.stageManager
    // The desktop picture: "nectar" (ours, day or night with the appearance),
    // a picture's path, or a color as "#rrggbb"; how a picture fits the
    // screen; the pictures added so far, for Settings to offer again.
    property alias wallpaper: adapter.wallpaper
    property alias wallpaperTint: adapter.wallpaperTint
    property alias wallpaperTintColor: adapter.wallpaperTintColor
    property alias wallpaperFit: adapter.wallpaperFit
    property alias wallpaperRecent: adapter.wallpaperRecent
    property alias wallpaperAsScreenSaver: adapter.wallpaperAsScreenSaver
    // The Dock: the icons' size in points; how much the one under the pointer
    // grows, 0 (not at all) to 1 (to twice its size); "left", "bottom" or
    // "right"; hidden until the pointer reaches its edge; launching apps
    // bounce; dots under running ones.
    property alias dockSize: adapter.dockSize
    property alias dockMagnification: adapter.dockMagnification
    property alias dockPosition: adapter.dockPosition
    property alias dockAutohide: adapter.dockAutohide
    property alias dockBounce: adapter.dockBounce
    property alias dockIndicators: adapter.dockIndicators
    property alias dockMinimizeToApp: adapter.dockMinimizeToApp
    // After the kept apps, a line and the apps open or used lately that
    // aren't kept (Apps.recents), as a Mac's Dock shows them.
    property alias dockRecents: adapter.dockRecents
    // The menu bar: "always", "fullscreen" (hidden only under a full-screen
    // window) or "never"; its glass or none; the status items not shown, by
    // owner; those of Focus, Sound and Now Playing shown even when idle; and
    // how the clock reads.
    property alias menuBarAutohide: adapter.menuBarAutohide
    property alias menuBarBackground: adapter.menuBarBackground
    property alias menuBarHidden: adapter.menuBarHidden
    property alias menuBarAlways: adapter.menuBarAlways
    property alias menuBarExtras: adapter.menuBarExtras
    property alias liveActivityNowPlaying: adapter.liveActivityNowPlaying
    property alias liveActivityScreenshot: adapter.liveActivityScreenshot
    property alias clockDate: adapter.clockDate
    property alias clockWeekday: adapter.clockWeekday
    property alias clock24: adapter.clock24
    property alias clockAmPm: adapter.clockAmPm
    property alias clockSeconds: adapter.clockSeconds
    property alias clockAnalog: adapter.clockAnalog
    property alias clockFlash: adapter.clockFlash
    // Notifications: banners show what they say, or only that there's one;
    // the apps heard from so far, each "name<tab>icon"; those turned off.
    property alias notificationPreviews: adapter.notificationPreviews
    property alias notificationPreviewsMode: adapter.notificationPreviewsMode
    property alias notificationsSummarize: adapter.notificationsSummarize
    property alias notificationApps: adapter.notificationApps
    property alias notificationsOff: adapter.notificationsOff
    property alias notificationsQuiet: adapter.notificationsQuiet
    property alias notificationsNoBadge: adapter.notificationsNoBadge
    property alias notificationsMuteSound: adapter.notificationsMuteSound
    property alias notificationsAlerts: adapter.notificationsAlerts
    property alias notificationsWhenMirroring: adapter.notificationsWhenMirroring
    property alias notificationsWhenLocked: adapter.notificationsWhenLocked
    property alias notificationsWhenSleeping: adapter.notificationsWhenSleeping
    property alias ncHiddenWidgets: adapter.ncHiddenWidgets
    property alias ncWidgetOrder: adapter.ncWidgetOrder
    property alias ncWorldClockCities: adapter.ncWorldClockCities
    property alias ncWeatherLocation: adapter.ncWeatherLocation
    // Language & Region preferences shared with System Settings.
    property alias regionTemperature: adapter.regionTemperature
    property alias regionMeasurement: adapter.regionMeasurement
    property alias regionFirstDay: adapter.regionFirstDay
    property alias liveText: adapter.liveText
    // Search: the kinds of result turned off, of "apps", "settings",
    // "calculator", "files" and "folders", and kinds of file as
    // "files:images" (Search.qml's kinds).
    property alias searchOff: adapter.searchOff
    property alias searchExcludedPaths: adapter.searchExcludedPaths
    property alias searchHistory: adapter.searchHistory
    property alias searchRelatedContent: adapter.searchRelatedContent
    property alias searchQuickKeys: adapter.searchQuickKeys
    property alias searchClipboard: adapter.searchClipboard
    property alias searchClipboardDuration: adapter.searchClipboardDuration
    property alias searchClipboardClearedAt: adapter.searchClipboardClearedAt
    property alias searchSaveHistory: adapter.searchSaveHistory
    // How the desktop's icons are ordered: "name", "kind" or "date", whether
    // files are grouped into macOS Desktop Stacks by kind, whether icons are
    // shown on the Desktop / in Stage Manager, and wallpaper click-to-reveal.
    property alias desktopSort: adapter.desktopSort
    property alias desktopStacks: adapter.desktopStacks
    property alias desktopStackGroup: adapter.desktopStackGroup
    property alias desktopIconSize: adapter.desktopIconSize
    property alias desktopGridSpacing: adapter.desktopGridSpacing
    property alias desktopTextSize: adapter.desktopTextSize
    property alias desktopLabelPosition: adapter.desktopLabelPosition
    property alias desktopShowItemInfo: adapter.desktopShowItemInfo
    property alias desktopShowPreview: adapter.desktopShowPreview
    property alias desktopShowItems: adapter.desktopShowItems
    property alias stageManagerShowItems: adapter.stageManagerShowItems
    property alias clickWallpaperToShowDesktop: adapter.clickWallpaperToShowDesktop
    // Accessibility & sound settings shared with System Settings.
    property alias reduceTransparency: adapter.reduceTransparency
    property alias reduceMotion: adapter.reduceMotion
    property alias increaseContrast: adapter.increaseContrast
    property alias showBorders: adapter.showBorders
    property alias differentiateWithoutColor: adapter.differentiateWithoutColor
    property alias uiSoundEffects: adapter.uiSoundEffects
    property alias startupSound: adapter.startupSound
    property alias bgSoundsEnabled: adapter.bgSoundsEnabled
    property alias bgSoundKind: adapter.bgSoundKind
    property alias bgSoundVolume: adapter.bgSoundVolume
    property alias bgSoundEq: adapter.bgSoundEq
    property alias bgSoundTimer: adapter.bgSoundTimer
    property alias bgSoundOffWhenIdle: adapter.bgSoundOffWhenIdle
    property alias speechRate: adapter.speechRate
    property alias speechVolume: adapter.speechVolume
    property alias globeKeyAction: adapter.globeKeyAction
    property alias a11yShortcut: adapter.a11yShortcut
    property alias a11yShortcutFeature: adapter.a11yShortcutFeature
    // How the Dock Downloads stack is sorted ("date", "name", "kind"),
    // displayed on the Dock ("stack", "folder"), and opened ("automatic", "fan", "grid", "list").
    property alias stackSort: adapter.stackSort
    property alias stackDisplay: adapter.stackDisplay
    property alias stackView: adapter.stackView
    // Order of reorderable status items in the Menu Bar (⌘-dragged).
    property alias menuBarOrder: adapter.menuBarOrder
    property alias batteryPercentage: adapter.batteryPercentage
    property alias recentItemsLimit: adapter.recentItemsLimit
    property alias menuBarSize: adapter.menuBarSize
    readonly property int menuBarHeight: menuBarSize === "large" ? 36 : 30
    // ⇧⌘5 Screenshot & Screen Recording preferences.
    property alias screenshotSaveTo: adapter.screenshotSaveTo
    property alias screenshotTimer: adapter.screenshotTimer
    property alias screenshotThumbnail: adapter.screenshotThumbnail
    property alias screenshotPointer: adapter.screenshotPointer
    property alias screenshotMode: adapter.screenshotMode
    property alias screenshotRemember: adapter.screenshotRemember
    // A new account's welcome is still to be shown (Welcome.qml).
    property alias welcome: adapter.welcome
    // Read once: from here on, a change is one somebody made.
    property bool loaded: false
    // Blocks spurious savePreservingExtras() write-backs while FileView is
    // populating JsonAdapter on startup or external file reload, preventing
    // stale extraKeys from clobbering keys written by System Settings.
    property bool reloading: true
    // Extra keys written by Settings (Preferences.set) that aren't shell-owned.
    property var extraKeys: Object.create(null)
    property bool hasExplicitSaveHistory: false
    property string lastWritten: ""
    readonly property var managedKeys: [
        "dock", "dockFolders", "appearance", "dark", "accent", "accentMode", "glassTint",
        "highlightColor", "folderColor", "sidebarIconSize", "iconStyle", "scrollBarVisibility", "doNotDisturb", "dndUntil", "focusMode", "focusSchedules", "focusCustomList", "airdrop",
        "stageManager", "wallpaper", "wallpaperTint", "wallpaperTintColor", "wallpaperFit", "wallpaperRecent", "wallpaperAsScreenSaver",
        "dockSize", "dockMagnification", "dockPosition", "dockAutohide",
        "dockBounce", "dockIndicators", "dockMinimizeToApp", "menuBarAutohide", "menuBarBackground",
        "menuBarHidden", "menuBarAlways", "menuBarExtras", "liveActivityNowPlaying", "liveActivityScreenshot", "clockDate",
        "clockWeekday", "clock24", "clockAmPm", "clockSeconds", "clockAnalog", "clockFlash",
        "notificationPreviews", "notificationPreviewsMode", "notificationsSummarize", "notificationApps", "notificationsOff", "notificationsQuiet", "notificationsNoBadge", "notificationsMuteSound", "notificationsAlerts", "notificationsWhenMirroring", "notificationsWhenLocked", "notificationsWhenSleeping", "ncHiddenWidgets", "ncWidgetOrder", "ncWorldClockCities", "ncWeatherLocation",
        "regionTemperature", "regionMeasurement", "regionFirstDay", "liveText",
        "searchOff", "searchExcludedPaths", "searchHistory", "searchRelatedContent", "searchQuickKeys", "searchClipboard", "searchClipboardDuration", "searchClipboardClearedAt", "searchSaveHistory", "desktopSort", "desktopStacks", "desktopStackGroup", "desktopIconSize", "desktopGridSpacing", "desktopTextSize", "desktopLabelPosition", "desktopShowItemInfo", "desktopShowPreview", "desktopShowItems",
        "stageManagerShowItems", "clickWallpaperToShowDesktop",
        "reduceTransparency", "reduceMotion", "increaseContrast", "showBorders", "differentiateWithoutColor", "uiSoundEffects",
        "startupSound", "bgSoundsEnabled", "bgSoundKind", "bgSoundVolume", "bgSoundEq", "bgSoundTimer", "bgSoundOffWhenIdle", "speechRate", "speechVolume", "globeKeyAction", "a11yShortcut", "a11yShortcutFeature", "welcome", "migrated", "dockRecents", "stackSort",
        "stackDisplay", "stackView", "menuBarOrder", "batteryPercentage", "recentItemsLimit", "menuBarSize", "screenshotSaveTo",
        "screenshotTimer", "screenshotThumbnail", "screenshotPointer",
        "screenshotMode", "screenshotRemember",
    ]
    function toPlain(v) {
        if (v !== null && typeof v === "object" && typeof v.length === "number") {
            const arr = [];
            for (let i = 0; i < v.length; i++) arr.push(v[i]);
            return arr;
        }
        return v;
    }
    function absorbExtras(rawText) {
        if (!rawText || rawText.length > (8 << 20)) return;
        try {
            const parsed = JSON.parse(rawText);
            if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) return;
            hasExplicitSaveHistory = Object.prototype.hasOwnProperty.call(parsed, "searchSaveHistory");
            const kept = Object.create(null);
            const known = new Set(managedKeys);
            for (const key of Object.keys(parsed)) {
                if (key === "__proto__" || key === "constructor" || key === "prototype") continue;
                if (!known.has(key))
                    kept[key] = parsed[key];
            }
            extraKeys = kept;
        } catch (_) {}
    }
    function buildJson() {
        const merged = Object.assign(Object.create(null), extraKeys);
        for (let i = 0; i < managedKeys.length; i++) {
            const key = managedKeys[i];
            merged[key] = toPlain(adapter[key]);
        }
        return JSON.stringify(merged, null, 4) + "\n";
    }
    property bool dirtyWhileReloading: false
    property bool corrupt: false
    property bool corruptNotified: false
    property bool probeReadable: true
    property bool quarantineInFlight: false
    property string pendingNoticeTitle: ""
    property string pendingNoticeBody: ""
    property string lastGoodWritten: ""
    property var recentWrites: []
    property var syncedSnapshot: null
    property var pendingSnapshot: null
    property bool writeInFlight: false
    function scheduleNotice(title, body) {
        pendingNoticeTitle = String(title || "");
        pendingNoticeBody = String(body || "");
        corruptNoticeTimer.restart();
    }
    function notifyCorruptOnce() {
        if (corruptNotified)
            return;
        corruptNotified = true;
        const msg = SettingsSync.unreadableCorruptNotification();
        const title = (typeof Tr !== "undefined") ? Tr.t(msg.title) : msg.title;
        const body = (typeof Tr !== "undefined") ? Tr.t(msg.body) : msg.body;
        scheduleNotice(title, body);
    }
    function attemptQuarantine() {
        if (quarantineInFlight || !probeReadable) {
            if (!probeReadable)
                notifyCorruptOnce();
            return;
        }
        quarantineInFlight = true;
        quarantineProc.command = [
            "sh", "-c",
            'src="$1"; dir=$(dirname -- "$src"); '
            + 'if [ ! -e "$src" ]; then exit 0; fi; '
            + '[ -f "$src" ] && [ ! -L "$src" ] && [ -r "$src" ] && [ -w "$dir" ] || exit 1; '
            + 'stamp=$(date +%Y%m%d-%H%M%S); base="settings.json.corrupt-$stamp"; cand="$dir/$base"; n=1; '
            + 'while [ -e "$cand" ]; do base="settings.json.corrupt-$stamp-$n"; cand="$dir/$base"; n=$((n+1)); done; '
            + 'mv -n -- "$src" "$cand" && [ ! -e "$src" ] && printf "%s\\n" "$base"',
            "sh", file.path
        ];
        quarantineProc.running = true;
    }
    function finishQuarantineRecovery(bakName) {
        const cleanBak = String(bakName || "").trim();
        if (cleanBak === "") {
            // Another process (e.g. System Settings) already moved and restored settings.json.
            corrupt = false;
            corruptNotified = false;
            handleDiskChange(false);
            return;
        }
        lastGood.reload();
        const lgRaw = lastGood.text();
        const lgRes = SettingsSync.parseJsonObject(lgRaw);
        reloading = true;
        if (lgRes.ok) {
            const disk = lgRes.obj;
            extraKeys = SettingsSync.extractExtras(disk, managedKeys);
            hasExplicitSaveHistory = Object.prototype.hasOwnProperty.call(disk, "searchSaveHistory");
            for (let i = 0; i < managedKeys.length; i++) {
                const key = managedKeys[i];
                if (Object.prototype.hasOwnProperty.call(disk, key))
                    adapter[key] = disk[key];
            }
        } else {
            extraKeys = {};
            hasExplicitSaveHistory = false;
            adapter.welcome = false;
        }
        corrupt = false;
        corruptNotified = false;
        syncedSnapshot = SettingsSync.snapshotManaged(adapter, managedKeys);
        lastWritten = "";
        reloading = false;
        dirtyWhileReloading = false;
        const json = buildJson();
        lastWritten = json;
        recentWrites = [json];
        pendingSnapshot = SettingsSync.snapshotManaged(adapter, managedKeys);
        writeInFlight = true;
        file.setText(json);
        const msg = SettingsSync.corruptRecoveryNotification(cleanBak, lgRes.ok);
        const trTitle = (typeof Tr !== "undefined") ? Tr.t(msg.title) : msg.title;
        const trBody = (typeof Tr !== "undefined")
            ? (lgRes.ok
                ? Tr.fmt("Your settings file was damaged and moved aside as %1. Your previous settings were restored and changes will continue to save.", cleanBak)
                : Tr.fmt("Your settings file was damaged and moved aside as %1. Default settings are now in use and changes will continue to save.", cleanBak))
            : msg.body;
        scheduleNotice(trTitle, trBody);
    }
    function syncLastGood(json) {
        if (!json || json === lastGoodWritten || SettingsSync.isCorruptDiskText(json))
            return;
        lastGoodWritten = json;
        lastGood.setText(json);
    }
    Process {
        id: quarantineProc
        running: false
        stdout: StdioCollector {
            id: quarantineOut
        }
        onExited: (exitCode, exitStatus) => {
            settings.quarantineInFlight = false;
            if (exitCode === 0) {
                settings.finishQuarantineRecovery(quarantineOut.text);
            } else {
                settings.corrupt = true;
                settings.notifyCorruptOnce();
            }
        }
    }
    Timer {
        id: corruptNoticeTimer
        interval: 2500
        onTriggered: {
            if (settings.pendingNoticeTitle === "")
                return;
            Quickshell.execDetached([
                "notify-send",
                "-a", "System Settings",
                "-t", "10000",
                settings.pendingNoticeTitle,
                settings.pendingNoticeBody
            ]);
        }
    }
    Timer {
        id: partialRetry
        interval: 150
        onTriggered: settings.handleDiskChange(false)
    }
    function savePreservingExtras() {
        if (reloading) {
            dirtyWhileReloading = true;
            return;
        }
        // Read-before-write 3-way merge & corrupt-file guard: never overwrite an
        // unreadable or corrupt settings.json on disk with defaults, and absorb
        // any concurrent external edit (System Settings, `ambrosia` CLI, or hand
        // edit) before writing.
        if (loaded || corrupt) {
            if (quarantineInFlight)
                return;
            probe.reload();
            const onDisk = probe.text();
            if (!probeReadable) {
                corrupt = true;
                notifyCorruptOnce();
                return;
            }
            if (SettingsSync.isCorruptDiskText(onDisk)) {
                corrupt = true;
                attemptQuarantine();
                return;
            }
            if (corrupt) {
                // Disk was repaired or removed by the user: allow saving again.
                corrupt = false;
                corruptNotified = false;
            }
            const curManaged = SettingsSync.snapshotManaged(adapter, managedKeys);
            const pre = SettingsSync.reconcileExternalDisk(onDisk, curManaged, syncedSnapshot, recentWrites, managedKeys, writeInFlight);
            if (pre.action === "ignore" && pre.reason === "invalid-json") {
                corrupt = true;
                attemptQuarantine();
                return;
            }
            if (pre.action === "merge") {
                partialRetry.stop();
                reloading = true;
                extraKeys = pre.extraKeys;
                hasExplicitSaveHistory = pre.hasExplicitSaveHistory;
                const keys = Object.keys(pre.updates);
                for (let i = 0; i < keys.length; i++)
                    adapter[keys[i]] = pre.updates[keys[i]];
                syncedSnapshot = pre.mergedManaged;
                recentWrites = [onDisk];
                reloading = false;
                dirtyWhileReloading = false;
            }
        }
        const json = buildJson();
        if (json === lastWritten) return;
        lastWritten = json;
        recentWrites = SettingsSync.rememberWrite(recentWrites, json);
        pendingSnapshot = SettingsSync.snapshotManaged(adapter, managedKeys);
        writeInFlight = true;
        file.setText(json);
    }
    function handleDiskChange(allowRetry) {
        if (!loaded && reloading)
            return;
        probe.reload();
        const onDisk = probe.text();
        const curManaged = SettingsSync.snapshotManaged(adapter, managedKeys);
        const res = SettingsSync.reconcileExternalDisk(onDisk, curManaged, syncedSnapshot, recentWrites, managedKeys, writeInFlight);
        if (res.action === "echo") {
            partialRetry.stop();
            writeInFlight = false;
            corrupt = false;
            corruptNotified = false;
            recentWrites = [onDisk];
            if (pendingSnapshot !== null)
                syncedSnapshot = pendingSnapshot;
            return;
        }
        if (res.action === "stale-echo")
            return;
        if (res.action === "ignore") {
            if (allowRetry) {
                partialRetry.restart();
            } else if (!probeReadable) {
                corrupt = true;
                notifyCorruptOnce();
            } else if (res.reason === "invalid-json") {
                corrupt = true;
                attemptQuarantine();
            }
            return;
        }
        partialRetry.stop();
        corrupt = false;
        corruptNotified = false;
        reloading = true;
        extraKeys = res.extraKeys;
        hasExplicitSaveHistory = res.hasExplicitSaveHistory;
        const keys = Object.keys(res.updates);
        for (let i = 0; i < keys.length; i++)
            adapter[keys[i]] = res.updates[keys[i]];
        syncedSnapshot = res.mergedManaged;
        const afterJson = buildJson();
        if (!res.needsWriteBack) {
            lastWritten = afterJson;
            recentWrites = [onDisk];
        } else {
            recentWrites = SettingsSync.rememberWrite(recentWrites, onDisk);
        }
        reloading = false;
        if (res.needsWriteBack || dirtyWhileReloading) {
            dirtyWhileReloading = false;
            lastWritten = "";
            savePreservingExtras();
        }
    }

    // Where they were before: the first start here takes them from there.
    FileView {
        id: before
        path: Quickshell.statePath("settings.json")
        blockAllReads: true
        printErrors: false
    }

    // Read-only probe used by onFileChanged so content-based echo detection
    // inspects disk without clobbering adapter or dropping concurrent edits.
    FileView {
        id: probe
        path: file.path
        preload: false
        blockAllReads: true
        printErrors: false
        onLoaded: settings.probeReadable = true
        onLoadFailed: error => settings.probeReadable = (error === FileViewError.FileNotFound)
    }

    // Last known clean copy of settings.json, restored automatically if
    // settings.json is ever damaged and quarantined aside.
    FileView {
        id: lastGood
        path: file.path + ".last-good"
        preload: false
        blockAllReads: true
        printErrors: false
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ambrosia/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: settings.handleDiskChange(true)
        onSaved: {
            settings.writeInFlight = false;
            if (settings.lastWritten !== "") {
                settings.recentWrites = [settings.lastWritten];
                settings.syncLastGood(settings.lastWritten);
            }
            if (settings.pendingSnapshot !== null)
                settings.syncedSnapshot = settings.pendingSnapshot;
        }
        onSaveFailed: settings.writeInFlight = false
        onLoaded: {
            const raw = text();
            if (SettingsSync.isCorruptDiskText(raw)) {
                settings.corrupt = true;
                settings.reloading = false;
                settings.dirtyWhileReloading = false;
                settings.lastWritten = "";
                settings.probeReadable = true;
                settings.attemptQuarantine();
                Qt.callLater(() => settings.loaded = true);
                return;
            }
            settings.corrupt = false;
            settings.corruptNotified = false;
            settings.absorbExtras(raw);
            settings.syncedSnapshot = SettingsSync.snapshotManaged(adapter, settings.managedKeys);
            settings.lastWritten = settings.buildJson();
            settings.recentWrites = SettingsSync.rememberWrite(settings.recentWrites, raw);
            settings.recentWrites = SettingsSync.rememberWrite(settings.recentWrites, settings.lastWritten);
            settings.syncLastGood(settings.lastWritten);
            settings.migrate();
            settings.reloading = false;
            if (settings.dirtyWhileReloading) {
                settings.dirtyWhileReloading = false;
                settings.lastWritten = "";
            }
            settings.savePreservingExtras();
            Qt.callLater(() => settings.loaded = true);
        }
        onAdapterUpdated: settings.savePreservingExtras()
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound) {
                settings.corrupt = true;
                settings.reloading = false;
                settings.notifyCorruptOnce();
                Qt.callLater(() => settings.loaded = true);
                return;
            }
            const old = before.text();
            if (old) {
                settings.absorbExtras(old);
                settings.syncedSnapshot = SettingsSync.snapshotManaged(adapter, settings.managedKeys);
                settings.lastWritten = old;
                settings.recentWrites = SettingsSync.rememberWrite(settings.recentWrites, old);
                settings.reloading = false;
                setText(old);
            } else {
                // No settings at all: an account's first login. Nothing is
                // read back after this write, so what onLoaded does is
                // done here.
                adapter.welcome = true;
                settings.migrate();
                settings.syncedSnapshot = SettingsSync.snapshotManaged(adapter, settings.managedKeys);
                settings.reloading = false;
                settings.savePreservingExtras();
                Qt.callLater(() => settings.loaded = true);
            }
        }

        JsonAdapter {
            id: adapter
            property list<string> dock: [
                "org.ambrosia.files", "firefox", "org.ambrosia.messages", "org.ambrosia.mail", "org.kde.konsole", "org.ambrosia.photos", "org.ambrosia.music", "org.ambrosia.calendar", "org.ambrosia.reminders", "org.ambrosia.notes", "org.ambrosia.textedit",
                "org.ambrosia.preview", "org.kde.discover", "org.ambrosia.settings",
            ]
            property list<string> dockFolders: []
            property string appearance: "light"
            property bool dark: false
            property string accent: "blue"
            property string accentMode: "multicolor"
            property real glassTint: 0.5
            property string highlightColor: "auto"
            property string folderColor: "auto"
            property string sidebarIconSize: "medium"
            property string iconStyle: "default"
            property string scrollBarVisibility: "auto"
            property bool doNotDisturb: false
            property double dndUntil: 0
            property string focusMode: ""
            property string focusSchedules: ""
            property string focusCustomList: ""
            property string airdrop: "contacts"
            property bool stageManager: false
            property string wallpaper: "nectar"
            // "fill", "fit", "stretch", "center" or "tile".
            property string wallpaperFit: "fill"
            property list<string> wallpaperRecent: []
            property bool wallpaperAsScreenSaver: true
            property int dockSize: 52
            property real dockMagnification: 0
            property string dockPosition: "bottom"
            property bool dockAutohide: false
            property bool dockBounce: true
            property bool dockIndicators: true
            property bool dockMinimizeToApp: false
            property string menuBarAutohide: "fullscreen"
            property bool menuBarBackground: false
            property list<string> menuBarHidden: [
                "bluetooth", "airdrop", "extra:xdg-desktop-portal-kde",
                "extra:Discover Notifier_org.kde.DiscoverNotifier", "extra:org.kde.DiscoverNotifier"
            ]
            property list<string> menuBarAlways: []
            // Apps' status items seen so far, as "id\ttitle", for Settings
            // to list (hidden ones are "extra:<id>" in menuBarHidden).
            property list<string> menuBarExtras: []
            property bool liveActivityNowPlaying: true
            property bool liveActivityScreenshot: true
            property bool clockDate: true
            property bool clockWeekday: true
            property bool clock24: false
            property bool clockAmPm: true
            property bool clockSeconds: false
            property bool clockAnalog: false
            property bool clockFlash: false
            property bool notificationPreviews: true
            property string notificationPreviewsMode: "unlocked"
            property bool notificationsSummarize: false
            property list<string> notificationApps: []
            property list<string> notificationsOff: []
            property list<string> notificationsQuiet: []
            property list<string> notificationsNoBadge: []
            property list<string> notificationsMuteSound: []
            property list<string> notificationsAlerts: []
            property string notificationsWhenMirroring: "off"
            property bool notificationsWhenLocked: true
            property bool notificationsWhenSleeping: false
            property list<string> ncHiddenWidgets: []
            property list<string> ncWidgetOrder: ["calendar", "weather", "reminders", "batteries", "worldclock", "notes", "mail", "photos", "music"]
            property list<string> ncWorldClockCities: ["CUP", "NYC", "LON", "TYO"]
            property string ncWeatherLocation: ""
            property string regionTemperature: "celsius"
            property string regionMeasurement: "metric"
            property string regionFirstDay: ""
            property bool liveText: true
            property list<string> searchOff: []
            property list<string> searchExcludedPaths: []
            property list<string> searchHistory: []
            property bool searchRelatedContent: true
            property list<string> searchQuickKeys: []
            property bool searchClipboard: false
            property string searchClipboardDuration: "8h"
            property double searchClipboardClearedAt: 0
            property bool searchSaveHistory: true
            property string desktopSort: "name"
            property bool desktopStacks: false
            property string desktopStackGroup: "kind"
            property int desktopIconSize: 0
            property int desktopGridSpacing: 0
            property int desktopTextSize: 0
            property string desktopLabelPosition: "bottom"
            property bool desktopShowItemInfo: false
            property bool desktopShowPreview: true
            property bool desktopShowItems: true
            property bool stageManagerShowItems: false
            property string clickWallpaperToShowDesktop: "always"
            property bool reduceTransparency: false
            property bool reduceMotion: false
            property bool increaseContrast: false
            property bool showBorders: false
            property bool differentiateWithoutColor: false
            property bool wallpaperTint: true
            property string wallpaperTintColor: ""
            property bool uiSoundEffects: true
            property bool startupSound: true
            property bool bgSoundsEnabled: false
            property string bgSoundKind: "Rain"
            property real bgSoundVolume: 0.60
            property string bgSoundEq: "Off"
            property string bgSoundTimer: "Off"
            property bool bgSoundOffWhenIdle: false
            property real speechRate: 0.5
            property real speechVolume: 1.0
            property string globeKeyAction: "emoji"
            property bool a11yShortcut: false
            property string a11yShortcutFeature: "invertColors"
            // True from an account's first login until its welcome is done.
            property bool welcome: false
            // How many of migrate()'s steps this file has been through.
            property int migrated: 0
            property bool dockRecents: true
            property string stackSort: "date"
            property string stackDisplay: "stack"
            property int recentItemsLimit: 10
            property string menuBarSize: "default"
            property string stackView: "automatic"
            property list<string> menuBarOrder: ["input", "battery", "wifi", "bluetooth", "airdrop", "mirror", "display", "nowplaying", "sound", "hearing", "focus", "search"]
            property bool batteryPercentage: false
            property string screenshotSaveTo: "desktop"
            property int screenshotTimer: 0
            property bool screenshotThumbnail: true
            property bool screenshotPointer: false
            property string screenshotMode: "screen"
            property bool screenshotRemember: true
        }
    }

    // Automatically turns off timed Focus when dndUntil expires and applies
    // enabled Focus schedules (e.g. Sleep 22:00–07:00), respecting manual off.
    Timer {
        interval: 15000
        repeat: true
        running: (settings.doNotDisturb && settings.dndUntil > 0) || FocusSched.hasEnabledSchedule(settings.focusSchedules)
        onTriggered: {
            if (settings.doNotDisturb && settings.dndUntil > 0 && Date.now() >= settings.dndUntil) {
                settings.doNotDisturb = false;
                settings.dndUntil = 0;
                settings.focusMode = "";
            }
            const want = FocusSched.scheduledFocus(new Date(), settings.focusSchedules);
            if (want !== "") {
                if (!settings.doNotDisturb) {
                    if (settings.focusAutoActive === want) {
                        // User manually turned off this scheduled focus; don't re-enable until window ends.
                        settings.focusDismissedSchedule = want;
                        settings.focusAutoActive = "";
                    } else if (settings.focusDismissedSchedule !== want) {
                        settings.focusMode = want;
                        settings.dndUntil = 0;
                        settings.doNotDisturb = true;
                        settings.focusAutoActive = want;
                    }
                }
            } else {
                settings.focusDismissedSchedule = "";
                if (settings.focusAutoActive !== "" && settings.doNotDisturb && settings.focusMode === settings.focusAutoActive && settings.dndUntil <= 0) {
                    settings.doNotDisturb = false;
                    settings.focusMode = "";
                }
                settings.focusAutoActive = "";
            }
        }
    }

    // Brings settings an older shell wrote up to date, each step once.
    function migrate() {
        if (adapter.migrated < 1) {
            // Files took over from Dolphin as the Dock's file manager.
            if (!adapter.dock.includes("org.ambrosia.files"))
                adapter.dock = adapter.dock.map(id => id === "org.kde.dolphin" ? "org.ambrosia.files" : id);
            adapter.migrated = 1;
        }
        if (adapter.migrated < 2) {
            // Our Settings took over from KDE's; the file gained appearance.
            adapter.dock = adapter.dock.map(id => id === "systemsettings" ? "org.ambrosia.settings" : id);
            adapter.appearance = adapter.dark ? "dark" : "light";
            adapter.migrated = 2;
        }
        if (adapter.migrated < 3) {
            // Preview took over from Gwenview.
            if (!adapter.dock.includes("org.ambrosia.preview"))
                adapter.dock = adapter.dock.map(id => id === "org.kde.gwenview" ? "org.ambrosia.preview" : id);
            adapter.migrated = 3;
        }
        if (adapter.migrated < 4) {
            // TextEdit took over from Kate.
            if (!adapter.dock.includes("org.ambrosia.textedit"))
                adapter.dock = adapter.dock.map(id => id === "org.kde.kate" ? "org.ambrosia.textedit" : id);
            adapter.migrated = 4;
        }
        if (adapter.migrated < 5) {
            // macOS 27.3 defaults to a transparent menu bar without AirDrop or KDE portal clutter.
            adapter.menuBarBackground = false;
            const hidden = settings.toPlain(adapter.menuBarHidden) || [];
            const always = settings.toPlain(adapter.menuBarAlways) || [];
            if (!hidden.includes("airdrop") && !always.includes("airdrop"))
                hidden.push("airdrop");
            if (!hidden.includes("extra:xdg-desktop-portal-kde"))
                hidden.push("extra:xdg-desktop-portal-kde");
            adapter.menuBarHidden = hidden;
            adapter.migrated = 5;
        }
        if (adapter.migrated < 6) {
            // Hide KDE Discover Notifier & ensure portal/airdrop defaults apply via Qt-safe list copy.
            const hidden = settings.toPlain(adapter.menuBarHidden) || [];
            const always = settings.toPlain(adapter.menuBarAlways) || [];
            for (const key of [
                "airdrop",
                "extra:xdg-desktop-portal-kde",
                "extra:Discover Notifier_org.kde.DiscoverNotifier",
                "extra:org.kde.DiscoverNotifier"
            ]) {
                if (!hidden.includes(key) && !always.includes(key))
                    hidden.push(key);
            }
            adapter.menuBarHidden = hidden;
            adapter.migrated = 6;
        }
        if (adapter.migrated < 7) {
            // Carry an old searchImprove: false preference over once into searchSaveHistory.
            if (extraKeys && extraKeys.searchImprove === false && !hasExplicitSaveHistory)
                adapter.searchSaveHistory = false;
            adapter.migrated = 7;
        }
    }
}
