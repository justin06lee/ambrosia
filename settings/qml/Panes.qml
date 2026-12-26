pragma Singleton
import QtQuick
import Settings

// The panes, in macOS 26's order, keeping what maps to this system
// (docs/settings/PLAN.md): the sidebar's groups and the pages inside them.
// A pane is shown once it is ours (`page`) or, until then, once KDE's
// module for it (`module`) is installed, which opens in its own window;
// one with neither isn't listed, so no row is dead.
QtObject {
    id: panes

    // Each: id, name, glyph (glyphs.js), tint (Look.tints), keywords for
    // the search, and page or module.
    readonly property var groups: [
        [
            { id: "wifi", name: "Wi‑Fi", glyph: "wifi", tint: "blue", page: "wifi", device: "wifi",
              keywords: ["wireless", "network", "internet", "hotspot", "join"] },
            { id: "bluetooth", name: "Bluetooth", glyph: "bluetooth", tint: "blue", page: "bluetooth", device: "bluetooth",
              keywords: ["devices", "pair", "headphones", "wireless"] },
            { id: "network", name: "Network", glyph: "network", tint: "blue", page: "network",
              keywords: ["ethernet", "vpn", "dns", "proxy", "ip", "internet", "firewall"] },
            { id: "battery", name: Power.hasBattery ? "Battery" : "Energy", glyph: Power.hasBattery ? "battery" : "energy",
              tint: "green", page: "battery",
              keywords: ["power", "low power mode", "sleep", "energy", "battery"] },
        ],
        [
            { id: "general", name: "General", glyph: "general", tint: "gray", page: "general",
              description: "Manage your overall setup and preferences for this computer, such as software updates, device language, AirDrop, and more.",
              keywords: ["about", "software update", "date", "time", "language", "region", "login items"] },
            { id: "accessibility", name: "Accessibility", glyph: "accessibility", tint: "blue", page: "accessibility",
              keywords: ["zoom", "color filters", "pointer size", "reduce motion", "reduce transparency", "increase contrast", "invert colors", "mono audio", "background sounds", "hearing", "sticky keys", "slow keys", "mouse keys", "flash"] },
            { id: "appearance", name: "Appearance", glyph: "appearance", tint: "black", page: "appearance",
              keywords: ["dark", "light", "accent", "theme", "color", "scroll bars", "liquid glass"] },
            { id: "dock", name: "Desktop & Dock", glyph: "dock", tint: "black", page: "dock",
              keywords: ["dock", "stage manager", "stacks", "hot corners", "windows", "minimize", "magnification", "browser", "tile"] },
            { id: "displays", name: "Displays", glyph: "displays", tint: "blue", page: "displays",
              keywords: ["resolution", "monitor", "scale", "refresh rate", "arrangement", "night shift", "hdr", "true tone"] },
            { id: "menubar", name: "Menu Bar", glyph: "menubar", tint: "gray", page: "menubar",
              keywords: ["control center", "menu bar", "clock", "analog", "hearing", "airdrop", "screen mirroring", "battery percentage"] },
            { id: "spotlight", name: "Spotlight", glyph: "spotlight", tint: "blue", page: "spotlight",
              keywords: ["search", "results", "clipboard", "files", "folders", "calculator", "quick keys"] },
            { id: "wallpaper", name: "Wallpaper", glyph: "wallpaper", tint: "cyan", page: "wallpaper",
              keywords: ["background", "desktop picture"] },
        ],
        [
            { id: "notifications", name: "Notifications", glyph: "notifications", tint: "red", page: "notifications",
              keywords: ["alerts", "banners", "badges", "summarize", "locked", "mirroring"] },
            { id: "sound", name: "Sound", glyph: "sound", tint: "pink", page: "sound",
              keywords: ["volume", "output", "input", "microphone", "speakers", "alert"] },
            { id: "focus", name: "Focus", glyph: "focus", tint: "indigo", page: "focus",
              keywords: ["do not disturb", "sleep", "reduce interruptions", "schedule", "dnd"] },
        ],
        [
            { id: "lockscreen", name: "Lock Screen", glyph: "lockscreen", tint: "black", page: "lockscreen",
              keywords: ["lock", "screen saver", "password", "sleep"] },
            { id: "privacy", name: "Privacy & Security", glyph: "privacy", tint: "blue", page: "privacy",
              keywords: ["camera", "microphone", "screen recording", "permissions"] },
            { id: "password", name: "Login Password", glyph: "password", tint: "gray", page: "password",
              keywords: ["password", "change password"] },
            { id: "users", name: "Users & Groups", glyph: "users", tint: "blue", page: "users",
              keywords: ["accounts", "user", "administrator", "picture"] },
        ],
        [
            { id: "keyboard", name: "Keyboard", glyph: "keyboard", tint: "gray", page: "keyboard",
              keywords: ["key repeat", "input sources", "layout", "shortcuts", "keyboard shortcuts", "modifier keys", "caps lock", "text replacements", "dictation"] },
            { id: "mouse", name: "Mouse", glyph: "mouse", tint: "gray", page: "mouse", device: "mouse",
              keywords: ["pointer", "tracking speed", "scrolling", "click"] },
            { id: "trackpad", name: "Trackpad", glyph: "trackpad", tint: "gray", page: "trackpad", device: "trackpad",
              keywords: ["tap to click", "tracking speed", "scrolling", "gestures"] },
            { id: "printers", name: "Printers & Scanners", glyph: "printer", tint: "gray", page: "printers",
              keywords: ["print", "printer", "paper size", "default printer"] },
        ],
    ]

    // General's pages, in the order System Settings lists them.
    readonly property var general: [
        [
            { id: "about", name: "About", glyph: About.laptop ? "laptop" : "desktop", tint: "gray", page: "about" },
            { id: "softwareupdate", name: "Software Update", glyph: "update", tint: "gray", page: "softwareupdate",
              keywords: ["update", "upgrade", "packages"] },
            { id: "storage", name: "Storage", glyph: "storage", tint: "gray", page: "storage", keywords: ["disk", "space"] },
        ],
        [
            { id: "airdrop", name: "AirDrop & Continuity", glyph: "airdrop", tint: "white", page: "sharing",
              keywords: ["airdrop", "handoff", "continuity", "sharing"] },
        ],
        [
            { id: "autofill", name: "AutoFill & Passwords", glyph: "key", tint: "gray", page: "password",
              keywords: ["autofill", "passwords", "passkeys"] },
            { id: "datetime", name: "Date & Time", glyph: "datetime", tint: "blue", page: "datetime",
              keywords: ["clock", "time zone", "24-hour"] },
            { id: "language", name: "Language & Region", glyph: "language", tint: "blue", page: "language",
              keywords: ["language", "region", "formats", "calendar"] },
            { id: "loginitems", name: "Login Items & Extensions", glyph: "loginitems", tint: "gray", page: "loginitems",
              keywords: ["startup", "autostart", "login", "extensions"] },
            { id: "sharing", name: "Sharing", glyph: "users", tint: "gray", page: "sharing", keywords: ["computer name", "remote login", "airdrop", "handoff", "file sharing", "screen sharing"] },
            { id: "startupdisk", name: "Startup Disk", glyph: "storage", tint: "gray", page: "storage",
              keywords: ["startup", "boot", "disk"] },
            { id: "backups", name: "Backups", glyph: "update", tint: "teal", page: "storage",
              keywords: ["backup", "snapshots", "restore"] },
        ],
        [
            { id: "devicemanagement", name: "Device Management", glyph: "shieldCheck", tint: "gray", page: "privacy",
              keywords: ["profiles", "device management", "security"] },
        ],
        [
            { id: "transferreset", name: "Transfer or Reset", glyph: "update", tint: "gray", page: "softwareupdate",
              keywords: ["transfer", "reset", "erase"] },
        ],
    ]
    // The pages a pane holds, by its id, and the pane each page is in.
    readonly property var children: ({ general: general })
    readonly property var parentOf: {
        const map = {};
        for (const id of Object.keys(children))
            for (const group of children[id])
                for (const pane of group)
                    map[pane.id] = id;
        for (const pane of hidden)
            if (pane.parent)
                map[pane.id] = pane.parent;
        return map;
    }
    // A pane the app doesn't list: the controls, side by side with System
    // Settings' (--pane controls).
    readonly property var hidden: [
        { id: "appleaccount", name: "Apple Account", glyph: "users", tint: "blue", page: "appleaccount",
          keywords: ["icloud", "apple id", "apple account", "mail", "calendar", "contacts", "drive", "photos", "notes", "reminders"] },
        { id: "controls", name: "Controls", glyph: "general", tint: "gray", page: "controls" },
        { id: "network-service", name: "Network", glyph: "network", tint: "blue", page: "service", parent: "network" },
        { id: "network-vpn", name: "VPN", glyph: "network", tint: "blue", page: "vpn", parent: "network" },
        { id: "privacy-apps", name: "Privacy & Security", glyph: "privacy", tint: "blue", page: "privacyapps", parent: "privacy" },
        { id: "accessibility-options", name: "Accessibility", glyph: "accessibility", tint: "blue", page: "accessibilityoptions", parent: "accessibility" },
    ]

    function available(pane) {
        if (pane.device === "mouse" && !App.hasMouse)
            return false;
        if (pane.device === "trackpad" && !App.hasTrackpad)
            return false;
        if (pane.device === "wifi" && !WiFi.available)
            return false;
        if (pane.device === "bluetooth" && !Bluetooth.available)
            return false;
        return pane.page !== undefined || (pane.module !== undefined && App.hasModule(pane.module));
    }
    function find(id) {
        for (const list of [groups, general, [hidden]])
            for (const group of list)
                for (const pane of group)
                    if (pane.id === id)
                        return pane;
        return null;
    }
    // Whether a pane, or a page inside it, answers every word of the search.
    function matches(pane, text) {
        const words = String(text ?? "").trim().toLowerCase().split(/\s+/).filter(Boolean);
        if (words.length === 0)
            return true;
        const ownHay = [pane.name].concat(pane.keywords ?? []).join(" ").toLowerCase();
        if (words.every(w => ownHay.includes(w)))
            return true;
        return (children[pane.id] ?? []).some(group => group.some(page => {
            if (!available(page))
                return false;
            const subHay = ownHay + " " + [page.name].concat(page.keywords ?? []).join(" ").toLowerCase();
            return words.every(w => subHay.includes(w)) || matches(page, text);
        }));
    }
    // The sidebar's groups, each the panes shown that answer the search.
    function listed(text) {
        return groups.map(group => group.filter(pane => available(pane) && matches(pane, text))).filter(group => group.length > 0);
    }
    // Every available top-level pane, sorted alphabetically (macOS System Settings View menu).
    readonly property var alphabetical: {
        const flat = [];
        for (const group of groups)
            for (const pane of group)
                if (available(pane))
                    flat.push(pane);
        flat.sort((a, b) => a.name.localeCompare(b.name, undefined, { sensitivity: "base" }));
        return flat;
    }
}
