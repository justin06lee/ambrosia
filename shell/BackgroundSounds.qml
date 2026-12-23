import Quickshell
import Quickshell.Io
import QtQuick

// Live Accessibility ▸ Audio ▸ Background Sounds controller.
// Runs a lightweight procedural ambient PCM synthesizer piped into PipeWire
// (pw-play / paplay fallback) only while Settings.bgSoundsEnabled is true,
// applying Equalizer shaping, optional auto-stop Timer, and lock-screen auto-off.
Scope {
    id: bg

    readonly property bool want: Settings.bgSoundsEnabled
    readonly property string kind: {
        const k = String(Settings.bgSoundKind || "Rain").trim();
        return (k !== "" && !k.startsWith("-")) ? k : "Rain";
    }
    readonly property real volume: Math.max(0, Math.min(1, Number.isFinite(Settings.bgSoundVolume) ? Settings.bgSoundVolume : 0.5))
    readonly property string eq: {
        const e = String(Settings.bgSoundEq || "Off").trim();
        return (e !== "" && !e.startsWith("-")) ? e : "Off";
    }
    readonly property string timerLabel: Settings.bgSoundTimer || "Off"
    readonly property bool offWhenIdle: Settings.bgSoundOffWhenIdle

    function timerMs(label) {
        switch (String(label || "").toLowerCase()) {
        case "15 minutes": return 15 * 60 * 1000;
        case "30 minutes": return 30 * 60 * 1000;
        case "1 hour": return 60 * 60 * 1000;
        case "2 hours": return 120 * 60 * 1000;
        default: return 0;
        }
    }

    function syncStopTimer() {
        const ms = timerMs(timerLabel);
        if (want && ms > 0) {
            stopTimer.interval = ms;
            stopTimer.restart();
        } else {
            stopTimer.stop();
        }
    }

    onWantChanged: {
        syncStopTimer();
        if (want)
            restartSoon.restart();
        else {
            restartSoon.stop();
            player.running = false;
        }
    }
    onKindChanged: if (want) restartSoon.restart()
    onVolumeChanged: if (want) restartSoon.restart()
    onEqChanged: if (want) restartSoon.restart()
    onTimerLabelChanged: syncStopTimer()

    Component.onCompleted: {
        syncStopTimer();
        if (want)
            restartSoon.restart();
    }

    Timer {
        id: restartSoon
        interval: 220
        onTriggered: {
            player.running = false;
            if (bg.want)
                player.running = true;
        }
    }

    Timer {
        id: stopTimer
        repeat: false
        onTriggered: {
            if (Settings.bgSoundsEnabled)
                Settings.bgSoundsEnabled = false;
        }
    }

    // Check whether the screen is locked / screensaver active when offWhenIdle is enabled.
    Timer {
        interval: 15000
        repeat: true
        running: bg.want && bg.offWhenIdle
        onTriggered: {
            if (!lockProbe.running)
                lockProbe.running = true;
        }
    }

    Process {
        id: lockProbe
        command: ["sh", "-c", "qdbus6 org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.GetActive 2>/dev/null || qdbus org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.GetActive 2>/dev/null || echo false"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() === "true" && Settings.bgSoundsEnabled && bg.offWhenIdle)
                    Settings.bgSoundsEnabled = false;
            }
        }
    }

    Process {
        id: player
        command: [
            "python3",
            Quickshell.shellDir + "/bg_sounds.py",
            "--play",
            "--kind", bg.kind,
            "--volume", String(bg.volume.toFixed(3)),
            "--eq", bg.eq
        ]
    }
}
