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

    function cleanupPaths(paths) {
        if (!paths || paths.length === 0) return;
        const safe = paths.filter(p => typeof p === "string" && p.includes("/ambrosia-clip/"));
        if (safe.length === 0) return;
        Quickshell.execDetached(["rm", "-f", "--"].concat(safe));
    }

    function decodeBase64Utf8(b64) {
        return ClipHist.decodeBase64Utf8(b64);
    }

    function record(text) {
        if (!enabled || !text || String(text).length > 65536)
            return;
        if (suppressedText !== "" && String(text) === suppressedText) {
            suppressedText = "";
            return;
        }
        const prev = entries;
        const next = ClipHist.pushClip(entries, text, Date.now(), { maxAgeMs: maxAgeMs });
        const evicted = prev.filter(e => e && e.imagePath && !next.includes(e)).map(e => e.imagePath);
        entries = next;
        cleanupPaths(evicted);
    }

    function recordRich(item) {
        if (!enabled || !item)
            return;
        const res = ClipHist.pushRichClip(entries, item, Date.now(), { maxAgeMs: maxAgeMs });
        entries = res.entries;
        cleanupPaths(res.evictedPaths);
    }

    function restoreClip(clip) {
        if (!clip) return;
        if (clip.kind === "Image" && clip.imagePath) {
            const mime = clip.mime || "image/png";
            Quickshell.execDetached(["sh", "-c", 'wl-copy --type "$1" < "$2" 2>/dev/null', "sh", mime, clip.imagePath]);
            recordRich({ kind: "Image", imagePath: clip.imagePath, mime: mime, byteSize: Number(clip.byteSize || 0) });
        } else if (clip.kind === "Files" && clip.text) {
            Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | wl-copy --type text/uri-list 2>/dev/null', "sh", clip.text]);
            recordRich({ kind: "Files", text: clip.text });
        } else if (clip.text) {
            Session.copyText(clip.text);
            record(clip.text);
        }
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
        const oldPaths = (entries || []).filter(e => e && e.imagePath).map(e => e.imagePath);
        entries = [];
        cleanupPaths(oldPaths);
    }

    // Event-driven Wayland clipboard watcher (wl-paste --watch): captures text, Korean,
    // files (text/uri-list), and images (png/jpeg/webp) even when shell lacks focus,
    // strictly skipping x-kde-passwordManagerHint secrets. Zero polling when idle.
    property Process waylandWatch: Process {
        running: history.enabled
        command: ["sh", "-c", 'command -v wl-paste >/dev/null 2>&1 || exit 0; exec wl-paste --watch sh -c "$1"', "sh", ClipHist.CLIPBOARD_WATCH_HELPER]
        stdout: SplitParser {
            onRead: line => {
                if (!history.enabled || !line) return;
                const parts = String(line).split("\t");
                const kind = parts[0];
                if (kind === "TEXT" && parts.length >= 2) {
                    const txt = history.decodeBase64Utf8(parts[1]);
                    if (txt && !ClipHist.isSensitiveClip(txt))
                        history.record(txt);
                } else if (kind === "FILES" && parts.length >= 2) {
                    const raw = history.decodeBase64Utf8(parts[1]);
                    if (raw)
                        history.recordRich({ kind: "Files", text: raw });
                } else if (kind === "IMAGE" && parts.length >= 4) {
                    history.recordRich({
                        kind: "Image",
                        mime: parts[1],
                        byteSize: Number(parts[2] || 0),
                        imagePath: parts.slice(3).join("\t"),
                    });
                }
            }
        }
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
