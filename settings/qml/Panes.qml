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
            { id: "wifi", name: qsTr("Wi‑Fi"), glyph: "wifi", tint: "blue", page: "wifi", device: "wifi",
              keywords: ["wireless", "network", "internet", "hotspot", "join", "와이파이", "네트워크"] },
            { id: "bluetooth", name: qsTr("Bluetooth"), glyph: "bluetooth", tint: "blue", page: "bluetooth", device: "bluetooth",
              keywords: ["devices", "pair", "headphones", "wireless", "블루투스"] },
            { id: "network", name: qsTr("Network"), glyph: "network", tint: "blue", page: "network",
              keywords: ["ethernet", "vpn", "dns", "proxy", "ip", "internet", "firewall", "네트워크"] },
            { id: "battery", name: Power.hasBattery ? qsTr("Battery") : qsTr("Energy"), glyph: Power.hasBattery ? "battery" : "energy",
              tint: "green", page: "battery",
              keywords: ["power", "low power mode", "sleep", "energy", "battery", "배터리", "에너지"] },
        ],
        [
            { id: "general", name: qsTr("General"), glyph: "general", tint: "gray", page: "general",
              description: qsTr("Manage your overall setup and preferences for this computer, such as software updates, device language, AirDrop, and more."),
              keywords: ["about", "software update", "date", "time", "language", "region", "login items", "일반", "정보"] },
            { id: "accessibility", name: qsTr("Accessibility"), glyph: "accessibility", tint: "blue", page: "accessibility",
              keywords: ["zoom", "color filters", "pointer size", "reduce motion", "reduce transparency", "increase contrast", "invert colors", "mono audio", "background sounds", "hearing", "sticky keys", "slow keys", "mouse keys", "flash", "손쉬운 사용"] },
            { id: "appearance", name: qsTr("Appearance"), glyph: "appearance", tint: "black", page: "appearance",
              keywords: ["dark", "light", "accent", "theme", "color", "scroll bars", "liquid glass", "화면 모드", "다크", "라이트"] },
            { id: "dock", name: qsTr("Desktop & Dock"), glyph: "dock", tint: "black", page: "dock",
              keywords: ["dock", "stage manager", "stacks", "hot corners", "windows", "minimize", "magnification", "browser", "tile", "데스크탑"] },
            { id: "displays", name: qsTr("Displays"), glyph: "displays", tint: "blue", page: "displays",
              keywords: ["resolution", "monitor", "scale", "refresh rate", "arrangement", "night shift", "hdr", "true tone", "디스플레이"] },
            { id: "menubar", name: qsTr("Menu Bar"), glyph: "menubar", tint: "gray", page: "menubar",
              keywords: ["control center", "menu bar", "clock", "analog", "hearing", "airdrop", "screen mirroring", "battery percentage", "메뉴 막대"] },
            { id: "spotlight", name: qsTr("Spotlight"), glyph: "spotlight", tint: "blue", page: "spotlight",
              keywords: ["search", "results", "clipboard", "files", "folders", "calculator", "quick keys", "검색"] },
            { id: "wallpaper", name: qsTr("Wallpaper"), glyph: "wallpaper", tint: "cyan", page: "wallpaper",
              keywords: ["background", "desktop picture", "배경화면"] },
        ],
        [
            { id: "notifications", name: qsTr("Notifications"), glyph: "notifications", tint: "red", page: "notifications",
              keywords: ["alerts", "banners", "badges", "summarize", "locked", "mirroring", "알림"] },
            { id: "sound", name: qsTr("Sound"), glyph: "sound", tint: "pink", page: "sound",
              keywords: ["volume", "output", "input", "microphone", "speakers", "alert", "사운드", "소리"] },
            { id: "focus", name: qsTr("Focus"), glyph: "focus", tint: "indigo", page: "focus",
              keywords: ["do not disturb", "sleep", "reduce interruptions", "schedule", "dnd", "집중 모드", "방해금지"] },
        ],
        [
            { id: "lockscreen", name: qsTr("Lock Screen"), glyph: "lockscreen", tint: "black", page: "lockscreen",
              keywords: ["lock", "screen saver", "password", "sleep", "잠금 화면"] },
            { id: "privacy", name: qsTr("Privacy & Security"), glyph: "privacy", tint: "blue", page: "privacy",
              keywords: ["camera", "microphone", "screen recording", "permissions", "개인정보 보호", "보안"] },
            { id: "password", name: qsTr("Login Password"), glyph: "password", tint: "gray", page: "password",
              keywords: ["password", "change password", "로그인 암호", "암호"] },
            { id: "users", name: qsTr("Users & Groups"), glyph: "users", tint: "blue", page: "users",
              keywords: ["accounts", "user", "administrator", "picture", "사용자"] },
        ],
        [
            { id: "keyboard", name: qsTr("Keyboard"), glyph: "keyboard", tint: "gray", page: "keyboard",
              keywords: ["key repeat", "input sources", "layout", "shortcuts", "keyboard shortcuts", "modifier keys", "caps lock", "text replacements", "dictation", "키보드", "입력 소스"] },
            { id: "mouse", name: qsTr("Mouse"), glyph: "mouse", tint: "gray", page: "mouse", device: "mouse",
              keywords: ["pointer", "tracking speed", "scrolling", "click", "마우스"] },
            { id: "trackpad", name: qsTr("Trackpad"), glyph: "trackpad", tint: "gray", page: "trackpad", device: "trackpad",
              keywords: ["tap to click", "tracking speed", "scrolling", "gestures", "트랙패드"] },
            { id: "printers", name: qsTr("Printers & Scanners"), glyph: "printer", tint: "gray", page: "printers",
              keywords: ["print", "printer", "paper size", "default printer", "프린터", "스캐너"] },
        ],
    ]

    // General's pages, in the order System Settings lists them.
    readonly property var general: [
        [
            { id: "about", name: qsTr("About"), glyph: About.laptop ? "laptop" : "desktop", tint: "gray", page: "about" },
            { id: "softwareupdate", name: qsTr("Software Update"), glyph: "update", tint: "gray", page: "softwareupdate",
              keywords: ["update", "upgrade", "packages", "소프트웨어 업데이트"] },
            { id: "storage", name: qsTr("Storage"), glyph: "storage", tint: "gray", page: "storage", keywords: ["disk", "space", "저장 공간"] },
        ],
        [
            { id: "airdrop", name: qsTr("AirDrop & Continuity"), glyph: "airdrop", tint: "white", page: "sharing",
              keywords: ["airdrop", "handoff", "continuity", "sharing", "연속성"] },
        ],
        [
            { id: "autofill", name: qsTr("AutoFill & Passwords"), glyph: "key", tint: "gray", page: "password",
              keywords: ["autofill", "passwords", "passkeys", "자동 완성", "암호"] },
            { id: "datetime", name: qsTr("Date & Time"), glyph: "datetime", tint: "blue", page: "datetime",
              keywords: ["clock", "time zone", "24-hour", "날짜", "시간"] },
            { id: "language", name: qsTr("Language & Region"), glyph: "language", tint: "blue", page: "language",
              keywords: ["language", "region", "formats", "calendar", "언어", "지역"] },
            { id: "loginitems", name: qsTr("Login Items & Extensions"), glyph: "loginitems", tint: "gray", page: "loginitems",
              keywords: ["startup", "autostart", "login", "extensions", "로그인 항목"] },
            { id: "sharing", name: qsTr("Sharing"), glyph: "users", tint: "gray", page: "sharing", keywords: ["computer name", "remote login", "airdrop", "handoff", "file sharing", "screen sharing", "공유"] },
            { id: "startupdisk", name: qsTr("Startup Disk"), glyph: "storage", tint: "gray", page: "storage",
              keywords: ["startup", "boot", "disk", "시동 디스크"] },
            { id: "backups", name: qsTr("Backups"), glyph: "update", tint: "teal", page: "storage",
              keywords: ["backup", "snapshots", "restore", "백업"] },
        ],
        [
            { id: "devicemanagement", name: qsTr("Device Management"), glyph: "shieldCheck", tint: "gray", page: "privacy",
              keywords: ["profiles", "device management", "security", "기기 관리"] },
        ],
        [
            { id: "transferreset", name: qsTr("Transfer or Reset"), glyph: "update", tint: "gray", page: "softwareupdate",
              keywords: ["transfer", "reset", "erase", "전송", "재설정"] },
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
        { id: "appleaccount", name: qsTr("Apple Account"), glyph: "users", tint: "blue", page: "appleaccount",
          keywords: ["icloud", "apple id", "apple account", "mail", "calendar", "contacts", "drive", "photos", "notes", "reminders"] },
        { id: "controls", name: qsTr("Controls"), glyph: "general", tint: "gray", page: "controls" },
        { id: "network-service", name: qsTr("Network"), glyph: "network", tint: "blue", page: "service", parent: "network" },
        { id: "network-vpn", name: qsTr("VPN"), glyph: "network", tint: "blue", page: "vpn", parent: "network" },
        { id: "privacy-apps", name: qsTr("Privacy & Security"), glyph: "privacy", tint: "blue", page: "privacyapps", parent: "privacy" },
        { id: "accessibility-options", name: qsTr("Accessibility"), glyph: "accessibility", tint: "blue", page: "accessibilityoptions", parent: "accessibility" },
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
