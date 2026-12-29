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
    // Mode: "auto" delivers immediately on start; "manual" lets tests interleave stop/start & late callbacks.
    property bool manualProbe: false
    property string nextProbeKind: "OK" // "OK" | "SECRET" | "NO_TOOL" | "ERR" | "EMPTY" | "GARBAGE"
    property string nextProbeBodyOverride: ""
    property var lastProc: null
    property int startedSeq: 0
    property string startedBody: ""
    property bool emitStaleOnStop: false
    property string staleOnStopPayload: ""
    function execDetached(cmd) {}
}
`,
            );
            writeFileSync(join(qsIoDir, "qmldir"), "module Quickshell.Io\nProcess 1.0 Process.qml\nStdioCollector 1.0 StdioCollector.qml\nSplitParser 1.0 SplitParser.qml\n");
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
                join(qsIoDir, "SplitParser.qml"),
                `import QtQuick
QtObject {
    signal read(string data)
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
    property int activeSeq: 0
    function deliver(payload) {
        if (!stdout || typeof stdout.streamFinished !== "function") return;
        stdout.text = payload;
        stdout.streamFinished();
    }
    onRunningChanged: {
        if (!stdout || typeof stdout.streamFinished !== "function")
            return;
        Quickshell.lastProc = this;
        if (!running) {
            if (Quickshell.emitStaleOnStop && stdout) {
                const p = Quickshell.staleOnStopPayload;
                Quickshell.emitStaleOnStop = false;
                stdout.text = p;
                stdout.streamFinished();
            }
            return;
        }
        const seq = command.length >= 5 ? Number(command[4]) : 0;
        activeSeq = seq;
        Quickshell.startedSeq = seq;
        if (Quickshell.manualProbe)
            return;
        const body = Quickshell.nextProbeBodyOverride !== "" ? Quickshell.nextProbeBodyOverride : Quickshell.clipboardText;
        let out = "";
        if (Quickshell.nextProbeKind === "OK") out = "OK:" + seq + "\\n" + body;
        else if (Quickshell.nextProbeKind === "SECRET") out = "SECRET:" + seq + "\\n";
        else if (Quickshell.nextProbeKind === "NO_TOOL") out = "NO_TOOL:" + seq + "\\n";
        else if (Quickshell.nextProbeKind === "ERR") out = "ERR:" + seq + "\\n";
        else if (Quickshell.nextProbeKind === "GARBAGE") out = "unexpected error\\n";
        else out = "";
        running = false;
        deliver(out);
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
            writeFileSync(
                join(shDir, "Session.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    function copyText(t) { Quickshell.clipboardText = String(t ?? ""); }
}
`,
            );
            symlinkSync(join(ROOT, "shell/clipboard_history.mjs"), join(shDir, "clipboard_history.mjs"));
            symlinkSync(join(ROOT, "shell/ClipboardHistory.qml"), join(shDir, "ClipboardHistory.qml"));
            writeFileSync(
                join(shDir, "qmldir"),
                "module ShellTest\nsingleton Settings 1.0 Settings.qml\nsingleton Session 1.0 Session.qml\nsingleton ClipboardHistory 1.0 ClipboardHistory.qml\n",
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

            // Round VH + VQ: fail-closed on SECRET, EMPTY, NO_TOOL, ERR, and GARBAGE
            for (const kind of ["SECRET", "EMPTY", "NO_TOOL", "ERR", "GARBAGE"]) {
                Quickshell.nextProbeKind = kind;
                Quickshell.clipboardText = "blocked-" + kind + "-value";
                compare(ClipboardHistory.count, 2);
            }

            // Round VQ: clipboard changed between probe body and current clipboard -> MUST NOT record!
            Quickshell.nextProbeKind = "OK";
            Quickshell.nextProbeBodyOverride = "earlier-clip-A";
            Quickshell.clipboardText = "newer-secret-B";
            compare(ClipboardHistory.count, 2);
            Quickshell.nextProbeBodyOverride = "";

            // Round VQ: rapid copy A followed immediately by secret B!
            // Stopping probe A emits A's stale OK:<seqA> + newline + copy A (while pendingText is already secret B),
            // and probe B then finishes with SECRET:<seqB>. Neither A's stale OK nor secret B may record secret B!
            Quickshell.manualProbe = true;
            Quickshell.clipboardText = "copy-A-public";
            const seqA = Quickshell.startedSeq;
            verify(seqA > 0);
            // Prepare stale emission when copy B stops probe A
            Quickshell.emitStaleOnStop = true;
            Quickshell.staleOnStopPayload = "OK:" + seqA + "\\ncopy-A-public";
            Quickshell.clipboardText = "secret-B-keepass";
            const seqB = Quickshell.startedSeq;
            verify(seqB > seqA);
            compare(ClipboardHistory.count, 2); // stale OK from A did NOT record secret B!
            // Also simulate empty streamFinished on stop before B answers
            Quickshell.lastProc.deliver("");
            compare(ClipboardHistory.count, 2);
            // Probe B now answers SECRET:<seqB>
            Quickshell.lastProc.running = false;
            Quickshell.lastProc.deliver("SECRET:" + seqB + "\\n");
            compare(ClipboardHistory.count, 2);

            // Also simulate clipboard mutating after probe C starts before probe C answers OK:<seqC> + newline + copy-C
            Quickshell.clipboardText = "copy-C-before-mutation";
            const seqC = Quickshell.startedSeq;
            Quickshell.lastProc.running = false;
            // Mutate clipboard without firing a new OK for C (direct property set triggers D, so test stale C answer after D)
            Quickshell.clipboardText = "copy-D-secret";
            const seqD = Quickshell.startedSeq;
            Quickshell.lastProc.deliver("OK:" + seqC + "\\ncopy-C-before-mutation");
            compare(ClipboardHistory.count, 2);
            Quickshell.lastProc.running = false;
            Quickshell.lastProc.deliver("SECRET:" + seqD + "\\n");
            compare(ClipboardHistory.count, 2);

            // Normal clipboard copy (exact OK:<seq> + newline + text matching current clipboard) IS recorded!
            Quickshell.manualProbe = false;
            Quickshell.nextProbeKind = "OK";
            Quickshell.clipboardText = "normal public text";
            compare(ClipboardHistory.count, 3);
            compare(ClipboardHistory.entries[0].text, "normal public text");

            // Round WI: Clipboard text ending in 1 or 2 newlines MUST preserve exact trailing newlines and be recorded!
            Quickshell.clipboardText = "line\\n";
            compare(ClipboardHistory.count, 4);
            compare(ClipboardHistory.entries[0].text, "line\\n");
            Quickshell.clipboardText = "line\\n\\n";
            compare(ClipboardHistory.count, 5);
            compare(ClipboardHistory.entries[0].text, "line\\n\\n");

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

            // Real shell probe script tested with a fake wl-paste binary on PATH (and missing wl-paste)
            const binDir = join(tmp, "fakebin");
            mkdirSync(binDir, { recursive: true });
            const fakeWlPaste = join(binDir, "wl-paste");
            writeFileSync(
                fakeWlPaste,
                `#!/bin/sh
if [ "$FAKE_MODE" = "fail" ]; then exit 1; fi
if [ "$1" = "--list-types" ]; then
  if [ "$FAKE_MODE" = "secret" ]; then printf "text/plain\\nx-kde-passwordManagerHint\\n"; exit 0; fi
  if [ "$FAKE_MODE" = "secret-empty" ]; then printf "text/plain\\nx-kde-passwordManagerHint\\n"; exit 0; fi
  if [ "$FAKE_MODE" = "race-secret-second" ]; then
    if [ -f "$FAKE_FLAG" ]; then printf "text/plain\\nx-kde-passwordManagerHint\\n"; exit 0; fi
    touch "$FAKE_FLAG"
    printf "text/plain\\n"; exit 0
  fi
  printf "text/plain\\n"; exit 0
fi
if [ "$1" = "--no-newline" ] && [ "$2" = "--type" ] && [ "$3" = "x-kde-passwordManagerHint" ]; then
  if [ "$FAKE_MODE" = "secret-empty" ]; then exit 0; fi
  printf "secret"
  exit 0
fi
if [ "$1" = "--no-newline" ]; then
  printf "%s" "$FAKE_BODY"
  exit 0
fi
exit 1
`,
                { mode: 0o755 },
            );
            const runProbe = (seq: number, envExtra: Record<string, string>, includeBin = true) => {
                const env = {
                    ...process.env,
                    PATH: includeBin ? `${binDir}:/usr/bin:/bin` : "/usr/bin:/bin",
                    ...envExtra,
                };
                const p = spawnSync("/bin/sh", ["-c", (ClipHist as any).CLIPBOARD_PROBE_SCRIPT, "sh", String(seq)], {
                    encoding: "utf8",
                    env,
                });
                expect(p.status).toBe(0);
                return p.stdout;
            };
            // Missing wl-paste -> NO_TOOL -> fail-closed
            const noToolOut = runProbe(1, {}, false);
            expect((ClipHist as any).parseSafeProbeOutput(noToolOut, 1).ok).toBe(false);
            // wl-paste fails -> ERR -> fail-closed
            const errOut = runProbe(2, { FAKE_MODE: "fail" });
            expect((ClipHist as any).parseSafeProbeOutput(errOut, 2).ok).toBe(false);
            // secret hint -> SECRET -> fail-closed
            const secOut = runProbe(3, { FAKE_MODE: "secret", FAKE_BODY: "pw123" });
            expect((ClipHist as any).parseSafeProbeOutput(secOut, 3).ok).toBe(false);
            // empty secret hint -> SECRET -> fail-closed
            const secEmptyOut = runProbe(4, { FAKE_MODE: "secret-empty", FAKE_BODY: "pw123" });
            expect((ClipHist as any).parseSafeProbeOutput(secEmptyOut, 4).ok).toBe(false);
            // clipboard turns secret between --list-types #1 and #2 -> SECRET -> fail-closed
            const raceOut = runProbe(5, { FAKE_MODE: "race-secret-second", FAKE_FLAG: join(tmp, "flag"), FAKE_BODY: "pw-race" });
            expect((ClipHist as any).parseSafeProbeOutput(raceOut, 5).ok).toBe(false);
            // clean clip -> OK:<seq>\n<body>
            const okOut = runProbe(6, { FAKE_MODE: "ok", FAKE_BODY: "hello world" });
            const okParsed = (ClipHist as any).parseSafeProbeOutput(okOut, 6);
            expect(okParsed).toEqual({ ok: true, seq: 6, text: "hello world" });
            // Round WI: trailing newlines (1 and 2) and trailing sentinel char 'X' MUST be preserved byte-for-byte!
            const nl1Out = runProbe(8, { FAKE_MODE: "ok", FAKE_BODY: "line\n" });
            expect((ClipHist as any).parseSafeProbeOutput(nl1Out, 8)).toEqual({ ok: true, seq: 8, text: "line\n" });
            const nl2Out = runProbe(9, { FAKE_MODE: "ok", FAKE_BODY: "line\n\n" });
            expect((ClipHist as any).parseSafeProbeOutput(nl2Out, 9)).toEqual({ ok: true, seq: 9, text: "line\n\n" });
            const endsXOut = runProbe(10, { FAKE_MODE: "ok", FAKE_BODY: "FOOX" });
            expect((ClipHist as any).parseSafeProbeOutput(endsXOut, 10)).toEqual({ ok: true, seq: 10, text: "FOOX" });
            // wrong sequence -> rejected
            expect((ClipHist as any).parseSafeProbeOutput(okOut, 7).ok).toBe(false);

            // Unit assertions on password-manager MIME hint helpers & PKGBUILD wl-clipboard dep
            expect((ClipHist as any).hasPasswordManagerHint("text/plain\nx-kde-passwordManagerHint\n", "secret")).toBe(true);
            expect((ClipHist as any).hasPasswordManagerHint("text/plain\nx-kde-passwordManagerHint\n", "")).toBe(true);
            expect((ClipHist as any).hasPasswordManagerHint("text/plain\nx-kde-passwordManagerHint\n", "public")).toBe(false);
            expect((ClipHist as any).hasPasswordManagerHint("text/plain\ntext/html\n", "secret")).toBe(false);
            expect((ClipHist as any).isSecretProbeOutput("SECRET:1\n")).toBe(true);
            expect((ClipHist as any).isSecretProbeOutput("OK:1\nhello")).toBe(false);
            expect(readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8")).toMatch(/package_ambrosia-shell\(\)[\s\S]*?wl-clipboard/);
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round ACS: pure-JS decodeBase64Utf8 handles Korean/emoji/files cleanly and pushRichClip tracks images/files/eviction", () => {
        const samples = [
            "Ambrosia Clipboard Text 2026",
            "안녕하세요 클립보드 테스트 2026",
            "Hello 🚀🔥 café 한글",
            "file:///home/alarm/Documents/한글%20보고서.txt\r\n",
        ];
        for (const s of samples) {
            const b64 = Buffer.from(s, "utf8").toString("base64");
            expect((ClipHist as any).decodeBase64Utf8(b64)).toBe(s);
        }
        expect((ClipHist as any).decodeBase64Utf8("")).toBe("");
        // Rich Files + Image + maxItems eviction
        let r = (ClipHist as any).pushRichClip([], { kind: "Image", imagePath: "/run/ambrosia-clip/a.png", mime: "image/png", byteSize: 203 }, 1000, { maxItems: 2 });
        expect(r.entries[0].kind).toBe("Image");
        expect(r.entries[0].preview).toBe("Image (PNG · 203 B)");
        r = (ClipHist as any).pushRichClip(r.entries, { kind: "Files", text: "file:///tmp/clip-report.txt\r\n" }, 2000, { maxItems: 2 });
        expect(r.entries[0].kind).toBe("Files");
        expect(r.entries[0].preview).toBe("clip-report.txt");
        r = (ClipHist as any).pushRichClip(r.entries, { kind: "Image", imagePath: "/run/ambrosia-clip/b.png", mime: "image/png", byteSize: 4096 }, 3000, { maxItems: 2 });
        expect(r.entries.length).toBe(2);
        expect(r.evictedPaths).toEqual(["/run/ambrosia-clip/a.png"]);
    });
});
