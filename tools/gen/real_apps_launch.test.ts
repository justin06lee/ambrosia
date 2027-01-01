import { describe, expect, test } from "bun:test";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, statSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import { join } from "path";
import { spawnSync } from "child_process";
import { ensureBuiltApps, MAC_BUILD_ROOT, MAC_BUILDABLE_APPS } from "./mac_build_helper";

const ROOT = join(import.meta.dir, "../..");
const QML_IMPORT = join(ROOT, "dist/qml");

function runRealApp(
    app: string,
    extraArgs: string[],
    scratchRoot: string,
    label: string,
    timeoutMs = 25000,
) {
    const bin = join(MAC_BUILD_ROOT, app, `ambrosia-${app}`);
    const png = join(scratchRoot, `${label}.png`);
    const appHome = join(scratchRoot, `home-${label}`);
    mkdirSync(appHome, { recursive: true });
    const t0 = performance.now();
    const res = spawnSync(bin, ["--grab", png, ...extraArgs], {
        encoding: "utf8",
        timeout: timeoutMs,
        env: {
            ...process.env,
            QT_QPA_PLATFORM: "offscreen",
            QML_IMPORT_PATH: QML_IMPORT,
            QML2_IMPORT_PATH: QML_IMPORT,
            HOME: appHome,
            XDG_CONFIG_HOME: join(appHome, "config"),
            XDG_DATA_HOME: join(appHome, "data"),
            XDG_STATE_HOME: join(appHome, "state"),
            XDG_CACHE_HOME: join(appHome, "cache"),
            KDE_NO_GLOBAL_MENU: "1",
            AMBROSIA_GRAB_DELAY_MS: "0",
        },
    });
    const ms = performance.now() - t0;
    const pngSize = existsSync(png) ? statSync(png).size : 0;
    const pngBytes = existsSync(png) ? readFileSync(png) : Buffer.alloc(0);
    const warnings = (res.stderr || "")
        .split("\n")
        .map((l) => l.trim())
        .filter(
            (l) =>
                l.length > 0 &&
                !l.includes("Populating font family aliases"),
        );
    return { status: res.status, ms, pngSize, pngBytes, warnings, stderr: res.stderr || "", stdout: res.stdout || "" };
}

describe("Real compiled apps offscreen launch, big-data first-frame & zero-warning sweep (Rounds ABZ–ACG)", () => {
    test(
        "All 9 macOS-buildable compiled binaries launch offscreen, render first frame cleanly, and emit 0 QML warnings (empty scratch homes)",
        () => {
            ensureBuiltApps(ROOT, MAC_BUILDABLE_APPS);
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abz-empty-"));
            try {
                const sampleTxt = join(tmp, "hello.txt");
                writeFileSync(sampleTxt, "Hello Ambrosia\n");

                const cases: Array<{ label: string; app: string; args: string[]; maxMs: number; minBytes: number }> = [
                    { label: "calculator-empty", app: "calculator", args: [], maxMs: 3000, minBytes: 15000 },
                    { label: "calendar-empty", app: "calendar", args: ["--store", join(tmp, "cal-e"), "--reminders", join(tmp, "rem-e")], maxMs: 3000, minBytes: 20000 },
                    { label: "reminders-empty", app: "reminders", args: ["--store", join(tmp, "rem-e2")], maxMs: 3000, minBytes: 20000 },
                    { label: "mail-empty", app: "mail", args: ["--store", join(tmp, "mail-e")], maxMs: 3000, minBytes: 35000 },
                    { label: "messages-empty", app: "messages", args: [], maxMs: 3000, minBytes: 2500 },
                    { label: "fontbook-sys", app: "fontbook", args: [], maxMs: 4000, minBytes: 40000 },
                    { label: "notes-empty", app: "notes", args: ["--store", join(tmp, "notes-e")], maxMs: 3000, minBytes: 15000 },
                    { label: "textedit-empty", app: "textedit", args: [sampleTxt], maxMs: 3000, minBytes: 4000 },
                    { label: "disk-utility-empty", app: "disk-utility", args: [], maxMs: 3000, minBytes: 10000 },
                ];

                const report: string[] = [];
                for (const c of cases) {
                    const out = runRealApp(c.app, c.args, tmp, c.label);
                    report.push(`${c.label}: ${out.ms.toFixed(0)}ms png=${out.pngSize}B warns=${out.warnings.length}`);
                    expect(out.status).toBe(0);
                    expect(out.pngSize).toBeGreaterThan(c.minBytes);
                    expect(out.ms).toBeLessThan(c.maxMs);
                    expect(out.warnings).toEqual([]);
                }
                console.log("[Round ABZ/ACG Real Binary Empty Launch]\n" + report.join("\n"));
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        120000,
    );

    test(
        "Real compiled binaries with real-schema big scratch data (TextEdit 20 MB, Notes 5k, Mail 5k, Calendar 2k, Reminders 2k) visibly render rows on screen with 0 QML warnings + refused/corrupt recovery",
        () => {
            ensureBuiltApps(ROOT, ["textedit", "notes", "mail", "calendar", "reminders"]);
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-acg-big-"));
            try {
                // Empty baselines for byte/visual divergence assertions (proving real rows rendered on screen)
                const emptyTxt = join(tmp, "empty.txt");
                writeFileSync(emptyTxt, "");
                const baseEmpty = {
                    textedit: runRealApp("textedit", [emptyTxt], tmp, "base-textedit-empty"),
                    notes: runRealApp("notes", ["--store", join(tmp, "base-notes-e")], tmp, "base-notes-empty"),
                    mail: runRealApp("mail", ["--store", join(tmp, "base-mail-e")], tmp, "base-mail-empty"),
                    calendar: runRealApp("calendar", ["--store", join(tmp, "base-cal-e"), "--reminders", join(tmp, "base-rem-e"), "--view", "month", "--day", "2026-12-15"], tmp, "base-cal-empty"),
                    reminders: runRealApp("reminders", ["--store", join(tmp, "base-rem-e2")], tmp, "base-rem-empty"),
                };

                // 20 MB plain text
                const bigTxt = join(tmp, "big20mb.txt");
                const line = "The quick brown fox jumps over the lazy dog while auditing Ambrosia TextEdit performance on large documents.\n";
                writeFileSync(bigTxt, line.repeat(1000).repeat(190));

                // 5,000 scratch emails in the real messages.json JSON-array schema that MailStore::load() reads
                const mailDir = join(tmp, "mail5000");
                mkdirSync(mailDir, { recursive: true });
                const nowSec = Math.floor(Date.now() / 1000);
                const msgs = [];
                for (let i = 0; i < 5000; i++) {
                    msgs.push({
                        id: `msg-${i}`,
                        mailbox: i % 2 === 0 ? "inbox" : "archive",
                        category: "primary",
                        sender: `Sender ${i % 40}`,
                        from: `sender${i % 40}@example.com`,
                        to: "me@ambrosia.local",
                        subject: `Quarterly Review #${i}`,
                        body: `Body text for quarterly review message ${i}.`,
                        preview: `Body text for quarterly review message ${i}.`,
                        timestamp: nowSec - i * 600,
                        dateLabel: "12/29/26",
                        read: i % 4 !== 0,
                        flagged: i % 17 === 0,
                        account: "On My Mac",
                    });
                }
                writeFileSync(join(mailDir, "messages.json"), JSON.stringify(msgs));

                // 2,000 scratch events in work.ics
                const calDir = join(tmp, "cal2000");
                mkdirSync(calDir, { recursive: true });
                const ics = ["BEGIN:VCALENDAR", "VERSION:2.0", "X-WR-CALNAME:Work", "X-APPLE-CALENDAR-COLOR:#007aff"];
                for (let i = 0; i < 2000; i++) {
                    const d = String((i % 28) + 1).padStart(2, "0");
                    const h = String((i % 12) + 8).padStart(2, "0");
                    const h2 = String((i % 12) + 9).padStart(2, "0");
                    ics.push(`BEGIN:VEVENT\nUID:ev-${i}@scratch\nSUMMARY:Meeting ${i}\nDTSTART:202612${d}T${h}0000\nDTEND:202612${d}T${h2}0000\nEND:VEVENT`);
                }
                ics.push("END:VCALENDAR\n");
                writeFileSync(join(calDir, "work.ics"), ics.join("\n"));

                // 2,000 scratch reminders in tasks.ics
                const remDir = join(tmp, "rem2000");
                mkdirSync(remDir, { recursive: true });
                const rics = ["BEGIN:VCALENDAR", "VERSION:2.0", "X-WR-CALNAME:Tasks", "X-APPLE-CALENDAR-COLOR:#ff9500"];
                for (let i = 0; i < 2000; i++) {
                    const d = String((i % 28) + 1).padStart(2, "0");
                    rics.push(`BEGIN:VTODO\nUID:td-${i}@scratch\nSUMMARY:Task item ${i}\nDUE:202612${d}T120000\nSTATUS:${i % 5 === 0 ? "COMPLETED" : "NEEDS-ACTION"}\nEND:VTODO`);
                }
                rics.push("END:VCALENDAR\n");
                writeFileSync(join(remDir, "tasks.ics"), rics.join("\n"));

                // Seed the 5,000-file Notes tree lazily AFTER mail-5000 runs so Mail's
                // startup QSettings/mail.conf fsync on macOS APFS does not stall flushing
                // 5,000 unrelated .md inode creations from this test harness.
                const notesDir = join(tmp, "notes5000");
                const seedNotes5000 = () => {
                    const notesSub = join(notesDir, "Notes");
                    mkdirSync(notesSub, { recursive: true });
                    for (let i = 0; i < 5000; i++) {
                        writeFileSync(
                            join(notesSub, `note-${String(i).padStart(4, "0")}.md`),
                            `# Quarterly Note ${i}\n\nDetailed body text for note ${i} with #tag${i % 20}.\n`,
                        );
                    }
                };

                const bigCases: Array<{
                    label: string;
                    app: keyof typeof baseEmpty;
                    args: string[];
                    maxMs: number;
                    minDeltaBytes: number;
                    prepare?: () => void;
                }> = [
                    { label: "textedit-20mb", app: "textedit", args: [bigTxt], maxMs: 2500, minDeltaBytes: 80000 },
                    { label: "mail-5000", app: "mail", args: ["--store", mailDir], maxMs: 2500, minDeltaBytes: 30000 },
                    { label: "calendar-2000", app: "calendar", args: ["--store", calDir, "--reminders", remDir, "--view", "month", "--day", "2026-12-15"], maxMs: 1000, minDeltaBytes: 20000 },
                    { label: "reminders-2000", app: "reminders", args: ["--store", remDir], maxMs: 1000, minDeltaBytes: 30000 },
                    { label: "notes-5000", app: "notes", args: ["--store", notesDir], maxMs: 1000, minDeltaBytes: 50000, prepare: seedNotes5000 },
                ];

                const report: string[] = [];
                for (const c of bigCases) {
                    if (c.prepare) c.prepare();
                    const out = runRealApp(c.app, c.args, tmp, c.label);
                    const base = baseEmpty[c.app];
                    const delta = out.pngSize - base.pngSize;
                    report.push(`${c.label}: ${out.ms.toFixed(0)}ms png=${out.pngSize}B (empty=${base.pngSize}B, +${delta}B) warns=${out.warnings.length}`);
                    expect(out.status).toBe(0);
                    expect(out.warnings).toEqual([]);
                    expect(out.ms).toBeLessThan(c.maxMs);
                    // Prove real seeded rows/text rendered on screen (not an empty window matching empty baseline)
                    expect(out.pngBytes.equals(base.pngBytes)).toBe(false);
                    expect(delta).toBeGreaterThan(c.minDeltaBytes);
                }

                // Refused/corrupt cases: TextEdit nonexistent file + Mail corrupt messages.json
                const missingRes = runRealApp("textedit", [join(tmp, "does-not-exist.txt")], tmp, "textedit-missing");
                expect(missingRes.status).toBe(0);
                expect(missingRes.pngSize).toBeGreaterThan(2000);
                expect(missingRes.warnings).toEqual([]);
                report.push(`textedit-missing (refused): ${missingRes.ms.toFixed(0)}ms warns=0`);

                const badMailDir = join(tmp, "mail-corrupt");
                mkdirSync(badMailDir, { recursive: true });
                writeFileSync(join(badMailDir, "messages.json"), "{not-valid-json!!!");
                const corruptMail = runRealApp("mail", ["--store", badMailDir], tmp, "mail-corrupt");
                expect(corruptMail.status).toBe(0);
                expect(corruptMail.pngSize).toBeGreaterThan(35000);
                expect(corruptMail.warnings).toEqual([]);
                // Corrupt messages.json must remain untouched on disk (never overwritten with Welcome message)
                expect(readFileSync(join(badMailDir, "messages.json"), "utf8")).toBe("{not-valid-json!!!");
                report.push(`mail-corrupt (refused): ${corruptMail.ms.toFixed(0)}ms png=${corruptMail.pngSize}B warns=0`);

                console.log("[Round ACG Real Binary Big-Data (Verified Non-Empty Pixels) & Refused]\n" + report.join("\n"));
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        120000,
    );
});
