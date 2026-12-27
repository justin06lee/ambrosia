pragma Singleton
import Quickshell
import QtQuick
import "clipboard_history.mjs" as ClipHist

// Session-scoped rolling clipboard history (8-hour retention, max 25 clips)
// for macOS 27 Spotlight Clipboard search. Pauses and hides when disabled in
// System Settings › Spotlight › Clipboard.
QtObject {
    id: history

    property var entries: []
    property string suppressedText: ""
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

    function clear() {
        entries = [];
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
            history.record(Quickshell.clipboardText);
        }
    }

    Component.onCompleted: {
        lastClearMark = Number(Settings.searchClipboardClearedAt || 0);
        if (Quickshell.clipboardText)
            record(Quickshell.clipboardText);
    }
}
