import { describe, expect, test } from "bun:test";
// @ts-ignore — QML/ES module tested directly by bun
import * as SettingsSync from "../../shell/settings_sync.mjs";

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
});
