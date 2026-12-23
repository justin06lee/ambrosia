// Pure UPower battery & Bluetooth peripheral parser for Notification Center's
// macOS-style Batteries widget (runs in QML & Bun).

function kindOf(nativePath, deviceType, model) {
    const s = (String(deviceType) + " " + String(model) + " " + String(nativePath)).toLowerCase();
    if (s.includes("mouse") || s.includes("trackpad")) return "mouse";
    if (s.includes("keyboard")) return "keyboard";
    if (s.includes("headphone") || s.includes("headset") || s.includes("airpod") || s.includes("earbud") || s.includes("audio")) return "headphones";
    if (s.includes("gaming") || s.includes("gamepad") || s.includes("controller") || s.includes("dualsense") || s.includes("xbox")) return "gamepad";
    if (s.includes("phone")) return "phone";
    if (s.includes("battery") || s.includes("bat")) return "laptop";
    return "battery";
}

function defaultLabel(kind) {
    return ({
        laptop: "This Computer",
        mouse: "Mouse",
        keyboard: "Keyboard",
        headphones: "Headphones",
        gamepad: "Controller",
        phone: "Phone",
    })[kind] || "Battery";
}

export function parseUpowerDump(rawText) {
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
        const pct = Math.max(0, Math.min(100, Math.round(parseFloat(pctStr))));
        if (!Number.isFinite(pct)) continue;
        const nativePath = get("native-path");
        const model = get("model");
        const state = get("state").toLowerCase();
        const typeMatch = block.match(/^\s*(battery|mouse|keyboard|headphones|headset|gaming-input|phone|tablet|touchpad)\s*$/mi);
        const devType = typeMatch ? typeMatch[1] : "";
        if (!devType && !header.includes("battery_") && !nativePath.toLowerCase().includes("bat") && !block.includes("rechargeable:         yes") && !/rechargeable:\s*yes/i.test(block))
            continue;
        const kind = kindOf(nativePath, devType, model);
        const name = model || defaultLabel(kind);
        const charging = state === "charging" || state === "pending-charge";
        out.push({
            name,
            kind,
            percent: pct,
            charging,
            low: !charging && pct <= 20,
        });
    }
    // Put the computer's own battery first, then peripherals.
    out.sort((a, b) => (a.kind === "laptop" ? 0 : 1) - (b.kind === "laptop" ? 0 : 1));
    return out.slice(0, 4);
}

// Parse `ps -eo comm=,pcpu= --sort=-pcpu` into macOS Battery popover's
// "Using Significant Energy" list (aggregates helper processes by friendly name).
export function parseSignificantEnergy(psOutput, thresholdPct = 12, limit = 3) {
    if (!psOutput || typeof psOutput !== "string")
        return [];
    const friendly = (comm) => {
        const clean = String(comm || "").trim().replace(/^ambrosia-/, "");
        if (!clean) return "";
        const map = {
            firefox: "Firefox",
            "firefox-bin": "Firefox",
            "Isolated Web Co": "Firefox",
            "Web Content": "Firefox",
            "zen-bin": "Zen Browser",
            chromium: "Chromium",
            chrome: "Chrome",
            brave: "Brave",
            code: "VS Code",
            ghostty: "Ghostty",
            alacritty: "Alacritty",
            kitty: "Kitty",
            wezterm: "WezTerm",
            konsole: "Terminal",
            discord: "Discord",
            slack: "Slack",
            spotify: "Spotify",
            obs: "OBS Studio",
            vlc: "VLC",
            mpv: "mpv",
            steam: "Steam",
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
        };
        if (map[clean]) return map[clean];
        return clean.charAt(0).toUpperCase() + clean.slice(1);
    };
    const ignore = new Set(["ps", "sh", "kwin_wayland", "quickshell", "systemd", "dbus-daemon", "pipewire", "wireplumber", "kworker", "ksoftirqd"]);
    const totals = new Map();
    for (const line of psOutput.split(/\r?\n/)) {
        const trimmed = line.trim();
        if (!trimmed) continue;
        const m = trimmed.match(/^(.+?)\s+(\d+(?:\.\d+)?)$/);
        if (!m) continue;
        const rawName = m[1].trim();
        const cpu = parseFloat(m[2]);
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
        if (cpu >= thresholdPct)
            ranked.push({ name, cpu: Math.round(cpu) });
    }
    ranked.sort((a, b) => b.cpu - a.cpu || a.name.localeCompare(b.name));
    return ranked.slice(0, Math.max(0, limit));
}
