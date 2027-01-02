import { describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";
import { scanReachability } from "../reachability";

const ROOT = resolve(import.meta.dir, "../..");

function findQmlTestRunner(): string | null {
    for (const c of [
        process.env.QMLTESTRUNNER,
        "/opt/homebrew/bin/qmltestrunner",
        "/usr/local/bin/qmltestrunner",
        "/usr/lib/qt6/bin/qmltestrunner",
        "/usr/bin/qmltestrunner",
    ]) {
        if (c && existsSync(c))
            return c;
    }
    return null;
}

const RUNNER = findQmlTestRunner();
const qmlTest = test.skipIf(!RUNNER);

describe("Keyboard-only navigation & Accessibility screen-reader names (Round AEP)", () => {
    test("every reachable activeFocusOnTab control across all 15 apps, shell, kit, session, and SDDM declares Accessible.name", () => {
        const res = scanReachability(ROOT);
        const missing: string[] = [];
        for (const f of [...res.reachableSet].sort()) {
            const lines = readFileSync(join(ROOT, f), "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const ln = lines[i]!;
                if (!/activeFocusOnTab\s*:\s*/.test(ln)) continue;
                if (/activeFocusOnTab\s*:\s*false\b/.test(ln)) continue;
                const win = lines.slice(Math.max(0, i - 14), Math.min(lines.length, i + 14)).join("\n");
                if (!/Accessible\.name\s*:/.test(win))
                    missing.push(`${f}:${i + 1}`);
            }
        }
        expect(missing).toEqual([]);
    });

    qmlTest("SDDM login screen (packaging/sddm-theme/Main.qml) supports full keyboard-only navigation with visible focus rings and screen-reader names", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aep-sddm-"));
        try {
            const tst = join(tmp, "tst_sddm_kbd.qml");
            const sddmUrl = "file://" + join(ROOT, "packaging/sddm-theme/Main.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia

Item {
    id: host
    width: 1280; height: 800

    QtObject {
        id: fakeSddm
        property bool canSuspend: true
        property bool canReboot: true
        property bool canPowerOff: true
        property bool canSwitchUser: false
        property int loginCalls: 0
        property string lastUser: ""
        signal loginFailed()
        signal loginSucceeded()
        function login(u, p, s) { loginCalls++; lastUser = u; }
        function suspend() {}
        function reboot() {}
        function powerOff() {}
    }
    QtObject {
        id: fakeKeyboard
        property bool capsLock: false
        property int currentLayout: 0
        property var layouts: [
            { shortName: "en", longName: "English" },
            { shortName: "ko", longName: "Korean" }
        ]
    }
    ListModel {
        id: fakeUsers
        property int lastIndex: 0
        property string lastUser: "alice"
        ListElement { name: "alice"; realName: "Alice"; icon: "" }
    }
    ListModel {
        id: fakeSessions
        property int lastIndex: 0
        ListElement { name: "Ambrosia" }
        ListElement { name: "Plasma (Wayland)" }
    }
    QtObject {
        id: fakeConfig
        property string background: ""
    }

    // Expose SDDM context properties via a Loader with matching names in scope
    property alias sddm: fakeSddm
    property alias keyboard: fakeKeyboard
    property alias userModel: fakeUsers
    property alias sessionModel: fakeSessions
    property alias config: fakeConfig

    property Item probedItem: null

    Loader {
        id: loader
        anchors.fill: parent
        focus: true
        source: "${sddmUrl}"
    }

    TestCase {
        name: "SddmKeyboardOnly"
        when: windowShown && loader.status === Loader.Ready
        function a11yName(item) {
            host.probedItem = item;
            return String(host.probedItem.Accessible.name || "");
        }
        function test_sddm_focus_rings_and_keyboard_controls() {
            const root = loader.item;
            verify(root !== null);
            const findPw = (item) => {
                if (!item) return null;
                if (item.echoMode === TextInput.Password) return item;
                const ch = item.children || [];
                for (let i = 0; i < ch.length; i++) {
                    const hit = findPw(ch[i]);
                    if (hit) return hit;
                }
                return null;
            };
            const pw = findPw(root);
            verify(pw !== null, "Password input not found");
            root.focusPassword();
            const focused = host.Window.window.activeFocusItem;
            verify(focused !== null, "activeFocusItem is null");
            verify(focused === pw);
            verify(focused.Accessible.passwordEdit === true, "Password field must expose Accessible.passwordEdit");
            compare(focused.Accessible.description, "Enter password");
            // Walk Tab across all focusable controls (Sleep, Restart, Shut Down, Layout, Session)
            const seenNames = [];
            for (let i = 0; i < 12; i++) {
                keyClick(Qt.Key_Tab);
                const cur = host.Window.window.activeFocusItem;
                verify(cur !== null);
                if (cur === pw) continue;
                const aname = String(cur.Accessible.name || "");
                verify(aname.length > 0, "Focused SDDM control missing Accessible.name: " + cur);
                if (seenNames.indexOf(aname) < 0)
                    seenNames.push(aname);
                if (aname.indexOf("Keyboard Layout:") === 0) {
                    const before = fakeKeyboard.currentLayout;
                    keyClick(Qt.Key_Space);
                    verify(fakeKeyboard.currentLayout !== before, "Space must cycle keyboard layout");
                }
                if (aname.indexOf("Session:") === 0) {
                    const beforeS = root.sessionIndex;
                    keyClick(Qt.Key_Space);
                    verify(root.sessionIndex !== beforeS, "Space must cycle session");
                }
            }
            verify(seenNames.indexOf("Sleep") >= 0, "Tab must reach Sleep");
            verify(seenNames.indexOf("Restart") >= 0, "Tab must reach Restart");
            verify(seenNames.indexOf("Shut Down") >= 0, "Tab must reach Shut Down");
            verify(seenNames.some(n => n.indexOf("Keyboard Layout:") === 0), "Tab must reach Keyboard Layout switcher");
            verify(seenNames.some(n => n.indexOf("Session:") === 0), "Tab must reach Session switcher");
        }
    }
}
`,
            );
            const run = spawnSync(
                RUNNER!,
                ["-input", tst, "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`SddmKeyboardOnly failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::SddmKeyboardOnly::test_sddm_focus_rings_and_keyboard_controls()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Settings Switch, Slider, Segmented, and DeviceTable expose non-empty Accessible.name inheriting FormRow.label", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aep-settings-"));
        try {
            const modDir = join(tmp, "Settings");
            spawnSync("mkdir", ["-p", modDir]);
            for (const f of ["Label.qml", "FormRow.qml", "Switch.qml", "Slider.qml", "Segmented.qml", "DeviceTable.qml", "Look.qml", "Glyph.qml", "PaneIcon.qml", "glyphs.js"]) {
                spawnSync("cp", [join(ROOT, "settings/qml", f), join(modDir, f)]);
            }
            writeFileSync(
                join(modDir, "qmldir"),
                "module Settings\nsingleton Look 1.0 Look.qml\nLabel 1.0 Label.qml\nFormRow 1.0 FormRow.qml\nSwitch 1.0 Switch.qml\nSlider 1.0 Slider.qml\nSegmented 1.0 Segmented.qml\nDeviceTable 1.0 DeviceTable.qml\nGlyph 1.0 Glyph.qml\nPaneIcon 1.0 PaneIcon.qml\n",
            );
            const tst = join(tmp, "tst_settings_a11y.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import Settings

Item {
    width: 520; height: 400
    Column {
        width: 468
        FormRow {
            label: "Reduce motion"
            Switch { id: sw; checked: false }
        }
        FormRow {
            label: "Alert volume"
            Slider { id: sl; value: 0.5 }
        }
        FormRow {
            label: "Click in the scroll bar to"
            Segmented { id: seg; items: [{ text: "Jump to the next page", value: 0 }, { text: "Jump to the spot that's clicked", value: 1 }]; current: 0 }
        }
        DeviceTable { id: dt; rows: [{ name: "out", title: "Built-in", kind: "Output", current: true }] }
    }
    TestCase {
        name: "SettingsA11yNames"
        when: windowShown
        function test_inherited_accessible_names() {
            compare(sw.Accessible.name, "Reduce motion");
            compare(sl.Accessible.name, "Alert volume");
            compare(seg.Accessible.name, "Click in the scroll bar to");
            compare(dt.Accessible.name, "Devices");
        }
    }
}
`,
            );
            const run = spawnSync(
                RUNNER!,
                ["-input", tst, "-import", join(ROOT, "dist/qml"), "-import", tmp],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`SettingsA11yNames failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::SettingsA11yNames::test_inherited_accessible_names()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("keyboard-only menu bar shortcut (Ctrl+F2 / ambrosia menu-bar) is wired end-to-end across desktop entry, CLI, shell IPC, Popups, MenuBar, and PKGBUILD", () => {
        const desktop = readFileSync(join(ROOT, "session/org.ambrosia.menubar.desktop"), "utf8");
        expect(desktop).toContain("Exec=/usr/bin/ambrosia menu-bar");
        expect(desktop).toContain("X-KDE-Shortcuts=Ctrl+F2");
        expect(readFileSync(join(ROOT, "session/ambrosia"), "utf8")).toContain("menu-bar) function=menuBar");
        expect(readFileSync(join(ROOT, "shell/shell.qml"), "utf8")).toContain("function menuBar()");
        expect(readFileSync(join(ROOT, "shell/Popups.qml"), "utf8")).toContain("signal openMenuBar(");
        expect(readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8")).toContain("function onOpenMenuBar(");
        expect(readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8")).toContain("session/org.ambrosia.menubar.desktop");
        // Reduce Motion must never keep NotificationCenter.shown true when closed (ghost blur overlay regression)
        const nc = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        expect(nc).toContain("Settings.reduceMotion ? panel.opacity > 0 : (slide.running || Math.abs(panel.x) < width)");
    });

    test("Round AFQ: Welcome.qml acquires Exclusive focus cleanly on open, leaves Tab/Backtab unswallowed, and exposes Tab focus rings & Accessible.RadioButton on all Page 1/2 controls", () => {
        const w = readFileSync(join(ROOT, "shell/Welcome.qml"), "utf8");
        // Map-time Exclusive focus (matching Force Quit, never gated on `open &&` which races map)
        expect(w).toContain("WlrLayershell.keyboardFocus: asking ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None");
        expect(w).not.toContain("WlrLayershell.keyboardFocus: open && asking");
        expect(w).toContain("property bool asking: true");
        // Must NOT swallow Tab / Backtab in keys handler
        expect(w).not.toContain("case Qt.Key_Tab:");
        expect(w).not.toContain("case Qt.Key_Backtab:");
        // Page 1 look cards & accent swatches + Page 2 glass cards & dock pills expose Tab focus & a11y
        expect(w).toContain("activeFocusOnTab: welcome.page === 1");
        expect(w).toContain("activeFocusOnTab: welcome.page === 2");
        expect(w).toContain('Accessible.name: glassCard.modelData.label + ", " + glassCard.modelData.detail');
        expect(w).toContain('Accessible.name: Tr.t("Dock Position") + ": " + dockPill.modelData.name');
        expect(w).toContain("visible: glassCard.activeFocus");
        expect(w).toContain("visible: dockPill.activeFocus");
        // Frosted regular glass readability over open windows
        expect(w).toContain('material: "regular"');
    });

    qmlTest("Round AFR: Lock Screen & SDDM Main.qml formats Korean date as 'MMMM d일 dddd' (12월 31일 목요일) and mirrors submit arrow in Arabic RTL", () => {
        const sddmSrc = readFileSync(join(ROOT, "packaging/sddm-theme/Main.qml"), "utf8");
        expect(sddmSrc).toContain('root.uiLocale.toString(root.now, root.isKorean ? "MMMM d일 dddd" : (root.isArabic ? "dddd، d MMMM" : "dddd, MMMM d"))');
        expect(sddmSrc).toContain("transform: Scale { origin.x: width / 2; xScale: root.isRtl ? -1 : 1 }");

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-afr-sddm-"));
        try {
            const sddmUrl = "file://" + join(ROOT, "packaging/sddm-theme/Main.qml");
            const makeTest = (localeCode: string, assertBody: string) => {
                const tst = join(tmp, `tst_afr_${localeCode.slice(0, 2)}.qml`);
                writeFileSync(
                    tst,
                    `import QtQuick
import QtTest
import Ambrosia

Item {
    width: 1280; height: 800
    QtObject { id: fakeSddm; property bool canSuspend: true; property bool canReboot: true; property bool canPowerOff: true; property bool canSwitchUser: false; signal loginFailed(); signal loginSucceeded(); function login(u, p, s) {} function suspend() {} function reboot() {} function powerOff() {} }
    QtObject { id: fakeKeyboard; property bool capsLock: false; property int currentLayout: 0; property var layouts: [{ shortName: "en", longName: "English" }] }
    ListModel { id: fakeUsers; property int lastIndex: 0; property string lastUser: "alice"; ListElement { name: "alice"; realName: "Alice"; icon: "" } }
    ListModel { id: fakeSessions; property int lastIndex: 0; ListElement { name: "Ambrosia" } }
    QtObject { id: fakeConfig; property string background: "" }
    property alias sddm: fakeSddm
    property alias keyboard: fakeKeyboard
    property alias userModel: fakeUsers
    property alias sessionModel: fakeSessions
    property alias config: fakeConfig
    Loader { id: loader; anchors.fill: parent; source: "${sddmUrl}" }
    TestCase {
        name: "LockScreenLocale_${localeCode.slice(0, 2)}"
        when: windowShown && loader.status === Loader.Ready
        function findByObj(item, name) {
            if (!item) return null;
            if (item.objectName === name) return item;
            const ch = item.children || [];
            for (let i = 0; i < ch.length; i++) {
                const h = findByObj(ch[i], name);
                if (h) return h;
            }
            return null;
        }
        function test_locale() {
            const root = loader.item;
            root.localeOverride = "${localeCode}";
            root.now = new Date(2026, 11, 31, 10, 0, 0);
            const dateLbl = findByObj(root, "lockDateLabel");
            const arrow = findByObj(root, "submitArrowGlyph");
            verify(dateLbl !== null);
            verify(arrow !== null);
            ${assertBody}
        }
    }
}
`,
                );
                const run = spawnSync(
                    RUNNER!,
                    ["-input", tst, "-import", join(ROOT, "dist/qml")],
                    {
                        encoding: "utf8",
                        timeout: 20000,
                        env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" },
                    },
                );
                if (run.status !== 0)
                    throw new Error(`LockScreenLocale_${localeCode} failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain(`PASS   : qmltestrunner::LockScreenLocale_${localeCode.slice(0, 2)}::test_locale()`);
            };
            makeTest("ko_KR", 'compare(root.isKorean, true); compare(dateLbl.text, "12월 31일 목요일"); compare(arrow.transform[0].xScale, 1);');
            makeTest("ar_SA", 'compare(root.isRtl, true); verify(dateLbl.text.indexOf("،") !== -1); compare(arrow.transform[0].xScale, -1);');
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});
