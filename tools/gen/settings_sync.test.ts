import { describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";
// @ts-ignore — QML/ES module tested directly by bun
import * as SettingsSync from "../../shell/settings_sync.mjs";

const ROOT = resolve(import.meta.dir, "../..");

function findQmlTestRunner(): string | null {
    const candidates = [
        process.env.QMLTESTRUNNER,
        "/opt/homebrew/bin/qmltestrunner",
        "/usr/local/bin/qmltestrunner",
        "/usr/lib/qt6/bin/qmltestrunner",
        "/usr/bin/qmltestrunner",
    ].filter(Boolean) as string[];
    for (const c of candidates) {
        if (existsSync(c))
            return c;
    }
    return null;
}

const RUNNER = findQmlTestRunner();
const qmlTest = test.skipIf(!RUNNER);

describe("Settings.qml content-based echo detection & 3-way merge (Round ACT)", () => {
    const managed = ["welcome", "dark", "appearance", "accent", "dock"];

    test("ignores exact own write echoes and stale burst echoes without clobbering newer state", () => {
        const w1 = JSON.stringify({ welcome: true, dark: true, appearance: "dark", accent: "blue", dock: ["a"] }, null, 4) + "\n";
        const w2 = JSON.stringify({ welcome: false, dark: true, appearance: "dark", accent: "blue", dock: ["a"] }, null, 4) + "\n";
        let recent = SettingsSync.rememberWrite([], w1);
        recent = SettingsSync.rememberWrite(recent, w2);

        const cur = { welcome: false, dark: true, appearance: "dark", accent: "blue", dock: ["a"] };
        const synced = { welcome: true, dark: false, appearance: "light", accent: "blue", dock: ["a"] };

        expect(SettingsSync.reconcileExternalDisk(w2, cur, synced, recent, managed)).toEqual({ action: "echo" });
        expect(SettingsSync.reconcileExternalDisk(w1, cur, synced, recent, managed)).toEqual({ action: "stale-echo" });
    });

    test("adopts external managed + extra keys arriving milliseconds after a shell write, and 3-way merges concurrent keys", () => {
        // Initial synced state
        const synced = { welcome: false, dark: false, appearance: "light", accent: "blue", dock: ["a"] };
        // Shell toggled dark=true, appearance="dark" (not yet confirmed synced)
        const cur = { welcome: false, dark: true, appearance: "dark", accent: "blue", dock: ["a"] };
        const shellWrite = JSON.stringify(cur, null, 4) + "\n";
        const recent = SettingsSync.rememberWrite([], shellWrite);

        // External Settings app / CLI read before shellWrite landed, changed accent="purple" and added externalCustomKey
        const extDisk = JSON.stringify({
            welcome: false,
            dark: false,
            appearance: "light",
            accent: "purple",
            dock: ["a"],
            externalCustomKey: "from-settings-app",
        }, null, 4) + "\n";

        const res = SettingsSync.reconcileExternalDisk(extDisk, cur, synced, recent, managed);
        expect(res.action).toBe("merge");
        // External change to accent is adopted
        expect(res.updates).toEqual({ accent: "purple" });
        // External unmanaged key is preserved
        expect(res.extraKeys.externalCustomKey).toBe("from-settings-app");
        // Shell's concurrent dark=true / appearance="dark" are preserved and flagged for write-back!
        expect(res.mergedManaged.dark).toBe(true);
        expect(res.mergedManaged.appearance).toBe("dark");
        expect(res.mergedManaged.accent).toBe("purple");
        expect(res.needsWriteBack).toBe(true);
    });

    test("adopts external edit to the same key once shell write is synced, without redundant write-back", () => {
        const synced = { welcome: false, dark: true, appearance: "dark", accent: "blue", dock: ["a"] };
        const cur = { ...synced };
        const shellWrite = JSON.stringify(cur, null, 4) + "\n";
        const recent = SettingsSync.rememberWrite([], shellWrite);

        const extDisk = JSON.stringify({
            welcome: false,
            dark: false,
            appearance: "light",
            accent: "orange",
            dock: ["a", "b"],
            searchSaveHistory: false,
            customPref: 42,
        }, null, 4) + "\n";

        const res = SettingsSync.reconcileExternalDisk(extDisk, cur, synced, recent, managed);
        expect(res.action).toBe("merge");
        expect(res.updates).toEqual({ dark: false, appearance: "light", accent: "orange", dock: ["a", "b"] });
        expect(res.extraKeys.customPref).toBe(42);
        expect(res.hasExplicitSaveHistory).toBe(true);
        expect(res.needsWriteBack).toBe(false);
    });

    test("refused/corrupt cases: empty, truncated, array, or prototype-polluting external files never clobber settings", () => {
        const synced = { welcome: false, dark: true, appearance: "dark", accent: "blue", dock: ["a"] };
        const cur = { ...synced };
        expect(SettingsSync.reconcileExternalDisk("", cur, synced, [], managed)).toEqual({ action: "ignore", reason: "empty" });
        expect(SettingsSync.reconcileExternalDisk("{ broken json", cur, synced, [], managed)).toEqual({ action: "ignore", reason: "invalid-json" });
        expect(SettingsSync.reconcileExternalDisk("[1, 2, 3]", cur, synced, [], managed)).toEqual({ action: "ignore", reason: "invalid-json" });

        const protoJson = '{"__proto__":{"polluted":true},"accent":"green","safeExtra":"ok"}';
        const res = SettingsSync.reconcileExternalDisk(protoJson, cur, synced, [], managed);
        expect(res.action).toBe("merge");
        expect(res.updates.accent).toBe("green");
        expect(res.extraKeys.safeExtra).toBe("ok");
        expect(({} as any).polluted).toBeUndefined();
    });

    test("Round ADD: external A -> B -> A toggle is NOT dropped as stale-echo once no shell write is in flight", () => {
        const lightJson = JSON.stringify({ welcome: false, dark: false, appearance: "light", accent: "blue", dock: ["a"] }, null, 2) + "\n";
        const darkJson = JSON.stringify({ welcome: false, dark: true, appearance: "dark", accent: "blue", dock: ["a"] }, null, 2) + "\n";
        let recent = SettingsSync.rememberWrite([], lightJson);
        recent = SettingsSync.rememberWrite(recent, darkJson);
        const curDark = { welcome: false, dark: true, appearance: "dark", accent: "blue", dock: ["a"] };

        // While a shell write IS in flight, an earlier write in the burst is still treated as stale-echo.
        expect(SettingsSync.reconcileExternalDisk(lightJson, curDark, curDark, recent, managed, true)).toEqual({ action: "stale-echo" });
        // Once no shell write is in flight (writeInFlight=false), toggling back to Light (A -> B -> A) MUST merge!
        const res = SettingsSync.reconcileExternalDisk(lightJson, curDark, curDark, recent, managed, false);
        expect(res.action).toBe("merge");
        expect(res.updates).toEqual({ dark: false, appearance: "light" });
    });

    qmlTest("Round ADC: shell/Appearance.qml syncs Settings.dark when only Settings.appearance changes to light/dark (leaving auto untouched)", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-appearance-sync-"));
        try {
            const qsDir = join(tmp, "Quickshell");
            const qsIoDir = join(qsDir, "Io");
            const shDir = join(tmp, "ShellApp");
            spawnSync("mkdir", ["-p", qsDir, qsIoDir, shDir]);
            writeFileSync(join(qsDir, "Quickshell.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property var execs: []; function execDetached(cmd) { execs = execs.concat([cmd]); } }\n");
            writeFileSync(join(qsDir, "Singleton.qml"), "import QtQuick\nQtObject { default property list<QtObject> data }\n");
            writeFileSync(join(qsDir, "qmldir"), "module Quickshell\nsingleton Quickshell 1.0 Quickshell.qml\nSingleton 1.0 Singleton.qml\n");
            writeFileSync(join(qsIoDir, "Process.qml"), "import QtQuick\nQtObject { property bool running: false; property var command: []; property var stdout: null }\n");
            writeFileSync(join(qsIoDir, "StdioCollector.qml"), "import QtQuick\nQtObject { property string text: ''; signal streamFinished() }\n");
            writeFileSync(join(qsIoDir, "qmldir"), "module Quickshell.Io\nProcess 1.0 Process.qml\nStdioCollector 1.0 StdioCollector.qml\n");
            writeFileSync(
                join(shDir, "Settings.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool loaded: false
    property string appearance: "dark"
    property bool dark: false
    property string accent: "blue"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool reduceMotion: false
    property bool uiSoundEffects: true
}
`,
            );
            spawnSync("cp", [join(ROOT, "shell/Appearance.qml"), join(shDir, "Appearance.qml")]);
            writeFileSync(
                join(shDir, "qmldir"),
                "module ShellApp\nsingleton Settings 1.0 Settings.qml\nsingleton Appearance 1.0 Appearance.qml\n",
            );
            const tst = join(tmp, "tst_appearance_sync.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import ShellApp

Item {
    width: 100; height: 100
    TestCase {
        name: "AppearanceSync"
        when: windowShown
        function test_appearance_syncs_dark() {
            // Instantiate Appearance singleton before Settings finishes loading
            verify(Appearance.accentHex() !== "");
            // 1. On Settings.loaded=true with appearance="dark" & stale dark=false -> syncs dark=true
            Settings.loaded = true;
            compare(Settings.dark, true);
            // 2. External change of ONLY appearance="light" -> syncs dark=false
            Settings.appearance = "light";
            compare(Settings.dark, false);
            // 3. External change of ONLY appearance="dark" -> syncs dark=true
            Settings.appearance = "dark";
            compare(Settings.dark, true);
            // 4. Changing to "auto" does NOT clobber current dark state (left to NightTime)
            Settings.appearance = "auto";
            compare(Settings.dark, true);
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
                throw new Error(`AppearanceSync failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::AppearanceSync::test_appearance_syncs_dark()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});
