pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Keyboard input sources from KWin's org.kde.keyboard D-Bus interface
// (/Layouts, org.kde.KeyboardLayouts). Mirrors macOS's Input Source menu bar
// indicator: hidden when only one layout is configured (unless pinned in
// Settings), and shows a crisp macOS-style badge + switcher menu when multiple
// layouts exist.
Singleton {
    id: sources

    // List of { index, shortName, variant, longName, badge }.
    property var layouts: []
    property int current: 0
    property bool initialized: false
    signal switched(string badge, string longName)
    readonly property bool multiple: layouts.length > 1
    readonly property var active: layouts[current] ?? layouts[0] ?? ({
        index: 0, shortName: "us", variant: "", longName: "English (US)", badge: "A"
    })
    readonly property bool isHangul: isKoreanLayout(active)

    function isKoreanLayout(layout) {
        if (!layout) return false;
        const s = String(layout.shortName || "").trim().toLowerCase();
        const l = String(layout.longName || "").trim().toLowerCase();
        return s === "kr" || l.includes("korean") || l.includes("hangul") || layout.badge === "한";
    }

    function syncImeMode() {
        const mode = isHangul ? "hangul" : "latin";
        Quickshell.execDetached(["/usr/lib/ambrosia/ambrosia-input", "mode", mode]);
    }

    onIsHangulChanged: syncImeMode()

    function badgeFor(shortName, longName) {
        const s = (shortName || "").trim().toLowerCase();
        const l = (longName || "").trim().toLowerCase();
        if (s === "kr" || l.includes("korean") || l.includes("hangul")) return "한";
        if (s === "jp" || l.includes("japanese")) return "あ";
        if (s === "cn" || s === "zh" || l.includes("chinese")) return "中";
        if (s === "us" || (s === "" && l.startsWith("english"))) return "A";
        if (s === "ru" || l.includes("russian")) return "RU";
        if (s === "gr" || l.includes("greek")) return "Ω";
        if (s === "ar" || l.includes("arabic")) return "ع";
        if (s !== "") return s.slice(0, 2).toUpperCase();
        const m = /\(([A-Za-z]{2})\)/.exec(longName || "");
        if (m) return m[1].toUpperCase();
        const clean = (longName || "A").replace(/[^A-Za-z]/g, "");
        return (clean.slice(0, 2) || "A").toUpperCase();
    }

    function refresh() {
        if (!fetchList.running) fetchList.running = true;
        if (!fetchCurrent.running) fetchCurrent.running = true;
    }

    function select(index) {
        const idx = Math.floor(Number(index));
        if (!Number.isInteger(idx) || idx < 0 || idx >= layouts.length) return;
        const changed = idx !== current;
        current = idx;
        syncImeMode();
        Quickshell.execDetached(["busctl", "--user", "call", "org.kde.keyboard", "/Layouts",
            "org.kde.KeyboardLayouts", "setLayout", "u", String(idx)]);
        if (changed && initialized && layouts[idx])
            switched(layouts[idx].badge, layouts[idx].longName);
    }

    function next() {
        if (layouts.length < 2) return;
        select((current + 1) % layouts.length);
    }

    function parseList(raw) {
        if (!raw || raw.length > 262144) return;
        let parsed;
        try { parsed = JSON.parse(raw); } catch (e) { return; }
        const outer = parsed?.data?.[0];
        if (!Array.isArray(outer)) return;
        const out = [];
        for (let i = 0; i < outer.length; i++) {
            const row = outer[i];
            if (!Array.isArray(row)) continue;
            const shortName = String(row[0] ?? "");
            const variant = String(row[1] ?? "");
            const longName = String(row[2] ?? shortName ?? "Keyboard");
            out.push({
                index: i,
                shortName: shortName,
                variant: variant,
                longName: longName,
                badge: badgeFor(shortName, longName),
            });
        }
        if (out.length > 0) layouts = out;
    }

    function parseCurrent(raw) {
        if (!raw || raw.length > 65536) return;
        let parsed;
        try { parsed = JSON.parse(raw); } catch (e) { return; }
        const val = parsed?.data?.[0];
        if (typeof val === "number" && Number.isInteger(val) && val >= 0) {
            const changed = initialized && val !== current;
            current = val;
            initialized = true;
            if (changed && layouts[val])
                switched(layouts[val].badge, layouts[val].longName);
        }
    }

    function heard(line) {
        if (!line || line.length > 65536) return;
        let call;
        try { call = JSON.parse(line); } catch (e) { return; }
        if (call?.member === "layoutChanged") {
            const idx = call?.payload?.data?.[0];
            if (typeof idx === "number" && Number.isInteger(idx) && idx >= 0) {
                const changed = initialized && idx !== current;
                current = idx;
                initialized = true;
                if (changed && layouts[idx])
                    switched(layouts[idx].badge, layouts[idx].longName);
            } else if (!fetchCurrent.running) {
                fetchCurrent.running = true;
            }
        } else if (call?.member === "layoutListChanged") {
            refresh();
        }
    }

    Component.onCompleted: {
        refresh();
        syncImeMode();
    }

    Process {
        id: fetchList
        command: ["busctl", "--user", "--json=short", "call", "org.kde.keyboard", "/Layouts",
            "org.kde.KeyboardLayouts", "getLayoutsList"]
        stdout: StdioCollector {
            onStreamFinished: sources.parseList(text)
        }
    }

    Process {
        id: fetchCurrent
        command: ["busctl", "--user", "--json=short", "call", "org.kde.keyboard", "/Layouts",
            "org.kde.KeyboardLayouts", "getLayout"]
        stdout: StdioCollector {
            onStreamFinished: sources.parseCurrent(text)
        }
    }

    Process {
        id: listen
        running: true
        command: ["busctl", "--user", "monitor", "--json=short",
            "--match", "type='signal',interface='org.kde.KeyboardLayouts'"]
        stdout: SplitParser {
            onRead: line => sources.heard(line)
        }
        onExited: again.start()
    }

    Timer {
        id: again
        interval: 5000
        onTriggered: {
            listen.running = true;
            sources.refresh();
        }
    }
}
