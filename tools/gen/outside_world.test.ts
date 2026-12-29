import { describe, expect, test } from "bun:test";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import { join } from "path";
import { spawnSync } from "child_process";
import { scanReachability } from "../reachability";

const ROOT = join(import.meta.dir, "../..");

function findMoc(): string | null {
    for (const p of ["/opt/homebrew/share/qt/libexec/moc", "/usr/lib/qt6/moc", "/usr/lib/qt6/libexec/moc"]) {
        if (existsSync(p)) return p;
    }
    const r = spawnSync("which", ["moc"], { encoding: "utf8" });
    return r.status === 0 ? r.stdout.trim() : null;
}

function pkgFlags(pkgs: string[]): string[] | null {
    const r = spawnSync("pkg-config", ["--cflags", "--libs", ...pkgs], { encoding: "utf8" });
    if (r.status !== 0) return null;
    return r.stdout.trim().split(/\s+/).filter(Boolean);
}

function pkgCflags(pkgs: string[]): string[] {
    const r = spawnSync("pkg-config", ["--cflags", ...pkgs], { encoding: "utf8" });
    if (r.status !== 0) return [];
    return r.stdout.trim().split(/\s+/).filter(Boolean);
}

const MOC = findMoc();
const cppTest = test.skipIf(!MOC || !pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml"]));

describe("Outside-world changes: Korean IME, Time Zone / DST / Midnight, Live 12/24h & RTL/Korean (Round ACD)", () => {
    test("All reachable QML text-input files guard Keys.on(Return|Enter|Escape)Pressed against Korean IME composition", () => {
        const res = scanReachability(ROOT);
        const unguarded: string[] = [];
        for (const f of Array.from(res.reachableSet).sort()) {
            const full = join(ROOT, f);
            const txt = readFileSync(full, "utf8");
            if (!/\b(TextInput|TextField|TextEdit|TextArea)\b/.test(txt)) continue;
            const lines = txt.split("\n");
            for (let i = 0; i < lines.length; i++) {
                const ln = lines[i]!;
                if (/^\s*Keys\.on(?:Return|Enter|Escape)Pressed\s*:/.test(ln)) {
                    const pair = ln + "\n" + (lines[i + 1] ?? "");
                    if (!pair.includes("inputMethodComposing")) {
                        unguarded.push(`${f}:${i + 1}`);
                    }
                }
            }
        }
        expect(unguarded).toEqual([]);
    });

    cppTest(
        "Real Qt6 QInputMethodEvent Korean Hangul composition ('한') in TextInput, TextEdit, FocusTrap & Escape Shortcut: Return/Escape/Tab never lose or send half a syllable while composing",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-acd-ime-"));
            try {
                const mainCpp = join(tmp, "test_ime.cpp");
                writeFileSync(
                    mainCpp,
                    `#include <QGuiApplication>
#include <QInputMethodEvent>
#include <QKeyEvent>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <cstdio>

#define CHECK(cond, msg) do { if (!(cond)) { std::fprintf(stderr, "FAIL: %s\\n", msg); return 10; } } while (0)

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    QQmlEngine engine;
    engine.addImportPath(QString::fromUtf8(argv[1]));
    QQmlComponent comp(&engine);
    comp.setData(R"(
import QtQuick
import Ambrosia

Window {
    id: win
    width: 500; height: 300; visible: true
    property int sentCount: 0
    property string sentText: ""
    property int escCount: 0
    property int sheetClosed: 0

    Item {
        id: sheet
        anchors.fill: parent
        FocusTrap {
            id: trap
            target: sheet
            active: true
            initialFocus: compose
        }
        Shortcut {
            sequences: ["Escape"]
            enabled: !(sheet.Window.window && sheet.Window.window.activeFocusItem && sheet.Window.window.activeFocusItem.inputMethodComposing)
            onActivated: win.sheetClosed++
        }
        TextInput {
            id: compose
            objectName: "compose"
            width: 240; height: 30
            Keys.onReturnPressed: (event) => {
                if (inputMethodComposing) { event.accepted = false; return; }
                win.sentCount++;
                win.sentText = text;
            }
            Keys.onEnterPressed: (event) => {
                if (inputMethodComposing) { event.accepted = false; return; }
                win.sentCount++;
                win.sentText = text;
            }
            Keys.onEscapePressed: (event) => {
                if (inputMethodComposing) { event.accepted = false; return; }
                win.escCount++;
            }
        }
        TextInput {
            id: secondField
            objectName: "secondField"
            y: 40; width: 240; height: 30
        }
    }
}
)", QUrl());
    std::unique_ptr<QObject> obj(comp.create());
    CHECK(obj != nullptr, qPrintable(comp.errorString()));
    auto *win = qobject_cast<QQuickWindow *>(obj.get());
    auto *compose = win->findChild<QQuickItem *>("compose");
    auto *secondField = win->findChild<QQuickItem *>("secondField");
    CHECK(compose && secondField, "missing fields");

    compose->forceActiveFocus();
    QCoreApplication::processEvents();

    auto sendKey = [&](Qt::Key key) {
        QKeyEvent p(QEvent::KeyPress, key, Qt::NoModifier);
        QKeyEvent r(QEvent::KeyRelease, key, Qt::NoModifier);
        QCoreApplication::sendEvent(win, &p);
        QCoreApplication::sendEvent(win, &r);
        QCoreApplication::processEvents();
    };

    // Start composing Korean syllable "한" (after already typing "안녕")
    {
        QInputMethodEvent ev;
        ev.setCommitString(QStringLiteral("안녕"));
        QCoreApplication::sendEvent(win, &ev);
        QInputMethodEvent pre(QStringLiteral("한"), {});
        QCoreApplication::sendEvent(win, &pre);
        QCoreApplication::processEvents();
    }
    CHECK(compose->property("inputMethodComposing").toBool(), "expected inputMethodComposing=true");
    CHECK(compose->property("preeditText").toString() == QStringLiteral("한"), "expected preeditText=한");

    // Pressing Return, Enter, Escape, Tab while composing must NOT send, close sheet, or steal focus
    sendKey(Qt::Key_Return);
    sendKey(Qt::Key_Enter);
    sendKey(Qt::Key_Escape);
    sendKey(Qt::Key_Tab);
    CHECK(win->property("sentCount").toInt() == 0, "Return/Enter sent prematurely during IME composition");
    CHECK(win->property("escCount").toInt() == 0, "Escape handler fired during IME composition");
    CHECK(win->property("sheetClosed").toInt() == 0, "Escape Shortcut closed sheet during IME composition");
    CHECK(compose->hasActiveFocus(), "Tab stole focus out of IME composition");
    CHECK(compose->property("preeditText").toString() == QStringLiteral("한"), "IME preedit was lost");

    // Commit final syllable "한" -> now composing=false, Return sends full "안녕한", Escape closes
    {
        QInputMethodEvent ev;
        ev.setCommitString(QStringLiteral("한"));
        QCoreApplication::sendEvent(win, &ev);
        QCoreApplication::processEvents();
    }
    CHECK(!compose->property("inputMethodComposing").toBool(), "expected inputMethodComposing=false after commit");
    sendKey(Qt::Key_Return);
    CHECK(win->property("sentCount").toInt() == 1, "Return after commit should send");
    CHECK(win->property("sentText").toString() == QStringLiteral("안녕한"), "full committed Korean text should be sent");
    sendKey(Qt::Key_Escape);
    CHECK(win->property("escCount").toInt() == 1, "Escape after commit should trigger");
    std::printf("IME_OK=1\\n");
    return 0;
}
`,
                );
                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml"])!;
                const bin = join(tmp, "test_ime");
                const c = spawnSync("clang++", ["-std=c++20", "-O2", mainCpp, "-o", bin, ...flags], { encoding: "utf8" });
                if (c.status !== 0) throw new Error(`IME compile failed:\n${c.stderr}`);
                const r = spawnSync(bin, [join(ROOT, "dist/qml")], {
                    encoding: "utf8",
                    timeout: 20000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen" },
                });
                if (r.status !== 0) throw new Error(`IME run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                expect(r.stdout).toContain("IME_OK=1");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        30000,
    );

    test("Calendar & Reminders DST transitions (spring-forward, fall-back, UTC & foreign TZID repeating events) and midnight rollover", () => {
        const script = `
import * as Cal from "./calendar/qml/calendar.mjs";
import * as Rem from "./reminders/qml/reminders.mjs";
import { dayOf, timeText } from "./kit/days.mjs";

// Wire Intl-backed zone offset helper matching C++ kitZoneOffset (minutes east of UTC)
function tzOffsetMin(tz, ms) {
    if (tz === "UTC") return 0;
    const fmt = new Intl.DateTimeFormat("en-US", {
        timeZone: tz, hour12: false,
        year: "numeric", month: "2-digit", day: "2-digit",
        hour: "2-digit", minute: "2-digit", second: "2-digit",
    });
    const parts = Object.fromEntries(fmt.formatToParts(new Date(ms)).map(p => [p.type, Number(p.value)]));
    const asUtc = Date.UTC(parts.year, parts.month - 1, parts.day, parts.hour % 24, parts.minute, parts.second);
    return Math.round((asUtc - ms) / 60000);
}
Cal.useZones({ here: process.env.TZ || "UTC", offset: tzOffsetMin });

if (process.env.TZ === "America/New_York") {
    // 1. Local TZID daily repeating event at 09:00 stays 09:00 across spring-forward (2026-03-08)
    const icsLocal = [
        "BEGIN:VCALENDAR", "VERSION:2.0", "X-WR-CALNAME:Work",
        "BEGIN:VEVENT", "UID:ny-local@t", "SUMMARY:Standup",
        "DTSTART;TZID=America/New_York:20260307T090000",
        "DTEND;TZID=America/New_York:20260307T093000",
        "RRULE:FREQ=DAILY;COUNT=4",
        "END:VEVENT",
        // 2. UTC-anchored (Z) daily repeating event at 14:00Z shifts 09:00 EST -> 10:00 EDT on 2026-03-08!
        "BEGIN:VEVENT", "UID:ny-utc@t", "SUMMARY:UTC Sync",
        "DTSTART:20260307T140000Z",
        "DTEND:20260307T143000Z",
        "RRULE:FREQ=DAILY;COUNT=4",
        "END:VEVENT",
        // 3. Spring-forward nonexistent 02:30 & fall-back ambiguous 01:30 repeating events must not NaN or drop
        "BEGIN:VEVENT", "UID:ny-gap@t", "SUMMARY:GapJob",
        "DTSTART;TZID=America/New_York:20260307T023000",
        "DTEND;TZID=America/New_York:20260307T030000",
        "RRULE:FREQ=DAILY;COUNT=3",
        "END:VEVENT",
        "BEGIN:VEVENT", "UID:ny-fall@t", "SUMMARY:FallJob",
        "DTSTART:20261031T063000Z",
        "DTEND:20261031T070000Z",
        "RRULE:FREQ=DAILY;COUNT=3",
        "END:VEVENT",
        "END:VCALENDAR",
    ].join("\\n");
    const cal = Cal.parseCalendar(icsLocal, "work", 1);
    const spring = Cal.shown([cal], "2026-03-07", "2026-03-10", []);
    const localTimes = spring.filter(e => e.uid === "ny-local@t").map(e => e.start.date + " " + e.start.time);
    const utcTimes = spring.filter(e => e.uid === "ny-utc@t").map(e => e.start.date + " " + e.start.time);
    const gapCount = spring.filter(e => e.uid === "ny-gap@t").length;
    const fall = Cal.shown([cal], "2026-10-31", "2026-11-02", []);
    const fallTimes = fall.filter(e => e.uid === "ny-fall@t").map(e => e.start.date + " " + e.start.time);

    // 4. Midnight rollover (2026-03-07 23:59:59 -> 2026-03-08 00:00:01) in Reminders
    const remIcs = [
        "BEGIN:VCALENDAR", "VERSION:2.0", "X-WR-CALNAME:Tasks",
        "BEGIN:VTODO", "UID:r1@t", "SUMMARY:Midnight task", "DUE:20260308T090000", "STATUS:NEEDS-ACTION", "END:VTODO",
        "BEGIN:VTODO", "UID:r2@t", "SUMMARY:Yesterday task", "DUE:20260307T180000", "STATUS:NEEDS-ACTION", "END:VTODO",
        "END:VCALENDAR",
    ].join("\\n");
    const rList = Rem.parseList(remIcs, "tasks", 1);
    const beforeMid = new Date(2026, 2, 7, 23, 59, 59).getTime();
    const afterMid = new Date(2026, 2, 8, 0, 0, 1).getTime();
    const dayBefore = dayOf(beforeMid);
    const dayAfter = dayOf(afterMid);
    const cntBefore = Rem.counts([rList], beforeMid);
    const cntAfter = Rem.counts([rList], afterMid);
    const fmt12 = timeText("14:30", false);
    const fmt24 = timeText("14:30", true);
    console.log(JSON.stringify({ localTimes, utcTimes, gapCount, fallTimes, dayBefore, dayAfter, cntBefore, cntAfter, fmt12, fmt24 }));
} else {
    // Foreign TZID (America/New_York 09:00) viewed in Asia/Seoul shifts 23:00 KST -> 22:00 KST on 2026-03-08
    const icsForeign = [
        "BEGIN:VCALENDAR", "VERSION:2.0", "X-WR-CALNAME:NY",
        "BEGIN:VEVENT", "UID:ny-in-kr@t", "SUMMARY:뉴욕 회의",
        "DTSTART;TZID=America/New_York:20260307T090000",
        "DTEND;TZID=America/New_York:20260307T100000",
        "RRULE:FREQ=DAILY;COUNT=4",
        "END:VEVENT",
        "END:VCALENDAR",
    ].join("\\n");
    const cal = Cal.parseCalendar(icsForeign, "ny", 1);
    const items = Cal.shown([cal], "2026-03-07", "2026-03-10", []);
    console.log(JSON.stringify({ kstTimes: items.map(e => e.start.date + " " + e.start.time) }));
}
`;
        const rNy = spawnSync("bun", ["-e", script], {
            cwd: ROOT,
            encoding: "utf8",
            env: { ...process.env, TZ: "America/New_York" },
        });
        if (rNy.status !== 0) throw new Error(`NY TZ script failed:\n${rNy.stderr}`);
        const ny = JSON.parse(rNy.stdout.trim());
        expect(ny.localTimes).toEqual(["2026-03-07 09:00", "2026-03-08 09:00", "2026-03-09 09:00", "2026-03-10 09:00"]);
        expect(ny.utcTimes).toEqual(["2026-03-07 09:00", "2026-03-08 10:00", "2026-03-09 10:00", "2026-03-10 10:00"]);
        expect(ny.gapCount).toBe(3);
        expect(ny.fallTimes).toEqual(["2026-10-31 02:30", "2026-11-01 01:30", "2026-11-02 01:30"]);
        expect(ny.dayBefore).toBe("2026-03-07");
        expect(ny.dayAfter).toBe("2026-03-08");
        expect(ny.cntBefore.today).toBe(1);
        expect(ny.cntAfter.today).toBe(2); // midnight rolled over: r1 is now Today too!
        expect(ny.fmt12).toBe("2:30\u202FPM");
        expect(ny.fmt24).toBe("14:30");

        const rKr = spawnSync("bun", ["-e", script], {
            cwd: ROOT,
            encoding: "utf8",
            env: { ...process.env, TZ: "Asia/Seoul" },
        });
        if (rKr.status !== 0) throw new Error(`Seoul TZ script failed:\n${rKr.stderr}`);
        const kr = JSON.parse(rKr.stdout.trim());
        expect(kr.kstTimes).toEqual(["2026-03-07 23:00", "2026-03-08 22:00", "2026-03-09 22:00", "2026-03-10 22:00"]);
    });

    cppTest(
        "Live 12/24-hour switching via kit/clock.h kitWatchClock + Korean/Japanese/Arabic/Hebrew RTL text in TextEdit Editor",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-acd-clock-rtl-"));
            try {
                const cfgDir = join(tmp, "cfg");
                mkdirSync(join(cfgDir, "ambrosia"), { recursive: true });
                const settingsFile = join(cfgDir, "ambrosia/settings.json");
                writeFileSync(settingsFile, JSON.stringify({ clock24: false, regionFirstDay: "sunday" }));

                const qtCflags = pkgCflags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml", "Qt6Widgets", "Qt6PrintSupport"]);
                const mocEd = join(tmp, "moc_editor.cpp");
                const m = spawnSync(MOC!, [...qtCflags, join(ROOT, "textedit/src/editor.h"), "-o", mocEd], { encoding: "utf8" });
                if (m.status !== 0) throw new Error(`moc failed:\n${m.stderr}`);
                writeFileSync(
                    join(tmp, "docx_stub.cpp"),
                    `#include "${ROOT}/textedit/src/docx.h"\nnamespace Docx { bool isZip(const QByteArray &) { return false; } bool read(const QByteArray &, QVariantMap *, QString *, QString *) { return false; } QString write(const QString &, const QVariantMap &, const QList<std::pair<QString, QByteArray>> &) { return {}; } }\n`,
                );

                const mainCpp = join(tmp, "test_clock_rtl.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/kit/clock.h"
#include "${ROOT}/textedit/src/editor.h"
#include <QApplication>
#include <QEventLoop>
#include <QFile>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickTextDocument>
#include <QTimer>
#include <cstdio>

#define CHECK(cond, msg) do { if (!(cond)) { std::fprintf(stderr, "FAIL: %s\\n", msg); return 10; } } while (0)

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    const QString settingsPath = QString::fromUtf8(argv[1]);

    // 1. Live 12/24h switch via kitWatchClock
    CHECK(!kitClock24(), "expected initial clock24=false");
    CHECK(kitFormatTimeShort(QTime(14, 30)).contains(QStringLiteral("2:30")), "expected 12h time");
    CHECK(kitFirstWeekday() == 0, "expected Sunday=0");

    int fired = 0;
    QEventLoop loop;
    QObject owner;
    kitWatchClock(&owner, [&] {
        ++fired;
        if (kitClock24())
            loop.quit();
    });

    QTimer::singleShot(80, [&] {
        QFile f(settingsPath);
        if (f.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
            f.write("{\\"clock24\\": true, \\"regionFirstDay\\": \\"monday\\"}");
            f.flush();
        }
    });
    QTimer::singleShot(1500, &loop, &QEventLoop::quit);
    loop.exec();
    CHECK(fired >= 1, "kitWatchClock did not fire on live settings.json update");
    CHECK(kitClock24(), "expected live clock24=true after update");
    CHECK(kitFormatTimeShort(QTime(14, 30)) == QStringLiteral("14:30"), "expected 24h time after live switch");
    CHECK(kitFirstWeekday() == 1, "expected live Monday=1");

    // 2. Korean, Japanese, Arabic RTL, Hebrew RTL in TextEdit Editor
    QQmlEngine engine;
    QQmlComponent comp(&engine);
    comp.setData("import QtQuick\\nTextEdit { textFormat: TextEdit.RichText }\\n", QUrl());
    std::unique_ptr<QObject> obj(comp.create());
    auto *qtd = obj->property("textDocument").value<QQuickTextDocument *>();
    Editor ed;
    ed.setDocument(qtd);
    const QString multi = QStringLiteral("안녕하세요 회의 일정\\n日本語テスト\\nمرحبا بالعالم\\nשלום עולם");
    ed.setText(multi);
    CHECK(ed.text() == multi, "multilingual text round-trip mismatch");
    const QVariantMap st = ed.stats(-1, -1);
    CHECK(st.value("lines").toInt() == 4, "multilingual line count mismatch");
    CHECK(st.value("words").toInt() == 8, "multilingual word count mismatch");
    CHECK(ed.find(QStringLiteral("مرحبا"), 0, false).contains("start"), "Arabic RTL find failed");
    CHECK(ed.find(QStringLiteral("회의"), 0, false).contains("start"), "Korean find failed");

    // Set RTL paragraph writing direction & verify alignment flips right and round-trips in model()
    ed.setCursorPosition(0);
    ed.setDirection(QStringLiteral("rtl"));
    CHECK(ed.direction() == QStringLiteral("rtl"), "expected RTL paragraph direction");
    CHECK(ed.alignment() == QStringLiteral("right"), "expected RTL paragraph to align right");
    ed.setDirection(QStringLiteral("ltr"));
    CHECK(ed.direction() == QStringLiteral("ltr"), "expected LTR paragraph direction");

    std::printf("CLOCK_RTL_OK=1 fired=%d\\n", fired);
    return 0;
}
`,
                );
                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Widgets", "Qt6Quick", "Qt6Qml", "Qt6PrintSupport"])!;
                const bin = join(tmp, "test_clock_rtl");
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O2",
                        `-I${ROOT}/textedit/src`,
                        mainCpp,
                        join(ROOT, "textedit/src/editor.cpp"),
                        join(ROOT, "textedit/src/attachments.cpp"),
                        join(ROOT, "textedit/src/tables.cpp"),
                        join(tmp, "docx_stub.cpp"),
                        mocEd,
                        "-o", bin, ...flags,
                    ],
                    { encoding: "utf8" },
                );
                if (c.status !== 0) throw new Error(`Clock/RTL compile failed:\n${c.stderr}`);
                const r = spawnSync(bin, [settingsFile], {
                    encoding: "utf8",
                    timeout: 25000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen", XDG_CONFIG_HOME: cfgDir },
                });
                if (r.status !== 0) throw new Error(`Clock/RTL run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                expect(r.stdout).toContain("CLOCK_RTL_OK=1");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        35000,
    );
});
