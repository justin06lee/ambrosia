// Pure UPower battery & Bluetooth peripheral parser for Notification Center's
// macOS-style Batteries widget (runs in QML & Bun).

function kindOf(nativePath, deviceType, model) {
    const s = (String(deviceType) + " " + String(model) + " " + String(nativePath)).toLowerCase();
    if (s.includes("mouse") || s.includes("trackpad") || s.includes("touchpad")) return "mouse";
    if (s.includes("keyboard")) return "keyboard";
    if (s.includes("headphone") || s.includes("headset") || s.includes("airpod") || s.includes("earbud") || s.includes("audio")) return "headphones";
    if (s.includes("speaker") || s.includes("boombox") || s.includes("homepod") || s.includes("sonos")) return "speaker";
    if (s.includes("gaming") || s.includes("gamepad") || s.includes("controller") || s.includes("dualsense") || s.includes("xbox")) return "gamepad";
    if (s.includes("tablet") || s.includes("ipad") || s.includes("wacom") || s.includes("stylus") || s.includes("pencil")) return "tablet";
    if (s.includes("watch") || s.includes("wearable")) return "watch";
    if (s.includes("phone")) return "phone";
    if (s.includes("battery") || s.includes("bat")) return "laptop";
    return "battery";
}

const DEFAULT_LABELS = Object.assign(Object.create(null), {
    laptop: "This Computer",
    mouse: "Mouse",
    keyboard: "Keyboard",
    headphones: "Headphones",
    speaker: "Speaker",
    gamepad: "Controller",
    tablet: "Tablet",
    watch: "Watch",
    phone: "Phone",
});

function defaultLabel(kind) {
    return DEFAULT_LABELS[kind] || "Battery";
}

function trText(tr, key) {
    return (tr && typeof tr.t === "function") ? tr.t(key) : key;
}

function trFmt(tr, key, ...args) {
    if (tr && typeof tr.fmt === "function")
        return tr.fmt(key, ...args);
    let out = key;
    for (let i = 0; i < args.length; i++)
        out = out.replace("%" + (i + 1), String(args[i]));
    return out;
}

export function formatRemaining(totalMin, tr = null) {
    const minsTotal = Math.max(0, Math.round(Number(totalMin) || 0));
    if (minsTotal <= 0) return "";
    const hrs = Math.floor(minsTotal / 60);
    const mins = minsTotal % 60;
    if (hrs > 0 && mins > 0) return trFmt(tr, "%1h %2m", hrs, mins);
    if (hrs > 0) return trFmt(tr, "%1h", hrs);
    return trFmt(tr, "%1m", mins);
}

function formatUpowerTime(raw, tr = null) {
    if (!raw) return "";
    const m = String(raw).trim().match(/^(\d+(?:[.,]\d+)?)\s*(hours?|hrs?|minutes?|mins?|seconds?|secs?)/i);
    if (!m) return "";
    const v = parseFloat(m[1].replace(",", "."));
    if (!Number.isFinite(v) || v <= 0) return "";
    const u = m[2].toLowerCase();
    const totalMin = u.startsWith("h") ? Math.round(v * 60)
        : u.startsWith("m") ? Math.round(v)
        : Math.max(1, Math.round(v / 60));
    return formatRemaining(totalMin, tr);
}

export function parseUpowerDump(rawText, tr = null) {
    const trFn = (s) => trText(tr, s);
    const blocks = String(rawText ?? "").split(/\n(?=Device:\s+)/);
    const out = [];
    for (const block of blocks) {
        if (!block.trim().startsWith("Device:")) continue;
        const header = block.split("\n")[0];
        if (header.includes("DisplayDevice") || header.includes("line_power")) continue;
        const get = (key) => {
            const m = block.match(new RegExp("^\\s*" + key + ":\\s*(.+)$", "mi"));
            return m ? m[1].trim() : "";
        };
        const pctStr = get("percentage");
        if (!pctStr) continue;
        const pct = Math.max(0, Math.min(100, Math.round(parseFloat(pctStr.replace(",", ".")))));
        if (!Number.isFinite(pct)) continue;
        const nativePath = get("native-path");
        const model = get("model");
        const state = get("state").toLowerCase();
        const typeMatch = block.match(/^\s*(battery|mouse|keyboard|headphones|headset|speakers?|gaming-input|phone|tablet|touchpad|watch|wearable)\s*$/mi);
        const devType = typeMatch ? typeMatch[1] : "";
        if (!devType && !header.includes("battery_") && !nativePath.toLowerCase().includes("bat") && !block.includes("rechargeable:         yes") && !/rechargeable:\s*yes/i.test(block))
            continue;
        const kind = kindOf(nativePath, devType, model);
        const name = model || trFn(defaultLabel(kind));
        const charging = state === "charging" || state === "pending-charge";
        const timeLeft = formatUpowerTime(charging ? get("time to full") : get("time to empty"), tr);
        const entry = {
            name,
            kind,
            percent: pct,
            charging,
            low: !charging && pct <= 20,
        };
        if (timeLeft)
            entry.timeLeft = timeLeft;
        out.push(entry);
    }
    // Put the computer's own battery first, then peripherals.
    out.sort((a, b) => (a.kind === "laptop" ? 0 : 1) - (b.kind === "laptop" ? 0 : 1));
    return out.slice(0, 4);
}

const FRIENDLY_PROCESS_MAP = Object.assign(Object.create(null), {
    firefox: "Firefox",
    "firefox-bin": "Firefox",
    "Isolated Web Co": "Firefox",
    "Web Content": "Firefox",
    "WebExtensions": "Firefox",
    "Privileged Cont": "Firefox",
    "zen-bin": "Zen Browser",
    zen: "Zen Browser",
    chromium: "Chromium",
    chrome: "Chrome",
    brave: "Brave",
    "vivaldi-bin": "Vivaldi",
    msedge: "Microsoft Edge",
    thunderbird: "Thunderbird",
    "thunderbird-bin": "Thunderbird",
    code: "VS Code",
    "code-oss": "VS Code",
    "zed-editor": "Zed",
    zed: "Zed",
    cursor: "Cursor",
    ghostty: "Ghostty",
    alacritty: "Alacritty",
    kitty: "Kitty",
    wezterm: "WezTerm",
    "wezterm-gui": "WezTerm",
    konsole: "Terminal",
    nvim: "Neovim",
    discord: "Discord",
    "Discord": "Discord",
    slack: "Slack",
    "telegram-deskto": "Telegram",
    "signal-desktop": "Signal",
    "element-desktop": "Element",
    zoom: "Zoom",
    spotify: "Spotify",
    obs: "OBS Studio",
    vlc: "VLC",
    mpv: "mpv",
    steam: "Steam",
    "steamwebhelper": "Steam",
    lutris: "Lutris",
    heroic: "Heroic",
    files: "Files",
    settings: "System Settings",
    photos: "Photos",
    music: "Music",
    mail: "Mail",
    messages: "Messages",
    notes: "Notes",
    calendar: "Calendar",
    reminders: "Reminders",
    preview: "Preview",
    textedit: "TextEdit",
    calculator: "Calculator",
    "disk-utility": "Disk Utility",
    fontbook: "Font Book",
    "activity-monitor": "Activity Monitor",
    blender: "Blender",
    ffmpeg: "FFmpeg",
    gimp: "GIMP",
    "gimp-2.10": "GIMP",
    "gimp-3.0": "GIMP",
    inkscape: "Inkscape",
    krita: "Krita",
    kdenlive: "Kdenlive",
    "ghb": "HandBrake",
    "soffice.bin": "LibreOffice",
    "qemu-system-x86": "QEMU",
    "virt-manager": "Virtual Machines",
    dockerd: "Docker",
    "llama-server": "Llama Server",
    ollama: "Ollama",
    rustc: "Rust Compiler",
    cargo: "Cargo",
    clang: "Clang",
    gcc: "GCC",
    bun: "Bun",
    node: "Node.js",
    python3: "Python",
    java: "Java",
});

// Parse `ps -eo comm=,pcpu= --sort=-pcpu` into macOS Battery popover's
// "Using Significant Energy" list (aggregates helper processes by friendly name).
export function parseSignificantEnergy(psOutput, thresholdPct = 12, limit = 3, tr = null) {
    if (!psOutput || typeof psOutput !== "string")
        return [];
    const minPct = Number.isFinite(thresholdPct) ? thresholdPct : 12;
    const maxItems = Number.isFinite(limit) ? Math.max(0, Math.floor(limit)) : 3;
    const friendly = (comm) => {
        const clean = String(comm || "").trim().replace(/^ambrosia-/, "");
        if (!clean) return "";
        if (FRIENDLY_PROCESS_MAP[clean]) return trText(tr, FRIENDLY_PROCESS_MAP[clean]);
        return clean.charAt(0).toUpperCase() + clean.slice(1);
    };
    const ignore = new Set([
        "ps", "sh", "kwin_wayland", "quickshell", "systemd", "dbus-daemon",
        "pipewire", "wireplumber", "kworker", "ksoftirqd", "xwayland",
        "xdg-desktop-por", "gvfsd", "upowerd", "bluetoothd", "networkmanager",
        "wpa_supplicant", "polkitd", "udevd",
    ]);
    const totals = new Map();
    for (const line of psOutput.split(/\r?\n/)) {
        const trimmed = line.trim();
        if (!trimmed) continue;
        const m = trimmed.match(/^(.+?)\s+(\d+(?:[.,]\d+)?)$/);
        if (!m) continue;
        const rawName = m[1].trim();
        const cpu = parseFloat(m[2].replace(",", "."));
        if (!Number.isFinite(cpu) || cpu <= 0) continue;
        const low = rawName.toLowerCase();
        if (ignore.has(low) || low.startsWith("kworker/") || low.startsWith("ksoftirqd/"))
            continue;
        const label = friendly(rawName);
        if (!label) continue;
        totals.set(label, (totals.get(label) || 0) + cpu);
    }
    const ranked = [];
    for (const [name, cpu] of totals.entries()) {
        if (cpu >= minPct)
            ranked.push({ name, cpu: Math.round(cpu) });
    }
    ranked.sort((a, b) => b.cpu - a.cpu || a.name.localeCompare(b.name));
    return ranked.slice(0, maxItems);
}
