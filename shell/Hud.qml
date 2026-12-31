import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import QtQuick
import Ambrosia

// What the volume and brightness keys show: a capsule under the menu bar's
// right end, where the control center opens, gone again a moment after the
// last press.
//
// The keys are Plasma's to handle (plasma-pa's kded module for sound,
// PowerDevil for the display); each then tells plasmashell's
// org.kde.osdService what to show. plasmashell doesn't run here, so nobody
// answers: this listens for those calls on the bus instead (a monitor sees
// a call whether or not anyone takes it) and shows what they say. Nothing is
// shown for a change the keys didn't make, as on a Mac.
Scope {
    id: hud

    property string glyph: "speaker"
    property string kind: "volume"
    property real level: 0
    property string text: ""
    property bool up: false
    property bool scrubbing: false
    property double lastPopMs: 0
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [hud.sink, hud.source].filter(Boolean) }

    Connections {
        target: InputSources
        function onSwitched(badge, longName) {
            if (InputSources.multiple)
                hud.show("globe", 0, badge + "  " + longName, "text");
        }
    }

    function popVolume() {
        const now = Date.now();
        if (now - lastPopMs >= 90) {
            lastPopMs = now;
            Session.sound("audio-volume-change");
        }
    }

    function show(glyph, level, text, kind) {
        // With the control center open its own sliders move; that is enough.
        if (Popups.kind === "controlCenter") return;
        hud.glyph = glyph;
        hud.level = level;
        hud.text = text;
        hud.kind = kind ?? (text !== "" ? "text" : "volume");
        hud.up = true;
        if (!hud.scrubbing)
            linger.restart();
    }

    function applyLevel(v, silent) {
        const num = Number(v);
        if (!Number.isFinite(num)) return;
        const clamped = Math.max(0, Math.min(1, num));
        hud.level = clamped;
        if (hud.kind === "volume") {
            hud.glyph = clamped > 0.001 ? "speaker" : "speakerOff";
            if (hud.sink?.audio) {
                hud.sink.audio.muted = clamped <= 0.001;
                hud.sink.audio.volume = clamped;
            }
            if (clamped > 0.001 && !silent)
                popVolume();
        } else if (hud.kind === "mic") {
            if (hud.source?.audio) {
                hud.source.audio.muted = clamped <= 0.001;
                hud.source.audio.volume = clamped;
            }
        } else if (hud.kind === "brightness" && Brightness.available) {
            Brightness.set(clamped);
        }
        linger.restart();
    }

    function openSettings() {
        hud.up = false;
        if (hud.kind === "brightness") Session.settings("displays");
        else if (hud.kind === "volume" || hud.kind === "mic") Session.settings("sound");
    }

    function toggleMute() {
        if (hud.kind === "mic" && hud.source?.audio) {
            hud.source.audio.muted = !hud.source.audio.muted;
            hud.level = hud.source.audio.muted ? 0 : Math.max(0, Math.min(1, hud.source.audio.volume));
            linger.restart();
            return;
        }
        if (hud.kind !== "volume" || !hud.sink?.audio)
            return;
        hud.sink.audio.muted = !hud.sink.audio.muted;
        hud.glyph = hud.sink.audio.muted ? "speakerOff" : "speaker";
        hud.level = hud.sink.audio.muted ? 0 : Math.max(0, Math.min(1, hud.sink.audio.volume));
        linger.restart();
    }

    // One line of JSON a call:
    // {"type":"method_call",…,"member":"volumeChanged","payload":{"type":"ii","data":[45,100]}}
    function heard(line) {
        if (!line || line.length > 65536) return;
        let call;
        try {
            call = JSON.parse(line);
        } catch (error) {
            return;
        }
        const said = call?.payload?.data ?? [];
        const clamp01 = v => {
            const n = Number(v);
            return Number.isFinite(n) ? Math.max(0, Math.min(1, n)) : 0;
        };
        switch (call?.member) {
        case "volumeChanged": {
            // Percent, and what counts as full (150 with "raise maximum volume").
            const v = Number(said[0]) || 0;
            const max = Number(said[1]) > 0 ? Number(said[1]) : 100;
            show(v > 0 ? "speaker" : "speakerOff", clamp01(v / max), "", "volume");
            if (v > 0)
                popVolume();
            break;
        }
        case "brightnessChanged":
        case "keyboardBrightnessChanged":
            show("sun", clamp01((Number(said[0]) || 0) / 100), "", "brightness");
            break;
        case "microphoneVolumeChanged": {
            const v = Number(said[0]) || 0;
            const max = Number(said[1]) > 0 ? Number(said[1]) : 100;
            show("mic", v > 0 ? clamp01(v / max) : 0, "", "mic");
            break;
        }
        case "kbdLayoutChanged":
            if (said[0]) show("globe", 0, String(said[0]), "text");
            break;
        case "powerProfileChanged": {
            const p = String(said[0] ?? "").toLowerCase();
            const label = p === "power-saver" ? Tr.t("Low Power Mode")
                : p === "performance" ? Tr.t("High Power Mode")
                : p === "balanced" ? Tr.t("Automatic Power")
                : String(said[0] ?? "");
            if (label) show("battery", 0, label, "text");
            break;
        }
        case "touchpadEnabledChanged":
            show("", 0, said[0] ? Tr.t("Trackpad Enabled") : Tr.t("Trackpad Disabled"), "text");
            break;
        case "showText":
            // An icon's name and a line: the output that sound moved to.
            if (said[1]) show("", 0, String(said[1]).slice(0, 120), "text");
            break;
        case "hide":
            if (!hud.scrubbing)
                hud.up = false;
            break;
        }
    }

    Process {
        id: listen
        running: true
        command: ["busctl", "--user", "monitor", "--json=short", "--match", "type='method_call',interface='org.kde.osdService'"]
        stdout: SplitParser {
            onRead: line => hud.heard(line)
        }
        // The bus went away under it (a session ending): try again later.
        onExited: again.start()
    }
    Timer {
        id: again
        interval: 5000
        onTriggered: listen.running = true
    }
    Timer {
        id: linger
        interval: Theme.choreography.hud.linger
        onTriggered: if (!hud.scrubbing) hud.up = false
    }

    // To look at it without the keys:
    //   quickshell ipc --path /usr/share/ambrosia/shell call hud -- show volume 45
    // (volume, brightness, or anything else as a line of text; the -- keeps
    // quickshell from reading "show" as its own `ipc show`).
    IpcHandler {
        target: "hud"

        function show(kind: string, percent: int): void {
            if (kind === "volume") hud.heard(JSON.stringify({ member: "volumeChanged", payload: { data: [percent, 100] } }));
            else if (kind === "brightness") hud.heard(JSON.stringify({ member: "brightnessChanged", payload: { data: [percent] } }));
            else hud.heard(JSON.stringify({ member: "showText", payload: { data: ["", kind] } }));
        }
    }

    // Made afresh when the first screen changes, as the Dock is.
    Variants {
        model: Quickshell.screens.slice(0, 1)

        PanelWindow {
            id: surface

            required property ShellScreen modelData

            screen: modelData
            visible: hud.up || panel.opacity > 0
            anchors { top: true; right: true }
            margins.top: (Settings.menuBarAutohide === "never" ? 0 : Settings.menuBarHeight) + 10
            // Room for the shadow on the left and below; 30pt right margin aligns with macOS 26 HUD.
            implicitWidth: Theme.size.hud.width + Theme.space.s8 + 30
            implicitHeight: Theme.size.hud.height + Theme.space.s8
            exclusionMode: ExclusionMode.Normal
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ambrosia-hud"
            // Accept pointer drags on the visible slider capsule; clicks outside pass through.
            mask: Region { item: hud.up && hud.kind !== "text" ? panel : nothing }
            BackgroundEffect.blurRegion: Region { item: panel.opacity > 0 ? panel : null; radius: Theme.size.hud.height / 2 }

            Item { id: nothing }

            HudPanel {
                id: panel
                anchors { top: parent.top; right: parent.right; rightMargin: 30 }
                glyph: hud.glyph
                level: hud.level
                text: hud.text
                opacity: hud.up ? 1 : 0
                onDraggingChanged: {
                    hud.scrubbing = dragging;
                    if (!dragging && hud.up)
                        linger.restart();
                }
                onScrubbed: (v, silent) => hud.applyLevel(v, silent)
                onIconClicked: altHeld => {
                    if (altHeld) hud.openSettings();
                    else hud.toggleMute();
                }
                onSettingsRequested: hud.openSettings()

                Behavior on opacity {
                    NumberAnimation {
                        duration: Settings.reduceMotion ? 0 : (hud.up ? Theme.choreography.hud.fadeIn : Theme.choreography.hud.fadeOut)
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: [...Theme.fade.curve, 1, 1]
                    }
                }
            }
        }
    }
}
