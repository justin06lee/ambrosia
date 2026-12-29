import { describe, expect, test } from "bun:test";
import { existsSync, mkdirSync, mkdtempSync, rmSync, statSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import { join } from "path";
import { spawnSync } from "child_process";

const ROOT = join(import.meta.dir, "../..");
const BUILD_ROOT = "/tmp/ambrosia-mac-build";
const QML_IMPORT = join(ROOT, "dist/qml");

const BUILT_APPS = [
    "calculator",
    "calendar",
    "reminders",
    "mail",
    "messages",
    "fontbook",
    "notes",
    "textedit",
    "disk-utility",
] as const;

function hasBuiltApps(): boolean {
    return BUILT_APPS.every((app) => existsSync(join(BUILD_ROOT, app, `ambrosia-${app}`)));
}

const realAppTest = test.skipIf(!hasBuiltApps());

function runRealApp(
    app: string,
    extraArgs: string[],
    scratchRoot: string,
    label: string,
    timeoutMs = 25000,
) {
    const bin = join(BUILD_ROOT, app, `ambrosia-${app}`);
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
    const warnings = (res.stderr || "")
        .split("\n")
        .map((l) => l.trim())
        .filter(
            (l) =>
                l.length > 0 &&
                !l.includes("Populating font family aliases"),
        );
    return { status: res.status, ms, pngSize, warnings, stderr: res.stderr || "", stdout: res.stdout || "" };
}

describe("Real compiled apps offscreen launch, big-data first-frame & zero-warning sweep (Rounds ABZ–ACA)", () => {
    realAppTest(
        "All 9 macOS-buildable compiled binaries launch offscreen, render first frame cleanly, and emit 0 QML warnings (empty scratch homes)",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abz-empty-"));
            try {
                const sampleTxt = join(tmp, "hello.txt");
                writeFileSync(sampleTxt, "Hello Ambrosia\n");

                const cases: Array<{ label: string; app: string; args: string[]; maxMs: number }> = [
                    { label: "calculator-empty", app: "calculator", args: [], maxMs: 3000 },
                    { label: "calendar-empty", app: "calendar", args: ["--store", join(tmp, "cal-e"), "--reminders", join(tmp, "rem-e")], maxMs: 3000 },
                    { label: "reminders-empty", app: "reminders", args: ["--store", join(tmp, "rem-e2")], maxMs: 3000 },
                    { label: "mail-empty", app: "mail", args: ["--store", join(tmp, "mail-e")], maxMs: 3000 },
                    { label: "messages-empty", app: "messages", args: [], maxMs: 3000 },
                    { label: "fontbook-sys", app: "fontbook", args: [], maxMs: 4000 },
                    { label: "notes-empty", app: "notes", args: ["--store", join(tmp, "notes-e")], maxMs: 3000 },
                    { label: "textedit-empty", app: "textedit", args: [sampleTxt], maxMs: 3000 },
                    { label: "disk-utility-empty", app: "disk-utility", args: [], maxMs: 3000 },
                ];

                const report: string[] = [];
                for (const c of cases) {
                    const out = runRealApp(c.app, c.args, tmp, c.label);
                    report.push(`${c.label}: ${out.ms.toFixed(0)}ms png=${out.pngSize}B warns=${out.warnings.length}`);
                    expect(out.status).toBe(0);
                    expect(out.pngSize).toBeGreaterThan(2000);
                    expect(out.ms).toBeLessThan(c.maxMs);
                    expect(out.warnings).toEqual([]);
                }
                console.log("[Round ABZ Real Binary Empty Launch]\n" + report.join("\n"));
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        60000,
    );

    realAppTest(
        "Real compiled binaries with big scratch data (TextEdit 20 MB, Notes 5k, Mail 5k, Calendar 2k, Reminders 2k) stay fast with 0 QML warnings + refused/corrupt recovery",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abz-big-"));
            try {
                // 20 MB plain text
                const bigTxt = join(tmp, "big20mb.txt");
                const line = "The quick brown fox jumps over the lazy dog while auditing Ambrosia TextEdit performance on large documents.\n";
                writeFileSync(bigTxt, line.repeat(1000).repeat(190));

                // 5,000 scratch .md notes
                const notesDir = join(tmp, "notes5000");
                mkdirSync(notesDir, { recursive: true });
                for (let i = 0; i < 5000; i++) {
                    writeFileSync(
                        join(notesDir, `note-${String(i).padStart(4, "0")}.md`),
                        `# Note ${i}\n\nBody text for note ${i} with #tag${i % 20}.\n`,
                    );
                }

                // 5,000 scratch emails
                const mailDir = join(tmp, "mail5000");
                mkdirSync(mailDir, { recursive: true });
                const msgs = [];
                for (let i = 0; i < 5000; i++) {
                    msgs.push({
                        id: `m${i}`,
                        accountId: "acc1",
                        mailbox: i % 4 === 0 ? "inbox" : "archive",
                        from: `Sender ${i % 40} <sender${i % 40}@example.com>`,
                        to: ["me@example.com"],
                        subject: `Subject ${i} quarterly review`,
                        snippet: `Snippet ${i}`,
                        body: `Body ${i}`,
                        date: `2026-12-${String((i % 28) + 1).padStart(2, "0")}T${String(i % 24).padStart(2, "0")}:15:00Z`,
                        unread: i % 5 === 0,
                        flagged: false,
                    });
                }
                writeFileSync(
                    join(mailDir, "store.json"),
                    JSON.stringify({ accounts: [{ id: "acc1", name: "Scratch", email: "me@example.com" }], messages: msgs, mailboxes: [] }),
                );

                // 2,000 scratch events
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

                // 2,000 scratch reminders
                const remDir = join(tmp, "rem2000");
                mkdirSync(remDir, { recursive: true });
                const rics = ["BEGIN:VCALENDAR", "VERSION:2.0", "X-WR-CALNAME:Tasks", "X-APPLE-CALENDAR-COLOR:#ff9500"];
                for (let i = 0; i < 2000; i++) {
                    const d = String((i % 28) + 1).padStart(2, "0");
                    rics.push(`BEGIN:VTODO\nUID:td-${i}@scratch\nSUMMARY:Task item ${i}\nDUE:202612${d}T120000\nSTATUS:${i % 5 === 0 ? "COMPLETED" : "NEEDS-ACTION"}\nEND:VTODO`);
                }
                rics.push("END:VCALENDAR\n");
                writeFileSync(join(remDir, "tasks.ics"), rics.join("\n"));

                const bigCases: Array<{ label: string; app: string; args: string[]; maxMs: number }> = [
                    { label: "textedit-20mb", app: "textedit", args: [bigTxt], maxMs: 2500 },
                    { label: "notes-5000", app: "notes", args: ["--store", notesDir], maxMs: 3000 },
                    { label: "mail-5000", app: "mail", args: ["--store", mailDir], maxMs: 2500 },
                    { label: "calendar-2000", app: "calendar", args: ["--store", calDir, "--reminders", remDir, "--view", "month", "--day", "2026-12-15"], maxMs: 3500 },
                    { label: "reminders-2000", app: "reminders", args: ["--store", remDir], maxMs: 2500 },
                ];

                const report: string[] = [];
                for (const c of bigCases) {
                    const out = runRealApp(c.app, c.args, tmp, c.label);
                    report.push(`${c.label}: ${out.ms.toFixed(0)}ms png=${out.pngSize}B warns=${out.warnings.length}`);
                    expect(out.status).toBe(0);
                    expect(out.pngSize).toBeGreaterThan(2000);
                    expect(out.ms).toBeLessThan(c.maxMs);
                    expect(out.warnings).toEqual([]);
                }

                // Refused/corrupt cases: TextEdit nonexistent file + Mail corrupt store.json
                const missingRes = runRealApp("textedit", [join(tmp, "does-not-exist.txt")], tmp, "textedit-missing");
                expect(missingRes.status).toBe(0);
                expect(missingRes.pngSize).toBeGreaterThan(2000);
                expect(missingRes.warnings).toEqual([]);
                report.push(`textedit-missing (refused): ${missingRes.ms.toFixed(0)}ms warns=0`);

                const badMailDir = join(tmp, "mail-corrupt");
                mkdirSync(badMailDir, { recursive: true });
                writeFileSync(join(badMailDir, "store.json"), "{not-valid-json!!!");
                const corruptMail = runRealApp("mail", ["--store", badMailDir], tmp, "mail-corrupt");
                expect(corruptMail.status).toBe(0);
                expect(corruptMail.pngSize).toBeGreaterThan(2000);
                expect(corruptMail.warnings).toEqual([]);
                report.push(`mail-corrupt (refused): ${corruptMail.ms.toFixed(0)}ms warns=0`);

                console.log("[Round ABZ Real Binary Big-Data & Refused]\n" + report.join("\n"));
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        90000,
    );
});
