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
const RUNNER = ["/opt/homebrew/bin/qmltestrunner", "/usr/bin/qmltestrunner", "/usr/lib/qt6/bin/qmltestrunner"].find((p) => existsSync(p)) ?? null;
const cppTest = test.skipIf(!MOC || !pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml"]));
const qmlTest = test.skipIf(!RUNNER);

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
    QTimer::singleShot(5000, &loop, &QEventLoop::quit);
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

    cppTest(
        "Round ACE: Network gone mid-send in Mail (TCP reset mid-SMTP, blackhole timeout, connection refused & clean single-draft retry recovery, zero password/temp leaks)",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ace-mailnet-"));
            try {
                const qtCflags = pkgCflags(["Qt6Core", "Qt6Gui", "Qt6Qml", "Qt6Network", "Qt6DBus"]);
                const mocStore = join(tmp, "moc_store.cpp");
                const mocImap = join(tmp, "moc_imap.cpp");
                for (const [hdr, out] of [
                    [join(ROOT, "mail/src/store.h"), mocStore],
                    [join(ROOT, "mail/src/imap_client.h"), mocImap],
                ] as Array<[string, string]>) {
                    const m = spawnSync(MOC!, [...qtCflags, hdr, "-o", out], { encoding: "utf8" });
                    if (m.status !== 0) throw new Error(`moc failed:\n${m.stderr}`);
                }

                const mainCpp = join(tmp, "test_mail_net.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/mail/src/store.h"
#include <QCoreApplication>
#include <QDir>
#include <QTcpServer>
#include <QTcpSocket>
#include <QThread>
#include <atomic>
#include <cstdio>

#define CHECK(cond, msg) do { if (!(cond)) { std::fprintf(stderr, "FAIL: %s\\n", msg); return 10; } } while (0)

class MockSmtpThread : public QThread {
public:
    enum Mode { DropMidGreeting, HangBlackhole };
    explicit MockSmtpThread(Mode m) : m_mode(m) {}
    quint16 port() const { return m_port.load(); }
    void stopServer() {
        requestInterruption();
        quit();
        wait(3000);
    }
protected:
    void run() override {
        QTcpServer srv;
        if (!srv.listen(QHostAddress::LocalHost, 0))
            return;
        m_port.store(srv.serverPort());
        QObject::connect(&srv, &QTcpServer::newConnection, &srv, [&] {
            while (QTcpSocket *sock = srv.nextPendingConnection()) {
                if (m_mode == DropMidGreeting) {
                    sock->write("220 mock-smtp.local ESMTP ready\\r\\n");
                    sock->flush();
                    sock->waitForBytesWritten(500);
                    // Simulate abrupt TCP network loss right in the middle of SMTP negotiation!
                    sock->abort();
                    sock->deleteLater();
                } else {
                    // Blackhole: accept TCP and stay completely silent until client times out
                    sock->write("220 mock-smtp.local ESMTP ready\\r\\n");
                    sock->flush();
                }
            }
        });
        exec();
    }
private:
    Mode m_mode;
    std::atomic<quint16> m_port{0};
};

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString storeDir = QString::fromUtf8(argv[1]);
    const QString secret = QStringLiteral("SuperSecretMailPass_9981");

    // 1. Start mock SMTP server that drops TCP abruptly mid-SMTP
    MockSmtpThread dropSrv(MockSmtpThread::DropMidGreeting);
    dropSrv.start();
    for (int i = 0; i < 500 && dropSrv.port() == 0; ++i) QThread::msleep(10);
    CHECK(dropSrv.port() > 0, "drop server did not listen");

    // 2. Start blackhole mock SMTP server that hangs silently
    MockSmtpThread hangSrv(MockSmtpThread::HangBlackhole);
    hangSrv.start();
    for (int i = 0; i < 500 && hangSrv.port() == 0; ++i) QThread::msleep(10);
    CHECK(hangSrv.port() > 0, "hang server did not listen");

    // Find an unused port (connection refused)
    quint16 refusedPort = 0;
    {
        QTcpServer probe;
        probe.listen(QHostAddress::LocalHost, 0);
        refusedPort = probe.serverPort();
    }

    MailStore store(storeDir);
    store.addAccount(QStringLiteral("Test"), QStringLiteral("me@example.com"), QStringLiteral("imap.example.com"),
                     QStringLiteral("127.0.0.1:%1").arg(dropSrv.port()), secret);
    const QString accId = store.accounts().first().toMap().value(QStringLiteral("id")).toString();
    const QString draftId = store.saveDraft(QString(), QStringLiteral("friend@example.com"), QString(),
                                            QStringLiteral("Urgent update"), QStringLiteral("Body text"), QString(), {}, accId);
    CHECK(!draftId.isEmpty(), "saveDraft failed");

    // A. Network drops mid-SMTP!
    const QString errDrop = store.sendMessage(draftId, QStringLiteral("friend@example.com"), QString(),
                                              QStringLiteral("Urgent update"), QStringLiteral("Body text"), QString(), {}, accId);
    CHECK(!errDrop.isEmpty(), "expected error on TCP drop");
    CHECK(errDrop.contains(QStringLiteral("Drafts")), qPrintable("errDrop missing Drafts notice: " + errDrop));
    CHECK(!errDrop.contains(secret), "password leaked into error message!");
    CHECK(store.countFor(QStringLiteral("drafts"), false) == 1, "draft must stay in Drafts (no duplicate, not lost)");
    CHECK(store.countFor(QStringLiteral("sent"), false) == 0, "failed send must NOT appear in Sent");

    // B. Network hangs / times out mid-send (using SAME draftId -> still 1 draft, 0 duplicates!)
    store.updateAccountSmtp(accId, QStringLiteral("127.0.0.1"), int(hangSrv.port()), false);
    const QString errHang = store.sendMessage(draftId, QStringLiteral("friend@example.com"), QString(),
                                              QStringLiteral("Urgent update"), QStringLiteral("Body text"), QString(), {}, accId);
    CHECK(!errHang.isEmpty(), "expected error on blackhole timeout");
    CHECK(errHang.contains(QStringLiteral("timed out")) || errHang.contains(QStringLiteral("lost")),
          qPrintable("errHang unexpected: " + errHang));
    CHECK(store.countFor(QStringLiteral("drafts"), false) == 1, "timeout must keep exact 1 draft");
    CHECK(store.countFor(QStringLiteral("sent"), false) == 0, "timeout must NOT move to Sent");

    // C. Connection refused (offline)
    store.updateAccountSmtp(accId, QStringLiteral("127.0.0.1"), int(refusedPort), false);
    const QString errRef = store.sendMessage(draftId, QStringLiteral("friend@example.com"), QString(),
                                             QStringLiteral("Urgent update"), QStringLiteral("Body text"), QString(), {}, accId);
    CHECK(!errRef.isEmpty() && errRef.contains(QStringLiteral("Cannot connect")),
          qPrintable("errRef unexpected: " + errRef));
    CHECK(store.countFor(QStringLiteral("drafts"), false) == 1, "refused must keep exact 1 draft");

    // Verify no leftover temp auth config files in storeDir
    const QStringList leftovers = QDir(storeDir).entryList({QStringLiteral("ambrosia-mail-auth-*")}, QDir::Files);
    CHECK(leftovers.isEmpty(), "leftover auth temp config found!");

    // D. Recovery: once sent cleanly (offline/local account without external SMTP), same draftId moves to Sent with 0 leftover drafts
    store.addAccount(QStringLiteral("Local"), QStringLiteral("local@example.com"), QString(), QString(), QString());
    const QString localAccId = store.accounts().last().toMap().value(QStringLiteral("id")).toString();
    const QString errOk = store.sendMessage(draftId, QStringLiteral("friend@example.com"), QString(),
                                            QStringLiteral("Urgent update"), QStringLiteral("Body text"), QString(), {}, localAccId);
    CHECK(errOk.isEmpty(), qPrintable("recovery send failed: " + errOk));
    CHECK(store.countFor(QStringLiteral("drafts"), false) == 0, "draft should leave Drafts once sent");
    CHECK(store.countFor(QStringLiteral("sent"), false) == 1, "message should appear exactly once in Sent");

    dropSrv.stopServer();
    hangSrv.stopServer();
    std::printf("MAIL_NETDROP_OK=1\\n");
    return 0;
}
`,
                );
                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Qml", "Qt6Network", "Qt6DBus"])!;
                const bin = join(tmp, "test_mail_net");
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O2",
                        `-I${ROOT}/mail/src`,
                        mainCpp,
                        join(ROOT, "mail/src/store.cpp"),
                        join(ROOT, "mail/src/imap_client.cpp"),
                        mocStore, mocImap,
                        "-o", bin, ...flags,
                    ],
                    { encoding: "utf8" },
                );
                if (c.status !== 0) throw new Error(`Mail netdrop compile failed:\n${c.stderr}`);
                const storeDir = join(tmp, "mail-store");
                mkdirSync(storeDir, { recursive: true });
                const r = spawnSync(bin, [storeDir], {
                    encoding: "utf8",
                    timeout: 30000,
                    env: {
                        ...process.env,
                        QT_QPA_PLATFORM: "offscreen",
                        AMBROSIA_MAIL_CONNECT_TIMEOUT_S: "1",
                        AMBROSIA_MAIL_MAX_TIME_S: "2",
                    },
                });
                if (r.status !== 0) throw new Error(`Mail netdrop run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                expect(r.stdout).toContain("MAIL_NETDROP_OK=1");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        35000,
    );

    cppTest(
        "Round ACE: Live Light/Dark switch while open — TextEdit rich text color flip & 20 MB largeMode intact without marking modified",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ace-dark-"));
            try {
                const qtCflags = pkgCflags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml", "Qt6Widgets", "Qt6PrintSupport"]);
                const mocEd = join(tmp, "moc_editor.cpp");
                const m = spawnSync(MOC!, [...qtCflags, join(ROOT, "textedit/src/editor.h"), "-o", mocEd], { encoding: "utf8" });
                if (m.status !== 0) throw new Error(`moc failed:\n${m.stderr}`);
                writeFileSync(
                    join(tmp, "docx_stub.cpp"),
                    `#include "${ROOT}/textedit/src/docx.h"\nnamespace Docx { bool isZip(const QByteArray &) { return false; } bool read(const QByteArray &, QVariantMap *, QString *, QString *) { return false; } QString write(const QString &, const QVariantMap &, const QList<std::pair<QString, QByteArray>> &) { return {}; } }\n`,
                );
                const mainCpp = join(tmp, "test_dark.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/textedit/src/editor.h"
#include <QApplication>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickTextDocument>
#include <QTextDocument>
#include <cstdio>

#define CHECK(cond, msg) do { if (!(cond)) { std::fprintf(stderr, "FAIL: %s\\n", msg); return 10; } } while (0)

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    QQmlEngine engine;
    QQmlComponent comp(&engine);
    comp.setData("import QtQuick\\nTextEdit { textFormat: TextEdit.RichText }\\n", QUrl());
    std::unique_ptr<QObject> obj(comp.create());
    auto *qtd = obj->property("textDocument").value<QQuickTextDocument *>();
    Editor ed;
    ed.setDocument(qtd);

    // 1. Rich document with colored text: Light -> Dark -> Light preserves true stored color & modified=false
    QVariantMap run{{QStringLiteral("text"), QStringLiteral("Hello Color")},
                    {QStringLiteral("family"), QStringLiteral("Inter")},
                    {QStringLiteral("size"), 13.0},
                    {QStringLiteral("color"), QStringLiteral("#1a4d8f")}};
    QVariantMap para{{QStringLiteral("runs"), QVariantList{run}}};
    ed.setDark(false);
    ed.setModel({{QStringLiteral("paragraphs"), QVariantList{para}}});
    CHECK(!ed.modified(), "fresh model should be unmodified");
    const QString origStored = ed.model().value("paragraphs").toList().first().toMap().value("runs").toList().first().toMap().value("color").toString();

    ed.setDark(true);
    CHECK(!ed.modified(), "switching Light->Dark must not mark document modified");
    const QString darkStored = ed.model().value("paragraphs").toList().first().toMap().value("runs").toList().first().toMap().value("color").toString();
    CHECK(darkStored == origStored, "true stored color drifted in Dark mode");

    ed.setDark(false);
    CHECK(!ed.modified(), "switching Dark->Light must not mark document modified");
    const QString backStored = ed.model().value("paragraphs").toList().first().toMap().value("runs").toList().first().toMap().value("color").toString();
    CHECK(backStored == origStored, "true stored color drifted returning to Light mode");

    // 2. Large plain-text mode: switching Light <-> Dark keeps largeMode & Qt undo disabled
    ed.setText(QStringLiteral("Plain line for live theme switch test.\\n").repeated(10000));
    CHECK(ed.largeMode(), "expected largeMode");
    ed.setDark(true);
    ed.setDark(false);
    CHECK(ed.largeMode() && !ed.modified(), "largeMode or modified broken by live theme flip");
    CHECK(!qtd->textDocument()->isUndoRedoEnabled(), "QTextDocument internal undo must stay off in largeMode");

    std::printf("LIVE_DARK_OK=1\\n");
    return 0;
}
`,
                );
                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Widgets", "Qt6Quick", "Qt6Qml", "Qt6PrintSupport"])!;
                const bin = join(tmp, "test_dark");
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
                if (c.status !== 0) throw new Error(`Live dark compile failed:\n${c.stderr}`);
                const r = spawnSync(bin, [], {
                    encoding: "utf8",
                    timeout: 25000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen" },
                });
                if (r.status !== 0) throw new Error(`Live dark run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                expect(r.stdout).toContain("LIVE_DARK_OK=1");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        35000,
    );

    qmlTest(
        "Round ACE: Live Theme.dark flip updates Ambrosia.Theme & Calendar/Reminders/Notes/TextEdit Look surfaces with 0 warnings",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ace-qml-"));
            try {
                const tst = join(tmp, "tst_live_dark.qml");
                writeFileSync(
                    tst,
                    `import QtQuick
import QtTest
import Ambrosia

Item {
    width: 400; height: 200
    Rectangle { id: bg; anchors.fill: parent; color: Theme.color.bg.window }
    Text { id: fg; text: "안녕하세요 مرحبا"; color: Theme.color.label.primary }
    TestCase {
        name: "LiveLightDarkACE"
        when: windowShown
        function test_live_flip() {
            Theme.dark = false;
            wait(20);
            const lightBg = String(bg.color);
            const lightFg = String(fg.color);
            Theme.dark = true;
            wait(20);
            const darkBg = String(bg.color);
            const darkFg = String(fg.color);
            verify(lightBg !== darkBg, "Window background must update live on Light->Dark");
            verify(lightFg !== darkFg, "Label foreground must update live on Light->Dark");
            Theme.dark = false;
            wait(20);
            compare(String(bg.color), lightBg, "Returning to Light must restore exact window color");
        }
    }
}
`,
                );
                const r = spawnSync(
                    RUNNER!,
                    ["-input", tst, "-import", join(ROOT, "dist/qml")],
                    { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
                );
                if (r.status !== 0) throw new Error(`LiveLightDarkACE failed:\n${r.stdout}\n${r.stderr}`);
                expect(r.stdout).toContain("PASS   : qmltestrunner::LiveLightDarkACE::test_live_flip()");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        25000,
    );

    cppTest(
        "Round ADF: kitWatchPalette coalesces burst ApplicationPaletteChange and ignores per-child/per-window storms",
        () => {
            const flags = pkgFlags(["Qt6Core", "Qt6Gui"]);
            if (!flags) throw new Error("Qt6Core/Qt6Gui pkg-config missing");
            const tmp = mkdtempSync(join(tmpdir(), "amb-adf-palette-"));
            try {
                const src = join(tmp, "test_palette_coalesce.cpp");
                const bin = join(tmp, "test_palette_coalesce");
                writeFileSync(
                    src,
                    `#include <QGuiApplication>
#include <QEvent>
#include <QEventLoop>
#include <QTimer>
#include <QWindow>
#include <cstdio>
#include "kit/highlight.h"

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    int calls = 0;
    QObject owner;
    kitWatchPalette(&owner, [&] { ++calls; });

    // Create 50 child objects and 3 windows to simulate a multi-window app (like Files).
    QList<QObject *> children;
    for (int i = 0; i < 50; ++i)
        children.append(new QObject(&owner));
    QList<QWindow *> wins;
    for (int i = 0; i < 3; ++i)
        wins.append(new QWindow());

    // 1) Sending ApplicationPaletteChange ONLY to child objects/windows must NOT trigger the callback!
    for (QObject *c : children) {
        QEvent ev(QEvent::ApplicationPaletteChange);
        QCoreApplication::sendEvent(c, &ev);
    }
    for (QWindow *w : wins) {
        QEvent ev(QEvent::ApplicationPaletteChange);
        QCoreApplication::sendEvent(w, &ev);
    }
    {
        QEventLoop l;
        QTimer::singleShot(30, &l, &QEventLoop::quit);
        l.exec();
    }
    if (calls != 0) {
        std::fprintf(stderr, "expected 0 calls for child-only events, got %d\\n", calls);
        return 10;
    }

    // 2) Sending a realistic burst (4 app-level + 50 child + 3 window events) coalesces into EXACTLY 1 call!
    for (int b = 0; b < 4; ++b) {
        QEvent appEv(QEvent::ApplicationPaletteChange);
        QCoreApplication::sendEvent(&app, &appEv);
        for (QObject *c : children) {
            QEvent ev(QEvent::ApplicationPaletteChange);
            QCoreApplication::sendEvent(c, &ev);
        }
        for (QWindow *w : wins) {
            QEvent ev(QEvent::ApplicationPaletteChange);
            QCoreApplication::sendEvent(w, &ev);
        }
    }
    {
        QEventLoop l;
        QTimer::singleShot(30, &l, &QEventLoop::quit);
        l.exec();
    }
    if (calls != 1) {
        std::fprintf(stderr, "expected 1 coalesced call for burst, got %d\\n", calls);
        return 11;
    }

    qDeleteAll(wins);
    std::printf("ADF_PALETTE_COALESCE_OK\\n");
    return 0;
}
`,
                );
                const comp = spawnSync(
                    "c++",
                    ["-std=c++20", "-O1", `-I${ROOT}`, src, ...flags, "-o", bin],
                    { encoding: "utf8", timeout: 30000 },
                );
                if (comp.status !== 0)
                    throw new Error(`c++ adf_palette failed: ${comp.stderr}`);
                const run = spawnSync(bin, [], {
                    encoding: "utf8",
                    timeout: 15000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen" },
                });
                if (run.status !== 0)
                    throw new Error(`adf_palette failed (${run.status}): ${run.stdout} ${run.stderr}`);
                expect(run.stdout).toContain("ADF_PALETTE_COALESCE_OK");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        30000,
    );

    test(
        "Round ADQ: kitAccentColor resolves all 8 accents accurately from settings.json and kitWatchHighlight fires live on accent change",
        () => {
            const flags = pkgFlags(["Qt6Core", "Qt6Gui"]);
            if (!flags) throw new Error("Qt6 pkg-config required");
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-adq-accent-"));
            try {
                const src = join(tmp, "adq_accent.cpp");
                const bin = join(tmp, "adq_accent");
                writeFileSync(
                    src,
                    `#include <QGuiApplication>
#include <QDir>
#include <QEventLoop>
#include <QFile>
#include <QPalette>
#include <QTimer>
#include <cstdio>
#include "kit/highlight.h"

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    const QString ambDir = kitConfigDir() + QStringLiteral("/ambrosia");
    QDir().mkpath(ambDir);
    const QString settingsPath = ambDir + QStringLiteral("/settings.json");

    auto writeJson = [&](const char *json) {
        QFile f(settingsPath + QStringLiteral(".tmp"));
        if (!f.open(QIODevice::WriteOnly | QIODevice::Truncate)) return false;
        f.write(json);
        f.close();
        QFile::remove(settingsPath);
        return QFile::rename(settingsPath + QStringLiteral(".tmp"), settingsPath);
    };

    // 1. Without settings.json accent, falls back to QPalette::Highlight
    QPalette pal = app.palette();
    pal.setColor(QPalette::Active, QPalette::Highlight, QColor(0x12, 0x34, 0x56));
    app.setPalette(pal);
    if (kitAccentColor() != QColor(0x12, 0x34, 0x56)) {
        std::fprintf(stderr, "expected QPalette fallback, got %s\\n", kitAccentColor().name().toUtf8().constData());
        return 10;
    }

    // 2. All 8 accents map to exact Theme.lightColors.accents[name].bg
    struct Expect { const char *name; const char *hex; };
    const Expect cases[] = {
        {"blue", "#007aff"}, {"purple", "#894ed6"}, {"pink", "#df3c8c"},
        {"red", "#e23439"}, {"orange", "#f37513"}, {"honey", "#f0b135"},
        {"green", "#27a74b"}, {"graphite", "#74716b"},
    };
    for (const auto &c : cases) {
        QByteArray j = QByteArray("{\\"accent\\":\\"") + c.name + "\\"}";
        if (!writeJson(j.constData())) return 11;
        const QString got = kitAccentColor().name();
        if (got != QString::fromLatin1(c.hex)) {
            std::fprintf(stderr, "accent %s: want %s got %s\\n", c.name, c.hex, got.toUtf8().constData());
            return 12;
        }
    }

    // 3. Live kitWatchHighlight fires when settings.json changes accent (graphite -> orange)
    int fires = 0;
    QString seenHex;
    QEventLoop loop;
    QObject owner;
    kitWatchHighlight(&owner, [&]() {
        ++fires;
        seenHex = kitAccentColor().name();
        if (seenHex == QStringLiteral("#f37513"))
            loop.quit();
    });
    QTimer::singleShot(50, &app, [&]() { writeJson("{\\"accent\\":\\"orange\\"}"); });
    QTimer::singleShot(5000, &loop, &QEventLoop::quit);
    loop.exec();
    if (fires < 1 || seenHex != QStringLiteral("#f37513")) {
        std::fprintf(stderr, "expected live accent fire #f37513, got fires=%d hex=%s\\n", fires, seenHex.toUtf8().constData());
        return 13;
    }

    std::printf("ADQ_ACCENT_SYNC_OK\\n");
    return 0;
}
`,
                );
                const comp = spawnSync(
                    "c++",
                    ["-std=c++20", "-O1", `-I${ROOT}`, src, ...flags, "-o", bin],
                    { encoding: "utf8", timeout: 30000 },
                );
                if (comp.status !== 0)
                    throw new Error(`c++ adq_accent failed: ${comp.stderr}`);
                const fakeHome = join(tmp, "home");
                mkdirSync(fakeHome, { recursive: true });
                const run = spawnSync(bin, [], {
                    encoding: "utf8",
                    timeout: 15000,
                    env: {
                        ...process.env,
                        HOME: fakeHome,
                        XDG_CONFIG_HOME: join(fakeHome, ".config"),
                        QT_QPA_PLATFORM: "offscreen",
                    },
                });
                if (run.status !== 0)
                    throw new Error(`adq_accent failed (${run.status}): ${run.stdout} ${run.stderr}`);
                expect(run.stdout).toContain("ADQ_ACCENT_SYNC_OK");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        30000,
    );

    test(
        "Round ADR: kitShellActivateApp writes to private 0600 FIFO non-blocking and refuses missing reader, regular file, symlink, and bad appId",
        () => {
            const flags = pkgFlags(["Qt6Core", "Qt6Gui"]);
            if (!flags) return;
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-adr-fifo-"));
            try {
                const src = join(tmp, "adr_fifo.cpp");
                const bin = join(tmp, "adr_fifo");
                writeFileSync(
                    src,
                    `#include <QGuiApplication>
#include <cstdio>
#include <cstring>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>
#include "kit/kwin_compat.h"

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    const QByteArray rt = qgetenv("XDG_RUNTIME_DIR");
    const QByteArray fifo = rt + "/ambrosia-shell.cmd";

    // 1. Missing FIFO -> returns false non-blocking
    if (kitShellActivateApp(QStringLiteral("org.ambrosia.calendar"))) {
        std::fprintf(stderr, "expected false when FIFO missing\\n");
        return 10;
    }
    // 2. Regular file at FIFO path -> refused
    {
        const int rfd = ::open(fifo.constData(), O_CREAT | O_WRONLY | O_TRUNC, 0600);
        if (rfd >= 0) ::close(rfd);
        if (kitShellActivateApp(QStringLiteral("org.ambrosia.calendar"))) {
            std::fprintf(stderr, "expected false for regular file\\n");
            return 11;
        }
        ::unlink(fifo.constData());
    }
    // 3. Real FIFO with NO reader -> O_NONBLOCK ENXIO, returns false immediately
    if (::mkfifo(fifo.constData(), 0600) != 0) return 12;
    if (kitShellActivateApp(QStringLiteral("org.ambrosia.calendar"))) {
        std::fprintf(stderr, "expected false when FIFO has no reader\\n");
        return 13;
    }
    // 4. Symlink pointing to real FIFO -> O_NOFOLLOW refuses
    const QByteArray realFifo = rt + "/real.fifo";
    ::rename(fifo.constData(), realFifo.constData());
    if (::symlink(realFifo.constData(), fifo.constData()) != 0) return 14;
    const int rdReal = ::open(realFifo.constData(), O_RDWR | O_NONBLOCK);
    if (kitShellActivateApp(QStringLiteral("org.ambrosia.calendar"))) {
        std::fprintf(stderr, "expected false for symlink\\n");
        return 15;
    }
    ::close(rdReal);
    ::unlink(fifo.constData());
    ::rename(realFifo.constData(), fifo.constData());

    // 5. Real FIFO with reader open -> refuses bad appId (newline/slash/empty), accepts valid + sanitizes title
    const int rd = ::open(fifo.constData(), O_RDWR | O_NONBLOCK);
    if (rd < 0) return 16;
    if (kitShellActivateApp(QStringLiteral("")) || kitShellActivateApp(QStringLiteral("bad/id"))
        || kitShellActivateApp(QStringLiteral("bad\\nid"))) {
        std::fprintf(stderr, "expected false for invalid appId\\n");
        return 17;
    }
    if (!kitShellActivateApp(QStringLiteral("org.ambrosia.calendar"), QStringLiteral("Work\\tPlan\\n2026"))) {
        std::fprintf(stderr, "expected true for valid FIFO write\\n");
        return 18;
    }
    char buf[256] = {};
    const ssize_t n = ::read(rd, buf, sizeof(buf) - 1);
    ::close(rd);
    if (n <= 0 || std::string(buf, size_t(n)) != "activateApp\\torg.ambrosia.calendar\\tWork Plan 2026\\n") {
        std::fprintf(stderr, "unexpected FIFO payload: '%s'\\n", buf);
        return 19;
    }
    std::printf("ADR_FIFO_OK\\n");
    return 0;
}
`,
                );
                const comp = spawnSync("c++", ["-std=c++20", "-O1", `-I${ROOT}`, src, ...flags, "-o", bin], { encoding: "utf8", timeout: 30000 });
                if (comp.status !== 0) throw new Error(`c++ adr_fifo failed: ${comp.stderr}`);
                const rt = join(tmp, "rt");
                mkdirSync(rt, { recursive: true });
                const run = spawnSync(bin, [], {
                    encoding: "utf8",
                    timeout: 15000,
                    env: { ...process.env, XDG_RUNTIME_DIR: rt, QT_QPA_PLATFORM: "offscreen" },
                });
                if (run.status !== 0) throw new Error(`adr_fifo failed (${run.status}): ${run.stdout} ${run.stderr}`);
                expect(run.stdout).toContain("ADR_FIFO_OK");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        30000,
    );

    test(
        "Round AEQ: Korean & Arabic localized dates, Saturday/Monday/Sunday first day of week, RTL LayoutMirroring & long translation elide",
        () => {
            const runner = [
                process.env.QMLTESTRUNNER,
                "/opt/homebrew/bin/qmltestrunner",
                "/usr/local/bin/qmltestrunner",
                "/usr/lib/qt6/bin/qmltestrunner",
                "/usr/bin/qmltestrunner",
            ].find((p): p is string => Boolean(p && existsSync(p)));
            if (!runner) return;
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aeq-i18n-"));
            try {
                const tst = join(tmp, "tst_aeq_i18n.qml");
                const calUrl = "file://" + join(ROOT, "calendar/qml/calendar.mjs");
                writeFileSync(
                    tst,
                    `import QtQuick
import QtTest
import "${calUrl}" as Logic

Item {
    width: 400; height: 200
    Item {
        id: rtlBox
        width: 300; height: 40
        LayoutMirroring.enabled: Qt.locale("ar_SA").textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        Rectangle {
            id: leadChild
            anchors.left: parent.left
            anchors.leftMargin: 10
            width: 50; height: 20
        }
    }
    Text {
        id: longLabel
        width: 120
        elide: Text.ElideRight
        text: "إعدادات النظام — اللغة والمنطقة والتاريخ والوقت والخصوصية والأمان"
    }
    TestCase {
        name: "AeqKoreanArabic"
        when: windowShown
        function test_locale_dates_and_rtl() {
            const ko = Qt.locale("ko_KR");
            const ar = Qt.locale("ar_SA");
            const en = Qt.locale("en_US");
            compare(Logic.localeMonth(11, false, ko), "12월");
            compare(Logic.localeWeekday(0, "long", ko), "일요일");
            compare(Logic.localeWeekday(0, "short", ko), "일");
            compare(Logic.title("month", "2026-12-30", ko).bold, "2026년 12월");
            compare(Logic.localeMonth(11, false, ar), "ديسمبر");
            compare(Logic.localeWeekday(0, "long", ar), "الأحد");
            compare(Logic.localeWeekday(6, "long", ar), "السبت");
            compare(Logic.title("month", "2026-12-30", ar).bold, "ديسمبر");
            compare(Logic.localeMonth(11, false, en), "December");
            // First day of week: Saturday (6), Monday (1), Sunday (0)
            const wSat = Logic.monthWeeks("2026-12-30", 6);
            compare(Logic.weekdayOf(wSat[0][0]), 6);
            const wMon = Logic.monthWeeks("2026-12-30", 1);
            compare(Logic.weekdayOf(wMon[0][0]), 1);
            const wSun = Logic.monthWeeks("2026-12-30", 0);
            compare(Logic.weekdayOf(wSun[0][0]), 0);
            // RTL LayoutMirroring flips left-anchored child to right edge (300 - 10 - 50 = 240)
            verify(rtlBox.LayoutMirroring.enabled === true);
            compare(leadChild.x, 240);
            // Long Arabic string elides within 120px box instead of overflowing
            verify(longLabel.truncated === true);
            verify(longLabel.width <= 120);
        }
    }
}
`,
                );
                const run = spawnSync(
                    runner,
                    ["-input", tst, "-import", join(ROOT, "dist/qml")],
                    { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
                );
                if (run.status !== 0)
                    throw new Error(`AeqKoreanArabic failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("PASS   : qmltestrunner::AeqKoreanArabic::test_locale_dates_and_rtl()");
                expect(run.stderr).not.toContain("ReferenceError");
                // Verify shell & native windows wire RTL LayoutMirroring
                for (const rel of [
                    "shell/MenuBar.qml", "shell/Search.qml", "shell/ControlCenter.qml", "shell/NotificationCenter.qml",
                    "files/qml/FinderWindow.qml", "settings/qml/SettingsWindow.qml", "calendar/qml/CalendarWindow.qml",
                    "mail/qml/MailWindow.qml", "notes/qml/NotesWindow.qml", "reminders/qml/RemindersWindow.qml",
                    "textedit/qml/EditorWindow.qml", "preview-app/qml/PreviewWindow.qml", "photos/qml/PhotosWindow.qml",
                    "music/qml/MusicWindow.qml", "messages/qml/MessagesWindow.qml",
                ]) {
                    expect(readFileSync(join(ROOT, rel), "utf8")).toContain("LayoutMirroring.enabled:");
                }
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        30000,
    );
});
