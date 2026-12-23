import Quickshell
import Quickshell.Io
import QtQuick

// Live Accessibility ▸ Audio ▸ Background Sounds controller.
// Runs a lightweight procedural ambient PCM synthesizer piped into PipeWire
// (pw-play / paplay fallback) only while Settings.bgSoundsEnabled is true.
Scope {
    id: bg

    readonly property bool want: Settings.bgSoundsEnabled
    readonly property string kind: Settings.bgSoundKind || "Rain"
    readonly property real volume: Math.max(0, Math.min(1, Settings.bgSoundVolume))

    onWantChanged: {
        if (want)
            restartSoon.restart();
        else {
            restartSoon.stop();
            player.running = false;
        }
    }
    onKindChanged: if (want) restartSoon.restart()
    onVolumeChanged: if (want) restartSoon.restart()

    Component.onCompleted: {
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

    Process {
        id: player
        command: [
            "sh", "-c",
            'script="$1"; kind="$2"; vol="$3"; '
            + 'if command -v pw-play >/dev/null 2>&1; then '
            + '  exec python3 "$script" --kind "$kind" --volume "$vol" | exec pw-play --media-name "Ambrosia Background Sounds" --raw --rate 24000 --channels 2 --format s16 -; '
            + 'elif command -v paplay >/dev/null 2>&1; then '
            + '  exec python3 "$script" --kind "$kind" --volume "$vol" | exec paplay --client-name="Ambrosia Background Sounds" --raw --rate=24000 --channels=2 --format=s16le -; '
            + 'fi',
            "sh",
            Quickshell.shellDir + "/bg_sounds.py",
            bg.kind,
            String(bg.volume.toFixed(3))
        ]
    }
}
