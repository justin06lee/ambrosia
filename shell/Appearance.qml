pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import Ambrosia

// Light or dark, the accent color and Night Light, for the shell and for
// apps: the shell follows Settings; apps get the matching Ambrosia color
// scheme and accent through Plasma, whichever of Control Center and the
// Settings app changed them. GTK 4 apps hear of light or dark from the
// portal, which answers from that scheme; GTK 3 apps are told by
// gtk-appearance (session/), for the ones opened from then on. In Auto,
// light or dark follows KDE's night-time service.
Singleton {
    id: appearance

    property bool nightLight: false

    function setDark(dark) {
        Settings.appearance = dark ? "dark" : "light";
        Settings.dark = dark;
    }
    function setAccent(name) {
        Settings.accent = name;
    }

    // Made when something first names it, which may be after the settings are in.
    Component.onCompleted: {
        if (Settings.loaded) {
            tellGtk();
            syncAllKdeGlobals();
        }
    }
    // Once things have settled: at the start the settings arrive in pieces,
    // and two of these at once would each rewrite the same two files.
    function tellGtk() {
        gtk.restart();
    }
    Timer {
        id: gtk
        interval: 500
        onTriggered: Quickshell.execDetached(["/usr/lib/ambrosia/gtk-appearance", Settings.dark ? "dark" : "light"])
    }

    function accentHex() {
        const accents = (Settings.dark ? Theme.darkColors : Theme.lightColors).accents;
        const entry = accents && Object.prototype.hasOwnProperty.call(accents, Settings.accent) ? accents[Settings.accent] : accents?.blue;
        return entry ? entry.bg : "#007aff";
    }
    function accentRgb() {
        const hex = String(accentHex() || "#007aff").replace(/^#/, "");
        if (hex.length !== 6)
            return "0,122,255";
        return parseInt(hex.slice(0, 2), 16) + "," + parseInt(hex.slice(2, 4), 16) + "," + parseInt(hex.slice(4, 6), 16);
    }

    function safeHighlightKey() {
        const raw = String(Settings.highlightColor || "auto").trim();
        if (raw === "auto" || /^#[0-9a-fA-F]{6}$/.test(raw) || /^[a-z]{2,16}$/.test(raw))
            return raw;
        return "auto";
    }
    function applyHighlight() {
        const key = safeHighlightKey();
        Quickshell.execDetached(["kwriteconfig6", "--file", "kdeglobals", "--group", "Ambrosia",
            "--key", "HighlightColor", key, "--notify"]);
    }
    function applyDifferentiateWithoutColor() {
        Quickshell.execDetached(["kwriteconfig6", "--file", "kdeglobals", "--group", "Ambrosia",
            "--key", "DifferentiateWithoutColor", Settings.differentiateWithoutColor ? "true" : "false", "--notify"]);
    }
    function applyContrastBorders() {
        Quickshell.execDetached(["sh", "-c",
            'kwriteconfig6 --file kdeglobals --group Ambrosia --key IncreaseContrast "$1" && '
            + 'kwriteconfig6 --file kdeglobals --group Ambrosia --key ShowBorders "$2" && '
            + 'kwriteconfig6 --file kdeglobals --group Ambrosia --key ReduceTransparency "$3" --notify',
            "sh",
            Settings.increaseContrast ? "true" : "false",
            Settings.showBorders ? "true" : "false",
            Settings.reduceTransparency ? "true" : "false"]);
    }
    function syncAllKdeGlobals() {
        const key = safeHighlightKey();
        const wantScheme = Settings.dark ? "AmbrosiaDark" : "AmbrosiaLight";
        Quickshell.execDetached(["sh", "-c",
            'want="$6"; wantHex="$7"; wantRgb="$8"; '
            + 'cfg="${XDG_CONFIG_HOME:-$HOME/.config}/kdeglobals"; '
            + 'cur=$(awk -F= \'/^\\[General\\]$/{g=1;next} /^\\[/{g=0} g && /^ColorScheme=/{print $2; exit}\' "$cfg" 2>/dev/null || true); '
            + 'curRgb=$(awk -F= \'/^\\[Colors:Window\\]$/{g=1;next} /^\\[/{g=0} g && /^DecorationFocus=/{print $2; exit}\' "$cfg" 2>/dev/null || true); '
            + 'if [ "$cur" != "$want" ]; then QT_QPA_PLATFORM=offscreen plasma-apply-colorscheme "$want" >/dev/null 2>&1; QT_QPA_PLATFORM=offscreen plasma-apply-colorscheme --accent-color "$wantHex" >/dev/null 2>&1; '
            + 'elif [ "$curRgb" != "$wantRgb" ]; then QT_QPA_PLATFORM=offscreen plasma-apply-colorscheme --accent-color "$wantHex" >/dev/null 2>&1; fi; '
            + 'curAmb=$(awk -F= \'/^\\[Ambrosia\\]$/{g=1;next} /^\\[/{g=0} g{a[$1]=$2} END{printf "%s|%s|%s|%s|%s", a["HighlightColor"], a["DifferentiateWithoutColor"], a["IncreaseContrast"], a["ShowBorders"], a["ReduceTransparency"]}\' "$cfg" 2>/dev/null || true); '
            + 'wantAmb="$1|$2|$3|$4|$5"; '
            + 'if [ "$curAmb" != "$wantAmb" ]; then '
            + '  kwriteconfig6 --file kdeglobals --group Ambrosia --key HighlightColor "$1" && '
            + '  kwriteconfig6 --file kdeglobals --group Ambrosia --key DifferentiateWithoutColor "$2" && '
            + '  kwriteconfig6 --file kdeglobals --group Ambrosia --key IncreaseContrast "$3" && '
            + '  kwriteconfig6 --file kdeglobals --group Ambrosia --key ShowBorders "$4" && '
            + '  kwriteconfig6 --file kdeglobals --group Ambrosia --key ReduceTransparency "$5" --notify; '
            + 'fi',
            "sh",
            key,
            Settings.differentiateWithoutColor ? "true" : "false",
            Settings.increaseContrast ? "true" : "false",
            Settings.showBorders ? "true" : "false",
            Settings.reduceTransparency ? "true" : "false",
            wantScheme,
            appearance.accentHex(),
            appearance.accentRgb()]);
    }

    Connections {
        target: Settings
        // What GTK 3 reads may be from before this session, or another's.
        function onLoadedChanged() {
            if (Settings.loaded) {
                if (Settings.appearance === "dark" && !Settings.dark)
                    Settings.dark = true;
                else if (Settings.appearance === "light" && Settings.dark)
                    Settings.dark = false;
                appearance.tellGtk();
                appearance.syncAllKdeGlobals();
            }
        }
        // Keep Settings.dark in sync if an external tool (e.g. tenet-check.sh or
        // hand-editing settings.json) changes only "appearance" to "light"/"dark".
        function onAppearanceChanged() {
            if (!Settings.loaded)
                return;
            if (Settings.appearance === "dark" && !Settings.dark)
                Settings.dark = true;
            else if (Settings.appearance === "light" && Settings.dark)
                Settings.dark = false;
        }
        // A scheme brings its own accent, so the chosen one goes on after it.
        function onDarkChanged() {
            if (!Settings.loaded)
                return;
            appearance.tellGtk();
            Quickshell.execDetached(["sh", "-c",
                'QT_QPA_PLATFORM=offscreen plasma-apply-colorscheme "$1"; QT_QPA_PLATFORM=offscreen plasma-apply-colorscheme --accent-color "$2"',
                "sh", Settings.dark ? "AmbrosiaDark" : "AmbrosiaLight", appearance.accentHex()]);
        }
        function onAccentChanged() {
            if (!Settings.loaded)
                return;
            Quickshell.execDetached(["env", "QT_QPA_PLATFORM=offscreen", "plasma-apply-colorscheme", "--accent-color", appearance.accentHex()]);
        }
        function onHighlightColorChanged() {
            if (!Settings.loaded)
                return;
            appearance.applyHighlight();
        }
        function onDifferentiateWithoutColorChanged() {
            if (!Settings.loaded)
                return;
            appearance.applyDifferentiateWithoutColor();
            appearance.tellGtk();
        }
        function onIncreaseContrastChanged() {
            if (!Settings.loaded)
                return;
            appearance.applyContrastBorders();
            appearance.tellGtk();
        }
        function onShowBordersChanged() {
            if (!Settings.loaded)
                return;
            appearance.applyContrastBorders();
            appearance.tellGtk();
        }
        function onReduceTransparencyChanged() {
            if (!Settings.loaded)
                return;
            appearance.applyContrastBorders();
            appearance.tellGtk();
        }
        function onReduceMotionChanged() {
            if (!Settings.loaded)
                return;
            appearance.tellGtk();
        }
        function onUiSoundEffectsChanged() {
            if (!Settings.loaded)
                return;
            appearance.tellGtk();
        }
    }

    Timer {
        interval: 60000
        repeat: true
        triggeredOnStart: true
        running: Settings.appearance === "auto"
        onTriggered: {
            if (!nightTime.running)
                nightTime.running = true;
        }
    }
    // Each day [noon, morning's start and end, evening's start and end], in
    // ms: dark from the middle of evening to the middle of morning.
    Process {
        id: nightTime
        command: ["busctl", "--user", "--json=short", "call", "org.kde.NightTime", "/org/kde/NightTime/Manager",
            "org.kde.NightTime.Manager", "Subscribe", "a{sv}", "0"]
        stdout: StdioCollector {
            onStreamFinished: {
                let days;
                try {
                    days = JSON.parse(text)?.data?.[0]?.Schedule?.data?.[1]?.data;
                } catch (error) {
                    return;
                }
                if (!Array.isArray(days))
                    return;
                const now = Date.now();
                const day = days.find(d => Array.isArray(d) && d.length >= 5 && Number.isFinite(d[1]) && Number.isFinite(d[2]) && Number.isFinite(d[3]) && Number.isFinite(d[4]) && now < (d[3] + d[4]) / 2);
                if (day && Settings.appearance === "auto")
                    Settings.dark = now < (day[1] + day[2]) / 2;
            }
        }
    }
    // On, it stays warm until turned off (KWin's constant mode).
    function setNightLight(on) {
        const enabled = !!on;
        nightLight = enabled;
        Quickshell.execDetached(["sh", "-c",
            'kwriteconfig6 --file kwinrc --group NightColor --key Mode Constant --notify && ' +
            'kwriteconfig6 --file kwinrc --group NightColor --key Active "$1" --notify',
            "sh", enabled ? "true" : "false"]);
    }

    Process {
        running: true
        command: ["kreadconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "Active"]
        stdout: StdioCollector {
            onStreamFinished: appearance.nightLight = text.trim() === "true"
        }
    }
}
