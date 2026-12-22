pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// The shell's settings, kept in ~/.config/ambrosia/settings.json, which the
// Settings app reads and writes too: a change from either reaches the other.
// Changing one from QML writes the file, dropping any key not declared here.
Singleton {
    id: settings

    // Desktop file ids pinned to the Dock, in order. Pins for apps that
    // aren't installed are skipped.
    property alias dock: adapter.dock
    // "auto", "light" or "dark"; dark is what it comes to (Appearance.qml).
    property alias appearance: adapter.appearance
    property alias dark: adapter.dark
    property alias accent: adapter.accent
    property alias accentMode: adapter.accentMode
    property alias glassTint: adapter.glassTint
    property alias highlightColor: adapter.highlightColor
    property alias iconStyle: adapter.iconStyle
    property alias doNotDisturb: adapter.doNotDisturb
    property alias dndUntil: adapter.dndUntil
    property alias airdrop: adapter.airdrop
    property alias stageManager: adapter.stageManager
    // The desktop picture: "nectar" (ours, day or night with the appearance),
    // a picture's path, or a color as "#rrggbb"; how a picture fits the
    // screen; the pictures added so far, for Settings to offer again.
    property alias wallpaper: adapter.wallpaper
    property alias wallpaperFit: adapter.wallpaperFit
    property alias wallpaperRecent: adapter.wallpaperRecent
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
    property alias clockDate: adapter.clockDate
    property alias clockWeekday: adapter.clockWeekday
    property alias clock24: adapter.clock24
    property alias clockAmPm: adapter.clockAmPm
    property alias clockSeconds: adapter.clockSeconds
    // Notifications: banners show what they say, or only that there's one;
    // the apps heard from so far, each "name<tab>icon"; those turned off.
    property alias notificationPreviews: adapter.notificationPreviews
    property alias notificationApps: adapter.notificationApps
    property alias notificationsOff: adapter.notificationsOff
    // Search: the kinds of result turned off, of "apps", "settings",
    // "calculator", "files" and "folders", and kinds of file as
    // "files:images" (Search.qml's kinds).
    property alias searchOff: adapter.searchOff
    // How the desktop's icons are ordered: "name", "kind" or "date", and whether
    // files are grouped into macOS Desktop Stacks by kind.
    property alias desktopSort: adapter.desktopSort
    property alias desktopStacks: adapter.desktopStacks
    // How the Dock Downloads stack is sorted ("date", "name", "kind"),
    // displayed on the Dock ("stack", "folder"), and opened ("automatic", "fan", "grid").
    property alias stackSort: adapter.stackSort
    property alias stackDisplay: adapter.stackDisplay
    property alias stackView: adapter.stackView
    // Order of reorderable status items in the Menu Bar (⌘-dragged).
    property alias menuBarOrder: adapter.menuBarOrder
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

    // Where they were before: the first start here takes them from there.
    FileView {
        id: before
        path: Quickshell.statePath("settings.json")
        blockAllReads: true
        printErrors: false
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/ambrosia/settings.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            settings.migrate();
            Qt.callLater(() => settings.loaded = true);
        }
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound)
                return;
            const old = before.text();
            if (old) {
                setText(old);
            } else {
                // No settings at all: an account's first login. Nothing is
                // read back after this write, so what onLoaded does is
                // done here.
                adapter.welcome = true;
                writeAdapter();
                settings.migrate();
                Qt.callLater(() => settings.loaded = true);
            }
        }

        JsonAdapter {
            id: adapter
            property list<string> dock: [
                "org.ambrosia.files", "firefox", "org.ambrosia.messages", "org.ambrosia.mail", "org.kde.konsole", "org.ambrosia.photos", "org.ambrosia.music", "org.ambrosia.calendar", "org.ambrosia.reminders", "org.ambrosia.notes", "org.ambrosia.textedit",
                "org.ambrosia.preview", "org.kde.discover", "org.ambrosia.settings",
            ]
            property string appearance: "light"
            property bool dark: false
            property string accent: "blue"
            property string accentMode: "multicolor"
            property real glassTint: 0.5
            property string highlightColor: "auto"
            property string iconStyle: "default"
            property bool doNotDisturb: false
            property double dndUntil: 0
            property string airdrop: "contacts"
            property bool stageManager: false
            property string wallpaper: "nectar"
            // "fill", "fit", "stretch", "center" or "tile".
            property string wallpaperFit: "fill"
            property list<string> wallpaperRecent: []
            property int dockSize: 52
            property real dockMagnification: 0
            property string dockPosition: "bottom"
            property bool dockAutohide: false
            property bool dockBounce: true
            property bool dockIndicators: true
            property string menuBarAutohide: "fullscreen"
            property bool menuBarBackground: false
            property list<string> menuBarHidden: ["bluetooth"]
            property list<string> menuBarAlways: []
            // Apps' status items seen so far, as "id\ttitle", for Settings
            // to list (hidden ones are "extra:<id>" in menuBarHidden).
            property list<string> menuBarExtras: []
            property bool clockDate: true
            property bool clockWeekday: true
            property bool clock24: false
            property bool clockAmPm: true
            property bool clockSeconds: false
            property bool notificationPreviews: true
            property list<string> notificationApps: []
            property list<string> notificationsOff: []
            property list<string> searchOff: []
            property string desktopSort: "name"
            property bool desktopStacks: false
            // True from an account's first login until its welcome is done.
            property bool welcome: false
            // How many of migrate()'s steps this file has been through.
            property int migrated: 0
            property bool dockRecents: true
            property string stackSort: "date"
            property string stackDisplay: "stack"
            property string stackView: "automatic"
            property list<string> menuBarOrder: ["input", "battery", "wifi", "bluetooth", "nowplaying", "sound", "focus", "search"]
            property string screenshotSaveTo: "desktop"
            property int screenshotTimer: 0
            property bool screenshotThumbnail: true
            property bool screenshotPointer: false
            property string screenshotMode: "screen"
            property bool screenshotRemember: true
        }
    }

    // Automatically turns off timed Do Not Disturb when dndUntil expires.
    Timer {
        interval: 15000
        repeat: true
        running: settings.doNotDisturb && settings.dndUntil > 0
        onTriggered: {
            if (Date.now() >= settings.dndUntil) {
                settings.doNotDisturb = false;
                settings.dndUntil = 0;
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
    }
}
