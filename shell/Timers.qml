pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "search_convert.mjs" as Convert

// Live countdown timer started from Spotlight (`timer 5m`, `timer 25m focus`),
// displayed in the Menu Bar while active, synced to ~/.config/ambrosia/timer-state.json
// for the Lock Screen Live Activity pill, and notifying on completion.
Singleton {
    id: timers

    property bool active: false
    property bool paused: false
    property int remainingSeconds: 0
    property int totalSeconds: 0
    property double endsAtMs: 0
    property string label: ""

    readonly property string formatted: Convert.formatCountdown(remainingSeconds)

    FileView {
        id: stateFile
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ambrosia/timer-state.json"
        printErrors: false
    }

    function persist() {
        const endsAt = (active && !paused) ? endsAtMs : 0;
        stateFile.setText(JSON.stringify({
            active: active,
            paused: paused,
            endsAt: endsAt,
            remainingSeconds: remainingSeconds,
            label: label,
        }) + "\n");
    }

    function start(seconds, title) {
        const secs = Math.max(1, Math.min(86400, Math.floor(Number(seconds) || 0)));
        totalSeconds = secs;
        remainingSeconds = secs;
        endsAtMs = Date.now() + secs * 1000;
        label = String(title || "").trim().slice(0, 120);
        paused = false;
        active = true;
        tick.restart();
        persist();
    }

    function togglePause() {
        if (!active) return;
        paused = !paused;
        if (!paused)
            endsAtMs = Date.now() + remainingSeconds * 1000;
        else
            endsAtMs = 0;
        persist();
    }

    function addMinute() {
        if (!active) return;
        remainingSeconds = Math.min(86400, remainingSeconds + 60);
        totalSeconds = Math.max(totalSeconds, remainingSeconds);
        if (!paused)
            endsAtMs = Date.now() + remainingSeconds * 1000;
        persist();
    }

    function cancel() {
        tick.stop();
        active = false;
        paused = false;
        remainingSeconds = 0;
        totalSeconds = 0;
        endsAtMs = 0;
        label = "";
        persist();
    }

    Timer {
        id: tick
        interval: 1000
        repeat: true
        running: timers.active && !timers.paused
        onTriggered: {
            const left = timers.endsAtMs > 0
                ? Math.ceil((timers.endsAtMs - Date.now()) / 1000)
                : (timers.remainingSeconds - 1);
            if (left > 0) {
                timers.remainingSeconds = Math.min(86400, left);
            } else {
                const doneLabel = timers.label;
                timers.cancel();
                Session.sound("complete");
                Quickshell.execDetached([
                    "notify-send",
                    "-a", "Clock",
                    "-i", "preferences-system-time",
                    "-u", "critical",
                    "--",
                    doneLabel !== "" ? ("Timer Done — " + doneLabel) : "Timer Done",
                    "Your countdown timer has finished."
                ]);
            }
        }
    }
}
