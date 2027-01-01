import { describe, expect, test } from "bun:test";
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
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

    test("every themed native app binds Theme.dark, Theme.accentName, Theme.highlightName, and Theme.differentiateWithoutColor", () => {
        const themedApps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos", "preview-app",
            "reminders", "settings", "textedit",
        ];
        const missing: string[] = [];
        for (const app of themedApps) {
            const qmls = collectQml(join(ROOT, app, "qml"));
            const joined = qmls.map(f => readFileSync(f, "utf8")).join("\n");
            if (!joined.includes('property: "dark"')
                || !joined.includes('property: "accentName"')
                || !joined.includes('property: "highlightName"')
                || !joined.includes('property: "differentiateWithoutColor"')) {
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

    test("every System Settings deep link (Session.settings, settings.choose, Spotlight panes) targets a valid Panes.qml id", () => {
        const panesSrc = readFileSync(join(ROOT, "settings/qml/Panes.qml"), "utf8");
        const validIds = new Set(Array.from(panesSrc.matchAll(/\{\s*id:\s*"([^"]+)"/g), m => m[1] ?? ""));
        expect(validIds.size).toBeGreaterThan(25);
        const bad: string[] = [];
        for (const dir of ["shell", "settings/qml"]) {
            for (const file of collectQml(join(ROOT, dir))) {
                const lines = readFileSync(file, "utf8").split("\n");
                lines.forEach((line, idx) => {
                    for (const m of line.matchAll(/(?:Session\.settings|settings\.choose)\(\s*"([^"?]+)(?:\?[^"]*)?"\s*\)/g)) {
                        const target = m[1] ?? "";
                        if (!validIds.has(target))
                            bad.push(`${relative(ROOT, file)}:${idx + 1}: unknown Settings pane "${target}"`);
                    }
                });
            }
        }
        const searchSrc = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        const panesBlock = searchSrc.match(/readonly property var panes:\s*\[([\s\S]*?)\n    \]/)?.[1] ?? "";
        for (const m of panesBlock.matchAll(/\[\s*"([^"]+)"\s*,/g)) {
            const target = m[1] ?? "";
            if (!validIds.has(target))
                bad.push(`shell/Search.qml: unknown Spotlight Settings pane "${target}"`);
        }
        expect(bad).toEqual([]);
    });

    test("every Theme.<prop> access in QML resolves to a real Ambrosia.Theme property", () => {
        const themeSrc = readFileSync(join(ROOT, "dist/qml/Ambrosia/Theme.qml"), "utf8");
        const topProps = new Set([
            ...Array.from(themeSrc.matchAll(/^\s*(?:readonly\s+)?property\s+\S+\s+(\w+):/gm), m => m[1] ?? ""),
            ...Array.from(themeSrc.matchAll(/^\s*function\s+(\w+)\s*\(/gm), m => m[1] ?? ""),
        ]);
        expect(topProps.has("uiFont")).toBe(true);
        const bad: string[] = [];
        for (const file of collectQml(ROOT)) {
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((line, idx) => {
                for (const m of line.matchAll(/\bTheme\.(\w+)/g)) {
                    const prop = m[1] ?? "";
                    if (!topProps.has(prop))
                        bad.push(`${relative(ROOT, file)}:${idx + 1}: Theme.${prop}`);
                }
            });
        }
        expect(bad).toEqual([]);
    });

    test("every Settings/Popups/Session access in shell/ and Look access in native apps resolves to a declared member", () => {
        const membersOf = (src: string): Set<string> => {
            const set = new Set<string>(["objectName", "children", "resources"]);
            for (const m of src.matchAll(/^\s*(?:readonly\s+)?property\s+\S+\s+(\w+)\s*[:=]/gm)) set.add(m[1] ?? "");
            for (const m of src.matchAll(/^\s*function\s+(\w+)\s*\(/gm)) set.add(m[1] ?? "");
            for (const m of src.matchAll(/^\s*signal\s+(\w+)/gm)) set.add(m[1] ?? "");
            return set;
        };
        const stripComment = (line: string): string => line.replace(/\/\/.*$/, "");
        const bad: string[] = [];

        const shellSingletons: Array<[string, Set<string>]> = [
            "Settings", "Popups", "Session", "Apps", "Appearance",
            "Brightness", "InputSources", "NotificationStore", "Timers", "ClipboardHistory",
        ].map(name => [name, membersOf(readFileSync(join(ROOT, `shell/${name}.qml`), "utf8"))]);
        for (const file of collectQml(join(ROOT, "shell"))) {
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((raw, idx) => {
                const line = stripComment(raw);
                for (const [name, members] of shellSingletons) {
                    if (file.endsWith(`/${name}.qml`)) continue;
                    for (const m of line.matchAll(new RegExp(`\\b${name}\\.(\\w+)`, "g"))) {
                        const prop = m[1] ?? "";
                        if (!members.has(prop) && !prop.endsWith("Changed"))
                            bad.push(`${relative(ROOT, file)}:${idx + 1}: ${name}.${prop}`);
                    }
                }
            });
        }

        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files",
            "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        for (const app of apps) {
            for (const sname of ["Look", "Prefs", "Finder", "Panes"]) {
                const sPath = join(ROOT, app, "qml", `${sname}.qml`);
                let sSrc: string;
                try { sSrc = readFileSync(sPath, "utf8"); } catch { continue; }
                const sMembers = membersOf(sSrc);
                for (const file of collectQml(join(ROOT, app, "qml"))) {
                    if (file === sPath) continue;
                    const lines = readFileSync(file, "utf8").split("\n");
                    lines.forEach((raw, idx) => {
                        const line = stripComment(raw);
                        for (const m of line.matchAll(new RegExp(`\\b${sname}\\.(\\w+)`, "g"))) {
                            const prop = m[1] ?? "";
                            if (!sMembers.has(prop) && !prop.endsWith("Changed"))
                                bad.push(`${relative(ROOT, file)}:${idx + 1}: ${sname}.${prop}`);
                        }
                    });
                }
            }
        }
        expect(bad).toEqual([]);
    });

    test("all native apps wire macOS window controls (offerWindowMenu, Printing, Speech) and Settings has zero empty HelpButton stubs", () => {
        const zoomableApps = [
            "activity-monitor", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        for (const app of zoomableApps) {
            expect(readFileSync(join(ROOT, app, "qml/TrafficLights.qml"), "utf8")).toContain("App.offerWindowMenu(");
            expect(readFileSync(join(ROOT, app, "src/app.h"), "utf8")).toContain("offerWindowMenu(");
        }
        const kitPrintableApps = [
            "calendar", "fontbook", "mail", "messages",
            "notes", "photos", "preview-app", "reminders", "textedit",
        ];
        for (const app of kitPrintableApps) {
            const cmake = readFileSync(join(ROOT, app, "CMakeLists.txt"), "utf8");
            expect(cmake).toContain("PrintPanel.qml");
            expect(cmake).toContain("Printing.qml");
            expect(readFileSync(join(ROOT, app, "qml/MenuBar.qml"), "utf8")).toContain("Print…");
            expect(readFileSync(join(ROOT, app, "src/shadow.h"), "utf8")).toContain("makeShadow(");
        }
        expect(readFileSync(join(ROOT, "music/CMakeLists.txt"), "utf8")).toContain("PrintSheet.qml");
        expect(readFileSync(join(ROOT, "music/qml/MenuBar.qml"), "utf8")).toContain("Print…");
        const speechApps = ["calendar", "mail", "messages", "notes", "preview-app", "reminders", "textedit"];
        for (const app of speechApps) {
            const mb = readFileSync(join(ROOT, app, "qml/MenuBar.qml"), "utf8");
            expect(mb).toContain("Start Speaking");
            expect(mb).toContain("Stop Speaking");
            expect(readFileSync(join(ROOT, app, "src/app.h"), "utf8")).toContain("kit/speech.h");
        }
        expect(readFileSync(join(ROOT, "calculator/src/app.h"), "utf8")).toContain("kit/speech.h");
        for (const app of ["files", "photos", "preview-app"]) {
            expect(readFileSync(join(ROOT, app, "src/app.cpp"), "utf8")).toContain("kit/wallpaper.h");
            expect(readFileSync(join(ROOT, app, "src/app.h"), "utf8")).toContain("setDesktopPicture(");
        }
        for (const app of ["calendar", "files", "notes", "photos", "preview-app", "reminders", "textedit"]) {
            expect(readFileSync(join(ROOT, app, "src/app.cpp"), "utf8")).toContain("kit/share.h");
            expect(readFileSync(join(ROOT, app, "qml/MenuBar.qml"), "utf8")).toMatch(/title:\s*(?:qsTr\()?"Share"\)?/);
        }
        const emptyClicks: string[] = [];
        const deadFontLinks: string[] = [];
        for (const file of collectQml(join(ROOT, "settings/qml")).filter(f => f.endsWith("Page.qml"))) {
            const src = readFileSync(file, "utf8");
            if (/onClicked:\s*\{\s*\}/.test(src))
                emptyClicks.push(relative(ROOT, file));
            if (/<font\b/.test(src))
                deadFontLinks.push(relative(ROOT, file));
        }
        expect(emptyClicks).toEqual([]);
        expect(deadFontLinks).toEqual([]);
    });

    test("no QML/MJS/JS file in shell, session, kit, or native apps uses optional catch binding (unsupported by Qt V4)", () => {
        const bad: string[] = [];
        const walk = (dir: string) => {
            for (const entry of readdirSync(dir)) {
                if (entry === "build" || entry === "node_modules" || entry === ".git" || entry.startsWith(".")) continue;
                const full = join(dir, entry);
                const st = statSync(full);
                if (st.isDirectory()) walk(full);
                else if (/\.(qml|mjs|js)$/.test(entry)) {
                    const lines = readFileSync(full, "utf8").split("\n");
                    lines.forEach((line, idx) => {
                        if (/\bcatch\s*\{/.test(line))
                            bad.push(`${relative(ROOT, full)}:${idx + 1}: ${line.trim()}`);
                    });
                }
            }
        };
        for (const root of ["shell", "session", "kit", "activity-monitor", "calculator", "calendar",
            "disk-utility", "files", "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit"]) {
            walk(join(ROOT, root));
        }
        expect(bad).toEqual([]);
    });

    test("every Ambrosia KWin shortcut invoked in shell/ or decoration/ is registered in session/", () => {
        const registered = new Set<string>();
        const walkDir = (dir: string, exts: RegExp, fn: (path: string, text: string) => void) => {
            for (const entry of readdirSync(dir)) {
                if (entry === "build" || entry === "node_modules" || entry.startsWith(".")) continue;
                const full = join(dir, entry);
                const st = statSync(full);
                if (st.isDirectory()) walkDir(full, exts, fn);
                else if (exts.test(entry)) fn(full, readFileSync(full, "utf8"));
            }
        };
        walkDir(join(ROOT, "session"), /\.(js|qml)$/, (_p, src) => {
            for (const m of src.matchAll(/registerShortcut\(\s*"(Ambrosia [^"]+)"/g))
                registered.add(m[1] ?? "");
            for (const m of src.matchAll(/\bname:\s*"(Ambrosia [^"]+)"/g))
                registered.add(m[1] ?? "");
        });
        walkDir(join(ROOT, "glass/effect"), /\.cpp$/, (_p, src) => {
            for (const m of src.matchAll(/setObjectName\(QStringLiteral\("(Ambrosia [^"]+)"\)\)/g))
                registered.add(m[1] ?? "");
        });
        expect(registered.size).toBeGreaterThan(15);
        const missing: string[] = [];
        for (const root of ["shell", "decoration", "session/kwin-effects"]) {
            walkDir(join(ROOT, root), /\.(qml|js|cpp)$/, (file, src) => {
                for (const m of src.matchAll(/(?:kwin|invokeKWin|placeWindow)\([^)]*"(Ambrosia [^"]+)"|where:\s*"(Ambrosia [^"]+)"|arguments:\s*\["(Ambrosia [^"]+)"\]/g)) {
                    const name = m[1] || m[2] || m[3] || "";
                    if (name && !registered.has(name))
                        missing.push(`${relative(ROOT, file)}: unregistered KWin shortcut "${name}"`);
                }
            });
        }
        expect(missing).toEqual([]);
    });

    test("native app desktop entries declare complete MIME types and file-arg Exec lines", () => {
        const checks: [string, string[]][] = [
            ["mail/org.ambrosia.mail.desktop", ["Exec=ambrosia-mail %U", "StartupWMClass=org.ambrosia.mail", "message/rfc822;", "application/mbox;"]],
            ["music/org.ambrosia.music.desktop", ["Exec=ambrosia-music %U", "StartupWMClass=org.ambrosia.music", "audio/x-mpegurl;", "application/vnd.apple.mpegurl;"]],
            ["reminders/org.ambrosia.reminders.desktop", ["Exec=ambrosia-reminders %F", "text/calendar;", "application/ics;"]],
            ["calendar/org.ambrosia.calendar.desktop", ["Exec=ambrosia-calendar %U", "text/calendar;", "application/ics;", "x-scheme-handler/webcal;", "x-scheme-handler/webcals;"]],
            ["fontbook/org.ambrosia.fontbook.desktop", ["Exec=ambrosia-fontbook %F", "font/woff;", "font/woff2;"]],
            ["disk-utility/org.ambrosia.diskutility.desktop", ["Exec=ambrosia-disk-utility %F", "application/x-apple-diskimage;"]],
        ];
        for (const [file, tokens] of checks) {
            const text = readFileSync(join(ROOT, file), "utf8");
            for (const tok of tokens)
                expect(text).toContain(tok);
        }
        const mimeapps = readFileSync(join(ROOT, "session/xdg/mimeapps.list"), "utf8");
        for (const line of [
            "application/mbox=org.ambrosia.mail.desktop;",
            "audio/x-mpegurl=org.ambrosia.music.desktop;",
            "application/vnd.apple.mpegurl=org.ambrosia.music.desktop;",
            "font/woff2=org.ambrosia.fontbook.desktop;",
            "application/x-apple-diskimage=org.ambrosia.diskutility.desktop;",
        ]) {
            expect(mimeapps).toContain(line);
        }
    });

    test("no native app SettingsWindow leaves undocumented disabled controls or unwired buttons and shell HUDs are mounted", () => {
        const unwired: string[] = [];
        for (const app of ["calendar", "fontbook", "mail", "messages", "music", "photos", "reminders", "preview-app", "textedit", "notes"]) {
            const path = join(ROOT, app, "qml/SettingsWindow.qml");
            const src = readFileSync(path, "utf8");
            const lines = src.split("\n");
            for (let i = 0; i < lines.length; i++) {
                const ln = lines[i] ?? "";
                if (/(?<![A-Za-z0-9_.])enabled:\s*false\b/.test(ln) && !/\/\/\s*Unavailable:/.test(ln))
                    unwired.push(`${app}/qml/SettingsWindow.qml:${i + 1}: undocumented disabled control: ${ln.trim()}`);
                if (/^\s*(?:FlatButton|SettingPush|PushButton)\s*\{/.test(ln) && !/^\s*component\s+/.test(ln)) {
                    const snippet = lines.slice(i, Math.min(lines.length, i + 12)).join("\n");
                    if (!/\bonClicked\s*:/.test(snippet))
                        unwired.push(`${app}/qml/SettingsWindow.qml:${i + 1}: ${ln.trim()}`);
                }
            }
        }
        expect(unwired).toEqual([]);
        expect(readFileSync(join(ROOT, "shell/Overlay.qml"), "utf8")).toContain("DesktopViewOptions {");
        expect(readFileSync(join(ROOT, "shell/shell.qml"), "utf8")).toContain("StageStrip {");
    });

    test("no QML file assigns a fractional literal to integer font.pixelSize", () => {
        const bad: string[] = [];
        for (const root of ["shell", "session", "kit", "activity-monitor", "calculator", "calendar",
            "disk-utility", "files", "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit"]) {
            for (const file of collectQml(join(ROOT, root))) {
                const lines = readFileSync(file, "utf8").split("\n");
                lines.forEach((line, idx) => {
                    if (/\bfont\.pixelSize\s*:\s*[0-9]*\.[0-9]+\s*(?:[;}]|$)/.test(line.trim()))
                        bad.push(`${relative(ROOT, file)}:${idx + 1}: ${line.trim()}`);
                });
            }
        }
        expect(bad).toEqual([]);
    });

    test("every QML call into a C++ QML_SINGLETON resolves to a real Q_INVOKABLE, Q_SLOT, or Q_PROPERTY", () => {
        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files",
            "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        const missing: string[] = [];
        for (const app of apps) {
            const singletons = new Map<string, Set<string>>();
            const srcDir = join(ROOT, app, "src");
            let headers: string[] = [];
            try {
                headers = readdirSync(srcDir).filter(f => f.endsWith(".h"));
            } catch {
                continue;
            }
            for (const h of headers) {
                const src = readFileSync(join(srcDir, h), "utf8");
                for (const m of src.matchAll(/class\s+(\w+)\s*:\s*public\s+QObject[\s\S]*?(?=\nclass\s|$)/g)) {
                    const body = m[0] ?? "";
                    if (!body.includes("QML_SINGLETON")) continue;
                    const cls = m[1] ?? "";
                    const members = new Set<string>();
                    for (const pm of body.matchAll(/Q_PROPERTY\([^)]*\s+(\w+)\s+READ\b/g))
                        members.add(pm[1] ?? "");
                    for (const im of body.matchAll(/Q_INVOKABLE\s+[^(;]+\b(\w+)\s*\(/g))
                        members.add(im[1] ?? "");
                    for (const sm of body.matchAll(/public\s+Q_SLOTS:([\s\S]*?)(?:Q_SIGNALS:|private|protected|public:|\};)/g)) {
                        for (const fm of (sm[1] ?? "").matchAll(/\b(\w+)\s*\(/g))
                            members.add(fm[1] ?? "");
                    }
                    singletons.set(cls, members);
                }
            }
            for (const qmlFile of collectQml(join(ROOT, app, "qml"))) {
                const lines = readFileSync(qmlFile, "utf8").split("\n");
                lines.forEach((ln, idx) => {
                    if (ln.trim().startsWith("//")) return;
                    for (const [cls, members] of singletons) {
                        const re = new RegExp(`\\b${cls}\\.(\\w+)\\s*\\(`, "g");
                        for (const cm of ln.matchAll(re)) {
                            const fn = cm[1] ?? "";
                            if (fn && !members.has(fn))
                                missing.push(`${relative(ROOT, qmlFile)}:${idx + 1}: ${cls}.${fn}()`);
                        }
                    }
                });
            }
        }
        expect(missing).toEqual([]);
    });

    test("shell Glass usages only assign real Glass.qml properties and shell Settings/singleton references exist", () => {
        const glassSrc = readFileSync(join(ROOT, "shell/Glass.qml"), "utf8");
        const glassProps = new Set([
            "id", "x", "y", "z", "width", "height", "visible", "enabled", "opacity", "clip", "anchors", "layer",
        ]);
        for (const m of glassSrc.matchAll(/^\s*(?:readonly\s+)?property\s+[^:\n]+\s+(\w+)\s*:/gm))
            glassProps.add(m[1] ?? "");

        const settingsSrc = readFileSync(join(ROOT, "shell/Settings.qml"), "utf8");
        const settingsProps = new Set<string>();
        for (const m of settingsSrc.matchAll(/^\s*(?:readonly\s+)?property\s+[^:\n]+\s+(\w+)\s*:/gm))
            settingsProps.add(m[1] ?? "");
        for (const m of settingsSrc.matchAll(/^\s*function\s+(\w+)\s*\(/gm))
            settingsProps.add(m[1] ?? "");

        const shellSingletons = new Map<string, Set<string>>();
        const shellQmls = collectQml(join(ROOT, "shell"));
        for (const file of shellQmls) {
            const src = readFileSync(file, "utf8");
            if (!src.includes("pragma Singleton")) continue;
            const name = file.slice(file.lastIndexOf("/") + 1, -4);
            const members = new Set<string>();
            for (const m of src.matchAll(/^\s*(?:function|signal)\s+(\w+)\s*\(/gm))
                members.add(m[1] ?? "");
            for (const m of src.matchAll(/^\s*(?:readonly\s+)?property\s+[^:\n]+\s+(\w+)\s*:/gm))
                members.add(m[1] ?? "");
            shellSingletons.set(name, members);
        }

        const errors: string[] = [];
        for (const file of shellQmls) {
            const lines = readFileSync(file, "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const ln = lines[i] ?? "";
                if (ln.trim().startsWith("//")) continue;
                for (const m of ln.matchAll(/\bSettings\.(\w+)/g)) {
                    const p = m[1] ?? "";
                    if (p && !settingsProps.has(p))
                        errors.push(`${relative(ROOT, file)}:${i + 1}: unknown Settings.${p}`);
                }
                for (const [cls, members] of shellSingletons) {
                    const re = new RegExp(`\\b${cls}\\.(\\w+)\\s*\\(`, "g");
                    for (const m of ln.matchAll(re)) {
                        const fn = m[1] ?? "";
                        if (fn && !members.has(fn))
                            errors.push(`${relative(ROOT, file)}:${i + 1}: unknown ${cls}.${fn}()`);
                    }
                }
                if (/^\s*Glass\s*\{/.test(ln)) {
                    let depth = (ln.match(/\{/g)?.length ?? 0) - (ln.match(/\}/g)?.length ?? 0);
                    for (let j = i + 1; j < lines.length && depth > 0; j++) {
                        const cur = lines[j] ?? "";
                        if (depth === 1) {
                            const pm = cur.match(/^\s*(\w+)\s*:/);
                            if (pm && !cur.trim().startsWith("property ") && !(pm[1] ?? "").startsWith("on") && !glassProps.has(pm[1] ?? ""))
                                errors.push(`${relative(ROOT, file)}:${j + 1}: unknown Glass.${pm[1]}`);
                        }
                        depth += (cur.match(/\{/g)?.length ?? 0) - (cur.match(/\}/g)?.length ?? 0);
                    }
                }
            }
        }
        expect(errors).toEqual([]);
    });

    test("every custom control property assigned in Settings pages & sheets resolves to a real property", () => {
        const ctrls = ["PushButton", "PopUpButton", "Switch", "CheckBox", "FormRow", "Sheet", "PaneIcon", "Glyph", "SectionHeading"];
        const commonItem = new Set([
            "id", "x", "y", "z", "width", "height", "visible", "enabled", "opacity", "anchors", "parent",
            "Layout", "Accessible", "objectName", "scale", "rotation", "clip", "focus", "activeFocusOnTab",
            "implicitWidth", "implicitHeight", "layer", "transformOrigin", "smooth", "antialiasing", "state",
            "states", "transitions", "font", "border", "KeyNavigation", "Keys", "Behavior",
        ]);
        const allowedByCtrl = new Map<string, Set<string>>();
        for (const ctrl of ctrls) {
            const src = readFileSync(join(ROOT, "settings/qml", `${ctrl}.qml`), "utf8");
            const allowed = new Set(commonItem);
            for (const m of src.matchAll(/^\s*(?:default\s+|readonly\s+|required\s+)*property\s+[\w<>]+\s+(?:alias\s+)?(\w+)/gm))
                allowed.add(m[1] ?? "");
            const base = src.match(/^([A-Z]\w+)\s*\{/m)?.[1] ?? "Item";
            if (base === "Text") {
                for (const p of ["text", "color", "elide", "wrapMode", "horizontalAlignment", "verticalAlignment", "lineHeight", "lineHeightMode", "renderType", "textFormat", "maximumLineCount"])
                    allowed.add(p);
            } else if (base === "Rectangle") {
                for (const p of ["color", "radius", "gradient"])
                    allowed.add(p);
            }
            allowedByCtrl.set(ctrl, allowed);
        }

        const targets = collectQml(join(ROOT, "settings/qml")).filter(f =>
            f.endsWith("Page.qml")
            || f.endsWith("SettingsWindow.qml")
            || f.endsWith("HotCornersSheet.qml")
            || f.endsWith("KeyboardShortcutsSheet.qml")
            || f.endsWith("ClockOptionsSheet.qml")
            || f.endsWith("DisplaysAdvancedSheet.qml")
        );
        const bad: string[] = [];
        for (const file of targets) {
            const lines = readFileSync(file, "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const ln = lines[i] ?? "";
                const cm = ln.match(/^\s*([A-Z]\w+)\s*\{/);
                if (!cm) continue;
                const ctrl = cm[1] ?? "";
                const allowed = allowedByCtrl.get(ctrl);
                if (!allowed) continue;
                let depth = (ln.match(/\{/g)?.length ?? 0) - (ln.match(/\}/g)?.length ?? 0);
                for (let j = i + 1; j < lines.length && depth > 0; j++) {
                    const cur = lines[j] ?? "";
                    if (depth === 1) {
                        const pm = cur.match(/^\s*([a-z]\w*)\s*:/);
                        const prop = pm?.[1] ?? "";
                        if (prop && !cur.trim().startsWith("property ") && !prop.startsWith("on") && !allowed.has(prop))
                            bad.push(`${relative(ROOT, file)}:${j + 1}: unknown ${ctrl}.${prop}`);
                    }
                    depth += (cur.match(/\{/g)?.length ?? 0) - (cur.match(/\}/g)?.length ?? 0);
                }
            }
        }
        expect(bad).toEqual([]);
    });

    test("shell/Screenshot.qml uses valid Spectacle --pointer flag (never --include-pointer) and all shell .mjs imports exist", () => {
        const shot = readFileSync(join(ROOT, "shell/Screenshot.qml"), "utf8");
        expect(shot).not.toContain("--include-pointer");
        expect(shot).toContain("--pointer");

        const missing: string[] = [];
        for (const file of collectQml(join(ROOT, "shell"))) {
            const src = readFileSync(file, "utf8");
            for (const m of src.matchAll(/import\s+"([^"]+\.(?:mjs|js))"\s+as\s+\w+/g)) {
                const target = join(ROOT, "shell", m[1] ?? "");
                try {
                    statSync(target);
                } catch {
                    missing.push(`${relative(ROOT, file)}: missing ${m[1]}`);
                }
            }
        }
        expect(missing).toEqual([]);
    });

    test("every app CMakeLists.txt QML_FILES entry exists on disk and every app .mjs/.js import resolves", () => {
        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files",
            "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        const missingFiles: string[] = [];
        const missingImports: string[] = [];

        for (const app of apps) {
            const appDir = join(ROOT, app);
            const cmakePath = join(appDir, "CMakeLists.txt");
            let cmake: string;
            try {
                cmake = readFileSync(cmakePath, "utf8");
            } catch {
                continue;
            }
            const aliases = new Set<string>();
            for (const m of cmake.matchAll(/QT_RESOURCE_ALIAS\s+([^\s)]+)/g)) {
                aliases.add(m[1] ?? "");
            }
            let inQmlFiles = false;
            for (const raw of cmake.split("\n")) {
                const trimmed = raw.trim();
                if (trimmed === "QML_FILES") {
                    inQmlFiles = true;
                    continue;
                }
                if (inQmlFiles) {
                    if (trimmed === ")" || /^[A-Z_]+$/.test(trimmed)) {
                        inQmlFiles = false;
                        continue;
                    }
                    if (!trimmed || trimmed.startsWith("#")) continue;
                    if (/\.(?:qml|mjs|js)$/.test(trimmed)) {
                        const target = join(appDir, trimmed);
                        try {
                            statSync(target);
                        } catch {
                            missingFiles.push(`${app}/CMakeLists.txt: missing ${trimmed}`);
                        }
                    }
                }
            }

            for (const file of collectQml(join(appDir, "qml"))) {
                const src = readFileSync(file, "utf8");
                for (const m of src.matchAll(/import\s+"([^"]+\.(?:mjs|js))"\s+as\s+\w+/g)) {
                    const rel = m[1] ?? "";
                    const qrcRel = `qml/${rel}`;
                    if (aliases.has(qrcRel)) continue;
                    const target = join(appDir, "qml", rel);
                    try {
                        statSync(target);
                    } catch {
                        missingImports.push(`${relative(ROOT, file)}: unresolved import "${rel}"`);
                    }
                }
            }
            if (cmake.includes("../kit/PrintPanel.qml") && !cmake.includes("../kit/PrefRadio.qml")) {
                missingFiles.push(`${app}/CMakeLists.txt: PrintPanel.qml requires ../kit/PrefRadio.qml`);
            }
        }

        expect(missingFiles).toEqual([]);
        expect(missingImports).toEqual([]);
    });

    test("every QML call into an imported .mjs module targets an actual export", () => {
        // Build alias -> file path map per app from CMakeLists.txt
        const aliasMap = new Map<string, Map<string, string>>();
        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files",
            "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        for (const app of apps) {
            const appDir = join(ROOT, app);
            const map = new Map<string, string>();
            try {
                const cmake = readFileSync(join(appDir, "CMakeLists.txt"), "utf8");
                for (const m of cmake.matchAll(/set_source_files_properties\(([^\s)]+)\s+PROPERTIES[^)]*QT_RESOURCE_ALIAS\s+([^\s)]+)/g)) {
                    map.set(m[2] ?? "", join(appDir, m[1] ?? ""));
                }
            } catch {
                // ignore
            }
            aliasMap.set(app, map);
        }

        const exportsCache = new Map<string, Set<string>>();
        const getExports = (mjsPath: string): Set<string> | null => {
            if (exportsCache.has(mjsPath)) return exportsCache.get(mjsPath)!;
            let src = "";
            try {
                src = readFileSync(mjsPath, "utf8");
            } catch {
                return null;
            }
            const ex = new Set<string>();
            for (const m of src.matchAll(/\bexport\s+(?:async\s+)?(?:function|const|let|var|class)\s+(\w+)/g)) {
                ex.add(m[1] ?? "");
            }
            for (const m of src.matchAll(/\bexport\s*\{([^}]+)\}/g)) {
                for (const part of (m[1] ?? "").split(",")) {
                    const asM = part.trim().match(/\bas\s+(\w+)$/);
                    const name = asM ? asM[1] : part.trim();
                    if (name) ex.add(name);
                }
            }
            exportsCache.set(mjsPath, ex);
            return ex;
        };

        const bad: string[] = [];
        for (const file of collectQml(ROOT)) {
            const relFile = relative(ROOT, file);
            const topDir = relFile.split("/")[0] ?? "";
            const appAliases = aliasMap.get(topDir);
            const src = readFileSync(file, "utf8");
            const imports: Array<{ alias: string; target: string }> = [];
            for (const m of src.matchAll(/^import\s+"([^"]+\.mjs)"\s+as\s+(\w+)/gm)) {
                const mod = m[1] ?? "";
                const alias = m[2] ?? "";
                const resolved = (appAliases && (appAliases.get(`qml/${mod}`) || appAliases.get(mod))) || join(file, "..", mod);
                imports.push({ alias, target: resolved });
            }
            if (imports.length === 0) continue;
            const lines = src.split("\n");
            for (const imp of imports) {
                const ex = getExports(imp.target);
                if (!ex || ex.size === 0) continue;
                const re = new RegExp(`\\b${imp.alias}\\.(\\w+)\\b`, "g");
                lines.forEach((line, idx) => {
                    const clean = line
                        .replace(/\/\/.*$/, "")
                        .replace(/"(?:\\.|[^"\\])*"/g, '""')
                        .replace(/'(?:\\.|[^'\\])*'/g, "''");
                    for (const m of clean.matchAll(re)) {
                        const sym = m[1] ?? "";
                        if (!ex.has(sym)) {
                            bad.push(`${relFile}:${idx + 1}: ${imp.alias}.${sym} not exported by ${relative(ROOT, imp.target)}`);
                        }
                    }
                });
            }
        }
        expect(bad).toEqual([]);
    });

    test("no native app, shell, or kit QML leaks an unguarded <DNL> placeholder outside matchNib mode", () => {
        const dirs = [
            "shell", "kit", "activity-monitor/qml", "calculator/qml", "calendar/qml",
            "disk-utility/qml", "files/qml", "fontbook/qml", "mail/qml", "messages/qml",
            "music/qml", "notes/qml", "photos/qml", "preview-app/qml", "reminders/qml", "textedit/qml",
        ];
        const leaks: string[] = [];
        for (const dir of dirs) {
            for (const file of collectQml(join(ROOT, dir))) {
                const src = readFileSync(file, "utf8");
                const lines = src.split("\n");
                lines.forEach((line, idx) => {
                    if (!line.includes("<DNL>")) return;
                    if (line.includes("matchNib")) return;
                    const prev = lines.slice(Math.max(0, idx - 10), idx).join("\n");
                    if (prev.includes("visible: sheet.matchNib") || prev.includes("visible: root.matchNib"))
                        return;
                    leaks.push(`${relative(ROOT, file)}:${idx + 1}: ${line.trim()}`);
                });
            }
        }
        expect(leaks).toEqual([]);
    });

    test("every static Glyph { name: '...' } in native apps resolves to a real key in that app's glyphs.js", () => {
        const apps = [
            "activity-monitor", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        const missing: string[] = [];
        for (const app of apps) {
            const gPath = join(ROOT, app, "qml/glyphs.js");
            let gSrc: string;
            try { gSrc = readFileSync(gPath, "utf8"); } catch { continue; }
            const cleanJs = gSrc.replace(/^\s*\.pragma\s+library\s*$/gm, "");
            // Extract top-level object literal keys (works for `const paths = {`, `const glyphs = {`, `const icons = {`, `var ...`).
            const mObj = cleanJs.match(/(?:const|var|let)\s+(paths|glyphs|icons|all)\s*=/);
            if (!mObj) continue;
            const tableName = mObj[1];
            let keys: Set<string>;
            try {
                const obj = new Function(`${cleanJs}\nreturn ${tableName};`)();
                keys = new Set(Object.keys(obj ?? {}));
            } catch {
                continue;
            }
            for (const file of collectQml(join(ROOT, app, "qml"))) {
                const src = readFileSync(file, "utf8");
                // Match `Glyph { ... name: "foo" ... }` blocks (single-line or short multi-line without nested braces).
                for (const gm of src.matchAll(/\bGlyph\s*\{([^{}]*)\}/g)) {
                    const body = gm[1] ?? "";
                    const nm = body.match(/\bname\s*:\s*"([A-Za-z0-9_-]+)"(?!\s*\+)/);
                    if (!nm) continue;
                    const gName = nm[1] ?? "";
                    if (!keys.has(gName)) {
                        const lineNum = src.slice(0, gm.index ?? 0).split("\n").length;
                        missing.push(`${relative(ROOT, file)}:${lineNum}: Glyph name "${gName}" not in ${app}/qml/glyphs.js`);
                    }
                }
            }
        }
        expect(missing).toEqual([]);
    });

    test("shell root-id member accesses (bar.*, nc.*, dock.*, cc.*, search.*) resolve to declared or built-in Item/Window members", () => {
        const builtin = new Set([
            "x", "y", "z", "width", "height", "implicitWidth", "implicitHeight",
            "visible", "opacity", "enabled", "focus", "activeFocus", "active", "color",
            "parent", "children", "anchors", "screen", "window", "contentItem",
            "mapToItem", "mapFromItem", "mapToGlobal", "mapFromGlobal",
            "forceActiveFocus", "childAt", "grabToImage", "objectName", "state",
            "margins", "exclusionMode", "exclusiveZone", "WlrLayershell", "BackgroundEffect",
            "left", "right", "top", "bottom", "horizontalCenter", "verticalCenter", "fill",
        ]);
        const targets: Array<[string, string]> = [
            ["shell/MenuBar.qml", "bar"],
            ["shell/NotificationCenter.qml", "nc"],
            ["shell/Dock.qml", "dock"],
            ["shell/ControlCenter.qml", "cc"],
            ["shell/Search.qml", "search"],
        ];
        const bad: string[] = [];
        for (const [rel, id] of targets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            const members = new Set<string>(builtin);
            // Only collect declarations inside the file (root + inner components may define helpers).
            for (const m of src.matchAll(/^\s*(?:readonly\s+|required\s+)?property\s+(?:list<[^>]+>|\S+)\s+(\w+)\s*(?:[:=]|$)/gm))
                members.add(m[1] ?? "");
            for (const m of src.matchAll(/^\s*function\s+(\w+)\s*\(/gm))
                members.add(m[1] ?? "");
            for (const m of src.matchAll(/^\s*signal\s+(\w+)/gm))
                members.add(m[1] ?? "");
            const re = new RegExp(`(?<![.\\w])${id}\\.(\\w+)\\b`, "g");
            const lines = src.split("\n");
            lines.forEach((raw, idx) => {
                const clean = raw
                    .replace(/\/\/.*$/, "")
                    .replace(/"(?:\\.|[^"\\])*"/g, '""')
                    .replace(/'(?:\\.|[^'\\])*'/g, "''");
                for (const m of clean.matchAll(re)) {
                    const prop = m[1] ?? "";
                    if (!members.has(prop) && !prop.endsWith("Changed"))
                        bad.push(`${rel}:${idx + 1}: ${id}.${prop}`);
                }
            });
        }
        expect(bad).toEqual([]);
    });

    test("native app main window root-id member accesses resolve to declared or Window members", () => {
        const winBuiltin = new Set([
            "x", "y", "z", "width", "height", "minimumWidth", "minimumHeight", "maximumWidth", "maximumHeight",
            "visible", "visibility", "opacity", "active", "activeFocusItem", "color", "title", "flags",
            "screen", "contentItem", "transientParent", "modality", "objectName",
            "show", "showNormal", "showMaximized", "showMinimized", "showFullScreen", "hide", "close",
            "raise", "requestActivate", "startSystemMove", "startSystemResize", "alert",
            "mapToGlobal", "mapFromGlobal", "left", "right", "top", "bottom",
        ]);
        const appWindows = [
            "files/qml/FinderWindow.qml",
            "settings/qml/SettingsWindow.qml",
            "mail/qml/MailWindow.qml",
            "messages/qml/MessagesWindow.qml",
            "music/qml/MusicWindow.qml",
            "disk-utility/qml/DiskUtilityWindow.qml",
            "activity-monitor/qml/MonitorWindow.qml",
            "fontbook/qml/FontBookWindow.qml",
            "notes/qml/NotesWindow.qml",
            "calendar/qml/CalendarWindow.qml",
            "reminders/qml/RemindersWindow.qml",
            "photos/qml/PhotosWindow.qml",
            "preview-app/qml/PreviewWindow.qml",
            "textedit/qml/EditorWindow.qml",
            "calculator/qml/CalculatorWindow.qml",
        ];
        const bad: string[] = [];
        for (const rel of appWindows) {
            const full = join(ROOT, rel);
            if (!existsSync(full)) continue;
            const src = readFileSync(full, "utf8");
            const idMatch = src.match(/\bWindow\s*\{[\s\S]{0,400}?\bid\s*:\s*(\w+)/);
            if (!idMatch) continue;
            const id = idMatch[1] ?? "";
            const members = new Set<string>(winBuiltin);
            for (const m of src.matchAll(/^\s*(?:readonly\s+|required\s+)?property\s+(?:list<[^>]+>|\S+)\s+(\w+)\s*(?:[:=]|$)/gm))
                members.add(m[1] ?? "");
            for (const m of src.matchAll(/^\s*function\s+(\w+)\s*\(/gm))
                members.add(m[1] ?? "");
            for (const m of src.matchAll(/^\s*signal\s+(\w+)/gm))
                members.add(m[1] ?? "");
            const re = new RegExp(`(?<![.\\w])${id}\\.(\\w+)\\b`, "g");
            const lines = src.split("\n");
            lines.forEach((raw, idx) => {
                const clean = raw
                    .replace(/\/\/.*$/, "")
                    .replace(/"(?:\\.|[^"\\])*"/g, '""')
                    .replace(/'(?:\\.|[^'\\])*'/g, "''");
                for (const m of clean.matchAll(re)) {
                    const prop = m[1] ?? "";
                    if (!members.has(prop) && !prop.endsWith("Changed"))
                        bad.push(`${rel}:${idx + 1}: ${id}.${prop}`);
                }
            });
        }
        expect(bad).toEqual([]);
    });

    test("every static PaneIcon { glyph: '...' } in settings/qml resolves to a real key in settings/qml/glyphs.js", () => {
        const glyphsPath = join(ROOT, "settings/qml/glyphs.js");
        const cleanJs = readFileSync(glyphsPath, "utf8")
            .replace(/^\s*\.pragma\s+library\s*$/gm, "")
            .replace(/\bexport\s+/g, "");
        const mObj = cleanJs.match(/\b(?:const|var|let)\s+(\w+)\s*=\s*\{/);
        expect(mObj).toBeTruthy();
        const tableName = mObj![1];
        const obj = new Function(`${cleanJs}\nreturn ${tableName};`)();
        const keys = new Set(Object.keys(obj ?? {}));

        const missing: string[] = [];
        for (const file of collectQml(join(ROOT, "settings/qml"))) {
            const src = readFileSync(file, "utf8");
            for (const pm of src.matchAll(/\bPaneIcon\s*\{([^{}]*)\}/g)) {
                const body = pm[1] ?? "";
                const gm = body.match(/\bglyph\s*:\s*"([A-Za-z0-9_-]+)"(?!\s*\+)/);
                if (!gm) continue;
                const gName = gm[1] ?? "";
                if (!keys.has(gName)) {
                    const lineNum = src.slice(0, pm.index ?? 0).split("\n").length;
                    missing.push(`${relative(ROOT, file)}:${lineNum}: PaneIcon glyph "${gName}" not in settings/qml/glyphs.js`);
                }
            }
        }
        expect(missing).toEqual([]);
    });

    test("every shell/*.qml access to Settings.<member> resolves to a declared property, function, or signal in shell/Settings.qml", () => {
        const settingsSrc = readFileSync(join(ROOT, "shell/Settings.qml"), "utf8");
        const members = new Set<string>(["objectName", "parent", "children"]);
        for (const m of settingsSrc.matchAll(/^\s*(?:readonly\s+|required\s+)?property\s+(?:list<[^>]+>|\S+)\s+(\w+)\s*(?:[:=]|$)/gm))
            members.add(m[1] ?? "");
        for (const m of settingsSrc.matchAll(/^\s*function\s+(\w+)\s*\(/gm))
            members.add(m[1] ?? "");
        for (const m of settingsSrc.matchAll(/^\s*signal\s+(\w+)/gm))
            members.add(m[1] ?? "");

        const bad: string[] = [];
        for (const file of collectQml(join(ROOT, "shell"))) {
            const rel = relative(ROOT, file);
            if (rel === "shell/Settings.qml") continue;
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((raw, idx) => {
                const clean = raw
                    .replace(/\/\/.*$/, "")
                    .replace(/"(?:\\.|[^"\\])*"/g, '""')
                    .replace(/'(?:\\.|[^'\\])*'/g, "''");
                for (const m of clean.matchAll(/(?<![.\w])Settings\.(\w+)\b/g)) {
                    const prop = m[1] ?? "";
                    if (!members.has(prop) && !prop.endsWith("Changed"))
                        bad.push(`${rel}:${idx + 1}: Settings.${prop}`);
                }
            });
        }
        expect(bad).toEqual([]);
    });

    test("every shell/*.qml access to Session/Popups/Apps/Badges/Timers.<member> resolves to a declared member", () => {
        const singletons = ["Session", "Popups", "Apps", "Badges", "Timers"];
        const memberMap = new Map<string, Set<string>>();
        for (const name of singletons) {
            const src = readFileSync(join(ROOT, `shell/${name}.qml`), "utf8");
            const members = new Set<string>(["objectName", "parent", "children"]);
            for (const m of src.matchAll(/^\s*(?:readonly\s+|required\s+)?property\s+(?:list<[^>]+>|\S+)\s+(\w+)\s*(?:[:=]|$)/gm))
                members.add(m[1] ?? "");
            for (const m of src.matchAll(/^\s*function\s+(\w+)\s*\(/gm))
                members.add(m[1] ?? "");
            for (const m of src.matchAll(/^\s*signal\s+(\w+)/gm))
                members.add(m[1] ?? "");
            memberMap.set(name, members);
        }

        const bad: string[] = [];
        for (const file of collectQml(join(ROOT, "shell"))) {
            const rel = relative(ROOT, file);
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((raw, idx) => {
                const clean = raw
                    .replace(/\/\/.*$/, "")
                    .replace(/"(?:\\.|[^"\\])*"/g, '""')
                    .replace(/'(?:\\.|[^'\\])*'/g, "''");
                for (const name of singletons) {
                    if (rel === `shell/${name}.qml`) continue;
                    const members = memberMap.get(name)!;
                    const re = new RegExp(`(?<![.\\w])${name}\\.(\\w+)\\b`, "g");
                    for (const m of clean.matchAll(re)) {
                        const prop = m[1] ?? "";
                        if (!members.has(prop) && !prop.endsWith("Changed"))
                            bad.push(`${rel}:${idx + 1}: ${name}.${prop}`);
                    }
                }
            });
        }
        expect(bad).toEqual([]);
    });

    test("every native app Prefs.<member> reference resolves to a declared member in Prefs.qml or prefs.h", () => {
        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        const bad: string[] = [];
        for (const app of apps) {
            const prefsQml = join(ROOT, app, "qml/Prefs.qml");
            const prefsH = join(ROOT, app, "src/prefs.h");
            const hasQml = existsSync(prefsQml);
            const hasH = existsSync(prefsH);
            if (!hasQml && !hasH) continue;
            const members = new Set<string>(["objectName", "parent", "children"]);
            if (hasQml) {
                const src = readFileSync(prefsQml, "utf8");
                for (const m of src.matchAll(/^\s*(?:readonly\s+|required\s+)?property\s+(?:list<[^>]+>|\S+)\s+(\w+)\s*(?:[:=]|$)/gm))
                    members.add(m[1] ?? "");
                for (const m of src.matchAll(/^\s*function\s+(\w+)\s*\(/gm))
                    members.add(m[1] ?? "");
                for (const m of src.matchAll(/^\s*signal\s+(\w+)/gm))
                    members.add(m[1] ?? "");
            }
            if (hasH) {
                const src = readFileSync(prefsH, "utf8");
                for (const m of src.matchAll(/Q_PROPERTY\s*\(\s*[\w:<>*&\s]+?\s+(\w+)\s+(?:READ|MEMBER|WRITE)/g))
                    members.add(m[1] ?? "");
                for (const m of src.matchAll(/Q_INVOKABLE\s+[^;()]+?\b(\w+)\s*\(/g))
                    members.add(m[1] ?? "");
                const sigMatch = src.match(/(?:Q_SIGNALS|signals)\s*:([\s\S]*?)(?:private:|public:|protected:|\};)/);
                if (sigMatch && sigMatch[1]) {
                    for (const m of sigMatch[1].matchAll(/\bvoid\s+(\w+)\s*\(/g))
                        members.add(m[1] ?? "");
                }
            }
            for (const file of collectQml(join(ROOT, app, "qml"))) {
                const rel = relative(ROOT, file);
                if (rel.endsWith("/Prefs.qml")) continue;
                const lines = readFileSync(file, "utf8").split("\n");
                lines.forEach((raw, idx) => {
                    const clean = raw
                        .replace(/\/\/.*$/, "")
                        .replace(/"(?:\\.|[^"\\])*"/g, '""')
                        .replace(/'(?:\\.|[^'\\])*'/g, "''");
                    for (const m of clean.matchAll(/(?<![.\w])Prefs\.(\w+)\b/g)) {
                        const prop = m[1] ?? "";
                        if (!members.has(prop) && !prop.endsWith("Changed"))
                            bad.push(`${rel}:${idx + 1}: Prefs.${prop}`);
                    }
                });
            }
        }
        expect(bad).toEqual([]);
    });

    test("every native app C++ QML_SINGLETON property/method reference resolves in its C++ header", () => {
        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        const bad: string[] = [];
        for (const app of apps) {
            const srcDir = join(ROOT, app, "src");
            if (!existsSync(srcDir)) continue;
            const singletons = new Map<string, Set<string>>();
            for (const entry of readdirSync(srcDir)) {
                if (!entry.endsWith(".h")) continue;
                const hSrc = readFileSync(join(srcDir, entry), "utf8");
                if (!hSrc.includes("QML_SINGLETON")) continue;
                const cm = hSrc.match(/\bclass\s+(\w+)\s*:/);
                if (!cm) continue;
                const cls = cm[1] ?? "";
                const members = new Set<string>(["objectName", "parent", "children", "connect", "disconnect"]);
                for (const m of hSrc.matchAll(/Q_PROPERTY\s*\(\s*[\w:<>*&\s]+?\s+(\w+)\s+(?:READ|MEMBER|WRITE)/g))
                    members.add(m[1] ?? "");
                for (const m of hSrc.matchAll(/Q_INVOKABLE\s+[^;()]+?\b(\w+)\s*\(/g))
                    members.add(m[1] ?? "");
                const sigMatch = hSrc.match(/(?:Q_SIGNALS|signals)\s*:([\s\S]*?)(?:private:|public:|protected:|\};)/);
                if (sigMatch && sigMatch[1]) {
                    for (const m of sigMatch[1].matchAll(/\bvoid\s+(\w+)\s*\(/g))
                        members.add(m[1] ?? "");
                }
                const slotMatch = hSrc.match(/(?:public\s+Q_SLOTS|public\s+slots)\s*:([\s\S]*?)(?:private:|public:|protected:|Q_SIGNALS:|signals:|\};)/);
                if (slotMatch && slotMatch[1]) {
                    for (const m of slotMatch[1].matchAll(/\b(?:void|bool|int|QString|QVariant\w*)\s+(\w+)\s*\(/g))
                        members.add(m[1] ?? "");
                }
                // Enum values exposed with Q_ENUM
                for (const em of hSrc.matchAll(/\benum\s+(?:class\s+)?(\w+)\s*\{([^}]*)\}/g)) {
                    members.add(em[1] ?? "");
                    for (const ev of (em[2] ?? "").split(",")) {
                        const nm = ev.trim().match(/^(\w+)/);
                        if (nm) members.add(nm[1] ?? "");
                    }
                }
                singletons.set(cls, members);
            }
            if (singletons.size === 0) continue;
            for (const file of collectQml(join(ROOT, app, "qml"))) {
                const rel = relative(ROOT, file);
                const lines = readFileSync(file, "utf8").split("\n");
                lines.forEach((raw, idx) => {
                    const clean = raw
                        .replace(/\/\/.*$/, "")
                        .replace(/"(?:\\.|[^"\\])*"/g, '""')
                        .replace(/'(?:\\.|[^'\\])*'/g, "''");
                    for (const [cls, members] of singletons) {
                        const re = new RegExp(`(?<![.\\w])${cls}\\.(\\w+)\\b`, "g");
                        for (const m of clean.matchAll(re)) {
                            const prop = m[1] ?? "";
                            if (!members.has(prop) && !prop.endsWith("Changed"))
                                bad.push(`${rel}:${idx + 1}: ${cls}.${prop}`);
                        }
                    }
                });
            }
        }
        expect(bad).toEqual([]);
    });

    test("every mounted *Sheet in native app windows declares assigned parent props and open() when called", () => {
        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        const bad: string[] = [];
        for (const app of apps) {
            const qmlDir = join(ROOT, app, "qml");
            if (!existsSync(qmlDir)) continue;
            const files = collectQml(qmlDir);
            const byName = new Map<string, string>();
            for (const f of files) {
                const bn = f.split("/").pop() ?? "";
                if (bn.endsWith(".qml")) byName.set(bn.slice(0, -4), f);
            }
            const collectCombinedSource = (compName: string, seen = new Set<string>()): string => {
                if (seen.has(compName)) return "";
                seen.add(compName);
                const p = byName.get(compName) ?? (existsSync(join(ROOT, "kit", `${compName}.qml`)) ? join(ROOT, "kit", `${compName}.qml`) : "");
                if (!p) return "";
                const src = readFileSync(p, "utf8");
                const rootMatch = src.match(/^\s*([A-Z][A-Za-z0-9_]*)\s*\{/m);
                const base = rootMatch ? rootMatch[1] ?? "" : "";
                return src + "\n" + (base && base !== compName ? collectCombinedSource(base, seen) : "");
            };
            for (const f of files) {
                if (!f.endsWith("Window.qml")) continue;
                const rel = relative(ROOT, f);
                const src = readFileSync(f, "utf8");
                for (const m of src.matchAll(/^\s+([A-Z][A-Za-z0-9_]*Sheet)\s*\{([^{}]*)\}/gm)) {
                    const cname = m[1] ?? "";
                    const body = m[2] ?? "";
                    if (!byName.has(cname)) continue;
                    const csrc = collectCombinedSource(cname);
                    for (const pm of body.matchAll(/^\s+(finder|window|doc|owner|app|win)\s*:/gm)) {
                        const prop = pm[1] ?? "";
                        if (!new RegExp(`property\\s+(?:list<[^>]+>|\\S+)\\s+${prop}\\b`).test(csrc))
                            bad.push(`${rel}: assigns ${prop}: on ${cname} which does not declare it`);
                    }
                    const idm = body.match(/\bid\s*:\s*(\w+)/);
                    if (idm) {
                        const cid = idm[1] ?? "";
                        if (new RegExp(`\\b${cid}\\.open\\(`).test(src) && !/\bfunction\s+open\s*\(/.test(csrc))
                            bad.push(`${rel}: calls ${cid}.open() on ${cname} which has no function open()`);
                    }
                }
            }
        }
        expect(bad).toEqual([]);
    });

    test("every mounted modal sheet/card/dialog in native app windows defaults hidden and leaks no unguarded 'do not localize' strings", () => {
        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        const hiddenRoots = new Set(["Window", "Popup", "Dialog", "Menu", "Platform.Menu", "Sheet", "SheetWindow", "SheetOverlay", "ModalSheet"]);
        const bad: string[] = [];
        for (const app of apps) {
            const qmlDir = join(ROOT, app, "qml");
            if (!existsSync(qmlDir)) continue;
            const files = collectQml(qmlDir);
            const mounted = new Map<string, string[]>();
            for (const f of files) {
                if (!f.endsWith("Window.qml")) continue;
                const src = readFileSync(f, "utf8");
                for (const m of src.matchAll(/^\s+([A-Z][A-Za-z0-9_]*(?:Sheet|Card|Dialog|Modal|Alert|Popover))\s*\{/gm)) {
                    const comp = m[1] ?? "";
                    const cand = join(qmlDir, `${comp}.qml`);
                    if (existsSync(cand)) {
                        const list = mounted.get(cand) ?? [];
                        list.push(f);
                        mounted.set(cand, list);
                    }
                }
            }
            for (const [cand, owners] of mounted) {
                const rel = relative(ROOT, cand);
                const src = readFileSync(cand, "utf8");
                // 1) Guard against unguarded "do not localize" / "<DNL>" on mounted sheets
                src.split("\n").forEach((line, idx) => {
                    if (/do not localize|<DNL>/i.test(line) && !line.includes("matchNib") && !line.trim().startsWith("//"))
                        bad.push(`${rel}:${idx + 1}: unguarded placeholder "${line.trim().slice(0, 80)}"`);
                });
                // 2) Guard against visual-root sheets accidentally visible on launch
                const rm = src.match(/^([A-Za-z0-9_.]+)\s*\{/m);
                const rtype = rm ? (rm[1] ?? "") : "";
                if (hiddenRoots.has(rtype)) continue;
                const hasRootVis = /^\s{2,4}visible\s*:/m.test(src);
                const hasInnerPopup = /^\s{2,4}(?:Window|Popup|Dialog|SheetWindow|ModalSheet)\s*\{/m.test(src);
                const comp = cand.split("/").pop()!.slice(0, -4);
                const ownerControlsVis = owners.some(o => {
                    const osrc = readFileSync(o, "utf8");
                    const idx = osrc.indexOf(`${comp} {`);
                    if (idx < 0) return false;
                    // Either the mount itself sets visible: or an enclosing container within 40 lines sets visible:
                    const before = osrc.slice(Math.max(0, idx - 1400), idx + 300);
                    return /\bvisible\s*:/.test(before);
                });
                if (!hasRootVis && !hasInnerPopup && !ownerControlsVis)
                    bad.push(`${rel}: root ${rtype} has no visible: binding and is mounted without hidden parent`);
            }
        }
        expect(bad).toEqual([]);
    });

    test("shell, settings, and all 15 native apps bind all 5 macOS Accessibility Display & Motion flags on Theme", () => {
        const flags = [
            "reduceMotion",
            "increaseContrast",
            "showBorders",
            "reduceTransparency",
            "differentiateWithoutColor",
        ];
        const missing: string[] = [];
        const checkAll = (rel: string) => {
            const src = readFileSync(join(ROOT, rel), "utf8");
            for (const f of flags) {
                if (!src.includes(`property: "${f}"`))
                    missing.push(`${rel} missing Theme.${f} binding`);
            }
        };

        checkAll("shell/shell.qml");

        const appsWithAppearance = [
            "activity-monitor", "calendar", "disk-utility", "files", "fontbook",
            "notes", "photos", "preview-app", "reminders", "settings", "textedit",
        ];
        for (const app of appsWithAppearance)
            checkAll(`${app}/qml/Appearance.qml`);

        const appsWithWindowBinding: Array<[string, string]> = [
            ["calculator", "CalculatorWindow.qml"],
            ["mail", "MailWindow.qml"],
            ["messages", "MessagesWindow.qml"],
            ["music", "MusicWindow.qml"],
        ];
        for (const [app, win] of appsWithWindowBinding)
            checkAll(`${app}/qml/${win}`);

        expect(missing).toEqual([]);
    });

    test("all 15 apps, Settings, and core Kit panels consume live Increase Contrast / Show Borders and zero shell SpringAnimation lacks Reduce Motion", () => {
        const missing: string[] = [];
        const surfaceFiles = [
            "files/qml/Finder.qml",
            "settings/qml/Look.qml",
            "notes/qml/Look.qml",
            "calendar/qml/Look.qml",
            "reminders/qml/Look.qml",
            "textedit/qml/Look.qml",
            "preview-app/qml/Look.qml",
            "photos/qml/Look.qml",
            "disk-utility/qml/Look.qml",
            "activity-monitor/qml/Look.qml",
            "fontbook/qml/Look.qml",
            "mail/qml/Look.qml",
            "messages/qml/Look.qml",
            "music/qml/Look.qml",
            "calculator/qml/Key.qml",
            "kit/AboutWindow.qml",
            "kit/PreferencesWindow.qml",
            "kit/SavePanel.qml",
            "kit/PrintPanel.qml",
            "kit/FontPanel.qml",
            "kit/ColorPanel.qml",
            "kit/FindReplacePanel.qml",
            "kit/DocumentTitlebarPopover.qml",
        ];
        for (const rel of surfaceFiles) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Theme.increaseContrast") && !src.includes("Theme.showBorders"))
                missing.push(`${rel} does not style Theme.increaseContrast or Theme.showBorders`);
        }

        for (const file of collectQml(join(ROOT, "shell"))) {
            const rel = relative(ROOT, file);
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (line.includes("SpringAnimation")) {
                    const ctx = lines.slice(Math.max(0, idx - 2), idx + 3).join("\n");
                    if (!ctx.includes("reduceMotion"))
                        missing.push(`${rel}:${idx + 1}: SpringAnimation not gated on reduceMotion`);
                }
            });
        }
        expect(missing).toEqual([]);
    });

    test("zero ungated Behavior on animations exist repo-wide and all 14 main app search fields provide native right-click context menus", () => {
        const ungated: string[] = [];
        const roots = [
            "shell", "session", "kit", "settings", "files",
            "activity-monitor", "calculator", "calendar", "disk-utility", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "textedit",
        ];
        for (const r of roots) {
            const dir = join(ROOT, r);
            if (!existsSync(dir)) continue;
            for (const file of collectQml(dir)) {
                const rel = relative(ROOT, file);
                const lines = readFileSync(file, "utf8").split("\n");
                lines.forEach((line, idx) => {
                    if (line.includes("Behavior on")) {
                        const chunk = lines.slice(idx, idx + 6).join("\n");
                        if (!chunk.includes("reduceMotion") && !chunk.includes("ReduceMotion") && !chunk.includes("longDuration"))
                            ungated.push(`${rel}:${idx + 1}: ${line.trim()}`);
                    }
                });
            }
        }
        expect(ungated).toEqual([]);

        const searchFiles = [
            "files/qml/SearchField.qml",
            "settings/qml/SearchField.qml",
            "activity-monitor/qml/SearchField.qml",
            "fontbook/qml/SearchField.qml",
            "preview-app/qml/SearchField.qml",
            "textedit/qml/FindBar.qml",
            "calendar/qml/Toolbar.qml",
            "reminders/qml/Toolbar.qml",
            "photos/qml/Toolbar.qml",
            "notes/qml/Toolbar.qml",
            "mail/qml/MailWindow.qml",
            "messages/qml/MessagesWindow.qml",
            "music/qml/MusicWindow.qml",
            "calculator/qml/HistorySidebar.qml",
        ];
        const missingMenu: string[] = [];
        for (const rel of searchFiles) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Qt.RightButton") || !src.includes("Platform.Menu"))
                missingMenu.push(`${rel} missing right-click Platform.Menu`);
        }
        expect(missingMenu).toEqual([]);
    });

    test("shared Settings/Kit controls support Full Keyboard Access and core modal/smart sheets provide native right-click edit menus & Escape dismissal", () => {
        const missing: string[] = [];
        const fkaControls = [
            "settings/qml/PopUpButton.qml",
            "settings/qml/PushButton.qml",
            "settings/qml/Switch.qml",
            "settings/qml/CheckBox.qml",
            "settings/qml/HelpButton.qml",
            "settings/qml/InfoButton.qml",
            "settings/qml/Segmented.qml",
            "kit/PrefPopup.qml",
            "kit/PrefCheck.qml",
            "kit/PrefRadio.qml",
        ];
        for (const rel of fkaControls) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab: true"))
                missing.push(`${rel} missing activeFocusOnTab: true`);
            if (!src.includes("activeFocus"))
                missing.push(`${rel} missing activeFocus ring`);
        }
        const popupMenuSrc = readFileSync(join(ROOT, "settings/qml/PopupMenu.qml"), "utf8");
        if (!popupMenuSrc.includes("typeAhead("))
            missing.push("settings/qml/PopupMenu.qml missing typeAhead()");

        const modalSheets = [
            "disk-utility/qml/EraseSheet.qml",
            "disk-utility/qml/CreateImageSheet.qml",
            "fontbook/qml/SmartCollectionSheet.qml",
            "mail/qml/SmartMailboxSheet.qml",
            "mail/qml/ComposeSheet.qml",
            "mail/qml/AccountSheet.qml",
            "music/qml/SmartPlaylistSheet.qml",
            "photos/qml/SmartAlbumSheet.qml",
            "photos/qml/ExportSheet.qml",
            "photos/qml/AdjustDateTimeSheet.qml",
            "notes/qml/FolderSheet.qml",
            "notes/qml/LockSheet.qml",
            "files/qml/GoToCard.qml",
            "files/qml/ConnectToCard.qml",
            "files/qml/BulkRenameCard.qml",
            "messages/qml/NewChatSheet.qml",
            "messages/qml/ConnectSheet.qml",
            "reminders/qml/ListSheet.qml",
            "calendar/qml/CalendarSheet.qml",
            "preview-app/qml/SizeCard.qml",
            "kit/PageSetupPanel.qml",
            "kit/AlertWindow.qml",
            "kit/SpellingPanel.qml",
        ];
        for (const rel of modalSheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Qt.RightButton") || !src.includes("Platform.Menu"))
                missing.push(`${rel} missing right-click Platform.Menu`);
        }
        expect(missing).toEqual([]);
    });

    test("100% of shell GlassPane surfaces, visible shell views, session Lock/Mission/Switcher & shared app sheets enforce live Accessibility & edit-menu parity", () => {
        const missing: string[] = [];

        // Every GlassPane in shell/ must be gated on reduceTransparency
        for (const file of collectQml(join(ROOT, "shell"))) {
            const src = readFileSync(file, "utf8");
            if (src.includes("GlassPane") && !src.includes("reduceTransparency"))
                missing.push(`${relative(ROOT, file)} has GlassPane without reduceTransparency gate`);
        }

        // 100% of visible shell surfaces support increaseContrast / showBorders
        const shellSurfaces = [
            "shell/Glass.qml",
            "shell/MenuBar.qml",
            "shell/Dock.qml",
            "shell/ControlCenter.qml",
            "shell/StatusPopover.qml",
            "shell/NotificationCenter.qml",
            "shell/Search.qml",
            "shell/StageStrip.qml",
            "shell/ConfirmDialog.qml",
            "shell/ForceQuit.qml",
            "shell/DesktopViewOptions.qml",
            "shell/PushButton.qml",
            "shell/EmojiPicker.qml",
            "shell/ScreenshotBar.qml",
            "shell/TilePopover.qml",
            "shell/MenuView.qml",
            "shell/StackFan.qml",
            "shell/StackList.qml",
            "shell/StackGrid.qml",
            "shell/NotificationCard.qml",
            "shell/HudPanel.qml",
            "shell/Installer.qml",
        ];
        for (const rel of shellSurfaces) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("increaseContrast") && !src.includes("highContrast"))
                missing.push(`${rel} missing increaseContrast/highContrast border styling`);
        }

        // Session Lock/Login, Mission Control & ⌘Tab Switcher live Accessibility sync
        const sessionSurfaces = [
            "packaging/sddm-theme/Main.qml",
            "session/plasma-shell/org.ambrosia.desktop/contents/lockscreen/LockScreen.qml",
            "session/kwin-effects/ambrosia_mission/contents/ui/MissionScreen.qml",
            "session/kwin-effects/ambrosia_mission/contents/ui/SpacesBar.qml",
            "session/kwin-effects/ambrosia_mission/contents/ui/WindowLabel.qml",
            "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/WindowSwitcher.qml",
            "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/SwitcherStrip.qml",
        ];
        for (const rel of sessionSurfaces) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("increaseContrast") || !src.includes("showBorders"))
                missing.push(`${rel} missing increaseContrast/showBorders sync`);
        }

        // Secondary sheets, shared base sheets & high-traffic cards
        const extraMenuSheets = [
            "notes/qml/SmartFolderComposerSheet.qml",
            "notes/qml/RenameSheet.qml",
            "notes/qml/LinkCard.qml",
            "disk-utility/qml/PartitionSheet.qml",
            "disk-utility/qml/AddApfsVolumeSheet.qml",
            "disk-utility/qml/ResizeImageSheet.qml",
            "mail/qml/LinkSheet.qml",
            "mail/qml/RuleEditorSheet.qml",
            "mail/qml/NewMailboxSheet.qml",
            "settings/qml/ChooserSheet.qml",
            "settings/qml/KeyboardPage.qml",
            "textedit/qml/SheetField.qml",
        ];
        for (const rel of extraMenuSheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Qt.RightButton") || !src.includes("Platform.Menu"))
                missing.push(`${rel} missing right-click Platform.Menu`);
            if (!src.includes("increaseContrast"))
                missing.push(`${rel} missing increaseContrast styling`);
        }

        const extraA11yCards = [
            "mail/qml/RemindMeSheet.qml",
            "settings/qml/Sheet.qml",
            "textedit/qml/Sheet.qml",
            "calendar/qml/EventCard.qml",
            "reminders/qml/InfoCard.qml",
            "files/qml/ViewOptionsCard.qml",
            "preview-app/qml/AdjustColorCard.qml",
            "preview-app/qml/ProfileCard.qml",
        ];
        for (const rel of extraA11yCards) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("increaseContrast") || !src.includes("showBorders"))
                missing.push(`${rel} missing increaseContrast/showBorders styling`);
        }

        expect(missing).toEqual([]);
    });

    test("100% repo-wide GlassPane files respect reduceTransparency, all mounted app text sheets have edit menus & a11y, and KDecoration3/MenuBar/KeyboardShortcuts preserve parity", () => {
        const missing: string[] = [];

        // Every GlassPane across shell, session, settings, files & all native apps must gate on reduceTransparency
        const roots = ["shell", "session", "settings", "files", "kit"];
        for (const r of roots) {
            for (const file of collectQml(join(ROOT, r))) {
                const src = readFileSync(file, "utf8");
                if (src.includes("GlassPane") && !src.includes("reduceTransparency"))
                    missing.push(`${relative(ROOT, file)} has GlassPane without reduceTransparency gate`);
            }
        }

        // Remaining 25 mounted app text-input sheets completed in R2161–R2165
        const mountedTextSheets = [
            "mail/qml/OutOfOfficeSheet.qml",
            "mail/qml/PreviousRecipientsSheet.qml",
            "mail/qml/ConnectionDoctorSheet.qml",
            "music/qml/EQPresetsSheet.qml",
            "music/qml/PlaylistDescriptionSheet.qml",
            "music/qml/PromptShortStringSheet.qml",
            "music/qml/StoreAuthSheet.qml",
            "calendar/qml/SubscribeSheet.qml",
            "calendar/qml/LocalCalendarInfoSheet.qml",
            "calendar/qml/TimeZoneSheet.qml",
            "calendar/qml/AddHolidaySheet.qml",
            "calendar/qml/AuthSheet.qml",
            "calendar/qml/PasswordSheet.qml",
            "calendar/qml/PublishSheet.qml",
            "calendar/qml/SubscriptionInfoSheet.qml",
            "calendar/qml/GroupInfoSheet.qml",
            "calendar/qml/InspectorTimeZoneSheet.qml",
            "reminders/qml/TemplatesSheet.qml",
            "reminders/qml/TimeZonePickerSheet.qml",
            "notes/qml/AttachmentRenameSheet.qml",
            "notes/qml/NewFolderNameSheet.qml",
            "notes/qml/ImportErrorSheet.qml",
            "disk-utility/qml/ChangePasswordSheet.qml",
            "disk-utility/qml/PasswordEntrySheet.qml",
            "disk-utility/qml/RaidAssistantSheet.qml",
            "files/qml/EncryptDiskSheet.qml",
            "files/qml/DecryptDiskSheet.qml",
            "files/qml/BurnDiscSheet.qml",
            "files/qml/UserGroupSheet.qml",
            "preview-app/qml/SearchPanelSheet.qml",
            "preview-app/qml/SidebarAnnotationsSheet.qml",
        ];
        for (const rel of mountedTextSheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Qt.RightButton") || !src.includes("Platform.Menu"))
                missing.push(`${rel} missing right-click Platform.Menu`);
            if (!src.includes("increaseContrast") || !src.includes("showBorders"))
                missing.push(`${rel} missing increaseContrast/showBorders styling`);
        }

        // KeyboardShortcutsSheet honest read-only reference + Accessibility category + kcm_keys link, Slider FKA focus ring, MenuBar privacy shapes, KDecoration3 contrast
        const kbdSrc = readFileSync(join(ROOT, "settings/qml/KeyboardShortcutsSheet.qml"), "utf8");
        if (!kbdSrc.includes('"accessibility"') || !kbdSrc.includes("kcm_keys") || kbdSrc.includes("customShortcuts"))
            missing.push("settings/qml/KeyboardShortcutsSheet.qml missing accessibility category / kcm_keys link or still writes dead customShortcuts");

        const sliderSrc = readFileSync(join(ROOT, "settings/qml/Slider.qml"), "utf8");
        if (!sliderSrc.includes("slider.activeFocus"))
            missing.push("settings/qml/Slider.qml missing FKA activeFocus ring");

        const decoSrc = readFileSync(join(ROOT, "decoration/src/decoration.cpp"), "utf8");
        if (!decoSrc.includes("IncreaseContrast") || !decoSrc.includes("ShowBorders"))
            missing.push("decoration/src/decoration.cpp missing IncreaseContrast/ShowBorders sync");

        const barSrc = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        if (!barSrc.includes("Theme.differentiateWithoutColor && !bar.cameraInUse"))
            missing.push("shell/MenuBar.qml missing Differentiate Without Color privacy indicator shapes");

        expect(missing).toEqual([]);
    });

    test("QProxyStyle & GTK a11y sync, hover proxy icons, Search/Find bars, Capsules, PopupMenus, Alerts & Kit windows stay wired (R2171–R2179)", () => {
        const missing: string[] = [];

        // QProxyStyle & GTK 3/4 a11y sync
        const styleSrc = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        if (!styleSrc.includes("a11yPrefs()") || !styleSrc.includes("ReduceTransparency"))
            missing.push("style/src/style.cpp missing mtime-cached a11yPrefs() / ReduceTransparency");
        const gtkSrc = readFileSync(join(ROOT, "session/gtk-appearance"), "utf8");
        if (!gtkSrc.includes("ambrosia-a11y-begin") || !gtkSrc.includes("enable-animations"))
            missing.push("session/gtk-appearance missing a11y CSS/portal sync");

        // Hover-reveal proxy icons + ControlCenter privacy shapes + Calculator popovers
        for (const rel of ["files/qml/Toolbar.qml", "preview-app/qml/Toolbar.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("titleHoverRevealed") || !src.includes("showWindowTitleIcons"))
                missing.push(`${rel} missing hover-reveal proxy icon`);
        }
        const teApp = readFileSync(join(ROOT, "textedit/src/app.h"), "utf8");
        const teWin = readFileSync(join(ROOT, "textedit/qml/EditorWindow.qml"), "utf8");
        if (!teApp.includes("showWindowTitleIcons") || !teWin.includes("App.showWindowTitleIcons"))
            missing.push("textedit missing showWindowTitleIcons");
        const ccSrc = readFileSync(join(ROOT, "shell/ControlCenter.qml"), "utf8");
        if (!ccSrc.includes("Theme.differentiateWithoutColor"))
            missing.push("shell/ControlCenter.qml missing Differentiate Without Color privacy shape");
        const upSrc = readFileSync(join(ROOT, "calculator/qml/UnitPicker.qml"), "utf8");
        if (!upSrc.includes("Platform.Menu") || !upSrc.includes("showBorders"))
            missing.push("calculator/qml/UnitPicker.qml missing Platform.Menu or showBorders");

        // Search/Find bars
        for (const rel of ["notes/qml/FindBar.qml", "textedit/qml/FindBar.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Platform.Menu") || !src.includes("Key_Period") || !src.includes("showBorders"))
                missing.push(`${rel} missing edit menu, Cmd+. cancel, or a11y borders`);
        }
        for (const rel of ["files/qml/SearchField.qml", "settings/qml/SearchField.qml", "activity-monitor/qml/SearchField.qml", "fontbook/qml/SearchField.qml", "preview-app/qml/SearchField.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Key_Period"))
                missing.push(`${rel} missing Cmd+. cancel`);
        }

        // All 11 app Capsule.qml components
        const capsules = [
            "activity-monitor/qml/Capsule.qml", "calendar/qml/Capsule.qml", "disk-utility/qml/Capsule.qml",
            "files/qml/Capsule.qml", "fontbook/qml/Capsule.qml", "mail/qml/Capsule.qml",
            "notes/qml/Capsule.qml", "photos/qml/Capsule.qml", "preview-app/qml/Capsule.qml",
            "reminders/qml/Capsule.qml", "settings/qml/Capsule.qml",
        ];
        for (const rel of capsules) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Theme.increaseContrast || Theme.showBorders"))
                missing.push(`${rel} missing Increase Contrast / Show Borders overlay`);
        }

        // All 6 app PopupMenu.qml components
        const popups = [
            "activity-monitor/qml/PopupMenu.qml", "files/qml/PopupMenu.qml", "fontbook/qml/PopupMenu.qml",
            "preview-app/qml/PopupMenu.qml", "settings/qml/PopupMenu.qml", "textedit/qml/PopupMenu.qml",
        ];
        for (const rel of popups) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("typeAhead") || !src.includes("Key_Home") || !src.includes("Key_Period") || !src.includes("showBorders"))
                missing.push(`${rel} missing typeAhead, Home/End, Cmd+., or showBorders`);
        }

        // All 8 app Alert.qml components
        const alerts = [
            "activity-monitor/qml/Alert.qml", "calendar/qml/Alert.qml", "fontbook/qml/Alert.qml",
            "notes/qml/Alert.qml", "photos/qml/Alert.qml", "preview-app/qml/Alert.qml",
            "reminders/qml/Alert.qml", "textedit/qml/Alert.qml",
        ];
        for (const rel of alerts) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("focusedIndex") || !src.includes("Key_Tab") || !src.includes("showBorders"))
                missing.push(`${rel} missing FKA focusedIndex Tab/Space or showBorders`);
        }

        // Shared kit windows & popovers
        const aboutSrc = readFileSync(join(ROOT, "kit/AboutWindow.qml"), "utf8");
        if ((aboutSrc.match(/Shortcut\s*\{/g) || []).length !== 2)
            missing.push("kit/AboutWindow.qml must have exactly 2 non-duplicate Shortcut declarations");
        for (const rel of ["kit/SpellingWindow.qml", "kit/SubstitutionsWindow.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("differentiateWithoutColor") || !src.includes("showBorders"))
                missing.push(`${rel} missing differentiateWithoutColor close glyph or showBorders`);
        }
        const docPop = readFileSync(join(ROOT, "kit/DocumentTitlebarPopover.qml"), "utf8");
        if (!docPop.includes("lockBtn") || !docPop.includes("whereBtn") || !docPop.includes("tagsBox"))
            missing.push("kit/DocumentTitlebarPopover.qml missing FKA Tab/focus ring controls");

        expect(missing).toEqual([]);
    });

    test("100% PushButton/ToolButton FKA, 15/15 main & floating window rims, SettingsWindows, TextEdit panels & NameField password security stay wired (R2181–R2189)", () => {
        const missing: string[] = [];

        // All 10 app PushButton.qml components
        const pushButtons = [
            "activity-monitor/qml/PushButton.qml", "calendar/qml/PushButton.qml", "disk-utility/qml/PushButton.qml",
            "files/qml/PushButton.qml", "fontbook/qml/PushButton.qml", "notes/qml/PushButton.qml",
            "photos/qml/PushButton.qml", "preview-app/qml/PushButton.qml", "reminders/qml/PushButton.qml",
            "textedit/qml/PushButton.qml",
        ];
        for (const rel of pushButtons) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab") || !src.includes("Keys.onSpacePressed") || !src.includes("showBorders"))
                missing.push(`${rel} missing FKA Tab/Space or showBorders`);
        }

        // All 9 app ToolButton.qml components
        const toolButtons = [
            "activity-monitor/qml/ToolButton.qml", "calendar/qml/ToolButton.qml", "disk-utility/qml/ToolButton.qml",
            "files/qml/ToolButton.qml", "fontbook/qml/ToolButton.qml", "notes/qml/ToolButton.qml",
            "photos/qml/ToolButton.qml", "preview-app/qml/ToolButton.qml", "reminders/qml/ToolButton.qml",
        ];
        for (const rel of toolButtons) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab") || !src.includes("Accessible.role") || !src.includes("Keys.onSpacePressed"))
                missing.push(`${rel} missing FKA Tab/Space or Accessible role`);
        }

        // All 15 native main app windows have Increase Contrast / Show Borders outer window rims
        const mainWindows = [
            "activity-monitor/qml/MonitorWindow.qml", "calculator/qml/CalculatorWindow.qml", "calendar/qml/CalendarWindow.qml",
            "disk-utility/qml/DiskUtilityWindow.qml", "files/qml/FinderWindow.qml", "fontbook/qml/FontBookWindow.qml",
            "mail/qml/MailWindow.qml", "messages/qml/MessagesWindow.qml", "music/qml/MusicWindow.qml",
            "notes/qml/NotesWindow.qml", "photos/qml/PhotosWindow.qml", "preview-app/qml/PreviewWindow.qml",
            "reminders/qml/RemindersWindow.qml", "settings/qml/SettingsWindow.qml", "textedit/qml/EditorWindow.qml",
        ];
        for (const rel of mainWindows) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Theme.increaseContrast || Theme.showBorders") && !(src.includes("Theme.increaseContrast") && src.includes("Theme.showBorders")))
                missing.push(`${rel} missing outer window Increase Contrast / Show Borders rim`);
        }

        // Secondary & floating utility/info windows + PanelBar
        const panelBar = readFileSync(join(ROOT, "textedit/qml/PanelBar.qml"), "utf8");
        if (!panelBar.includes("differentiateWithoutColor") || !panelBar.includes("showBorders"))
            missing.push("textedit/qml/PanelBar.qml missing differentiateWithoutColor or showBorders");

        const secondaryWins = [
            "activity-monitor/qml/CpuHistoryWindow.qml", "activity-monitor/qml/CpuUsageWindow.qml",
            "activity-monitor/qml/GpuHistoryWindow.qml", "activity-monitor/qml/InspectorWindow.qml",
            "activity-monitor/qml/SampleWindow.qml", "disk-utility/qml/InfoWindow.qml",
            "files/qml/ClipboardWindow.qml", "files/qml/InfoWindow.qml",
            "fontbook/qml/FontFileWindow.qml", "photos/qml/InfoWindow.qml",
            "textedit/qml/TablePanel.qml", "textedit/qml/PropertiesPanel.qml",
            "textedit/qml/SelectLinePanel.qml", "textedit/qml/EncodingsPanel.qml",
        ];
        for (const rel of secondaryWins) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Ctrl+."))
                missing.push(`${rel} missing Cmd+. close shortcut`);
        }
        const noteWin = readFileSync(join(ROOT, "notes/qml/NoteWindow.qml"), "utf8");
        if (!noteWin.includes("Theme.increaseContrast || Theme.showBorders"))
            missing.push("notes/qml/NoteWindow.qml missing outer window a11y border");

        // App SettingsWindow edit menus & FKA + secure NameField password blocking + AppleAccount 2FA menu
        for (const rel of ["files/qml/SettingsWindow.qml", "fontbook/qml/SettingsWindow.qml", "mail/qml/SettingsWindow.qml", "messages/qml/SettingsWindow.qml", "preview-app/qml/SettingsWindow.qml", "textedit/qml/SettingsWindow.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Platform.Menu"))
                missing.push(`${rel} missing TextInput Platform.Menu`);
        }
        const nf = readFileSync(join(ROOT, "settings/qml/NameField.qml"), "utf8");
        if (!nf.includes("field.echoMode === TextInput.Normal") || !nf.includes("Key_Period"))
            missing.push("settings/qml/NameField.qml missing secure password Cut/Copy guard or Cmd+. revert");
        const aa = readFileSync(join(ROOT, "settings/qml/AppleAccountPage.qml"), "utf8");
        if (!aa.includes("twoFactorMenu"))
            missing.push("settings/qml/AppleAccountPage.qml missing 2FA right-click Paste/Clear menu");

        expect(missing).toEqual([]);
    });

    test("Spotlight Quick Keys & converters, NC Calendar/WorldClock/Weather/Yesterday/Energy, Finder bars, PIM toolbars & Shell AT-SPI a11y stay wired (R2191–R2199)", () => {
        const missing: string[] = [];

        // R2191 Spotlight Quick Keys & R2196 converters
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        for (const key of ['"qn"', '"term"', '"mt"', '"pp"', '"nxt"', '"prv"', '"sv"', '"rt"', '"hc"', '"sb"', '"dwc"']) {
            if (!searchQml.includes(key))
                missing.push(`shell/Search.qml missing Quick Key ${key}`);
        }
        const searchConv = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        for (const tok of ["romanStrM", "uniHexM", "ip2intM", "int2ipM", "brM"]) {
            if (!searchConv.includes(tok))
                missing.push(`shell/search_convert.mjs missing ${tok}`);
        }

        // R2192-R2195 Notification Center widgets & MenuBar Help
        const ncQml = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        if (!ncQml.includes("monthOffset") || !ncQml.includes("precipChance"))
            missing.push("shell/NotificationCenter.qml missing Calendar monthOffset stepper or Weather precipChance");
        const wcMjs = readFileSync(join(ROOT, "shell/nc_worldclock.mjs"), "utf8");
        if (!wcMjs.includes("dayRel") || !wcMjs.includes("Honolulu"))
            missing.push("shell/nc_worldclock.mjs missing dayRel or 30-city expansion");
        for (const rel of ["shell/nc_notes.mjs", "shell/nc_mail.mjs"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes('"Yesterday"'))
                missing.push(`${rel} missing Yesterday timestamp label`);
        }
        const batMjs = readFileSync(join(ROOT, "shell/nc_batteries.mjs"), "utf8");
        if (!batMjs.includes("ghostty") || !batMjs.includes("spotify"))
            missing.push("shell/nc_batteries.mjs missing expanded energy app names");
        const wxMjs = readFileSync(join(ROOT, "shell/nc_weather.mjs"), "utf8");
        if (!wxMjs.includes("sunrise") || !wxMjs.includes("precipChance"))
            missing.push("shell/nc_weather.mjs missing sunrise/sunset/precipChance");

        // R2197 Finder StatusBar, PathBar, TabBar, TabOverview, ScopeBar, QuickLook
        const statusBar = readFileSync(join(ROOT, "files/qml/StatusBar.qml"), "utf8");
        if (!statusBar.includes("nudgeSize") || !statusBar.includes("WheelHandler") || !statusBar.includes("Accessible.Slider"))
            missing.push("files/qml/StatusBar.qml missing slider keyboard/wheel/Accessible");
        const tabBar = readFileSync(join(ROOT, "files/qml/TabBar.qml"), "utf8");
        if (!tabBar.includes("plusDrop") || !tabBar.includes("plusBtn.activeFocus"))
            missing.push("files/qml/TabBar.qml missing drop-to-new-tab or FKA plusBtn");
        const tabOv = readFileSync(join(ROOT, "files/qml/TabOverview.qml"), "utf8");
        if (!tabOv.includes("Keys.onUpPressed") || !tabOv.includes("Keys.onDownPressed") || !tabOv.includes("Qt.Key_T"))
            missing.push("files/qml/TabOverview.qml missing Up/Down grid navigation or Cmd+T");
        const scopeBar = readFileSync(join(ROOT, "files/qml/ScopeBar.qml"), "utf8")
            + "\n" + readFileSync(join(ROOT, "files/qml/SearchScopeSlice.qml"), "utf8");
        if (!scopeBar.includes("saveBtn.activeFocus") || !scopeBar.includes("Accessible.RadioButton"))
            missing.push("files/qml/ScopeBar.qml + SearchScopeSlice.qml missing FKA Save button or Accessible.RadioButton");
        const pathBar = readFileSync(join(ROOT, "files/qml/PathBar.qml"), "utf8");
        if (!pathBar.includes("crumbHover") || !pathBar.includes("Accessible.Button"))
            missing.push("files/qml/PathBar.qml missing hover feedback or Accessible.Button");
        const ql = readFileSync(join(ROOT, "files/qml/QuickLook.qml"), "utf8");
        if (!ql.includes("Close Quick Look") || !ql.includes("Theme.increaseContrast || Theme.showBorders"))
            missing.push("files/qml/QuickLook.qml missing Accessible button names or a11y border");

        // R2198 PIM Toolbars & Search bars
        for (const rel of ["calendar/qml/Toolbar.qml", "photos/qml/Toolbar.qml", "reminders/qml/Toolbar.qml", "notes/qml/Toolbar.qml", "mail/qml/MailWindow.qml", "messages/qml/MessagesWindow.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Key_Period"))
                missing.push(`${rel} missing Cmd+. search cancel`);
        }
        const phTb = readFileSync(join(ROOT, "photos/qml/Toolbar.qml"), "utf8");
        if (!phTb.includes("WheelHandler") || !phTb.includes("sizer.activeFocus"))
            missing.push("photos/qml/Toolbar.qml missing zoom slider FKA or WheelHandler");
        const noTb = readFileSync(join(ROOT, "notes/qml/Toolbar.qml"), "utf8");
        if (!noTb.includes("formatBtn.activeFocus"))
            missing.push("notes/qml/Toolbar.qml missing Aa Format button FKA");

        // R2199 Shell HUDs FKA/wheel & AT-SPI Accessible semantics
        const dvo = readFileSync(join(ROOT, "shell/DesktopViewOptions.qml"), "utf8");
        if (!dvo.includes("WheelHandler") || !dvo.includes("Accessible.Slider") || !dvo.includes("Accessible.CheckBox"))
            missing.push("shell/DesktopViewOptions.qml missing FKA/WheelHandler/Accessible");
        for (const rel of ["shell/StageStrip.qml", "shell/TilePopover.qml", "shell/ControlCenter.qml", "shell/StatusPopover.qml", "shell/EmojiPicker.qml", "shell/Search.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Accessible.role"))
                missing.push(`${rel} missing AT-SPI Accessible.role`);
        }

        expect(missing).toEqual([]);
    });

    test("100% OS Shell/Session AT-SPI & FKA, Utility/Media/Format toolbars, Preview live RemoveBg/Highlight & Music PlayerBar stay wired (R2201–R2209)", () => {
        const missing: string[] = [];

        // R2201-R2202 & R2209: Full Shell & SDDM/Session AT-SPI Accessible coverage
        const shellA11y = [
            "shell/PushButton.qml", "shell/ConfirmDialog.qml", "shell/ForceQuit.qml",
            "shell/MenuBarItem.qml", "shell/MenuView.qml", "shell/ScreenshotBar.qml",
            "shell/Dock.qml", "shell/NotificationCenter.qml", "shell/NotificationCard.qml",
            "shell/StackFan.qml", "shell/StackGrid.qml", "shell/StackList.qml",
            "shell/DesktopIcons.qml", "shell/Welcome.qml", "shell/Installer.qml",
            "shell/HudPanel.qml", "shell/ScreenshotThumb.qml",
            "packaging/sddm-theme/Main.qml",
            "session/kwin-effects/ambrosia_mission/contents/ui/SpacesBar.qml",
            "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/SwitcherStrip.qml",
        ];
        for (const rel of shellA11y) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Accessible.role"))
                missing.push(`${rel} missing AT-SPI Accessible.role`);
        }
        for (const rel of ["shell/PushButton.qml", "shell/ConfirmDialog.qml", "packaging/sddm-theme/Main.qml", "settings/qml/Toolbar.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab"))
                missing.push(`${rel} missing FKA activeFocusOnTab`);
        }

        // R2203 Utility toolbars (Activity Monitor, Disk Utility, Font Book)
        for (const rel of ["activity-monitor/qml/Tabs.qml", "activity-monitor/qml/Toolbar.qml", "disk-utility/qml/Toolbar.qml", "fontbook/qml/Segments.qml", "fontbook/qml/SizeSlider.qml", "fontbook/qml/Toolbar.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab") || !src.includes("Accessible.role"))
                missing.push(`${rel} missing FKA activeFocusOnTab or Accessible.role`);
        }
        const fbSlider = readFileSync(join(ROOT, "fontbook/qml/SizeSlider.qml"), "utf8");
        if (!fbSlider.includes("WheelHandler"))
            missing.push("fontbook/qml/SizeSlider.qml missing WheelHandler");

        // R2204 Preview live Remove Background & PDF Highlight toolbar + Files Open/Save panel bar
        const prevTb = readFileSync(join(ROOT, "preview-app/qml/Toolbar.qml"), "utf8");
        if (!prevTb.includes("toolbar.view.removeBackground()") || !prevTb.includes("toolbar.activeHighlight"))
            missing.push("preview-app/qml/Toolbar.qml missing wired Remove Background or PDF Highlight toolbar");
        const filesTb = readFileSync(join(ROOT, "files/qml/Toolbar.qml"), "utf8");
        if (!filesTb.includes("panelSearchMenu") || !filesTb.includes("pLoc.openLocationPopup"))
            missing.push("files/qml/Toolbar.qml missing Open/Save panel search menu or FKA controls");

        // R2205 Preview MarkupBar & TextEdit FormatBar
        for (const rel of ["preview-app/qml/MarkupBar.qml", "textedit/qml/Segments.qml", "textedit/qml/PopUp.qml", "textedit/qml/ColorWell.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab") || !src.includes("Accessible.role"))
                missing.push(`${rel} missing FKA or Accessible.role`);
        }
        const teSize = readFileSync(join(ROOT, "textedit/qml/SizeField.qml"), "utf8");
        if (!teSize.includes("Keys.onUpPressed") || !teSize.includes("sizeEditMenu"))
            missing.push("textedit/qml/SizeField.qml missing Up/Down stepping or right-click edit menu");

        // R2206-R2207 Music PlayerBar, Calculator Key, Mail/Messages/Music search & toolbars
        const playerBar = readFileSync(join(ROOT, "music/qml/PlayerBar.qml"), "utf8");
        if (!playerBar.includes("showRemaining") || !playerBar.includes("WheelHandler") || !playerBar.includes("activeFocusOnTab"))
            missing.push("music/qml/PlayerBar.qml missing remaining-time toggle, WheelHandler, or FKA");
        const calcKey = readFileSync(join(ROOT, "calculator/qml/Key.qml"), "utf8");
        if (!calcKey.includes("activeFocusOnTab") || !calcKey.includes("Accessible.Button"))
            missing.push("calculator/qml/Key.qml missing FKA or Accessible.Button");
        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        if (!mailWin.includes('label: qsTr("New Message")') || !mailWin.includes("tb.activeFocus"))
            missing.push("mail/qml/MailWindow.qml missing toolbar TBtn FKA");
        const msgWin = readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8");
        if (!msgWin.includes("unreadFilterBtn.activeFocus") || !msgWin.includes("Search Messages"))
            missing.push("messages/qml/MessagesWindow.qml missing sidebar FKA or Accessible search");
        const musWin = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        if (!musWin.includes("Search Music") || !musWin.includes("WheelHandler"))
            missing.push("music/qml/MusicWindow.qml missing Search Music a11y/Escape or fullscreen WheelHandler");

        expect(missing).toEqual([]);
    });

    test("Ambrosia icon theme devices/MIME/utility tiles, Spotlight engineering lookups, Qt/GTK a11y parity & 100% 15-app primary views FKA/AT-SPI stay wired (R2211–R2219)", () => {
        const missing: string[] = [];

        // R2211-R2212 & R2214: 16 device icons, 6 MIME icons, 5 utility app icons & Spotlight tiles
        const iconsSrc = readFileSync(join(ROOT, "design/icons.ts"), "utf8");
        for (const sym of ["drive-harddisk", "computer-laptop", "audio-headphones", "phone", "tablet", "scanner", "audio-input-microphone", "application-epub+zip", "application-x-bittorrent", "accessories-dictionary", "org.kde.kclock", "org.kde.kweather", "org.kde.kaddressbook"]) {
            if (!iconsSrc.includes(sym))
                missing.push(`design/icons.ts missing icon ${sym}`);
        }
        const targetIcons = readFileSync(join(ROOT, "tools/gen/targets/icons.ts"), "utf8");
        if (!targetIcons.includes("devices/scalable"))
            missing.push("tools/gen/targets/icons.ts missing devices/scalable target");
        const spotQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        if (!spotQml.includes("org.kde.kclock") || !spotQml.includes("org.kde.kweather"))
            missing.push("shell/Search.qml missing Clock/Weather Ambrosia tile icons");

        // R2213: Spotlight RAID, Ohm's Law, POSIX signal, errno & ISO week converters
        const spotConv = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        for (const marker of ["raidM", "ohmVaM", "ohmVrM", "sigM", "errM", "isoWkDateM"]) {
            if (!spotConv.includes(marker))
                missing.push(`shell/search_convert.mjs missing ${marker}`);
        }

        // R2215: Qt Reduce Motion indeterminate progress + slider/toolbutton a11y rims & GTK Differentiate Without Color
        const styleSrc = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        if (!styleSrc.includes("!a11yPrefs().reduceMotion") || !styleSrc.includes("bool reduceMotion = false"))
            missing.push("style/src/style.cpp missing Reduce Motion indeterminate progress gate");
        const gtkScript = readFileSync(join(ROOT, "session/gtk-appearance"), "utf8");
        if (!gtkScript.includes("differentiateWithoutColor") || !gtkScript.includes("windowcontrols > button.close:not(:backdrop):not(:disabled)"))
            missing.push("session/gtk-appearance missing Differentiate Without Color traffic-light glyph sync");
        const appQml = readFileSync(join(ROOT, "shell/Appearance.qml"), "utf8");
        if (!appQml.match(/onDifferentiateWithoutColorChanged\(\)[\s\S]{0,160}tellGtk\(\)/))
            missing.push("shell/Appearance.qml onDifferentiateWithoutColorChanged missing tellGtk()");

        // R2216-R2219: 100% of remaining primary mounted views across all 15 native apps have AT-SPI + FKA
        const viewsA11y = [
            "fontbook/qml/Sidebar.qml", "fontbook/qml/ListPane.qml", "fontbook/qml/GridPane.qml",
            "fontbook/qml/SamplesPane.qml", "fontbook/qml/TypefacePage.qml", "fontbook/qml/InfoPane.qml",
            "activity-monitor/qml/Table.qml", "activity-monitor/qml/Panel.qml",
            "disk-utility/qml/DiskPage.qml",
            "files/qml/ListPane.qml", "files/qml/PreviewPane.qml",
            "preview-app/qml/ContactSheetView.qml", "preview-app/qml/PdfView.qml", "preview-app/qml/ImageView.qml",
            "textedit/qml/FindBar.qml",
            "notes/qml/NoteGallery.qml", "notes/qml/AttachmentsBrowser.qml", "notes/qml/LockedNoteView.qml",
            "photos/qml/DuplicatesView.qml",
            "reminders/qml/ColumnsPane.qml",
            "calendar/qml/QuickEventPopover.qml",
            "mail/qml/Sidebar.qml",
            "music/qml/Sidebar.qml", "music/qml/AppleMusicView.qml",
            "calculator/qml/MathNotesPanel.qml",
        ];
        for (const rel of viewsA11y) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Accessible.role"))
                missing.push(`${rel} missing AT-SPI Accessible.role`);
        }
        const fkaViews = [
            "fontbook/qml/TypefacePage.qml", "fontbook/qml/InfoPane.qml",
            "activity-monitor/qml/Table.qml", "activity-monitor/qml/Panel.qml",
            "files/qml/ListPane.qml", "textedit/qml/FindBar.qml",
            "notes/qml/AttachmentsBrowser.qml", "notes/qml/LockedNoteView.qml",
            "photos/qml/DuplicatesView.qml", "reminders/qml/ColumnsPane.qml",
            "mail/qml/Sidebar.qml", "music/qml/Sidebar.qml", "music/qml/AppleMusicView.qml",
            "calculator/qml/MathNotesPanel.qml",
        ];
        for (const rel of fkaViews) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab"))
                missing.push(`${rel} missing FKA activeFocusOnTab`);
        }
        const lockedNote = readFileSync(join(ROOT, "notes/qml/LockedNoteView.qml"), "utf8");
        if (!lockedNote.includes("Accessible.passwordEdit: true") || !lockedNote.includes("pwMenu"))
            missing.push("notes/qml/LockedNoteView.qml missing secure password menu or passwordEdit a11y");

        expect(missing).toEqual([]);
    });

    test("Ambrosia 353-file icon theme expansion, Finder Go Network/iCloud, Settings chrome/tiles, 100% TrafficLights, Spotlight lookups & Shell MenuBar/Popover/NC FKA/AT-SPI stay wired (R2221–R2229)", () => {
        const missing: string[] = [];

        // R2221, R2223, R2229: 18 new app icons, 4 MIME icons, 4 hardware device icons (20 total)
        const iconsSrc = readFileSync(join(ROOT, "design/icons.ts"), "utf8");
        for (const sym of [
            "org.kde.kwalletmanager", "org.kde.krecorder", "org.gnome.Maps", "foliate", "org.gnome.Podcasts",
            "vlc", "org.kde.krdc", "org.kde.kdenlive", "web-browser", "visual-studio-code",
            "libreoffice-calc", "libreoffice-writer", "libreoffice-impress", "org.kde.krita",
            "pamac-manager", "virt-manager", "steam", "audacity",
            "model-gltf-binary", "application-x-desktop", "application-wasm", "application-geo+json",
            "input-gaming", "camera-web", "audio-card", "drive-multidisk",
        ]) {
            if (!iconsSrc.includes(sym))
                missing.push(`design/icons.ts missing ${sym}`);
        }

        // R2222: Finder Go > Network (⇧⌘K, remote:/) & iCloud Drive (⇧⌘I) + SavePanel ⇧⌘I
        const placesCpp = readFileSync(join(ROOT, "files/src/places.cpp"), "utf8");
        if (!placesCpp.includes('remote:/'))
            missing.push("files/src/places.cpp missing remote:/ network place");
        const filesMenu = readFileSync(join(ROOT, "files/qml/MenuBar.qml"), "utf8");
        if (!/text:\s*(?:qsTr\()?"Network"\)?/.test(filesMenu) || !/text:\s*(?:qsTr\()?"iCloud Drive"\)?/.test(filesMenu))
            missing.push("files/qml/MenuBar.qml missing Go > Network or iCloud Drive");
        const finderWin = readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8");
        if (!finderWin.includes('s.startsWith("remote:")') || !finderWin.includes('win.goPlace("icloud")'))
            missing.push("files/qml/FinderWindow.qml missing Network title or ⇧⌘I/⇧⌘K shortcuts");
        const savePanel = readFileSync(join(ROOT, "kit/SavePanel.qml"), "utf8");
        if (!savePanel.includes("Qt.Key_I"))
            missing.push("kit/SavePanel.qml missing ⇧⌘I iCloud Drive shortcut");

        // R2224 & R2227: System Settings core chrome & radio/tile selectors FKA + AT-SPI
        for (const rel of [
            "settings/qml/NavRow.qml", "settings/qml/ServiceRow.qml", "settings/qml/Sidebar.qml",
            "settings/qml/RadioRow.qml", "settings/qml/AppearanceTile.qml", "settings/qml/WallpaperTile.qml",
            "settings/qml/AppearancePage.qml", "settings/qml/DisplaysPage.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab") || !src.includes("Accessible.role"))
                missing.push(`${rel} missing FKA activeFocusOnTab or Accessible.role`);
        }
        for (const rel of ["settings/qml/SearchField.qml", "settings/qml/PopupMenu.qml", "settings/qml/TrafficLights.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Accessible.role"))
                missing.push(`${rel} missing Accessible.role`);
        }

        // R2225: 100% OS-wide TrafficLights, PanelBar & Kit utility windows AT-SPI Close/Minimize/Zoom
        for (const rel of [
            "activity-monitor/qml/TrafficLights.qml", "calendar/qml/TrafficLights.qml",
            "disk-utility/qml/TrafficLights.qml", "files/qml/TrafficLights.qml",
            "fontbook/qml/TrafficLights.qml", "mail/qml/TrafficLights.qml",
            "messages/qml/TrafficLights.qml", "music/qml/TrafficLights.qml",
            "notes/qml/TrafficLights.qml", "photos/qml/TrafficLights.qml",
            "preview-app/qml/TrafficLights.qml", "reminders/qml/TrafficLights.qml",
            "textedit/qml/TrafficLights.qml", "textedit/qml/PanelBar.qml",
            "kit/AboutWindow.qml", "kit/SpellingWindow.qml", "kit/SubstitutionsWindow.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Accessible.Button"))
                missing.push(`${rel} missing AT-SPI Accessible.Button`);
        }

        // R2226: Spotlight umask, pitch/MIDI/Hz, fuel economy, periodic elements & IATA airports
        const spotConv = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        for (const marker of ["umaskM", "noteToMidiM", "midiM", "hzNoteM", "mpgToLM", "elemM", "iataM"]) {
            if (!spotConv.includes(marker))
                missing.push(`shell/search_convert.mjs missing ${marker}`);
        }

        // R2228: Shell MenuBar landmarks, StatusPopover PillSwitch FKA/CheckBox & NC controls
        const mb = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        if (!mb.includes("Accessible.MenuBar") || !mb.includes("Accessible.ToolBar"))
            missing.push("shell/MenuBar.qml missing AT-SPI MenuBar/ToolBar landmarks");
        const sp = readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8");
        if (!sp.includes("Accessible.CheckBox") || !sp.includes("activeFocusOnTab"))
            missing.push("shell/StatusPopover.qml PillSwitch missing FKA or Accessible.CheckBox");
        const nc = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        if (!nc.includes("Resume timer") || !nc.includes("Done editing widgets"))
            missing.push("shell/NotificationCenter.qml missing timer/Edit Widgets AT-SPI or FKA");

        expect(missing).toEqual([]);
    });

    test("Desktop empty-selection keys, Overlay/Stack/Confirm/DVO shortcuts, Finder Deselect/Home/End/Rename, 100% mounted Settings pages FKA, core passwordEdit, 8 Linux app icons, Spotlight lookups & Mail/Music/Reminders keys stay wired (R2231–R2239)", () => {
        const missing: string[] = [];

        // R2231: DesktopIcons empty-selection arrows/Home/End/type-ahead, ⌘N & Finder Go shortcuts
        const desktopIcons = readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8");
        for (const marker of ["Qt.Key_Home", "Qt.Key_End", "Qt.Key_N", "Qt.Key_H", "Accessible.EditableText"]) {
            if (!desktopIcons.includes(marker))
                missing.push(`shell/DesktopIcons.qml missing ${marker}`);
        }

        // R2232: Overlay/Stack shortcuts (⌘↓/⌘O/⌘D/⌥⌘⌫), Help Escape clear, Reduce Motion arrow, DesktopViewOptions/ConfirmDialog/MenuView
        const overlay = readFileSync(join(ROOT, "shell/Overlay.qml"), "utf8");
        for (const marker of ["stack.deleteSelectedImmediately()", "stack.duplicateSelected()", "stack.openSelected()", "!Theme.reduceMotion", "desktopViewOptions.visible"]) {
            if (!overlay.includes(marker))
                missing.push(`shell/Overlay.qml missing ${marker}`);
        }
        const stack = readFileSync(join(ROOT, "shell/Stack.qml"), "utf8");
        if (!stack.includes("function duplicateSelected()") || !stack.includes("function deleteSelectedImmediately()"))
            missing.push("shell/Stack.qml missing duplicateSelected or deleteSelectedImmediately");
        const dvo = readFileSync(join(ROOT, "shell/DesktopViewOptions.qml"), "utf8");
        if (!dvo.includes("Keys.onEscapePressed") || !dvo.includes("Qt.Key_J"))
            missing.push("shell/DesktopViewOptions.qml missing Escape/⌘J dismiss");
        const confirm = readFileSync(join(ROOT, "shell/ConfirmDialog.qml"), "utf8");
        if (!confirm.includes("Accessible.passwordEdit") || !confirm.includes("Keys.onEscapePressed"))
            missing.push("shell/ConfirmDialog.qml missing passwordEdit or Escape dismiss");
        const menuView = readFileSync(join(ROOT, "shell/MenuView.qml"), "utf8");
        if (!menuView.includes('Accessible.name: Tr.t("Search Help")'))
            missing.push("shell/MenuView.qml missing Search Help AT-SPI");

        // R2233: Finder Deselect All (⌥⌘A), Home/End, ⌘M/⌘. & RenameField a11y/menu
        const finderWin = readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8");
        for (const marker of ["Qt.Key_Home", "Qt.Key_End", "deselectAll", "Qt.Key_M", "Save Smart Folder Name"]) {
            if (!finderWin.includes(marker))
                missing.push(`files/qml/FinderWindow.qml missing ${marker}`);
        }
        const filesMenu = readFileSync(join(ROOT, "files/qml/MenuBar.qml"), "utf8");
        if (!/text:\s*(?:qsTr\()?"Deselect All"\)?/.test(filesMenu))
            missing.push("files/qml/MenuBar.qml missing Edit > Deselect All");
        const renameField = readFileSync(join(ROOT, "files/qml/RenameField.qml"), "utf8");
        if (!renameField.includes("Accessible.EditableText") || !renameField.includes("Platform.Menu"))
            missing.push("files/qml/RenameField.qml missing AT-SPI or context menu");

        // R2234 & R2235: 100% of all 44 mounted System Settings pages have FKA + AT-SPI on clickable controls
        const settingsWin = readFileSync(join(ROOT, "settings/qml/SettingsWindow.qml"), "utf8");
        const mountedPages = [...new Set(settingsWin.match(/\b[A-Z][A-Za-z0-9]+Page\b/g) ?? [])];
        for (const pageName of mountedPages) {
            const p = join(ROOT, `settings/qml/${pageName}.qml`);
            if (!existsSync(p)) continue;
            const src = readFileSync(p, "utf8");
            if (src.includes("MouseArea") && (!src.includes("Accessible.") || !src.includes("activeFocusOnTab")))
                missing.push(`settings/qml/${pageName}.qml has MouseArea without Accessible.* or activeFocusOnTab`);
        }

        // R2236: Core system & native app password fields expose Accessible.passwordEdit
        for (const rel of [
            "packaging/sddm-theme/Main.qml",
            "shell/Installer.qml",
            "kit/AlertWindow.qml",
            "kit/SavePanel.qml",
            "settings/qml/NameField.qml",
            "notes/qml/LockSheet.qml",
            "preview-app/qml/PreviewWindow.qml",
            "mail/qml/AccountSheet.qml",
            "messages/qml/ConnectSheet.qml",
            "disk-utility/qml/Sheets.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Accessible.passwordEdit"))
                missing.push(`${rel} missing Accessible.passwordEdit`);
        }

        // R2237: 8 original Apple-style Linux app icons
        const iconsSrc = readFileSync(join(ROOT, "design/icons.ts"), "utf8");
        for (const sym of ["torrent:", "chat:", "backup:", "scanner:", "broadcast:", "dbclient:", "diffmerge:", "newsfeed:"]) {
            if (!iconsSrc.includes(sym))
                missing.push(`design/icons.ts missing ${sym}`);
        }

        // R2238: Spotlight paper sizes, country/dial codes, Kelvin CCT, battery Wh/mAh & NATO phonetic
        const spotConv = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        for (const marker of ["paperM", "countryM", "cctM", "mahWhM", "whMahM", "natoM"]) {
            if (!spotConv.includes(marker))
                missing.push(`shell/search_convert.mjs missing ${marker}`);
        }

        // R2239: Mail, Music & Reminders keyboard navigation & Escape/⌘. dismiss
        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        if (!mailWin.includes("Qt.Key_Home") || (!mailWin.includes("Qt.Key_W") && !mailWin.includes('"Ctrl+W", "Meta+W"')))
            missing.push("mail/qml/MailWindow.qml missing Home/End or ⌘W");
        const musicWin = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        if (!musicWin.includes("win.exitFullScreenPlayer()") || !musicWin.includes("win.queueOpen = false"))
            missing.push("music/qml/MusicWindow.qml missing Escape/⌘. overlay dismiss");
        const remPane = readFileSync(join(ROOT, "reminders/qml/ListPane.qml"), "utf8");
        if (!remPane.includes("Qt.Key_Home") || !remPane.includes("Qt.Key_Period"))
            missing.push("reminders/qml/ListPane.qml missing Home/End or ⌘. cancel");

        expect(missing).toEqual([]);
    });

    test("Photos/Monitor/FontBook/DiskUtil/Preview/TextEdit/Calc/Calendar/Notes/Spotlight/Emoji keys, wp_cursor_shape_v1 v2, GTK infobar/calendar, 8 special folders, Qt QMacStyle hints & 100% Ambrosia Spotlight icons stay wired (R2241–R2249)", () => {
        const missing: string[] = [];

        // R2241: Photos ⌘. fix, Activity Monitor hierarchical Left/Right + ⌘., Font Book ⌘[/Home/End, Disk Utility Escape/⌘.
        const photosWin = readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8");
        if (!photosWin.includes("if (command)") || !photosWin.includes("win.toggleFavorite()"))
            missing.push("photos/qml/PhotosWindow.qml missing ⌘. cancel vs bare . favorite guard");
        const monWin = readFileSync(join(ROOT, "activity-monitor/qml/MonitorWindow.qml"), "utf8");
        if (!monWin.includes("cur.hasChildren && !cur.collapsed") || !monWin.includes("Qt.Key_Period"))
            missing.push("activity-monitor/qml/MonitorWindow.qml missing hierarchical Left/Right or ⌘.");
        const fbWin = readFileSync(join(ROOT, "fontbook/qml/FontBookWindow.qml"), "utf8");
        if (!fbWin.includes("Qt.Key_BracketLeft") || !fbWin.includes("openedStyle = 0"))
            missing.push("fontbook/qml/FontBookWindow.qml missing ⌘[ or style Home/End");
        const duWin = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        if (!duWin.includes("Qt.Key_Escape") || !duWin.includes("Qt.Key_Period"))
            missing.push("disk-utility/qml/DiskUtilityWindow.qml missing Escape/⌘. dismiss");

        // R2242: Preview ⌘. & ContactSheet Home/End, TextEdit plainEdit Tab math accept, Calculator ⌘./Return/Home/End
        const prevWin = readFileSync(join(ROOT, "preview-app/qml/PreviewWindow.qml"), "utf8");
        if (!prevWin.includes("Qt.Key_Period") || !prevWin.includes("contactSheetView.step(-100000, 0)"))
            missing.push("preview-app/qml/PreviewWindow.qml missing ⌘. or ContactSheet Home/End");
        const teWin = readFileSync(join(ROOT, "textedit/qml/EditorWindow.qml"), "utf8");
        if ((teWin.match(/win\.acceptMathSuggestion\(\)/g) ?? []).length < 2)
            missing.push("textedit/qml/EditorWindow.qml plainEdit missing Tab acceptMathSuggestion");
        const calcWin = readFileSync(join(ROOT, "calculator/qml/CalculatorWindow.qml"), "utf8");
        if (!calcWin.includes("Qt.Key_Home") || !calcWin.includes('typed("ac")'))
            missing.push("calculator/qml/CalculatorWindow.qml missing ⌘. clear or history Home/End");

        // R2243: Calendar PageUp/PageDown/Home/⌘., Notes sidebar Home/End/Escape/⌘. & Gallery Home/End/Delete
        const calWin = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
        if (!calWin.includes("Qt.Key_PageUp") || !calWin.includes("win.goToday()"))
            missing.push("calendar/qml/CalendarWindow.qml missing PageUp/PageDown/Home/⌘.");
        const notesWin = readFileSync(join(ROOT, "notes/qml/NotesWindow.qml"), "utf8");
        if (!notesWin.includes("Qt.Key_Home") || !notesWin.includes("Qt.Key_Escape"))
            missing.push("notes/qml/NotesWindow.qml missing sidebar Home/End/Escape/⌘.");
        const notesGal = readFileSync(join(ROOT, "notes/qml/NoteGallery.qml"), "utf8");
        if (!notesGal.includes("Qt.Key_Home") || !notesGal.includes("deleteNote"))
            missing.push("notes/qml/NoteGallery.qml missing Home/End or Delete");

        // R2244: Spotlight Escape-clear-first, Right-accept-ghost, PageUp/PageDown, AT-SPI; EmojiPicker ⌘. clear & AT-SPI
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        for (const marker of ["Qt.Key_PageDown", "Qt.Key_Right", "Accessible.ListItem", 'if (field.text !== "")']) {
            if (!searchQml.includes(marker))
                missing.push(`shell/Search.qml missing ${marker}`);
        }
        const emojiQml = readFileSync(join(ROOT, "shell/EmojiPicker.qml"), "utf8");
        if (!emojiQml.includes('"Show Symbols"') || !emojiQml.includes('else if (text !== "") text = "";'))
            missing.push("shell/EmojiPicker.qml missing Symbols AT-SPI or ⌘. clear-first");

        // R2245: 100% Wayland wp_cursor_shape_v1 v2 (all-resize) & directional arrow cursors
        const cursorsSrc = readFileSync(join(ROOT, "design/cursors.ts"), "utf8");
        for (const marker of ['"all-resize"', "right_ptr:", '"up-arrow":', '"down-arrow":', '"left-arrow":', '"right-arrow":']) {
            if (!cursorsSrc.includes(marker))
                missing.push(`design/cursors.ts missing ${marker}`);
        }

        // R2246: GTK 3 & GTK 4 infobar, calendar & semantic levelbar rules
        const gtkCtrl = readFileSync(join(ROOT, "tools/gen/targets/gtkcontrols.ts"), "utf8");
        for (const marker of ["infobar.warning", "calendar > grid > label.day-number:selected", "levelbar block.filled.low"]) {
            if (!gtkCtrl.includes(marker))
                missing.push(`tools/gen/targets/gtkcontrols.ts missing ${marker}`);
        }

        // R2247: 8 special folder place icons
        const iconsSrc = readFileSync(join(ROOT, "design/icons.ts"), "utf8");
        for (const marker of ['"folder-cloud"', '"folder-development"', '"folder-applications"', '"folder-templates"', '"folder-favorites"', '"folder-locked"', '"folder-books"', '"folder-recent"']) {
            if (!iconsSrc.includes(marker))
                missing.push(`design/icons.ts missing ${marker}`);
        }

        // R2248: Qt QProxyStyle QMacStyle behavior hints
        const styleCpp = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        for (const marker of ["SH_Widget_Animate", "SH_LineEdit_PasswordCharacter", "SH_Slider_AbsoluteSetButtons", "SH_EtchDisabledText", "SH_DitherDisabledText"]) {
            if (!styleCpp.includes(marker))
                missing.push(`style/src/style.cpp missing ${marker}`);
        }

        // R2249: 100% native Ambrosia icons in Spotlight search_convert.mjs (zero Breeze fallbacks)
        const spotConv = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        for (const forbidden of ['icon: "preferences-system-time"', 'icon: "preferences-system-network"', 'icon: "dialog-password"', 'icon: "preferences-desktop-display"', 'icon: "color-management"', 'icon: "text-x-generic"', 'icon: "network-wired"']) {
            if (spotConv.includes(forbidden))
                missing.push(`shell/search_convert.mjs still has Breeze fallback ${forbidden}`);
        }

        expect(missing).toEqual([]);
    });

    test("KWin Reduce Motion, zero-TDZ JS/MJS, 50-city World Clock, 26 device/32 MIME icons, GTK sidebar pills, Batteries/Spotlight & 9 Kit panels/sheets FKA+AT-SPI stay wired (R2251–R2259)", () => {
        const missing: string[] = [];

        // R2251: KWin ambrosia_windows Reduce Motion live reload & ForceQuit primary FKA
        const winEff = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_windows/contents/code/main.js"), "utf8");
        if (!winEff.includes("slideTime = animationTime(350)") || !winEff.includes("if (openTime <= 0 ||") || !winEff.includes("if (slideTime <= 0)"))
            missing.push("ambrosia_windows/contents/code/main.js missing live slideTime or openTime<=0 Reduce Motion gate");
        const fqQml = readFileSync(join(ROOT, "shell/ForceQuit.qml"), "utf8");
        if (!fqQml.includes("activeFocusOnTab: panel.running.length > 0") || !fqQml.includes("Accessible.role: Accessible.Button"))
            missing.push("shell/ForceQuit.qml missing primary button FKA/AT-SPI");

        // R2253: 50-city World Clock (NC + Spotlight)
        const wcJs = readFileSync(join(ROOT, "shell/nc_worldclock.mjs"), "utf8");
        for (const city of ["Auckland", "Dublin", "Stockholm", "Warsaw", "Istanbul", "Johannesburg", "Honolulu", "Anchorage", "Lisbon", "Tel Aviv"]) {
            if (!wcJs.includes(`"${city}"`))
                missing.push(`shell/nc_worldclock.mjs missing ${city}`);
        }

        // R2254: 6 hardware device icons + 3 MIME file kinds
        const iconsSrc = readFileSync(join(ROOT, "design/icons.ts"), "utf8");
        for (const marker of ["router:", "drawingTablet:", "ups:", "mediaPlayer:", "tapeDrive:", "thunderboltDrive:", "notebook:", "packetCapture:", "circuitBoard:"]) {
            if (!iconsSrc.includes(marker))
                missing.push(`design/icons.ts missing ${marker}`);
        }

        // R2255: GTK 3 & GTK 4 navigation sidebar pills, expanders, paned splitters & dialogs
        const gtkCtrl = readFileSync(join(ROOT, "tools/gen/targets/gtkcontrols.ts"), "utf8");
        for (const marker of ["list.navigation-sidebar > row:selected", "placessidebar row:selected", "expander > title", "toast {", "messagedialog .dialog-action-area button"]) {
            if (!gtkCtrl.includes(marker))
                missing.push(`tools/gen/targets/gtkcontrols.ts missing ${marker}`);
        }

        // R2256: Batteries tablet/watch/speaker kinds, remaining time hover & expanded energy apps
        const batJs = readFileSync(join(ROOT, "shell/nc_batteries.mjs"), "utf8");
        for (const marker of ["formatUpowerTime", "timeLeft", '"Llama Server"', '"LibreOffice"']) {
            if (!batJs.includes(marker))
                missing.push(`shell/nc_batteries.mjs missing ${marker}`);
        }
        const ncQml = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        if (!ncQml.includes("batMouse.containsMouse && ringCol.modelData.timeLeft"))
            missing.push("shell/NotificationCenter.qml missing Batteries remaining-time hover");

        // R2257: Spotlight service-name port lookup, dB gain, transfer time, prime factorization, GCD/LCM & duration math
        const spotConv = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        for (const marker of ["portAliases", "const dbM =", "const dlM =", "const facM =", "const gcdM =", "const durOpM ="]) {
            if (!spotConv.includes(marker))
                missing.push(`shell/search_convert.mjs missing ${marker}`);
        }

        // R2258–R2259: 9 shared Kit panels & sheets FKA + AT-SPI + Cmd+.
        for (const rel of [
            "kit/FindReplacePanel.qml",
            "kit/CustomizeToolbarSheet.qml",
            "kit/MoveDocumentSheet.qml",
            "kit/SpellingPanel.qml",
            "kit/SubstitutionsPanel.qml",
            "kit/DocumentConflictSheet.qml",
            "kit/ExceptionAlertSheet.qml",
            "kit/SpellingLanguagesSheet.qml",
            "kit/ColorListRenameSheet.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab:") || !src.includes("Accessible.role:") || !src.includes("focusRing"))
                missing.push(`${rel} missing FKA focusRing or AT-SPI Accessible.role`);
        }

        expect(missing).toEqual([]);
    });

    test("zero QML files assign Theme.accent QtObject directly without a color member (.bg/.fg/.pressed/.text/.highlight)", () => {
        const bad: string[] = [];
        const roots = [
            "shell", "session", "kit", "settings", "files",
            "activity-monitor", "calculator", "calendar", "disk-utility", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "textedit", "packaging/sddm-theme",
        ];
        for (const r of roots) {
            const dir = join(ROOT, r);
            if (!existsSync(dir)) continue;
            for (const file of collectQml(dir)) {
                const rel = relative(ROOT, file);
                const lines = readFileSync(file, "utf8").split("\n");
                lines.forEach((line, idx) => {
                    if (line.trim().startsWith("//")) return;
                    if (/\bTheme\.accent\b(?!\s*\.)/.test(line))
                        bad.push(`${rel}:${idx + 1}: ${line.trim().slice(0, 100)}`);
                });
            }
        }
        expect(bad).toEqual([]);
    });

    test("zero QML files call non-existent ctx.roundRect(), 7-arg HTML5 ctx.ellipse(), or invalid Theme.accent members", () => {
        const bad: string[] = [];
        const validAccent = new Set(["bg", "fg", "pressed", "text", "highlight"]);
        const roots = [
            "shell", "session", "kit", "settings", "files",
            "activity-monitor", "calculator", "calendar", "disk-utility", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "textedit", "packaging/sddm-theme",
        ];
        for (const r of roots) {
            const dir = join(ROOT, r);
            if (!existsSync(dir)) continue;
            for (const file of collectQml(dir)) {
                const rel = relative(ROOT, file);
                const lines = readFileSync(file, "utf8").split("\n");
                lines.forEach((line, idx) => {
                    if (line.trim().startsWith("//")) return;
                    if (/\bctx\.roundRect\s*\(/.test(line))
                        bad.push(`${rel}:${idx + 1}: ctx.roundRect (use 6-arg ctx.roundedRect)`);
                    for (const m of line.matchAll(/\bctx\.ellipse\s*\(([^)]*)\)/g)) {
                        const argc = (m[1] ?? "").split(",").map(s => s.trim()).filter(Boolean).length;
                        if (argc !== 4)
                            bad.push(`${rel}:${idx + 1}: ctx.ellipse argc=${argc} (Qt Context2D takes 4 args)`);
                    }
                    for (const m of line.matchAll(/\bTheme\.accent\.(\w+)\b/g)) {
                        if (!validAccent.has(m[1] ?? ""))
                            bad.push(`${rel}:${idx + 1}: invalid Theme.accent.${m[1]}`);
                    }
                });
            }
        }
        expect(bad).toEqual([]);
    });

    test("100% of QML password fields repo-wide declare Accessible.passwordEdit so screen readers never echo secrets", () => {
        const missing: string[] = [];
        const roots = [
            "shell", "session", "kit", "settings", "files",
            "activity-monitor", "calculator", "calendar", "disk-utility", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "textedit", "packaging/sddm-theme",
        ];
        for (const r of roots) {
            const dir = join(ROOT, r);
            if (!existsSync(dir)) continue;
            for (const file of collectQml(dir)) {
                const rel = relative(ROOT, file);
                const lines = readFileSync(file, "utf8").split("\n");
                lines.forEach((line, idx) => {
                    const trimmed = line.trim();
                    if (trimmed.startsWith("//") || trimmed.includes("input.echoMode:")) return;
                    if (/\bechoMode\s*:.*TextInput\.Password/.test(trimmed)) {
                        const ctx = lines.slice(Math.max(0, idx - 12), Math.min(lines.length, idx + 15)).join("\n");
                        if (!ctx.includes("Accessible.passwordEdit"))
                            missing.push(`${rel}:${idx + 1}: ${trimmed.slice(0, 90)}`);
                    }
                });
            }
        }
        expect(missing).toEqual([]);
    });

    test("100% Kit panels/sheets FKA+AT-SPI, 8 pro Linux app icons, macOS GTK settings sync, MenuBar Services, mimeapps & Desktop shortcuts stay wired (R2261–R2269)", () => {
        const missing: string[] = [];

        // R2261–R2262: Remaining 9 Kit sheets/panes/banners FKA + AT-SPI
        for (const rel of [
            "kit/CertDisplaySheet.qml",
            "kit/CertGroupSheet.qml",
            "kit/CertTrustSheet.qml",
            "kit/ChooseIdentitySheet.qml",
            "kit/PasswordAssistantPane.qml",
            "kit/PdfExportAccessory.qml",
            "kit/ProgressPanel.qml",
            "kit/SharedServerBanner.qml",
            "kit/SharedServerView.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("activeFocusOnTab:") || !src.includes("Accessible.role:") || !src.includes("focusRing"))
                missing.push(`${rel} missing FKA focusRing or AT-SPI Accessible.role`);
        }

        // R2266: 8 pro Linux app icons
        const iconsSrc = readFileSync(join(ROOT, "design/icons.ts"), "utf8");
        for (const k of ["vpn:", "ftpClient:", "markdown:", "cad3d:", "photoRaw:", "apiClient:", "colorMeter:", "hexEditor:"]) {
            if (!iconsSrc.includes(k))
                missing.push(`design/icons.ts missing ${k}`);
        }

        // R2267: session/gtk-appearance macOS mnemonics, dialog button order, cursor size & portal sync
        const gtkApp = readFileSync(join(ROOT, "session/gtk-appearance"), "utf8");
        for (const marker of ["gtk-enable-mnemonics false", "gtk-alternative-button-order true", "gtk-cursor-theme-size", "accent-color", "clock-format"]) {
            if (!gtkApp.includes(marker))
                missing.push(`session/gtk-appearance missing ${marker}`);
        }

        // R2268: MenuBar Services & mimeapps.list URL schemes/formats
        const mbQml = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        for (const marker of ['"Extract Text from Screen"', '"Pick Screen Color"', '"Search Web for Clipboard"']) {
            if (!mbQml.includes(marker))
                missing.push(`shell/MenuBar.qml Services missing ${marker}`);
        }
        const mimeList = readFileSync(join(ROOT, "session/xdg/mimeapps.list"), "utf8");
        for (const marker of ["x-scheme-handler/webcal=", "x-scheme-handler/sms=", "application/json=", "audio/aiff="]) {
            if (!mimeList.includes(marker))
                missing.push(`session/xdg/mimeapps.list missing ${marker}`);
        }

        // R2269: DesktopIcons natural sorting & Finder shortcuts
        const deskQml = readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8");
        for (const marker of ['numeric: true, sensitivity: "base"', '"applications:/"', '"recentlyused:/"', "Qt.Key_Backspace"]) {
            if (!deskQml.includes(marker))
                missing.push(`shell/DesktopIcons.qml missing ${marker}`);
        }

        expect(missing).toEqual([]);
    });

    test("every Meta+Ctrl+<key> app shortcut has a matching keyd command-control rule and ⌥⌘M reaches apps", () => {
        const cc = readFileSync(join(ROOT, "packaging/keyd/command-control"), "utf8");
        const co = readFileSync(join(ROOT, "packaging/keyd/command-option"), "utf8");
        const apps = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        const missing: string[] = [];
        const seenKeys = new Set<string>();
        for (const app of apps) {
            const qmlDir = join(ROOT, app, "qml");
            if (!existsSync(qmlDir)) continue;
            for (const file of collectQml(qmlDir)) {
                const src = readFileSync(file, "utf8");
                for (const m of src.matchAll(/\b(?:Meta\+Ctrl|Ctrl\+Meta)\+([A-Za-z0-9])\b/g)) {
                    const key = (m[1] ?? "").toLowerCase();
                    if (!key || seenKeys.has(key)) continue;
                    seenKeys.add(key);
                    const re = new RegExp(`^${key}\\s*=\\s*C-M-${key}\\b`, "m");
                    if (!re.test(cc))
                        missing.push(`packaging/keyd/command-control missing "${key} = C-M-${key}" (used in ${relative(ROOT, file)})`);
                }
            }
        }
        if (!/^m\s*=\s*C-A-m\b/m.test(co))
            missing.push('packaging/keyd/command-option missing "m = C-A-m" (Messages Hide Alerts)');
        expect(missing).toEqual([]);
    });

    test("Kit C++ headers, keyd navigation, fontconfig aliases, NC/Spotlight engines & Calendar/Reminders fixes stay wired (R2271–R2279)", () => {
        const missing: string[] = [];

        // R2271: Kit C++ speech cancel, live recentItemsLimit, and Notes/Messages share
        const recentsH = readFileSync(join(ROOT, "kit/recents.h"), "utf8");
        if (!recentsH.includes("recentItemsLimit"))
            missing.push("kit/recents.h missing recentItemsLimit");
        const speechH = readFileSync(join(ROOT, "kit/speech.h"), "utf8");
        if (!speechH.includes("--cancel"))
            missing.push("kit/speech.h missing spd-say --cancel");
        const shareH = readFileSync(join(ROOT, "kit/share.h"), "utf8");
        if (!shareH.includes("ambrosia-notes") || !shareH.includes("ambrosia-messages"))
            missing.push("kit/share.h missing ambrosia-notes/ambrosia-messages share");

        // R2273: keyd Alt+Left/Alt+Right/Ctrl+Home/Ctrl+End navigation in Settings, FontBook & Music
        for (const rel of [
            "settings/qml/SettingsWindow.qml",
            "fontbook/qml/FontBookWindow.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("Alt+Left") || !src.includes("Alt+Right"))
                missing.push(`${rel} missing Alt+Left/Alt+Right keyd navigation`);
        }
        const musicSrc = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        if (!musicSrc.includes("alt && event.key === Qt.Key_Left") || !musicSrc.includes("Qt.Key_Home"))
            missing.push("music/qml/MusicWindow.qml missing keyd Alt+Left/Home navigation");

        // R2274: Fontconfig -apple-system / BlinkMacSystemFont / ui-monospace / SFMono-Regular aliases
        const fcTs = readFileSync(join(ROOT, "tools/gen/targets/fontconfig.ts"), "utf8");
        for (const marker of ["-apple-system", "BlinkMacSystemFont", "ui-monospace", "SFMono-Regular", "Menlo"]) {
            if (!fcTs.includes(marker))
                missing.push(`tools/gen/targets/fontconfig.ts missing ${marker}`);
        }

        // R2275–R2277: Shell NC Calendar, Focus weekday schedule, Recent Docs disambig, Weather 24h & Clipboard kind filter
        const ncCal = readFileSync(join(ROOT, "shell/nc_calendar.mjs"), "utf8");
        if (!ncCal.includes("BYDAY") || !ncCal.includes("COUNT"))
            missing.push("shell/nc_calendar.mjs missing BYDAY/COUNT recurrence support");
        const focusMjs = readFileSync(join(ROOT, "shell/focus_schedule.mjs"), "utf8");
        if (!focusMjs.includes("days"))
            missing.push("shell/focus_schedule.mjs missing weekday days filter");
        const recentMjs = readFileSync(join(ROOT, "shell/recent_docs.mjs"), "utf8");
        if (!recentMjs.includes(" — "))
            missing.push("shell/recent_docs.mjs missing duplicate basename parent disambiguation");
        const weatherMjs = readFileSync(join(ROOT, "shell/nc_weather.mjs"), "utf8");
        if (!weatherMjs.includes("formatAstroTime"))
            missing.push("shell/nc_weather.mjs missing formatAstroTime 24h formatting");
        const clipMjs = readFileSync(join(ROOT, "shell/clipboard_history.mjs"), "utf8");
        if (!clipMjs.includes("clipKind"))
            missing.push("shell/clipboard_history.mjs missing clipKind");

        // R2278–R2279: Calendar print title, single-day holidays/birthdays, negative BYMONTHDAY, yearly nth-weekday & natural-language year rollover
        const calMjs = readFileSync(join(ROOT, "calendar/qml/calendar.mjs"), "utf8");
        if (!calMjs.includes("hd.bold ? (hd.bold + \" \" + hd.light) : hd.light") || calMjs.includes("hd.head"))
            missing.push("calendar/qml/calendar.mjs buildPrintModel title regression");
        if (!calMjs.includes("rule.monthDay < 0"))
            missing.push("calendar/qml/calendar.mjs missing negative BYMONTHDAY support");
        const remMjs = readFileSync(join(ROOT, "reminders/qml/reminders.mjs"), "utf8");
        if (!remMjs.includes("every\\s+3\\s+months") || !remMjs.includes("cand < todayStr"))
            missing.push("reminders/qml/reminders.mjs missing next-year rollover or custom natural repeats");

        expect(missing).toEqual([]);
    });

    test("native app engines, atomic QSaveFile persistence, macOS KDE/Konsole/KWin/GTK dconf & Spotlight units stay wired (R2281–R2289)", () => {
        const missing: string[] = [];

        // R2281: Activity Monitor PID/user search, Disk Utility Thunderbolt/ZFS/Bcachefs, Font Book script search
        const monMjs = readFileSync(join(ROOT, "activity-monitor/qml/monitor.mjs"), "utf8");
        if (!monMjs.includes('tok.startsWith("pid:")') || !monMjs.includes('tok.startsWith("user:")'))
            missing.push("activity-monitor/qml/monitor.mjs missing pid:/user: search");
        const dskMjs = readFileSync(join(ROOT, "disk-utility/qml/disks.mjs"), "utf8");
        if (!dskMjs.includes('drive.bus === "thunderbolt"') || !dskMjs.includes('"Bcachefs"'))
            missing.push("disk-utility/qml/disks.mjs missing Thunderbolt/Bcachefs");
        const fbMjs = readFileSync(join(ROOT, "fontbook/qml/fontbook.mjs"), "utf8");
        if (!fbMjs.includes("scriptNames"))
            missing.push("fontbook/qml/fontbook.mjs missing script-aware search");

        // R2282: Math Notes multi-arg comma fix + currency/sum/avg, Unit category search, Desktop Stacks/Thunderbolt
        const mnMjs = readFileSync(join(ROOT, "calculator/qml/mathnotes.mjs"), "utf8");
        if (!mnMjs.includes("sum:") || !mnMjs.includes("^\\d{3}(?!\\d)"))
            missing.push("calculator/qml/mathnotes.mjs missing sum/avg or thousands-comma tokenizer fix");
        const stacksMjs = readFileSync(join(ROOT, "shell/desktop_stacks.mjs"), "utf8");
        if (!stacksMjs.includes('"Spreadsheets"') || !stacksMjs.includes('"drive-thunderbolt"'))
            missing.push("shell/desktop_stacks.mjs missing Spreadsheets stack or drive-thunderbolt icon");

        // R2283: Notes smart search tokens & Preview Markup Shift-constrain resize
        const notesMjs = readFileSync(join(ROOT, "notes/qml/notes.mjs"), "utf8");
        if (!notesMjs.includes('word === "is:pinned"') || !notesMjs.includes('kind === "folder"'))
            missing.push("notes/qml/notes.mjs missing smart search tokens or folder smart rule");
        const mkMjs = readFileSync(join(ROOT, "preview-app/qml/markup.mjs"), "utf8");
        if (!mkMjs.includes("constrain = false") || !mkMjs.includes("lockSquare"))
            missing.push("preview-app/qml/markup.mjs missing Shift-constrain resize");

        // R2284–R2286: Files Finder kinds, Mail/Messages/Music atomic QSaveFile & Hi-Res Lossless
        const fmtCpp = readFileSync(join(ROOT, "files/src/format.cpp"), "utf8");
        if (!fmtCpp.includes("Excel (.xlsx) Spreadsheet") || !fmtCpp.includes("Jupyter Notebook"))
            missing.push("files/src/format.cpp missing expanded Finder kinds");
        for (const rel of ["mail/src/store.cpp", "messages/src/client.cpp", "music/src/library.cpp"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("QSaveFile"))
                missing.push(`${rel} missing atomic QSaveFile persistence`);
        }
        const musicLib = readFileSync(join(ROOT, "music/src/library.cpp"), "utf8");
        if (!musicLib.includes('"alac"') || !musicLib.includes('"aiff"'))
            missing.push("music/src/library.cpp missing ALAC/AIFF audio scan");

        // R2287–R2289: KDE macOS shortcuts, Konsole ^G/^R override, KWin defaults, GTK dconf fonts & Spotlight pyeong/Mach
        const kdeTs = readFileSync(join(ROOT, "tools/gen/targets/kde.ts"), "utf8");
        if (!kdeTs.includes("FindNext:") || !kdeTs.includes("FindPrev:"))
            missing.push("tools/gen/targets/kde.ts missing macOS FindNext/FindPrev shortcuts");
        const konsole = readFileSync(join(ROOT, "session/xdg/konsolerc"), "utf8");
        if (!konsole.includes("FindNext=Ctrl+Shift+G") || !konsole.includes("Replace="))
            missing.push("session/xdg/konsolerc missing ^G/^R terminal protection");
        const kwinrc = readFileSync(join(ROOT, "session/xdg/kwinrc"), "utf8");
        if (!kwinrc.includes("RollOverDesktops=false"))
            missing.push("session/xdg/kwinrc missing RollOverDesktops=false");
        const dconfIcons = readFileSync(join(ROOT, "session/dconf/ambrosia.d/01-icons"), "utf8");
        if (!dconfIcons.includes("font-name='Ambrosia UI 10'") || !dconfIcons.includes("font-antialiasing='grayscale'"))
            missing.push("session/dconf/ambrosia.d/01-icons missing Ambrosia UI/grayscale typography");
        const scMjs = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        if (!scMjs.includes("pyeong:") || !scMjs.includes("mach:"))
            missing.push("shell/search_convert.mjs missing pyeong/mach unit conversions");

        expect(missing).toEqual([]);
    });

    test("Thunderbolt/app icons, Calculator paste, TextEdit CSS4/HSL, atomic Photos/PDF ops, QMacStyle hints & Shell NC/XBEL/Clipboard fixes stay wired (R2291–R2299)", () => {
        const missing: string[] = [];

        // R2291: Thunderbolt drive alias + 6 app squircles
        const iconsTs = readFileSync(join(ROOT, "design/icons.ts"), "utf8");
        for (const name of ["drive-thunderbolt", "docker-desktop", "ollama", "spotify", "musescore", "texstudio", "kget"]) {
            if (!iconsTs.includes(name))
                missing.push(`design/icons.ts missing ${name}`);
        }

        // R2292: Calculator currency/signed/octal paste across calc, rpn, prog
        for (const rel of ["calculator/qml/calc.mjs", "calculator/qml/rpn.mjs"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("[$€£¥₩]"))
                missing.push(`${rel} missing currency paste support`);
        }
        const progMjs = readFileSync(join(ROOT, "calculator/qml/prog.mjs"), "utf8");
        if (!progMjs.includes("parsePastedForBase") || !progMjs.includes("^0o"))
            missing.push("calculator/qml/prog.mjs missing parsePastedForBase / 0o support");

        // R2293: TextEdit HTML CSS4 named colors, hsl/hsla, Win-1252 numeric refs
        const htmlMjs = readFileSync(join(ROOT, "textedit/qml/html.mjs"), "utf8");
        if (!htmlMjs.includes("cornflowerblue:") || !htmlMjs.includes("hsla?") || !htmlMjs.includes("win1252"))
            missing.push("textedit/qml/html.mjs missing CSS4 named colors, hsl/hsla, or win1252 remapping");

        // R2294 & R2296: Atomic std::rename in Photos Video, Kit Printing & Preview PDF ops
        for (const rel of ["photos/src/video.cpp", "kit/printing.cpp", "preview-app/src/app.cpp"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("std::rename("))
                missing.push(`${rel} missing atomic std::rename`);
        }
        const phLib = readFileSync(join(ROOT, "photos/src/library.cpp"), "utf8");
        if (!phLib.includes('"avif"') || !phLib.includes('"panorama"'))
            missing.push("photos/src/library.cpp missing AVIF kindName or panorama Smart Album rule");

        // R2295: QMacStyle style hints
        const styleCpp = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        for (const hint of ["SH_ItemView_ArrowKeysNavigateIntoChildren", "SH_Menu_SelectionWrap", "SH_ComboBox_AllowWheelScrolling", "SH_Menu_AllowActiveAndDisabled"]) {
            if (!styleCpp.includes(hint))
                missing.push(`style/src/style.cpp missing ${hint}`);
        }

        // R2297–R2299: NC Calendar MONTHLY/YEARLY BYDAY/BYMONTHDAY, XBEL single-pass/localhost, Clipboard Phone/UUID/IP, NC Weather upcoming/astro
        const ncCal = readFileSync(join(ROOT, "shell/nc_calendar.mjs"), "utf8");
        if (!ncCal.includes("matchesNthWeekday") || !ncCal.includes("matchesMonthDays"))
            missing.push("shell/nc_calendar.mjs missing MONTHLY/YEARLY BYDAY/BYMONTHDAY helpers");
        const recentMjs = readFileSync(join(ROOT, "shell/recent_docs.mjs"), "utf8");
        if (!recentMjs.includes("file://localhost/") || !recentMjs.includes("XML_ENTITIES"))
            missing.push("shell/recent_docs.mjs missing file://localhost/ or single-pass XML_ENTITIES");
        const clipMjs = readFileSync(join(ROOT, "shell/clipboard_history.mjs"), "utf8");
        if (!clipMjs.includes('"Phone"') || !clipMjs.includes('"UUID"') || !clipMjs.includes("oklch"))
            missing.push("shell/clipboard_history.mjs missing Phone/UUID/oklch classification");
        const weatherMjs = readFileSync(join(ROOT, "shell/nc_weather.mjs"), "utf8");
        if (!weatherMjs.includes("minutesOfClock") || !weatherMjs.includes("day1Hourly"))
            missing.push("shell/nc_weather.mjs missing astro sunrise/sunset night check or tomorrow hourly wrap");

        expect(missing).toEqual([]);
    });

    test("Spotlight freq/bandwidth, XML/ODT fixes, OS-wide kit/clock.h (clock24/firstDay/dateFormat), multilingual Live Text, Speech rate & Desktop Stacks stay wired (R2301–R2309)", () => {
        const missing: string[] = [];

        // R2301: Spotlight frequency, data rate, pressure & SI sub-ms time
        const scMjs = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        for (const marker of ["const FREQUENCY", "const DATA_RATE", "hpa:", "inhg:"]) {
            if (!scMjs.includes(marker))
                missing.push(`shell/search_convert.mjs missing ${marker}`);
        }

        // R2302: TextEdit XML quoted '>' attrs & ODT #rgb/rgb() colors
        const xmlMjs = readFileSync(join(ROOT, "textedit/qml/xml.mjs"), "utf8");
        if (!xmlMjs.includes("c === 34 || c === 39"))
            missing.push("textedit/qml/xml.mjs missing single/double-quoted '>' scanner");
        const odtMjs = readFileSync(join(ROOT, "textedit/qml/odt.mjs"), "utf8");
        if (!odtMjs.includes("^#[0-9a-f]{3}$"))
            missing.push("textedit/qml/odt.mjs missing 3-digit hex / rgb() colorOf support");

        // R2303–R2306 & R2309: OS-wide kit/clock.h (clock24, regionFirstDay, regionDateFormat) across apps & kit
        const clockH = readFileSync(join(ROOT, "kit/clock.h"), "utf8");
        for (const fn of ["kitClock24()", "kitFirstWeekday()", "kitDayFirst()", "kitFormatShortDate("]) {
            if (!clockH.includes(fn))
                missing.push(`kit/clock.h missing ${fn}`);
        }
        for (const rel of [
            "calendar/src/app.cpp", "calendar/src/watch.cpp", "notes/src/app.cpp",
            "photos/src/app.cpp", "reminders/src/app.cpp", "preview-app/src/info.cpp",
            "files/src/format.cpp", "fontbook/src/app.cpp", "kit/printing.cpp",
            "mail/src/app.h", "messages/src/app.h", "textedit/src/app.h", "settings/src/region.cpp",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("clock.h"))
                missing.push(`${rel} missing kit/clock.h include`);
        }

        // R2307: Multilingual Live Text OCR & live Accessibility Speaking Rate
        const ltH = readFileSync(join(ROOT, "kit/livetext.h"), "utf8");
        if (!ltH.includes("kitTesseractLangs") || !ltH.includes("--list-langs"))
            missing.push("kit/livetext.h missing multilingual kitTesseractLangs");
        const spH = readFileSync(join(ROOT, "kit/speech.h"), "utf8");
        if (!spH.includes("kitSpeechRate"))
            missing.push("kit/speech.h missing kitSpeechRate");
        const a11yQml = readFileSync(join(ROOT, "settings/qml/AccessibilityPage.qml"), "utf8");
        if (!a11yQml.includes("speechRate"))
            missing.push("settings/qml/AccessibilityPage.qml missing live speechRate slider");

        // R2308: Desktop Stacks same-year month buckets & lsblk mountpoints[] support
        const dsMjs = readFileSync(join(ROOT, "shell/desktop_stacks.mjs"), "utf8");
        if (!dsMjs.includes("STACK_MONTHS") || !dsMjs.includes("node.mountpoints"))
            missing.push("shell/desktop_stacks.mjs missing STACK_MONTHS or mountpoints[] support");

        expect(missing).toEqual([]);
    });

    test("R2311–R2319 native app reliability, RFC standards, metadata & Font Book/Music/Messages/Reminders fixes stay wired", () => {
        const missing: string[] = [];

        // R2311: Activity Monitor IPv6 [addr]:port brackets & Disk Utility DMG/QCOW2/Btrfs/XFS/exFAT/NTFS/XZ signatures
        const sampler = readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8");
        if (!sampler.includes("[%1]:%2"))
            missing.push("activity-monitor/src/sampler.cpp missing IPv6 [%1]:%2 bracket formatting");
        const disks = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        for (const sig of ["koly", "QFI\\xfb", "_BHRfS_M", "EXFAT"]) {
            if (!disks.includes(sig))
                missing.push(`disk-utility/src/disks.cpp missing ${sig} image signature`);
        }

        // R2312: Mail RFC 2047 headers, transfer encodings & kit/clock.h dates
        const mailStore = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        for (const marker of ["decodeRfc2047", "decodeBodyTransfer", "formatMailDateLabel", "kit/clock.h"]) {
            if (!mailStore.includes(marker))
                missing.push(`mail/src/store.cpp missing ${marker}`);
        }

        // R2313: Notes balanced-paren URLs, plain == escaping, highlighted mono & Unicode #tags
        const notesMjs = readFileSync(join(ROOT, "notes/qml/notes.mjs"), "utf8");
        for (const marker of ["function countChar", "run.highlight", "tagScanRe", 'out += "\\\\="']) {
            if (!notesMjs.includes(marker))
                missing.push(`notes/qml/notes.mjs missing ${marker}`);
        }

        // R2314: Calendar BYSETPOS/RDATE & kit/ical.mjs RFC 6868 params
        const icalMjs = readFileSync(join(ROOT, "kit/ical.mjs"), "utf8");
        if (!icalMjs.includes("unescapeParam"))
            missing.push("kit/ical.mjs missing RFC 6868 unescapeParam");
        const calMjs = readFileSync(join(ROOT, "calendar/qml/calendar.mjs"), "utf8");
        for (const marker of ["monthWeekdayDays", "BYSETPOS", "RDATE", "event.rdates"]) {
            if (!calMjs.includes(marker))
                missing.push(`calendar/qml/calendar.mjs missing ${marker}`);
        }

        // R2315: Music M3U library import, OGG/Opus/WAV/AIFF art, LRC [offset:] & embedded lyrics
        const musicLib = readFileSync(join(ROOT, "music/src/library.cpp"), "utf8");
        for (const marker of ["copyIntoLibrary", "xiphPicture", "id3v2Lyrics", "xiphLyrics", "parseLyricsText"]) {
            if (!musicLib.includes(marker))
                missing.push(`music/src/library.cpp missing ${marker}`);
        }

        // R2316: Font Book <glob> duplicate rejection, FreeType variable axes & multi-face .ttc validation
        const fbLib = readFileSync(join(ROOT, "fontbook/src/library.cpp"), "utf8");
        for (const marker of ["variationAxes", "FT_MULTIPLE_MASTERS_H", "m_disabledPaths", "<glob>", "FT_SFNT_MAXP"]) {
            if (!fbLib.includes(marker))
                missing.push(`fontbook/src/library.cpp missing ${marker}`);
        }
        const fbMjs = readFileSync(join(ROOT, "fontbook/qml/fontbook.mjs"), "utf8");
        if (!fbMjs.includes("Variation Axes"))
            missing.push("fontbook/qml/fontbook.mjs missing Variation Axes row");

        // R2317: Files ISO9660/AR/7z passphrase & backslash-safe expand + WebP/TIFF/FNumber/ISO/PDF Title & Author
        const expandCpp = readFileSync(join(ROOT, "files/src/expand.cpp"), "utf8");
        for (const marker of ["archive_read_support_format_iso9660", "archive_read_support_format_ar", "ARCHIVE_FORMAT_7ZIP"]) {
            if (!expandCpp.includes(marker))
                missing.push(`files/src/expand.cpp missing ${marker}`);
        }
        const metaCpp = readFileSync(join(ROOT, "files/src/metadata.cpp"), "utf8");
        for (const marker of ["readWebp", "0x829D", "0x8827", "0xA434", "F number", "ISO speed"]) {
            if (!metaCpp.includes(marker))
                missing.push(`files/src/metadata.cpp missing ${marker}`);
        }

        // R2318: Messages kit/clock.h, tapback 3000..3005 removal/toggle, group names & attachment summaries
        const msgClient = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        for (const marker of ["kit/clock.h", "attachmentSummary", "assocType >= 3000 && assocType <= 3005", "removing ?"]) {
            if (!msgClient.includes(marker))
                missing.push(`messages/src/client.cpp missing ${marker}`);
        }

        // R2319: Reminders custom BYDAY/BYMONTHDAY=-1/nth RRULE stepping, TZID due & NL dates
        const remMjs = readFileSync(join(ROOT, "reminders/qml/reminders.mjs"), "utf8");
        for (const marker of ["parseCustomRule", "nthWeekdayOfMonth", "Cal.zoneOf", "day\\s+after\\s+tomorrow"]) {
            if (!remMjs.includes(marker))
                missing.push(`reminders/qml/reminders.mjs missing ${marker}`);
        }

        expect(missing).toEqual([]);
    });

    test("R2321–R2329 TextEdit/Preview/Photos metadata & System Settings Linux hardware/security backends stay wired", () => {
        const missing: string[] = [];

        // R2321: TextEdit RTF UTF-8 ansicpg65001 & DOCX w:caps / physical units / #rgb
        const rtfMjs = readFileSync(join(ROOT, "textedit/qml/rtf.mjs"), "utf8");
        if (!rtfMjs.includes("function decodeUtf8") || !rtfMjs.includes("from === 65001"))
            missing.push("textedit/qml/rtf.mjs missing decodeUtf8 for ansicpg65001");
        const docxMjs = readFileSync(join(ROOT, "textedit/qml/docx.mjs"), "utf8");
        if (!docxMjs.includes('case "w:caps"') || !docxMjs.includes('case "cm":'))
            missing.push("textedit/qml/docx.mjs missing w:caps or physical unit parser");

        // R2322: Preview WebP EXIF RIFF chunk & TB formatting
        const prevInfo = readFileSync(join(ROOT, "preview-app/src/info.cpp"), "utf8");
        if (!prevInfo.includes('"WEBP"') || !prevInfo.includes("loadExifPayload") || !prevInfo.includes("%1 TB"))
            missing.push("preview-app/src/info.cpp missing WebP EXIF or TB formatting");

        // R2323: Photos Shot::taken/values PNG/WebP/TIFF/RAW EXIF + GPS
        const shotCpp = readFileSync(join(ROOT, "photos/src/shot.cpp"), "utf8");
        for (const marker of ["loadExif", "isTiffBased", "gpsCoord", "EXIF_TAG_APERTURE_VALUE"]) {
            if (!shotCpp.includes(marker))
                missing.push(`photos/src/shot.cpp missing ${marker}`);
        }

        // R2324: Settings About ARM64/device-tree & PCI subsystem GPU + Storage TB/KB & canonical trash guard
        const aboutCpp = readFileSync(join(ROOT, "settings/src/about.cpp"), "utf8");
        if (!aboutCpp.includes("/proc/device-tree/model") || !aboutCpp.includes("subsystem_vendor"))
            missing.push("settings/src/about.cpp missing ARM device-tree or PCI subsystem GPU lookup");
        const storageCpp = readFileSync(join(ROOT, "settings/src/storage.cpp"), "utf8");
        if (!storageCpp.includes("%1 TB") || !storageCpp.includes("canonicalFilePath()"))
            missing.push("settings/src/storage.cpp missing TB formatting or canonical trash guard");

        // R2325: Settings Displays recursive ICC/external DDC fallback & Power sysfs cycle_count
        const dispCpp = readFileSync(join(ROOT, "settings/src/displays.cpp"), "utf8");
        if (!dispCpp.includes("QDirIterator::Subdirectories") || !dispCpp.includes("unmatchedExternal"))
            missing.push("settings/src/displays.cpp missing recursive ICC scan or external DDC fallback");
        const powCpp = readFileSync(join(ROOT, "settings/src/power.cpp"), "utf8");
        if (!powCpp.includes("sysfsBatteryCycleCount"))
            missing.push("settings/src/power.cpp missing sysfsBatteryCycleCount fallback");

        // R2326: Settings Bluetooth BLE kind detection/connected-first & Printers unquoted CMYK markers
        const btCpp = readFileSync(join(ROOT, "settings/src/bluetooth.cpp"), "utf8");
        if (!btCpp.includes("airpod") || !btCpp.includes("if (ac != bc)"))
            missing.push("settings/src/bluetooth.cpp missing BLE name refinement or connected-first sort");
        const prnCpp = readFileSync(join(ROOT, "settings/src/printers.cpp"), "utf8");
        if (!prnCpp.includes("00a8e8") || !prnCpp.includes("e5007d"))
            missing.push("settings/src/printers.cpp missing CMYK marker color fallback");

        // R2327: Settings Sound pa_stream_peek underflow guard, BlueZ5/Optical/DisplayPort kinds & deterministic sort
        const sndCpp = readFileSync(join(ROOT, "settings/src/sound.cpp"), "utf8");
        if (!sndCpp.includes("bytes < sizeof(float)") || !sndCpp.includes("bluez5") || !sndCpp.includes("DisplayPort"))
            missing.push("settings/src/sound.cpp missing pa_stream_peek guard or BlueZ5/DisplayPort kinds");

        // R2328: Settings Night Shift 7AM cutoff/clamped warmth & Updates async D-Bus error recovery
        const nsCpp = readFileSync(join(ROOT, "settings/src/nightshift.cpp"), "utf8");
        if (!nsCpp.includes("QTime(7, 0)") || !nsCpp.includes("std::clamp(warmth"))
            missing.push("settings/src/nightshift.cpp missing 7AM cutoff or warmth clamp");
        const updCpp = readFileSync(join(ROOT, "settings/src/updates.cpp"), "utf8");
        if (!updCpp.includes("callWatcher->isError()") || !updCpp.includes("m_ids.isEmpty()"))
            missing.push("settings/src/updates.cpp missing async call error recovery or empty-install guard");

        // R2329: Settings Privacy cycle-safe LUKS partition check/sorted apps & Sharing pkexec errorOccurred
        const privCpp = readFileSync(join(ROOT, "settings/src/privacy.cpp"), "utf8");
        if (!privCpp.includes("sortApps") || !privCpp.includes("visited.contains(canon)"))
            missing.push("settings/src/privacy.cpp missing sortApps or cycle-safe LUKS scan");
        const shareCpp = readFileSync(join(ROOT, "settings/src/sharing.cpp"), "utf8");
        if (!shareCpp.includes("QProcess::errorOccurred"))
            missing.push("settings/src/sharing.cpp missing pkexec errorOccurred cleanup");

        expect(missing).toEqual([]);
    });

    test("R2331–R2339 Settings/Files/DiskUtility/ActivityMonitor/Mail/Photos/Preview/Spotlight backend safety & kdeglobals NoGlobals stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide guard: every openConfig("kdeglobals") in settings/src must pass KConfig::NoGlobals
        const settingsSrcDir = join(ROOT, "settings/src");
        for (const entry of readdirSync(settingsSrcDir)) {
            if (!entry.endsWith(".cpp")) continue;
            const lines = readFileSync(join(settingsSrcDir, entry), "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (line.includes("openConfig") && line.includes("kdeglobals") && !line.includes("NoGlobals"))
                    missing.push(`settings/src/${entry}:${idx + 1}: openConfig("kdeglobals") missing KConfig::NoGlobals`);
            });
        }

        // R2331: DateTime D-Bus live updates/QProcess safety + LoginItems validation & async batched systemctl
        const dtCpp = readFileSync(join(ROOT, "settings/src/datetime.cpp"), "utf8");
        if (!dtCpp.includes("PropertiesChanged") || !dtCpp.includes("FailedToStart"))
            missing.push("settings/src/datetime.cpp missing PropertiesChanged or FailedToStart cleanup");
        const liCpp = readFileSync(join(ROOT, "settings/src/loginitems.cpp"), "utf8");
        if (!liCpp.includes("isSafeDesktopFile") || !liCpp.includes("isSafeServiceUnit") || !liCpp.includes("batchQuery"))
            missing.push("settings/src/loginitems.cpp missing path/unit guards or batched systemctl");

        // R2332: Accounts getgrnam/zero-on-dtor/QProcess + WiFi async update & WEP/802.1X copyPassword + Network BT null guard
        const accCpp = readFileSync(join(ROOT, "settings/src/accounts.cpp"), "utf8");
        if (!accCpp.includes("getgrnam") || !accCpp.includes("::explicit_bzero(m_old.data()"))
            missing.push("settings/src/accounts.cpp missing getgrnam or password zeroing");
        const wifiCpp = readFileSync(join(ROOT, "settings/src/wifi.cpp"), "utf8");
        if (!wifiCpp.includes("wep-key0") || !wifiCpp.includes("802-1x") || wifiCpp.includes("connection->update(map).waitForFinished()"))
            missing.push("settings/src/wifi.cpp missing WEP/802.1X copyPassword or non-blocking update");
        const netCpp = readFileSync(join(ROOT, "settings/src/network.cpp"), "utf8");
        if (!netCpp.includes("bt ? bt->name()") || !netCpp.includes("FailedToStart"))
            missing.push("settings/src/network.cpp missing BluetoothDevice null guard or FailedToStart cleanup");

        // R2333: Disk Utility LUKS/FAT/ZFS/QProcess + Activity Monitor ARM64/EINTR/async pkexec + ConnectionDetails null guards
        const disksCpp = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        if (!disksCpp.includes("LUKS\\xba\\xbe") || !disksCpp.includes("FAT32") || !disksCpp.includes("isZfs"))
            missing.push("disk-utility/src/disks.cpp missing LUKS/FAT32 verify or ZFS dataset filter");
        const sampCpp = readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8");
        if (!sampCpp.includes("/proc/device-tree/model") || !sampCpp.includes("FailedToStart"))
            missing.push("activity-monitor/src/sampler.cpp missing ARM64 sysdiagnose or async pkexec");
        const cdCpp = readFileSync(join(ROOT, "settings/src/connectiondetails.cpp"), "utf8");
        if (!cdCpp.includes("!ipv4 ?") || !cdCpp.includes("!ipv6 ?"))
            missing.push("settings/src/connectiondetails.cpp missing IPv4/IPv6 null guards");

        // R2334: Files deleteImmediately quotes, turnLeft EXIF splice, HEIF --no-exif, Tags lgetxattr, Contents pseudo-fs, Thumbnailer cap
        const fopsCpp = readFileSync(join(ROOT, "files/src/fileops.cpp"), "utf8");
        if (fopsCpp.includes("delete “%1”") || !fopsCpp.includes("--no-exif"))
            missing.push("files/src/fileops.cpp regression in deleteImmediately quotes or HEIF --no-exif");
        const tagsCpp = readFileSync(join(ROOT, "files/src/tags.cpp"), "utf8");
        if (!tagsCpp.includes("lgetxattr") || !tagsCpp.includes("lsetxattr"))
            missing.push("files/src/tags.cpp missing lgetxattr/lsetxattr");
        const contCpp = readFileSync(join(ROOT, "files/src/contents.cpp"), "utf8");
        if (!contCpp.includes('path == "/proc"'))
            missing.push("files/src/contents.cpp missing pseudo-fs skip");
        const thCpp = readFileSync(join(ROOT, "files/src/thumbnailer.cpp"), "utf8");
        if (!thCpp.includes("m_failed.size() >= 4096"))
            missing.push("files/src/thumbnailer.cpp missing m_failed size cap");

        // R2335–R2336: Windowing sorted browsers, Keyboard live backlight & deletable replacements, AppleAccount errorOccurred, Region reparse
        const winCpp = readFileSync(join(ROOT, "settings/src/windowing.cpp"), "utf8");
        if (!winCpp.includes("KConfig::NoGlobals") || !winCpp.includes("chosen.split(u';'"))
            missing.push("settings/src/windowing.cpp missing NoGlobals or semicolon mimeapps parsing");
        const kbdCpp = readFileSync(join(ROOT, "settings/src/keyboard.cpp"), "utf8");
        if (!kbdCpp.includes("BrightnessChanged") || !kbdCpp.includes("if (f.exists())"))
            missing.push("settings/src/keyboard.cpp missing live backlight signal or empty-replacements fix");
        const aaCpp = readFileSync(join(ROOT, "settings/src/appleaccount.cpp"), "utf8");
        if (!aaCpp.includes("FailedToStart"))
            missing.push("settings/src/appleaccount.cpp missing FailedToStart busy reset");
        const regCpp = readFileSync(join(ROOT, "settings/src/region.cpp"), "utf8");
        if (!regCpp.includes("reparseConfiguration()"))
            missing.push("settings/src/region.cpp missing reparseConfiguration()");

        // R2337: Mail curl config-file auth (no /proc --user password exposure) & KitSpeech FailedToStart guard
        const mailCpp = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        if (mailCpp.includes('"--user"') || !mailCpp.includes('"--config"'))
            missing.push("mail/src/store.cpp must use curl --config instead of --user");
        const speechH = readFileSync(join(ROOT, "kit/speech.h"), "utf8");
        if (!speechH.includes("FailedToStart"))
            missing.push("kit/speech.h missing FailedToStart guard");

        // R2338: Photos FFmpeg 9 display_rotation & turnWhole EXIF splice + Preview qpdf @argfile password security
        const vidCpp = readFileSync(join(ROOT, "photos/src/video.cpp"), "utf8");
        if (!vidCpp.includes("-display_rotation:v:0"))
            missing.push("photos/src/video.cpp missing -display_rotation:v:0");
        const prevApp = readFileSync(join(ROOT, "preview-app/src/app.cpp"), "utf8");
        if (!prevApp.includes('QStringLiteral("@") + argPath') || !prevApp.includes('QStringLiteral("-dSAFER")'))
            missing.push("preview-app/src/app.cpp missing qpdf/gs @argfile password protection");

        // R2339: Spotlight factorial/superscripts/implicit-mul/area + LiveText tesseract timeout reap
        const scMjs = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        if (!scMjs.includes("function factorial") || !scMjs.includes('sqft: "m2"'))
            missing.push("shell/search_convert.mjs missing factorial or implicit area conversion");
        const ltH = readFileSync(join(ROOT, "kit/livetext.h"), "utf8");
        if (!ltH.includes("listProc.kill()"))
            missing.push("kit/livetext.h missing tesseract timeout kill+reap");

        expect(missing).toEqual([]);
    });

    test("R2341–R2349 atomic QSaveFile writes, URL allowlists, FIFO/xattr safety, Wayland dialogs/activate & session scripts stay wired", () => {
        const missing: string[] = [];

        // R2341: gtk-appearance kcminputrc cursorSize + access sync + sound pw-play + watch bell + crypto secureZero
        const gtkApp = readFileSync(join(ROOT, "session/gtk-appearance"), "utf8");
        if (!gtkApp.includes('read_ini_group "$kcminput" Mouse cursorSize'))
            missing.push("session/gtk-appearance must read cursorSize from kcminputrc");
        const accessCpp = readFileSync(join(ROOT, "settings/src/access.cpp"), "utf8");
        if (!accessCpp.includes("/usr/lib/ambrosia/gtk-appearance"))
            missing.push("settings/src/access.cpp missing gtk-appearance sync call");
        const soundSh = readFileSync(join(ROOT, "session/sound"), "utf8");
        if (!soundSh.includes("pw-play"))
            missing.push("session/sound missing pw-play fallback");
        for (const w of ["calendar/src/watch.cpp", "reminders/src/watch.cpp"]) {
            const wSrc = readFileSync(join(ROOT, w), "utf8");
            if (!wSrc.includes('QStringLiteral("sound-name"), QStringLiteral("bell")'))
                missing.push(`${w} missing sound-name bell notification hint`);
        }
        if (!readFileSync(join(ROOT, "shell/NotificationStore.qml"), "utf8").includes('hints["sound-name"]'))
            missing.push("shell/NotificationStore.qml missing hints[sound-name] routing");
        if (!readFileSync(join(ROOT, "notes/src/crypto.h"), "utf8").includes("secureZero"))
            missing.push("notes/src/crypto.h missing secureZero key/plaintext wiping");

        // R2342–R2343: DOCX zip-slip/webp + Notes/Cal/Rem/Calc QSaveFile write checks + atomic .icbu + URL allowlists
        const docxCpp = readFileSync(join(ROOT, "textedit/src/docx.cpp"), "utf8");
        if (!docxCpp.includes('"webp"') || !docxCpp.includes("cancelWriting()"))
            missing.push("textedit/src/docx.cpp missing webp support or cancelWriting()");
        const calApp = readFileSync(join(ROOT, "calendar/src/app.cpp"), "utf8");
        if (!calApp.includes("QString staging;") || !calApp.includes("webcal"))
            missing.push("calendar/src/app.cpp missing atomic .icbu staging or URL allowlist");
        const remApp = readFileSync(join(ROOT, "reminders/src/app.cpp"), "utf8");
        if (!remApp.includes("16 * 1024 * 1024") || !remApp.includes("mailto"))
            missing.push("reminders/src/app.cpp missing 16 MB ICS cap or URL allowlist");

        // R2344: TextEdit atomic relocate & checked write, Notes/Messages/AppleAccount URL allowlists & Wayland dialogs/activate
        const teApp = readFileSync(join(ROOT, "textedit/src/app.cpp"), "utf8");
        if (!teApp.includes(".ambrosia-replace-") || !teApp.includes("target.cancelWriting()"))
            missing.push("textedit/src/app.cpp missing atomic relocate staging or write cancelWriting()");
        const msgApp = readFileSync(join(ROOT, "messages/src/app.cpp"), "utf8");
        if (!msgApp.includes("safeKey") || (!msgApp.includes("KWindowSystem::activateWindow") && !msgApp.includes("kitActivateWindow")) || !msgApp.includes("out.cancelWriting()"))
            missing.push("messages/src/app.cpp missing sound key guard, Wayland activate, or cancelWriting()");
        const aaCpp = readFileSync(join(ROOT, "settings/src/appleaccount.cpp"), "utf8");
        if (!aaCpp.includes('scheme == QLatin1String("https")'))
            missing.push("settings/src/appleaccount.cpp missing http/https URL allowlist");

        // R2345–R2346: Repo-wide checked QSaveFile::write + cancelWriting() across all core stores/apps
        const saveFileChecked = [
            "files/src/index.cpp",
            "files/src/app.cpp",
            "files/src/tags.cpp",
            "activity-monitor/src/app.cpp",
            "activity-monitor/src/sampler.cpp",
            "disk-utility/src/app.cpp",
            "calculator/src/app.cpp",
            "settings/src/keyboard.cpp",
            "settings/src/preferences.cpp",
            "settings/src/printers.cpp",
            "mail/src/app.cpp",
            "mail/src/store.cpp",
            "music/src/library.cpp",
            "photos/src/library.cpp",
            "fontbook/src/library.cpp",
            "notes/src/store.cpp",
            "calendar/src/store.cpp",
            "reminders/src/store.cpp",
            "kit/recents.h",
            "kit/resume.h",
        ];
        for (const rel of saveFileChecked) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("cancelWriting()"))
                missing.push(`${rel} missing QSaveFile cancelWriting() guard on short write`);
        }
        const musApp = readFileSync(join(ROOT, "music/src/app.cpp"), "utf8");
        if (!musApp.includes('QStringLiteral("--")') || (!musApp.includes("KWindowSystem::activateWindow") && !musApp.includes("kitActivateWindow")))
            missing.push("music/src/app.cpp missing notify-send -- guard or Wayland activate");
        const fbApp = readFileSync(join(ROOT, "fontbook/src/app.cpp"), "utf8");
        if (!fbApp.includes("QFileInfo(target).absoluteFilePath()"))
            missing.push("fontbook/src/app.cpp missing self-overwrite guard in copyFontsTo");

        // R2347: kit/highlight.h single-read + ambDir watch, kit/share.h absolute path, startambrosia safe IFS=:
        const hlH = readFileSync(join(ROOT, "kit/highlight.h"), "utf8");
        if (!hlH.includes("watcher->directories().contains(ambDir)"))
            missing.push("kit/highlight.h missing ambDir watcher re-registration");
        const shH = readFileSync(join(ROOT, "kit/share.h"), "utf8");
        if (!shH.includes("QFileInfo(local).absoluteFilePath()") || !shH.includes("wroteAll"))
            missing.push("kit/share.h missing absolute path normalization or temp write check");
        const startSh = readFileSync(join(ROOT, "session/startambrosia"), "utf8");
        if (!startSh.includes("IFS=:") || startSh.includes("tr ':' ' '"))
            missing.push("session/startambrosia missing safe IFS=: splitting");

        // R2348–R2349: Photos thumb cleanup & safeTime, Preview PDF link allowlist & qBound, Files FIFO guard & Notes URL allowlist
        const thumbsCpp = readFileSync(join(ROOT, "photos/src/thumbs.cpp"), "utf8");
        if (!thumbsCpp.includes("!m_picture.save(making") || !thumbsCpp.includes("safeTime"))
            missing.push("photos/src/thumbs.cpp missing failed-save tmp cleanup or safeTime sanitize");
        const docCpp = readFileSync(join(ROOT, "preview-app/src/document.cpp"), "utf8");
        if (!docCpp.includes("nearest->width() > 1.0") || !docCpp.includes('scheme != QLatin1String("https")'))
            missing.push("preview-app/src/document.cpp missing narrow-line qBound fix or PDF link allowlist");
        const pagesCpp = readFileSync(join(ROOT, "preview-app/src/pages.cpp"), "utf8");
        if (!pagesCpp.includes("if (slash <= 0)"))
            missing.push("preview-app/src/pages.cpp missing slash <= 0 guard");
        const itemCpp = readFileSync(join(ROOT, "files/src/iteminfo.cpp"), "utf8");
        if (!itemCpp.includes("O_NONBLOCK") || !itemCpp.includes("S_ISREG(sx.stx_mode)") || !itemCpp.includes("errno == ERANGE"))
            missing.push("files/src/iteminfo.cpp missing FIFO O_NONBLOCK/S_ISREG guard or ERANGE comment xattr");
        const notesMjs = readFileSync(join(ROOT, "notes/qml/notes.mjs"), "utf8");
        if (!notesMjs.includes("export function isSafeExternalUrl"))
            missing.push("notes/qml/notes.mjs missing isSafeExternalUrl");
        for (const qf of [
            "notes/qml/NotesWindow.qml",
            "notes/qml/NoteWindow.qml",
            "notes/qml/AttachmentsBrowser.qml",
            "notes/qml/NotePane.qml",
        ]) {
            if (!readFileSync(join(ROOT, qf), "utf8").includes("Logic.isSafeExternalUrl("))
                missing.push(`${qf} missing Logic.isSafeExternalUrl guard on Qt.openUrlExternally`);
        }

        expect(missing).toEqual([]);
    });

    test("R2351–R2359 KWin live a11y/scripts, metadata parsers, 100% repo QSaveFile checks, Kit/Shell fixes & Qt 6.12 Music AOT guard", () => {
        const missing: string[] = [];

        // Permanent repo-wide invariant: every C++ file using QSaveFile must call cancelWriting()
        const cppDirs = [
            "activity-monitor/src", "calculator/src", "calendar/src", "disk-utility/src",
            "files/src", "fontbook/src", "kit", "mail/src", "messages/src", "music/src",
            "notes/src", "photos/src", "preview-app/src", "reminders/src", "settings/src", "textedit/src",
        ];
        for (const dir of cppDirs) {
            for (const entry of readdirSync(join(ROOT, dir))) {
                if (!entry.endsWith(".cpp") && !entry.endsWith(".h")) continue;
                const rel = `${dir}/${entry}`;
                const txt = readFileSync(join(ROOT, rel), "utf8");
                if (txt.includes("QSaveFile ") && !txt.includes("cancelWriting()"))
                    missing.push(`${rel} uses QSaveFile without cancelWriting() guard`);
            }
        }

        // R2351: KWin decoration live a11yWatcher, GlassEffect Reduce Transparency, throttled QStyle a11yPrefs
        if (!readFileSync(join(ROOT, "decoration/src/decoration.cpp"), "utf8").includes("a11yWatcher()"))
            missing.push("decoration/src/decoration.cpp missing shared a11yWatcher()");
        if (!readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8").includes("m_reduceTransparency"))
            missing.push("glass/effect/glass.cpp missing m_reduceTransparency gate");
        if (!readFileSync(join(ROOT, "style/src/style.cpp"), "utf8").includes("s_check.elapsed() >= 200"))
            missing.push("style/src/style.cpp missing throttled a11yPrefs() stat check");

        // R2352: KWin scripts & effects safety guards
        if (!readFileSync(join(ROOT, "session/kwin-effects/ambrosia_windows/contents/code/main.js"), "utf8").includes("Math.max(1, screen.width)"))
            missing.push("ambrosia_windows missing screen dimension guard");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_spaces/contents/code/main.js"), "utf8").includes("one.pid > 0"))
            missing.push("ambrosia_spaces missing pid > 0 guard");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_forward/contents/code/main.js"), "utf8").includes("front.pid <= 0"))
            missing.push("ambrosia_forward missing pid <= 0 guard");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_tiles/contents/code/main.js"), "utf8").includes("window.fullScreen = false"))
            missing.push("ambrosia_tiles missing fullScreen exit on tile");

        // R2353–R2354: Files metadata parser bounds, lgetxattr, Preview 0-DPI fallback, TextEdit openLink & DOCX depth guard
        const metaCpp = readFileSync(join(ROOT, "files/src/metadata.cpp"), "utf8");
        if (!metaCpp.includes("size >= 28") || !metaCpp.includes("segLen < 2") || !metaCpp.includes("qRound64"))
            missing.push("files/src/metadata.cpp missing mluc bounds, JPEG segLen, or qRound64 exposure guard");
        if (!readFileSync(join(ROOT, "files/src/format.cpp"), "utf8").includes("lgetxattr"))
            missing.push("files/src/format.cpp missing lgetxattr");
        if (!readFileSync(join(ROOT, "preview-app/src/info.cpp"), "utf8").includes("dotsPerMeter <= 0"))
            missing.push("preview-app/src/info.cpp missing 0-DPI 72 fallback");
        if (!readFileSync(join(ROOT, "textedit/src/app.cpp"), "utf8").includes("blocked unsupported link scheme"))
            missing.push("textedit/src/app.cpp missing openLink scheme allowlist");
        if (!readFileSync(join(ROOT, "textedit/src/docx.cpp"), "utf8").includes("depth > 32"))
            missing.push("textedit/src/docx.cpp missing zip walk depth > 32 limit");

        // R2355: Kit saving/printing/spelling fixes
        if (!readFileSync(join(ROOT, "kit/saving.cpp"), "utf8").includes('doc.object().value(QStringLiteral("tags"))'))
            missing.push("kit/saving.cpp missing tags.json object parsing");
        if (!readFileSync(join(ROOT, "kit/printing.cpp"), "utf8").includes("safePdfTitle"))
            missing.push("kit/printing.cpp missing safePdfTitle");
        if (!readFileSync(join(ROOT, "kit/spelling.cpp"), "utf8").includes("m_known.size() >= 16384"))
            missing.push("kit/spelling.cpp missing m_known cache cap");

        // R2356–R2358: Shell Session/Screenshot/MenuBar/FileKinds/Search/Timers/Appearance/BackgroundSounds fixes
        const sessQml = readFileSync(join(ROOT, "shell/Session.qml"), "utf8");
        if (sessQml.includes("complete-copy") || !sessQml.includes("set -f;"))
            missing.push("shell/Session.qml regression in pasteFiles sound or set -f");
        if (!readFileSync(join(ROOT, "shell/Screenshot.qml"), "utf8").includes('ambrosia-mail --attach "$p"'))
            missing.push("shell/Screenshot.qml missing --attach Mail share invocation");
        const mbQml = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        if (mbQml.includes("mktemp --suffix=.png"))
            missing.push("shell/MenuBar.qml regressed broken GNU mktemp --suffix=.png");
        if (!readFileSync(join(ROOT, "shell/FileKinds.qml"), "utf8").includes('["ambrosia-mail", "--attach", target'))
            missing.push("shell/FileKinds.qml missing --attach Mail share invocation");
        if (!readFileSync(join(ROOT, "shell/Timers.qml"), "utf8").includes('"--",'))
            missing.push("shell/Timers.qml missing notify-send -- guard");
        const appQml = readFileSync(join(ROOT, "shell/Appearance.qml"), "utf8");
        if (!appQml.includes("function accentHex()") || !appQml.includes("function syncAllKdeGlobals()"))
            missing.push("shell/Appearance.qml missing accentHex() or syncAllKdeGlobals()");
        if (!readFileSync(join(ROOT, "shell/BackgroundSounds.qml"), "utf8").includes('"--play"'))
            missing.push("shell/BackgroundSounds.qml missing managed --play invocation");
        if (!readFileSync(join(ROOT, "shell/bg_sounds.py"), "utf8").includes("signal.SIGTERM"))
            missing.push("shell/bg_sounds.py missing SIGTERM cleanup handler");

        // R2359: Permanent Qt 6.12 qmlcachegen AOT crash guard (never assign Library.currentTrack || {} to a local)
        for (const mf of ["music/qml/MusicWindow.qml", "music/qml/PlayerBar.qml"]) {
            if (readFileSync(join(ROOT, mf), "utf8").includes("Library.currentTrack || {}"))
                missing.push(`${mf} must not use Library.currentTrack || {} (crashes Qt 6.12 qmlcachegen AOT)`);
        }

        expect(missing).toEqual([]);
    });

    test("R2361–R2369 100% repo clipboard null safety, Shell/LockScreen/Settings/Watch/Kit fixes stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide invariant: zero unchecked QGuiApplication::clipboard()-> dereferences
        const cppDirs = [
            "activity-monitor/src", "calculator/src", "calendar/src", "disk-utility/src",
            "files/src", "fontbook/src", "kit", "mail/src", "messages/src", "music/src",
            "notes/src", "photos/src", "preview-app/src", "reminders/src", "settings/src", "textedit/src",
        ];
        for (const dir of cppDirs) {
            for (const entry of readdirSync(join(ROOT, dir))) {
                if (!entry.endsWith(".cpp") && !entry.endsWith(".h")) continue;
                const rel = `${dir}/${entry}`;
                const txt = readFileSync(join(ROOT, rel), "utf8");
                if (txt.includes("QGuiApplication::clipboard()->"))
                    missing.push(`${rel} dereferences QGuiApplication::clipboard()-> without null check`);
            }
        }

        // R2361: Shell Settings reload clobber guard, NotificationStore null/alert parity, Apps Stage Manager/FS state, Wallpaper/Hud a11y
        if (!readFileSync(join(ROOT, "shell/Settings.qml"), "utf8").includes("property bool reloading: true"))
            missing.push("shell/Settings.qml missing reloading clobber guard");
        if (!readFileSync(join(ROOT, "shell/NotificationStore.qml"), "utf8").includes('hints["sound-name"]'))
            missing.push("shell/NotificationStore.qml missing hints[sound-name] routing");
        if (!readFileSync(join(ROOT, "shell/Apps.qml"), "utf8").includes('activeFullScreenOn = ""'))
            missing.push("shell/Apps.qml missing activeFullScreenOn clear on !index.valid");
        if (!readFileSync(join(ROOT, "shell/Wallpaper.qml"), "utf8").includes("Settings.reduceMotion ? 0 : 400"))
            missing.push("shell/Wallpaper.qml missing reduceMotion crossfade gate");
        if (!readFileSync(join(ROOT, "shell/Hud.qml"), "utf8").includes('Session.sound("audio-volume-change")')
            || !readFileSync(join(ROOT, "shell/Session.qml"), "utf8").includes("!session.volumeFeedback"))
            missing.push("shell/Hud.qml or Session.qml missing volumeFeedback audio-volume-change gate");

        // R2362: DesktopIcons/Stack atomic zip & reload race, SDDM/LockScreen integer pixelSize & Focus expiry
        const deskQml = readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8");
        if (!deskQml.includes('clean === ".."') || !deskQml.includes("os.replace(tmp, out)"))
            missing.push("shell/DesktopIcons.qml missing .. rename guard or atomic zip");
        const stackQml = readFileSync(join(ROOT, "shell/Stack.qml"), "utf8");
        if (!stackQml.includes("property bool pendingReload: false") || !stackQml.includes("os.replace(tmp, out)"))
            missing.push("shell/Stack.qml missing pendingReload race guard or atomic zip");
        if (!readFileSync(join(ROOT, "packaging/sddm-theme/Main.qml"), "utf8").includes("Math.max(1, Math.round(112 * root.u))"))
            missing.push("packaging/sddm-theme/Main.qml missing integer Math.round font.pixelSize");
        if (!readFileSync(join(ROOT, "session/plasma-shell/org.ambrosia.desktop/contents/lockscreen/LockScreen.qml"), "utf8").includes("const dndExpired"))
            missing.push("LockScreen.qml missing expired dndUntil guard");

        // R2363: Shell-wide uiSoundEffects gating, Dock reduceMotion/URL safety, NC UTC/PID atomic writes
        const dockQml = readFileSync(join(ROOT, "shell/Dock.qml"), "utf8");
        if (!dockQml.includes("FileKinds.url(dock.trashDir)") || !dockQml.includes("!Settings.reduceMotion && opacity > 0"))
            missing.push("shell/Dock.qml missing FileKinds.url() or reduceMotion tooltip preservation");
        for (const sf of ["shell/Screenshot.qml", "shell/Session.qml"]) {
            if (!readFileSync(join(ROOT, sf), "utf8").includes("Settings.uiSoundEffects"))
                missing.push(`${sf} missing Settings.uiSoundEffects gating`);
        }
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        if (!searchQml.includes("Session.pickScreenColor()") || (!searchQml.includes("Session.emptyTrash(") && !searchQml.includes("Session.askEmptyTrash(")))
            missing.push("shell/Search.qml missing Session.pickScreenColor() / Session.askEmptyTrash() delegation");
        const ncQml = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        if (!ncQml.includes("toISOString()") || !ncQml.includes('f".{os.path.basename(path)}.{os.getpid()}.tmp"'))
            missing.push("shell/NotificationCenter.qml missing UTC COMPLETED timestamp or PID-scoped atomic tmp");

        // R2364–R2366: Preview EditProvider, Settings C++ backends & Watch daemons
        if (!readFileSync(join(ROOT, "preview-app/src/edits.cpp"), "utf8").includes("wanted.height() < picture.height()"))
            missing.push("preview-app/src/edits.cpp missing height-only downscale check");
        if (!readFileSync(join(ROOT, "settings/src/app.cpp"), "utf8").includes("QDBusConnectionInterface *iface = bus.interface()"))
            missing.push("settings/src/app.cpp missing null D-Bus interface guard");
        if (!readFileSync(join(ROOT, "settings/src/power.cpp"), "utf8").includes("std::clamp(hours, 1, 24 * 30)"))
            missing.push("settings/src/power.cpp missing history hours clamp");
        if (!readFileSync(join(ROOT, "settings/src/access.cpp"), "utf8").includes("notifyApps(0)"))
            missing.push("settings/src/access.cpp missing SETTINGS_MOUSE notifyApps(0)");
        if (!readFileSync(join(ROOT, "settings/src/displays.cpp"), "utf8").includes("std::clamp(scale, 0.5, 4.0)"))
            missing.push("settings/src/displays.cpp missing setScale bounds clamp");
        if (!readFileSync(join(ROOT, "settings/src/storage.cpp"), "utf8").includes("QProcess::FailedToStart"))
            missing.push("settings/src/storage.cpp missing FailedToStart error recovery");
        if (!readFileSync(join(ROOT, "settings/src/about.cpp"), "utf8").includes("const qsizetype vat = desc.indexOf"))
            missing.push("settings/src/about.cpp missing %VERSION% indexOf bounds guard");
        if (!readFileSync(join(ROOT, "settings/src/updates.cpp"), "utf8").includes("disconnectTransaction();"))
            missing.push("settings/src/updates.cpp missing disconnectTransaction() before run");
        if (!readFileSync(join(ROOT, "settings/src/trackpad.cpp"), "utf8").includes("dryRun("))
            missing.push("settings/src/trackpad.cpp missing dryRun guard");
        if (!readFileSync(join(ROOT, "settings/src/bluetooth.cpp"), "utf8").includes("dryRun("))
            missing.push("settings/src/bluetooth.cpp missing dryRun guard");

        // R2368–R2369: Kit C++ headers & QML panels
        if (!readFileSync(join(ROOT, "kit/selection.h"), "utf8").includes("qBound(0, m_start, maxPos)"))
            missing.push("kit/selection.h missing cursor bounds clamp");
        if (!readFileSync(join(ROOT, "kit/tableredraw.h"), "utf8").includes("if (!selectedBefore)"))
            missing.push("kit/tableredraw.h missing null selectedBefore guard");
        if (!readFileSync(join(ROOT, "kit/speech.h"), "utf8").includes("trimmed.left(65536)"))
            missing.push("kit/speech.h missing 64 KiB stdin speech cap");
        if (!readFileSync(join(ROOT, "kit/FindReplacePanel.qml"), "utf8").includes("onValueChanged: if (cbInput.text !== value)"))
            missing.push("kit/FindReplacePanel.qml missing two-way ComboBoxField sync");
        if (!readFileSync(join(ROOT, "kit/SpellingPanel.qml"), "utf8").includes("onWordChanged: if (wordInput.text !== word)"))
            missing.push("kit/SpellingPanel.qml missing two-way wordInput sync");
        if (!readFileSync(join(ROOT, "kit/SavePanel.qml"), "utf8").includes('readonly property bool able: fileName() !== ""'))
            missing.push("kit/SavePanel.qml missing fileName() able validation");

        expect(missing).toEqual([]);
    });

    test("64. R2371–R2379 two-way QML sync, MJS edge cases, C++ null/atomic/bounds, Glass QPointer, Decoration cache, Input SIGPIPE & QStyle cache", () => {
        const missing: string[] = [];

        // Permanent repo-wide invariant: zero broken two-way TextInput/TextEdit bindings across shell/, kit/, packaging/, session/, and all 15 native apps
        const qmlRoots = [
            "shell", "kit", "files", "textedit", "preview-app", "notes",
            "calendar", "reminders", "photos", "calculator", "mail", "messages",
            "music", "activity-monitor", "disk-utility", "fontbook", "packaging", "session",
        ];
        const patOn = /\bonTextChanged\s*:\s*(?:\{[^}]*?)?\b([A-Za-z_]\w*)\.([A-Za-z_]\w*)\s*=\s*(?:\w+\.)?text\b/;
        const walkQml = (dir: string): string[] => {
            const out: string[] = [];
            if (!existsSync(dir)) return out;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                if (ent.name === "build" || ent.name === "out" || ent.name.startsWith(".")) continue;
                const full = join(dir, ent.name);
                if (ent.isDirectory()) out.push(...walkQml(full));
                else if (ent.name.endsWith(".qml")) out.push(full);
            }
            return out;
        };
        for (const root of qmlRoots) {
            for (const file of walkQml(join(ROOT, root))) {
                const txt = readFileSync(file, "utf8");
                const lines = txt.split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i];
                    if (!line) continue;
                    const m = patOn.exec(line);
                    if (!m) continue;
                    const owner = m[1];
                    const prop = m[2];
                    if (!owner || !prop) continue;
                    const win = lines.slice(Math.max(0, i - 10), Math.min(lines.length, i + 3)).join("\n");
                    const patText = new RegExp(`\\btext\\s*:\\s*${owner}\\.${prop}\\b`);
                    if (patText.test(win)) {
                        const cap = prop.charAt(0).toUpperCase() + prop.slice(1);
                        if (!txt.includes(`on${cap}Changed:`))
                            missing.push(`${file.slice(ROOT.length + 1)}:${i + 1} missing on${cap}Changed sync for ${owner}.${prop}`);
                    }
                }
            }
        }

        // Permanent repo-wide invariant: every dialog->windowHandle()-> call is guarded by dialog->windowHandle()
        for (const f of ["mail/src/app.cpp", "calculator/src/app.cpp", "settings/src/preferences.cpp"]) {
            const txt = readFileSync(join(ROOT, f), "utf8");
            if (!txt.includes("&& dialog->windowHandle()"))
                missing.push(`${f} missing dialog->windowHandle() null guard`);
        }

        // R2375: Shell & Kit MJS edge-case hardening
        const ncCal = readFileSync(join(ROOT, "shell/nc_calendar.mjs"), "utf8");
        if (!ncCal.includes("alarmDepth") || !ncCal.includes("PERCENT-COMPLETE:100") || !ncCal.includes("/\\\\([nN,;\\\\])/g"))
            missing.push("shell/nc_calendar.mjs missing VALARM depth, single-pass unescape, or PERCENT-COMPLETE:100");
        if (!readFileSync(join(ROOT, "shell/nc_worldclock.mjs"), "utf8").includes("const sysLocal ="))
            missing.push("shell/nc_worldclock.mjs missing invalid localTz/date fallback");
        if (!readFileSync(join(ROOT, "shell/nc_batteries.mjs"), "utf8").includes('replace(",", ".")'))
            missing.push("shell/nc_batteries.mjs missing locale decimal comma normalization");
        if (!readFileSync(join(ROOT, "shell/desktop_stacks.mjs"), "utf8").includes('!mp.startsWith("/")'))
            missing.push("shell/desktop_stacks.mjs missing non-path [SWAP] rejection");
        if (!readFileSync(join(ROOT, "shell/recent_docs.mjs"), "utf8").includes("cp >= 0xD800 && cp <= 0xDFFF"))
            missing.push("shell/recent_docs.mjs missing UTF-16 surrogate entity rejection");
        if (!readFileSync(join(ROOT, "kit/ical.mjs"), "utf8").includes("da > daysInMonth(yr, mo)"))
            missing.push("kit/ical.mjs missing readDate calendar/clock bounds validation");

        // R2376: C++ D-Bus null guard, CUPS URI/queueName, Disk Utility atomic convert, Mail IMAP seq
        const filesMain = readFileSync(join(ROOT, "files/src/main.cpp"), "utf8");
        if (!filesMain.includes("if (bus.isConnected() && bus.interface())") || !filesMain.includes("if (!file.open(QIODevice::ReadOnly))"))
            missing.push("files/src/main.cpp missing bus.interface() null guard or folder.svg open check");
        const printersCpp = readFileSync(join(ROOT, "settings/src/printers.cpp"), "utf8")
            + "\n" + readFileSync(join(ROOT, "settings/src/printers_args.h"), "utf8");
        if ((!printersCpp.includes("allowedSchemes") && !printersCpp.includes("ippSchemes")) || !printersCpp.includes("clean.startsWith(u'-')"))
            missing.push("settings/src/printers.cpp missing URI scheme allowlist or leading-dash queue guard");
        const disksCpp = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        if (!disksCpp.includes("totalBytes + totalBytes / 3") || !disksCpp.includes(".ambrosia-tmp"))
            missing.push("disk-utility/src/disks.cpp missing overflow-safe size or atomic convert temp");
        if (!readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8").includes("c.isDigit()"))
            missing.push("mail/src/store.cpp missing IMAP seq digit validation");

        // R2377: Notes/FontBook atomic copy, TextEdit PDF page guard, Files PPTX height clamp, POSIX session scripts
        if (!readFileSync(join(ROOT, "notes/src/editor.cpp"), "utf8").includes("srcCanon == dstCanon"))
            missing.push("notes/src/editor.cpp missing savePicture same-file & atomic copy guard");
        if (!readFileSync(join(ROOT, "fontbook/src/app.cpp"), "utf8").includes('folderName == QLatin1String("..")'))
            missing.push("fontbook/src/app.cpp missing atomic copy or .. folderName guard");
        if (!readFileSync(join(ROOT, "textedit/src/editor.cpp"), "utf8").includes("if (page.width() <= 0 || page.height() <= 0)"))
            missing.push("textedit/src/editor.cpp missing zero-page PDF guard");
        if (!readFileSync(join(ROOT, "files/src/previews.cpp"), "utf8").includes("std::clamp(qRound(width * size.height() / size.width()), 1, 2048)"))
            missing.push("files/src/previews.cpp missing PPTX height clamp");
        if (!readFileSync(join(ROOT, "session/sound"), "utf8").includes("case $event in ''|*/*|*\\\\*|-*|.|..) exit 0 ;; esac"))
            missing.push("session/sound missing event path-traversal guard");
        if (!readFileSync(join(ROOT, "session/gtk-appearance"), "utf8").includes('if [ "$clock_24" = true ]; then'))
            missing.push("session/gtk-appearance missing unambiguous clock_24 if/else");
        if (!readFileSync(join(ROOT, "session/startambrosia"), "utf8").includes("if [ -r /usr/share/ambrosia/environment.d/50-ambrosia-fonts.conf ]; then"))
            missing.push("session/startambrosia missing readable fonts.conf guard");

        // R2378–R2379: Glass QPointer, KWin Decoration stat-cache, Input SIGPIPE/NONBLOCK/0600, QStyle scrollbar cache
        if (!readFileSync(join(ROOT, "glass/qml/pane.h"), "utf8").includes("QPointer<QQuickWindow> m_window;"))
            missing.push("glass/qml/pane.h missing QPointer<QQuickWindow>");
        if (!readFileSync(join(ROOT, "glass/qml/pane.cpp"), "utf8").includes("static GlassWindow *existing("))
            missing.push("glass/qml/pane.cpp missing GlassWindow::existing teardown guard");
        if (!readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8").includes("file.read(1024 * 1024)"))
            missing.push("glass/effect/glass.cpp missing 1MiB settings.json read cap");
        if (!readFileSync(join(ROOT, "decoration/src/decoration.cpp"), "utf8").includes("static A11yFlags readA11yFlags()"))
            missing.push("decoration/src/decoration.cpp missing stat-cached readA11yFlags()");
        if (!readFileSync(join(ROOT, "kit/highlight.h"), "utf8").includes("f.read(1024 * 1024)"))
            missing.push("kit/highlight.h missing 1MiB settings.json read cap");
        const inputC = readFileSync(join(ROOT, "input/src/main.c"), "utf8");
        if (!inputC.includes("signal(SIGPIPE, SIG_IGN)") || !inputC.includes("SOCK_CLOEXEC | SOCK_NONBLOCK") || !inputC.includes("chmod(address.sun_path, 0600)"))
            missing.push("input/src/main.c missing SIGPIPE ignore, SOCK_NONBLOCK, or 0600 socket permissions");
        const styleCpp = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        if (!styleCpp.includes("return a11yPrefs().scrollBarTransient;") || !styleCpp.includes("return a11yPrefs().scrollBarJumpToSpot;"))
            missing.push("style/src/style.cpp missing unified throttled scrollbar hint cache");

        expect(missing).toEqual([]);
    });

    test("65. R2381–R2389 zero unguarded QML decodeURIComponent/JSON.parse, KWin script safety, all MJS engines & atomic Preview relocate stay wired", () => {
        const missing: string[] = [];

        const qmlRoots = [
            "shell", "kit", "settings", "files", "textedit", "preview-app", "notes",
            "calendar", "reminders", "photos", "calculator", "mail", "messages",
            "music", "activity-monitor", "disk-utility", "fontbook", "packaging", "session",
        ];
        const walkQml = (dir: string): string[] => {
            const out: string[] = [];
            if (!existsSync(dir)) return out;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                if (ent.name === "build" || ent.name === "out" || ent.name.startsWith(".")) continue;
                const full = join(dir, ent.name);
                if (ent.isDirectory()) out.push(...walkQml(full));
                else if (ent.name.endsWith(".qml")) out.push(full);
            }
            return out;
        };

        // Permanent repo-wide invariant: every decodeURIComponent( and JSON.parse( in QML must live inside a try { block
        for (const root of qmlRoots) {
            for (const file of walkQml(join(ROOT, root))) {
                const lines = readFileSync(file, "utf8").split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i];
                    if (!line) continue;
                    const trimmed = line.trim();
                    if (trimmed.startsWith("//")) continue;
                    if (line.includes("decodeURIComponent(") || line.includes("JSON.parse(")) {
                        const ctx = lines.slice(Math.max(0, i - 25), i + 1).join("\n");
                        if (!/\btry\s*\{/.test(ctx)) {
                            const kind = line.includes("decodeURIComponent(") ? "decodeURIComponent" : "JSON.parse";
                            missing.push(`${file.slice(ROOT.length + 1)}:${i + 1} unguarded ${kind}`);
                        }
                    }
                }
            }
        }

        // R2381: integer font.pixelSize rounding in FileIcon & GridPane
        if (!readFileSync(join(ROOT, "files/qml/FileIcon.qml"), "utf8").includes("Math.max(1, Math.round("))
            missing.push("files/qml/FileIcon.qml missing Math.round integer pixelSize");
        if (!readFileSync(join(ROOT, "fontbook/qml/GridPane.qml"), "utf8").includes("Math.max(1, Math.round("))
            missing.push("fontbook/qml/GridPane.qml missing Math.round integer pixelSize");

        // R2383: KWin scripts/effects try/finally & generation token safety
        if (!readFileSync(join(ROOT, "session/kwin-effects/ambrosia_windows/contents/code/main.js"), "utf8").includes("finally {"))
            missing.push("ambrosia_windows missing try/finally guard");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_spaces/contents/code/main.js"), "utf8").includes("finally {"))
            missing.push("ambrosia_spaces missing try/finally timer destroy guard");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_tiles/contents/code/main.js"), "utf8").includes("placingGen"))
            missing.push("ambrosia_tiles missing placingGen timer token guard");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_desktop/contents/code/main.js"), "utf8").includes("finally {"))
            missing.push("ambrosia_desktop missing try/finally ours guard");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_anchor/contents/code/main.js"), "utf8").includes("if (window.deleted || !old"))
            missing.push("ambrosia_anchor missing null/deleted window guard");

        // R2384–R2388: All app JS/MJS engines hardened against prototype lookup, invalid bases/dates/RRULEs & deep recursion
        if (!readFileSync(join(ROOT, "calculator/qml/mathnotes.mjs"), "utf8").includes("MAX_DEPTH"))
            missing.push("calculator/qml/mathnotes.mjs missing MAX_DEPTH guard");
        if (!readFileSync(join(ROOT, "calculator/qml/prog.mjs"), "utf8").includes("base < 2 || base > 16"))
            missing.push("calculator/qml/prog.mjs missing base < 2 || base > 16 infinite-loop guard");
        if (!readFileSync(join(ROOT, "calculator/qml/calc.mjs"), "utf8").includes("const MAX_DEPTH = 64;"))
            missing.push("calculator/qml/calc.mjs missing MAX_DEPTH guard");
        if (!readFileSync(join(ROOT, "calculator/qml/units.mjs"), "utf8").includes("const byId = Object.create(null);"))
            missing.push("calculator/qml/units.mjs missing Object.create(null) byId map");
        if (!readFileSync(join(ROOT, "calculator/qml/rpn.mjs"), "utf8").includes("const list = state?.rows ?? [];"))
            missing.push("calculator/qml/rpn.mjs missing null-safe copied() rows guard");
        if (!readFileSync(join(ROOT, "notes/qml/notes.mjs"), "utf8").includes("const kids = Object.create(null);"))
            missing.push("notes/qml/notes.mjs missing Object.create(null) kids map");
        if (!readFileSync(join(ROOT, "calendar/qml/calendar.mjs"), "utf8").includes("const taken = Object.create(null);"))
            missing.push("calendar/qml/calendar.mjs missing Object.create(null) taken map");
        if (!readFileSync(join(ROOT, "reminders/qml/reminders.mjs"), "utf8").includes("const rules = Object.assign(Object.create(null)"))
            missing.push("reminders/qml/reminders.mjs missing Object.create(null) rules map");
        if (!readFileSync(join(ROOT, "textedit/qml/xml.mjs"), "utf8").includes("Object.assign(Object.create(null), { amp:"))
            missing.push("textedit/qml/xml.mjs missing null-proto entities map");
        if (!readFileSync(join(ROOT, "textedit/qml/docx.mjs"), "utf8").includes("byId: Object.create(null)"))
            missing.push("textedit/qml/docx.mjs missing null-proto styles.byId");
        if (!readFileSync(join(ROOT, "textedit/qml/odt.mjs"), "utf8").includes("const pictures = Object.assign(Object.create(null)"))
            missing.push("textedit/qml/odt.mjs missing null-proto pictures map");
        if (!readFileSync(join(ROOT, "textedit/qml/rtf.mjs"), "utf8").includes('name.includes("..")'))
            missing.push("textedit/qml/rtf.mjs missing .. attachment traversal guard");
        if (!readFileSync(join(ROOT, "preview-app/qml/view.mjs"), "utf8").includes("Math.max(1, Math.floor(across || 1))"))
            missing.push("preview-app/qml/view.mjs missing cols >= 1 infinite-loop guard");
        if (!readFileSync(join(ROOT, "activity-monitor/qml/monitor.mjs"), "utf8").includes("(!isFinite(value) || value < 0)"))
            missing.push("activity-monitor/qml/monitor.mjs missing non-finite sort/format guard");

        // R2389 + R2433 + Round AAD: Atomic Preview relocate, canonical same-file guard & bounded JPEG/index reads
        const prevApp = readFileSync(join(ROOT, "preview-app/src/app.cpp"), "utf8");
        const pictureTurnH = readFileSync(join(ROOT, "kit/pictureturn.h"), "utf8");
        if (!prevApp.includes(".ambrosia-replace-") || !pictureTurnH.includes("sf.read(maxJpegBytes + 1)"))
            missing.push("preview-app/src/app.cpp or kit/pictureturn.h missing atomic relocate staging or bounded 128MiB JPEG metadata read");
        if (!readFileSync(join(ROOT, "textedit/src/app.cpp"), "utf8").includes("srcInfo.canonicalFilePath() == dstInfo.canonicalFilePath()"))
            missing.push("textedit/src/app.cpp missing canonical same-file relocate guard");
        if (!readFileSync(join(ROOT, "photos/src/library.cpp"), "utf8").includes("PictureTurn::"))
            missing.push("photos/src/library.cpp missing shared PictureTurn delegation");
        if (!readFileSync(join(ROOT, "files/src/fileops.cpp"), "utf8").includes("PictureTurn::"))
            missing.push("files/src/fileops.cpp missing shared PictureTurn delegation");
        if (!readFileSync(join(ROOT, "files/src/index.cpp"), "utf8").includes("file.read(maxSnapshotBytes + 1)"))
            missing.push("files/src/index.cpp missing bounded 256MiB index snapshot read");

        expect(missing).toEqual([]);
    });

    test("66. R2391–R2399 repo-wide QML hygiene (no console.log/Qt5 Connections/dict://), network/portal/archive/media/store/FreeType/PDF/crypto hardening stay wired", () => {
        const missing: string[] = [];

        const qmlRoots = [
            "shell", "kit", "settings", "files", "textedit", "preview-app", "notes",
            "calendar", "reminders", "photos", "calculator", "mail", "messages",
            "music", "activity-monitor", "disk-utility", "fontbook", "packaging", "session",
        ];
        const walkQml = (dir: string): string[] => {
            const out: string[] = [];
            if (!existsSync(dir)) return out;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                if (ent.name === "build" || ent.name === "out" || ent.name.startsWith(".")) continue;
                const full = join(dir, ent.name);
                if (ent.isDirectory()) out.push(...walkQml(full));
                else if (ent.name.endsWith(".qml")) out.push(full);
            }
            return out;
        };

        // Permanent repo-wide QML hygiene invariants across all 19 QML roots
        for (const root of qmlRoots) {
            for (const file of walkQml(join(ROOT, root))) {
                const src = readFileSync(file, "utf8");
                const rel = file.slice(ROOT.length + 1);
                if (src.includes("console.log("))
                    missing.push(`${rel} contains console.log(`);
                if (src.includes("/home/justin06lee"))
                    missing.push(`${rel} contains hardcoded /home/justin06lee`);
                if (src.includes("dict://"))
                    missing.push(`${rel} contains dead dict:// URL scheme`);
                if (/Connections\s*\{[^}]*\bon[A-Z]\w*\s*:/s.test(src))
                    missing.push(`${rel} contains deprecated Qt5 Connections handler syntax`);
            }
        }

        // R2391: site/server.ts, packaging/keyd/ambrosia-keys, packaging/plymouth/boot-picture
        const siteServer = readFileSync(join(ROOT, "site/server.ts"), "utf8");
        if (!siteServer.includes("Object.hasOwn") && !siteServer.includes("prototype"))
            missing.push("site/server.ts missing prototype-key guard");
        if (!siteServer.includes("startsWith(root + sep)"))
            missing.push("site/server.ts missing strict root+sep path confinement");
        if (!readFileSync(join(ROOT, "packaging/keyd/ambrosia-keys"), "utf8").includes("'' | -* |"))
            missing.push("packaging/keyd/ambrosia-keys missing leading-dash guard");
        if (!readFileSync(join(ROOT, "packaging/plymouth/boot-picture"), "utf8").includes("(^|[[:space:]]+)splash"))
            missing.push("packaging/plymouth/boot-picture missing first-token splash removal");

        // R2392: PdfView scheme allowlist, SpellingWindow Wiktionary, bg_sounds finite volume
        if (!readFileSync(join(ROOT, "preview-app/qml/PdfView.qml"), "utf8").includes("/^(https?:\\/\\/|mailto:|tel:)/i.test(u)"))
            missing.push("preview-app/qml/PdfView.qml missing external URL scheme allowlist");
        if (!readFileSync(join(ROOT, "kit/SpellingWindow.qml"), "utf8").includes("https://en.wiktionary.org/wiki/"))
            missing.push("kit/SpellingWindow.qml missing Wiktionary Define lookup");
        if (!readFileSync(join(ROOT, "shell/bg_sounds.py"), "utf8").includes("math.isfinite("))
            missing.push("shell/bg_sounds.py missing math.isfinite volume guard");

        // R2393: Spotlight search_convert nullMap + MAX_DEPTH & nc_weather negative modulo
        const scMjs = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        if (!scMjs.includes("function nullMap(") || !scMjs.includes("const MAX_DEPTH = 64;"))
            missing.push("shell/search_convert.mjs missing nullMap or MAX_DEPTH guard");
        if (!readFileSync(join(ROOT, "shell/nc_weather.mjs"), "utf8").includes("% 24) + 24) % 24"))
            missing.push("shell/nc_weather.mjs missing negative-modulo formatHour guard");

        // R2394: Files portal SaveFiles basename, archive symlink escape, places 1MiB cap
        if (!readFileSync(join(ROOT, "files/src/portal.cpp"), "utf8").includes("cleanBasename(pathOf(name))"))
            missing.push("files/src/portal.cpp missing SaveFiles basename sanitization");
        if (!readFileSync(join(ROOT, "files/src/expand.cpp"), "utf8").includes("AE_IFLNK"))
            missing.push("files/src/expand.cpp missing archive symlink escape guard");
        if (!readFileSync(join(ROOT, "files/src/places.cpp"), "utf8").includes("f.read(1024 * 1024)"))
            missing.push("files/src/places.cpp missing 1MiB icloud.json cap");

        // R2395/R2606: Messages password scrub, transfer timeout & ManualRedirectPolicy, Mail scheme allowlist & bare rcpt & timeout reap
        const msgClient = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        if (!msgClient.includes("setTransferTimeout(timeoutMs)") || !msgClient.includes("ManualRedirectPolicy") || !msgClient.includes("password=***"))
            missing.push("messages/src/client.cpp missing password error scrub, redirect policy, or transfer timeout");
        const mailStore = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        if (!mailStore.includes("normalizeVipKey(") || !mailStore.includes("proc.kill()"))
            missing.push("mail/src/store.cpp missing bare rcpt normalization or timeout kill/reap");

        // R2396: Thumbnailer FIFO-safe open, Photos Shot JPEG/TIFF bounds & Video UUID temp/concat guard
        if (!readFileSync(join(ROOT, "files/src/thumbnailer.cpp"), "utf8").includes("S_ISREG(st.st_mode)"))
            missing.push("files/src/thumbnailer.cpp missing FIFO-safe S_ISREG check");
        if (!readFileSync(join(ROOT, "photos/src/shot.cpp"), "utf8").includes("p[tiff] == 'I' && p[tiff + 1] == 'I'"))
            missing.push("photos/src/shot.cpp missing strict TIFF byte-order check");
        if (!readFileSync(join(ROOT, "photos/src/video.cpp"), "utf8").includes("QUuid::createUuid()"))
            missing.push("photos/src/video.cpp missing UUID temp nonce");

        // R2397: Files contents depth cap, metadata TIFF/PNG zlib bomb cap, tags 4MiB cap
        if (!readFileSync(join(ROOT, "files/src/contents.cpp"), "utf8").includes("depth > 64"))
            missing.push("files/src/contents.cpp missing recursion depth > 64 cap");
        const metaCpp = readFileSync(join(ROOT, "files/src/metadata.cpp"), "utf8");
        if (!metaCpp.includes("tiff.u16(2) != 42") || !metaCpp.includes("256 * 1024"))
            missing.push("files/src/metadata.cpp missing TIFF magic 42 or 256KiB PNG iCCP cap");
        if (!readFileSync(join(ROOT, "files/src/tags.cpp"), "utf8").includes("file.read(kMaxTagsBytes + 1)"))
            missing.push("files/src/tags.cpp missing 4MiB tags.json cap");

        // R2398: Notes/Calendar/Reminders store fallbacks & backslash guard, Music atomic copy & read caps
        for (const s of ["notes/src/store.cpp", "calendar/src/store.cpp", "reminders/src/store.cpp"]) {
            const src = readFileSync(join(ROOT, s), "utf8");
            if (!src.includes("defaultDataRoot()") || !src.includes("QLatin1Char('\\\\')"))
                missing.push(`${s} missing defaultDataRoot() fallback or backslash guard`);
        }
        const musicLib = readFileSync(join(ROOT, "music/src/library.cpp"), "utf8");
        if (!musicLib.includes(".ambrosia-tmp-") || !musicLib.includes("512 << 10"))
            missing.push("music/src/library.cpp missing atomic copy staging or sidecar lyrics cap");

        // R2399: FontBook atomic install & Repertoire monotonic cmap cap, Preview PDF outline depth cap, kit/saving cap, NoteCrypto bounds
        const fbLib = readFileSync(join(ROOT, "fontbook/src/library.cpp"), "utf8");
        if (!fbLib.includes(".ambrosia-tmp-") || !fbLib.includes("next <= code"))
            missing.push("fontbook/src/library.cpp missing atomic install staging or Repertoire monotonic cmap guard");
        if (!readFileSync(join(ROOT, "preview-app/src/document.cpp"), "utf8").includes("depth > 32 || m_outline.size() >= 10000"))
            missing.push("preview-app/src/document.cpp missing PDF outline recursion/size cap");
        if (!readFileSync(join(ROOT, "kit/saving.cpp"), "utf8").includes("f.size() <= (4 << 20)"))
            missing.push("kit/saving.cpp missing 4MiB tags.json cap");
        if (!readFileSync(join(ROOT, "notes/src/crypto.h"), "utf8").includes("iterations > 1000000"))
            missing.push("notes/src/crypto.h missing PBKDF2 iteration/size cap");

        expect(missing).toEqual([]);
    });

    test("67. R2401–R2409 100% atomic QPdfWriter repo-wide, zero unchecked QStandardPaths::writableLocation concatenations, Files/Photos/Kit/Settings/Shell hardening stay wired", () => {
        const missing: string[] = [];

        const cppRoots = [
            "kit", "settings/src", "files/src", "textedit/src", "preview-app/src", "notes/src",
            "calendar/src", "reminders/src", "photos/src", "calculator/src", "mail/src",
            "messages/src", "music/src", "activity-monitor/src", "disk-utility/src",
            "fontbook/src", "decoration", "glass", "style/src",
        ];
        const walkCpp = (dir: string): string[] => {
            const out: string[] = [];
            if (!existsSync(dir)) return out;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                if (ent.name === "build" || ent.name === "out" || ent.name.startsWith(".")) continue;
                const full = join(dir, ent.name);
                if (ent.isDirectory()) out.push(...walkCpp(full));
                else if (ent.name.endsWith(".cpp") || ent.name.endsWith(".h")) out.push(full);
            }
            return out;
        };

        // Permanent repo-wide invariants across all 19 C++ source roots:
        // 1) ZERO unchecked `QStandardPaths::writableLocation(...) + ...` concatenations
        // 2) ZERO direct non-atomic `QPdfWriter` writes to destination paths (all must stage into temp/made/outPath-inside-tmp)
        for (const root of cppRoots) {
            for (const file of walkCpp(join(ROOT, root))) {
                const rel = file.slice(ROOT.length + 1);
                const lines = readFileSync(file, "utf8").split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const l = lines[i] ?? "";
                    if (l.includes("QStandardPaths::writableLocation(") && l.includes("Location) +"))
                        missing.push(`${rel}:${i + 1} unchecked writableLocation(...) + concatenation`);
                    const pdfMatch = /\bQPdfWriter\s+\w+\(([^)]+)\)/.exec(l);
                    if (pdfMatch) {
                        const arg = (pdfMatch[1] ?? "").trim();
                        const staged = arg.includes("tmp") || arg === "made" || (rel === "kit/printing.cpp" && arg === "outPath");
                        if (!staged)
                            missing.push(`${rel}:${i + 1} non-atomic QPdfWriter(${arg})`);
                    }
                }
            }
        }

        // R2401–R2402: Files previews/app/prefs/iteminfo/index hardening
        const prevCpp = readFileSync(join(ROOT, "files/src/previews.cpp"), "utf8");
        if (!prevCpp.includes("int(width * 4)") || !prevCpp.includes("std::clamp(qCeil(d->width * scale), 1, 8192)"))
            missing.push("files/src/previews.cpp missing font/QuickLook allocation clamps");
        if (!readFileSync(join(ROOT, "files/src/app.cpp"), "utf8").includes("1000000000000LL"))
            missing.push("files/src/app.cpp missing TB disk room formatting");
        if (!readFileSync(join(ROOT, "files/src/iteminfo.cpp"), "utf8").includes("seenDirs.contains("))
            missing.push("files/src/iteminfo.cpp missing inode-cycle-safe countFolder");
        const idxCpp = readFileSync(join(ROOT, "files/src/index.cpp"), "utf8");
        if (!idxCpp.includes("t.folded.back() != '\\0'") || !idxCpp.includes("steps < 512"))
            missing.push("files/src/index.cpp missing NUL/cycle validation in snapshot load/path");

        // R2403–R2408: Photos, Calculator, Mail, Music, FontBook, DiskUtility, Calendar, Reminders, Files Thumbnailer, Settings, Kit
        if (!readFileSync(join(ROOT, "photos/src/library.cpp"), "utf8").includes(".ambrosia-tmp-"))
            missing.push("photos/src/library.cpp missing atomic copyKeeping");
        if (!readFileSync(join(ROOT, "photos/src/thumbs.cpp"), "utf8").includes("4096"))
            missing.push("photos/src/thumbs.cpp missing thumbnail side clamp");
        if (!readFileSync(join(ROOT, "calculator/src/app.cpp"), "utf8").includes("reply->read(4 << 20)"))
            missing.push("calculator/src/app.cpp missing 4MiB network reply cap");
        if (!readFileSync(join(ROOT, "music/src/app.cpp"), "utf8").includes("*.alac"))
            missing.push("music/src/app.cpp missing expanded audio import filter");
        if (!readFileSync(join(ROOT, "disk-utility/src/app.cpp"), "utf8").includes("*.qcow2"))
            missing.push("disk-utility/src/app.cpp missing QCOW2/VMDK/VDI disk image filter");
        if (!readFileSync(join(ROOT, "files/src/thumbnailer.cpp"), "utf8").includes("!joined.startsWith(trashDir"))
            missing.push("files/src/thumbnailer.cpp missing Trash path confinement");
        if (!readFileSync(join(ROOT, "settings/src/storage.cpp"), "utf8").includes("QString trashRoot()"))
            missing.push("settings/src/storage.cpp missing trashRoot() XDG fallback");
        if (!readFileSync(join(ROOT, "kit/printing.cpp"), "utf8").includes("n < 10000"))
            missing.push("kit/printing.cpp missing bounded filename collision loop");

        // R2409: Shell MJS prototype-safe lookup maps & locale-decimal percentage parsing
        const batMjs = readFileSync(join(ROOT, "shell/nc_batteries.mjs"), "utf8");
        if (!batMjs.includes("FRIENDLY_PROCESS_MAP = Object.assign(Object.create(null)") || !batMjs.includes('pctStr.replace(",", ".")'))
            missing.push("shell/nc_batteries.mjs missing null-proto process map or comma percentage normalization");
        if (!readFileSync(join(ROOT, "shell/recent_docs.mjs"), "utf8").includes("Object.assign(Object.create(null)"))
            missing.push("shell/recent_docs.mjs missing null-proto XML_ENTITIES");
        if (!readFileSync(join(ROOT, "shell/nc_calendar.mjs"), "utf8").includes("ICS_DOW_MON = Object.assign(Object.create(null)"))
            missing.push("shell/nc_calendar.mjs missing null-proto ICS_DOW_MON");
        if (!readFileSync(join(ROOT, "shell/nc_worldclock.mjs"), "utf8").includes("const parts = Object.create(null);"))
            missing.push("shell/nc_worldclock.mjs missing null-proto parts map");

        expect(missing).toEqual([]);
    });

    test("68. R2411–R2419 zero broken mktemp --suffix / IFS newline-strip, Shell/Session/ISO/C++/KWin/Style/Input hardening stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide shell-invocation guards across shell/, session/, iso/
        const shellDirs = ["shell", "session", "iso/airootfs/usr/local/bin"];
        const walkShell = (dir: string): string[] => {
            const out: string[] = [];
            if (!existsSync(dir)) return out;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                if (ent.name === "__pycache__" || ent.name.startsWith(".")) continue;
                const full = join(dir, ent.name);
                if (ent.isDirectory()) out.push(...walkShell(full));
                else out.push(full);
            }
            return out;
        };
        for (const dir of shellDirs) {
            for (const file of walkShell(join(ROOT, dir))) {
                const rel = file.slice(ROOT.length + 1);
                if (/\.(png|jpg|svg|wav|ttf|otf|woff2?)$/i.test(rel)) continue;
                const src = readFileSync(file, "utf8");
                if (/mktemp\s+--suffix=[^\s]+\s+[^\s]*XXXXXX\.[a-zA-Z0-9]+/.test(src))
                    missing.push(`${rel} uses broken mktemp --suffix= with extension template`);
                if (/IFS=\$\(printf\s+["']\\r\\n["']\)/.test(src))
                    missing.push(`${rel} uses IFS=$(printf "\\r\\n") which strips trailing newlines in POSIX sh`);
            }
        }

        // R2411–R2414: Shell process/prototype/symlink/XDG hardening
        if (!readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8").includes('out=$(mktemp "$dir/ambrosia-note-XXXXXX.txt") || exit 1'))
            missing.push("shell/MenuBar.qml missing fixed mktemp template");
        if (!readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8").includes('tmp="$(dirname "$c")/.weather.$$.tmp"'))
            missing.push("shell/NotificationCenter.qml missing PID-scoped weather temp file");
        if (!readFileSync(join(ROOT, "shell/Session.qml"), "utf8").includes('IFS=$(printf "\\\\r\\\\n."); IFS=${IFS%.}'))
            missing.push("shell/Session.qml missing newline-preserving IFS in pasteFiles");
        if (!readFileSync(join(ROOT, "shell/Screenshot.qml"), "utf8").includes("while [ -e \"$dst\" ] || [ -L \"$dst\" ]"))
            missing.push("shell/Screenshot.qml missing collision suffix loop in moveShot");
        if (!readFileSync(join(ROOT, "shell/Appearance.qml"), "utf8").includes('Active "$1" --notify'))
            missing.push("shell/Appearance.qml missing positional $1 in setNightLight");
        if (!readFileSync(join(ROOT, "shell/Settings.qml"), "utf8").includes('Quickshell.env("XDG_CONFIG_HOME")'))
            missing.push("shell/Settings.qml missing XDG_CONFIG_HOME fallback");
        if (!readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8").includes("const seen = Object.create(null);"))
            missing.push("shell/StatusPopover.qml missing null-proto Wi-Fi dedup map");
        const deskQml = readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8");
        if (!deskQml.includes('f".{os.path.basename(out)}.{os.getpid()}.tmp"') || !deskQml.includes("1000000000000"))
            missing.push("shell/DesktopIcons.qml missing PID-scoped compress temp or TB formatting");
        if (!readFileSync(join(ROOT, "shell/Apps.qml"), "utf8").includes('cfg="${XDG_CONFIG_HOME:-$HOME/.config}"'))
            missing.push("shell/Apps.qml missing XDG_CONFIG_HOME autostart support");
        if (!readFileSync(join(ROOT, "shell/Dock.qml"), "utf8").includes("Object.prototype.hasOwnProperty.call(byExt, ext)"))
            missing.push("shell/Dock.qml missing prototype-safe stackIconFor lookup");

        // R2415: Session & ISO installer POSIX hardening
        if (!readFileSync(join(ROOT, "session/gtk-appearance"), "utf8").includes('tmp="$css.tmp.$$"'))
            missing.push("session/gtk-appearance missing atomic GTK3 CSS update");
        if (!readFileSync(join(ROOT, "session/sound"), "utf8").includes('exec paplay --property=media.role=event -- "$file"'))
            missing.push("session/sound missing -- separator on paplay");
        if (!readFileSync(join(ROOT, "session/startambrosia"), "utf8").includes('next="$names/next.$$"'))
            missing.push("session/startambrosia missing PID-scoped staging dir");
        if (!readFileSync(join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install"), "utf8").includes("trap 'rm -f -- \"$answers\"' RETURN INT TERM"))
            missing.push("ambrosia-install missing cleanup trap for answers temp file");
        if (!readFileSync(join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install-system"), "utf8").includes('safe_fullname=$(printf'))
            missing.push("ambrosia-install-system missing GECOS sanitization");

        // R2416–R2419: C/C++ hardening across Activity Monitor, Disk Utility, Files, TextEdit, Notes, Style, Decoration, Glass, Input, Settings
        const samplerCpp = readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8");
        if (!samplerCpp.includes("kMaxSlurp") || !samplerCpp.includes("NLMSG_LENGTH(sizeof(inet_diag_msg))"))
            missing.push("activity-monitor/src/sampler.cpp missing bounded slurp or netlink header length check");
        const disksCpp = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        if (!disksCpp.includes("F_DUPFD_CLOEXEC") || !disksCpp.includes("QPointer<Disks> self(this);") || !disksCpp.includes("::fsync(dstDup) != 0"))
            missing.push("disk-utility/src/disks.cpp missing F_DUPFD_CLOEXEC, QPointer thread safety, or fsync check");
        if (!readFileSync(join(ROOT, "files/src/foldermodel.cpp"), "utf8").includes("d->reclen < offsetof(Dirent64, name)"))
            missing.push("files/src/foldermodel.cpp missing getdents64 reclen bounds guard");
        if (!readFileSync(join(ROOT, "textedit/src/attachments.cpp"), "utf8").includes("QSaveFile sf(outPath);"))
            missing.push("textedit/src/attachments.cpp missing atomic openAttachment write");
        if (!readFileSync(join(ROOT, "textedit/src/tables.cpp"), "utf8").includes("while (next < columns && lefts.at(next) < 0)"))
            missing.push("textedit/src/tables.cpp missing column bounds guard in Tables::lay");
        if (!readFileSync(join(ROOT, "notes/src/editor.cpp"), "utf8").includes("std::rename(QFile::encodeName(tmp).constData()"))
            missing.push("notes/src/editor.cpp missing atomic savePicture rename");
        const styleCpp = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        if (!styleCpp.includes("mt != s_mtime || sz != s_size") || !styleCpp.includes("QWindow *wh = window->windowHandle();"))
            missing.push("style/src/style.cpp missing mtime+size cache or QWindow null guard");
        if (!readFileSync(join(ROOT, "decoration/src/decoration.cpp"), "utf8").includes('QDir::homePath() + QStringLiteral("/.config")'))
            missing.push("decoration/src/decoration.cpp missing XDG fallback");
        if (!readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8").includes("std::isfinite(x)"))
            missing.push("glass/effect/glass.cpp missing finiteness guard in ownPane");
        if (!readFileSync(join(ROOT, "glass/effect/protocol.cpp"), "utf8").includes("if (!glass)"))
            missing.push("glass/effect/protocol.cpp missing null GlassResource check");
        const inputC = readFileSync(join(ROOT, "input/src/main.c"), "utf8");
        if (!inputC.includes("static bool write_all(") || !inputC.includes("umask(0077)"))
            missing.push("input/src/main.c missing write_all or atomic socket umask");
        if (!readFileSync(join(ROOT, "settings/src/displays.cpp"), "utf8").includes("if (!std::isfinite(scale))"))
            missing.push("settings/src/displays.cpp missing finiteness guards");
        if (!readFileSync(join(ROOT, "settings/src/network.cpp"), "utf8").includes("if (!allowed.contains(m_firewallBackend))"))
            missing.push("settings/src/network.cpp missing firewall backend allowlist");

        expect(missing).toEqual([]);
    });

    test("69. R2421–R2429 100% Settings backends, install/packaging scripts, KWin/LockScreen & Kit headers hardening stay wired", () => {
        const missing: string[] = [];

        // R2421–R2425: Settings C++ backends
        if (!readFileSync(join(ROOT, "settings/src/wifi.cpp"), "utf8").includes("if (!settings || settings->connectionType() != ConnectionSettings::Wireless)"))
            missing.push("settings/src/wifi.cpp missing null ConnectionSettings guard");
        const soundCpp = readFileSync(join(ROOT, "settings/src/sound.cpp"), "utf8");
        if (!soundCpp.includes("std::isfinite(fraction)") || !soundCpp.includes('QStringLiteral("pw-play")'))
            missing.push("settings/src/sound.cpp missing finiteness guard or pw-play fallback");
        if (!readFileSync(join(ROOT, "settings/src/bluetooth.cpp"), "utf8").includes("if (m_manager->rfkill())"))
            missing.push("settings/src/bluetooth.cpp missing rfkill null check");
        const printersCpp = readFileSync(join(ROOT, "settings/src/printers.cpp"), "utf8");
        if (!printersCpp.includes("bool validPrinterName(") || !printersCpp.includes("QCoreApplication::instance()"))
            missing.push("settings/src/printers.cpp missing validPrinterName or QCoreApplication null guard");
        if (!readFileSync(join(ROOT, "settings/src/power.cpp"), "utf8").includes("std::isfinite(pct)"))
            missing.push("settings/src/power.cpp missing battery finiteness guards");
        const accountsCpp = readFileSync(join(ROOT, "settings/src/accounts.cpp"), "utf8");
        if (!accountsCpp.includes("::explicit_bzero(utf8.data()") || !accountsCpp.includes("FD_CLOEXEC"))
            missing.push("settings/src/accounts.cpp missing explicit_bzero secret wipe or PTY FD_CLOEXEC");
        if (!readFileSync(join(ROOT, "settings/src/sharing.cpp"), "utf8").includes("validHost.match(wanted)"))
            missing.push("settings/src/sharing.cpp missing RFC 1123 hostname validation");
        if (!readFileSync(join(ROOT, "settings/src/privacy.cpp"), "utf8").includes("mounts.read(4 << 20)"))
            missing.push("settings/src/privacy.cpp missing bounded mountinfo read");
        if (!readFileSync(join(ROOT, "settings/src/about.cpp"), "utf8").includes("file.read(2 << 20)"))
            missing.push("settings/src/about.cpp missing bounded readFile");
        if (!readFileSync(join(ROOT, "settings/src/storage.cpp"), "utf8").includes('QStringLiteral("1 byte")'))
            missing.push("settings/src/storage.cpp missing singular 1 byte formatting");
        if (!readFileSync(join(ROOT, "settings/src/datetime.cpp"), "utf8").includes("--max-filesize"))
            missing.push("settings/src/datetime.cpp missing curl max-filesize cap");
        if (!readFileSync(join(ROOT, "settings/src/loginitems.cpp"), "utf8").includes("p.kill();"))
            missing.push("settings/src/loginitems.cpp missing QProcess timeout reap");
        if (!readFileSync(join(ROOT, "settings/src/access.cpp"), "utf8").includes("if (!std::isfinite(value))"))
            missing.push("settings/src/access.cpp missing pointerSize finiteness guard");
        if (!readFileSync(join(ROOT, "settings/src/region.cpp"), "utf8").includes("locales.kill();"))
            missing.push("settings/src/region.cpp missing locale QProcess timeout reap");
        if (!readFileSync(join(ROOT, "settings/src/windowing.cpp"), "utf8").includes("if (!validCorners.contains(corner))"))
            missing.push("settings/src/windowing.cpp missing hot-corner allowlist");
        if (!readFileSync(join(ROOT, "settings/src/mouse.cpp"), "utf8").includes("if (!std::isfinite(value))"))
            missing.push("settings/src/mouse.cpp missing finiteness guards");
        if (!readFileSync(join(ROOT, "settings/src/trackpad.cpp"), "utf8").includes("if (!std::isfinite(value))"))
            missing.push("settings/src/trackpad.cpp missing finiteness guard");
        if (!readFileSync(join(ROOT, "settings/src/nightshift.cpp"), "utf8").includes("if (!std::isfinite(warmth))"))
            missing.push("settings/src/nightshift.cpp missing warmth finiteness guard");
        if (!readFileSync(join(ROOT, "settings/src/connectiondetails.cpp"), "utf8").includes("if (address.isNull())"))
            missing.push("settings/src/connectiondetails.cpp missing invalid DNS address filter");

        // R2426–R2429: Packaging/install scripts, KWin effects/scripts, LockScreen, Kit headers
        if (!readFileSync(join(ROOT, "tools/install.sh"), "utf8").includes("if command -v fc-cache >/dev/null 2>&1; then"))
            missing.push("tools/install.sh missing set-e-safe fc-cache check");
        if (!readFileSync(join(ROOT, "packaging/ambrosia-keyring.install"), "utf8").includes("if [ -x usr/bin/pacman-key ] && usr/bin/pacman-key -l"))
            missing.push("packaging/ambrosia-keyring.install missing pacman-key check in populate_ambrosia");
        if (!readFileSync(join(ROOT, "packaging/plymouth/boot-picture"), "utf8").includes("set -euo pipefail"))
            missing.push("packaging/plymouth/boot-picture missing pipefail");
        if (!readFileSync(join(ROOT, "tools/build-iso.sh"), "utf8").includes("trap 'rm -rf -- \"$profile\"' EXIT"))
            missing.push("tools/build-iso.sh missing profile cleanup trap");
        if (!readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/MissionScreen.qml"), "utf8").includes("leftWin.deleted || rightWin.deleted"))
            missing.push("MissionScreen.qml missing deleted-window guards");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_tiles/contents/code/main.js"), "utf8").includes("const previousGeometry = Object.create(null);"))
            missing.push("ambrosia_tiles missing null-proto state maps");
        if (!readFileSync(join(ROOT, "session/kwin-effects/ambrosia_windows/contents/code/main.js"), "utf8").includes("const alive = windows.filter(w => w && !w.deleted);"))
            missing.push("ambrosia_windows missing deleted-window filter in bringBack");
        if (!readFileSync(join(ROOT, "session/plasma-shell/org.ambrosia.desktop/contents/lockscreen/LockScreen.qml"), "utf8").includes("if (Number.isFinite(rem) && rem > 0)"))
            missing.push("LockScreen.qml missing finite timer remaining guard");
        if (!readFileSync(join(ROOT, "kit/speech.h"), "utf8").includes("mt != s_mtime || sz != s_size"))
            missing.push("kit/speech.h missing mtime+size cache");
        if (!readFileSync(join(ROOT, "kit/share.h"), "utf8").includes("QFileDevice::ReadOwner | QFileDevice::WriteOwner"))
            missing.push("kit/share.h missing 0600 temp file permissions");
        if (!readFileSync(join(ROOT, "kit/livetext.h"), "utf8").includes("mt != s_mtime || sz != s_size"))
            missing.push("kit/livetext.h missing mtime+size cache");
        if (!readFileSync(join(ROOT, "kit/clock.h"), "utf8").includes("mt != s_mtime || sz != s_size"))
            missing.push("kit/clock.h missing mtime+size cache");
        if (!readFileSync(join(ROOT, "kit/highlight.h"), "utf8").includes("inline QString kitConfigDir()"))
            missing.push("kit/highlight.h missing kitConfigDir() XDG fallback");

        expect(missing).toEqual([]);
    });

    test("70. R2431–R2439 zero unbounded QProcess::execute, zero multiline unchecked writableLocation, bounded reads/PDFs, FileOps QPointer, review/tools/iCloud hardening stay wired", () => {
        const missing: string[] = [];

        // Repo-wide C++ invariants across all 20 C++ source roots:
        // (1) Zero unbounded QProcess::execute( calls (all subprocesses must have explicit timeouts).
        // (2) Zero unchecked single- or multi-line QStandardPaths::writableLocation(...) + concatenations.
        const cppRoots = [
            "mail", "messages", "textedit", "notes", "preview-app", "files", "music",
            "photos", "calendar", "reminders", "fontbook", "calculator", "activity-monitor",
            "disk-utility", "settings", "kit", "style", "decoration", "glass", "input",
        ];
        const execHits: string[] = [];
        const wlHits: string[] = [];
        const walkCpp = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, ent.name);
                if (ent.isDirectory()) {
                    if (ent.name === "build" || ent.name === "out" || ent.name === ".git") continue;
                    walkCpp(full);
                } else if (/\.(cpp|cc|h|hpp)$/.test(ent.name)) {
                    const src = readFileSync(full, "utf8");
                    const rel = relative(ROOT, full);
                    if (src.includes("QProcess::execute("))
                        execHits.push(rel);
                    if (/QStandardPaths::writableLocation\([^)]*\)\s*\+/.test(src))
                        wlHits.push(rel);
                }
            }
        };
        for (const r of cppRoots) walkCpp(join(ROOT, r));
        if (execHits.length > 0)
            missing.push(`unbounded QProcess::execute found in: ${execHits.join(", ")}`);
        if (wlHits.length > 0)
            missing.push(`unchecked writableLocation(...) + found in: ${wlHits.join(", ")}`);

        // R2431–R2433: Mail/Messages/AppleAccount/App stores & bounded JPEG/font/index reads
        const mailStore = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        const mailImap = readFileSync(join(ROOT, "mail/src/imap_client.cpp"), "utf8");
        if (!mailImap.includes("kMaxLiteralBytes") || !mailStore.includes("cleanHeader") || (!mailStore.includes("f.read(64 << 20)") && !mailStore.includes("f.read(kMaxMboxBytes + 1)")))
            missing.push("mail/src/{store,imap_client}.cpp missing IMAP 32 MiB cap, mbox header sanitization or bounded load");
        const msgClient = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        if (!msgClient.includes("if (!endpoint.isValid())") || !msgClient.includes("reply->read(16 << 20)"))
            missing.push("messages/src/client.cpp missing endpoint URL validation or bounded reply reads");
        const appleAcc = readFileSync(join(ROOT, "settings/src/appleaccount.cpp"), "utf8");
        if (!appleAcc.includes('base = QDir::homePath() + QStringLiteral("/.config")') || !appleAcc.includes("exitStatus == QProcess::NormalExit"))
            missing.push("settings/src/appleaccount.cpp missing XDG fallback or NormalExit check");
        if (!readFileSync(join(ROOT, "textedit/src/app.cpp"), "utf8").includes("maxDocumentBytes"))
            missing.push("textedit/src/app.cpp missing 64MiB maxDocumentBytes cap");
        if (!readFileSync(join(ROOT, "notes/src/store.cpp"), "utf8").includes("source.read(largest + 1)"))
            missing.push("notes/src/store.cpp missing bounded read(largest + 1)");
        if (!readFileSync(join(ROOT, "calendar/src/store.cpp"), "utf8").includes("source.read(largest + 1)"))
            missing.push("calendar/src/store.cpp missing bounded read(largest + 1)");
        if (!readFileSync(join(ROOT, "reminders/src/store.cpp"), "utf8").includes("source.read(largest + 1)"))
            missing.push("reminders/src/store.cpp missing bounded read(largest + 1)");
        if (!readFileSync(join(ROOT, "files/src/previews.cpp"), "utf8").includes("maxFontBytes"))
            missing.push("files/src/previews.cpp missing bounded font read");

        // R2434–R2438: Review site, preview, Music M3U, tools scripts, FileOps QPointer, finite PDF bounds
        const siteSrv = readFileSync(join(ROOT, "site/server.ts"), "utf8");
        if (!siteSrv.includes("realpathSync") || !siteSrv.includes("renameSync"))
            missing.push("site/server.ts missing atomic renameSync or symlink realpathSync guard");
        if (!readFileSync(join(ROOT, "site/review.ts"), "utf8").includes("Object.prototype.hasOwnProperty.call(state.items"))
            missing.push("site/review.ts missing own-property check");
        const prevJs = readFileSync(join(ROOT, "preview/preview.js"), "utf8");
        if (!prevJs.includes("pointercancel") || !prevJs.includes("/^[a-z0-9-]+$/i.test(p)"))
            missing.push("preview/preview.js missing pointercancel or ?open= selector guard");
        if (!readFileSync(join(ROOT, "music/src/library.cpp"), "utf8").includes("cleanM3uLine"))
            missing.push("music/src/library.cpp missing M3U newline sanitizer");
        if (!readFileSync(join(ROOT, "tools/live.sh"), "utf8").includes("invalid shot name"))
            missing.push("tools/live.sh missing shot name validation");
        if (!readFileSync(join(ROOT, "tools/glass-try.sh"), "utf8").includes('[ -f "$N/info.txt" ]'))
            missing.push("tools/glass-try.sh missing info.txt guard");
        if (!readFileSync(join(ROOT, "tools/publish-repo.sh"), "utf8").includes("shopt -s nullglob"))
            missing.push("tools/publish-repo.sh missing nullglob guard");
        if (!readFileSync(join(ROOT, "tools/repo-check.sh"), "utf8").includes("mktemp -d /tmp/ambrosia-fresh-cache"))
            missing.push("tools/repo-check.sh missing mktemp cache directory");
        if (!readFileSync(join(ROOT, "tools/vm.sh"), "utf8").includes("shopt -s nullglob"))
            missing.push("tools/vm.sh missing nullglob ISO finder");
        const fileOps = readFileSync(join(ROOT, "files/src/fileops.cpp"), "utf8");
        const pictureTurn = readFileSync(join(ROOT, "kit/pictureturn.h"), "utf8");
        if (!fileOps.includes("QPointer<FileOps> self(this)") || !fileOps.includes("PictureTurn::spliceJpegMetadata") || !pictureTurn.includes("QSaveFile outFile(targetDst)") || !fileOps.includes("runBoundedProcess"))
            missing.push("files/src/fileops.cpp missing QPointer safety, atomic JPEG QSaveFile or runBoundedProcess");
        const photosLib = readFileSync(join(ROOT, "photos/src/library.cpp"), "utf8");
        if (!photosLib.includes("PictureTurn::spliceJpegMetadata") || !photosLib.includes("runBoundedProcess") || !photosLib.includes("std::isfinite(paper.width())"))
            missing.push("photos/src/library.cpp missing atomic JPEG QSaveFile, runBoundedProcess or finite print bounds");
        if (!readFileSync(join(ROOT, "files/src/iteminfo.cpp"), "utf8").includes("proc.kill();"))
            missing.push("files/src/iteminfo.cpp missing bounded xdg-mime timeout");
        for (const pdfFile of [
            "mail/src/app.cpp", "messages/src/app.cpp", "textedit/src/editor.cpp",
            "notes/src/editor.cpp", "calendar/src/app.cpp", "reminders/src/app.cpp",
            "fontbook/src/app.cpp", "preview-app/src/app.cpp",
        ]) {
            const src = readFileSync(join(ROOT, pdfFile), "utf8");
            if (!src.includes("std::isfinite("))
                missing.push(`${pdfFile} missing finite PDF paper bounds`);
        }

        // R2439: iCloud sync engine security & atomic credential/cookie storage
        const icloudPy = readFileSync(join(ROOT, "icloud/ambrosia-icloud"), "utf8");
        if (!icloudPy.includes("def safe_child_path(") || !icloudPy.includes("def atomic_write_bytes(")
            || !icloudPy.includes("def _is_http_url(") || !icloudPy.includes("os.umask(0o077)"))
            missing.push("icloud/ambrosia-icloud missing path traversal, atomic 0600 write, URL scheme or cookie umask hardening");

        expect(missing).toEqual([]);
    });

    test("71. R2441–R2449 zero unchecked qApp worker invokes, zero unchecked makeShadow derefs, zero QML eval(), bounded collision loops & app/tool/script hardening stay wired", () => {
        const missing: string[] = [];

        // Repo-wide C++ invariants across all 20 C++ source roots:
        // (1) Zero unchecked QMetaObject::invokeMethod(qApp calls (must snapshot QCoreApplication::instance()).
        // (2) Zero unchecked makeShadow(...)-> or `if (!shadow->create())` dereferences.
        const cppRoots = [
            "mail", "messages", "textedit", "notes", "preview-app", "files", "music",
            "photos", "calendar", "reminders", "fontbook", "calculator", "activity-monitor",
            "disk-utility", "settings", "kit", "style", "decoration", "glass", "input",
        ];
        const qAppHits: string[] = [];
        const shadowHits: string[] = [];
        const walkCpp = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, ent.name);
                if (ent.isDirectory()) {
                    if (ent.name === "build" || ent.name === "out" || ent.name === ".git") continue;
                    walkCpp(full);
                } else if (/\.(cpp|cc|h|hpp)$/.test(ent.name)) {
                    const src = readFileSync(full, "utf8");
                    const rel = relative(ROOT, full);
                    if (src.includes("QMetaObject::invokeMethod(qApp"))
                        qAppHits.push(rel);
                    if (/makeShadow\([^)]*\)\s*->/.test(src) || /if\s*\(\s*!shadow->create\(\)\s*\)/.test(src))
                        shadowHits.push(rel);
                }
            }
        };
        for (const r of cppRoots) walkCpp(join(ROOT, r));
        if (qAppHits.length > 0)
            missing.push(`unchecked QMetaObject::invokeMethod(qApp found in: ${qAppHits.join(", ")}`);
        if (shadowHits.length > 0)
            missing.push(`unchecked makeShadow deref found in: ${shadowHits.join(", ")}`);

        // Repo-wide QML/JS invariant across all 19 QML roots: zero bare eval( calls
        const qmlRoots = [
            "shell", "session", "kit", "settings", "files", "calculator", "calendar",
            "reminders", "notes", "textedit", "preview-app", "photos", "fontbook",
            "disk-utility", "activity-monitor", "mail", "messages", "music", "packaging",
        ];
        const evalHits: string[] = [];
        for (const r of qmlRoots) {
            for (const file of collectQml(join(ROOT, r))) {
                const src = readFileSync(file, "utf8");
                if (/\beval\s*\(/.test(src))
                    evalHits.push(relative(ROOT, file));
            }
        }
        if (evalHits.length > 0)
            missing.push(`eval() call found in QML/JS: ${evalHits.join(", ")}`);

        // R2441–R2442: Python tools, emoji unescaping, SDDM, keyd, ISO automated script
        const bgPy = readFileSync(join(ROOT, "shell/bg_sounds.py"), "utf8");
        if (!bgPy.includes("except OSError:") || !bgPy.includes("max(0, args.frames)"))
            missing.push("shell/bg_sounds.py missing OSError handler or frames clamp");
        for (const py of ["tools/blur.py", "tools/crop.py", "tools/px.py", "tools/tosrgb.py"]) {
            if (!readFileSync(join(ROOT, py), "utf8").includes("with open("))
                missing.push(`${py} missing with open() context manager`);
        }
        const emojiTs = readFileSync(join(ROOT, "tools/emoji.ts"), "utf8");
        if (emojiTs.indexOf('"&lt;"') > emojiTs.indexOf('"&amp;"'))
            missing.push("tools/emoji.ts decodes &amp; before &lt;");
        const sddmQml = readFileSync(join(ROOT, "packaging/sddm-theme/Main.qml"), "utf8");
        if (!sddmQml.includes("Math.max(1,") || !sddmQml.includes('typeof keyboard !== "undefined"'))
            missing.push("packaging/sddm-theme/Main.qml missing layoutText clamp or keyboard guard");
        if (!readFileSync(join(ROOT, "packaging/keyd/ambrosia-keys"), "utf8").includes("'' | '#'* | -*)"))
            missing.push("packaging/keyd/ambrosia-keys missing leading-dash binding rejection");
        if (!readFileSync(join(ROOT, "iso/airootfs/root/.automated_script.sh"), "utf8").includes("--connect-timeout"))
            missing.push("iso/airootfs/root/.automated_script.sh missing curl timeout");

        // R2443–R2445: Kit printing/zones/spelling/saving & bounded collision loops + atomic duplicates
        const printCpp = readFileSync(join(ROOT, "kit/printing.cpp"), "utf8");
        if (!printCpp.includes("QTemporaryDir") || !printCpp.includes("QCoreApplication::instance()") || !printCpp.includes("dests && i < count"))
            missing.push("kit/printing.cpp missing QTemporaryDir, QCoreApplication::instance() or CUPS dests null guard");
        if (!readFileSync(join(ROOT, "kit/zones.h"), "utf8").includes("std::isfinite(at)"))
            missing.push("kit/zones.h missing finite at guard");
        const spellCpp = readFileSync(join(ROOT, "kit/spelling.cpp"), "utf8");
        if (!spellCpp.includes("n > 64 || m > 64") || !spellCpp.includes("std::isfinite("))
            missing.push("kit/spelling.cpp missing damerauDistance cap or finite geometry guards");
        for (const bounded of [
            "photos/src/library.cpp", "photos/src/video.cpp", "preview-app/src/app.cpp",
            "textedit/src/app.cpp", "files/src/fileops.cpp", "files/src/expand.cpp", "files/src/tags.cpp",
        ]) {
            if (!readFileSync(join(ROOT, bounded), "utf8").includes("< 10000"))
                missing.push(`${bounded} missing < 10000 bounded unique-name collision loop`);
        }

        // R2446–R2449: Files places/portal/prefs/app, Calculator, Preview info, Watch daemons, FontBook, DiskUtility, Notes
        if (!readFileSync(join(ROOT, "files/src/portal.cpp"), "utf8").includes("name = cleanBasename(name);"))
            missing.push("files/src/portal.cpp missing basename sanitization for current_name");
        if (!readFileSync(join(ROOT, "files/src/prefs.cpp"), "utf8").includes("QFileInfo(archivePath).absolutePath()"))
            missing.push("files/src/prefs.cpp missing absolutePath fallback in archiveDestinationDir");
        if (!readFileSync(join(ROOT, "calculator/src/app.cpp"), "utf8").includes("std::isfinite(at)"))
            missing.push("calculator/src/app.cpp missing finite m_ratesAt guard");
        if (!readFileSync(join(ROOT, "calendar/src/watch.cpp"), "utf8").includes("std::isfinite("))
            missing.push("calendar/src/watch.cpp missing finite timestamp guard");
        if (!readFileSync(join(ROOT, "reminders/src/watch.cpp"), "utf8").includes("std::isfinite("))
            missing.push("reminders/src/watch.cpp missing finite timestamp guard");
        const fbLib = readFileSync(join(ROOT, "fontbook/src/library.cpp"), "utf8");
        if (!fbLib.includes("kMaxFontCompareBytes") || !fbLib.includes("canonicalFilePath()") || !fbLib.includes("kMaxDisabledStoreBytes"))
            missing.push("fontbook/src/library.cpp missing bounded sameFile, canonical isUser or bounded loadDisabled");
        if (!readFileSync(join(ROOT, "fontbook/src/app.cpp"), "utf8").includes("folderName.remove(QChar(0))"))
            missing.push("fontbook/src/app.cpp missing NUL sanitization in exportFonts");
        if (!readFileSync(join(ROOT, "disk-utility/src/app.cpp"), "utf8").includes("name.remove(QChar(0))"))
            missing.push("disk-utility/src/app.cpp missing NUL sanitization in saveTextFile");
        if (!readFileSync(join(ROOT, "notes/src/app.cpp"), "utf8").includes("if (arr.isEmpty())"))
            missing.push("notes/src/app.cpp missing empty array guard in takeKept");
        const filesApp = readFileSync(join(ROOT, "files/src/app.cpp"), "utf8");
        if (!filesApp.includes("kMaxKeptWindowsBytes") || !filesApp.includes("patterns.size() >= 512"))
            missing.push("files/src/app.cpp missing bounded restore or accepts pattern cache cap");

        expect(missing).toEqual([]);
    });

    test("72. R2451–R2459 zero multiline invokeMethod(qApp), zero primaryScreen/focusWindow direct derefs, zero non-atomic remove+rename, Files/Photos/Music/TextEdit/Preview/DiskUtility/ActivityMonitor/Shell hardening stay wired", () => {
        const missing: string[] = [];

        // Repo-wide C++ invariants across all 20 C++ source roots:
        // (1) Zero single- or multi-line unchecked QMetaObject::invokeMethod(\s*qApp\b calls.
        // (2) Zero direct primaryScreen()-> or focusWindow()-> dereferences.
        // (3) Zero non-atomic QFile::remove(...) followed by QFile::rename(...).
        const cppRoots = [
            "mail", "messages", "textedit", "notes", "preview-app", "files", "music",
            "photos", "calendar", "reminders", "fontbook", "calculator", "activity-monitor",
            "disk-utility", "settings", "kit", "style", "decoration", "glass", "input",
        ];
        const walkCpp = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, ent.name);
                if (ent.isDirectory()) {
                    if (ent.name === "build" || ent.name === "out" || ent.name === ".git") continue;
                    walkCpp(full);
                } else if (/\.(cpp|cc|h|hpp)$/.test(ent.name)) {
                    const src = readFileSync(full, "utf8");
                    const rel = relative(ROOT, full);
                    if (/QMetaObject::invokeMethod\s*\(\s*qApp\b/.test(src))
                        missing.push(`${rel} has unchecked multiline QMetaObject::invokeMethod(qApp)`);
                    if (src.includes("primaryScreen()->") || src.includes("focusWindow()->"))
                        missing.push(`${rel} has unchecked primaryScreen()-> or focusWindow()-> deref`);
                    if (/QFile::remove\([^)]+\)\s*;\s*(?:if\s*\(\s*!?\s*)?QFile::rename\(/.test(src))
                        missing.push(`${rel} has non-atomic QFile::remove + QFile::rename`);
                }
            }
        };
        for (const r of cppRoots) walkCpp(join(ROOT, r));

        // R2451: Files contents/thumbnailer/metadata/main
        if (!readFileSync(join(ROOT, "files/src/contents.cpp"), "utf8").includes("d->reclen < offsetof(Dirent64, name) || offset + long(d->reclen) > n"))
            missing.push("files/src/contents.cpp missing getdents64 reclen bounds");
        if (!readFileSync(join(ROOT, "files/src/thumbnailer.cpp"), "utf8").includes("kinds.size() >= 2048"))
            missing.push("files/src/thumbnailer.cpp missing kinds cache cap");
        if (!readFileSync(join(ROOT, "files/src/metadata.cpp"), "utf8").includes("std::isfinite(pic.exifX)"))
            missing.push("files/src/metadata.cpp missing finite EXIF bounds");
        if (!readFileSync(join(ROOT, "files/src/main.cpp"), "utf8").includes("std::clamp(requested.width(), 1, 1024)"))
            missing.push("files/src/main.cpp missing clamped image provider size");

        // R2452: Photos & Music
        if (!readFileSync(join(ROOT, "photos/src/shot.cpp"), "utf8").includes("value <= 64.0"))
            missing.push("photos/src/shot.cpp missing aperture exponent bound");
        if (!readFileSync(join(ROOT, "photos/src/thumbs.cpp"), "utf8").includes("std::clamp(m_asked.width(), 1, 8192)"))
            missing.push("photos/src/thumbs.cpp missing bounded requested image clamp");
        if (!readFileSync(join(ROOT, "photos/src/video.cpp"), "utf8").includes("kMaxToolStdout"))
            missing.push("photos/src/video.cpp missing bounded ffmpeg stdout cap");
        if (!readFileSync(join(ROOT, "music/src/app.cpp"), "utf8").includes("kMaxIcloudBytes"))
            missing.push("music/src/app.cpp missing bounded icloud.json read");

        // R2453: TextEdit, Preview & Notes
        if (!readFileSync(join(ROOT, "textedit/src/attachments.cpp"), "utf8").includes("qBound(1, requestedSize.width(), 1024)"))
            missing.push("textedit/src/attachments.cpp missing clamped icon request size");
        if (!readFileSync(join(ROOT, "textedit/src/docx.cpp"), "utf8").includes("reading.entries >= 4096"))
            missing.push("textedit/src/docx.cpp missing 4096 DOCX entry cap");
        if (!readFileSync(join(ROOT, "textedit/src/tables.cpp"), "utf8").includes("if (block.layout())"))
            missing.push("textedit/src/tables.cpp missing block.layout() null check");
        const prevDoc = readFileSync(join(ROOT, "preview-app/src/document.cpp"), "utf8");
        if (!prevDoc.includes("kMaxSearchMatches") || !prevDoc.includes("kMaxAllTextChars"))
            missing.push("preview-app/src/document.cpp missing search/allText caps");
        if (!readFileSync(join(ROOT, "preview-app/src/pages.cpp"), "utf8").includes("std::isfinite(points.width())"))
            missing.push("preview-app/src/pages.cpp missing finite page scaling guard");

        // R2454–R2456: Files flow/tags/expand/foldermodel/index, DiskUtility, ActivityMonitor
        if (!readFileSync(join(ROOT, "files/src/flow.cpp"), "utf8").includes("flow->width() <= 0"))
            missing.push("files/src/flow.cpp missing zero-width division guard");
        if (!readFileSync(join(ROOT, "files/src/expand.cpp"), "utf8").includes("ftype == AE_IFBLK"))
            missing.push("files/src/expand.cpp missing special device node skip");
        const fmCpp = readFileSync(join(ROOT, "files/src/foldermodel.cpp"), "utf8");
        if (!fmCpp.includes("m_kinds.size() >= 2048") || !fmCpp.includes("if (++depth > 32)"))
            missing.push("files/src/foldermodel.cpp missing m_kinds cap or openAllIn depth cap");
        const idxCpp = readFileSync(join(ROOT, "files/src/index.cpp"), "utf8");
        if (!idxCpp.includes("size_t(written) >= sizeof path") || !idxCpp.includes("steps < 512"))
            missing.push("files/src/index.cpp missing tagsAt snprintf check or inScope cycle cap");
        const disksCpp = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        if (!disksCpp.includes("Invalid partition offset or size") || !disksCpp.includes(".ambrosia-tmp-"))
            missing.push("disk-utility/src/disks.cpp missing finite partition guard or UUID convertImage");
        if (!readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8").includes("message->idiag_family != AF_INET"))
            missing.push("activity-monitor/src/sampler.cpp missing netlink address family guard");

        // R2457–R2459: Shell Search, NotificationCenter, Stack, DesktopIcons, Session
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        if (!searchQml.includes("where(file.path.slice(0, file.path.lastIndexOf(\"/\")))")
            || !searchQml.includes("String(modelData.title ?? \"\")")
            || !searchQml.includes("function hasOwn("))
            missing.push("shell/Search.qml missing Files-scope parent fix, Accessible title fix or hasOwn guard");
        const ncQml = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        if (!ncQml.includes("PERCENT-COMPLETE:100") || !ncQml.includes("if len(rows) >= 2000:"))
            missing.push("shell/NotificationCenter.qml missing VALARM/PERCENT-COMPLETE VTODO fix or bounded Photos scan");
        const stackQml = readFileSync(join(ROOT, "shell/Stack.qml"), "utf8");
        if (!stackQml.includes('!path.startsWith(base + "/")') || !stackQml.includes("os.path.lexists(out)"))
            missing.push("shell/Stack.qml missing folder delete confinement or bounded lexists zip");
        if (!readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8").includes("const next = Object.create(null);"))
            missing.push("shell/DesktopIcons.qml missing null-proto cleanUpBy map");
        if (!readFileSync(join(ROOT, "shell/Session.qml"), "utf8").includes("Object.prototype.hasOwnProperty.call(uiEffectSounds, name)"))
            missing.push("shell/Session.qml missing prototype-safe uiEffectSounds lookup");

        expect(missing).toEqual([]);
    });

    test("73. R2461–R2469 zero unencoded file:// user-path concatenations across Shell/Files/Photos/Settings & full Shell/Kit/MJS hardening stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide invariant: zero raw unencoded `"file://" +` user-path concatenations across Shell, Files, Photos, and Settings QML
        const qmlRoots = ["shell", "files/qml", "photos/qml", "settings/qml"];
        const walkQml = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, ent.name);
                if (ent.isDirectory()) {
                    if (ent.name === "build" || ent.name === "out" || ent.name === ".git") continue;
                    walkQml(full);
                } else if (ent.name.endsWith(".qml")) {
                    const rel = relative(ROOT, full);
                    const lines = readFileSync(full, "utf8").split("\n");
                    for (let i = 0; i < lines.length; i++) {
                        const l = lines[i] ?? "";
                        if (l.includes('"file://" +') && !l.includes("encodeURIComponent") && !l.includes("Quickshell.shellDir"))
                            missing.push(`${rel}:${i + 1} raw unencoded "file://" + concatenation`);
                    }
                }
            }
        };
        for (const r of qmlRoots) walkQml(join(ROOT, r));

        // R2461: NotificationStore, FileKinds, Screenshot
        const nsQml = readFileSync(join(ROOT, "shell/NotificationStore.qml"), "utf8");
        if (!nsQml.includes("property var mutedUntil: Object.create(null)") || !nsQml.includes("FileKinds.url(icon)"))
            missing.push("shell/NotificationStore.qml missing null-proto mutedUntil or FileKinds.url(icon)");
        const fkQml = readFileSync(join(ROOT, "shell/FileKinds.qml"), "utf8");
        if (!fkQml.includes("Object.prototype.hasOwnProperty.call(extIcons, ext)") || !fkQml.includes("Session.openTerminal("))
            missing.push("shell/FileKinds.qml missing proto-safe extIcon or Session.openTerminal");
        if (!readFileSync(join(ROOT, "shell/Screenshot.qml"), "utf8").includes('[ "$n" -ge 10000 ] && exit 1'))
            missing.push("shell/Screenshot.qml missing bounded collision loop");

        // R2462: Apps, Badges, Timers, Settings
        const appsQml = readFileSync(join(ROOT, "shell/Apps.qml"), "utf8");
        if (!appsQml.includes('["kill", "-KILL", "--"]') || !appsQml.includes('/var/lib/flatpak/exports/share/applications'))
            missing.push("shell/Apps.qml missing kill -- guard or Flatpak autostart support");
        const badgesQml = readFileSync(join(ROOT, "shell/Badges.qml"), "utf8");
        if (!badgesQml.includes("property var entries: Object.create(null)") || !badgesQml.includes("Object.keys(entries).length >= 256"))
            missing.push("shell/Badges.qml missing null-proto entries or 256-entry cap");
        if (!readFileSync(join(ROOT, "shell/Timers.qml"), "utf8").includes('Quickshell.env("XDG_CONFIG_HOME")'))
            missing.push("shell/Timers.qml missing XDG_CONFIG_HOME fallback");
        if (!readFileSync(join(ROOT, "shell/Settings.qml"), "utf8").includes("property var extraKeys: Object.create(null)"))
            missing.push("shell/Settings.qml missing null-proto extraKeys");

        // R2463: InputSources, Brightness, Appearance, EmojiPicker
        if (!readFileSync(join(ROOT, "shell/InputSources.qml"), "utf8").includes('Quickshell.execDetached(["busctl", "--user", "call", "org.kde.keyboard"'))
            missing.push("shell/InputSources.qml missing detached setLayout switch");
        if (!readFileSync(join(ROOT, "shell/Brightness.qml"), "utf8").includes("/^[A-Za-z0-9_]+$/"))
            missing.push("shell/Brightness.qml missing D-Bus display name regex guard");
        if (!readFileSync(join(ROOT, "shell/Appearance.qml"), "utf8").includes("Object.prototype.hasOwnProperty.call(accents, Settings.accent)"))
            missing.push("shell/Appearance.qml missing proto-safe accentHex");
        if (!readFileSync(join(ROOT, "shell/EmojiPicker.qml"), "utf8").includes("const lookup = Object.create(null);"))
            missing.push("shell/EmojiPicker.qml missing null-proto lookup map");

        // R2464: StatusPopover, Dock, Installer, BackgroundSounds
        const spQml = readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8");
        if (!spQml.includes("safeOut(screens[0]?.name) && safeOut(screens[1]?.name)") && !spQml.includes("if (screens.length > 1 && screens[0]?.name && screens[1]?.name)"))
            missing.push("shell/StatusPopover.qml missing screen name guard for kscreen-doctor");
        if (!readFileSync(join(ROOT, "shell/Dock.qml"), "utf8").includes('["mkdir", "-p", "--", dock.trashDir]'))
            missing.push("shell/Dock.qml missing mkdir -- guard");
        const instQml = readFileSync(join(ROOT, "shell/Installer.qml"), "utf8");
        if (!instQml.includes("!/[\\r\\n\\0]/.test(password.text)") || !instQml.includes('.replace(/^-+/, "")'))
            missing.push("shell/Installer.qml missing newline injection guard or RFC 1123 hostname sanitize");
        if (!readFileSync(join(ROOT, "shell/BackgroundSounds.qml"), "utf8").includes("Number.isFinite(Settings.bgSoundVolume)"))
            missing.push("shell/BackgroundSounds.qml missing finite volume guard");

        // R2465–R2466: Popups, Authorization, ForceQuit, MenuBar, KeyLayer, Hud, shell.qml, Welcome
        if (!readFileSync(join(ROOT, "shell/Popups.qml"), "utf8").includes("function defaultScreen(screen)"))
            missing.push("shell/Popups.qml missing defaultScreen guard");
        if (!readFileSync(join(ROOT, "shell/Authorization.qml"), "utf8").includes("if (!targetScreen)"))
            missing.push("shell/Authorization.qml missing empty-screen guard");
        if (!readFileSync(join(ROOT, "shell/ForceQuit.qml"), "utf8").includes("function resolveLiveRow(app)"))
            missing.push("shell/ForceQuit.qml missing live row re-resolution");
        if (!readFileSync(join(ROOT, "shell/KeyLayer.qml"), "utf8").includes("property var named: Object.create(null)"))
            missing.push("shell/KeyLayer.qml missing null-proto named map");
        if (!readFileSync(join(ROOT, "shell/shell.qml"), "utf8").includes("function primaryScreen()"))
            missing.push("shell/shell.qml missing IPC primaryScreen() guard");

        // R2467–R2469: SavePanel, MJS parsers (html, docx, reminders, ical, nc_photos)
        if (!readFileSync(join(ROOT, "kit/SavePanel.qml"), "utf8").includes('input.text.replace(/\\0/g, "")'))
            missing.push("kit/SavePanel.qml missing NUL strip in fileName()");
        if (!readFileSync(join(ROOT, "textedit/qml/html.mjs"), "utf8").includes("Object.prototype.hasOwnProperty.call(namedColors, v)"))
            missing.push("textedit/qml/html.mjs missing proto-safe namedColors lookup");
        if (!readFileSync(join(ROOT, "textedit/qml/docx.mjs"), "utf8").includes("if (number > 39999)"))
            missing.push("textedit/qml/docx.mjs missing roman numeral cap");
        if (!readFileSync(join(ROOT, "reminders/qml/reminders.mjs"), "utf8").includes("while (!wanted.includes(weekdayOf(next)) && guard++ < 8)"))
            missing.push("reminders/qml/reminders.mjs missing bounded weekday loop");
        if (!readFileSync(join(ROOT, "kit/ical.mjs"), "utf8").includes("if (open.length >= 64)"))
            missing.push("kit/ical.mjs missing BEGIN nesting depth cap");

        expect(missing).toEqual([]);
    });

    test("74. R2471–R2479 zero deprecated QGuiApplication::paletteChanged repo-wide, zero-warning C++ & MJS/Tools/Site/Canvas/Theme hardening stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide invariant: ZERO deprecated QGuiApplication::paletteChanged across all 20 C++ source roots
        const cppRoots = [
            "kit", "settings/src", "files/src", "textedit/src", "preview-app/src", "notes/src",
            "calendar/src", "reminders/src", "photos/src", "calculator/src", "mail/src",
            "messages/src", "music/src", "activity-monitor/src", "disk-utility/src",
            "fontbook/src", "decoration", "glass", "style/src", "input",
        ];
        const walkCpp = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, ent.name);
                if (ent.isDirectory()) {
                    if (ent.name === "build" || ent.name === "out" || ent.name === ".git") continue;
                    walkCpp(full);
                } else if (/\.(cpp|cc|h|hpp)$/.test(ent.name)) {
                    const src = readFileSync(full, "utf8");
                    if (src.includes("QGuiApplication::paletteChanged"))
                        missing.push(`${relative(ROOT, full)} uses deprecated QGuiApplication::paletteChanged`);
                }
            }
        };
        for (const r of cppRoots) walkCpp(join(ROOT, r));

        // R2471: XML, ODT, Search, FontBook, Activity Monitor MJS maps & depth bounds
        const xmlMjs = readFileSync(join(ROOT, "textedit/qml/xml.mjs"), "utf8");
        if (!xmlMjs.includes("if (!closed && open.length < 256)") || !xmlMjs.includes("const renamed = Object.create(null);"))
            missing.push("textedit/qml/xml.mjs missing 256 nesting cap or null-proto attrs");
        if (!readFileSync(join(ROOT, "textedit/qml/odt.mjs"), "utf8").includes("out.length < 1000"))
            missing.push("textedit/qml/odt.mjs missing 1000-column cap");
        if (!readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8").includes("const kv = Object.create(null);"))
            missing.push("shell/search_convert.mjs missing null-proto kv map");
        if (!readFileSync(join(ROOT, "fontbook/qml/fontbook.mjs"), "utf8").includes("const buckets = Object.create(null);"))
            missing.push("fontbook/qml/fontbook.mjs missing null-proto findDuplicates buckets");
        if (!readFileSync(join(ROOT, "activity-monitor/qml/monitor.mjs"), "utf8").includes("if (depth > 128) return;"))
            missing.push("activity-monitor/qml/monitor.mjs missing 128 depth cap");

        // R2472–R2473: Zero-warning C++ across Activity Monitor, kitWatchPalette & searchbench
        const samplerCpp = readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8");
        if (!samplerCpp.includes("char path[320];") || !samplerCpp.includes("char gpath[320];") || !samplerCpp.includes("char ppath[320];"))
            missing.push("activity-monitor/src/sampler.cpp missing 320B snprintf buffers");
        if (!readFileSync(join(ROOT, "kit/highlight.h"), "utf8").includes("inline void kitWatchPalette("))
            missing.push("kit/highlight.h missing kitWatchPalette");
        if (!readFileSync(join(ROOT, "files/src/searchbench.cpp"), "utf8").includes("if (file.open(QIODevice::WriteOnly))"))
            missing.push("files/src/searchbench.cpp missing checked QFile::open");

        // R2474–R2476: Tools shell scripts & Review Site hardening
        if (!readFileSync(join(ROOT, "tools/vm-try.sh"), "utf8").includes("set -euo pipefail"))
            missing.push("tools/vm-try.sh missing pipefail");
        if (!readFileSync(join(ROOT, "tools/build-iso.sh"), "utf8").includes("repo_esc="))
            missing.push("tools/build-iso.sh missing sed escaping");
        if (!readFileSync(join(ROOT, "tools/qmlshot/shots.sh"), "utf8").includes("*__pycache__"))
            missing.push("tools/qmlshot/shots.sh missing __pycache__ skip");
        const siteMain = readFileSync(join(ROOT, "site/main.ts"), "utf8");
        if (!siteMain.includes("CSS.escape(item.id)") || !siteMain.includes("document.getElementById("))
            missing.push("site/main.ts missing CSS.escape or safe getElementById hash jump");

        // R2477–R2479: StyledText sanitization, Canvas/Scrubber bounds, Theme accentNames allowlist & Photos EditPanel FKA
        const ncCard = readFileSync(join(ROOT, "shell/NotificationCard.qml"), "utf8");
        if (!ncCard.includes("function sanitizeBody(raw)") || !ncCard.includes("card.sanitizeBody(card.body)"))
            missing.push("shell/NotificationCard.qml missing StyledText sanitizeBody");
        if (!readFileSync(join(ROOT, "fontbook/qml/InfoPane.qml"), "utf8").includes("esc(modelData.text)"))
            missing.push("fontbook/qml/InfoPane.qml missing StyledText escaping");
        if (!readFileSync(join(ROOT, "music/qml/PlayerBar.qml"), "utf8").includes("Math.max(1, width)"))
            missing.push("music/qml/PlayerBar.qml missing scrubber width guard");
        if (!readFileSync(join(ROOT, "preview-app/qml/AdjustColorCard.qml"), "utf8").includes("if (!ctx || width <= 0 || height <= 0) return;"))
            missing.push("preview-app/qml/AdjustColorCard.qml missing canvas zero-size guard");
        if (!readFileSync(join(ROOT, "shell/Dock.qml"), "utf8").includes("if (!ctx || w <= 0 || h <= 0) return;"))
            missing.push("shell/Dock.qml missing liveGraphCanvas zero-size guard");
        if (!readFileSync(join(ROOT, "tools/gen/targets/qml.ts"), "utf8").includes("readonly property var accentNames:"))
            missing.push("tools/gen/targets/qml.ts missing accentNames allowlist");
        if (!readFileSync(join(ROOT, "photos/qml/EditPanel.qml"), "utf8").includes("Accessible.role: Accessible.Slider"))
            missing.push("photos/qml/EditPanel.qml missing SliderRow FKA/Accessible semantics");

        expect(missing).toEqual([]);
    });

    test("75. R2481–R2489 bounded QML XMLHttpRequest repo-wide, KWin/Input/Glass/Style/Calendar/Mail/MJS/Kit hardening stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide invariant: EVERY QML XMLHttpRequest must enforce a responseText size cap (<< 20)
        const qmlRoots = [
            "shell", "kit", "session", "packaging",
            "files/qml", "settings/qml", "notes/qml", "calendar/qml", "reminders/qml",
            "photos/qml", "preview-app/qml", "textedit/qml", "calculator/qml",
            "mail/qml", "messages/qml", "music/qml", "activity-monitor/qml",
            "disk-utility/qml", "fontbook/qml",
        ];
        for (const r of qmlRoots) {
            const dir = join(ROOT, r);
            if (!existsSync(dir)) continue;
            for (const file of collectQml(dir)) {
                const src = readFileSync(file, "utf8");
                if (src.includes("new XMLHttpRequest(") && !src.includes("<< 20"))
                    missing.push(`${relative(ROOT, file)} has XMLHttpRequest without MiB response size cap`);
            }
        }

        // R2481–R2483: Session/SDDM/LockScreen, WindowSwitcher, MissionScreen & KWin scripts/effects
        if (!readFileSync(join(ROOT, "session/ambrosia"), "utf8").includes("set -eu"))
            missing.push("session/ambrosia missing set -eu");
        if (!readFileSync(join(ROOT, "packaging/sddm-theme/Main.qml"), "utf8").includes('.split("/").map(encodeURIComponent).join("/")'))
            missing.push("packaging/sddm-theme/Main.qml missing percent-encoded file:// icon path");
        if (!readFileSync(join(ROOT, "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/WindowSwitcher.qml"), "utf8").includes('.replace(/\\.desktop$/, "")'))
            missing.push("WindowSwitcher.qml missing .desktop strip in appName()");
        if (!readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/MissionScreen.qml"), "utf8").includes("if (window && !window.deleted)"))
            missing.push("MissionScreen.qml missing deleted-window guard in pick()");
        if (!readFileSync(join(ROOT, "session/kwin-effects/ambrosia_windows/contents/code/main.js"), "utf8").includes("if (!front || front.deleted)"))
            missing.push("ambrosia_windows/main.js missing front.deleted guard");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_tiles/contents/code/main.js"), "utf8").includes("if (!Number.isFinite(x) || !Number.isFinite(y)"))
            missing.push("ambrosia_tiles/main.js missing finite placeRect guard");

        // R2484–R2485: Wayland input, GlassEffect, GlassPane, Decoration, QStyle 64-bit overflow & preview.js
        if (!readFileSync(join(ROOT, "input/src/main.c"), "utf8").includes("if (context && context != c)"))
            missing.push("input/src/main.c missing zombie-proxy null/duplicate guard");
        if (!readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8").includes("if (scaledBackgroundRect.isEmpty())"))
            missing.push("glass/effect/glass.cpp missing scaledBackgroundRect empty guard");
        if (!readFileSync(join(ROOT, "style/src/style.cpp"), "utf8").includes("while (span / step > 200)"))
            missing.push("style/src/style.cpp missing 64-bit bounded slider tick step");
        if (!readFileSync(join(ROOT, "preview/preview.js"), "utf8").includes("if (e.metaKey || e.ctrlKey || e.altKey) return;"))
            missing.push("preview/preview.js missing modifier guard on hotkeys");

        // R2486–R2489: Calendar XHR allowlist/abort, Mail hex validation, Shell/App .mjs & Kit Alerts/Prefs FKA
        const subSheet = readFileSync(join(ROOT, "calendar/qml/SubscribeSheet.qml"), "utf8");
        if (!subSheet.includes("function abortPending()") || !subSheet.includes("function encodeBasicAuth("))
            missing.push("calendar/qml/SubscribeSheet.qml missing abortPending or UTF-8 encodeBasicAuth");
        if (!readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8").includes("!/^https?:\\/\\/[^\\s]+$/i.test(url)"))
            missing.push("calendar/qml/CalendarWindow.qml missing http/https allowlist on refreshSubscriptions");
        if (!readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8").includes("/^#(?:[0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/"))
            missing.push("mail/qml/MailWindow.qml missing strict hex quoteColorHex validation");
        if (!readFileSync(join(ROOT, "shell/desktop_stacks.mjs"), "utf8").includes("Object.prototype.hasOwnProperty.call(TAG_COLORS, key)"))
            missing.push("shell/desktop_stacks.mjs missing proto-safe TAG_COLORS lookup");
        if (!readFileSync(join(ROOT, "notes/qml/notes.mjs"), "utf8").includes("/[\\x00-\\x1f\\x7f]/"))
            missing.push("notes/qml/notes.mjs missing control-char rejection in isSafeExternalUrl");
        if (!readFileSync(join(ROOT, "disk-utility/qml/disks.mjs"), "utf8").includes("Number.MAX_SAFE_INTEGER"))
            missing.push("disk-utility/qml/disks.mjs missing MAX_SAFE_INTEGER size guard");
        if (!readFileSync(join(ROOT, "kit/AlertWindow.qml"), "utf8").includes("encodeURIComponent(alert.icon)"))
            missing.push("kit/AlertWindow.qml missing sanitized icon URL");
        if (!readFileSync(join(ROOT, "kit/PreferencesWindow.qml"), "utf8").includes("Keys.onRightPressed: prefs.stepTab(1)"))
            missing.push("kit/PreferencesWindow.qml missing tab strip FKA arrow navigation");

        expect(missing).toEqual([]);
    });

    test("76. R2491–R2499 zero unsafe C calls & zero unbounded C++ .readAll() repo-wide, Kit/Gen/iCloud/Installer/Settings hardening stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide C/C++ invariants across all 20 live source roots
        const cppRoots = [
            "kit", "style", "decoration", "glass", "input",
            "files/src", "settings/src", "notes/src", "calendar/src", "reminders/src",
            "photos/src", "preview-app/src", "textedit/src", "calculator/src",
            "mail/src", "messages/src", "music/src", "activity-monitor/src",
            "disk-utility/src", "fontbook/src",
        ];
        const unsafeC = /(?<![.\w>:])(?:strcpy|strcat|sprintf|gets|popen)\s*\(|(?<![.\w>:])(?:std::)?system\s*\(\s*[^)]/;
        const unboundedReadAll = /\.readAll\s*\(/;
        const walkCpp = (dir: string): string[] => {
            const out: string[] = [];
            for (const entry of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, entry.name);
                if (entry.isDirectory()) out.push(...walkCpp(full));
                else if (/\.(?:cpp|h|c)$/.test(entry.name)) out.push(full);
            }
            return out;
        };
        for (const r of cppRoots) {
            const dir = join(ROOT, r);
            if (!existsSync(dir)) continue;
            for (const file of walkCpp(dir)) {
                const lines = readFileSync(file, "utf8").split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const code = lines[i]!.split("//")[0]!;
                    if (unsafeC.test(code))
                        missing.push(`${relative(ROOT, file)}:${i + 1} has unsafe C call`);
                    if (unboundedReadAll.test(code))
                        missing.push(`${relative(ROOT, file)}:${i + 1} has unbounded .readAll()`);
                }
            }
        }

        // R2491–R2493: Kit typing/wallpaper/saving/printing hardening
        if (!readFileSync(join(ROOT, "kit/typing.h"), "utf8").includes("to += now.size() - was.size();"))
            missing.push("kit/typing.h missing applySubstitutions selection length delta");
        if (!readFileSync(join(ROOT, "kit/wallpaper.h"), "utf8").includes("in.read(8 << 20)"))
            missing.push("kit/wallpaper.h missing 8 MiB settings.json read cap");
        const savingAndMeta = readFileSync(join(ROOT, "kit/saving.cpp"), "utf8") + "\n" + readFileSync(join(ROOT, "kit/docmeta.h"), "utf8");
        if (!savingAndMeta.includes("lremovexattr(encoded.constData(), \"user.xdg.tags\")"))
            missing.push("kit/saving.cpp + kit/docmeta.h missing lremovexattr on empty tags clear");
        if (!readFileSync(join(ROOT, "kit/printing.cpp"), "utf8").includes("m_folder->isValid()"))
            missing.push("kit/printing.cpp missing QTemporaryDir::isValid() guard");

        // R2494–R2496: Plymouth/Xcursor/iCloud/Installer/gtk-appearance hardening
        if (!readFileSync(join(ROOT, "tools/gen/targets/plymouth.ts"), "utf8").includes("bar.body_sprite.SetOpacity(0);"))
            missing.push("tools/gen/targets/plymouth.ts missing progress bar opacity reset");
        if (!readFileSync(join(ROOT, "tools/gen/xcursor.ts"), "utf8").includes("truncated Xcursor TOC"))
            missing.push("tools/gen/xcursor.ts missing TOC bounds validation");
        const icloud = readFileSync(join(ROOT, "icloud/ambrosia-icloud"), "utf8");
        if (!icloud.includes("isinstance(payload, (dict, list))") || !icloud.includes("alarm_depth == 0"))
            missing.push("icloud/ambrosia-icloud missing list JSON payload or VALARM UID isolation");
        const installSys = readFileSync(join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install-system"), "utf8");
        if (!installSys.includes("gpgconf --homedir /mnt/etc/pacman.d/gnupg --kill all") || !installSys.includes("trap cleanup EXIT"))
            missing.push("ambrosia-install-system missing EXIT trap gpg-agent cleanup");

        // R2497–R2499: Settings NightShift/Keyboard/Access, Kit alert/screencolor/resume & boot-picture
        if (!readFileSync(join(ROOT, "settings/src/nightshift.cpp"), "utf8").includes('m_schedule == QLatin1String("custom") ? QStringLiteral("Times")'))
            missing.push("settings/src/nightshift.cpp missing custom Times schedule preservation");
        if (!readFileSync(join(ROOT, "settings/src/keyboard.cpp"), "utf8").includes("static const QStringList lines = []"))
            missing.push("settings/src/keyboard.cpp missing cached evdev.lst lookup");
        if (!readFileSync(join(ROOT, "kit/alert.h"), "utf8").includes("std::exchange(m_then, {})"))
            missing.push("kit/alert.h missing once-only AlertAnswer::take guard");
        if (!readFileSync(join(ROOT, "kit/screencolor.h"), "utf8").includes("first.canConvert<QDBusArgument>()"))
            missing.push("kit/screencolor.h missing QDBusArgument type guard");
        if (!readFileSync(join(ROOT, "kit/resume.h"), "utf8").includes("windows.size() >= 64"))
            missing.push("kit/resume.h missing 64-window cap");

        expect(missing).toEqual([]);
    });

    test("77. R2501–R2509 monochrome -symbolic icons, Menu Up-arrow/wrap, StatusIcon/ColorPanel Canvas, DropArea & ColorPicker/OCR hardening stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide invariant: every Qt.openUrlExternally() call is either hardcoded https:// or guarded
        const qmlRoots = [
            "shell", "kit", "session", "packaging",
            "files/qml", "settings/qml", "notes/qml", "calendar/qml", "reminders/qml",
            "photos/qml", "preview-app/qml", "textedit/qml", "calculator/qml",
            "mail/qml", "messages/qml", "music/qml", "activity-monitor/qml",
            "disk-utility/qml", "fontbook/qml",
        ];
        for (const r of qmlRoots) {
            const dir = join(ROOT, r);
            if (!existsSync(dir)) continue;
            for (const file of collectQml(dir)) {
                const lines = readFileSync(file, "utf8").split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i]!;
                    if (!line.includes("Qt.openUrlExternally(")) continue;
                    if (line.includes('Qt.openUrlExternally("https://')) continue;
                    const ctx = lines.slice(Math.max(0, i - 6), i + 1).join("\n");
                    if (!ctx.includes("isSafeExternalUrl") && !ctx.includes("/^https?:/") && !ctx.includes("https?:"))
                        missing.push(`${relative(ROOT, file)}:${i + 1} has unguarded dynamic Qt.openUrlExternally()`);
                }
            }
        }

        // R2501–R2503: Complete monochrome -symbolic icon theme (apps/symbolic, devices/symbolic, places/symbolic)
        const iconsTs = readFileSync(join(ROOT, "design/icons.ts"), "utf8");
        if (!iconsTs.includes("export const symbolicApps") || !iconsTs.includes("export const symbolicDevices"))
            missing.push("design/icons.ts missing symbolicApps or symbolicDevices");
        const iconsTarget = readFileSync(join(ROOT, "tools/gen/targets/icons.ts"), "utf8");
        if (!iconsTarget.includes('"apps/symbolic"') || !iconsTarget.includes('"devices/symbolic"'))
            missing.push("tools/gen/targets/icons.ts missing apps/symbolic or devices/symbolic");

        // R2504–R2505: Menu Up-arrow & negative/empty modulo wrap fixes
        const menuView = readFileSync(join(ROOT, "shell/MenuView.qml"), "utf8");
        if (!menuView.includes("const base = current < 0 ? (step > 0 ? -1 : count) : current;") || !menuView.includes("Object.prototype.hasOwnProperty.call(keyGlyphs, key)"))
            missing.push("shell/MenuView.qml missing Up-arrow base fix or proto-safe keyGlyphs");
        for (const pm of [
            "activity-monitor/qml/PopupMenu.qml", "files/qml/PopupMenu.qml", "fontbook/qml/PopupMenu.qml",
            "preview-app/qml/PopupMenu.qml", "settings/qml/PopupMenu.qml", "textedit/qml/PopupMenu.qml",
            "files/qml/ContextMenu.qml",
        ]) {
            if (!readFileSync(join(ROOT, pm), "utf8").includes("let i = lit < 0 ? (by > 0 ? -1 : items.length) : lit;"))
                missing.push(`${pm} missing lit < 0 Up-arrow fix`);
        }

        // R2506–R2509: StatusIcon/ColorPanel/FontPanel Canvas, Dock/Desktop/Files/Apps DropArea & ColorPicker/OCR
        if (!readFileSync(join(ROOT, "shell/StatusIcon.qml"), "utf8").includes("canvas.unloadImage(loadedSource)"))
            missing.push("shell/StatusIcon.qml missing unloadImage cleanup");
        const colorPanel = readFileSync(join(ROOT, "kit/ColorPanel.qml"), "utf8");
        if (!colorPanel.includes("/^file:\\/\\//i.test(savedPalette)") || !colorPanel.includes("Math.floor(px * dpr)"))
            missing.push("kit/ColorPanel.qml missing file:// paletteImage allowlist or HiDPI getImageData");
        if (!readFileSync(join(ROOT, "shell/Dock.qml"), "utf8").includes("id: dlDrop\n                    anchors.fill: parent\n                    onContainsDragChanged: dock.activeDrops"))
            missing.push("shell/Dock.qml missing activeDrops on Downloads DropArea");
        if (!readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8").includes("function dropOn(urls, dir, offered) {\n        Qt.callLater(springEnd);"))
            missing.push("files/qml/FinderWindow.qml missing early springEnd in dropOn");
        const sessionQml = readFileSync(join(ROOT, "shell/Session.qml"), "utf8");
        if (!sessionQml.includes('dir="${XDG_RUNTIME_DIR:-/tmp}"; img=$(mktemp "$dir/ambrosia-ocr-XXXXXX.png")') || !sessionQml.includes("cut -c1-120") || !sessionQml.includes("re.search("))
            missing.push("shell/Session.qml missing XDG_RUNTIME_DIR OCR temp, UTF-8 cut, or regex ColorPicker parser");
        if (!readFileSync(join(ROOT, "shell/Search.qml"), "utf8").includes("Session.extractTextFromScreen()"))
            missing.push("shell/Search.qml missing Session.extractTextFromScreen() wiring");
        if (!readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8").includes("Session.pickScreenColor()") || !readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8").includes("Session.extractTextFromScreen()"))
            missing.push("shell/MenuBar.qml missing Session.pickScreenColor() or Session.extractTextFromScreen()");

        expect(missing).toEqual([]);
    });

    test("78. R2511–R2519 desktop %U/StartupWMClass invariant, fuzz/DoS clamps, URL schemes, Mail MIME/Bcc, Messages & Music/Notes hardening stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide invariant: every GUI app desktop entry declares StartupWMClass,
        // and any desktop entry claiming an x-scheme-handler/* MIME type uses %U in Exec=.
        const appDesktops = [
            "activity-monitor/org.ambrosia.activitymonitor.desktop",
            "calculator/org.ambrosia.calculator.desktop",
            "calendar/org.ambrosia.calendar.desktop",
            "disk-utility/org.ambrosia.diskutility.desktop",
            "files/org.ambrosia.files.desktop",
            "fontbook/org.ambrosia.fontbook.desktop",
            "mail/org.ambrosia.mail.desktop",
            "messages/org.ambrosia.messages.desktop",
            "music/org.ambrosia.music.desktop",
            "notes/org.ambrosia.notes.desktop",
            "photos/org.ambrosia.photos.desktop",
            "preview-app/org.ambrosia.preview.desktop",
            "reminders/org.ambrosia.reminders.desktop",
            "settings/org.ambrosia.settings.desktop",
            "textedit/org.ambrosia.textedit.desktop",
        ];
        for (const rel of appDesktops) {
            const text = readFileSync(join(ROOT, rel), "utf8");
            if (!/^StartupWMClass=org\.ambrosia\./m.test(text))
                missing.push(`${rel} missing StartupWMClass=org.ambrosia.*`);
            if (text.includes("x-scheme-handler/") && !/^Exec=.*%U\b/m.test(text))
                missing.push(`${rel} declares x-scheme-handler/* without %U in Exec=`);
        }

        // R2511–R2513: Search overflow/date fuzz fixes, TextEdit table-span & font-size DoS clamps, Disks sizeText finiteness
        const searchMjs = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        if (!searchMjs.includes("Number.isFinite(total) && Number.isFinite(gain)") || !searchMjs.includes("Number.isFinite(target.getTime())"))
            missing.push("shell/search_convert.mjs missing compound/mortgage or date finiteness guard");
        if (!readFileSync(join(ROOT, "textedit/qml/docx.mjs"), "utf8").includes("Math.min(64"))
            missing.push("textedit/qml/docx.mjs missing w:gridSpan/w:gridBefore clamp");
        if (!readFileSync(join(ROOT, "textedit/qml/odt.mjs"), "utf8").includes("Math.min(256"))
            missing.push("textedit/qml/odt.mjs missing number-columns-repeated clamp");
        if (!readFileSync(join(ROOT, "textedit/src/editor.cpp"), "utf8").includes("qBound(1.0, size, 2000.0)"))
            missing.push("textedit/src/editor.cpp missing font-size clamp");
        if (!readFileSync(join(ROOT, "disk-utility/qml/disks.mjs"), "utf8").includes("!Number.isFinite(bytes)"))
            missing.push("disk-utility/qml/disks.mjs missing non-finite sizeText guard");

        // R2514–R2517: sms:/imessage:/webcal:/mailto: RFC 6068 parsers, %U file:// decoding, Mail Bcc & Share sms: prefill
        if (!readFileSync(join(ROOT, "messages/src/app.cpp"), "utf8").includes("App::parseMessageUrl"))
            missing.push("messages/src/app.cpp missing parseMessageUrl");
        if (!readFileSync(join(ROOT, "calendar/src/main.cpp"), "utf8").includes("webcals://"))
            missing.push("calendar/src/main.cpp missing webcal/webcals URL handling");
        if (!readFileSync(join(ROOT, "mail/src/app.cpp"), "utf8").includes("App::parseMailto"))
            missing.push("mail/src/app.cpp missing RFC 6068 parseMailto");
        if (!readFileSync(join(ROOT, "kit/share.h"), "utf8").includes('QUrl sms(QStringLiteral("sms:"));'))
            missing.push("kit/share.h missing sms:?body= prefill for Messages sharing");

        // R2518–R2519: Mail RFC 2046 multipart MIME & Bcc, Messages connect/startNewChat, Music PLS/folder/art & Notes .deleted guard
        const mailStore = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        if (!mailStore.includes("undisclosed-recipients:;") || !mailStore.includes("extractMimeBody"))
            missing.push("mail/src/store.cpp missing Bcc undisclosed-recipients or extractMimeBody");
        const msgClient = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        if (!msgClient.includes("bool activeExists = false;") || !msgClient.includes('root.value(QStringLiteral("data")).toObject().value(QStringLiteral("guid"))'))
            missing.push("messages/src/client.cpp missing activeExists connect fix or chat/new guid select");
        const musicLib = readFileSync(join(ROOT, "music/src/library.cpp"), "utf8");
        if (!musicLib.includes("plsFileRe") || !musicLib.includes("fi.isDir()"))
            missing.push("music/src/library.cpp missing PLS playlist or directory import");
        if (!readFileSync(join(ROOT, "notes/src/store.cpp"), "utf8").includes("name == home || name == deleted"))
            missing.push("notes/src/store.cpp missing .deleted removeFolder guard");

        expect(missing).toEqual([]);
    });

    test("79. R2521–R2529 zero bare dup(), 100% canConvert<QDBusArgument>(), 100% shell FileView printErrors:false & R2521–R2529 guards stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide C/C++ invariants across all 21 live roots:
        // (1) ZERO bare dup() calls (must use F_DUPFD_CLOEXEC),
        // (2) 100% type-checked canConvert<QDBusArgument>() before value<QDBusArgument>().
        const cppRoots = [
            "activity-monitor/src", "calculator/src", "calendar/src", "decoration/src",
            "disk-utility/src", "files/src", "files/tools", "fontbook/src", "glass",
            "input", "kit", "mail/src", "messages/src", "music/src", "notes/src",
            "photos/src", "preview-app/src", "reminders/src", "settings/src",
            "style/src", "textedit/src",
        ];
        const walkCpp = (dir: string, cb: (file: string, src: string) => void) => {
            if (!existsSync(dir)) return;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, ent.name);
                if (ent.isDirectory()) walkCpp(full, cb);
                else if (/\.(c|cc|cpp|h|hpp)$/.test(ent.name)) cb(full, readFileSync(full, "utf8"));
            }
        };
        for (const r of cppRoots) {
            walkCpp(join(ROOT, r), (file, src) => {
                const lines = src.split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i]!;
                    if (/\bdup\s*\(/.test(line))
                        missing.push(`${relative(ROOT, file)}:${i + 1} uses bare dup() instead of F_DUPFD_CLOEXEC`);
                    if (line.includes("value<QDBusArgument>()")) {
                        const ctx = lines.slice(Math.max(0, i - 4), i + 1).join("\n");
                        if (!ctx.includes("canConvert<QDBusArgument>()"))
                            missing.push(`${relative(ROOT, file)}:${i + 1} missing canConvert<QDBusArgument>() before value<QDBusArgument>()`);
                    }
                }
            });
        }

        // Permanent shell invariant: every FileView in shell/*.qml sets printErrors: false
        for (const file of collectQml(join(ROOT, "shell"))) {
            const lines = readFileSync(file, "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                if (!lines[i]!.includes("FileView {")) continue;
                const block = lines.slice(i, Math.min(lines.length, i + 12)).join("\n");
                if (!block.includes("printErrors: false"))
                    missing.push(`${relative(ROOT, file)}:${i + 1} FileView missing printErrors: false`);
            }
        }

        // R2521–R2523: Preview PDFium QRecursiveMutex & S_ISREG EXIF, Portal cleanBasename/activate, Places icloud watch, DiskUtility/FontBook
        if (!readFileSync(join(ROOT, "preview-app/src/pages.h"), "utf8").includes("std::shared_ptr<QRecursiveMutex>"))
            missing.push("preview-app/src/pages.h missing QRecursiveMutex PDFium synchronization");
        if (!readFileSync(join(ROOT, "preview-app/src/document.cpp"), "utf8").includes("m_document->setPassword(QString());"))
            missing.push("preview-app/src/document.cpp missing password reset on setSource");
        if (!readFileSync(join(ROOT, "preview-app/src/info.cpp"), "utf8").includes("S_ISREG(st.st_mode)"))
            missing.push("preview-app/src/info.cpp missing S_ISREG EXIF guard");
        if (!readFileSync(join(ROOT, "textedit/src/docx.cpp"), "utf8").includes("symLinkTarget().isEmpty()"))
            missing.push("textedit/src/docx.cpp missing symlink skip");
        if (!readFileSync(join(ROOT, "files/src/portal.cpp"), "utf8").includes("KWindowSystem::activateWindow(window);"))
            missing.push("files/src/portal.cpp missing Wayland activateWindow");
        if (!readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8").includes("Disk image size must be between 1 MB and 1 PB."))
            missing.push("disk-utility/src/disks.cpp missing finite newImage size bounds");
        if (!readFileSync(join(ROOT, "fontbook/src/library.cpp"), "utf8").includes("isRegularPath("))
            missing.push("fontbook/src/library.cpp missing S_ISREG isRegularPath guard");

        // R2524–R2529: MJS fuzz wave 1+2, Activity Monitor NaN-safe sort, Files Previews Flow bounds, Search JWT/cache & PKGBUILD __pycache__
        if (!readFileSync(join(ROOT, "kit/days.mjs"), "utf8").includes("Math.abs(by) > 3650000"))
            missing.push("kit/days.mjs missing addDays overflow guard");
        if (!readFileSync(join(ROOT, "photos/qml/photos.mjs"), "utf8").includes("Number.isFinite(millions)"))
            missing.push("photos/qml/photos.mjs missing megapixels finiteness guard");
        if (!readFileSync(join(ROOT, "calendar/qml/calendar.mjs"), "utf8").includes("delta <= 36500"))
            missing.push("calendar/qml/calendar.mjs missing parseQuickEvent delta bound");
        if (!readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8").includes("if (!std::isfinite(ca)) ca = -1.0;"))
            missing.push("activity-monitor/src/sampler.cpp missing NaN-safe sort comparator");
        if (!readFileSync(join(ROOT, "files/src/previews.cpp"), "utf8").includes("kMaxPlainChars"))
            missing.push("files/src/previews.cpp missing Flow plainText char cap");
        if (!readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8").includes("Number.isFinite(expDate.getTime())"))
            missing.push("shell/search_convert.mjs missing JWT huge-exp guard");
        if (!readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8").includes("shell/__pycache__"))
            missing.push("packaging/PKGBUILD missing shell/__pycache__ strip");

        expect(missing).toEqual([]);
    });

    test("80. R2531–R2539 100% makeShadow radius/dpr/null guards, 100% clamped icon providers, Glass/Style/Input/Files/TextEdit/Kit/Settings hardening stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide invariant (1): ALL 15 native apps clamp radius/dpr and guard null shadow images in makeShadow()
        const standardShadows = [
            "files/src/app.cpp", "settings/src/app.cpp", "textedit/src/shadow.cpp",
            "calculator/src/shadow.cpp", "notes/src/shadow.cpp", "preview-app/src/shadow.cpp",
            "calendar/src/shadow.cpp", "reminders/src/shadow.cpp", "photos/src/shadow.cpp",
            "mail/src/shadow.cpp", "music/src/shadow.cpp", "activity-monitor/src/shadow.cpp",
            "disk-utility/src/shadow.cpp", "fontbook/src/shadow.cpp",
        ];
        for (const rel of standardShadows) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("radius = std::clamp(radius, 0, 128);") || !src.includes("if (image.isNull() || image.width() <= 0 || image.height() <= 0)"))
                missing.push(`${rel} missing clamped makeShadow radius/dpr or null-image guard`);
        }
        const msgShadow = readFileSync(join(ROOT, "messages/src/shadow.cpp"), "utf8");
        if (!msgShadow.includes("radius = std::clamp(radius, 0, 23);") || !msgShadow.includes("if (sheet.isNull()) return shadow;"))
            missing.push("messages/src/shadow.cpp missing clamped radius or null-sheet guard");

        // Permanent repo-wide invariant (2): ALL QQuickImageProvider::requestPixmap implementations clamp requested size to <=1024
        for (const rel of ["files/src/main.cpp", "settings/src/main.cpp", "activity-monitor/src/main.cpp", "textedit/src/app.cpp"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("1024)"))
                missing.push(`${rel} missing <=1024 requestPixmap clamp`);
        }

        // R2531–R2533: Glass, Decoration, Input Method, QStyle, Kit Scrolling
        const glassCpp = readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8");
        if (!glassCpp.includes("m_lastSettingsMtime") || !glassCpp.includes("windowDecorationConnections") || !glassCpp.includes("if (iterationCount == 0)"))
            missing.push("glass/effect/glass.cpp missing stat-cached watcher, decoration dedup or zero-iteration FBO guard");
        if (!readFileSync(join(ROOT, "glass/qml/pane.cpp"), "utf8").includes("const auto finiteRect ="))
            missing.push("glass/qml/pane.cpp missing finite Wayland glass pane guard");
        if (!readFileSync(join(ROOT, "glass/effect/protocol.cpp"), "utf8").includes("if (!KWin::waylandServer() || !KWin::waylandServer()->display())"))
            missing.push("glass/effect/protocol.cpp missing waylandServer null guard");
        if (!readFileSync(join(ROOT, "decoration/src/button.cpp"), "utf8").includes("if (!deco || !deco->window())"))
            missing.push("decoration/src/button.cpp missing deco/window null guard");
        const inputC = readFileSync(join(ROOT, "input/src/main.c"), "utf8");
        if (!inputC.includes("SO_RCVTIMEO") || !inputC.includes("trim_utf8_tail"))
            missing.push("input/src/main.c missing socket timeout or UTF-8 truncation guard");
        const styleCpp = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        if (!styleCpp.includes("const qint64 offset = dial->upsideDown") || !styleCpp.includes("qMax<qreal>(0.0, thumb.width()"))
            missing.push("style/src/style.cpp missing 64-bit dialAngle fix or non-negative scrollbar clamp");
        if (!readFileSync(join(ROOT, "kit/scrolling.h"), "utf8").includes("std::clamp<double>(std::round(to)"))
            missing.push("kit/scrolling.h missing overflow-safe double-to-int scroll clamp");

        // R2534–R2536: Files & TextEdit hardening
        const idxCpp = readFileSync(join(ROOT, "files/src/index.cpp"), "utf8");
        if (!idxCpp.includes("t.name[i] < t.name[i - 1]") || !idxCpp.includes("!S_ISDIR(st.st_mode)"))
            missing.push("files/src/index.cpp missing snapshot monotonicity check or ENOSPC-safe check()");
        const opsCpp = readFileSync(join(ROOT, "files/src/fileops.cpp"), "utf8");
        if (!opsCpp.includes("qint64(w) * qint64(h) > 64LL * 1024 * 1024") || !opsCpp.includes("seconds > 365.0 * 86400.0"))
            missing.push("files/src/fileops.cpp missing bg-removal pixel overflow cap or finite ETA clamp");
        if (!readFileSync(join(ROOT, "files/src/metadata.cpp"), "utf8").includes("data[at + 1] != '<'"))
            missing.push("files/src/metadata.cpp missing PDF dict vs hex string guard");
        const expandCpp = readFileSync(join(ROOT, "files/src/expand.cpp"), "utf8");
        if (!expandCpp.includes("archive_entry_perm(entry) & 0777") || !expandCpp.includes("S_ISREG(st.st_mode)"))
            missing.push("files/src/expand.cpp missing suid/sgid strip or lstat mode dispatch");
        if (!readFileSync(join(ROOT, "files/src/app.cpp"), "utf8").includes("err.error != QJsonParseError::NoError || !doc.isObject()"))
            missing.push("files/src/app.cpp missing toggleDockFolder settings.json parse guard");
        if (!readFileSync(join(ROOT, "files/src/foldermodel.cpp"), "utf8").includes("const int start = (from >= 0 && from < n) ? from : 0;"))
            missing.push("files/src/foldermodel.cpp missing FolderModel::match negative-from guard");
        if (!readFileSync(join(ROOT, "textedit/src/app.cpp"), "utf8").includes("if (!sourceInfo.isFile())"))
            missing.push("textedit/src/app.cpp missing FIFO/regular-file read guard");
        if (!readFileSync(join(ROOT, "textedit/src/editor.cpp"), "utf8").includes("m_pageHeight = std::isfinite(height)"))
            missing.push("textedit/src/editor.cpp missing finite setPaging guard");

        // R2538–R2539: Kit & Settings hardening
        const printCpp = readFileSync(join(ROOT, "kit/printing.cpp"), "utf8");
        if (!printCpp.includes("QMutexLocker docLock(entry.mutex.get());") || !printCpp.includes("QFileInfo(sendPath).isFile()"))
            missing.push("kit/printing.cpp missing per-document PDFium mutex or send() FIFO guard");
        if (!readFileSync(join(ROOT, "kit/highlight.h"), "utf8").includes("if (kdeBytes == *lastKdeBytes && ambBytes == *lastAmbBytes)"))
            missing.push("kit/highlight.h missing content-cached watcher guard");
        if (!readFileSync(join(ROOT, "kit/share.h"), "utf8").includes("QMimeDatabase::MatchExtension"))
            missing.push("kit/share.h missing non-blocking MatchExtension FIFO guard");
        if (!readFileSync(join(ROOT, "settings/src/displays.cpp"), "utf8").includes("if (!QFileInfo(profile).isFile())"))
            missing.push("settings/src/displays.cpp missing ICC profile regular-file guard");
        if (!readFileSync(join(ROOT, "settings/src/storage.cpp"), "utf8").includes("m_detailDu.read(8 << 20)"))
            missing.push("settings/src/storage.cpp missing bounded du stdout read");
        if (!readFileSync(join(ROOT, "settings/src/windowing.cpp"), "utf8").includes("if (!valid.contains(command))"))
            missing.push("settings/src/windowing.cpp missing TitlebarDoubleClickCommand allowlist");

        expect(missing).toEqual([]);
    });

    test("81. R2541–R2549 100% Settings backends, all native app C++ FIFO/bounds/secret guards, color/server & Shell Stage/Apps/Notification/Popup hardening stay wired", () => {
        const missing: string[] = [];

        // R2541–R2543: 100% Settings C++ backends
        if (!readFileSync(join(ROOT, "settings/src/printers.cpp"), "utf8").includes("bool validPaperKey("))
            missing.push("settings/src/printers.cpp missing validPaperKey lpoptions guard");
        if (!readFileSync(join(ROOT, "settings/src/sound.cpp"), "utf8").includes("std::isfinite(volume)"))
            missing.push("settings/src/sound.cpp missing setOutputVolume finiteness guard");
        if (!readFileSync(join(ROOT, "settings/src/wifi.cpp"), "utf8").includes('mode != QLatin1String("rotating")'))
            missing.push("settings/src/wifi.cpp missing privateAddress allowlist");
        const accCpp = readFileSync(join(ROOT, "settings/src/accounts.cpp"), "utf8");
        if (!accCpp.includes("errno == EINTR") || !accCpp.includes(".autologin.conf.$$.tmp"))
            missing.push("settings/src/accounts.cpp missing EINTR waitpid retry or atomic autologin write");
        if (!readFileSync(join(ROOT, "settings/src/connectiondetails.cpp"), "utf8").includes("mtu >= 68 && mtu <= 65535"))
            missing.push("settings/src/connectiondetails.cpp missing MTU bounds check");
        if (!readFileSync(join(ROOT, "settings/src/datetime.cpp"), "utf8").includes("std::numeric_limits<qint64>::max() / 1000"))
            missing.push("settings/src/datetime.cpp missing setTime overflow guard");
        if (!readFileSync(join(ROOT, "settings/src/network.cpp"), "utf8").includes("probe.kill();"))
            missing.push("settings/src/network.cpp missing readFirewall timeout reap");
        if (!readFileSync(join(ROOT, "settings/src/sharing.cpp"), "utf8").includes("p.read(256 * 1024)"))
            missing.push("settings/src/sharing.cpp missing bounded cupsctl read");
        if (!readFileSync(join(ROOT, "settings/src/access.cpp"), "utf8").includes("void Access::setDoubleClickSpeed(qreal value)\n{\n    if (!std::isfinite(value))"))
            missing.push("settings/src/access.cpp missing setDoubleClickSpeed finiteness guard");
        if (!readFileSync(join(ROOT, "settings/src/appleaccount.cpp"), "utf8").includes("bool isSafeServiceKey("))
            missing.push("settings/src/appleaccount.cpp missing isSafeServiceKey guard");
        if (!readFileSync(join(ROOT, "settings/src/keyboard.cpp"), "utf8").includes("m_maxBrightness <= 0 || !std::isfinite(value)"))
            missing.push("settings/src/keyboard.cpp missing setBrightness finiteness guard");
        if (!readFileSync(join(ROOT, "settings/src/nightshift.cpp"), "utf8").includes('Mode DarkLight --notify'))
            missing.push("settings/src/nightshift.cpp missing KWin DarkLight timer restore fix");
        if (!readFileSync(join(ROOT, "settings/src/preferences.cpp"), "utf8").includes("raw == m_lastBytes"))
            missing.push("settings/src/preferences.cpp missing byte-cached settings.json watcher");
        if (!readFileSync(join(ROOT, "settings/src/updates.cpp"), "utf8").includes("if (m_path.isEmpty())"))
            missing.push("settings/src/updates.cpp missing empty PackageKit transaction path guard");

        // R2544–R2546: Native app C++ backends (TextEdit, Notes, Calendar, Reminders, Calculator, Photos, Preview, Mail, Messages, Music, DiskUtility, ActivityMonitor)
        if (!readFileSync(join(ROOT, "textedit/src/tables.cpp"), "utf8").includes("if (m_readOnly || !std::isfinite(width))"))
            missing.push("textedit/src/tables.cpp missing finite border/column width guards");
        if (!readFileSync(join(ROOT, "notes/src/editor.cpp"), "utf8").includes("if (!std::isfinite(scale))"))
            missing.push("notes/src/editor.cpp missing finite setTextScale guard");
        if (!readFileSync(join(ROOT, "notes/src/store.cpp"), "utf8").includes("target.scheme().isEmpty() ? target.toString() : QString()"))
            missing.push("notes/src/store.cpp missing local-file URL guard in writeExternalFile");
        if (!readFileSync(join(ROOT, "calculator/src/app.cpp"), "utf8").includes("QFileInfo(path).isFile()"))
            missing.push("calculator/src/app.cpp missing regular-file FIFO guards");
        if (!readFileSync(join(ROOT, "photos/src/shot.cpp"), "utf8").includes("if (!QFileInfo(path).isFile())"))
            missing.push("photos/src/shot.cpp missing loadExif regular-file FIFO guard");
        if (!readFileSync(join(ROOT, "photos/src/thumbs.cpp"), "utf8").includes("std::min(std::max(m_asked.width(), m_asked.height()), 4096)"))
            missing.push("photos/src/thumbs.cpp missing thumbnail cell upper bound");
        if (!readFileSync(join(ROOT, "preview-app/src/edits.cpp"), "utf8").includes("if (!QFileInfo(path).isFile())"))
            missing.push("preview-app/src/edits.cpp missing regular-file FIFO guard");
        const prevDocSrc = readFileSync(join(ROOT, "preview-app/src/document.cpp"), "utf8");
        if (!prevDocSrc.includes("!QFileInfo(m_source.toLocalFile()).isFile()") && !prevDocSrc.includes("!fi.isFile() || fi.size() == 0 || fi.size() > kMaxPdfBytes"))
            missing.push("preview-app/src/document.cpp missing PDF regular-file FIFO guard");
        const mailStoreSrc = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        const mailImapSrc = readFileSync(join(ROOT, "mail/src/imap_client.cpp"), "utf8");
        if (!mailStoreSrc.includes("::explicit_bzero(authPayload.data()") || !mailImapSrc.includes("::explicit_bzero(m_passUtf8.data()"))
            missing.push("mail/src/{store,imap_client}.cpp missing credential explicit_bzero wipe");
        if (!readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8").includes("QFileInfo(m_cfgFile).isFile()"))
            missing.push("messages/src/client.cpp missing regular-file FIFO guard");
        if (!readFileSync(join(ROOT, "music/src/library.cpp"), "utf8").includes("if (!QFileInfo(filePath).isFile())"))
            missing.push("music/src/library.cpp missing regular-file FIFO guard");
        if (!readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8").includes("const bool safeDev ="))
            missing.push("disk-utility/src/disks.cpp missing sysfs device-name traversal guard");
        if (!readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8").includes("O_RDONLY | O_CLOEXEC | O_NONBLOCK"))
            missing.push("activity-monitor/src/sampler.cpp missing O_NONBLOCK slurp guard");

        // R2547–R2549: Generator color.ts, Review Server, Shell Session/Notifications/StageStrip/Apps/Screenshot/NotificationStore/Popups/Badges
        if (!readFileSync(join(ROOT, "tools/gen/color.ts"), "utf8").includes("(direction > 0 ? c.l < 1 : c.l > 0)"))
            missing.push("tools/gen/color.ts missing ensureContrast l=0/l=1 boundary fix");
        if (!readFileSync(join(ROOT, "site/server.ts"), "utf8").includes("const realPrefix = realpathSync(resolve(realRoot, prefix))"))
            missing.push("site/server.ts missing static-prefix symlink confinement");
        const sessionQml = readFileSync(join(ROOT, "shell/Session.qml"), "utf8");
        if (!sessionQml.includes("onLoadFailed: session.volumeFeedback = false") || !sessionQml.includes('method !== "logoutAndShutdown"'))
            missing.push("shell/Session.qml missing fresh-install volumeFeedback default or shutdownCall allowlist");
        if (!readFileSync(join(ROOT, "shell/StageStrip.qml"), "utf8").includes("strip.screen.width - strip.implicitWidth - 12 + pt.x"))
            missing.push("shell/StageStrip.qml missing right-edge context menu screen coordinates");
        if (!readFileSync(join(ROOT, "shell/NotificationStore.qml"), "utf8").includes('icon.startsWith("file://") || icon.startsWith("image://")'))
            missing.push("shell/NotificationStore.qml missing remote notification appIcon SSRF block");
        if (!readFileSync(join(ROOT, "shell/Popups.qml"), "utf8").includes("function toggleControlCenter(screen) {\n        if (kind === \"controlCenter\") {\n            close();\n            return;\n        }\n        const target = defaultScreen(screen);"))
            missing.push("shell/Popups.qml missing defaultScreen null guard");
        if (!readFileSync(join(ROOT, "shell/Badges.qml"), "utf8").includes("if (!line || line.length > 65536)"))
            missing.push("shell/Badges.qml missing D-Bus badge line cap");

        expect(missing).toEqual([]);
    });

    test("82. R2551–R2559 100% shell busctl line caps, Shell interactive/timer/dialog hardening, Session/KWin/LockScreen/SDDM & iCloud/Installer hardening stay wired", () => {
        const missing: string[] = [];

        // Repo-wide invariant: every shell/*.qml file spawning `busctl monitor` must cap incoming lines at 65536 bytes
        for (const rel of readdirSync(join(ROOT, "shell")).filter(f => f.endsWith(".qml"))) {
            const src = readFileSync(join(ROOT, "shell", rel), "utf8");
            if (src.includes('"busctl", "monitor"') && !src.includes("65536"))
                missing.push(`shell/${rel} runs busctl monitor without 65536-byte line cap`);
        }

        // R2551–R2557: Shell QML hardening
        const ccQml = readFileSync(join(ROOT, "shell/ControlCenter.qml"), "utf8");
        if (ccQml.includes('if (Settings.uiSoundEffects) Session.sound("audio-volume-change")'))
            missing.push("shell/ControlCenter.qml regressed bogus uiSoundEffects gate on volumeFeedback");
        if (!readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8").includes('!p.startsWith("stack://")'))
            missing.push("shell/DesktopIcons.qml missing stack:// virtual path filter");
        if (!readFileSync(join(ROOT, "shell/Dock.qml"), "utf8").includes("Math.max(16, Math.min(128"))
            missing.push("shell/Dock.qml missing Dock.icon [16,128] clamp");
        if (!readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8").includes("property var spread: Object.create(null)"))
            missing.push("shell/NotificationCenter.qml missing null-proto spread map");
        if (!readFileSync(join(ROOT, "shell/Search.qml"), "utf8").includes("if (Array.isArray(items))"))
            missing.push("shell/Search.qml missing Array.isArray guard on D-Bus Find parse");
        if (!readFileSync(join(ROOT, "shell/Wallpaper.qml"), "utf8").includes("/^#[0-9a-fA-F]{6}$/.test("))
            missing.push("shell/Wallpaper.qml missing strict hex color validation");
        if (!readFileSync(join(ROOT, "shell/Appearance.qml"), "utf8").includes("function safeHighlightKey("))
            missing.push("shell/Appearance.qml missing safeHighlightKey guard");
        if (!readFileSync(join(ROOT, "shell/Timers.qml"), "utf8").includes("endsAtMs"))
            missing.push("shell/Timers.qml missing wall-clock sleep-accurate endsAtMs tracking");
        if (!readFileSync(join(ROOT, "shell/InputSources.qml"), "utf8").includes("if (!line || line.length > 65536)"))
            missing.push("shell/InputSources.qml missing 64 KiB busctl line cap");
        if (!readFileSync(join(ROOT, "shell/BackgroundSounds.qml"), "utf8").includes('!k.startsWith("-")'))
            missing.push("shell/BackgroundSounds.qml missing dash-prefix CLI guard");
        if (!readFileSync(join(ROOT, "shell/ClipboardHistory.qml"), "utf8").includes("65536"))
            missing.push("shell/ClipboardHistory.qml missing 64 KiB clip entry cap");
        if (!readFileSync(join(ROOT, "shell/Hud.qml"), "utf8").includes("if (!line || line.length > 65536)"))
            missing.push("shell/Hud.qml missing 64 KiB busctl line cap");
        if (!readFileSync(join(ROOT, "shell/Stack.qml"), "utf8").includes('path.includes("/../")'))
            missing.push("shell/Stack.qml missing path traversal confinement in deleteItemImmediately");
        if (!readFileSync(join(ROOT, "shell/EmojiPicker.qml"), "utf8").includes("function isSafeGlyph("))
            missing.push("shell/EmojiPicker.qml missing isSafeGlyph input guard");
        const instQml = readFileSync(join(ROOT, "shell/Installer.qml"), "utf8");
        if (!instQml.includes("if (Number.isFinite(f))") || !instQml.includes('password.text = "";'))
            missing.push("shell/Installer.qml missing finite progress clamp or password clear");
        if (!readFileSync(join(ROOT, "shell/ConfirmDialog.qml"), "utf8").includes('password.text = visible ? (confirmation?.initial ?? "") : "";'))
            missing.push("shell/ConfirmDialog.qml missing password clear on close");
        if (!readFileSync(join(ROOT, "shell/Welcome.qml"), "utf8").includes("mini.look.accents[Settings.accent]?.bg"))
            missing.push("shell/Welcome.qml missing null-safe accent lookup");
        if (!readFileSync(join(ROOT, "shell/ForceQuit.qml"), "utf8").includes("if (!Apps.tasks) {"))
            missing.push("shell/ForceQuit.qml missing Apps.tasks null guard");

        // R2558: Session scripts, KWin effects/scripts, LockScreen & SDDM
        if (!readFileSync(join(ROOT, "session/startambrosia"), "utf8").includes('ENVIRON["AMB_NAME"]'))
            missing.push("session/startambrosia missing escape-safe ENVIRON awk name substitution");
        if (!readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/MissionScreen.qml"), "utf8").includes("if (!w || w.deleted || w.onAllDesktops"))
            missing.push("MissionScreen.qml missing w.deleted guard in onReordered");
        if (!readFileSync(join(ROOT, "session/kwin-effects/ambrosia_windows/contents/code/main.js"), "utf8").includes("if (!window || window.deleted) {\n        return false;"))
            missing.push("ambrosia_windows/main.js missing deleted guard in opens()");
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_tiles/contents/code/main.js"), "utf8").includes("if (!active || active.deleted || !active.normalWindow)"))
            missing.push("ambrosia_tiles/main.js missing active.deleted guards");
        if (!readFileSync(join(ROOT, "session/plasma-shell/org.ambrosia.desktop/contents/lockscreen/LockScreen.qml"), "utf8").includes("lock.pending = \"\";\n            lock.held = false;\n            lock.asked = false;"))
            missing.push("LockScreen.qml missing pending password clear on unlock");
        if (!readFileSync(join(ROOT, "packaging/sddm-theme/Main.qml"), "utf8").includes("root.hintRevealed = false;\n            password.text = \"\";\n            leave.start();"))
            missing.push("packaging/sddm-theme/Main.qml missing password clear on loginSucceeded");

        // R2559: iCloud redirect SSRF block, ISO installer & boot-picture hardening
        const icloudPy = readFileSync(join(ROOT, "icloud/ambrosia-icloud"), "utf8");
        if (!icloudPy.includes("class _SafeRedirectHandler(") || !icloudPy.includes("def _env_port("))
            missing.push("icloud/ambrosia-icloud missing _SafeRedirectHandler SSRF guard or _env_port");
        if (!readFileSync(join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install"), "utf8").includes("nmcli -- device wifi connect"))
            missing.push("ambrosia-install missing nmcli -- separator");
        if (!readFileSync(join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install-system"), "utf8").includes('! -L "$1"'))
            missing.push("ambrosia-install-system missing symlink rejection on answers file");
        if (!readFileSync(join(ROOT, "packaging/plymouth/boot-picture"), "utf8").includes('[[ -f "$hooks" ]] ||'))
            missing.push("boot-picture missing mkinitcpio hooks file existence guard");

        expect(missing).toEqual([]);
    });

    test("83. R2561–R2569 100% repo-wide Canvas getContext guards, explicit radix parseInt, safe DPR & pointer division, Files toolbar wiring & viewer/editor hardening stay wired", () => {
        const missing: string[] = [];

        // Permanent repo-wide QML invariants across all source roots
        const qmlRoots = [
            "shell", "kit", "files", "settings", "photos", "preview-app", "textedit", "notes",
            "calendar", "reminders", "mail", "messages", "music", "activity-monitor",
            "disk-utility", "fontbook", "calculator", "session", "packaging",
        ];
        const ctxAssignRe = /(?:const|var|let)\s+(\w+)\s*=\s*(?:\w+\.)?getContext\s*\(\s*["']2d["']\s*\)\s*;?/;
        const bareParseIntRe = /\bparseInt\s*\(\s*([^,()]+|\([^()]*\)|[^,()]+\([^()]*\)[^,()]*)\s*\)/;
        const rawDprDivRe = /\/\s*Screen\.devicePixelRatio\b/;
        const rawMouseDivRe = /\b(?:mouse|point)\.[xy]\s*\/\s*(?:parent\.)?(?:width|height)\b/;

        const walk = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const entry of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, entry.name);
                if (entry.isDirectory()) {
                    walk(full);
                    continue;
                }
                const isQml = entry.name.endsWith(".qml");
                const isJs = entry.name.endsWith(".mjs") || entry.name.endsWith(".js");
                if (!isQml && !isJs) continue;
                const rel = full.slice(ROOT.length + 1);
                const lines = readFileSync(full, "utf8").split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const s = (lines[i] ?? "").trim();
                    if (s.startsWith("//")) continue;
                    // 1. 100% repo-wide explicit radix on parseInt(...)
                    if (bareParseIntRe.test(s) && !s.includes("function parseInt")) {
                        missing.push(`${rel}:${i + 1}: bare parseInt() missing explicit radix`);
                    }
                    if (!isQml) continue;
                    // 2. 100% repo-wide null-checked Canvas getContext("2d")
                    const m = ctxAssignRe.exec(s);
                    if (m) {
                        const v = m[1];
                        const windowText = lines.slice(i, i + 4).join("\n");
                        if (!new RegExp(`if\\s*\\(\\s*!\\s*${v}\\b|if\\s*\\(\\s*${v}\\s*===\\s*null\\b|if\\s*\\(\\s*${v}\\b`).test(windowText)) {
                            missing.push(`${rel}:${i + 1}: unguarded Canvas getContext("2d") (${v})`);
                        }
                    }
                    // 3. 100% repo-wide safe Screen.devicePixelRatio division
                    if (rawDprDivRe.test(s) && !s.includes("Math.max") && !s.includes("|| 1")) {
                        missing.push(`${rel}:${i + 1}: unguarded / Screen.devicePixelRatio`);
                    }
                    // 4. 100% repo-wide safe mouse/point division by width/height
                    if (rawMouseDivRe.test(s)) {
                        missing.push(`${rel}:${i + 1}: unguarded mouse/point division by width/height`);
                    }
                }
            }
        };
        for (const root of qmlRoots) walk(join(ROOT, root));

        // R2561–R2562: Kit panels & password/icon safety
        if (!readFileSync(join(ROOT, "kit/SavePanel.qml"), "utf8").includes("values = Object.create(null);"))
            missing.push("kit/SavePanel.qml missing null-proto values clear");
        if (!readFileSync(join(ROOT, "kit/AlertWindow.qml"), "utf8").includes('input.text = "";'))
            missing.push("kit/AlertWindow.qml missing input.text clear on close");
        if (!readFileSync(join(ROOT, "kit/AboutWindow.qml"), "utf8").includes("encodeURIComponent(about.icon)"))
            missing.push("kit/AboutWindow.qml missing icon URL sanitization");
        if (!readFileSync(join(ROOT, "kit/PreferencesWindow.qml"), "utf8").includes("Array.isArray(prefs.tabs) && prefs.current >= 0 && prefs.current < prefs.tabs.length"))
            missing.push("kit/PreferencesWindow.qml missing tabs[current] bounds check");

        // R2566: Files Toolbar Group/Tag/More wiring & chrome hardening
        const filesTb = readFileSync(join(ROOT, "files/qml/Toolbar.qml"), "utf8");
        if (!filesTb.includes("id: groupMenu") || !filesTb.includes("finder.openTagEditor(") || !filesTb.includes("finder.contextMenu("))
            missing.push("files/qml/Toolbar.qml missing Group/Tag/More toolbar wiring");
        if (!readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8").includes("function openTagEditor(x, y)"))
            missing.push("files/qml/FinderWindow.qml missing openTagEditor()");
        if (!readFileSync(join(ROOT, "files/qml/TabBar.qml"), "utf8").includes("Math.max(1, (width - 4) / Math.max(1, bar.count))"))
            missing.push("files/qml/TabBar.qml missing positive share calculation");

        // R2567–R2569: Photos/Preview/Notes/Calendar/Reminders/TextEdit/QuickLook/ColorPanel hardening
        if (!readFileSync(join(ROOT, "photos/qml/Viewer.qml"), "utf8").includes("Math.max(0.5, Screen.devicePixelRatio || 1)"))
            missing.push("photos/qml/Viewer.qml missing safe ratio guard");
        if (!readFileSync(join(ROOT, "photos/qml/Sidebar.qml"), "utf8").includes("if (menu.album && menu.about)"))
            missing.push("photos/qml/Sidebar.qml missing menu.about null guard");
        if (!readFileSync(join(ROOT, "preview-app/qml/ImageView.qml"), "utf8").includes("Math.max(1, Math.round(1 / Math.max(0.01, zoom)))"))
            missing.push("preview-app/qml/ImageView.qml missing safe unit zoom guard");
        if (!readFileSync(join(ROOT, "preview-app/qml/PdfView.qml"), "utf8").includes("if (!link)\n            return;"))
            missing.push("preview-app/qml/PdfView.qml missing follow(link) null guard");
        if (!readFileSync(join(ROOT, "notes/qml/NotePane.qml"), "utf8").includes("if (edit.selectionStart !== edit.selectionEnd || edit.length === 0)"))
            missing.push("notes/qml/NotePane.qml missing empty-doc redraw guard");
        if (!readFileSync(join(ROOT, "calendar/qml/MonthView.qml"), "utf8").includes("Math.max(1, (height - gridTop) / 6)"))
            missing.push("calendar/qml/MonthView.qml missing safe rowHeight guard");
        if (!readFileSync(join(ROOT, "calendar/qml/WeekView.qml"), "utf8").includes("Math.max(1, (columnsRight - Look.gutter) / Math.max(1, days.length))"))
            missing.push("calendar/qml/WeekView.qml missing safe columnWidth guard");
        if (!readFileSync(join(ROOT, "reminders/qml/ListPane.qml"), "utf8").includes("Math.max(1, entry.height)"))
            missing.push("reminders/qml/ListPane.qml missing safe entry.height division guard");
        if (!readFileSync(join(ROOT, "textedit/qml/EditorWindow.qml"), "utf8").includes("const s = Math.max(1, pageScale);"))
            missing.push("textedit/qml/EditorWindow.qml missing safe pageScale division guard");
        if (!readFileSync(join(ROOT, "files/qml/QuickLook.qml"), "utf8").includes("const sh = Math.max(1, sheet.implicitHeight);"))
            missing.push("files/qml/QuickLook.qml missing safe implicitHeight division guard");
        if (!readFileSync(join(ROOT, "kit/ColorPanel.qml"), "utf8").includes("mouse.x / Math.max(1, width)"))
            missing.push("kit/ColorPanel.qml missing safe spectrum width division guard");

        expect(missing).toEqual([]);
    });

    test("84. R2571–R2579 100% repo-wide QJsonParseError, bounded QProcess reads, Command (Ctrl|Meta) parity, reduceMotion infinite loops, private temps & shellcheck fixes stay wired", () => {
        const missing: string[] = [];

        // 1. 100% repo-wide C/C++ invariants: zero unchecked QJsonDocument::fromJson & zero readAllStandardOutput/Error
        const cppRoots = [
            "kit", "style", "decoration", "glass", "input", "files", "settings", "photos",
            "preview-app", "textedit", "notes", "calendar", "reminders", "mail", "messages",
            "music", "activity-monitor", "disk-utility", "fontbook", "calculator",
        ];
        const walkCpp = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const entry of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, entry.name);
                if (entry.isDirectory()) {
                    walkCpp(full);
                    continue;
                }
                if (!/\.(cpp|h|hpp|cc)$/.test(entry.name)) continue;
                const rel = full.slice(ROOT.length + 1);
                const txt = readFileSync(full, "utf8");
                if (txt.includes("readAllStandardOutput(") || txt.includes("readAllStandardError("))
                    missing.push(`${rel}: unbounded readAllStandardOutput/Error`);
                let idx = 0;
                while (true) {
                    const pos = txt.indexOf("QJsonDocument::fromJson(", idx);
                    if (pos < 0) break;
                    idx = pos + "QJsonDocument::fromJson(".length;
                    let depth = 1;
                    let commas = 0;
                    for (let j = idx; j < txt.length && depth > 0; j++) {
                        const c = txt[j];
                        if (c === "(") depth++;
                        else if (c === ")") depth--;
                        else if (c === "," && depth === 1) commas++;
                    }
                    if (commas === 0) {
                        const line = txt.slice(0, pos).split("\n").length;
                        missing.push(`${rel}:${line}: QJsonDocument::fromJson missing QJsonParseError`);
                    }
                }
            }
        };
        for (const root of cppRoots) walkCpp(join(ROOT, root));

        // 2. 100% repo-wide QML invariants: Command (Ctrl|Meta) parity & reduceMotion-gated Animation.Infinite UI loops
        const qmlRoots = [
            "shell", "kit", "files", "settings", "photos", "preview-app", "textedit", "notes",
            "calendar", "reminders", "mail", "messages", "music", "activity-monitor",
            "disk-utility", "fontbook", "calculator", "session", "packaging",
        ];
        const caretAllow = new Set(["textedit/qml/EditorWindow.qml", "notes/qml/NotePane.qml"]);
        const walkQml = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const entry of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, entry.name);
                if (entry.isDirectory()) {
                    walkQml(full);
                    continue;
                }
                if (!entry.name.endsWith(".qml")) continue;
                const rel = full.slice(ROOT.length + 1);
                const lines = readFileSync(full, "utf8").split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const s = (lines[i] ?? "").trim();
                    if (s.startsWith("//")) continue;
                    if (s.includes("Qt.ControlModifier") && !s.includes("Qt.MetaModifier")
                        && !s.includes("acceptedModifiers")
                        && rel !== "settings/qml/KeyboardShortcutsSheet.qml"
                        && rel !== "session/kwin-effects/ambrosia_mission/contents/ui/MissionScreen.qml") {
                        missing.push(`${rel}:${i + 1}: Qt.ControlModifier without Qt.MetaModifier`);
                    }
                    if (s.includes("Animation.Infinite") && !caretAllow.has(rel)) {
                        const ctx = lines.slice(Math.max(0, i - 4), i + 5).join("\n");
                        if (!ctx.includes("reduceMotion"))
                            missing.push(`${rel}:${i + 1}: Animation.Infinite missing reduceMotion gate`);
                    }
                }
            }
        };
        for (const root of qmlRoots) walkQml(join(ROOT, root));

        // 3. R2574–R2579 targeted markers
        if (!readFileSync(join(ROOT, "settings/src/app.cpp"), "utf8").includes("QSaveFile script(path);"))
            missing.push("settings/src/app.cpp missing atomic QSaveFile KWin zoom script");
        if (!readFileSync(join(ROOT, "kit/printing.cpp"), "utf8").includes("privatePrintTempBase()"))
            missing.push("kit/printing.cpp missing RuntimeLocation privatePrintTempBase()");
        if (!readFileSync(join(ROOT, "kit/printing.cpp"), "utf8").includes('QProcess::startDetached(u"ambrosia-mail"_s, {u"--attach"_s, copy, u"--"_s, mailto.toString()})'))
            missing.push("kit/printing.cpp missing --attach + -- + mailto: invocation for ambrosia-mail");
        if (!readFileSync(join(ROOT, "kit/placing.h"), "utf8").includes("id.left(128)"))
            missing.push("kit/placing.h missing sanitized sessionId path guard");
        if (!readFileSync(join(ROOT, "kit/share.h"), "utf8").includes("QStandardPaths::RuntimeLocation"))
            missing.push("kit/share.h missing RuntimeLocation private temp base");
        if (!readFileSync(join(ROOT, "kit/livetext.h"), "utf8").includes("QStandardPaths::RuntimeLocation"))
            missing.push("kit/livetext.h missing RuntimeLocation private OCR temp");
        if (!readFileSync(join(ROOT, "disk-utility/qml/Sheets.qml"), "utf8").includes("input.Accessible.passwordEdit: true"))
            missing.push("disk-utility/qml/Sheets.qml missing Accessible.passwordEdit on unlock field");
        if (!readFileSync(join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install"), "utf8").includes("grep -qx wifi < <(nmcli -t -f TYPE device)"))
            missing.push("ambrosia-install missing pipefail-safe wifi check");
        if (!readFileSync(join(ROOT, "tools/shot.sh"), "utf8").includes('trap \'rm -f -- "$inner"\' EXIT INT TERM'))
            missing.push("tools/shot.sh missing mktemp cleanup trap");
        if (!readFileSync(join(ROOT, "shell/nc_photos.mjs"), "utf8").includes("Number.isFinite(now.getTime())"))
            missing.push("shell/nc_photos.mjs missing invalid Date guard in dailyFeaturedIndex");

        expect(missing).toEqual([]);
    });

    test("85. R2581–R2589 MenuBar shortcut conflict/bare-key focus guards, 100% kioclient --, Spotlight exact date/cron/UTF-8/nullMap, iCal/Calendar/Disks/Notes/Calc/Clipboard/Site/Preview hardening", () => {
        const missing: string[] = [];

        // 1. All 15 native apps' MenuBar.qml: ZERO duplicate static shortcuts & ZERO unconditional bare single-key shortcuts
        const appDirs = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files",
            "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "settings", "textedit",
        ];
        for (const app of appDirs) {
            const rel = `${app}/qml/MenuBar.qml`;
            const txt = readFileSync(join(ROOT, rel), "utf8");
            const seen = new Map<string, number>();
            for (const m of txt.matchAll(/shortcut:\s*"([^"]+)"/g)) {
                const sc = m[1] ?? "";
                seen.set(sc, (seen.get(sc) ?? 0) + 1);
                if (!sc.includes("+")) {
                    missing.push(`${rel}: unconditional bare shortcut "${sc}" can steal text input`);
                }
            }
            for (const [sc, cnt] of seen.entries()) {
                if (cnt > 1) missing.push(`${rel}: duplicate static shortcut "${sc}" (x${cnt})`);
            }
        }

        // 2. 100% shell/ kioclient invocations use "--" option-injection guard
        for (const rel of ["shell/Session.qml", "shell/DesktopIcons.qml"]) {
            const lines = readFileSync(join(ROOT, rel), "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const s = (lines[i] ?? "").trim();
                if (s.startsWith("//")) continue;
                if (s.includes("kioclient") && !s.includes("--")) {
                    missing.push(`${rel}:${i + 1}: kioclient invocation missing -- option guard`);
                }
            }
        }

        // 3. Spotlight search_convert.mjs: ZERO Date.parse(), strict validUtcDate, validCronField, stripLatinAccents, 4-byte UTF-8 Base64, compact timers
        const sc = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        if (sc.includes("Date.parse("))
            missing.push("shell/search_convert.mjs still contains rollover-prone Date.parse()");
        for (const needle of [
            "function validUtcDate(",
            "function stripLatinAccents(",
            "const validCronField =",
            "const c = payload.codePointAt(i);",
            "cp < 0xD800 || cp > 0xDFFF",
            "const HTTP_STATUS = nullMap(",
            "const mimes = nullMap(",
            "const airports = nullMap(",
            "const papers = nullMap(",
            "(?=\\s|$|\\d)\\s*/i;",
        ]) {
            if (!sc.includes(needle)) missing.push(`shell/search_convert.mjs missing ${needle}`);
        }

        // 4. R2581–R2589 targeted markers across Notes, Calculator, ClipboardHistory, Preview/Site, iCal/Calendar, Disk Utility, Session
        if (!readFileSync(join(ROOT, "notes/qml/notes.mjs"), "utf8").includes("if (!Number.isFinite(d.getTime()))"))
            missing.push("notes/qml/notes.mjs missing NaN guard in dayStart");
        if (!readFileSync(join(ROOT, "calculator/qml/history.mjs"), "utf8").includes("if (!Number.isFinite(date.getTime()))"))
            missing.push("calculator/qml/history.mjs missing NaN guard in midnight");
        if (!readFileSync(join(ROOT, "shell/clipboard_history.mjs"), "utf8").includes("export function isSensitiveClip("))
            missing.push("shell/clipboard_history.mjs missing isSensitiveClip PEM guard");
        if (!readFileSync(join(ROOT, "shell/ClipboardHistory.qml"), "utf8").includes("onEnabledChanged: if (!enabled) clear()"))
            missing.push("shell/ClipboardHistory.qml missing clear-on-disable privacy guard");
        if (!readFileSync(join(ROOT, "preview/preview.js"), "utf8").includes("e.target instanceof Element"))
            missing.push("preview/preview.js missing Element instanceof event target guard");
        if (!readFileSync(join(ROOT, "site/main.ts"), "utf8").includes("const readStorage ="))
            missing.push("site/main.ts missing try/catch storage wrapper");
        if (!readFileSync(join(ROOT, "site/review.ts"), "utf8").includes("function validReview("))
            missing.push("site/review.ts missing server/storage payload validator");
        if (!readFileSync(join(ROOT, "site/specimens.ts"), "utf8").includes("pointercancel"))
            missing.push("site/specimens.ts missing pointercancel rubber-band reset");
        if (!readFileSync(join(ROOT, "kit/ical.mjs"), "utf8").includes("function daysInMonth("))
            missing.push("kit/ical.mjs missing exact daysInMonth validation");
        if (!readFileSync(join(ROOT, "calendar/qml/calendar.mjs"), "utf8").includes("isoD <= daysIn(isoY, isoMo)"))
            missing.push("calendar/qml/calendar.mjs missing exact ISO month-day validation in parseQuickEvent");
        if (!readFileSync(join(ROOT, "disk-utility/qml/disks.mjs"), "utf8").includes('if (typeof typed !== "string")'))
            missing.push("disk-utility/qml/disks.mjs missing non-string guard in imageFile");
        if (!readFileSync(join(ROOT, "shell/Session.qml"), "utf8").includes('run(["ambrosia-preview", "--", String(path)])'))
            missing.push("shell/Session.qml missing -- guard in quickLook");

        expect(missing).toEqual([]);
    });

    test("86. R2591–R2599 100% zero Math ...spread, zero for..in, 100% passwordEdit & dismiss clearing, GS -dSAFER @argfile, live Photos/Calendar/Music sheets", () => {
        const missing: string[] = [];

        // 1. 100% repo-wide ZERO Math.min/max/hypot(...spread), ZERO for..in loops, and 100% Accessible.passwordEdit on echoMode: Password
        const qmlRoots = [
            "activity-monitor", "calculator", "calendar", "decoration", "disk-utility",
            "files", "fontbook", "glass", "kit", "mail", "messages", "music",
            "notes", "photos", "preview-app", "reminders", "session", "settings",
            "shell", "textedit",
        ];
        const walk = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const entry of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, entry.name);
                if (entry.isDirectory()) {
                    walk(full);
                    continue;
                }
                if (!entry.name.endsWith(".qml") && !entry.name.endsWith(".mjs") && !entry.name.endsWith(".js")) continue;
                const rel = full.slice(ROOT.length + 1);
                const lines = readFileSync(full, "utf8").split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const s = (lines[i] ?? "").trim();
                    if (s.startsWith("//")) continue;
                    if (/Math\.(min|max|hypot)\(\s*\.\.\./.test(s))
                        missing.push(`${rel}:${i + 1}: stack-unsafe Math spread`);
                    if (/\bfor\s*\(\s*(?:const|let|var)\s+\w+\s+in\s+/.test(s))
                        missing.push(`${rel}:${i + 1}: prototype-unsafe for..in loop`);
                    if (entry.name.endsWith(".qml") && s.includes("echoMode:") && s.includes("Password")) {
                        const ctx = lines.slice(Math.max(0, i - 12), Math.min(lines.length, i + 16)).join("\n");
                        if (!ctx.includes("passwordEdit"))
                            missing.push(`${rel}:${i + 1}: echoMode Password missing Accessible.passwordEdit`);
                    }
                }
            }
        };
        for (const root of qmlRoots) walk(join(ROOT, root));

        // 2. R2591 C++ secret @argfile, Storage reveal fix, and -- / file:// arg guards
        const prevCpp = readFileSync(join(ROOT, "preview-app/src/app.cpp"), "utf8");
        if (!prevCpp.includes("privateArgBase") || !prevCpp.includes('QStringLiteral("-dSAFER")') || !prevCpp.includes("ambrosia-gs-XXXXXX.args"))
            missing.push("preview-app/src/app.cpp missing Ghostscript -dSAFER private RuntimeLocation @argfile");
        if (!readFileSync(join(ROOT, "settings/src/storage.cpp"), "utf8").includes("kitRevealInFiles(") ||
            !readFileSync(join(ROOT, "kit/reveal.h"), "utf8").includes('{QStringLiteral("--select"), fi.fileName(), QStringLiteral("--"), fi.absolutePath()}'))
            missing.push("settings/src/storage.cpp or kit/reveal.h missing --select fileName + parent dir reveal fix");
        if (!readFileSync(join(ROOT, "files/src/app.cpp"), "utf8").includes('{QStringLiteral("--markup"), QStringLiteral("--"), url.toLocalFile()}'))
            missing.push("files/src/app.cpp missing -- guard on ambrosia-preview --markup");
        if (!readFileSync(join(ROOT, "kit/share.h"), "utf8").includes('QStringList{QStringLiteral("--")} + paths'))
            missing.push("kit/share.h missing -- guard on ambrosia-photos/ambrosia-notes");
        if (!readFileSync(join(ROOT, "textedit/src/attachments.cpp"), "utf8").includes("QUrl::fromLocalFile(QFileInfo(outPath).absoluteFilePath()).toString()"))
            missing.push("textedit/src/attachments.cpp missing file:// URI conversion for xdg-open");

        // 3. R2593 zero-length division guards & finite epoch toISOString
        if (!readFileSync(join(ROOT, "photos/qml/InfoWindow.qml"), "utf8").includes("Math.max(1, panel.exposure.length)"))
            missing.push("photos/qml/InfoWindow.qml missing Math.max(1, panel.exposure.length)");
        if (!readFileSync(join(ROOT, "settings/qml/DisplaysPage.qml"), "utf8").includes("Math.max(1, Displays.list.length)"))
            missing.push("settings/qml/DisplaysPage.qml missing Math.max(1, Displays.list.length)");
        if (!readFileSync(join(ROOT, "settings/qml/Segmented.qml"), "utf8").includes("Math.max(1, control.items.length)"))
            missing.push("settings/qml/Segmented.qml missing Math.max(1, control.items.length)");

        // 4. R2594–R2599 live wired Photos/Calendar/Music sheets & mounted password sheet clearing
        if (!readFileSync(join(ROOT, "photos/src/library.cpp"), "utf8").includes("int Library::adjustDateTime("))
            missing.push("photos/src/library.cpp missing Library::adjustDateTime()");
        const photosWin = readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8");
        if (!photosWin.includes("onDateTimeAdjusted:") || !photosWin.includes("onRequestOtherLibrary:"))
            missing.push("photos/qml/PhotosWindow.qml missing live AdjustDateTime or LibraryChooser handlers");
        const calWin = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
        if (!calWin.includes("onPublished:") || !calWin.includes("onVisitRequested:") || !calWin.includes("onOpenContactsRequested:"))
            missing.push("calendar/qml/CalendarWindow.qml missing live Publish/Published/Birthday sheet handlers");
        const musicWin = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        if (!musicWin.includes("savePlaylistDescription(") || !musicWin.includes("activePlaylistDesc"))
            missing.push("music/qml/MusicWindow.qml missing live PlaylistDescription persistence/header display");
        for (const [rel, marker] of [
            ["calendar/qml/PublishSheet.qml", 'pwInput.text = "";'],
            ["calendar/qml/AuthSheet.qml", 'passInput.text = "";'],
            ["calendar/qml/PasswordSheet.qml", 'pwInput.text = "";'],
            ["disk-utility/qml/ChangePasswordSheet.qml", 'verifyInput.text = "";'],
            ["disk-utility/qml/PasswordEntrySheet.qml", 'verInput.text = "";'],
            ["files/qml/EncryptDiskSheet.qml", 'verifyPassword = "";'],
            ["files/qml/DecryptDiskSheet.qml", 'password = "";'],
            ["mail/qml/AccountSheet.qml", 'passIn.text = "";'],
            ["messages/qml/ConnectSheet.qml", 'passIn.text = "";'],
            ["music/qml/StoreAuthSheet.qml", 'passwordText = "";'],
        ] as const) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes(marker))
                missing.push(`${rel} missing password clear marker ${marker}`);
        }

        expect(missing).toEqual([]);
    });

    test("87. R2601–R2609 PlainText XSS/HTML hardening, Platform.MenuItem & escaping, network/curl redirect+proto hardening, live Mail DeliveryFallback & Files Compress with Options", () => {
        const missing: string[] = [];

        // 1. R2601–R2603 Text.PlainText on untrusted email, chat, media, metadata & shell Text views
        const plainChecks: ReadonlyArray<[string, number]> = [
            ["mail/qml/MailWindow.qml", 14],
            ["mail/qml/ComposeSheet.qml", 3],
            ["mail/qml/Sidebar.qml", 1],
            ["messages/qml/MessagesWindow.qml", 16],
            ["messages/qml/NewChatSheet.qml", 2],
            ["messages/qml/ConnectSheet.qml", 1],
            ["messages/qml/SettingsWindow.qml", 1],
            ["music/qml/MusicWindow.qml", 25],
            ["music/qml/Sidebar.qml", 3],
            ["music/qml/PlayerBar.qml", 2],
            ["shell/ForceQuit.qml", 1],
            ["shell/MenuBarItem.qml", 1],
            ["calendar/qml/QuickEventPopover.qml", 2],
            ["photos/qml/DuplicatesView.qml", 1],
            ["preview-app/qml/InspectorWindow.qml", 3],
            ["files/qml/SettingsWindow.qml", 2],
            ["fontbook/qml/InfoPane.qml", 1],
        ];
        for (const [rel, minCount] of plainChecks) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            const count = (src.match(/textFormat:\s*Text\.PlainText/g) ?? []).length;
            if (count < minCount)
                missing.push(`${rel} has only ${count} Text.PlainText (expected >= ${minCount})`);
        }

        // 2. R2604–R2605 Platform.MenuItem & -> && mnemonic escaping across all apps & Kit
        for (const rel of [
            "files/qml/MenuBar.qml", "files/qml/InfoWindow.qml", "files/qml/QuickLook.qml",
            "disk-utility/qml/MenuBar.qml", "disk-utility/qml/Sidebar.qml", "disk-utility/qml/DiskPage.qml",
            "preview-app/qml/MenuBar.qml", "textedit/qml/MenuBar.qml", "textedit/qml/EditorWindow.qml",
            "fontbook/qml/FontBookWindow.qml", "fontbook/qml/Sidebar.qml", "fontbook/qml/Toolbar.qml",
            "photos/qml/MenuBar.qml", "photos/qml/PhotosWindow.qml", "photos/qml/Sidebar.qml",
            "music/qml/MusicWindow.qml", "notes/qml/NoteGallery.qml", "notes/qml/NoteList.qml",
            "notes/qml/NotePane.qml", "calendar/qml/CalendarWindow.qml", "reminders/qml/ColumnsPane.qml",
            "reminders/qml/Sidebar.qml", "mail/qml/MailWindow.qml", "mail/qml/ComposeSheet.qml",
            "kit/FindReplacePanel.qml", "kit/FontPanel.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes('.replace(/&/g, "&&")'))
                missing.push(`${rel} missing Platform.MenuItem & -> && mnemonic escaping`);
        }
        if (!readFileSync(join(ROOT, "notes/qml/NotePane.qml"), "utf8").includes('spelling.replace(context.at, context.length, context.guesses[nth] ?? "")'))
            missing.push("notes/qml/NotePane.qml missing raw word spelling replacement");

        // 3. R2606–R2607 Network redirect policies, host/race guards, curl --proto/--max-redirs, RuntimeLocation SMTP auth & QSaveFile cancelWriting
        const msgClient = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        for (const marker of ["makeApiRequest(", "ManualRedirectPolicy", "url.host().isEmpty()", "++m_connectSeq", "seq != m_connectSeq"]) {
            if (!msgClient.includes(marker))
                missing.push(`messages/src/client.cpp missing ${marker}`);
        }
        const calcCpp = readFileSync(join(ROOT, "calculator/src/app.cpp"), "utf8");
        if (!calcCpp.includes("NoLessSafeRedirectPolicy") || !calcCpp.includes("setMaximumRedirectsAllowed(3)"))
            missing.push("calculator/src/app.cpp missing redirect policy or max redirects");
        const mailStore = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        const mailImap = readFileSync(join(ROOT, "mail/src/imap_client.cpp"), "utf8");
        for (const marker of ["ambrosia-mail-auth-XXXXXX.cfg", '"=smtp,smtps"', '"--max-redirs"']) {
            if (!mailStore.includes(marker))
                missing.push(`mail/src/store.cpp missing ${marker}`);
        }
        for (const marker of ["EXAMINE INBOX", "BODY.PEEK[]", "VerifyPeer", "Refusing cleartext IMAP login without TLS"]) {
            if (!mailImap.includes(marker))
                missing.push(`mail/src/imap_client.cpp missing ${marker}`);
        }
        if (!readFileSync(join(ROOT, "settings/src/datetime.cpp"), "utf8").includes('u"--proto-redir"_s, u"=https"_s'))
            missing.push("settings/src/datetime.cpp missing curl --proto-redir =https");
        const photosLib = readFileSync(join(ROOT, "photos/src/library.cpp"), "utf8");
        if (!photosLib.includes("out.cancelWriting();") && !(photosLib.includes("QFile::remove(tmpPath);") && photosLib.includes("renderEditStaged(")))
            missing.push("photos/src/library.cpp missing staged edit cleanup on write failure");
        if (!readFileSync(join(ROOT, "shell/Search.qml"), "utf8").includes("--proto =https --proto-redir =https --max-redirs 3"))
            missing.push("shell/Search.qml missing curl --proto =https --proto-redir =https --max-redirs 3");
        if (!readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8").includes("--proto =https --max-redirs 0"))
            missing.push("shell/NotificationCenter.qml missing curl --proto =https --max-redirs 0");

        // 4. R2608–R2609 Live Mail DeliveryFallbackSheet & Files multi-format Compress with Options
        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        for (const marker of ["onSendFailed:", "onEditMessage:", "onTryLater:", "onRetryWithServer:"]) {
            if (!mailWin.includes(marker))
                missing.push(`mail/qml/MailWindow.qml missing ${marker}`);
        }
        const deliv = readFileSync(join(ROOT, "mail/qml/DeliveryFallbackSheet.qml"), "utf8");
        if (!deliv.includes("textFormat: Text.PlainText") || !deliv.includes('sequences: ["Esc", "Ctrl+.", "Meta+."]'))
            missing.push("mail/qml/DeliveryFallbackSheet.qml missing PlainText or Esc/Cmd+. shortcut");
        const expandCpp = readFileSync(join(ROOT, "files/src/expand.cpp"), "utf8");
        for (const marker of ["writeLibarchive(", "zip:encryption=aes256", "archive_write_set_format_cpio", "archive_write_add_filter_zstd"]) {
            if (!expandCpp.includes(marker))
                missing.push(`files/src/expand.cpp missing ${marker}`);
        }
        if (!readFileSync(join(ROOT, "files/src/fileops.cpp"), "utf8").includes("FileOps::compressWithOptions("))
            missing.push("files/src/fileops.cpp missing FileOps::compressWithOptions");
        if (!readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8").includes("FileOps.compressWithOptions("))
            missing.push("files/qml/FinderWindow.qml missing FileOps.compressWithOptions wiring");

        expect(missing).toEqual([]);
    });

    test("88. R2611–R2619 100% OS Label/Words PlainText default, 0 missing QML module imports, 100% mounted sheets Esc/Cmd+. Shortcut, PipWindow & Spotlight/Shell MJS hardening", () => {
        const missing: string[] = [];

        // 1. R2611–R2612 100% OS-wide Label.qml & Kit/Inspector Words/Line Text.PlainText defaults
        for (const rel of [
            "shell/Label.qml", "settings/qml/Label.qml", "files/qml/Label.qml",
            "activity-monitor/qml/Label.qml", "calendar/qml/Label.qml", "disk-utility/qml/Label.qml",
            "fontbook/qml/Label.qml", "notes/qml/Label.qml", "photos/qml/Label.qml",
            "preview-app/qml/Label.qml", "reminders/qml/Label.qml", "textedit/qml/Label.qml",
            "kit/AlertWindow.qml", "kit/SavePanel.qml", "kit/PrintPanel.qml",
            "kit/FontPanel.qml", "kit/ColorPanel.qml", "kit/PageSetupPanel.qml",
            "kit/AboutWindow.qml", "kit/DocumentTitlebarPopover.qml", "kit/SpellingPanel.qml",
            "photos/qml/InfoWindow.qml", "activity-monitor/qml/InspectorWindow.qml",
            "settings/qml/KeyboardPage.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("textFormat: Text.PlainText"))
                missing.push(`${rel} missing textFormat: Text.PlainText`);
        }

        // 2. R2613 100% zero missing Qt/Ambrosia module imports across all 3,166 QML files + PipWindow & TextEdit Settings Meta+W
        const qmlRoots = [
            "activity-monitor", "calculator", "calendar", "decoration", "disk-utility",
            "files", "fontbook", "glass", "kit", "mail", "messages", "music",
            "notes", "photos", "preview-app", "reminders", "session", "settings",
            "shell", "textedit",
        ];
        const modChecks: ReadonlyArray<[RegExp, RegExp, string]> = [
            [/\bTheme\./, /^\s*import\s+Ambrosia\b/m, "Ambrosia"],
            [/\bMultiEffect\s*\{/, /^\s*import\s+QtQuick\.Effects\b/m, "QtQuick.Effects"],
            [/\bPlatform\./, /^\s*import\s+Qt\.labs\.platform\s+as\s+Platform\b/m, "Qt.labs.platform as Platform"],
            [/\bShape\s*\{/, /^\s*import\s+QtQuick\.Shapes\b/m, "QtQuick.Shapes"],
            [/\bControls\./, /^\s*import\s+QtQuick\.Controls(?:\.Basic)?\s+as\s+Controls\b/m, "QtQuick.Controls as Controls"],
            [/\bStandardPaths\./, /^\s*import\s+QtCore\b/m, "QtCore"],
        ];
        const walkImports = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const entry of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, entry.name);
                if (entry.isDirectory()) {
                    walkImports(full);
                    continue;
                }
                if (!entry.name.endsWith(".qml") || entry.name === "Theme.qml") continue;
                const src = readFileSync(full, "utf8");
                const code = src.replace(/\/\/.*/g, "");
                for (const [useRe, impRe, label] of modChecks) {
                    if (useRe.test(code) && !impRe.test(src))
                        missing.push(`${full.slice(ROOT.length + 1)} uses ${label} without importing it`);
                }
            }
        };
        for (const root of qmlRoots) walkImports(join(ROOT, root));

        const pip = readFileSync(join(ROOT, "photos/qml/PipWindow.qml"), "utf8");
        if (!pip.includes("import Ambrosia") || !pip.includes('sequences: ["Ctrl+W", "Meta+W"]') || !pip.includes("onClosing:"))
            missing.push("photos/qml/PipWindow.qml missing Ambrosia import, Cmd+W shortcut, or onClosing");
        if (!readFileSync(join(ROOT, "textedit/qml/SettingsWindow.qml"), "utf8").includes('sequences: ["Ctrl+W", "Meta+W"]'))
            missing.push("textedit/qml/SettingsWindow.qml missing Meta+W close parity");

        // 3. R2614–R2617 100% mounted app sheets have focus-independent Esc/Cmd+. Shortcut dismissal + Preview PDF password selectByMouse + Shell Overlay Cmd+.
        const appDirs = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files",
            "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "reminders", "textedit",
        ];
        const mountedSheets = new Set<string>();
        for (const app of appDirs) {
            const qdir = join(ROOT, app, "qml");
            if (!existsSync(qdir)) continue;
            for (const f of readdirSync(qdir)) {
                if (!f.endsWith("Window.qml")) continue;
                const wsrc = readFileSync(join(qdir, f), "utf8");
                for (const m of wsrc.matchAll(/\b([A-Z]\w*Sheet)\s*\{/g)) {
                    const sp = join(qdir, `${m[1]}.qml`);
                    if (existsSync(sp)) mountedSheets.add(sp);
                }
            }
        }
        for (const sp of mountedSheets) {
            const ssrc = readFileSync(sp, "utf8");
            if (/^\s*Sheet\s*\{/m.test(ssrc)) continue; // inherits textedit/qml/Sheet.qml
            if (!ssrc.includes("Shortcut") || (!ssrc.includes("Ctrl+.") && !ssrc.includes("Meta+.")))
                missing.push(`${sp.slice(ROOT.length + 1)} missing Esc/Cmd+. Shortcut dismissal`);
        }
        if (!readFileSync(join(ROOT, "textedit/qml/Sheet.qml"), "utf8").includes('sequences: ["Esc", "Ctrl+.", "Meta+."]'))
            missing.push("textedit/qml/Sheet.qml missing focus-independent Esc/Cmd+. Shortcut");
        if (!readFileSync(join(ROOT, "mail/qml/ComposeSheet.qml"), "utf8").includes('sequences: ["Escape", "Ctrl+.", "Meta+."]'))
            missing.push("mail/qml/ComposeSheet.qml missing Cmd+. cancel parity");
        if (!readFileSync(join(ROOT, "shell/Overlay.qml"), "utf8").includes("event.key === Qt.Key_Period"))
            missing.push("shell/Overlay.qml missing Cmd+. cancel parity");
        if (!readFileSync(join(ROOT, "preview-app/qml/PreviewWindow.qml"), "utf8").includes("id: pdfPwdMenu"))
            missing.push("preview-app/qml/PreviewWindow.qml missing PDF unlock selectByMouse/context menu");

        // 4. R2618–R2619 Spotlight & Shell MJS hardening
        const conv = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        for (const marker of ["target.getUTCFullYear() <= 9999", "/^ascii\\s+(.)$/iu", 'kind: "host"', "(?:timer|countdown)"]) {
            if (!conv.includes(marker))
                missing.push(`shell/search_convert.mjs missing ${marker}`);
        }
        if (!readFileSync(join(ROOT, "shell/nc_mail.mjs"), "utf8").includes("Number.isFinite(rawTs)"))
            missing.push("shell/nc_mail.mjs missing finite timestamp guard");
        if (!readFileSync(join(ROOT, "shell/nc_notes.mjs"), "utf8").includes("Number.isFinite(rawMtime)"))
            missing.push("shell/nc_notes.mjs missing finite mtime guard");
        if (!readFileSync(join(ROOT, "shell/recent_docs.mjs"), "utf8").includes("/[\\r\\n\\0]/.test(decoded)"))
            missing.push("shell/recent_docs.mjs missing NUL/newline guard");

        expect(missing).toEqual([]);
    });

    test("89. R2621–R2629 Disk Utility LUKS2 ChangePassphrase, live Mail/Photos sheets, TextEdit/App null-proto maps, 16 mounted PlainText views, secret wipes & Spotlight/MathNotes/NL polish", () => {
        const missing: string[] = [];

        // 1. R2621 Disk Utility real UDisks2 LUKS2 ChangePassphrase + encrypted blank images + RaidDeleteSheet PlainText
        const disksCpp = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        if (!disksCpp.includes("void Disks::changePassphrase") || !disksCpp.includes('"ChangePassphrase"') || !disksCpp.includes("const QString &passphrase)"))
            missing.push("disk-utility/src/disks.cpp missing changePassphrase or newImage passphrase");
        const duWin = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        if (!duWin.includes("Disks.changePassphrase(") || !duWin.includes("onChangePasswordDone(") || !duWin.includes("Logic.encryptedBlockPath("))
            missing.push("disk-utility/qml/DiskUtilityWindow.qml missing live ChangePassphrase wiring");
        if (!readFileSync(join(ROOT, "disk-utility/qml/RaidDeleteSheet.qml"), "utf8").includes("textFormat: Text.PlainText"))
            missing.push("disk-utility/qml/RaidDeleteSheet.qml missing Text.PlainText");

        // 2. R2622 Live Mail IMAP Quota / Connection Doctor, live Photos Library Repair, ApplyPrivilegesSheet PlainText
        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        if (!mailWin.includes("formatQuotaBytes(") || !mailWin.includes("onShowMessages:"))
            missing.push("mail/qml/MailWindow.qml missing live IMAP quota computation or onShowMessages");
        const docSheet = readFileSync(join(ROOT, "mail/qml/ConnectionDoctorSheet.qml"), "utf8");
        if (!docSheet.includes("function refreshEntries(") || !docSheet.includes("textFormat: Text.PlainText"))
            missing.push("mail/qml/ConnectionDoctorSheet.qml missing live refreshEntries or Text.PlainText");
        const repSheet = readFileSync(join(ROOT, "photos/qml/LibraryRepairSheet.qml"), "utf8");
        if (!repSheet.includes("Library.rescan()") || !repSheet.includes("onRescanFinished(") || !repSheet.includes("textFormat: Text.PlainText"))
            missing.push("photos/qml/LibraryRepairSheet.qml missing live Library.rescan() + onRescanFinished wiring");
        if (!readFileSync(join(ROOT, "files/qml/ApplyPrivilegesSheet.qml"), "utf8").includes("textFormat: Text.PlainText"))
            missing.push("files/qml/ApplyPrivilegesSheet.qml missing Text.PlainText");

        // 3. R2623 & R2625 Null-prototype lookup maps in TextEdit, Reminders, Calendar, FontBook, Disk Utility & NC Calendar array guards
        if (!readFileSync(join(ROOT, "textedit/qml/html.mjs"), "utf8").includes("const entities = Object.assign(Object.create(null)"))
            missing.push("textedit/qml/html.mjs entities must use null-prototype object");
        if (!readFileSync(join(ROOT, "textedit/qml/rtf.mjs"), "utf8").includes("const symbols = Object.assign(Object.create(null)"))
            missing.push("textedit/qml/rtf.mjs symbols must use null-prototype object");
        if (!readFileSync(join(ROOT, "textedit/qml/docx.mjs"), "utf8").includes("const wordNames = Object.assign(Object.create(null)"))
            missing.push("textedit/qml/docx.mjs wordNames must use null-prototype object");
        if (!readFileSync(join(ROOT, "textedit/qml/odt.mjs"), "utf8").includes("const numberFormats = Object.assign(Object.create(null)"))
            missing.push("textedit/qml/odt.mjs numberFormats must use null-prototype object");
        if (!readFileSync(join(ROOT, "fontbook/qml/fontbook.mjs"), "utf8").includes("export const scripts = Object.assign(Object.create(null)"))
            missing.push("fontbook/qml/fontbook.mjs scripts must use null-prototype object");
        if (!readFileSync(join(ROOT, "shell/nc_calendar.mjs"), "utf8").includes("if (!Array.isArray(icsTexts)) return out;"))
            missing.push("shell/nc_calendar.mjs missing Array.isArray(icsTexts) guard");

        // 4. R2624 16 mounted app files enforce Text.PlainText on untrusted dynamic Text
        for (const rel of [
            "activity-monitor/qml/Table.qml",
            "preview-app/qml/InspectorWindow.qml",
            "files/qml/ClipboardWindowPane.qml",
            "files/qml/BurnDiscSheet.qml",
            "disk-utility/qml/ApfsSnapshotsPane.qml",
            "fontbook/qml/FontBookWindow.qml",
            "photos/qml/DuplicatePhotoSheet.qml",
            "music/qml/ErrorReportSheet.qml",
            "music/qml/HomeSharingSheet.qml",
            "calendar/qml/ResendInvitationsSheet.qml",
            "calendar/qml/SubscribeSheet.qml",
            "mail/qml/DynamicErrorSheet.qml",
            "mail/qml/DeliveryFallbackSheet.qml",
            "mail/qml/NewFavoriteSheet.qml",
            "mail/qml/NewMailboxSheet.qml",
            "notes/qml/LockedNoteView.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("textFormat: Text.PlainText"))
                missing.push(`${rel} missing textFormat: Text.PlainText`);
        }

        // 5. R2626–R2629 WiFiOtherSheet password wipe, SavePanel secret menu guard, StatusPopover h:mm:ss, Spotlight/MathNotes/NL polish
        if (!readFileSync(join(ROOT, "settings/qml/WiFiOtherSheet.qml"), "utf8").includes("onOpenChanged:"))
            missing.push("settings/qml/WiFiOtherSheet.qml missing onOpenChanged password wipe");
        if (!readFileSync(join(ROOT, "kit/SavePanel.qml"), "utf8").includes("readonly property bool isSecret:"))
            missing.push("kit/SavePanel.qml missing secret Cut/Copy guard");
        if (!readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8").includes("Math.floor(s / 3600)"))
            missing.push("shell/StatusPopover.qml missing h:mm:ss Now Playing formatting");
        const conv = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        if (!conv.includes("pctAddSub") || !conv.includes("litOct") || !conv.includes("colorRaw"))
            missing.push("shell/search_convert.mjs missing +/- %, octal/cross-base, or color prefix support");
        const mn = readFileSync(join(ROOT, "calculator/qml/mathnotes.mjs"), "utf8");
        if (!mn.includes("isPctTerm") || !mn.includes("median:") || !mn.includes("gcd:"))
            missing.push("calculator/qml/mathnotes.mjs missing inline +/- % or stats/number-theory funcs");
        if (!readFileSync(join(ROOT, "calendar/qml/calendar.mjs"), "utf8").includes("const atNoonRe ="))
            missing.push("calendar/qml/calendar.mjs missing explicit at noon/midnight precedence");
        if (!readFileSync(join(ROOT, "reminders/qml/reminders.mjs"), "utf8").includes("const atNoonRe ="))
            missing.push("reminders/qml/reminders.mjs missing explicit at noon/midnight precedence");

        expect(missing).toEqual([]);
    });

    test("90. R2631–R2639 Notes Markdown/link safety, Music h:mm:ss/ELRC, FIFO-safe C++ opens, iCloud redirect auth, Mail/Messages structured search, FontBook/Monitor/Photos/TextEdit/iCal/Clipboard/ReviewSite hardening", () => {
        const missing: string[] = [];

        // 1. R2631 Notes inline code verbatim preservation, executable link scheme blocking & search filters
        const notesMjs = readFileSync(join(ROOT, "notes/qml/notes.mjs"), "utf8");
        if (!notesMjs.includes("const marks = Object.assign(Object.create(null)") || !notesMjs.includes("is:unpinned") || !notesMjs.includes("has:link"))
            missing.push("notes/qml/notes.mjs missing null-proto marks or is:unpinned/has:link search filters");
        if (!notesMjs.includes("(?:javascript|vbscript|data):"))
            missing.push("notes/qml/notes.mjs missing executable link scheme guard");

        // 2. R2632 Music h:mm:ss durations, ELRC/3-digit LRC parsing & FIFO-safe sidecar reads
        if (!readFileSync(join(ROOT, "music/src/app.cpp"), "utf8").includes("const qint64 hours = secs / 3600;"))
            missing.push("music/src/app.cpp missing h:mm:ss formatTime support");
        const musicLib = readFileSync(join(ROOT, "music/src/library.cpp"), "utf8");
        if (!musicLib.includes("std::clamp<qint64>(v, -3600000, 3600000)") || !musicLib.includes("lrcInfo.isFile()"))
            missing.push("music/src/library.cpp missing clamped LRC offsetMs or FIFO-safe isFile guard");

        // 3. R2633 FIFO-safe QFileInfo::isFile() guards across 6 C++ modules
        for (const rel of [
            "calendar/src/app.cpp",
            "disk-utility/src/disks.cpp",
            "files/src/fileops.cpp",
            "photos/src/library.cpp",
            "preview-app/src/app.cpp",
            "preview-app/src/info.cpp",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("isFile()"))
                missing.push(`${rel} missing FIFO-safe QFileInfo::isFile() guard`);
        }

        // 4. R2634 iCloud redirect HTTPS downgrade & untrusted cross-host auth stripping
        const icloudPy = readFileSync(join(ROOT, "icloud/ambrosia-icloud"), "utf8");
        for (const marker of ["max_redirections = 5", "Refused HTTPS downgrade redirect", "_SENSITIVE_REDIRECT_HEADERS", "_is_trusted_apple_host"]) {
            if (!icloudPy.includes(marker))
                missing.push(`icloud/ambrosia-icloud missing ${marker}`);
        }

        // 5. R2635 Mail & Messages structured multi-token search with quoted phrases & negation
        if (!readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8").includes("tokenizeSearchQuery("))
            missing.push("mail/src/store.cpp missing structured multi-token search");
        const msgCli = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        if (!msgCli.includes('tok == QLatin1String("is:imessage")') || !msgCli.includes("chatHasAttachment"))
            missing.push("messages/src/client.cpp missing structured multi-token search");

        // 6. R2636 Font Book prototype-safe collections, Activity Monitor quoted/negated search, Photos h:mm:ss slideshow duration
        if (!readFileSync(join(ROOT, "fontbook/qml/fontbook.mjs"), "utf8").includes('hasKey(opts.collections, colName)'))
            missing.push("fontbook/qml/fontbook.mjs missing prototype-safe collection lookup");
        if (!readFileSync(join(ROOT, "activity-monitor/qml/monitor.mjs"), "utf8").includes('tok.startsWith("ppid:")'))
            missing.push("activity-monitor/qml/monitor.mjs missing quoted/negated/ppid search");
        if (!readFileSync(join(ROOT, "photos/qml/photos.mjs"), "utf8").includes("const hours = Math.floor(totalSec / 3600);"))
            missing.push("photos/qml/photos.mjs missing h:mm:ss slideshow duration");

        // 7. R2637 TextEdit HTML/DOCX/ODT/RTF executable link scheme defense + iCal UTF-8 BOM & fold hardening
        for (const rel of ["textedit/qml/html.mjs", "textedit/qml/docx.mjs", "textedit/qml/odt.mjs", "textedit/qml/rtf.mjs"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("vbscript"))
                missing.push(`${rel} missing executable link scheme guard`);
        }
        const icalMjs = readFileSync(join(ROOT, "kit/ical.mjs"), "utf8");
        const hasBomStrip = icalMjs.includes('.replace(/^\\uFEFF/, "")') || icalMjs.includes("charCodeAt(0) === 0xFEFF");
        const hasYearSafeDays = icalMjs.includes("setUTCFullYear") || icalMjs.includes("year % 400 === 0");
        if (!hasBomStrip || !hasYearSafeDays)
            missing.push("kit/ical.mjs missing UTF-8 BOM strip or leap-year-safe daysInMonth");

        // 8. R2638 Spotlight Clipboard History secret scrubbing & World Clock city name lookup
        const clipMjs = readFileSync(join(ROOT, "shell/clipboard_history.mjs"), "utf8");
        if (!clipMjs.includes("AKIA|ASIA") || !clipMjs.includes('return "JSON";'))
            missing.push("shell/clipboard_history.mjs missing API token secret scrub or JSON kind");
        if (!readFileSync(join(ROOT, "shell/nc_worldclock.mjs"), "utf8").includes("c.name.toLowerCase() === lower"))
            missing.push("shell/nc_worldclock.mjs missing city name lookup in resolveCities");

        // 9. R2639 Design Review server CSRF & regular-file guard + review.ts prototype guard
        const siteSrv = readFileSync(join(ROOT, "site/server.ts"), "utf8");
        if (!siteSrv.includes("isLocalOrigin(") || !siteSrv.includes("statSync(realFull).isFile()") || !siteSrv.includes("x-content-type-options"))
            missing.push("site/server.ts missing CSRF origin guard, regular-file check, or nosniff header");
        if (!readFileSync(join(ROOT, "site/review.ts"), "utf8").includes("FORBIDDEN_IDS"))
            missing.push("site/review.ts missing prototype key guard");

        expect(missing).toEqual([]);
    });

    test("91. R2641–R2649 TOCTOU-safe archive/RTFD/PIM FIFO guards, multilingual Shell OCR, Music real PDF printing & Custom encoders, Mail fixes, and final PlainText sweeps", () => {
        const missing: string[] = [];

        // 1. R2641 TOCTOU-safe O_NOFOLLOW archive reads, RTFD symlink/FIFO guard, PIM store isFile checks
        const expandCpp = readFileSync(join(ROOT, "files/src/expand.cpp"), "utf8");
        if (!expandCpp.includes("O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC") || !expandCpp.includes("::fstat(fd, &fst)"))
            missing.push("files/src/expand.cpp missing TOCTOU-safe O_NOFOLLOW/fstat read");
        if (!readFileSync(join(ROOT, "files/src/previews.cpp"), "utf8").includes("gfi.isFile() && !gfi.isSymLink()"))
            missing.push("files/src/previews.cpp missing RTFD symlink/FIFO guard");
        for (const rel of ["notes/src/store.cpp", "calendar/src/store.cpp", "reminders/src/store.cpp"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("!info.isFile()"))
                missing.push(`${rel} missing !info.isFile() FIFO guard`);
        }

        // 2. R2642 Unified multilingual Live Text OCR helper + 0600 umask + multi-format clipboard images
        const sessionQml = readFileSync(join(ROOT, "shell/Session.qml"), "utf8");
        if (!sessionQml.includes("function extractTextFromScreen()") || !sessionQml.includes("umask 077;") || !sessionQml.includes("tesseract --list-langs"))
            missing.push("shell/Session.qml missing unified multilingual OCR helper or umask 077");
        if (!readFileSync(join(ROOT, "shell/Screenshot.qml"), "utf8").includes("Session.extractTextFromImage("))
            missing.push("shell/Screenshot.qml missing Session.extractTextFromImage() wiring");
        if (!readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8").includes('"image/png:png" "image/jpeg:jpg" "image/webp:webp"'))
            missing.push("shell/MenuBar.qml missing multi-format clipboard image support");

        // 3. R2643 & R2646 Last inert mounted sheet buttons wired + Mail DynamicErrorSheet id / PreviousRecipients / OutOfOffice
        if (!readFileSync(join(ROOT, "mail/qml/DynamicErrorSheet.qml"), "utf8").includes("signal helpRequested()"))
            missing.push("mail/qml/DynamicErrorSheet.qml missing helpRequested signal");
        if (!readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8").includes("connectionDoctorSheet.open();"))
            missing.push("mail/qml/MailWindow.qml missing connectionDoctorSheet.open() wiring on DynamicErrorSheet");
        if (!readFileSync(join(ROOT, "music/qml/StoreAuthSheet.qml"), "utf8").includes("signal otherRequested()"))
            missing.push("music/qml/StoreAuthSheet.qml missing help/other signals");
        if (!readFileSync(join(ROOT, "mail/qml/PreviousRecipientsSheet.qml"), "utf8").includes("Object.create(null)"))
            missing.push("mail/qml/PreviousRecipientsSheet.qml missing null-prototype seen map");
        if (!readFileSync(join(ROOT, "mail/qml/OutOfOfficeSheet.qml"), "utf8").includes("App.hour24"))
            missing.push("mail/qml/OutOfOfficeSheet.qml missing App.hour24 support");

        // 4. R2644 & R2645 Music real atomic QPdfWriter printing + Custom encoder config sheets persisted in Prefs
        if (!readFileSync(join(ROOT, "music/src/app.cpp"), "utf8").includes("bool App::makePrintPdf("))
            missing.push("music/src/app.cpp missing makePrintPdf");
        if (!readFileSync(join(ROOT, "music/CMakeLists.txt"), "utf8").includes("../kit/PrintPanel.qml"))
            missing.push("music/CMakeLists.txt missing Kit PrintPanel wiring");
        if (!readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8").includes("Printing.show({"))
            missing.push("music/qml/MusicWindow.qml missing Printing.show wiring");
        if (!readFileSync(join(ROOT, "music/qml/Prefs.qml"), "utf8").includes("encoderSettingsJson"))
            missing.push("music/qml/Prefs.qml missing encoderSettingsJson");
        if (!readFileSync(join(ROOT, "music/qml/ImportSettingsSheet.qml"), "utf8").includes("signal customRequested("))
            missing.push("music/qml/ImportSettingsSheet.qml missing Custom… encoder trigger");
        if (!readFileSync(join(ROOT, "music/qml/SettingsWindow.qml"), "utf8").includes("AacEncoderSheet { id: settingsAacSheet"))
            missing.push("music/qml/SettingsWindow.qml missing live encoder config sheets");

        // 5. R2647–R2649 Final PlainText sweeps across 15 mounted sheets, 8 Kit views, 6 inspectors/cards + Notes null-proto sync
        if (!readFileSync(join(ROOT, "notes/qml/NotesWindow.qml"), "utf8").includes("const seen = Object.create(null);"))
            missing.push("notes/qml/NotesWindow.qml missing null-prototype seen map");
        for (const rel of [
            "calendar/qml/AuthSheet.qml",
            "calendar/qml/ImportProgressSheet.qml",
            "disk-utility/qml/ChangePasswordSheet.qml",
            "disk-utility/qml/PasswordEntrySheet.qml",
            "disk-utility/qml/RaidAssistantSheet.qml",
            "music/qml/SelectStringSheet.qml",
            "notes/qml/LockSheet.qml",
            "photos/qml/LibraryUpgradeSheet.qml",
            "preview-app/qml/MultiErrorSheet.qml",
            "kit/PrintPanel.qml",
            "kit/CertDisplaySheet.qml",
            "kit/ExceptionAlertSheet.qml",
            "kit/SharedServerView.qml",
            "kit/FontPanel.qml",
            "activity-monitor/qml/ProcessInspectorPane.qml",
            "notes/qml/AttachmentContentInspectorPane.qml",
            "photos/qml/DeviceBrowserSidebarRow.qml",
            "preview-app/qml/ProfileCard.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("textFormat: Text.PlainText"))
                missing.push(`${rel} missing textFormat: Text.PlainText`);
        }

        expect(missing).toEqual([]);
    });

    test("92. R2651–R2659 13/13 native app PDF printing, Files audio/video+alpha metadata, Shell scanners/Weather cache, Mail & Messages real attachments, Calendar iCloud Birthdays & structured search", () => {
        const missing: string[] = [];

        // 1. R2651 & R2652: Calculator, Activity Monitor & Disk Utility real atomic QPdfWriter printing (13/13 printable apps)
        for (const appDir of ["calculator", "activity-monitor", "disk-utility"]) {
            if (!readFileSync(join(ROOT, `${appDir}/src/app.cpp`), "utf8").includes("bool App::makePrintPdf("))
                missing.push(`${appDir}/src/app.cpp missing makePrintPdf`);
            if (!readFileSync(join(ROOT, `${appDir}/CMakeLists.txt`), "utf8").includes("../kit/PrintPanel.qml"))
                missing.push(`${appDir}/CMakeLists.txt missing Kit PrintPanel wiring`);
        }
        if (!readFileSync(join(ROOT, "calculator/qml/CalculatorWindow.qml"), "utf8").includes("Printing.show({"))
            missing.push("calculator/qml/CalculatorWindow.qml missing Printing.show");
        if (!readFileSync(join(ROOT, "activity-monitor/qml/MonitorWindow.qml"), "utf8").includes("Printing.show({"))
            missing.push("activity-monitor/qml/MonitorWindow.qml missing Printing.show");
        if (!readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8").includes("Printing.show({"))
            missing.push("disk-utility/qml/DiskUtilityWindow.qml missing Printing.show");

        // 2. R2653: Files audio/video container metadata (WAV/FLAC/MP3/OGG/Opus/MP4) & PNG/WebP Alpha channel
        const metaCpp = readFileSync(join(ROOT, "files/src/metadata.cpp"), "utf8");
        for (const fn of ["readWav(", "readFlac(", "readMp3(", "readOgg(", "readMp4(", '"Alpha channel"']) {
            if (!metaCpp.includes(fn))
                missing.push(`files/src/metadata.cpp missing ${fn}`);
        }
        if (!readFileSync(join(ROOT, "files/src/iteminfo.cpp"), "utf8").includes("isPdf || isAudio || isVideo"))
            missing.push("files/src/iteminfo.cpp missing audio/video Metadata::read wiring");

        // 3. R2654: Shell Spotlight/NC scanners, URL-keyed Weather cache, hidden Desktop zip temp & follow_symlinks=False tags
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        if (!searchQml.includes("def ics_unescape(") || !searchQml.includes("BEGIN:VALARM") || !searchQml.includes("def is_reg("))
            missing.push("shell/Search.qml missing VALARM/unescape/is_reg scanner hardening");
        const ncQml = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        if (!ncQml.includes('lc="${c}.url"') || !ncQml.includes('up.startswith("UID;")'))
            missing.push("shell/NotificationCenter.qml missing URL-keyed weather cache or case-insensitive UID match");
        const diQml = readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8");
        if (!diQml.includes("follow_symlinks=False") || !diQml.includes("if os.path.lexists(out): raise SystemExit(1)"))
            missing.push("shell/DesktopIcons.qml missing follow_symlinks=False tags or lexists zip guard");

        // 4. R2655 & R2656: Real RFC 2046 multipart/mixed Mail attachments, --attach CLI/D-Bus, Reading Pane chips & Print/Share wiring
        if (!readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8").includes("multipart/mixed; boundary="))
            missing.push("mail/src/store.cpp missing RFC 2046 multipart/mixed attachment encoding");
        if (!readFileSync(join(ROOT, "mail/src/main.cpp"), "utf8").includes("ShowWithAttachments"))
            missing.push("mail/src/main.cpp missing --attach / ShowWithAttachments wiring");
        if (!readFileSync(join(ROOT, "mail/src/app.cpp"), "utf8").includes("bool App::openAttachment("))
            missing.push("mail/src/app.cpp missing openAttachment()");
        if (!readFileSync(join(ROOT, "mail/qml/ComposeSheet.qml"), "utf8").includes("App.chooseAttachments("))
            missing.push("mail/qml/ComposeSheet.qml missing Attach Files UI");
        if (!readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8").includes("App.openAttachment(attPath)"))
            missing.push("mail/qml/MailWindow.qml missing clickable Reading Pane attachment chips");
        if (!readFileSync(join(ROOT, "kit/printing.cpp"), "utf8").includes("elidedText(title, Qt::ElideRight"))
            missing.push("kit/printing.cpp missing elided print header title");
        if (!readFileSync(join(ROOT, "kit/share.h"), "utf8").includes('QStringLiteral("--attach")'))
            missing.push("kit/share.h missing --attach Mail sharing");

        // 5. R2657: Real Messages file attachments via BlueBubbles multipart/form-data, + Attach File… & DropArea
        const msgClient = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        if (!msgClient.includes("/api/v1/message/attachment") || !msgClient.includes("QHttpMultiPart"))
            missing.push("messages/src/client.cpp missing BlueBubbles multipart attachment upload");
        if (!readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8").includes("MessagesClient.sendAttachment("))
            missing.push("messages/qml/MessagesWindow.qml missing sendAttachment wiring");

        // 6. R2658 & R2659: Calendar iCloud Birthdays dir, X-APPLE-OMIT-YEAR/CJK keys, iCloud vCard unescape & Calendar/Reminders structured search
        if (!readFileSync(join(ROOT, "calendar/src/app.cpp"), "utf8").includes('"/ambrosia/contacts"'))
            missing.push("calendar/src/app.cpp missing iCloud /ambrosia/contacts Birthdays dir");
        const calMjs = readFileSync(join(ROOT, "calendar/qml/calendar.mjs"), "utf8");
        if (!calMjs.includes("X-APPLE-OMIT-YEAR=") || !calMjs.includes("function splitSearchTokens("))
            missing.push("calendar/qml/calendar.mjs missing X-APPLE-OMIT-YEAR or splitSearchTokens");
        if (!readFileSync(join(ROOT, "reminders/qml/reminders.mjs"), "utf8").includes("function tokenizeQuery("))
            missing.push("reminders/qml/reminders.mjs missing structured tokenizeQuery");
        if (!readFileSync(join(ROOT, "icloud/ambrosia-icloud"), "utf8").includes("def _unescape_vcard("))
            missing.push("icloud/ambrosia-icloud missing _unescape_vcard RFC 6350 unescaping");

        expect(missing).toEqual([]);
    });

    test("93. R2661–R2669 100% structured/acronym/accent-folded search, image/zip bomb & FIFO guards, Disk Utility partition fix, KWin/input/glass & Kit hardening", () => {
        const missing: string[] = [];

        // 1. R2661–R2663 & R2665: Notes/FontBook/Photos/Music/Settings/Spotlight/Calculator search upgrades
        if (!readFileSync(join(ROOT, "notes/qml/notes.mjs"), "utf8").includes("function tokenizeSearch("))
            missing.push("notes/qml/notes.mjs missing tokenizeSearch");
        if (!readFileSync(join(ROOT, "fontbook/qml/fontbook.mjs"), "utf8").includes("function tokenizeFontSearch("))
            missing.push("fontbook/qml/fontbook.mjs missing tokenizeFontSearch");
        if (!readFileSync(join(ROOT, "photos/src/library.cpp"), "utf8").includes("is:favorite"))
            missing.push("photos/src/library.cpp missing smart search tokens");
        if (!readFileSync(join(ROOT, "music/src/library.cpp"), "utf8").includes("is:lossless"))
            missing.push("music/src/library.cpp missing structured search tokens");
        if (!readFileSync(join(ROOT, "settings/qml/Panes.qml"), "utf8").includes("words.every(w => ownHay.includes(w))"))
            missing.push("settings/qml/Panes.qml missing multi-word AND search");
        if (!readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8").includes("export function scoreQuery("))
            missing.push("shell/search_convert.mjs missing Spotlight scoreQuery");
        if (!readFileSync(join(ROOT, "shell/Search.qml"), "utf8").includes("Convert.scoreQuery("))
            missing.push("shell/Search.qml missing Convert.scoreQuery ranking");
        if (!readFileSync(join(ROOT, "calculator/qml/history.mjs"), "utf8").includes("export function matchesQuery("))
            missing.push("calculator/qml/history.mjs missing multi-token matchesQuery");
        if (!readFileSync(join(ROOT, "calculator/qml/units.mjs"), "utf8").includes("function foldText("))
            missing.push("calculator/qml/units.mjs missing NFD accent-folding search");

        // 2. R2664 & R2667: Image/PDF/ZIP decompression-bomb & FIFO guards + absolute ffmpeg paths
        for (const rel of [
            "textedit/src/attachments.cpp",
            "notes/src/editor.cpp",
            "files/src/fileops.cpp",
            "photos/src/library.cpp",
            "preview-app/src/edits.cpp",
            "photos/src/thumbs.cpp",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("32768") && !src.includes("16384"))
                missing.push(`${rel} missing image decompression-bomb dimension guard`);
        }
        if (!readFileSync(join(ROOT, "textedit/src/docx.cpp"), "utf8").includes("bool readBounded("))
            missing.push("textedit/src/docx.cpp missing streaming readBounded zip-bomb cap");
        if (!readFileSync(join(ROOT, "photos/src/video.cpp"), "utf8").includes("const QString absPath = QFileInfo(path).absoluteFilePath();"))
            missing.push("photos/src/video.cpp missing absolute ffmpeg path normalization");

        // 3. R2666: Disk Utility last-partition zero-size fix, self-inclusion/self-restore guards, atomic staging & Activity Monitor bounded /proc
        const disksCpp = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        const restorePlanH = readFileSync(join(ROOT, "disk-utility/src/restoreplan.h"), "utf8");
        if (!disksCpp.includes("rawSize == 0.0 && !isLast") || !(disksCpp + restorePlanH).includes("Source and target volumes cannot be the same.") || !disksCpp.includes("truncateUtf8Bytes("))
            missing.push("disk-utility/src/disks.cpp missing last-partition zero-size fix, self-restore guard, or UTF-8 label truncation");
        const samplerCpp = readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8");
        if (!samplerCpp.includes("kMaxSampleThreads") || !samplerCpp.includes("kMaxOpenFds") || !samplerCpp.includes("drmCards"))
            missing.push("activity-monitor/src/sampler.cpp missing bounded threads/FDs or sorted DRM GPU cards");

        // 4. R2668 & R2669: KWin scripts, ambrosia-input SIGTERM socket cleanup, GlassEffect & Kit regular-file guards
        if (!readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_spaces/contents/code/main.js"), "utf8").includes('const mark = "\\u200b";'))
            missing.push("ambrosia_spaces missing explicit \\u200b mark");
        if (!readFileSync(join(ROOT, "input/src/main.c"), "utf8").includes("stop_requested"))
            missing.push("input/src/main.c missing SIGTERM/SIGINT clean socket unlink");
        if (!readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8").includes("fi.exists() && fi.isFile()"))
            missing.push("glass/effect/glass.cpp missing settings.json isFile() guard");
        for (const rel of ["kit/printing.cpp", "kit/recents.h", "kit/saving.cpp", "kit/speech.h", "kit/clock.h", "kit/resume.h", "kit/wallpaper.h"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes(".isFile()"))
                missing.push(`${rel} missing regular-file isFile() guard`);
        }

        expect(missing).toEqual([]);
    });

    test("94. R2671–R2679 Mail/Messages incoming attachments & Save/Reveal, 100% file-drop apps, final C++ FIFO sweep, iCloud parity, Fire/Night BG sounds & 15/15 field-aware Edit menus", () => {
        const missing: string[] = [];

        // 1. R2671 & R2678: Mail incoming MIME extraction + Save / Save All / Reveal
        const mailStore = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        if (!mailStore.includes("saveAttachmentPart") || !mailStore.includes("extractMimeBody("))
            missing.push("mail/src/store.cpp missing incoming MIME attachment extraction");
        const mailApp = readFileSync(join(ROOT, "mail/src/app.cpp"), "utf8");
        if (!mailApp.includes("App::saveAttachment(") || !mailApp.includes("App::saveAllAttachments(") || !mailApp.includes("App::revealAttachment("))
            missing.push("mail/src/app.cpp missing saveAttachment/saveAllAttachments/revealAttachment");
        if (!readFileSync(join(ROOT, "mail/qml/MenuBar.qml"), "utf8").includes("App.saveAllAttachments("))
            missing.push("mail/qml/MenuBar.qml missing File > Save Attachments…");
        if (!readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8").includes("Save All…"))
            missing.push("mail/qml/MailWindow.qml missing Save All… button");

        // 2. R2672 & R2678: Messages incoming attachments + Open/Save/Reveal context menu
        const msgClient = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        if (!msgClient.includes('"with"), QStringLiteral("attachment")') || !msgClient.includes("MessagesClient::resolveAttachment(") || !msgClient.includes("MessagesClient::saveAttachment(") || !msgClient.includes("MessagesClient::revealAttachment("))
            missing.push("messages/src/client.cpp missing incoming attachment download/save/reveal");
        if (!readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8").includes("id: msgAttMenu"))
            missing.push("messages/qml/MessagesWindow.qml missing msgAttMenu attachment context menu");

        // 3. R2673 & R2674: 100% file-accepting native apps support DropArea
        for (const rel of [
            "mail/qml/ComposeSheet.qml",
            "mail/qml/MailWindow.qml",
            "calendar/qml/CalendarWindow.qml",
            "reminders/qml/RemindersWindow.qml",
            "preview-app/qml/PreviewWindow.qml",
            "disk-utility/qml/DiskUtilityWindow.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("DropArea"))
                missing.push(`${rel} missing DropArea`);
        }

        // 4. R2675: Final 10-file C++ regular-file FIFO sweep
        for (const rel of [
            "settings/src/preferences.cpp",
            "files/src/app.cpp",
            "files/src/index.cpp",
            "files/src/places.cpp",
            "files/src/tags.cpp",
            "music/src/app.cpp",
            "music/src/library.cpp",
            "mail/src/app.cpp",
            "mail/src/store.cpp",
            "fontbook/src/library.cpp",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes(".isFile()"))
                missing.push(`${rel} missing regular-file isFile() guard`);
        }

        // 5. R2676: iCloud bounded regular reads, Base64 photo filenameEnc, stale .vcf pruning & RFC 5545 escaping
        const icloudPy = readFileSync(join(ROOT, "icloud/ambrosia-icloud"), "utf8");
        for (const sym of ["def _read_regular_text(", "def _decode_cloudkit_filename(", "def _escape_ics_text(", "def _format_reminder_due(", "stale.unlink(missing_ok=True)"]) {
            if (!icloudPy.includes(sym))
                missing.push(`icloud/ambrosia-icloud missing ${sym}`);
        }

        // 6. R2677: Fire & Night Background Sounds + FIFO/symlink-safe NC ICS readers & case-insensitive nc_calendar.mjs
        const bgPy = readFileSync(join(ROOT, "shell/bg_sounds.py"), "utf8");
        if (!bgPy.includes('elif name == "fire":') || !bgPy.includes('elif name == "night":'))
            missing.push("shell/bg_sounds.py missing Fire/Night sound profiles");
        for (const rel of ["settings/qml/AccessibilityOptionsPage.qml", "shell/StatusPopover.qml", "shell/MenuBar.qml"]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes('"Fire"') || !txt.includes('"Night"'))
                missing.push(`${rel} missing Fire/Night Background Sounds choices`);
        }
        const ncQml = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        if (!ncQml.includes('head -c 4194304 -- "$f"') || !ncQml.includes('os.path.dirname(realp) != rdir'))
            missing.push("shell/NotificationCenter.qml missing bounded FIFO-safe ICS readers or reminders dir guard");
        if (!readFileSync(join(ROOT, "shell/nc_calendar.mjs"), "utf8").includes('if (!hasPercent) updated.push("PERCENT-COMPLETE:100")'))
            missing.push("shell/nc_calendar.mjs missing PERCENT-COMPLETE:100 insertion");
        if (!readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8").includes("noto-fonts-emoji python)"))
            missing.push("packaging/PKGBUILD missing explicit python dep in ambrosia-shell");

        // 7. R2679: Universal field-aware Edit menus across Font Book, Activity Monitor, Disk Utility & Calculator (15/15 apps)
        for (const rel of [
            "fontbook/qml/FontBookWindow.qml",
            "activity-monitor/qml/MonitorWindow.qml",
            "disk-utility/qml/DiskUtilityWindow.qml",
            "calculator/qml/CalculatorWindow.qml",
        ]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes("function activeTextField()") || !txt.includes("function isSecretField("))
                missing.push(`${rel} missing activeTextField/isSecretField helpers`);
        }
        for (const rel of [
            "fontbook/qml/MenuBar.qml",
            "activity-monitor/qml/MenuBar.qml",
            "disk-utility/qml/MenuBar.qml",
            "calculator/qml/MenuBar.qml",
        ]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            const hasUndo = /text:\s*(?:qsTr\()?"Undo"/.test(txt) || (txt.includes('"Undo ') && /:\s*(?:qsTr\()?"Undo"/.test(txt));
            const hasCut = /text:\s*(?:qsTr\()?"Cut"/.test(txt);
            if (!txt.includes("id: editMenu") || !hasUndo || !hasCut)
                missing.push(`${rel} missing field-aware Edit menu`);
        }

        expect(missing).toEqual([]);
    });

    test("95. R2681–R2689 OS-wide password-safe Edit menus & text-field-safe shortcuts, unified Shell Session & speechRate, Kit panel hardening, 100% QImageReader bomb sweep, shared kit/reveal.h & & mnemonic escaping", () => {
        const missing: string[] = [];

        // 1. R2681: Password-safe Cut/Copy across all 9 MenuBar.qml files + field-aware Edit in Settings/Files/Preview
        for (const rel of [
            "settings/qml/MenuBar.qml",
            "files/qml/MenuBar.qml",
            "preview-app/qml/MenuBar.qml",
            "mail/qml/MenuBar.qml",
            "messages/qml/MenuBar.qml",
            "music/qml/MenuBar.qml",
            "calendar/qml/MenuBar.qml",
            "reminders/qml/MenuBar.qml",
            "photos/qml/MenuBar.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("PasswordEchoOnEdit"))
                missing.push(`${rel} missing PasswordEchoOnEdit secret field guard`);
        }
        if (!readFileSync(join(ROOT, "settings/qml/MenuBar.qml"), "utf8").includes('.replace(/&/g, "&&")'))
            missing.push("settings/qml/MenuBar.qml missing & mnemonic escaping");

        // 2. R2682: Window-level Edit Shortcut gates when text fields have focus
        if (!readFileSync(join(ROOT, "preview-app/qml/PreviewWindow.qml"), "utf8").includes("anyFieldFocused"))
            missing.push("preview-app/qml/PreviewWindow.qml missing anyFieldFocused shortcut guard");
        for (const rel of [
            "calendar/qml/Shortcuts.qml",
            "reminders/qml/Shortcuts.qml",
            "photos/qml/Shortcuts.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("!keys.inField"))
                missing.push(`${rel} missing !keys.inField shortcut guard`);
        }

        // 3. R2683 & R2689: Unified Shell Session helpers, speechRate sync, Spotlight speak/spk & Services polish
        const sessQml = readFileSync(join(ROOT, "shell/Session.qml"), "utf8");
        for (const sym of [
            "function pickScreenColor()",
            "function emptyTrash(",
            "gio trash --empty",
            "function speechParams()",
            "function speak(",
            "function speakClipboard()",
            "function stopSpeaking()",
        ]) {
            if (!sessQml.includes(sym))
                missing.push(`shell/Session.qml missing ${sym}`);
        }
        const settingsQml = readFileSync(join(ROOT, "shell/Settings.qml"), "utf8");
        if (!settingsQml.includes("property alias speechRate:") || !settingsQml.includes('"speechRate"'))
            missing.push("shell/Settings.qml missing speechRate sync");
        const menuQml = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        for (const sym of [
            'ambrosia-notes -- "$out"',
            "Session.speakClipboard()",
            "Session.stopSpeaking()",
            "Object.prototype.hasOwnProperty.call(tips, who)",
        ]) {
            if (!menuQml.includes(sym))
                missing.push(`shell/MenuBar.qml missing ${sym}`);
        }
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        if (!searchQml.includes('quickKey: "spk"') || !searchQml.includes("Session.speak(phrase)"))
            missing.push("shell/Search.qml missing spk quickKey or instant speak action");

        // 4. R2684: Kit panel hardening + ZERO raw invisible U+200B repo-wide across all QML/MJS/JS
        const savePanel = readFileSync(join(ROOT, "kit/SavePanel.qml"), "utf8");
        if (!savePanel.includes("Object.assign(Object.create(null)") || !savePanel.includes("PasswordEchoOnEdit"))
            missing.push("kit/SavePanel.qml missing prototype-safe lookup or PasswordEchoOnEdit guard");
        if (!readFileSync(join(ROOT, "kit/DocumentTitlebarPopover.qml"), "utf8").includes("canUndo"))
            missing.push("kit/DocumentTitlebarPopover.qml missing Undo/Redo menu items");
        const zwspRoots = [
            "shell", "kit", "settings", "files", "notes", "textedit", "preview-app", "photos",
            "calendar", "reminders", "calculator", "mail", "messages", "music", "fontbook",
            "disk-utility", "activity-monitor", "session", "style",
        ];
        const scanZwsp = (dir: string) => {
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, ent.name);
                if (ent.isDirectory()) { scanZwsp(full); continue; }
                if (!/\.(qml|mjs|js)$/.test(ent.name)) continue;
                if (readFileSync(full, "utf8").includes("\u200b"))
                    missing.push(`${relative(ROOT, full)} contains raw invisible U+200B`);
            }
        };
        for (const r of zwspRoots) scanZwsp(join(ROOT, r));

        // 5. R2685: 100% QImageReader decompression-bomb & FIFO protection
        for (const rel of [
            "files/src/fileops.cpp",
            "photos/src/app.cpp",
            "photos/src/library.cpp",
            "preview-app/src/app.cpp",
        ]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes("32768") || !txt.includes(".isFile()"))
                missing.push(`${rel} missing QImageReader dimension cap or isFile() FIFO guard`);
        }

        // 6. R2686 & R2687: Files --select ShowItems handoff + shared kit/reveal.h across all 10 apps & Settings
        const filesMain = readFileSync(join(ROOT, "files/src/main.cpp"), "utf8");
        if (!filesMain.includes('QStringLiteral("ShowItems")') || !filesMain.includes("QDir(dirPath).filePath(options.select)"))
            missing.push("files/src/main.cpp missing --select ShowItems single-instance handoff");
        const revealH = readFileSync(join(ROOT, "kit/reveal.h"), "utf8");
        if (!revealH.includes("inline void kitRevealInFiles(") || !revealH.includes('QStringLiteral("org.ambrosia.files")'))
            missing.push("kit/reveal.h missing kitRevealInFiles preferring org.ambrosia.files");
        for (const rel of [
            "activity-monitor/src/app.cpp",
            "disk-utility/src/app.cpp",
            "fontbook/src/app.cpp",
            "mail/src/app.cpp",
            "messages/src/client.cpp",
            "music/src/app.cpp",
            "photos/src/app.cpp",
            "preview-app/src/app.cpp",
            "settings/src/storage.cpp",
            "textedit/src/app.cpp",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("kitRevealInFiles("))
                missing.push(`${rel} missing kitRevealInFiles() unification`);
        }

        // 7. R2688: Repo-wide Platform.MenuItem & mnemonic escaping
        const infoQml = readFileSync(join(ROOT, "files/qml/InfoWindow.qml"), "utf8");
        if (!/text:\s*(?:qsTr\()?"Read && Write"\)?/.test(infoQml))
            missing.push('files/qml/InfoWindow.qml missing escaped "Read && Write"');
        for (const rel of [
            "reminders/qml/ListPane.qml",
            "reminders/qml/MenuBar.qml",
            "kit/PageSetupPanel.qml",
            "kit/FindReplacePanel.qml",
            "activity-monitor/qml/MenuBar.qml",
            "activity-monitor/qml/Table.qml",
            "calendar/qml/Sidebar.qml",
            "files/qml/CompressOptionsSheet.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes('.replace(/&/g, "&&")'))
                missing.push(`${rel} missing & -> && Platform.MenuItem escaping`);
        }

        expect(missing).toEqual([]);
    });

    test("96. R2691–R2699 100% field-aware Notes/TextEdit Edit menus, Shell -- CLI guards, Calendar/Settings --pane handoff, 16/16 single-instance Calculator D-Bus, .desktop Actions, LockScreen/SDDM/Apps PlainText & CSPRNG Spotlight passwords", () => {
        const missing: string[] = [];

        // 1. R2691: Field-aware & readOnly/PasswordEchoOnEdit-safe Edit menus across Notes, TextEdit, Calendar, Photos & Reminders
        for (const rel of ["notes/qml/MenuBar.qml", "textedit/qml/MenuBar.qml"]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes("id: editMenu") || !txt.includes("PasswordEchoOnEdit") || !txt.includes("f !== bar.edit"))
                missing.push(`${rel} missing non-body field-aware / PasswordEchoOnEdit Edit menu`);
        }
        for (const rel of ["calendar/qml/MenuBar.qml", "photos/qml/MenuBar.qml", "reminders/qml/MenuBar.qml"]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes("!bar.field.readOnly && Boolean(bar.field.canPaste)"))
                missing.push(`${rel} missing readOnly/canPaste guard on Edit Paste`);
        }

        // 2. R2692: Shell -- CLI option-injection guards, regular-file guards & 32-folder Dock cap
        if (!readFileSync(join(ROOT, "shell/FileKinds.qml"), "utf8").includes('Session.run(["ambrosia-preview", "--", path])'))
            missing.push("shell/FileKinds.qml missing -- CLI guard");
        if (!readFileSync(join(ROOT, "shell/Screenshot.qml"), "utf8").includes('Session.run(["ambrosia-preview", "--markup", "--", screenshot.file])'))
            missing.push("shell/Screenshot.qml missing -- CLI guard");
        if (!readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8").includes('Session.run(["ambrosia-notes", "--", nRow.modelData.path])'))
            missing.push("shell/NotificationCenter.qml missing -- CLI guard on ambrosia-notes");
        if (!readFileSync(join(ROOT, "shell/Stack.qml"), "utf8").includes('Session.run(["ambrosia-preview", "--markup", "--", p])'))
            missing.push("shell/Stack.qml missing -- CLI guard on ambrosia-preview");
        const deskQml = readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8");
        if (!deskQml.includes('Session.run(["ambrosia-preview", "--markup", "--", one])') || !deskQml.includes("cur.length < 32"))
            missing.push("shell/DesktopIcons.qml missing -- CLI guard or 32-folder Dock cap");

        // 3. R2693: Calendar -> System Settings --pane handoff, valid appleaccount pane ID, positional fallback & kit/share.h --
        if (!readFileSync(join(ROOT, "calendar/src/app.cpp"), "utf8").includes('QStringList{QStringLiteral("--pane"), clean}'))
            missing.push("calendar/src/app.cpp missing --pane handoff in openSettings()");
        const calWin = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
        if (calWin.includes('openSettings("internetaccounts")') || !calWin.includes('openSettings("appleaccount")'))
            missing.push("calendar/qml/CalendarWindow.qml still references invalid internetaccounts pane ID");
        if (!readFileSync(join(ROOT, "settings/src/main.cpp"), "utf8").includes('parser.addPositionalArgument(QStringLiteral("pane")'))
            missing.push("settings/src/main.cpp missing positional pane argument fallback");
        if (!readFileSync(join(ROOT, "kit/share.h"), "utf8").includes('args << QStringLiteral("--") << mailto.toString()'))
            missing.push("kit/share.h missing -- guard before mailto argument");

        // 4. R2694: 16/16 single-instance D-Bus apps (Calculator org.ambrosia.calculator) + Mail/Music writableLocation fallbacks
        const calcMain = readFileSync(join(ROOT, "calculator/src/main.cpp"), "utf8");
        if (!calcMain.includes('registerService(QStringLiteral("org.ambrosia.calculator"))') || !calcMain.includes('QStringLiteral("org.ambrosia.Calculator")'))
            missing.push("calculator/src/main.cpp missing single-instance org.ambrosia.calculator D-Bus handoff");
        if (!readFileSync(join(ROOT, "calculator/src/app.cpp"), "utf8").includes("void App::Show(const QString &token)"))
            missing.push("calculator/src/app.cpp missing App::Show(token) activation");
        if (!readFileSync(join(ROOT, "mail/src/main.cpp"), "utf8").includes('QDir::homePath() + QStringLiteral("/.local/share/ambrosia-mail")'))
            missing.push("mail/src/main.cpp missing writableLocation fallback");
        if (!readFileSync(join(ROOT, "music/src/main.cpp"), "utf8").includes('QDir::homePath() + QStringLiteral("/Music")'))
            missing.push("music/src/main.cpp missing writableLocation fallback");

        // 5. R2695: Enriched .desktop entries with Actions / Keywords / StartupNotify / Photos MimeType
        for (const [rel, marker] of [
            ["calculator/org.ambrosia.calculator.desktop", "scientific;programmer;"],
            ["calendar/org.ambrosia.calendar.desktop", "[Desktop Action new-event]"],
            ["mail/org.ambrosia.mail.desktop", "[Desktop Action new-message]"],
            ["messages/org.ambrosia.messages.desktop", "StartupNotify=true"],
            ["music/org.ambrosia.music.desktop", "Keywords=music;audio;"],
            ["notes/org.ambrosia.notes.desktop", "[Desktop Action quick-note]"],
            ["photos/org.ambrosia.photos.desktop", "MimeType=image/png;"],
            ["preview-app/org.ambrosia.preview.desktop", "[Desktop Action shot-region]"],
            ["reminders/org.ambrosia.reminders.desktop", "[Desktop Action new-reminder]"],
            ["textedit/org.ambrosia.textedit.desktop", "[Desktop Action new-document]"],
        ] as const) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes(marker))
                missing.push(`${rel} missing ${marker}`);
        }

        // 6. R2696–R2698: LockScreen, SDDM Login, Settings AppleAccount & mounted Apps Text.PlainText hardening
        for (const rel of [
            "session/plasma-shell/org.ambrosia.desktop/contents/lockscreen/LockScreen.qml",
            "packaging/sddm-theme/Main.qml",
            "settings/qml/AppleAccountPage.qml",
            "settings/qml/Sidebar.qml",
            "files/qml/TabOverview.qml",
            "disk-utility/qml/PartitionSheet.qml",
            "disk-utility/qml/RestoreSheet.qml",
            "preview-app/qml/MarkupLayer.qml",
            "textedit/qml/StylesSheet.qml",
            "mail/qml/NewMailboxSheet.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("textFormat: Text.PlainText"))
                missing.push(`${rel} missing textFormat: Text.PlainText hardening`);
        }

        // 7. R2699: CSPRNG /dev/urandom unbiased Spotlight passwords & UUID v4 + ClipboardHistory.ignoreOnce
        const scMjs = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        if (!scMjs.includes("sensitive: true") || !scMjs.includes("prefs?.entropyHex") || !scMjs.includes("nextUnbiased"))
            missing.push("shell/search_convert.mjs missing CSPRNG unbiased password/UUID generator");
        if (!readFileSync(join(ROOT, "shell/ClipboardHistory.qml"), "utf8").includes("function ignoreOnce("))
            missing.push("shell/ClipboardHistory.qml missing ignoreOnce() secret suppression");
        const srchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        if (!srchQml.includes("/dev/urandom") || !srchQml.includes("ClipboardHistory.ignoreOnce("))
            missing.push("shell/Search.qml missing /dev/urandom entropy reader or ClipboardHistory.ignoreOnce()");

        expect(missing).toEqual([]);
    });

    test("97. R2701–R2709 bounded async image decoding, MPRIS art scheme allowlists, QDirIterator NoSymLinks/caps, atomic copies & symlink-safe cleanup, Preview/Messages/Music context menus & Kit/Decoration/Style hardening", () => {
        const missing: string[] = [];

        // 1. R2701–R2702: Bounded async image decoding & MPRIS trackArtUrl scheme allowlists
        for (const rel of [
            "notes/qml/AttachmentsBrowser.qml",
            "photos/qml/AdjustDateTimeSheet.qml",
            "music/qml/PlayerBar.qml",
            "music/qml/MusicWindow.qml",
            "photos/qml/DuplicatesView.qml",
            "photos/qml/ViewerFilmstrip.qml",
            "photos/qml/ExportSlideshowSheet.qml",
            "preview-app/qml/PreviewWindow.qml",
        ]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes("sourceSize:"))
                missing.push(`${rel} missing bounded sourceSize on user image/artwork`);
        }
        for (const rel of [
            "shell/ControlCenter.qml",
            "shell/StatusPopover.qml",
            "shell/NotificationCenter.qml",
        ]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes("/^(?:https?|file):\\/\\//i.test("))
                missing.push(`${rel} missing MPRIS trackArtUrl scheme allowlist`);
        }

        // 2. R2703: Hardened QDirIterator NoSymLinks, isFile() FIFO guards & entry caps
        for (const rel of [
            "music/src/library.cpp",
            "photos/src/library.cpp",
            "settings/src/displays.cpp",
        ]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes("QDir::NoSymLinks"))
                missing.push(`${rel} missing QDir::NoSymLinks on recursive directory walk`);
        }

        // 3. R2704: Symlink-safe __MACOSX cleanup, atomic LoginItems, UUID cross-FS relocate & kit/printing isFile/--
        if (!readFileSync(join(ROOT, "files/src/expand.cpp"), "utf8").includes("if (macMetaInfo.isSymLink())"))
            missing.push("files/src/expand.cpp missing symlink-safe __MACOSX cleanup guard");
        if (!readFileSync(join(ROOT, "settings/src/loginitems.cpp"), "utf8").includes("QSaveFile out(target)"))
            missing.push("settings/src/loginitems.cpp missing atomic QSaveFile desktop entry write");
        for (const rel of ["textedit/src/app.cpp", "preview-app/src/app.cpp"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("QUuid::createUuid()"))
                missing.push(`${rel} missing atomic UUID-staged cross-FS relocate fallback`);
        }
        if (!readFileSync(join(ROOT, "kit/printing.cpp"), "utf8").includes("QFileInfo(sendPath).isFile()"))
            missing.push("kit/printing.cpp missing regular-file guard before PDF read");

        // 4. R2705–R2706: Preview ImageView/PdfView & Messages Look Up / Search / Speech / Undo / Redo context menus
        const imgView = readFileSync(join(ROOT, "preview-app/qml/ImageView.qml"), "utf8");
        if (!/text:\s*(?:qsTr\()?"Set Desktop Picture"\)?/.test(imgView) || !/text:\s*(?:qsTr\()?"Show in Files"\)?/.test(imgView) || !/text:\s*(?:qsTr\()?"Slideshow"\)?/.test(imgView))
            missing.push("preview-app/qml/ImageView.qml missing Slideshow / Set Desktop Picture / Show in Files context items");
        const pdfView = readFileSync(join(ROOT, "preview-app/qml/PdfView.qml"), "utf8");
        if (!/text:\s*(?:qsTr\()?"Show in Files"\)?/.test(pdfView) || !/text:\s*(?:qsTr\()?"Slideshow"\)?/.test(pdfView))
            missing.push("preview-app/qml/PdfView.qml missing Slideshow / Show in Files context items");
        const msgWin = readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8");
        if (!/text:\s*(?:qsTr\()?"Search with DuckDuckGo"\)?/.test(msgWin) || !msgWin.includes("https://en.wiktionary.org/wiki/") || !msgWin.includes("App.speak("))
            missing.push("messages/qml/MessagesWindow.qml missing Look Up / Search / Speech context items");

        // 5. R2707–R2708: Kit Spelling/Typing/Placing/Highlight + Decoration & Style C++ hardening
        const spellCpp = readFileSync(join(ROOT, "kit/spelling.cpp"), "utf8");
        if (!spellCpp.includes("disconnect(m_document->documentLayout(), nullptr, &m_place, nullptr)") || !spellCpp.includes("kMaxScanChars"))
            missing.push("kit/spelling.cpp missing layout &m_place disconnect fix or kMaxScanChars cap");
        const typingH = readFileSync(join(ROOT, "kit/typing.h"), "utf8");
        if (!typingH.includes('edit->property("readOnly").toBool()') || !typingH.includes("fi.isFile()"))
            missing.push("kit/typing.h missing readOnly or fi.isFile() FIFO guards");
        const placingH = readFileSync(join(ROOT, "kit/placing.h"), "utf8");
        if (!placingH.includes("O_NOFOLLOW") || !placingH.includes("QFileInfo(fp).isFile()"))
            missing.push("kit/placing.h missing O_NOFOLLOW or isFile() guard");
        if (!readFileSync(join(ROOT, "kit/highlight.h"), "utf8").includes("QFileInfo(path).isFile()"))
            missing.push("kit/highlight.h missing isFile() FIFO guard in kitAmbrosiaSettings");
        if (!readFileSync(join(ROOT, "decoration/src/button.cpp"), "utf8").includes("if (!deco)\n        return;"))
            missing.push("decoration/src/button.cpp missing null deco guard in queued zoomOrFill");
        if (!readFileSync(join(ROOT, "decoration/src/decoration.cpp"), "utf8").includes("!info.exists() || !info.isFile()"))
            missing.push("decoration/src/decoration.cpp missing isFile() guard in readA11yFlags");
        const styleCpp = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        if (!styleCpp.includes("if (fi.exists() && fi.isFile()") || !styleCpp.includes("if (!window)\n            return;"))
            missing.push("style/src/style.cpp missing isFile() or Glass::watch null guard");

        // 6. R2709: Music Cmd+L albumKey fix, Go to Album/Artist & flagship context menu menusOpen tracking
        const musWin = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        if (!musWin.includes("function goToTrackAlbum(") || !musWin.includes("function goToTrackArtist(") || !/text:\s*(?:qsTr\()?"Go to Album"\)?/.test(musWin))
            missing.push("music/qml/MusicWindow.qml missing goToTrackAlbum/goToTrackArtist or Go to Album menu item");
        for (const rel of [
            "music/qml/MusicWindow.qml",
            "photos/qml/PhotosWindow.qml",
            "textedit/qml/EditorWindow.qml",
            "calculator/qml/CalculatorWindow.qml",
            "reminders/qml/ListPane.qml",
        ]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes("menusOpen += 1"))
                missing.push(`${rel} missing menusOpen += 1 active-chrome tracking on context menu`);
        }

        expect(missing).toEqual([]);
    });

    test("98. R2711–R2719 sidebar/pane/inspector menusOpen parity, Dock/QuickLook/MenuBar/StatusPopover polish, Settings & App password clearing, zero hardcoded personal names/hosts & Files PathBar/QuickActions/PreviewDetails/TagField polish", () => {
        const missing: string[] = [];

        // 1. R2711 & R2719: Sidebar, pane, toolbar & auxiliary Inspector/Monitor windows menusOpen tracking
        for (const rel of [
            "calendar/qml/Sidebar.qml",
            "disk-utility/qml/Sidebar.qml",
            "disk-utility/qml/DiskPage.qml",
            "disk-utility/qml/Toolbar.qml",
            "notes/qml/Sidebar.qml",
            "notes/qml/NoteList.qml",
            "notes/qml/NoteGallery.qml",
            "notes/qml/Toolbar.qml",
            "photos/qml/Sidebar.qml",
            "reminders/qml/Sidebar.qml",
            "reminders/qml/ColumnsPane.qml",
            "fontbook/qml/Sidebar.qml",
            "fontbook/qml/FontBookWindow.qml",
            "files/qml/QuickLook.qml",
            "files/qml/InfoWindow.qml",
            "files/qml/PreviewDetails.qml",
            "photos/qml/InfoWindow.qml",
            "preview-app/qml/InspectorWindow.qml",
            "disk-utility/qml/InfoWindow.qml",
            "activity-monitor/qml/InspectorWindow.qml",
            "activity-monitor/qml/CpuHistoryWindow.qml",
            "activity-monitor/qml/CpuUsageWindow.qml",
            "activity-monitor/qml/GpuHistoryWindow.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("menusOpen += 1"))
                missing.push(`${rel} missing menusOpen += 1 Wayland active-chrome tracking`);
        }

        // 2. R2712–R2714: Dock Relaunch race fix, Music MPRIS priority, QuickLook Set Desktop Picture, volumeFeedback routing & null-safe Shell services
        const dockQml = readFileSync(join(ROOT, "shell/Dock.qml"), "utf8");
        if (!dockQml.includes("cur.length < 32") || !dockQml.includes("sleep 0.35 && exec ambrosia-files") || !dockQml.includes('["ambrosia-mail", "--", "mailto:"]'))
            missing.push("shell/Dock.qml missing 32-folder cap, Relaunch delay, or -- mailto guard");
        if (!/text:\s*(?:qsTr\()?"Set Desktop Picture"\)?/.test(readFileSync(join(ROOT, "files/qml/QuickLook.qml"), "utf8")))
            missing.push("files/qml/QuickLook.qml missing Set Desktop Picture context item");
        const mbQml = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        if (mbQml.includes('if (Settings.uiSoundEffects) Session.sound("audio-volume-change")') || !mbQml.includes('ambrosia-mail -- "mailto:?body=$enc"'))
            missing.push("shell/MenuBar.qml regressed uiSoundEffects volume gate or missing -- mailto guard");
        const spQml = readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8");
        if (spQml.includes("Settings.uiSoundEffects") || !spQml.includes("Pipewire.nodes?.values ?? []"))
            missing.push("shell/StatusPopover.qml regressed uiSoundEffects volume gate or missing Pipewire null guard");
        if (!readFileSync(join(ROOT, "shell/Search.qml"), "utf8").includes('["ambrosia-mail", "--", "mailto:"]'))
            missing.push("shell/Search.qml missing -- mailto guard");
        if (!readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8").includes('["ambrosia-mail", "--", "mailto:"]'))
            missing.push("shell/NotificationCenter.qml missing -- mailto guard");

        // 3. R2715–R2716: Settings & mounted App password clearing on hide + zero hardcoded personal names/hostnames in shipped UI
        const aaQml = readFileSync(join(ROOT, "settings/qml/AppleAccountPage.qml"), "utf8");
        if (!aaQml.includes('appPasswordField.text = ""') || !aaQml.includes('webPasswordField.text = ""') || aaQml.includes("Justin Lee"))
            missing.push("settings/qml/AppleAccountPage.qml missing password wipe on close or regressed hardcoded name");
        if (!readFileSync(join(ROOT, "settings/qml/PasswordPage.qml"), "utf8").includes("if (!open) {\n                oldField.text = \"\";"))
            missing.push("settings/qml/PasswordPage.qml missing password wipe on sheet close");
        if (!readFileSync(join(ROOT, "settings/qml/UsersPage.qml"), "utf8").includes("if (!open) {\n                passwordField.text = \"\";"))
            missing.push("settings/qml/UsersPage.qml missing password wipe on sheet close");
        if (!readFileSync(join(ROOT, "settings/qml/NameField.qml"), "utf8").includes("PasswordEchoOnEdit"))
            missing.push("settings/qml/NameField.qml missing PasswordEchoOnEdit accessibility check");
        if (!readFileSync(join(ROOT, "notes/qml/LockedNoteView.qml"), "utf8").includes("if (!visible) {\n            pw.text = \"\";"))
            missing.push("notes/qml/LockedNoteView.qml missing password wipe on hide");
        if (!readFileSync(join(ROOT, "preview-app/qml/PreviewWindow.qml"), "utf8").includes("if (!visible) {\n                        password.text = \"\";"))
            missing.push("preview-app/qml/PreviewWindow.qml missing PDF password wipe on hide");
        for (const rel of ["files/qml/ArchiveEncryptSheet.qml", "files/qml/ArchivePasswordSheet.qml"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes('onVisibleChanged: if (!visible) { password = ""; pwdInput.text = ""; }'))
                missing.push(`${rel} missing password wipe on hide`);
        }
        const msgConnect = readFileSync(join(ROOT, "messages/qml/ConnectSheet.qml"), "utf8");
        const msgClient = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        if (/\bcharizard\b/i.test(msgConnect) || /\bcharizard\b/i.test(msgClient))
            missing.push("Messages shipped UI regressed hardcoded personal hostname");

        // 4. R2717–R2718: Files PathBar file-crumb drop guard, QuickActions FKA, PreviewDetails Copy menu & TagField comma/token menu
        if (!readFileSync(join(ROOT, "files/qml/PathBar.qml"), "utf8").includes("crumb.modelData.item !== true"))
            missing.push("files/qml/PathBar.qml missing item !== true drop guard on search file crumbs");
        if (!readFileSync(join(ROOT, "files/qml/QuickActions.qml"), "utf8").includes("activeFocusOnTab: works"))
            missing.push("files/qml/QuickActions.qml missing Full Keyboard Access focus support");
        if (!readFileSync(join(ROOT, "files/qml/PreviewDetails.qml"), "utf8").includes("id: metaMenu"))
            missing.push("files/qml/PreviewDetails.qml missing right-click metadata Copy context menu");
        const tagQml = readFileSync(join(ROOT, "files/qml/TagField.qml"), "utf8");
        if (!tagQml.includes("id: tokenMenu") || !tagQml.includes("function commitTyped("))
            missing.push("files/qml/TagField.qml missing token Remove/Copy menu or comma-delimited tag commit");

        expect(missing).toEqual([]);
    });

    test("R2721–R2729: Mail/Messages/Kit/Notes/FontBook/Calendar/Reminders menusOpen, Spotlight exact LCM/ReDoS/caps, Shell Emoji/Desktop/Screenshot/Stage/NC/Calc/Photos/Preview/Music/TextEdit/DiskUtility/Monitor polish (Test 99)", () => {
        const missing: string[] = [];

        // 1. R2721: Mail & Messages context menus + menusOpen
        const composeQml = readFileSync(join(ROOT, "mail/qml/ComposeSheet.qml"), "utf8");
        if (!composeQml.includes("Search with DuckDuckGo") || !composeQml.includes("hostWindow.menusOpen"))
            missing.push("mail/qml/ComposeSheet.qml missing Search with DuckDuckGo or hostWindow.menusOpen");
        for (const rel of ["mail/qml/Sidebar.qml", "mail/qml/MailWindow.qml", "messages/qml/MessagesWindow.qml"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("menusOpen"))
                missing.push(`${rel} missing menusOpen tracking`);
        }

        // 2. R2722: Spotlight exact V4-safe LCM, ReDoS-free duration parser & paste length caps
        const scMjs = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        if (!scMjs.includes("const mulDec =") || !scMjs.includes("const modDec =") || !scMjs.includes("const parseDurLinear =") || !scMjs.includes("s.length > 8192"))
            missing.push("shell/search_convert.mjs missing V4-safe exact LCM, linear duration parser, or 8192 paste cap");

        // 3. R2723: Shell EmojiPicker, DesktopIcons & Screenshot fixes
        const emojiQml = readFileSync(join(ROOT, "shell/EmojiPicker.qml"), "utf8");
        if (!emojiQml.includes("toneCapableMap") || !emojiQml.includes("property int toneIndex:") || !emojiQml.includes("cursorPosition < text.length"))
            missing.push("shell/EmojiPicker.qml missing VS16-safe toneCapableMap, toneIndex keyboard nav, or forward-delete");
        const deskQml = readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8");
        if (!deskQml.includes("if (alt) { chosen = []; event.accepted = true; return; }") || !deskQml.includes('one.startsWith("stack://")'))
            missing.push("shell/DesktopIcons.qml missing ⌥⌘A deselect fix or stack:// keyboard guards");
        if (!readFileSync(join(ROOT, "shell/Screenshot.qml"), "utf8").includes('[ "$src" = "$dst" ] && exit 0'))
            missing.push("shell/Screenshot.qml missing same-directory moveShot guard");

        // 4. R2724: Photos Viewer/EditPanel, Preview PdfView, Calendar EventCard & Reminders InfoCard
        if (!readFileSync(join(ROOT, "photos/qml/Viewer.qml"), "utf8").includes("editPanel.visible && pt.position.x >= editPanel.x"))
            missing.push("photos/qml/Viewer.qml missing EditPanel double-click/right-click guard");
        const editPanelQml = readFileSync(join(ROOT, "photos/qml/EditPanel.qml"), "utf8");
        if (!editPanelQml.includes("property real defaultVal:") || !editPanelQml.includes("onDoubleClicked: sr.moved(sr.defaultVal)"))
            missing.push("photos/qml/EditPanel.qml missing double-click slider reset");
        const pdfViewQml = readFileSync(join(ROOT, "preview-app/qml/PdfView.qml"), "utf8");
        if (!pdfViewQml.includes('"hl:purple"') || !pdfViewQml.includes(".slice(-50)"))
            missing.push("preview-app/qml/PdfView.qml missing Purple highlight menu item or 50-entry nav history cap");
        for (const rel of ["calendar/qml/EventCard.qml", "reminders/qml/InfoCard.qml"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("card.window.menusOpen++"))
                missing.push(`${rel} missing card.window.menusOpen tracking`);
        }

        // 5. R2725: Music PlayerBar Repeat-1 badge + click-to-album, TextEdit Ruler & FindBar
        const playerBarQml = readFileSync(join(ROOT, "music/qml/PlayerBar.qml"), "utf8");
        if (!playerBarQml.includes("signal goToCurrent()") || !playerBarQml.includes('Library.repeatMode === "one"'))
            missing.push("music/qml/PlayerBar.qml missing goToCurrent signal or Repeat One badge");
        if (!readFileSync(join(ROOT, "textedit/qml/Ruler.qml"), "utf8").includes("Math.min(400, Math.max(0,"))
            missing.push("textedit/qml/Ruler.qml missing zoom division-by-zero clamp");
        for (const rel of ["textedit/qml/FindBar.qml", "notes/qml/FindBar.qml"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("bar.window.menusOpen++"))
                missing.push(`${rel} missing bar.window.menusOpen tracking`);
        }

        // 6. R2726: StageStrip/NC clamps, DesktopViewOptions slider reset, Calculator guards
        const stageQml = readFileSync(join(ROOT, "shell/StageStrip.qml"), "utf8");
        if (!stageQml.includes("strip.screen.height - 260") || !stageQml.includes("textFormat: Text.PlainText"))
            missing.push("shell/StageStrip.qml missing bottom-edge clamp or PlainText appName");
        if (!readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8").includes("screen.height - 260"))
            missing.push("shell/NotificationCenter.qml missing widget menu bottom-edge clamp");
        if (!readFileSync(join(ROOT, "shell/DesktopViewOptions.qml"), "utf8").includes("onDoubleClicked: sl.moved(sl.defaultVal)"))
            missing.push("shell/DesktopViewOptions.qml missing double-click slider reset");
        if (!readFileSync(join(ROOT, "calculator/qml/calc.mjs"), "utf8").includes("raw.length > 256"))
            missing.push("calculator/qml/calc.mjs missing 256-char paste length cap");

        // 7. R2727–R2729: Notes/Calendar/FontBook/DiskUtility/Monitor/Kit polish
        if (!readFileSync(join(ROOT, "notes/qml/NotePane.qml"), "utf8").includes("pane.window.menusOpen += 1"))
            missing.push("notes/qml/NotePane.qml missing pane.window.menusOpen tracking");
        if (!readFileSync(join(ROOT, "notes/qml/NoteWindow.qml"), "utf8").includes("onAboutToShow: win.menusOpen++"))
            missing.push("notes/qml/NoteWindow.qml missing moreMenu menusOpen tracking");
        const weekQml = readFileSync(join(ROOT, "calendar/qml/WeekView.qml"), "utf8");
        if (!weekQml.includes("week.window.openDayMenu(") || !weekQml.includes("App.openUrl(parent.urlText)"))
            missing.push("calendar/qml/WeekView.qml missing all-day right-click or Day panel URL link");
        for (const rel of ["fontbook/qml/TypefacePage.qml", "fontbook/qml/InfoPane.qml", "fontbook/qml/SamplesPane.qml"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes(".window.menusOpen++"))
                missing.push(`${rel} missing menusOpen tracking`);
        }
        if (!readFileSync(join(ROOT, "disk-utility/qml/DiskPage.qml"), "utf8").includes("Math.max(1, inner - Look.barInsetLeft"))
            missing.push("disk-utility/qml/DiskPage.qml missing positive barWidth clamp");
        if (!readFileSync(join(ROOT, "activity-monitor/qml/Table.qml"), "utf8").includes("delete widths[key]"))
            missing.push("activity-monitor/qml/Table.qml missing double-click column width reset");
        if (!readFileSync(join(ROOT, "kit/SavePanel.qml"), "utf8").includes("onAboutToShow: panel.menusOpen++"))
            missing.push("kit/SavePanel.qml missing saveEditMenu menusOpen tracking");
        if (!readFileSync(join(ROOT, "kit/DocumentTitlebarPopover.qml"), "utf8").includes("w.menusOpen !== undefined"))
            missing.push("kit/DocumentTitlebarPopover.qml missing host window menusOpen tracking");
        if (!readFileSync(join(ROOT, "kit/SpellingPanel.qml"), "utf8").includes("visible: wordInput.activeFocus"))
            missing.push("kit/SpellingPanel.qml missing wordInput focus ring");
        if (!readFileSync(join(ROOT, "kit/FindReplacePanel.qml"), "utf8").includes("Boolean(cbInput.canUndo)"))
            missing.push("kit/FindReplacePanel.qml missing Undo/Redo in cbEditMenu");

        expect(missing).toEqual([]);
    });

    test("R2731–R2739: iCloud SSRF/0600, 100% private 0600 stores, universal Search/Settings/Kit/Auth menusOpen & Shell Overlay right-click/ForceQuit/ConfirmDialog/TilePopover hardening (Test 100)", () => {
        const missing: string[] = [];

        // 1. R2731: iCloud sync engine resolve_href SSRF/downgrade blocking, 0600 state & safe_child_path
        const icloudPy = readFileSync(join(ROOT, "icloud/ambrosia-icloud"), "utf8");
        if (!icloudPy.includes("def resolve_href(") || !icloudPy.includes("def safe_child_path(") || !icloudPy.includes("0o600"))
            missing.push("icloud/ambrosia-icloud missing resolve_href, safe_child_path, or 0600 state permissions");

        // 2. R2732–R2734: 100% private user data stores 0600 + Mail mbox cap + Music 16 MiB art cap + Messages header sanitization + Files 32-folder cap
        const mailCpp = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        if (!mailCpp.includes("kMaxMboxMessages = 10000") || !mailCpp.includes("QFileDevice::ReadOwner | QFileDevice::WriteOwner"))
            missing.push("mail/src/store.cpp missing 10k mbox cap or 0600 permissions");
        if (!readFileSync(join(ROOT, "music/src/library.cpp"), "utf8").includes("static QByteArray boundedBytes("))
            missing.push("music/src/library.cpp missing boundedBytes 16 MiB artwork cap");
        for (const rel of [
            "notes/src/store.cpp",
            "calendar/src/store.cpp",
            "reminders/src/store.cpp",
            "photos/src/library.cpp",
            "settings/src/preferences.cpp",
            "files/src/tags.cpp",
            "files/src/app.cpp",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("QFileDevice::ReadOwner | QFileDevice::WriteOwner"))
                missing.push(`${rel} missing 0600 owner-only permissions`);
        }
        const notesStoreCpp = readFileSync(join(ROOT, "notes/src/store.cpp"), "utf8");
        if (!notesStoreCpp.includes("QDir::NoSymLinks") && !notesStoreCpp.includes("AT_SYMLINK_NOFOLLOW"))
            missing.push("notes/src/store.cpp missing symlink folder guard");
        if (!readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8").includes("fname.remove(QLatin1Char('\\r')).remove(QLatin1Char('\\n'))"))
            missing.push("messages/src/client.cpp missing multipart filename CR/LF/quote sanitization");

        // 3. R2735–R2736: Settings DisplaysPage FKA / AboutPage PlainText + 100% Settings & Search field menusOpen
        if (!readFileSync(join(ROOT, "settings/qml/DisplaysPage.qml"), "utf8").includes("Accessible.RadioButton"))
            missing.push("settings/qml/DisplaysPage.qml missing Full Keyboard Access RadioButton");
        if (!readFileSync(join(ROOT, "settings/qml/AboutPage.qml"), "utf8").includes("textFormat: Text.PlainText"))
            missing.push("settings/qml/AboutPage.qml missing PlainText hardware labels");
        for (const rel of [
            "settings/qml/NameField.qml",
            "settings/qml/SearchField.qml",
            "settings/qml/ChooserSheet.qml",
            "files/qml/SearchField.qml",
            "activity-monitor/qml/SearchField.qml",
            "fontbook/qml/SearchField.qml",
            "preview-app/qml/SearchField.qml",
            "calculator/qml/HistorySidebar.qml",
            "calculator/qml/UnitPicker.qml",
            "calendar/qml/Toolbar.qml",
            "notes/qml/Toolbar.qml",
            "photos/qml/Toolbar.qml",
            "reminders/qml/Toolbar.qml",
            "music/qml/MusicWindow.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("menusOpen"))
                missing.push(`${rel} missing Wayland menusOpen tracking`);
        }

        // 4. R2737–R2738: Shared Kit panels & Auth/Lock sheets menusOpen, Cut/Copy fix & password wipe
        for (const rel of [
            "kit/PrintPanel.qml",
            "kit/PageSetupPanel.qml",
            "kit/PrefPopup.qml",
            "kit/AlertWindow.qml",
            "mail/qml/AccountSheet.qml",
            "messages/qml/ConnectSheet.qml",
            "notes/qml/LockSheet.qml",
            "notes/qml/LockedNoteView.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("menusOpen"))
                missing.push(`${rel} missing Wayland menusOpen tracking`);
        }
        if (!readFileSync(join(ROOT, "kit/AlertWindow.qml"), "utf8").includes("!alert.secret || alert.showSecret"))
            missing.push("kit/AlertWindow.qml missing non-secret Cut/Copy fix");

        // 5. R2739: Shell Overlay right-click shields, ForceQuit Relaunch delay/liveRow, ConfirmDialog PlainText & dynamic TilePopover caret
        const fqQml = readFileSync(join(ROOT, "shell/ForceQuit.qml"), "utf8");
        if (!fqQml.includes("sleep 0.35 && exec ambrosia-files") || !fqQml.includes("panel.resolveLiveRow(row.modelData)"))
            missing.push("shell/ForceQuit.qml missing 350ms Files Relaunch delay or liveRow double-click");
        const cdQml = readFileSync(join(ROOT, "shell/ConfirmDialog.qml"), "utf8");
        if (!cdQml.includes("acceptedButtons: Qt.AllButtons") || !cdQml.includes("visible: accountBox.visible"))
            missing.push("shell/ConfirmDialog.qml missing AllButtons click shield or accountBox spacer fix");
        if (!readFileSync(join(ROOT, "shell/TilePopover.qml"), "utf8").includes("Math.min(bodyW - 28.5, request.x - x + 3.0)"))
            missing.push("shell/TilePopover.qml missing dynamic right-edge clamped caretTipX");
        for (const rel of [
            "shell/ControlCenter.qml",
            "shell/DesktopViewOptions.qml",
            "shell/StatusPopover.qml",
            "shell/EmojiPicker.qml",
            "shell/MenuView.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("acceptedButtons: Qt.AllButtons"))
                missing.push(`${rel} missing acceptedButtons: Qt.AllButtons overlay click shield`);
        }

        expect(missing).toEqual([]);
    });

    test("R2741–R2749: Calendar Get Info X-WR-CALDESC/ignoreAlerts, Disk Utility CSPRNG passwords, 100% OS-wide Wayland menusOpen invariant, PlainText XSS & Messages sound routing (Test 101)", () => {
        const missing: string[] = [];

        // 1. R2741: Calendar X-WR-CALDESC & X-AMBROSIA-IGNORE-ALERTS persistence + alert suppression + BulkRename path guard
        const calMjs = readFileSync(join(ROOT, "calendar/qml/calendar.mjs"), "utf8");
        if (!calMjs.includes("X-WR-CALDESC") || !calMjs.includes("X-AMBROSIA-IGNORE-ALERTS") || !calMjs.includes("if (calendar.ignoreAlerts)"))
            missing.push("calendar/qml/calendar.mjs missing X-WR-CALDESC, X-AMBROSIA-IGNORE-ALERTS, or eachAlert suppression");
        if (!readFileSync(join(ROOT, "calendar/qml/CalendarSheet.qml"), "utf8").includes("window.updateCalendar(about, wanted, tint, descriptionText, ignoreAlerts)"))
            missing.push("calendar/qml/CalendarSheet.qml missing descriptionText/ignoreAlerts save");
        if (!readFileSync(join(ROOT, "files/qml/BulkRenameCard.qml"), "utf8").includes('next.indexOf("/") < 0'))
            missing.push("files/qml/BulkRenameCard.qml missing invalid path separator guard");

        // 2. R2742: Disk Utility CSPRNG QRandomGenerator::system() LUKS passwords (zero Math.random()) + password wipes on hide
        if (!readFileSync(join(ROOT, "disk-utility/src/app.cpp"), "utf8").includes("QRandomGenerator::system()"))
            missing.push("disk-utility/src/app.cpp missing QRandomGenerator::system() CSPRNG password generator");
        for (const rel of ["disk-utility/qml/ChangePasswordSheet.qml", "disk-utility/qml/PasswordEntrySheet.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (src.includes("Math.random") || !src.includes("generateStrongPassword") || !src.includes("onVisibleChanged"))
                missing.push(`${rel} regressed Math.random() or missing CSPRNG/onVisibleChanged password wipe`);
        }

        // 3. R2743–R2747: Kit PreferencesWindow menusOpen, Mail/TextEdit LinkSheet scheme guards, Notes AttachmentRenameSheet guard & 100% OS-wide app Platform.Menu menusOpen invariant
        if (!readFileSync(join(ROOT, "kit/PreferencesWindow.qml"), "utf8").includes("property int menusOpen: 0"))
            missing.push("kit/PreferencesWindow.qml missing menusOpen property");
        if (!readFileSync(join(ROOT, "mail/qml/LinkSheet.qml"), "utf8").includes("javascript|vbscript|data|file"))
            missing.push("mail/qml/LinkSheet.qml missing executable URL scheme block");
        if (!readFileSync(join(ROOT, "textedit/qml/LinkSheet.qml"), "utf8").includes("javascript|vbscript|data"))
            missing.push("textedit/qml/LinkSheet.qml missing executable URL scheme block");
        if (!readFileSync(join(ROOT, "notes/qml/AttachmentRenameSheet.qml"), "utf8").includes('replace(/[\\0/\\\\]/g, "-")'))
            missing.push("notes/qml/AttachmentRenameSheet.qml missing path separator sanitization");
        for (const rel of [
            "files/qml/DecryptDiskSheet.qml",
            "files/qml/EncryptDiskSheet.qml",
            "calendar/qml/AuthSheet.qml",
            "calendar/qml/PasswordSheet.qml",
            "calendar/qml/PublishSheet.qml",
            "disk-utility/qml/Sheets.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("onVisibleChanged"))
                missing.push(`${rel} missing onVisibleChanged password wipe`);
        }
        const appDirs = [
            "disk-utility", "fontbook", "mail", "messages", "music", "notes", "photos",
            "preview-app", "textedit", "files", "calendar", "reminders", "activity-monitor", "calculator",
        ];
        for (const appDir of appDirs) {
            const qmlDir = join(ROOT, appDir, "qml");
            for (const name of readdirSync(qmlDir)) {
                if (!name.endsWith(".qml") || name === "MenuBar.qml") continue;
                const src = readFileSync(join(qmlDir, name), "utf8");
                if (src.includes("Platform.Menu {") && !src.includes("menusOpen"))
                    missing.push(`${appDir}/qml/${name} has Platform.Menu without Wayland menusOpen tracking`);
            }
        }

        // 4. R2748: PlainText XSS hardening across mounted Preview/TextEdit/FontBook/Music/Mail/Kit views
        for (const rel of [
            "preview-app/qml/InspectorWindow.qml",
            "preview-app/qml/ProfileCard.qml",
            "textedit/qml/PropertiesPanel.qml",
            "textedit/qml/PanelBar.qml",
            "fontbook/qml/FontFileWindow.qml",
            "fontbook/qml/GridPane.qml",
            "music/qml/EQPresetsSheet.qml",
            "mail/qml/NewMailboxSheet.qml",
            "kit/AlertWindow.qml",
            "kit/PreferencesWindow.qml",
            "kit/SpellingWindow.qml",
            "kit/SubstitutionsWindow.qml",
        ]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("textFormat: Text.PlainText"))
                missing.push(`${rel} missing textFormat: Text.PlainText`);
        }

        // 5. R2749: session/sound optional THEME arg + unified Messages sound routing (zero duplicate send sound)
        if (!readFileSync(join(ROOT, "session/sound"), "utf8").includes("override_theme="))
            missing.push("session/sound missing optional THEME override parameter");
        const msgAppCpp = readFileSync(join(ROOT, "messages/src/app.cpp"), "utf8");
        if (!msgAppCpp.includes("/usr/lib/ambrosia/sound") || msgAppCpp.includes("pw-play"))
            missing.push("messages/src/app.cpp must route sounds through /usr/lib/ambrosia/sound");
        if (readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8").includes("message-sent-email"))
            missing.push("messages/src/client.cpp regressed duplicate unconditional send sound");

        expect(missing).toEqual([]);
    });

    test("R2751–R2759: Mail/Messages real alert sounds & Downloads/Media pickers, Calendar Birthdays/refresh/invitees, Font Book installLocation, Desktop Connected servers & Preview logical page numbers (Test 102)", () => {
        const missing: string[] = [];

        // 1. R2751–R2753: Mail newMailSound + downloadsFolder + Other picker, real 14 alert sounds, Music Media Location folder picker
        const mailAppCpp = readFileSync(join(ROOT, "mail/src/app.cpp"), "utf8");
        if (!mailAppCpp.includes("void App::playNewMailSound") || !mailAppCpp.includes("void App::chooseDownloadsFolder"))
            missing.push("mail/src/app.cpp missing playNewMailSound or chooseDownloadsFolder");
        if (!readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8").includes("App.playNewMailSound(Prefs.newMailSound)"))
            missing.push("mail/qml/MailWindow.qml missing playNewMailSound wiring");
        for (const rel of ["mail/qml/SettingsWindow.qml", "messages/qml/SettingsWindow.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes('"submerge"') || !src.includes('"boop"'))
                missing.push(`${rel} missing real synthesized Ambrosia alert sound themes`);
        }
        if (!readFileSync(join(ROOT, "music/src/app.cpp"), "utf8").includes("void App::chooseMediaFolder"))
            missing.push("music/src/app.cpp missing chooseMediaFolder");
        if (!readFileSync(join(ROOT, "music/qml/SettingsWindow.qml"), "utf8").includes("App.chooseMediaFolder"))
            missing.push("music/qml/SettingsWindow.qml missing chooseMediaFolder wiring");

        // 2. R2754–R2755: Calendar Birthdays ignoreAlerts + default alert, Mail includeRelated, Messages notifyUnknown/Mentions, Music keepVideoOnTop
        if (!readFileSync(join(ROOT, "calendar/qml/BirthdaySheet.qml"), "utf8").includes("signal accepted(bool ignoreAlerts)"))
            missing.push("calendar/qml/BirthdaySheet.qml missing accepted(bool ignoreAlerts) signal");
        if (!readFileSync(join(ROOT, "calendar/qml/Prefs.qml"), "utf8").includes("birthdaysIgnoreAlerts"))
            missing.push("calendar/qml/Prefs.qml missing birthdaysIgnoreAlerts");
        if (!readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8").includes("Prefs.includeRelated"))
            missing.push("mail/qml/MailWindow.qml missing Prefs.includeRelated wiring");
        const msgWinQml = readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8");
        if (!msgWinQml.includes("Prefs.notifyUnknown") || !msgWinQml.includes("Prefs.notifyMentions") || !msgWinQml.includes("!Prefs.screenUnknown"))
            missing.push("messages/qml/MessagesWindow.qml missing screenUnknown/notifyUnknown/notifyMentions gating");
        if (!readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8").includes("Prefs.keepVideoOnTop"))
            missing.push("music/qml/MusicWindow.qml missing Prefs.keepVideoOnTop wiring");

        // 3. R2756: Calendar refreshInterval, Messages openSettings("notifications"), Font Book installLocation
        if (!readFileSync(join(ROOT, "calendar/qml/SettingsWindow.qml"), "utf8").includes("onChosen: (value) => Prefs.refreshInterval = value"))
            missing.push("calendar/qml/SettingsWindow.qml missing refreshInterval persistence");
        if (!readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8").includes("id: subscriptionRefreshTimer"))
            missing.push("calendar/qml/CalendarWindow.qml missing subscriptionRefreshTimer");
        if (!readFileSync(join(ROOT, "messages/src/app.cpp"), "utf8").includes("void App::openSettings")
            || !readFileSync(join(ROOT, "messages/qml/SettingsWindow.qml"), "utf8").includes('App.openSettings("notifications")'))
            missing.push("messages missing openSettings(\"notifications\") wiring");
        if (!readFileSync(join(ROOT, "fontbook/src/library.cpp"), "utf8").includes("/usr/local/share/fonts/ambrosia")
            || !readFileSync(join(ROOT, "fontbook/qml/FontBookWindow.qml"), "utf8").includes("Library.install(files, Prefs.installLocation)"))
            missing.push("fontbook missing installLocation wiring");

        // 4. R2757: Finder Connected servers (desktopServers) mounts & eject on Desktop
        const deskMjs = readFileSync(join(ROOT, "shell/desktop_stacks.mjs"), "utf8");
        if (!deskMjs.includes("desktopServers") || !deskMjs.includes("export function parseNetworkMounts"))
            missing.push("shell/desktop_stacks.mjs missing desktopServers or parseNetworkMounts");
        if (!readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8").includes("Stacks.parseNetworkMounts"))
            missing.push("shell/DesktopIcons.qml missing parseNetworkMounts wiring");

        // 5. R2758: Preview logical page numbers (Prefs.logicalPages)
        const docCpp = readFileSync(join(ROOT, "preview-app/src/document.cpp"), "utf8");
        if (!docCpp.includes("QString Document::pageLabel") || !docCpp.includes("int Document::pageIndexForLabel"))
            missing.push("preview-app/src/document.cpp missing pageLabel or pageIndexForLabel");
        for (const rel of ["preview-app/qml/PreviewWindow.qml", "preview-app/qml/GoCard.qml", "preview-app/qml/Sidebar.qml", "preview-app/qml/ContactSheetView.qml"]) {
            if (!readFileSync(join(ROOT, rel), "utf8").includes("pageLabelFor"))
                missing.push(`${rel} missing pageLabelFor logical page number support`);
        }

        // 6. R2759: Mail compose messageFormat/sameFormatAsOriginal & Calendar showInviteeDeclines
        if (!readFileSync(join(ROOT, "mail/qml/ComposeSheet.qml"), "utf8").includes("property bool plainFormat: Prefs.messageFormat"))
            missing.push("mail/qml/ComposeSheet.qml missing plainFormat/messageFormat support");
        if (!readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8").includes("Prefs.sameFormatAsOriginal"))
            missing.push("mail/qml/MailWindow.qml missing sameFormatAsOriginal wiring");
        if (!readFileSync(join(ROOT, "calendar/qml/EventCard.qml"), "utf8").includes("Prefs.showInviteeDeclines"))
            missing.push("calendar/qml/EventCard.qml missing showInviteeDeclines filter");

        expect(missing).toEqual([]);
    });

    test("R2761–R2769: Files iCloud remove warning & Wayland activation token (16/16 apps), Alert/Confirm empty-secret & Cmd+C, Photos/Notes lock-bypass guards, NC/Spotlight privacy & hidden calendars, Reminders live watch & iCloud locked-notes protection (Test 103)", () => {
        const missing: string[] = [];

        // 1. R2761: Files Prefs.warnRemoveICloud confirmation & PanelAlert FKA
        if (!readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8").includes("function confirmICloudRemoval"))
            missing.push("files/qml/FinderWindow.qml missing confirmICloudRemoval");
        if (!readFileSync(join(ROOT, "files/qml/PanelAlert.qml"), "utf8").includes("event.key === Qt.Key_Tab"))
            missing.push("files/qml/PanelAlert.qml missing FKA Tab focus");

        // 2. R2762: AlertWindow & ConfirmDialog empty-password guards + Overlay Cmd+C copy
        if (!readFileSync(join(ROOT, "kit/AlertWindow.qml"), "utf8").includes("function triggerButton"))
            missing.push("kit/AlertWindow.qml missing triggerButton empty-secret guard");
        if (!readFileSync(join(ROOT, "shell/ConfirmDialog.qml"), "utf8").includes("property bool needsSecret"))
            missing.push("shell/ConfirmDialog.qml missing needsSecret empty-password guard");
        if (!readFileSync(join(ROOT, "shell/Overlay.qml"), "utf8").includes("confirm.copyAlertText()"))
            missing.push("shell/Overlay.qml missing Cmd+C confirm.copyAlertText()");

        // 3. R2763: Permanent 16/16 Wayland XDG_ACTIVATION_TOKEN handoff invariant + Files & kit/reveal.h
        const appMainDirs = [
            "activity-monitor", "calculator", "calendar", "disk-utility", "files", "fontbook",
            "mail", "messages", "music", "notes", "photos", "preview-app", "reminders", "settings", "textedit",
        ];
        for (const dir of appMainDirs) {
            if (!readFileSync(join(ROOT, dir, "src/main.cpp"), "utf8").includes("XDG_ACTIVATION_TOKEN"))
                missing.push(`${dir}/src/main.cpp missing Wayland XDG_ACTIVATION_TOKEN handoff`);
        }
        const filesAppCpp = readFileSync(join(ROOT, "files/src/app.cpp"), "utf8");
        if (!filesAppCpp.includes("KWindowSystem::setCurrentXdgActivationToken") || !filesAppCpp.includes("void App::OpenWithToken"))
            missing.push("files/src/app.cpp missing XDG activation token handoff");
        if (!readFileSync(join(ROOT, "kit/reveal.h"), "utf8").includes("XDG_ACTIVATION_TOKEN"))
            missing.push("kit/reveal.h missing XDG_ACTIVATION_TOKEN forwarding");

        // 4. R2764–R2765: Photos Hidden album polkit lock & bypass guards, Preview/Files activate guards, Notes locked PDF/Print/Speech guards
        if (!readFileSync(join(ROOT, "photos/src/app.cpp"), "utf8").includes("void App::authenticateHidden"))
            missing.push("photos/src/app.cpp missing authenticateHidden");
        const phWin = readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8");
        if (!phWin.includes("property bool hiddenLocked") || !phWin.includes("if (hiddenLocked || row < 0"))
            missing.push("photos/qml/PhotosWindow.qml missing hiddenLocked overlay or open() guard");
        if (!readFileSync(join(ROOT, "preview-app/src/app.cpp"), "utf8").includes("if (!window)"))
            missing.push("preview-app/src/app.cpp missing null window guard in activate/shown");
        const notesEdit = readFileSync(join(ROOT, "notes/qml/Editing.qml"), "utf8");
        if (!notesEdit.includes("window.open === null || window.isChosenLocked || !pane.edit"))
            missing.push("notes/qml/Editing.qml missing isChosenLocked guard on startSpeaking/exportPdf/printOut");
        if (!/text:\s*(?:qsTr\()?"Export as PDF…"\)?;\s*enabled:\s*bar\.notes\.open !== null && !bar\.notes\.isChosenLocked/.test(readFileSync(join(ROOT, "notes/qml/MenuBar.qml"), "utf8")))
            missing.push("notes/qml/MenuBar.qml missing isChosenLocked gating on Export as PDF");

        // 5. R2766–R2769: NC/Spotlight privacy & hidden calendars, Reminders live watch, iCloud Drive dedup & locked Notes preservation
        const ncQml = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        if (!ncQml.includes("featuredContent") || !ncQml.includes("X-AMBROSIA-CALID") || !ncQml.includes("LAST-MODIFIED:"))
            missing.push("shell/NotificationCenter.qml missing featuredContent/hidden-calendar/LAST-MODIFIED wiring");
        if (!readFileSync(join(ROOT, "shell/Search.qml"), "utf8").includes('title = title or "Locked Note"'))
            missing.push("shell/Search.qml missing locked/deleted Notes guard");
        if (!readFileSync(join(ROOT, "shell/nc_calendar.mjs"), "utf8").includes("export function parseHiddenCalendars"))
            missing.push("shell/nc_calendar.mjs missing parseHiddenCalendars");
        if (!readFileSync(join(ROOT, "reminders/src/watch.cpp"), "utf8").includes("m_prefsWatch.addPath"))
            missing.push("reminders/src/watch.cpp missing live reminders.conf watcher");
        const icloudPy = readFileSync(join(ROOT, "icloud/ambrosia-icloud"), "utf8");
        if (!icloudPy.includes("def _is_locally_locked_note") || !icloudPy.includes("drive-file-"))
            missing.push("icloud/ambrosia-icloud missing _is_locally_locked_note or Drive collision dedup");

        expect(missing).toEqual([]);
    });

    test("R2771–R2779: KWin/Style/Glass/Decoration hardening, unified Shell Trash warning, LockScreen/SDDM secret wipes, implicit Spotlight currency, StatusPopover/ControlCenter live bindings, Calendar/Messages/Music Prefs, Mail/Music global Shortcuts, Settings slider FKA & iCloud XXE/O_NOFOLLOW defense (Test 104)", () => {
        const missing: string[] = [];

        // 1. R2771–R2772: KWin badges FIFO guard, Dock Force Quit & unified Session.askEmptyTrash
        const kwinApps = readFileSync(join(ROOT, "decoration/qml/apps.cpp"), "utf8");
        if (!kwinApps.includes("!fi.isFile() || fi.isSymLink()") || !kwinApps.includes("bus.isConnected()"))
            missing.push("decoration/qml/apps.cpp missing badges isFile/symlink or bus.isConnected guard");
        if (!readFileSync(join(ROOT, "shell/desktop_stacks.mjs"), "utf8").includes("warnEmptyTrash"))
            missing.push("shell/desktop_stacks.mjs missing warnEmptyTrash parser");
        if (!readFileSync(join(ROOT, "shell/Session.qml"), "utf8").includes("function askEmptyTrash("))
            missing.push("shell/Session.qml missing unified askEmptyTrash");

        // 2. R2773: LockScreen DND expiry + SDDM/LockScreen secret wipe + Spotlight implicit currency
        const lockQml = readFileSync(join(ROOT, "session/plasma-shell/org.ambrosia.desktop/contents/lockscreen/LockScreen.qml"), "utf8");
        if (!lockQml.includes("Date.now() >= lock.prefDndUntil") || !lockQml.includes("Component.onDestruction"))
            missing.push("LockScreen.qml missing dndExpiryTimer or destruction password wipe");
        const sddmQml = readFileSync(join(ROOT, "packaging/sddm-theme/Main.qml"), "utf8");
        if (!sddmQml.includes("Component.onDestruction"))
            missing.push("packaging/sddm-theme/Main.qml missing destruction password wipe");
        const spotConv = readFileSync(join(ROOT, "shell/search_convert.mjs"), "utf8");
        if (!spotConv.includes("const symSingle =") || !spotConv.includes("Number.isFinite(outVal)"))
            missing.push("shell/search_convert.mjs missing implicit currency or compound overflow guard");

        // 3. R2774: StatusPopover live-bound Sound slider + ControlCenter mute-at-zero & Circle a11y
        const spQml = readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8");
        if (!spQml.includes("readonly property real value: pop.sink?.audio") || !spQml.includes("safeOut(screens[0]?.name)"))
            missing.push("shell/StatusPopover.qml missing live-bound Sound slider or safeOut guard");
        const ccQml = readFileSync(join(ROOT, "shell/ControlCenter.qml"), "utf8");
        if (!ccQml.includes("sink.audio.muted = value <= 0.001")
            || (!ccQml.includes('accessibleTitle: "Stage Manager"') && !ccQml.includes('accessibleTitle: Tr.t("Stage Manager")')))
            missing.push("shell/ControlCenter.qml missing mute-at-zero or Circle accessibleTitle");

        // 4. R2775: Decoration settings() null guard, GlassProtocol/Effect null guards, QStyle RTL sliders & finite MenuOpacity
        if (!readFileSync(join(ROOT, "decoration/src/decoration.cpp"), "utf8").includes("QFont font = s ? s->font() : QFont()"))
            missing.push("decoration/src/decoration.cpp missing null settings() guard");
        if (!readFileSync(join(ROOT, "glass/effect/protocol.cpp"), "utf8").includes("if (!glass) {\n        return;\n    }"))
            missing.push("glass/effect/protocol.cpp missing null glass guard in glassGone");
        if (!readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8").includes("waylandServer() && waylandServer()->backgroundEffectManager()"))
            missing.push("glass/effect/glass.cpp missing waylandServer/backgroundEffectManager null guard");
        const styleCpp = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        if (!styleCpp.includes("visualRect(slider->direction, r, handle)") || !styleCpp.includes("std::isfinite(num)"))
            missing.push("style/src/style.cpp missing RTL slider visualRect or finite MenuOpacity guard");

        // 5. R2776: Calendar recognizeEventDetails, Messages keepMessages/lastName & Music setMediaLocation
        if (!readFileSync(join(ROOT, "calendar/qml/QuickEventPopover.qml"), "utf8").includes("if (!Prefs.recognizeEventDetails)"))
            missing.push("calendar/qml/QuickEventPopover.qml missing Prefs.recognizeEventDetails gating");
        if (!readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8").includes("Prefs.keepMessages")
            || !readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8").includes('QStringLiteral("timestamp")'))
            missing.push("messages missing keepMessages/timestamp wiring");
        if (!readFileSync(join(ROOT, "music/src/library.cpp"), "utf8").includes("void Library::setMediaLocation"))
            missing.push("music/src/library.cpp missing setMediaLocation");

        // 6. R2777–R2778: Mail/Music window Shortcuts, Font Book install label, Calculator Clear, Settings slider FKA & Disk Utility fs-gated snapshots
        if (!readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8").includes("readonly property bool mainShortcutsReady"))
            missing.push("mail/qml/MailWindow.qml missing window-level Shortcuts");
        if (!readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8").includes('sequences: ["Ctrl+1", "Meta+1"]'))
            missing.push("music/qml/MusicWindow.qml missing window-level Shortcuts");
        if (!readFileSync(join(ROOT, "fontbook/qml/MenuBar.qml"), "utf8").includes('Prefs.installLocation === "system"'))
            missing.push("fontbook/qml/MenuBar.qml missing dynamic installLocation label");
        if (!readFileSync(join(ROOT, "calculator/qml/MenuBar.qml"), "utf8").includes("f.selectionStart !== f.selectionEnd"))
            missing.push("calculator/qml/MenuBar.qml missing field-aware Edit > Clear");
        for (const rel of ["messages/qml/SettingsWindow.qml", "music/qml/SettingsWindow.qml", "notes/qml/SettingsWindow.qml"]) {
            const txt = readFileSync(join(ROOT, rel), "utf8");
            if (!txt.includes("Accessible.role: Accessible.Slider") || !txt.includes("Keys.onLeftPressed:"))
                missing.push(`${rel} missing keyboard-accessible slider`);
        }
        if (!readFileSync(join(ROOT, "photos/qml/SettingsWindow.qml"), "utf8").includes("text: Library.root\n                textFormat: Text.PlainText"))
            missing.push("photos/qml/SettingsWindow.qml missing PlainText on Library.root");
        if (!readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8").includes('const bool isBtrfs = fs.compare("btrfs"'))
            missing.push("disk-utility/src/disks.cpp missing fs-type gating in listSnapshots");

        // 7. R2779: iCloud XML DOCTYPE/ENTITY guard (zero bare ET.fromstring) & O_NOFOLLOW|O_NONBLOCK regular reads
        const icloudPy = readFileSync(join(ROOT, "icloud/ambrosia-icloud"), "utf8");
        if (!icloudPy.includes("def _safe_xml_fromstring") || !icloudPy.includes("O_NOFOLLOW"))
            missing.push("icloud/ambrosia-icloud missing _safe_xml_fromstring or O_NOFOLLOW regular read");
        const bareXmlCalls = icloudPy.match(/\bET\.fromstring\(/g) || [];
        if (bareXmlCalls.length !== 1)
            missing.push(`icloud/ambrosia-icloud expected exactly 1 ET.fromstring inside _safe_xml_fromstring, found ${bareXmlCalls.length}`);

        // 8. Round ADD: KWin 6 QJSEngine scripts have no global Qt object (Qt.rect throws ReferenceError)
        const tilesJs = readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_tiles/contents/code/main.js"), "utf8");
        if (tilesJs.includes("Qt.rect("))
            missing.push("session/kwin-scripts/ambrosia_tiles/contents/code/main.js must use plain { x, y, width, height } rect objects (Qt.rect is undefined in KWin 6 JS)");

        expect(missing).toEqual([]);
    });

    test("Round AFW: zero Glyph name, iconName, glyph, or model key properties are wrapped in qsTr() across QML", () => {
        const bad: string[] = [];
        const roots = [
            "shell", "kit", "files/qml", "settings/qml", "notes/qml", "reminders/qml",
            "calendar/qml", "photos/qml", "preview-app/qml", "messages/qml", "textedit/qml",
            "mail/qml", "music/qml", "calculator/qml", "activity-monitor/qml",
            "disk-utility/qml", "fontbook/qml",
        ];
        const walk = (dir: string) => {
            if (!existsSync(dir)) return;
            for (const ent of readdirSync(dir, { withFileTypes: true })) {
                const full = join(dir, ent.name);
                if (ent.isDirectory()) walk(full);
                else if (ent.name.endsWith(".qml")) {
                    const src = readFileSync(full, "utf8");
                    const rel = relative(ROOT, full);
                    if (/Glyph\s*\{[^}]*?(?<![A-Za-z0-9_.])name:\s*[^;\n]*qsTr\(/.test(src))
                        bad.push(`${rel}: Glyph name wrapped in qsTr()`);
                    if (/\b(?:iconName|glyph|key):\s*qsTr\(/.test(src))
                        bad.push(`${rel}: iconName/glyph/key wrapped in qsTr()`);
                }
            }
        };
        for (const r of roots) walk(join(ROOT, r));
        expect(bad).toEqual([]);
    });

    test("Round AFZ: all 15 native app main.cpp files wire kitScrolling(&app) and zero reachable QML uses unguarded 1-arg Theme.trackingFor", async () => {
        const appMains = [
            "files/src/main.cpp",
            "settings/src/main.cpp",
            "notes/src/main.cpp",
            "reminders/src/main.cpp",
            "calendar/src/main.cpp",
            "photos/src/main.cpp",
            "preview-app/src/main.cpp",
            "messages/src/main.cpp",
            "textedit/src/main.cpp",
            "mail/src/main.cpp",
            "music/src/main.cpp",
            "calculator/src/main.cpp",
            "activity-monitor/src/main.cpp",
            "disk-utility/src/main.cpp",
            "fontbook/src/main.cpp",
        ];
        for (const rel of appMains) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} missing kit/scrolling.h include`).toContain("kit/scrolling.h");
            expect(src, `${rel} missing kitScrolling(&app)`).toContain("kitScrolling(&app)");
        }

        const { scanReachability } = await import("../reachability");
        const report = scanReachability(ROOT);
        const unguarded: string[] = [];
        for (const rel of [...report.reachableSet].sort()) {
            if (!rel.endsWith(".qml") || rel.endsWith("/Label.qml")) continue;
            const lines = readFileSync(join(ROOT, rel), "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (
                    /Theme\.trackingFor\([^,)]+\)/.test(line)
                    && !/Tr\.isArabic\s*\?\s*0/.test(line)
                    && !/Theme\.isRtl\s*\?\s*0/.test(line)
                    && !/hasArabicScript/.test(line)
                ) {
                    unguarded.push(`${rel}:${idx + 1}: ${line.trim()}`);
                }
            });
        }
        expect(unguarded).toEqual([]);
    });

    test("Round AGJ: zero reachable Settings QML files use raw x: parent/row.width trailing controls or .x - x widths that break Arabic RTL", async () => {
        const { scanReachability } = await import("../reachability");
        const report = scanReachability(ROOT);
        const rawTrailingRe = /\bx\s*:\s*(?:parent|root|row|card|box|container|btn|pill)\.width\s*-/;
        const rawSibTrailRe = /\bx\s*:\s*[A-Za-z_][A-Za-z0-9_]*\.x\s*-\s*width\b/;
        const rawXDiffRe = /\bwidth\s*:\s*(?:Math\.min\([^,]+,\s*)?[A-Za-z_][A-Za-z0-9_]*\.x\s*-\s*x\b/;
        const violations: string[] = [];
        for (const rel of [...report.reachableSet].sort()) {
            if (!rel.startsWith("settings/qml/") || !rel.endsWith(".qml")) continue;
            // HotCornersSheet positions physical Left/Right monitor corners around a screen diagram.
            if (rel === "settings/qml/HotCornersSheet.qml") continue;
            const lines = readFileSync(join(ROOT, rel), "utf8").split("\n");
            lines.forEach((line, idx) => {
                const t = line.trim();
                if (t.startsWith("//")) return;
                if (rawTrailingRe.test(line) || rawSibTrailRe.test(line) || rawXDiffRe.test(line)) {
                    violations.push(`${rel}:${idx + 1}: ${t}`);
                }
            });
        }
        expect(violations).toEqual([]);
    });

    test("Round AGU: reachable app/kit Windows wire LayoutMirroring.enabled and zero trailing raw x: parent.width controls creep back", async () => {
        const { scanReachability } = await import("../reachability");
        const report = scanReachability(ROOT);
        const dirs = [
            "kit/", "files/qml/", "calendar/qml/", "reminders/qml/", "notes/qml/",
            "preview-app/qml/", "photos/qml/", "mail/qml/", "messages/qml/",
            "music/qml/", "activity-monitor/qml/", "disk-utility/qml/",
            "fontbook/qml/", "calculator/qml/", "textedit/qml/",
        ];
        // Zero pending Windows after Round AGW; every reachable app/kit Window mirrors in RTL.
        const pendingWindowMirror = new Set<string>([]);
        const rawXAllowlist = new Set([
            // Physical LED dot on drawn external drive icon illustration.
            "disk-utility/qml/DiskIcon.qml",
        ]);
        const rawTrailingRe = /\bx\s*:\s*(?:parent|root|bar|banner|box|pane|button|row|card|container|btn|pill|sheet|dlg|win|window|field)\.width\s*-/;
        const missingMirror: string[] = [];
        const rawTrailing: string[] = [];
        for (const rel of [...report.reachableSet].sort()) {
            if (!rel.endsWith(".qml") || !dirs.some((d) => rel.startsWith(d))) continue;
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!pendingWindowMirror.has(rel)) {
                // Every explicit `Window {` block in the file must wire LayoutMirroring.enabled
                // (either on the Window itself or its root child inside its balanced block).
                const windowStarts = [...src.matchAll(/^\s*Window\s*\{/gm)].map((m) => m.index ?? 0);
                for (const start of windowStarts) {
                    const braceOpen = src.indexOf("{", start);
                    let depth = 0;
                    let end = src.length;
                    for (let i = braceOpen; i < src.length; i++) {
                        if (src[i] === "{") depth++;
                        else if (src[i] === "}") {
                            depth--;
                            if (depth === 0) { end = i + 1; break; }
                        }
                    }
                    const block = src.slice(start, end);
                    if (!block.includes("LayoutMirroring.enabled")) {
                        const lineNo = src.slice(0, start).split("\n").length;
                        missingMirror.push(`${rel}:${lineNo}: Window missing LayoutMirroring.enabled`);
                    }
                }
            }
            if (!rawXAllowlist.has(rel)) {
                const lines = src.split("\n");
                lines.forEach((line, idx) => {
                    const t = line.trim();
                    if (t.startsWith("//") || /^\s*Path/.test(line)) return;
                    if (rawTrailingRe.test(line)) {
                        rawTrailing.push(`${rel}:${idx + 1}: ${t}`);
                    }
                });
            }
        }
        expect(missingMirror).toEqual([]);
        expect(rawTrailing).toEqual([]);
    });

    test("Round AHM: every reachable Controls.Popup wires LayoutMirroring on contentItem and Music/Messages SettingsWindow wire RTL", async () => {
        const { scanReachability } = await import("../reachability");
        const report = scanReachability(ROOT);
        const allowOverlay = new Set([
            "session/kwin-outline/outline.qml",
        ]);
        const missing: string[] = [];
        for (const rel of [...report.reachableSet].sort()) {
            if (!rel.endsWith(".qml") || allowOverlay.has(rel) || rel.startsWith("session/")) continue;
            const src = readFileSync(join(ROOT, rel), "utf8");
            // Check every explicit Window / ApplicationWindow / Dialog block
            for (const m of src.matchAll(/^\s*(?:ApplicationWindow|Window|Dialog)\s*\{/gm)) {
                const start = m.index ?? 0;
                const braceOpen = src.indexOf("{", start);
                let depth = 0;
                let end = src.length;
                for (let i = braceOpen; i < src.length; i++) {
                    if (src[i] === "{") depth++;
                    else if (src[i] === "}") { depth--; if (depth === 0) { end = i + 1; break; } }
                }
                const block = src.slice(start, end);
                if (!block.includes("LayoutMirroring.enabled")) {
                    const lineNo = src.slice(0, start).split("\n").length;
                    missing.push(`${rel}:${lineNo}: Window/Dialog missing LayoutMirroring.enabled`);
                }
            }
            // Check every Controls.Popup block: contentItem MUST wire LayoutMirroring.enabled
            // (Qt Quick Controls.Popup is a QObject, so LayoutMirroring on Popup alone does not propagate).
            for (const m of src.matchAll(/\bControls\.Popup\s*\{/g)) {
                const start = m.index ?? 0;
                const braceOpen = src.indexOf("{", start);
                let depth = 0;
                let end = src.length;
                for (let i = braceOpen; i < src.length; i++) {
                    if (src[i] === "{") depth++;
                    else if (src[i] === "}") { depth--; if (depth === 0) { end = i + 1; break; } }
                }
                const block = src.slice(start, end);
                const ci = block.indexOf("contentItem:");
                if (ci >= 0) {
                    if (!block.slice(ci).includes("LayoutMirroring.enabled")) {
                        const lineNo = src.slice(0, start).split("\n").length;
                        missing.push(`${rel}:${lineNo}: Controls.Popup contentItem missing LayoutMirroring.enabled`);
                    }
                } else {
                    // Reusable base component like MarkupBar's `component Popover: Controls.Popup`
                    // must have LayoutMirroring.enabled on every contentItem in the file.
                    if (!src.includes("LayoutMirroring.enabled")) {
                        const lineNo = src.slice(0, start).split("\n").length;
                        missing.push(`${rel}:${lineNo}: Controls.Popup base missing LayoutMirroring.enabled`);
                    }
                }
            }
        }
        for (const rel of ["music/qml/SettingsWindow.qml", "messages/qml/SettingsWindow.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            if (!src.includes("LayoutMirroring.enabled"))
                missing.push(`${rel}: missing LayoutMirroring.enabled`);
        }
        expect(missing).toEqual([]);
    });
});
