pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "clipboard_history.mjs" as ClipHist

// Session-scoped rolling clipboard history (configurable 30m/8h/7d retention, max 25 clips)
// for macOS 27 Spotlight Clipboard search. Opt-in via System Settings › Spotlight › Clipboard.
// Because Quickshell.clipboardText exposes plain text only (no QMimeData), clipboard changes
// probe `wl-paste --list-types` for `x-kde-passwordManagerHint` before recording.
QtObject {
    id: history

    property var entries: []
    property string suppressedText: ""
    property string pendingText: ""
    property double lastClearMark: 0
    readonly property int count: enabled ? entries.length : 0
    readonly property bool enabled: Settings.searchClipboard && !(Settings.searchOff ?? []).includes("clipboard")
    readonly property double maxAgeMs: ClipHist.durationToMaxAgeMs(Settings.searchClipboardDuration)
    onEnabledChanged: if (!enabled) clear()
    onMaxAgeMsChanged: entries = ClipHist.pruneClips(entries, Date.now(), maxAgeMs)

    function ignoreOnce(text) {
        suppressedText = String(text ?? "");
    }

    function record(text) {
        if (!enabled || !text || String(text).length > 65536)
            return;
        if (suppressedText !== "" && String(text) === suppressedText) {
            suppressedText = "";
            return;
        }
        entries = ClipHist.pushClip(entries, text, Date.now(), { maxAgeMs: maxAgeMs });
    }

    function recordFromClipboard(text) {
        const s = String(text ?? "");
        if (!enabled || !s || s.length > 65536)
            return;
        if (suppressedText !== "" && s === suppressedText) {
            suppressedText = "";
            return;
        }
        if (ClipHist.isSensitiveClip(s))
            return;
        pendingText = s;
        hintProbe.running = false;
        hintProbe.running = true;
    }

    function clear() {
        pendingText = "";
        hintProbe.running = false;
        entries = [];
    }

    property Process hintProbe: Process {
        command: [
            "sh", "-c",
            'if ! command -v wl-paste >/dev/null 2>&1; then printf "NO_TOOL\\n"; exit 0; fi; '
            + 'types=$(wl-paste --list-types 2>/dev/null) || { printf "OK\\n"; exit 0; }; '
            + 'if printf "%s\\n" "$types" | grep -iq "^x-kde-passwordManagerHint$"; then '
            + '  val=$(wl-paste --no-newline --type x-kde-passwordManagerHint 2>/dev/null | tr "[:upper:]" "[:lower:]" | tr -d "[:space:]"); '
            + '  if [ -z "$val" ] || [ "$val" = "secret" ]; then printf "SECRET\\n"; exit 0; fi; '
            + 'fi; printf "OK\\n"'
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const candidate = history.pendingText;
                history.pendingText = "";
                if (!candidate || !history.enabled)
                    return;
                if (ClipHist.isSecretProbeOutput(this.text))
                    return;
                history.record(candidate);
            }
        }
    }

    property Connections settingsWatcher: Connections {
        target: Settings
        function onSearchClipboardClearedAtChanged() {
            const mark = Number(Settings.searchClipboardClearedAt || 0);
            if (mark > history.lastClearMark) {
                history.lastClearMark = mark;
                history.clear();
            }
        }
    }

    property Connections watcher: Connections {
        target: Quickshell
        function onClipboardTextChanged() {
            history.recordFromClipboard(Quickshell.clipboardText);
        }
    }

    Component.onCompleted: {
        lastClearMark = Number(Settings.searchClipboardClearedAt || 0);
        if (Quickshell.clipboardText)
            recordFromClipboard(Quickshell.clipboardText);
    }
}
