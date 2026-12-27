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
    property int probeSeq: 0
    property int pendingSeq: 0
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
        if (!enabled || !s || s.length > 65536) {
            pendingText = "";
            pendingSeq = 0;
            hintProbe.running = false;
            return;
        }
        if (suppressedText !== "" && s === suppressedText) {
            suppressedText = "";
            pendingText = "";
            pendingSeq = 0;
            hintProbe.running = false;
            return;
        }
        if (ClipHist.isSensitiveClip(s)) {
            pendingText = "";
            pendingSeq = 0;
            hintProbe.running = false;
            return;
        }
        // Advance sequence before stopping any prior probe so a late onStreamFinished
        // from the aborted probe can never match pendingSeq or clobber pendingText.
        probeSeq += 1;
        const seq = probeSeq;
        pendingSeq = seq;
        pendingText = s;
        hintProbe.running = false;
        hintProbe.command = ["sh", "-c", ClipHist.CLIPBOARD_PROBE_SCRIPT, "sh", String(seq)];
        hintProbe.running = true;
    }

    function clear() {
        probeSeq += 1;
        pendingSeq = 0;
        pendingText = "";
        hintProbe.running = false;
        entries = [];
    }

    property Process hintProbe: Process {
        command: ["sh", "-c", ClipHist.CLIPBOARD_PROBE_SCRIPT, "sh", "0"]
        stdout: StdioCollector {
            onStreamFinished: {
                const expectedSeq = history.pendingSeq;
                if (expectedSeq <= 0 || !history.enabled)
                    return;
                const parsed = ClipHist.parseSafeProbeOutput(this.text, expectedSeq);
                // Ignore output from an earlier/aborted probe without disturbing the active one.
                if (parsed.seq !== expectedSeq)
                    return;
                const candidate = history.pendingText;
                history.pendingSeq = 0;
                history.pendingText = "";
                // Fail closed: require exact OK:<seq>\n<text> AND confirm the probed text
                // matches both the clip that triggered the probe and the current clipboard.
                if (!parsed.ok || !candidate)
                    return;
                if (parsed.text !== candidate)
                    return;
                if (String(Quickshell.clipboardText ?? "") !== candidate)
                    return;
                history.record(parsed.text);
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
