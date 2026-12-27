import { describe, expect, test } from "bun:test";
import { spawnSync } from "node:child_process";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
// @ts-ignore JS module imported by Quickshell QML
import * as ClipHist from "../../shell/clipboard_history.mjs";

const ROOT = resolve(import.meta.dir, "../..");

describe("Spotlight Clipboard History", () => {
    test("pushes, deduplicates, truncates, and expires entries older than 8 hours", () => {
        const t0 = 1_700_000_000_000;
        let list: any[] = [];
        list = ClipHist.pushClip(list, "   ", t0);
        expect(list).toEqual([]);

        list = ClipHist.pushClip(list, "hello world", t0);
        list = ClipHist.pushClip(list, "line one\nline two", t0 + 60_000);
        list = ClipHist.pushClip(list, "hello world", t0 + 120_000);
        expect(list.length).toBe(2);
        expect(list[0].text).toBe("hello world");
        expect(list[1].meta).toBe("2 lines · 17 chars");

        const expired = ClipHist.pruneClips(list, t0 + 9 * 3600 * 1000);
        expect(expired).toEqual([]);
    });

    test("supports explicit clip/cb queries and general substring search", () => {
        const now = 1_700_000_600_000;
        let list: any[] = [];
        list = ClipHist.pushClip(list, "https://ambrosia.os/docs", now - 300_000);
        list = ClipHist.pushClip(list, "npm run dev", now - 30_000);

        const all = ClipHist.searchClips(list, "clip", now);
        expect(all.explicit).toBe(true);
        expect(all.items.length).toBe(2);
        expect(all.items[0].detail).toContain("Just now");
        expect(all.items[1].detail).toContain("5m ago");

        const filtered = ClipHist.searchClips(list, "cb docs", now);
        expect(filtered.explicit).toBe(true);
        expect(filtered.items.length).toBe(1);
        expect(filtered.items[0].text).toBe("https://ambrosia.os/docs");

        const implicit = ClipHist.searchClips(list, "ambrosia.os", now);
        expect(implicit.explicit).toBe(false);
        expect(implicit.items.length).toBe(1);
        expect(implicit.items[0].detail).toContain("Clipboard");

        const tooShort = ClipHist.searchClips(list, "ab", now);
        expect(tooShort.items).toEqual([]);
    });

    test("classifies URL, Color, Email, and Path clips and filters by kind via clip <kind>", () => {
        const now = 1_700_000_900_000;
        let list: any[] = [];
        list = ClipHist.pushClip(list, "https://ambrosia.os", now - 60_000);
        list = ClipHist.pushClip(list, "#007aff", now - 40_000);
        list = ClipHist.pushClip(list, "hi@ambrosia.os", now - 20_000);
        list = ClipHist.pushClip(list, "~/Documents/Spec.md", now - 10_000);

        expect(list[0].kind).toBe("Path");
        expect(list[0].meta).toContain("Path ·");
        expect(list[1].kind).toBe("Email");
        expect(list[2].kind).toBe("Color");
        expect(list[3].kind).toBe("URL");

        const colors = ClipHist.searchClips(list, "clip color", now);
        expect(colors.items.map((i: any) => i.text)).toEqual(["#007aff"]);
        const urls = ClipHist.searchClips(list, "cb url", now);
        expect(urls.items.map((i: any) => i.text)).toEqual(["https://ambrosia.os"]);

        list = ClipHist.pushClip(list, "oklch(0.65 0.22 255)", now - 5_000);
        list = ClipHist.pushClip(list, "550e8400-e29b-41d4-a716-446655440000", now - 4_000);
        list = ClipHist.pushClip(list, "192.168.1.42:8080", now - 3_000);
        list = ClipHist.pushClip(list, "+1 (415) 555-0199", now - 2_000);
        expect(list[0].kind).toBe("Phone");
        expect(list[1].kind).toBe("IP");
        expect(list[2].kind).toBe("UUID");
        expect(list[3].kind).toBe("Color");
        expect(ClipHist.searchClips(list, "clip colors", now).items.length).toBe(2);
        expect(ClipHist.searchClips(list, "clip phones", now).items.map((i: any) => i.text)).toEqual(["+1 (415) 555-0199"]);
    });

    test("skips PEM private keys, API tokens, JWTs, and credential URLs and supports multi-token/JSON clip search", () => {
        const now = 1_700_000_900_000;
        const secrets = [
            "-----BEGIN OPENSSH PRIVATE KEY-----\nb3BlbnNzaC1rZXktdjE=\n-----END OPENSSH PRIVATE KEY-----",
            "AKIAIOSFODNN7EXAMPLE",
            "ghp_1234567890abcdefghij1234567890abcd",
            "sk_live_51H1234567890abcdef1234",
            "sk-ant-api03-1234567890abcdefghij1234567890",
            "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.abc123def456ghi789",
            "Bearer supersecretapitokenvalue1234567890",
            "https://alice:hunter2@db.example.com/app",
        ];
        for (const sec of secrets) {
            expect(ClipHist.isSensitiveClip(sec)).toBe(true);
            expect(ClipHist.pushClip([], sec, now)).toEqual([]);
        }
        const safe = ClipHist.pushClip([], "hello", Number.NaN, null as any);
        expect(safe.length).toBe(1);
        expect(Number.isFinite(safe[0].ts)).toBe(true);

        let list: any[] = [];
        list = ClipHist.pushClip(list, '{"theme":"dark","accent":"blue"}', now - 20_000);
        list = ClipHist.pushClip(list, "https://github.com/justin06lee/ambrosia", now - 10_000);
        list = ClipHist.pushClip(list, "https://example.com/docs", now - 5_000);
        expect(list[2].kind).toBe("JSON");
        expect(ClipHist.searchClips(list, "clip json accent", now).items.length).toBe(1);
        expect(ClipHist.searchClips(list, "clip url github", now).items.map((i: any) => i.text)).toEqual([
            "https://github.com/justin06lee/ambrosia",
        ]);
        expect(ClipHist.searchClips(list, "clip url -example", now).items.map((i: any) => i.text)).toEqual([
            "https://github.com/justin06lee/ambrosia",
        ]);
    });

    test("Round VA: honors searchClipboard, searchClipboardDuration (30m/8h/7d), and searchClipboardClearedAt in real ClipboardHistory.qml", () => {
        // 1. Duration helper parses 30m / 8h / 7d and falls back safely to 8h
        expect(typeof (ClipHist as any).durationToMaxAgeMs).toBe("function");
        expect((ClipHist as any).durationToMaxAgeMs("30m")).toBe(30 * 60 * 1000);
        expect((ClipHist as any).durationToMaxAgeMs("8h")).toBe(8 * 60 * 60 * 1000);
        expect((ClipHist as any).durationToMaxAgeMs("7d")).toBe(7 * 24 * 60 * 60 * 1000);
        expect((ClipHist as any).durationToMaxAgeMs("bogus")).toBe(8 * 60 * 60 * 1000);

        const now = 1_700_000_000_000;
        let list: any[] = [];
        list = ClipHist.pushClip(list, "two hours old", now - 2 * 3600 * 1000, { maxAgeMs: (ClipHist as any).durationToMaxAgeMs("7d") });
        list = ClipHist.pushClip(list, "ten minutes old", now - 10 * 60 * 1000, { maxAgeMs: (ClipHist as any).durationToMaxAgeMs("7d") });
        expect(ClipHist.searchClips(list, "clip", now, (ClipHist as any).durationToMaxAgeMs("8h")).items.length).toBe(2);
        expect(ClipHist.searchClips(list, "clip", now, (ClipHist as any).durationToMaxAgeMs("30m")).items.map((i: any) => i.text)).toEqual([
            "ten minutes old",
        ]);

        // 2. Real shell/ClipboardHistory.qml driven in qmltestrunner with fake Quickshell + Quickshell.Io + Settings singletons
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-cliphist-"));
        try {
            const qsDir = join(tmp, "Quickshell");
            const qsIoDir = join(tmp, "Quickshell", "Io");
            const shDir = join(tmp, "ShellTest");
            mkdirSync(qsDir, { recursive: true });
            mkdirSync(qsIoDir, { recursive: true });
            mkdirSync(shDir, { recursive: true });
            writeFileSync(join(qsDir, "qmldir"), "module Quickshell\nsingleton Quickshell 1.0 Quickshell.qml\n");
            writeFileSync(
                join(qsDir, "Quickshell.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property string clipboardText: ""
    property string nextProbeResult: "OK"
}
`,
            );
            writeFileSync(join(qsIoDir, "qmldir"), "module Quickshell.Io\nProcess 1.0 Process.qml\nStdioCollector 1.0 StdioCollector.qml\n");
            writeFileSync(
                join(qsIoDir, "StdioCollector.qml"),
                `import QtQuick
QtObject {
    property string text: ""
    signal streamFinished()
}
`,
            );
            writeFileSync(
                join(qsIoDir, "Process.qml"),
                `import QtQuick
import Quickshell
QtObject {
    property var command: []
    property var stdout: null
    property bool running: false
    onRunningChanged: {
        if (running && stdout) {
            stdout.text = Quickshell.nextProbeResult;
            running = false;
            stdout.streamFinished();
        }
    }
}
`,
            );
            writeFileSync(
                join(shDir, "Settings.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property var searchOff: []
    property bool searchClipboard: true
    property string searchClipboardDuration: "8h"
    property double searchClipboardClearedAt: 0
}
`,
            );
            symlinkSync(join(ROOT, "shell/clipboard_history.mjs"), join(shDir, "clipboard_history.mjs"));
            symlinkSync(join(ROOT, "shell/ClipboardHistory.qml"), join(shDir, "ClipboardHistory.qml"));
            writeFileSync(
                join(shDir, "qmldir"),
                "module ShellTest\nsingleton Settings 1.0 Settings.qml\nsingleton ClipboardHistory 1.0 ClipboardHistory.qml\n",
            );
            const tst = join(tmp, "tst_cliphist.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Quickshell
import ShellTest

Item {
    width: 100; height: 100
    TestCase {
        name: "RealClipboardHistory"
        when: windowShown
        function test_settings_controls() {
            // Recording works when enabled
            ClipboardHistory.record("first copied line");
            ClipboardHistory.record("second copied line");
            compare(ClipboardHistory.count, 2);

            // Round VH: Clipboard copy with x-kde-passwordManagerHint=secret MUST NOT be recorded!
            Quickshell.nextProbeResult = "SECRET";
            Quickshell.clipboardText = "my-keepass-password-123";
            compare(ClipboardHistory.count, 2);
            // Normal clipboard copy (probe returns OK) IS recorded!
            Quickshell.nextProbeResult = "OK";
            Quickshell.clipboardText = "normal public text";
            compare(ClipboardHistory.count, 3);
            compare(ClipboardHistory.entries[0].text, "normal public text");

            // Bumping searchClipboardClearedAt (from System Settings -> Clear Clipboard History) clears live history!
            Settings.searchClipboardClearedAt = Date.now();
            compare(ClipboardHistory.count, 0);

            // Inject one 2-hour-old entry and one fresh entry; changing duration 8h -> 30m immediately prunes the old one!
            const now = Date.now();
            ClipboardHistory.entries = [
                { text: "fresh", kind: "", preview: "fresh", meta: "5 chars", ts: now - 5 * 60 * 1000 },
                { text: "stale-2h", kind: "", preview: "stale-2h", meta: "8 chars", ts: now - 2 * 3600 * 1000 }
            ];
            compare(ClipboardHistory.count, 2);
            Settings.searchClipboardDuration = "30m";
            compare(ClipboardHistory.count, 1);
            compare(ClipboardHistory.entries[0].text, "fresh");

            // Turning searchClipboard OFF immediately clears AND blocks future copies!
            Settings.searchClipboard = false;
            compare(ClipboardHistory.enabled, false);
            compare(ClipboardHistory.count, 0);
            ClipboardHistory.record("secret copied while off");
            compare(ClipboardHistory.count, 0);

            // Turning searchClipboard back ON allows new copies without reviving cleared ones
            Settings.searchClipboard = true;
            compare(ClipboardHistory.enabled, true);
            compare(ClipboardHistory.count, 0);
            ClipboardHistory.record("after re-enable");
            compare(ClipboardHistory.count, 1);
        }
    }
}
`,
            );
            const res = spawnSync(
                "/opt/homebrew/bin/qmltestrunner",
                ["-platform", "offscreen", "-import", tmp, "-input", tst],
                { encoding: "utf8", timeout: 20000 },
            );
            if (res.status !== 0)
                throw new Error(`RealClipboardHistory failed:\nstdout=${res.stdout}\nstderr=${res.stderr}`);
            expect(res.stdout).toContain("PASS   : qmltestrunner::RealClipboardHistory::test_settings_controls()");

            // Unit assertions on password-manager MIME hint helpers
            expect((ClipHist as any).hasPasswordManagerHint("text/plain\nx-kde-passwordManagerHint\n", "secret")).toBe(true);
            expect((ClipHist as any).hasPasswordManagerHint("text/plain\nx-kde-passwordManagerHint\n", "")).toBe(true);
            expect((ClipHist as any).hasPasswordManagerHint("text/plain\nx-kde-passwordManagerHint\n", "public")).toBe(false);
            expect((ClipHist as any).hasPasswordManagerHint("text/plain\ntext/html\n", "secret")).toBe(false);
            expect((ClipHist as any).isSecretProbeOutput("SECRET\n")).toBe(true);
            expect((ClipHist as any).isSecretProbeOutput("OK\n")).toBe(false);
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});
