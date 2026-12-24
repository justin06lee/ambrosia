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
    readonly property int count: enabled ? entries.length : 0
    readonly property bool enabled: !(Settings.searchOff ?? []).includes("clipboard")
    onEnabledChanged: if (!enabled) clear()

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
        entries = ClipHist.pushClip(entries, text, Date.now());
    }

    function clear() {
        entries = [];
    }

    property Connections watcher: Connections {
        target: Quickshell
        function onClipboardTextChanged() {
            history.record(Quickshell.clipboardText);
        }
    }

    Component.onCompleted: {
        if (Quickshell.clipboardText)
            record(Quickshell.clipboardText);
    }
}
