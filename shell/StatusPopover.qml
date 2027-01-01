import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import QtQuick
import Ambrosia
import "nc_batteries.mjs" as NcBat
import "focus_schedule.mjs" as FocusSched

// macOS 27.3 floating Liquid Glass Menu Bar & Control Center status popover:
// 308 pt wide, radius 20, crystal-clear glass with bright top/bottom specular
// meniscus, header title + macOS 27 oblong-knob toggle switch (or live Sound
// slider), 26x26 circular white/blue active device badges, and a Settings footer row.
// Supports kinds: "sound" | "wifi" | "bluetooth" | "battery" | "focus" | "airdrop" | "nowplaying" | "displays" | "display" | "hearing".
Item {
    id: pop
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    property string kind: "sound"
    property var demoItems: null // optional static list for offline sheet/harness verification
    property string powerProfile: "balanced"
    property int selectedIndex: -1
    property int playerIndex: -1
    property bool showTotalTime: false
    Accessible.role: Accessible.Dialog
    Accessible.name: Tr.fmt("%1 Popover", pop.kind)

    readonly property int totalNavItems: rows.length + inputRows.length + nearbyRows.length + 1 // +1 for Settings footer

    function jump(first) {
        if (isNowPlaying) return;
        if (totalNavItems <= 0) return;
        selectedIndex = first ? 0 : totalNavItems - 1;
    }
    function toggleHeaderSwitch() {
        if (kind === "wifi") Networking.wifiEnabled = !Networking.wifiEnabled;
        else if (kind === "bluetooth" && btAdapter) btAdapter.enabled = !btAdapter.enabled;
        else if (kind === "airdrop") Settings.airdrop = Settings.airdrop === "off" ? "contacts" : "off";
        else if (kind === "focus") {
            Settings.doNotDisturb = !Settings.doNotDisturb;
            if (!Settings.doNotDisturb) {
                Settings.dndUntil = 0;
                Settings.focusMode = "";
            } else if (Settings.focusMode === "") {
                Settings.focusMode = "dnd";
            }
        } else if (kind === "sound" && sink?.audio) {
            sink.audio.muted = !sink.audio.muted;
        } else if (kind === "hearing") {
            Settings.bgSoundsEnabled = !Settings.bgSoundsEnabled;
        }
    }

    function move(delta) {
        if (isNowPlaying) {
            const list = Mpris.players?.values ?? [];
            if (list.length > 1) {
                const cur = playerIndex >= 0 && playerIndex < list.length ? playerIndex : Math.max(0, list.indexOf(player));
                playerIndex = (cur + delta + list.length) % list.length;
            }
            return;
        }
        const count = totalNavItems;
        if (count <= 0) return;
        if (selectedIndex < 0) selectedIndex = delta > 0 ? 0 : count - 1;
        else selectedIndex = (selectedIndex + delta + count) % count;
    }
    function stepHorizontal(delta) {
        if (isNowPlaying) {
            if (!player) return;
            if (delta < 0 && player.canGoPrevious) player.previous();
            else if (delta > 0 && player.canGoNext) player.next();
            return;
        }
        if (kind === "sound" && sink?.audio) {
            const next = Math.max(0, Math.min(1, (sink.audio.muted ? 0 : sink.audio.volume) + (delta > 0 ? 0.05 : -0.05)));
            sink.audio.muted = next <= 0.005;
            sink.audio.volume = next;
            Session.sound("audio-volume-change");
        } else if (kind === "display" && Brightness.available) {
            Brightness.set(Math.max(0.05, Math.min(1, Brightness.value + (delta > 0 ? 0.05 : -0.05))));
        } else if (kind === "hearing") {
            Settings.bgSoundVolume = Math.max(0, Math.min(1, Settings.bgSoundVolume + (delta > 0 ? 0.05 : -0.05)));
        }
    }
    function activateSelected(allowHeaderToggle) {
        if (isNowPlaying) {
            if (player?.canTogglePlaying) player.togglePlaying();
            return;
        }
        if (selectedIndex < 0) {
            if (allowHeaderToggle) toggleHeaderSwitch();
            return;
        }
        if (selectedIndex < rows.length) {
            const r = rows[selectedIndex];
            if (r?.action) r.action();
            return;
        }
        const inIdx = selectedIndex - rows.length;
        if (inIdx < inputRows.length) {
            const r = inputRows[inIdx];
            if (r?.action) r.action();
            return;
        }
        const nearIdx = inIdx - inputRows.length;
        if (nearIdx < nearbyRows.length) {
            const r = nearbyRows[nearIdx];
            if (r?.action) r.action();
            return;
        }
        Popups.close();
        Session.settings(settingsPage);
    }

    function formatTrackTime(secs) {
        const raw = Number(secs);
        const s = Number.isFinite(raw) ? Math.max(0, Math.floor(raw)) : 0;
        const h = Math.floor(s / 3600);
        const m = Math.floor((s % 3600) / 60);
        const r = s % 60;
        if (h > 0)
            return h + ":" + (m < 10 ? "0" : "") + m + ":" + (r < 10 ? "0" : "") + r;
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    function formatBatteryDuration(secs) {
        const raw = Number(secs);
        if (!Number.isFinite(raw) || raw <= 0)
            return "";
        const mins = Math.max(1, Math.round(raw / 60));
        const h = Math.floor(mins / 60);
        const m = mins % 60;
        return h + ":" + (m < 10 ? "0" : "") + m;
    }

    function eveningTargetMs() {
        const d = new Date();
        const target = new Date(d.getFullYear(), d.getMonth(), d.getDate(), 19, 0, 0, 0);
        if (target.getTime() <= d.getTime() + 60000) {
            target.setDate(target.getDate() + 1);
            target.setHours(7, 0, 0, 0);
        }
        return target.getTime();
    }

    function formatUntil(ms) {
        if (!ms || ms <= Date.now())
            return "";
        return Tr.fmt("Until %1", Qt.formatTime(new Date(ms), Settings.clock24 ? "HH:mm" : "h:mm\u202FAP"));
    }

    Process {
        id: readPowerProfile
        command: ["powerprofilesctl", "get"]
        stdout: SplitParser {
            onRead: line => {
                const p = line.trim();
                if (p !== "")
                    pop.powerProfile = p;
            }
        }
    }

    Process {
        id: setPowerProfile
        property string target: "balanced"
        command: ["powerprofilesctl", "set", target]
        onExited: code => {
            if (code === 0)
                pop.powerProfile = target;
        }
    }

    property string wifiIp: ""
    property string wifiIface: ""
    property var energyApps: []

    Process {
        id: readEnergyApps
        command: ["sh", "-c", "ps -eo comm=,pcpu= --sort=-pcpu 2>/dev/null | head -n 40"]
        stdout: StdioCollector {
            onStreamFinished: {
                pop.energyApps = NcBat.parseSignificantEnergy(text, 12, 3, Tr);
            }
        }
    }

    Process {
        id: readWifiDiag
        command: ["sh", "-c", "ip -4 -o route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++){if($i==\"dev\") d=$(i+1); if($i==\"src\") s=$(i+1)}} END{if(d||s) print d \"\\t\" s}'"]
        stdout: SplitParser {
            onRead: line => {
                const parts = line.trim().split("\t");
                if (parts.length >= 2) {
                    pop.wifiIface = parts[0] || "";
                    pop.wifiIp = parts[1] || "";
                }
            }
        }
    }

    onVisibleChanged: {
        selectedIndex = -1;
        playerIndex = -1;
        if (visible && kind === "battery") {
            if (!readPowerProfile.running) readPowerProfile.running = true;
            if (!readEnergyApps.running) readEnergyApps.running = true;
        }
        if (visible && kind === "wifi" && !readWifiDiag.running)
            readWifiDiag.running = true;
    }
    onKindChanged: {
        selectedIndex = -1;
        playerIndex = -1;
        if (visible && kind === "battery") {
            if (!readPowerProfile.running) readPowerProfile.running = true;
            if (!readEnergyApps.running) readEnergyApps.running = true;
        }
        if (visible && kind === "wifi" && !readWifiDiag.running)
            readWifiDiag.running = true;
    }

    readonly property bool isNowPlaying: kind === "nowplaying"
    readonly property var players: Mpris.players?.values ?? []
    readonly property var player: {
        if (playerIndex >= 0 && playerIndex < players.length) return players[playerIndex];
        return players.find(p => p.isPlaying) ?? players[0] ?? null;
    }
    readonly property Region blurArea: Region { item: pop; radius: 20 }
    readonly property color ink: Theme.dark ? "#ffffff" : "#1c1c1e"
    readonly property color subInk: Theme.dark ? Qt.rgba(1, 1, 1, 0.58) : Qt.rgba(0, 0, 0, 0.48)
    readonly property color ruleColor: Theme.increaseContrast
        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.10))
    readonly property color hoverFill: Theme.dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06)
    readonly property color offDisc: Theme.increaseContrast
        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.38) : Qt.rgba(0, 0, 0, 0.24))
        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.11))

    // Live system bindings
    readonly property var wifiDevice: (Networking.devices?.values ?? []).find(d => d && d.type === DeviceType.Wifi) ?? null
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var sinks: (Pipewire.nodes?.values ?? []).filter(n => n && n.isSink && !n.isStream && n.audio)
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var sources: (Pipewire.nodes?.values ?? []).filter(n => n && !n.isSink && !n.isStream && n.audio && !(n.name || "").endsWith(".monitor"))
    readonly property var battery: UPower.displayDevice
    PwObjectTracker { objects: [pop.sink, pop.source].filter(Boolean) }
    Binding {
        when: pop.wifiDevice !== null
        target: pop.wifiDevice
        property: "scannerEnabled"
        value: pop.visible && pop.kind === "wifi"
    }
    Binding {
        when: pop.btAdapter !== null
        target: pop.btAdapter
        property: "discovering"
        value: pop.visible && pop.kind === "bluetooth" && (pop.btAdapter?.enabled ?? false)
    }

    readonly property string heading:
        kind === "wifi" ? Tr.t("Wi-Fi")
        : kind === "bluetooth" ? Tr.t("Bluetooth")
        : kind === "battery" ? Tr.t("Battery")
        : kind === "focus" ? Tr.t("Focus")
        : kind === "airdrop" ? Tr.t("AirDrop")
        : kind === "displays" ? Tr.t("Screen Mirroring")
        : kind === "display" ? Tr.t("Display")
        : kind === "hearing" ? Tr.t("Hearing")
        : Tr.t("Sound")

    readonly property string sectionHeading:
        kind === "wifi" ? Tr.t("Known Networks")
        : kind === "bluetooth" ? Tr.t("Devices")
        : kind === "focus" ? ""
        : kind === "battery" ? ""
        : kind === "airdrop" ? ""
        : kind === "displays" ? (Quickshell.screens.length > 1 ? Tr.t("Connected Displays") : Tr.t("Display"))
        : kind === "display" ? ""
        : kind === "hearing" ? Tr.t("Background Sounds")
        : Tr.t("Output")

    readonly property string settingsText:
        kind === "wifi" ? Tr.t("Wi-Fi Settings…")
        : kind === "bluetooth" ? Tr.t("Bluetooth Settings…")
        : kind === "battery" ? Tr.t("Battery Settings…")
        : kind === "focus" ? Tr.t("Focus Settings…")
        : kind === "airdrop" ? Tr.t("AirDrop & Handoff Settings…")
        : (kind === "displays" || kind === "display") ? Tr.t("Display Settings…")
        : kind === "hearing" ? Tr.t("Audio Settings…")
        : Tr.t("Sound Settings…")

    readonly property string settingsPage:
        kind === "wifi" ? "wifi"
        : kind === "bluetooth" ? "bluetooth"
        : kind === "battery" ? "battery"
        : kind === "focus" ? "focus"
        : kind === "airdrop" ? "sharing"
        : (kind === "displays" || kind === "display") ? "displays"
        : kind === "hearing" ? "accessibility"
        : "sound"

    readonly property var rows: {
        if (demoItems !== null) return demoItems;
        if (kind === "sound") {
            return sinks.map(node => ({
                label: node.description || node.nickname || node.name,
                icon: /head|ear|airpod|bud/i.test(node.description || node.name) ? "headphones"
                    : /macbook|laptop|notebook/i.test(node.description || node.name) ? "laptop"
                    : /mac mini|desktop|built-in|internal|analog/i.test(node.description || node.name) ? "computer"
                    : /hdmi|display|monitor|lg|dell/i.test(node.description || node.name) ? "display"
                    : "speakerHigh",
                active: node === pop.sink,
                detail: "",
                action: () => { Pipewire.preferredDefaultAudioSink = node; }
            }));
        }
        if (kind === "wifi") {
            if (!Networking.wifiEnabled || !wifiDevice) return [];
            const seen = Object.create(null);
            const nets = (wifiDevice.networks?.values ?? [])
                .filter(n => n && n.name && !seen[n.name] && (seen[n.name] = true))
                .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
                .slice(0, 7);
            const openSec = typeof WifiSecurityType !== "undefined" ? WifiSecurityType.Open : 0;
            const optHeld = Popups.optionHeld;
            return nets.map(n => ({
                label: n.name,
                icon: "wifi",
                active: n.connected === true,
                detail: (n.connected && optHeld) ? Tr.t("Disconnect") : (n.security !== openSec ? "lock" : ""),
                action: () => {
                    if (n.connected) {
                        if (Popups.optionHeld) n.disconnect();
                        return;
                    }
                    if (n.known || n.security === openSec) n.connect();
                    else Popups.confirm(QsWindow.window?.screen ?? null, {
                        glyph: "wifi",
                        title: Tr.fmt("The Wi-Fi network “%1” requires a password.", n.name),
                        text: "",
                        placeholder: Tr.t("Password"),
                        accept: Tr.t("Join"),
                        password: true,
                        action: pw => n.connectWithPsk(pw),
                    });
                }
            }));
        }
        if (kind === "bluetooth") {
            if (!btAdapter || !btAdapter.enabled) return [];
            const devs = (btAdapter.devices?.values ?? [])
                .filter(d => d && (d.paired || d.connected))
                .sort((a, b) => (b.connected - a.connected) || (a.name || a.address || "").localeCompare(b.name || b.address || ""))
                .slice(0, 7);
            return devs.map(d => {
                const pct = d.connected && d.batteryAvailable && typeof d.battery === "number" && d.battery >= 0
                    ? Math.round(d.battery * 100) + "%"
                    : "";
                return {
                    label: d.name || d.address,
                    icon: /airpod|head|ear|bud|beat|bose|sony/i.test(d.name || "") ? "headphones" : "bluetooth",
                    active: d.connected === true,
                    detail: pct,
                    action: () => { d.connected = !d.connected; }
                };
            });
        }
        if (kind === "focus") {
            const curMode = Settings.doNotDisturb ? (Settings.focusMode || "dnd") : "";
            const untilLabel = Settings.doNotDisturb ? pop.formatUntil(Settings.dndUntil) : "";
            const eveningLabel = (new Date().getHours() >= 19) ? Tr.t("Until Tomorrow Morning") : Tr.t("Until This Evening");
            const toggleMode = modeKey => {
                if (Settings.doNotDisturb && (Settings.focusMode || "dnd") === modeKey) {
                    Settings.doNotDisturb = false;
                    Settings.dndUntil = 0;
                    Settings.focusMode = "";
                } else {
                    Settings.focusMode = modeKey;
                    Settings.dndUntil = 0;
                    Settings.doNotDisturb = true;
                }
            };
            const list = [
                {
                    label: Tr.t("Do Not Disturb"),
                    icon: "moonSolid",
                    active: curMode === "dnd",
                    detail: curMode === "dnd" ? untilLabel : "",
                    action: () => toggleMode("dnd")
                },
                {
                    label: Tr.t("Reduce Interruptions"),
                    icon: "moon",
                    active: curMode === "reduce",
                    detail: curMode === "reduce" ? untilLabel : "",
                    action: () => toggleMode("reduce")
                },
                {
                    label: Tr.t("Sleep"),
                    icon: "bed",
                    active: curMode === "sleep",
                    detail: curMode === "sleep" ? untilLabel : "",
                    action: () => toggleMode("sleep")
                },
            ];
            const customs = FocusSched.parseCustomFocusList(Settings.focusCustomList);
            for (let i = 0; i < customs.length; i++) {
                const c = customs[i];
                const key = "custom:" + c.id;
                list.push({
                    label: c.name,
                    icon: "moonSolid",
                    active: curMode === key,
                    detail: curMode === key ? untilLabel : "",
                    action: () => toggleMode(key)
                });
            }
            list.push(
                {
                    label: Tr.t("For 1 Hour"),
                    icon: "clock",
                    active: Settings.doNotDisturb && Settings.dndUntil > Date.now() && (Settings.dndUntil - Date.now()) <= 3700000,
                    detail: "",
                    action: () => {
                        if (!Settings.focusMode) Settings.focusMode = "dnd";
                        Settings.doNotDisturb = true;
                        Settings.dndUntil = Date.now() + 3600000;
                    }
                },
                {
                    label: eveningLabel,
                    icon: "nightlight",
                    active: Settings.doNotDisturb && Settings.dndUntil > Date.now() + 3700000,
                    detail: "",
                    action: () => {
                        if (!Settings.focusMode) Settings.focusMode = "dnd";
                        Settings.doNotDisturb = true;
                        Settings.dndUntil = pop.eveningTargetMs();
                    }
                }
            );
            return list;
        }
        if (kind === "airdrop") {
            return [
                {
                    label: Tr.t("Receiving Off"),
                    icon: "airdrop",
                    active: Settings.airdrop === "off",
                    detail: "",
                    action: () => { Settings.airdrop = "off"; }
                },
                {
                    label: Tr.t("Contacts Only"),
                    icon: "airdrop",
                    active: Settings.airdrop === "contacts",
                    detail: "",
                    action: () => { Settings.airdrop = "contacts"; }
                },
                {
                    label: Tr.t("Everyone"),
                    icon: "airdrop",
                    active: Settings.airdrop === "everyone",
                    detail: "",
                    action: () => { Settings.airdrop = "everyone"; }
                },
            ];
        }
        if (kind === "battery") {
            const lowPower = pop.powerProfile === "power-saver";
            return [{
                label: Tr.t("Low Power Mode"),
                icon: "battery",
                active: lowPower,
                detail: lowPower ? Tr.t("On") : "",
                action: () => {
                    if (setPowerProfile.running) setPowerProfile.running = false;
                    setPowerProfile.target = lowPower ? "balanced" : "power-saver";
                    setPowerProfile.running = true;
                }
            }];
        }
        if (kind === "displays") {
            const screens = Quickshell.screens;
            const out = [];
            for (let i = 0; i < screens.length; i++) {
                const s = screens[i];
                const dpr = s.devicePixelRatio || 1;
                const w = Math.round(s.width || 0), h = Math.round(s.height || 0);
                const resTxt = (w > 0 && h > 0) ? (w + "×" + h) : "";
                const scaleTxt = dpr !== 1 ? (Math.round(dpr * 100) + "%") : "";
                out.push({
                    label: s.name || Tr.fmt("Display %1", i + 1),
                    icon: "display",
                    active: i === 0,
                    detail: resTxt && scaleTxt ? (resTxt + " · " + scaleTxt) : (resTxt || scaleTxt),
                    action: () => { Popups.close(); Session.settings("displays"); }
                });
            }
            const safeOut = name => typeof name === "string" && /^[A-Za-z0-9._-]+$/.test(name);
            if (screens.length > 1 && safeOut(screens[0]?.name) && safeOut(screens[1]?.name)) {
                const primary = screens[0];
                const second = screens[1];
                out.push({
                    label: Tr.t("Mirror Displays"),
                    icon: "screenMirroring",
                    active: false,
                    detail: "",
                    action: () => {
                        Quickshell.execDetached(["kscreen-doctor",
                            "output." + second.name + ".position.0,0",
                            "output." + primary.name + ".position.0,0"]);
                        Popups.close();
                    }
                });
                out.push({
                    label: Tr.t("Extend Displays"),
                    icon: "display",
                    active: false,
                    detail: "",
                    action: () => {
                        Quickshell.execDetached(["kscreen-doctor",
                            "output." + primary.name + ".position.0,0",
                            "output." + second.name + ".position." + Math.round(primary.width) + ",0"]);
                        Popups.close();
                    }
                });
            }
            out.push({
                label: Tr.t("Night Shift"),
                icon: "nightlight",
                active: Appearance.nightLight,
                detail: Appearance.nightLight ? Tr.t("On") : Tr.t("Off"),
                action: () => Appearance.setNightLight(!Appearance.nightLight)
            });
            return out;
        }
        if (kind === "display") {
            const out = [
                {
                    label: Tr.t("Dark Mode"),
                    icon: "contrast",
                    active: Settings.dark,
                    detail: Settings.dark ? Tr.t("On") : Tr.t("Off"),
                    action: () => Appearance.setDark(!Settings.dark)
                },
                {
                    label: Tr.t("Night Shift"),
                    icon: "nightlight",
                    active: Appearance.nightLight,
                    detail: Appearance.nightLight ? Tr.t("On") : Tr.t("Off"),
                    action: () => Appearance.setNightLight(!Appearance.nightLight)
                },
            ];
            const screens = Quickshell.screens;
            for (let i = 0; i < screens.length; i++) {
                const s = screens[i];
                const dpr = s.devicePixelRatio || 1;
                const w = Math.round(s.width || 0), h = Math.round(s.height || 0);
                const resTxt = (w > 0 && h > 0) ? (w + "×" + h) : "";
                const scaleTxt = dpr !== 1 ? (Math.round(dpr * 100) + "%") : "";
                out.push({
                    label: s.name || Tr.fmt("Display %1", i + 1),
                    icon: "display",
                    active: i === 0,
                    detail: resTxt && scaleTxt ? (resTxt + " · " + scaleTxt) : (resTxt || scaleTxt),
                    action: () => { Popups.close(); Session.settings("displays"); }
                });
            }
            return out;
        }
        if (kind === "hearing") {
            const profiles = [
                { key: "Rain", label: Tr.t("Rain") },
                { key: "Ocean", label: Tr.t("Ocean") },
                { key: "Stream", label: Tr.t("Stream") },
                { key: "Fire", label: Tr.t("Fire") },
                { key: "Night", label: Tr.t("Night") },
                { key: "Balanced Noise", label: Tr.t("Balanced Noise") },
                { key: "Bright Noise", label: Tr.t("Bright Noise") },
                { key: "Dark Noise", label: Tr.t("Dark Noise") },
            ];
            return profiles.map(p => {
                const isActive = Settings.bgSoundsEnabled && Settings.bgSoundKind === p.key;
                return {
                    label: p.label,
                    icon: "headphones",
                    active: isActive,
                    detail: (isActive && Settings.bgSoundEq !== "Off") ? Tr.t(Settings.bgSoundEq) : "",
                    action: () => {
                        if (Settings.bgSoundsEnabled && Settings.bgSoundKind === p.key) {
                            Settings.bgSoundsEnabled = false;
                        } else {
                            Settings.bgSoundKind = p.key;
                            Settings.bgSoundsEnabled = true;
                        }
                    }
                };
            });
        }
        return [];
    }

    // Sound popover Input devices (microphones), shown below Output when present.
    readonly property var inputRows: {
        if (demoItems !== null || kind !== "sound") return [];
        return sources.slice(0, 5).map(node => ({
            label: node.description || node.nickname || node.name,
            icon: /head|ear|airpod|bud/i.test(node.description || node.name) ? "headphones" : "mic",
            active: node === pop.source,
            detail: "",
            action: () => { Pipewire.preferredDefaultAudioSource = node; }
        }));
    }

    // Bluetooth Nearby Devices (named unpaired devices discovered while popover is open).
    readonly property var nearbyRows: {
        if (demoItems !== null || kind !== "bluetooth" || !btAdapter || !btAdapter.enabled) return [];
        const devs = (btAdapter.devices?.values ?? [])
            .filter(d => d && !d.paired && !d.connected && d.name && d.name !== d.address)
            .sort((a, b) => a.name.localeCompare(b.name))
            .slice(0, 4);
        return devs.map(d => ({
            label: d.name,
            icon: /airpod|head|ear|bud|beat|bose|sony/i.test(d.name || "") ? "headphones" : "bluetooth",
            active: false,
            detail: Tr.t("Pair"),
            action: () => { d.pair(); }
        }));
    }

    // Exact measured macOS 26 geometry: 308 pt wide; Now Playing idle is 76 pt
    // tall (112 pt with live progress bar + elapsed/remaining timestamps when
    // playing); Sound/Wi-Fi/BT size to rows (290 pt for 5 output devices).
    width: 308
    height: isNowPlaying ? ((npScrubVisible ? 112 : 76) + (npMultiPlayer ? 30 : 0)) : (content.implicitHeight + 15)
    readonly property bool npScrubVisible: isNowPlaying && player !== null && (player.length ?? 0) > 0
    readonly property bool npMultiPlayer: isNowPlaying && players.length > 1
    property int npTickRev: 0

    Timer {
        interval: 1000
        repeat: true
        running: pop.visible && pop.npScrubVisible && (pop.player?.isPlaying ?? false)
        onTriggered: {
            if (pop.player) pop.player.positionChanged();
            pop.npTickRev += 1;
        }
    }

    Glass {
        anchors.fill: parent
        material: "regular"
        radius: 20
        tint: isNowPlaying
            ? (Theme.dark ? Qt.rgba(0.12, 0.12, 0.14, 0.64) : Qt.rgba(0.97, 0.98, 0.99, 0.72))
            : (Theme.dark ? Qt.rgba(0.14, 0.14, 0.16, 0.68) : Qt.rgba(0.98, 0.98, 0.99, 0.76))
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.78)
        edgeColor: Theme.dark ? Qt.rgba(0, 0, 0, 0.36) : Qt.rgba(0, 0, 0, 0.10)
        shadow: Theme.color.shadow.popover
        ring: true
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    // macOS 26 Now Playing compact horizontal Liquid Glass popover (308×76 idle)
    Item {
        id: npPane
        visible: pop.isNowPlaying
        anchors.fill: parent

        // 40×40 rounded album art tile (translucent placeholder when idle)
        Rectangle {
            id: npArt
            anchors.left: parent.left
            anchors.leftMargin: 14
            y: 18
            width: 40
            height: 40
            radius: 10
            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            clip: true

            Icon {
                anchors.centerIn: parent
                visible: npArtImg.status !== Image.Ready
                name: "music"
                size: 20
                color: pop.subInk
            }
            Image {
                id: npArtImg
                anchors.fill: parent
                source: {
                    const u = String(pop.player?.trackArtUrl ?? "");
                    return /^(?:https?|file):\/\//i.test(u) ? u : "";
                }
                sourceSize: Qt.size(96, 96)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }
            MouseArea {
                anchors.fill: parent
                enabled: pop.player?.canRaise ?? false
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (pop.player) pop.player.raise();
                    Popups.close();
                }
            }
        }

        Item {
            anchors {
                left: npArt.right; leftMargin: 13
                right: npTransportWrap.left; rightMargin: 10
                verticalCenter: npArt.verticalCenter
            }
            height: npInfoCol.implicitHeight

            Column {
                id: npInfoCol
                width: parent.width
                spacing: 1

                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: pop.player?.trackTitle || Tr.t("Not Playing")
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: pop.ink
                    elide: Text.ElideRight
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    visible: text !== ""
                    text: pop.player?.trackArtist ?? ""
                    font.pixelSize: 11
                    color: pop.subInk
                    elide: Text.ElideRight
                }
            }
            MouseArea {
                anchors.fill: parent
                enabled: pop.player?.canRaise ?? false
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (pop.player) pop.player.raise();
                    Popups.close();
                }
            }
        }

        Item {
            id: npTransportWrap
            anchors { right: parent.right; rightMargin: 14; verticalCenter: npArt.verticalCenter }
            width: npTransport.implicitWidth
            height: npTransport.implicitHeight

            Row {
                id: npTransport
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                spacing: 5

            // Back button shown when a track is active
            Item {
                visible: pop.player !== null
                anchors.verticalCenter: parent.verticalCenter
                width: 26; height: 28
                Icon {
                    anchors.centerIn: parent
                    name: "back"
                    size: 27
                    color: pop.ink
                    opacity: (pop.player?.canGoPrevious ?? false) ? (prevArea.containsMouse ? 1.0 : 0.88) : 0.40
                }
                MouseArea {
                    id: prevArea
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: pop.player?.canGoPrevious ?? false
                    onClicked: { if (pop.player) pop.player.previous(); }
                }
            }
            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: 28; height: 32
                Icon {
                    anchors.centerIn: parent
                    name: pop.player?.isPlaying ? "pause" : "play"
                    size: 32
                    color: pop.ink
                    opacity: (pop.player?.canTogglePlaying ?? false) ? (playArea.containsMouse ? 1.0 : 0.94) : 0.62
                }
                MouseArea {
                    id: playArea
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: pop.player?.canTogglePlaying ?? false
                    onClicked: { if (pop.player) pop.player.togglePlaying(); }
                }
            }
            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: 26; height: 28
                Icon {
                    anchors.centerIn: parent
                    name: "forward"
                    size: 27
                    color: pop.ink
                    opacity: (pop.player?.canGoNext ?? false) ? (nextArea.containsMouse ? 1.0 : 0.88) : 0.56
                }
                MouseArea {
                    id: nextArea
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: pop.player?.canGoNext ?? false
                    onClicked: { if (pop.player) pop.player.next(); }
                }
            }
            }
        }

        // Elapsed / duration scrubber bar with drag-to-seek & timestamps
        Item {
            id: npScrub
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            visible: pop.npScrubVisible
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 14
            y: 70
            height: 32

            readonly property real posSecs: (pop.npTickRev, pop.player ? Math.max(0, pop.player.position ?? 0) : 0)
            readonly property real lenSecs: (pop.player && (pop.player.length ?? 0) > 0) ? pop.player.length : 0
            readonly property real frac: lenSecs > 0 ? Math.max(0, Math.min(1, posSecs / lenSecs)) : 0
            function seekAt(px) {
                if (!pop.player || !pop.player.canSeek || lenSecs <= 0 || width <= 0) return;
                pop.player.position = Math.max(0, Math.min(1, px / width)) * lenSecs;
                pop.npTickRev += 1;
            }

            Rectangle {
                y: 6
                width: parent.width
                height: 4
                radius: 2
                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.14)
                Rectangle {
                    width: parent.width * npScrub.frac
                    height: parent.height
                    radius: 2
                    color: pop.ink
                }
                Rectangle {
                    visible: npScrubMouse.containsMouse || npScrubMouse.pressed
                    x: Math.max(0, Math.min(parent.width - width, npScrub.frac * parent.width - width / 2))
                    anchors.verticalCenter: parent.verticalCenter
                    width: 10
                    height: 10
                    radius: 5
                    color: pop.ink
                }
            }
            Label {
                x: 0
                y: 16
                text: pop.formatTrackTime(npScrub.posSecs)
                font.pixelSize: 10
                font.features: ({ tnum: 1 })
                color: pop.subInk
            }
            Label {
                id: remTimeLabel
                anchors.right: parent.right
                y: 16
                text: pop.showTotalTime ? pop.formatTrackTime(npScrub.lenSecs) : ("-" + pop.formatTrackTime(Math.max(0, npScrub.lenSecs - npScrub.posSecs)))
                font.pixelSize: 10
                font.features: ({ "tnum": 1 })
                color: pop.subInk
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: pop.showTotalTime = !pop.showTotalTime
                }
            }
            MouseArea {
                id: npScrubMouse
                anchors.left: parent.left
                anchors.right: parent.right
                y: 0
                height: 16
                hoverEnabled: true
                enabled: pop.player?.canSeek ?? false
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onPressed: mouse => npScrub.seekAt(mouse.x)
                onPositionChanged: mouse => { if (pressed) npScrub.seekAt(mouse.x); }
            }
        }

        // Source switcher pills when multiple media players are running (hidden at 0–1 players).
        Row {
            visible: pop.npMultiPlayer
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 14
            y: pop.npScrubVisible ? 108 : 72
            spacing: 6

            Repeater {
                model: pop.players
                Rectangle {
                    id: pChip
                    required property var modelData
                    required property int index
                    readonly property bool active: modelData === pop.player
                    height: 22
                    width: Math.min(110, chipLbl.implicitWidth + 16)
                    radius: 11
                    color: active
                        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.14))
                        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06))

                    Label {
                        id: chipLbl
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, 94)
                        elide: Text.ElideRight
                        text: pChip.modelData.identity || Tr.fmt("Player %1", pChip.index + 1)
                        font.pixelSize: 11
                        font.weight: pChip.active ? Font.DemiBold : Font.Normal
                        color: pop.ink
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pop.playerIndex = pChip.index
                    }
                }
            }
        }
    }

    // Inline macOS 27.3 Liquid Glass switch (36×16 track with 20×13 oblong capsule knob,
    // matching settings/qml/Switch.qml and live macOS 27.3 Control Center popovers).
    component PillSwitch: Item {
        id: sw
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 36
        height: 16
        activeFocusOnTab: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: sw.label || pop.heading
        Accessible.checked: sw.checked
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                sw.toggled();
                event.accepted = true;
            }
        }
        Rectangle {
            visible: sw.activeFocus && sw.focusReason === Qt.TabFocusReason
            anchors.fill: parent
            anchors.margins: -2.5
            radius: height / 2
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }

        Rectangle {
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            anchors.fill: parent
            radius: height / 2
            color: sw.checked ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.16))
            Behavior on color { ColorAnimation { duration: Settings.reduceMotion ? 0 : 130 } }

            Rectangle {
                visible: Theme.differentiateWithoutColor && sw.checked
                anchors.left: parent.left
                anchors.leftMargin: 6.5
                anchors.verticalCenter: parent.verticalCenter
                width: 1.5
                height: 6
                radius: 0.75
                color: Qt.rgba(1, 1, 1, 0.92)
            }
            Rectangle {
                visible: Theme.differentiateWithoutColor && !sw.checked
                anchors.right: parent.right
                anchors.rightMargin: 4.5
                anchors.verticalCenter: parent.verticalCenter
                width: 5.5
                height: 5.5
                radius: 2.75
                color: "transparent"
                border.width: 1.2
                border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.62) : Qt.rgba(0, 0, 0, 0.45)
            }
        }
        Rectangle {
            width: 20
            height: 13
            radius: height / 2
            y: 1.5
            x: sw.checked ? parent.width - width - 1.5 : 1.5
            color: "#ffffff"
            Behavior on x { NumberAnimation { duration: Settings.reduceMotion ? 0 : 140; easing.type: Easing.OutCubic } }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: sw.toggled()
        }
    }

    Column {
        id: content
        visible: !pop.isNowPlaying
        x: 0
        y: 10
        width: parent.width
        spacing: 0

        // Header row: Bold title + Switch (Wi-Fi/BT) or Battery %
        Item {
            width: parent.width
            height: 22

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: pop.heading
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: pop.ink
            }
            PillSwitch {
                visible: pop.kind === "wifi" || pop.kind === "bluetooth" || pop.kind === "airdrop" || pop.kind === "hearing"
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                checked: pop.kind === "wifi" ? Networking.wifiEnabled
                    : pop.kind === "airdrop" ? Settings.airdrop !== "off"
                    : pop.kind === "hearing" ? Settings.bgSoundsEnabled
                    : (pop.btAdapter?.enabled ?? false)
                onToggled: {
                    if (pop.kind === "wifi") Networking.wifiEnabled = !Networking.wifiEnabled;
                    else if (pop.kind === "airdrop") Settings.airdrop = Settings.airdrop === "off" ? "contacts" : "off";
                    else if (pop.kind === "hearing") Settings.bgSoundsEnabled = !Settings.bgSoundsEnabled;
                    else if (pop.btAdapter) pop.btAdapter.enabled = !pop.btAdapter.enabled;
                }
            }
            Label {
                visible: pop.kind === "battery"
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                text: `${Math.round((pop.battery?.percentage ?? 1) * 100)}%`
                font.pixelSize: 13
                color: pop.subInk
            }
        }

        // Battery power source & live time remaining subtitle
        Item {
            visible: pop.kind === "battery"
            width: parent.width
            readonly property bool discharging: typeof UPowerDeviceState !== "undefined" && pop.battery?.state === UPowerDeviceState.Discharging
            readonly property string timeNote: discharging
                ? (pop.formatBatteryDuration(pop.battery?.timeToEmpty ?? 0) !== "" ? Tr.fmt("%1 Remaining", pop.formatBatteryDuration(pop.battery.timeToEmpty)) : "")
                : (pop.formatBatteryDuration(pop.battery?.timeToFull ?? 0) !== "" ? Tr.fmt("%1 Until Full", pop.formatBatteryDuration(pop.battery.timeToFull)) : "")
            height: visible ? (timeNote !== "" ? 38 : 22) : 0
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Label {
                    text: parent.parent.discharging ? Tr.t("Power Source: Battery") : Tr.t("Power Source: Power Adapter")
                    font.pixelSize: 12
                    color: pop.subInk
                }
                Label {
                    visible: parent.parent.timeNote !== ""
                    text: parent.parent.timeNote
                    font.pixelSize: 11
                    color: pop.subInk
                }
            }
        }

        // Live Sound volume slider row (exact macOS 26: speakerLow, 6pt track, white fill, 28×16 white capsule thumb, speakerHigh)
        Item {
            id: sliderWrap
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            visible: pop.kind === "sound"
            width: parent.width
            height: visible ? 28 : 0
            Accessible.role: Accessible.Slider
            Accessible.name: Tr.t("Sound Volume")

            property real fallbackValue: 0.48
            readonly property real value: pop.sink?.audio ? (pop.sink.audio.muted ? 0 : Math.min(1, pop.sink.audio.volume)) : fallbackValue
            function setVol(v) {
                const next = Math.max(0, Math.min(1, v));
                if (pop.sink?.audio) {
                    pop.sink.audio.muted = next <= 0.001;
                    pop.sink.audio.volume = next;
                } else {
                    fallbackValue = next;
                }
            }

            Icon {
                x: 13
                anchors.verticalCenter: parent.verticalCenter
                name: (pop.sink?.audio?.muted || sliderWrap.value <= 0.001) ? "speakerOff" : "speakerLow"
                size: 21
                color: pop.ink
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (pop.sink?.audio)
                            pop.sink.audio.muted = !pop.sink.audio.muted;
                    }
                }
            }
            Item {
                id: trackBox
                x: 34.5
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 74.5
                height: 24

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.14)
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(11, sliderWrap.value * parent.width)
                    height: 6
                    radius: 3
                    color: "#ffffff"
                }
                // macOS 26 21×16 white capsule slider thumb
                Rectangle {
                    x: Math.max(0, Math.min(parent.width - width, sliderWrap.value * parent.width - width / 2))
                    anchors.verticalCenter: parent.verticalCenter
                    width: 21
                    height: 16
                    radius: 8
                    color: "#ffffff"
                    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
                    border.color: (Theme.increaseContrast || Theme.showBorders) ? Qt.rgba(0, 0, 0, 0.45) : Qt.rgba(0, 0, 0, 0.14)
                }
                MouseArea {
                    anchors.fill: parent
                    onPressed: mouse => sliderWrap.setVol(mouse.x / Math.max(1, width))
                    onPositionChanged: mouse => { if (pressed) sliderWrap.setVol(mouse.x / Math.max(1, width)); }
                    onReleased: {
                        if (pop.sink?.audio && !pop.sink.audio.muted && pop.sink.audio.volume > 0.001)
                            Session.sound("audio-volume-change");
                    }
                    onWheel: wheel => {
                        const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
                        if (dy === 0) return;
                        sliderWrap.setVol(sliderWrap.value + (dy > 0 ? 0.05 : -0.05));
                        wheel.accepted = true;
                    }
                }
            }
            Icon {
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                name: "speakerHigh"
                size: 22
                color: pop.ink
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        sliderWrap.setVol(sliderWrap.value + 0.1);
                        Session.sound("audio-volume-change");
                    }
                }
            }
        }

        // Live Display brightness slider row (macOS 27 Display Menu Bar popover)
        Item {
            id: displaySliderWrap
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            visible: pop.kind === "display"
            width: parent.width
            height: visible ? 28 : 0
            Accessible.role: Accessible.Slider
            Accessible.name: Tr.t("Display Brightness")

            readonly property real value: Brightness.available ? Brightness.value : 0.75
            function setBright(v) {
                if (Brightness.available)
                    Brightness.set(Math.max(0.05, Math.min(1, v)));
            }

            Icon {
                x: 13
                anchors.verticalCenter: parent.verticalCenter
                name: "sunMin"
                size: 18
                color: pop.ink
                opacity: Brightness.available ? 0.85 : 0.4
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    enabled: !!Brightness.available
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: displaySliderWrap.setBright(displaySliderWrap.value - 0.1)
                }
            }
            Item {
                x: 34.5
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 74.5
                height: 24
                opacity: Brightness.available ? 1 : 0.45

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.14)
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(11, displaySliderWrap.value * parent.width)
                    height: 6
                    radius: 3
                    color: "#ffffff"
                }
                Rectangle {
                    x: Math.max(0, Math.min(parent.width - width, displaySliderWrap.value * parent.width - width / 2))
                    anchors.verticalCenter: parent.verticalCenter
                    width: 21
                    height: 16
                    radius: 8
                    color: "#ffffff"
                    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
                    border.color: (Theme.increaseContrast || Theme.showBorders) ? Qt.rgba(0, 0, 0, 0.45) : Qt.rgba(0, 0, 0, 0.14)
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: !!Brightness.available
                    onPressed: mouse => displaySliderWrap.setBright(mouse.x / Math.max(1, width))
                    onPositionChanged: mouse => { if (pressed) displaySliderWrap.setBright(mouse.x / Math.max(1, width)); }
                    onWheel: wheel => {
                        const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
                        if (dy === 0) return;
                        displaySliderWrap.setBright(displaySliderWrap.value + (dy > 0 ? 0.05 : -0.05));
                        wheel.accepted = true;
                    }
                }
            }
            Icon {
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                name: "sunMax"
                size: 19
                color: pop.ink
                opacity: Brightness.available ? 0.95 : 0.4
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    enabled: !!Brightness.available
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: displaySliderWrap.setBright(displaySliderWrap.value + 0.1)
                }
            }
        }

        // Live Background Sounds volume slider row (macOS 27 Hearing popover)
        Item {
            id: hearingSliderWrap
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            visible: pop.kind === "hearing"
            width: parent.width
            height: visible ? 28 : 0
            Accessible.role: Accessible.Slider
            Accessible.name: Tr.t("Background Sounds Volume")

            readonly property real value: Math.max(0, Math.min(1, Settings.bgSoundVolume))
            function setBgVol(v) {
                Settings.bgSoundVolume = Math.max(0, Math.min(1, v));
            }

            Icon {
                x: 13
                anchors.verticalCenter: parent.verticalCenter
                name: hearingSliderWrap.value <= 0.01 ? "speakerOff" : "speakerLow"
                size: 21
                color: pop.ink
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    cursorShape: Qt.PointingHandCursor
                    onClicked: hearingSliderWrap.setBgVol(Math.max(0, hearingSliderWrap.value - 0.1))
                }
            }
            Item {
                x: 34.5
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 74.5
                height: 24

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.14)
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(11, hearingSliderWrap.value * parent.width)
                    height: 6
                    radius: 3
                    color: "#ffffff"
                }
                Rectangle {
                    x: Math.max(0, Math.min(parent.width - width, hearingSliderWrap.value * parent.width - width / 2))
                    anchors.verticalCenter: parent.verticalCenter
                    width: 21
                    height: 16
                    radius: 8
                    color: "#ffffff"
                    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
                    border.color: (Theme.increaseContrast || Theme.showBorders) ? Qt.rgba(0, 0, 0, 0.45) : Qt.rgba(0, 0, 0, 0.14)
                }
                MouseArea {
                    anchors.fill: parent
                    onPressed: mouse => hearingSliderWrap.setBgVol(mouse.x / Math.max(1, width))
                    onPositionChanged: mouse => { if (pressed) hearingSliderWrap.setBgVol(mouse.x / Math.max(1, width)); }
                    onWheel: wheel => {
                        const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
                        if (dy === 0) return;
                        hearingSliderWrap.setBgVol(hearingSliderWrap.value + (dy > 0 ? 0.05 : -0.05));
                        wheel.accepted = true;
                    }
                }
            }
            Icon {
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                name: "speakerHigh"
                size: 22
                color: pop.ink
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    cursorShape: Qt.PointingHandCursor
                    onClicked: hearingSliderWrap.setBgVol(hearingSliderWrap.value + 0.1)
                }
            }
        }

        // Top hairline divider
        Item {
            visible: pop.rows.length > 0 || pop.sectionHeading !== ""
            width: parent.width
            height: visible ? 9 : 0
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                height: 0.5
                color: pop.ruleColor
            }
        }

        // Section heading ("Output", "Known Networks", "Devices")
        Item {
            visible: pop.sectionHeading !== "" && pop.rows.length > 0
            width: parent.width
            height: visible ? 24 : 0
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 2
                text: pop.sectionHeading
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: pop.subInk
            }
        }

        // Device / Network / Focus rows (32 pt pitch, 26×26 white/blue active disc)
        Repeater {
            model: pop.rows

            Item {
                id: rowItem
                required property int index
                required property var modelData
                width: content.width
                height: 32

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    y: 1
                    height: parent.height - 2
                    radius: 10
                    color: (rowMouse.containsMouse || pop.selectedIndex === rowItem.index) ? pop.hoverFill : "transparent"
                }

                // 26×26 circular badge: solid accent disc + white glyph when active (macOS 27.3)
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26
                    height: 26
                    radius: 13
                    color: rowItem.modelData.active ? Theme.accent.bg : pop.offDisc

                    Icon {
                        anchors.centerIn: parent
                        name: rowItem.modelData.icon || "speakerHigh"
                        size: 15
                        color: rowItem.modelData.active ? "#ffffff" : pop.ink
                    }
                }

                Label {
                    anchors {
                        left: parent.left; leftMargin: 48
                        right: parent.right; rightMargin: rowItem.modelData.detail === "lock" ? 32 : (rowItem.modelData.detail !== "" ? 92 : 14)
                        verticalCenter: parent.verticalCenter
                    }
                    horizontalAlignment: Text.AlignLeft
                    text: rowItem.modelData.label
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    color: pop.ink
                }

                Icon {
                    visible: rowItem.modelData.detail === "lock"
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    name: "lock"
                    size: 13
                    color: pop.subInk
                }

                Label {
                    visible: rowItem.modelData.detail !== "" && rowItem.modelData.detail !== "lock"
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    text: rowItem.modelData.detail
                    font.pixelSize: 11
                    color: pop.subInk
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: pop.selectedIndex = rowItem.index
                    onExited: if (pop.selectedIndex === rowItem.index) pop.selectedIndex = -1
                    onClicked: {
                        if (rowItem.modelData.action) rowItem.modelData.action();
                    }
                }
            }
        }

        // Sound Input section (microphones)
        Item {
            visible: pop.inputRows.length > 0
            width: parent.width
            height: visible ? 9 : 0
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                height: 0.5
                color: pop.ruleColor
            }
        }
        Item {
            visible: pop.inputRows.length > 0
            width: parent.width
            height: visible ? 24 : 0
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 2
                text: Tr.t("Input")
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: pop.subInk
            }
        }
        Repeater {
            model: pop.inputRows

            Item {
                id: inRowItem
                required property int index
                required property var modelData
                readonly property int flatIndex: pop.rows.length + index
                width: content.width
                height: 32

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    y: 1
                    height: parent.height - 2
                    radius: 10
                    color: (inRowMouse.containsMouse || pop.selectedIndex === inRowItem.flatIndex) ? pop.hoverFill : "transparent"
                }
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26
                    height: 26
                    radius: 13
                    color: inRowItem.modelData.active ? Theme.accent.bg : pop.offDisc

                    Icon {
                        anchors.centerIn: parent
                        name: inRowItem.modelData.icon || "mic"
                        size: 15
                        color: inRowItem.modelData.active ? "#ffffff" : pop.ink
                    }
                }
                Label {
                    anchors {
                        left: parent.left; leftMargin: 48
                        right: parent.right; rightMargin: 14
                        verticalCenter: parent.verticalCenter
                    }
                    horizontalAlignment: Text.AlignLeft
                    text: inRowItem.modelData.label
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    color: pop.ink
                }
                MouseArea {
                    id: inRowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: pop.selectedIndex = inRowItem.flatIndex
                    onExited: if (pop.selectedIndex === inRowItem.flatIndex) pop.selectedIndex = -1
                    onClicked: {
                        if (inRowItem.modelData.action) inRowItem.modelData.action();
                    }
                }
            }
        }

        // Bluetooth Nearby Devices section (discovered unpaired devices)
        Item {
            visible: pop.nearbyRows.length > 0
            width: parent.width
            height: visible ? 9 : 0
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                height: 0.5
                color: pop.ruleColor
            }
        }
        Item {
            visible: pop.nearbyRows.length > 0
            width: parent.width
            height: visible ? 24 : 0
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 2
                text: Tr.t("Nearby Devices")
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: pop.subInk
            }
        }
        Repeater {
            model: pop.nearbyRows

            Item {
                id: nearRowItem
                required property int index
                required property var modelData
                readonly property int flatIndex: pop.rows.length + pop.inputRows.length + index
                width: content.width
                height: 32

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    y: 1
                    height: parent.height - 2
                    radius: 10
                    color: (nearRowMouse.containsMouse || pop.selectedIndex === nearRowItem.flatIndex) ? pop.hoverFill : "transparent"
                }
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26
                    height: 26
                    radius: 13
                    color: pop.offDisc

                    Icon {
                        anchors.centerIn: parent
                        name: nearRowItem.modelData.icon || "bluetooth"
                        size: 15
                        color: pop.ink
                    }
                }
                Label {
                    anchors {
                        left: parent.left; leftMargin: 48
                        right: parent.right; rightMargin: 52
                        verticalCenter: parent.verticalCenter
                    }
                    horizontalAlignment: Text.AlignLeft
                    text: nearRowItem.modelData.label
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    color: pop.ink
                }
                Label {
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    text: nearRowItem.modelData.detail
                    font.pixelSize: 11
                    color: pop.subInk
                }
                MouseArea {
                    id: nearRowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: pop.selectedIndex = nearRowItem.flatIndex
                    onExited: if (pop.selectedIndex === nearRowItem.flatIndex) pop.selectedIndex = -1
                    onClicked: {
                        if (nearRowItem.modelData.action) nearRowItem.modelData.action();
                    }
                }
            }
        }

        // macOS Battery popover "Using Significant Energy" live app section
        Item {
            id: energyWrap
            visible: pop.kind === "battery" && pop.demoItems === null
            width: parent.width
            height: visible ? energyCol.implicitHeight + 12 : 0

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 4
                height: 0.5
                color: pop.ruleColor
            }
            Column {
                id: energyCol
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.right: parent.right
                anchors.rightMargin: 6
                y: 10
                spacing: 2

                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    text: pop.energyApps.length > 0 ? Tr.t("Using Significant Energy") : Tr.t("No Apps Using Significant Energy")
                    font.pixelSize: 11
                    font.weight: pop.energyApps.length > 0 ? Font.DemiBold : Font.Normal
                    color: pop.subInk
                }
                Repeater {
                    model: pop.energyApps
                    Item {
                        id: eRow
                        required property var modelData
                        width: energyCol.width
                        height: 24

                        Rectangle {
                            anchors.fill: parent
                            radius: 7
                            color: eMa.containsMouse ? pop.hoverFill : "transparent"
                        }
                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.right: parent.right
                            anchors.rightMargin: 46
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                            text: Tr.t(eRow.modelData.name || "Unknown Process")
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: pop.ink
                        }
                        Label {
                            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                            text: Tr.fmt("%1% CPU", eRow.modelData.cpu ?? 0)
                            font.pixelSize: 11
                            font.features: ({ "tnum": 1 })
                            color: pop.subInk
                        }
                        MouseArea {
                            id: eMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Popups.close();
                                Session.run(["ambrosia-activity-monitor"]);
                            }
                        }
                    }
                }
            }
        }

        // macOS Option-held live technical diagnostics (Wi-Fi IP/Signal, Battery Condition/Watts, Bluetooth Address)
        Item {
            id: diagWrap
            readonly property var lines: {
                if (!Popups.optionHeld) return [];
                const out = [];
                if (pop.kind === "wifi") {
                    if (pop.wifiIface !== "") out.push({ label: Tr.t("Interface"), value: pop.wifiIface, copy: pop.wifiIface });
                    if (pop.wifiIp !== "") out.push({ label: Tr.t("IP Address"), value: pop.wifiIp, copy: pop.wifiIp });
                    const activeNet = pop.wifiDevice ? (pop.wifiDevice.networks?.values ?? []).find(n => n && n.connected) : null;
                    if (activeNet && typeof activeNet.signalStrength === "number")
                        out.push({ label: Tr.t("Signal"), value: Math.round(activeNet.signalStrength * 100) + "%", copy: "" });
                } else if (pop.kind === "battery" && pop.battery) {
                    const hp = typeof pop.battery.healthPercentage === "number" ? pop.battery.healthPercentage : 0;
                    if (hp > 0) {
                        out.push({ label: Tr.t("Condition"), value: hp >= 80 ? Tr.t("Normal") : Tr.t("Service Recommended"), copy: "" });
                        out.push({ label: Tr.t("Maximum Capacity"), value: Math.round(hp) + "%", copy: "" });
                    }
                    const rate = typeof pop.battery.changeRate === "number" ? pop.battery.changeRate : 0;
                    if (rate > 0.05)
                        out.push({ label: Tr.t("Power Draw"), value: rate.toFixed(1) + " W", copy: "" });
                } else if (pop.kind === "bluetooth" && pop.btAdapter) {
                    if (pop.btAdapter.address)
                        out.push({ label: Tr.t("Address"), value: pop.btAdapter.address, copy: pop.btAdapter.address });
                    out.push({ label: Tr.t("Discoverable"), value: pop.btAdapter.discoverable ? Tr.t("On") : Tr.t("Off"), copy: "" });
                }
                return out;
            }
            visible: lines.length > 0
            width: parent.width
            height: visible ? diagCol.implicitHeight + 12 : 0

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 4
                height: 0.5
                color: pop.ruleColor
            }
            Column {
                id: diagCol
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 10
                spacing: 2
                Repeater {
                    model: diagWrap.lines
                    Item {
                        required property var modelData
                        width: diagCol.width
                        height: 17
                        Label {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label
                            font.pixelSize: 11
                            color: pop.subInk
                        }
                        Label {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.value
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            color: pop.ink
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: modelData.copy !== ""
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: Session.copyText(modelData.copy)
                        }
                    }
                }
            }
        }

        // Bottom hairline divider before Settings row
        Item {
            width: parent.width
            height: 8
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                height: 0.5
                color: pop.ruleColor
            }
        }

        // Settings footer row ("Sound Settings…", "Wi-Fi Settings…", etc.)
        Item {
            readonly property int footerIndex: pop.rows.length + pop.inputRows.length + pop.nearbyRows.length
            width: parent.width
            height: 24

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.right: parent.right
                anchors.rightMargin: 6
                y: 0
                height: parent.height
                radius: 8
                color: (setMouse.containsMouse || pop.selectedIndex === parent.footerIndex) ? pop.hoverFill : "transparent"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: pop.settingsText
                font.pixelSize: 13
                font.weight: Font.Medium
                color: pop.ink
            }
            MouseArea {
                id: setMouse
                anchors.fill: parent
                hoverEnabled: true
                onEntered: pop.selectedIndex = parent.footerIndex
                onExited: if (pop.selectedIndex === parent.footerIndex) pop.selectedIndex = -1
                onClicked: {
                    Popups.close();
                    Session.settings(pop.settingsPage);
                }
            }
        }
    }
}
