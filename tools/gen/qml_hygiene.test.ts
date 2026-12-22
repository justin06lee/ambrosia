import { describe, expect, test } from "bun:test";
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join, relative } from "node:path";

const ROOT = join(import.meta.dir, "../..");

function collectQml(dir: string, out: string[] = []): string[] {
    let entries: string[];
    try {
        entries = readdirSync(dir);
    } catch {
        return out;
    }
    for (const entry of entries) {
        if (entry === "out" || entry === "dist" || entry === "node_modules" || entry.startsWith(".")) continue;
        const full = join(dir, entry);
        let st;
        try {
            st = statSync(full);
        } catch {
            continue;
        }
        if (st.isDirectory()) collectQml(full, out);
        else if (entry.endsWith(".qml")) out.push(full);
    }
    return out;
}

describe("QML runtime hygiene", () => {
    test("no QML file declares a property alias targeting a capitalized Singleton", () => {
        const offenders: string[] = [];
        const re = /^\s*property\s+alias\s+\w+\s*:\s*([A-Z][A-Za-z0-9_]*)\./;
        for (const file of collectQml(ROOT)) {
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (re.test(line)) {
                    offenders.push(`${relative(ROOT, file)}:${idx + 1}: ${line.trim()}`);
                }
            });
        }
        expect(offenders).toEqual([]);
    });

    test("no QML file calls nonexistent About.open (use About.show)", () => {
        const offenders: string[] = [];
        for (const file of collectQml(ROOT)) {
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (/\bAbout\.open\s*\(/.test(line)) {
                    offenders.push(`${relative(ROOT, file)}:${idx + 1}: ${line.trim()}`);
                }
            });
        }
        expect(offenders).toEqual([]);
    });

    test("shell/Settings.qml managedKeys matches JsonAdapter properties 1-to-1", () => {
        const src = readFileSync(join(ROOT, "shell/Settings.qml"), "utf8");
        const mkMatch = src.match(/managedKeys:\s*\[([\s\S]*?)\]/);
        const adMatch = src.match(/JsonAdapter\s*\{([\s\S]*?)\n        \}/);
        expect(mkMatch).not.toBeNull();
        expect(adMatch).not.toBeNull();
        const mk = Array.from((mkMatch?.[1] ?? "").matchAll(/"([^"]+)"/g), m => m[1] ?? "").sort();
        const ap = Array.from((adMatch?.[1] ?? "").matchAll(/property\s+\S+\s+(\w+):/g), m => m[1] ?? "").sort();
        expect(mk).toEqual(ap);
    });

    test("no app CMakeLists.txt lists a duplicate .qml file", () => {
        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files",
            "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        const dupes: string[] = [];
        for (const app of apps) {
            const path = join(ROOT, app, "CMakeLists.txt");
            let text: string;
            try {
                text = readFileSync(path, "utf8");
            } catch {
                continue;
            }
            const seen = new Set<string>();
            for (const raw of text.split("\n")) {
                const line = raw.trim();
                if (!line.endsWith(".qml") || line.startsWith("#") || line.startsWith("set_source_files_properties"))
                    continue;
                if (seen.has(line)) dupes.push(`${app}/CMakeLists.txt: ${line}`);
                seen.add(line);
            }
        }
        expect(dupes).toEqual([]);
    });

    test("every themed native app binds Theme.dark, Theme.accentName, and Theme.highlightName", () => {
        const themedApps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos", "preview-app",
            "reminders", "settings", "textedit",
        ];
        const missing: string[] = [];
        for (const app of themedApps) {
            const qmls = collectQml(join(ROOT, app, "qml"));
            const joined = qmls.map(f => readFileSync(f, "utf8")).join("\n");
            if (!joined.includes('property: "dark"') || !joined.includes('property: "accentName"') || !joined.includes('property: "highlightName"')) {
                missing.push(app);
            }
        }
        expect(missing).toEqual([]);
    });

    test("no QML file uses legacy Theme.accent.highlight (use Theme.textHighlight)", () => {
        const offenders: string[] = [];
        for (const file of collectQml(ROOT)) {
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (/\bTheme\.accent\.highlight\b/.test(line)) {
                    offenders.push(`${relative(ROOT, file)}:${idx + 1}: ${line.trim()}`);
                }
            });
        }
        expect(offenders).toEqual([]);
    });

    test("session/xdg/mimeapps.list registers native Mail, Music, and Calendar MIME defaults", () => {
        const mimeapps = readFileSync(join(ROOT, "session/xdg/mimeapps.list"), "utf8");
        const expected = [
            "x-scheme-handler/mailto=org.ambrosia.mail.desktop;",
            "message/rfc822=org.ambrosia.mail.desktop;",
            "text/calendar=org.ambrosia.calendar.desktop;",
            "audio/mpeg=org.ambrosia.music.desktop;",
            "audio/flac=org.ambrosia.music.desktop;",
            "audio/x-m4a=org.ambrosia.music.desktop;",
            "audio/wav=org.ambrosia.music.desktop;",
        ];
        for (const line of expected) {
            expect(mimeapps).toContain(line);
        }
    });
});
