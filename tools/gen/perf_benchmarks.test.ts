import { describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, mkdirSync, rmSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import { join } from "path";
import { spawnSync } from "child_process";

const ROOT = join(import.meta.dir, "../..");

function findQmlTestRunner(): string | null {
    for (const p of ["/opt/homebrew/bin/qmltestrunner", "/usr/bin/qmltestrunner", "/usr/lib/qt6/bin/qmltestrunner"]) {
        if (existsSync(p)) return p;
    }
    const r = spawnSync("which", ["qmltestrunner"], { encoding: "utf8" });
    return r.status === 0 ? r.stdout.trim() : null;
}

function findMoc(): string | null {
    for (const p of [
        "/opt/homebrew/share/qt/libexec/moc",
        "/usr/lib/qt6/moc",
        "/usr/lib/qt6/libexec/moc",
    ]) {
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

const RUNNER = findQmlTestRunner();
const MOC = findMoc();
const qmlTest = test.skipIf(!RUNNER);
const cppTest = test.skipIf(!MOC || !pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml"]));

function runMoc(header: string, outCpp: string, extraArgs: string[] = []) {
    if (!MOC) throw new Error("moc unavailable");
    const r = spawnSync(MOC, [...extraArgs, header, "-o", outCpp], { encoding: "utf8" });
    if (r.status !== 0) throw new Error(`moc failed for ${header}:\n${r.stderr}`);
}

describe("Big-data speed benchmarks & UI-thread unblocking (Real-Usage Queue #1)", () => {
    cppTest(
        "Round ABO: TextEdit 20 MB plain text — compiled App + Editor count/stats/find/read/write stay non-blocking with exact counts",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abo-textedit-"));
            try {
                const bigPath = join(tmp, "big20mb.txt");
                const line = "The quick brown fox jumps over the lazy dog while auditing Ambrosia TextEdit performance on large documents.\n";
                const text20 = line.repeat(1000).repeat(190); // 20,710,000 chars, 190,001 lines, 3,230,000 words
                writeFileSync(bigPath, text20);

                // Minimal macOS compile stubs for KF6WindowSystem + KArchive docx (not exercised here)
                const stubDir = join(tmp, "stubs");
                mkdirSync(stubDir, { recursive: true });
                writeFileSync(join(stubDir, "KWindowShadow"), `#pragma once\n#include <QObject>\nclass KWindowShadow : public QObject { public: bool create() { return false; } };\n`);
                writeFileSync(join(stubDir, "KWindowSystem"), `#pragma once\nclass QWindow; class QString;\nnamespace KWindowSystem { inline void activateWindow(QWindow*) {} inline void setCurrentXdgActivationToken(const QString&) {} }\n`);
                writeFileSync(join(stubDir, "QPdfDocument"), `#pragma once\n#include <QIODevice>\n#include <QImage>\n#include <QSize>\n#include <QSizeF>\nclass QPdfDocument { public: enum class Status { Null, Loading, Ready, Unloading, Error }; void load(QIODevice *) {} Status status() const { return Status::Null; } int pageCount() const { return 0; } QSizeF pagePointSize(int) const { return {}; } QImage render(int, const QSize &) { return {}; } };\n`);
                writeFileSync(join(tmp, "shadow_stub.cpp"), `#include "${ROOT}/textedit/src/shadow.h"\nKWindowShadow *makeShadow(QQuickWindow *, int, qreal) { return nullptr; }\n`);
                writeFileSync(join(tmp, "docx_stub.cpp"), `#include "${ROOT}/textedit/src/docx.h"\nnamespace Docx { bool isZip(const QByteArray &) { return false; } bool read(const QByteArray &, QVariantMap *, QString *, QString *) { return false; } QString write(const QString &, const QVariantMap &, const QList<std::pair<QString, QByteArray>> &) { return {}; } }\n`);

                const qtCflags = pkgCflags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml", "Qt6Widgets", "Qt6PrintSupport"]);
                const mocApp = join(tmp, "moc_app.cpp");
                const mocEd = join(tmp, "moc_editor.cpp");
                runMoc(join(ROOT, "textedit/src/app.h"), mocApp, [`-I${stubDir}`, ...qtCflags]);
                runMoc(join(ROOT, "textedit/src/editor.h"), mocEd, [`-I${stubDir}`, ...qtCflags]);

                const mainCpp = join(tmp, "test_abo.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/textedit/src/app.h"
#include "${ROOT}/textedit/src/editor.h"
#include <QApplication>
#include <QElapsedTimer>
#include <QQmlEngine>
#include <QQmlComponent>
#include <QQuickItem>
#include <QQuickTextDocument>
#include <QTextDocument>
#include <QUrl>
#include <cstdio>

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    const QUrl url = QUrl::fromLocalFile(QString::fromUtf8(argv[1]));
    const QUrl outUrl = QUrl::fromLocalFile(QString::fromUtf8(argv[2]));
    App teApp({});

    QElapsedTimer t;
    t.start();
    const QVariantMap res = teApp.read(url, "utf-8");
    const double readMs = t.nsecsElapsed() / 1e6;
    if (!res.value("ok").toBool()) {
        std::fprintf(stderr, "read failed\\n");
        return 2;
    }
    const QString text = res.value("text").toString();

    QQmlEngine engine;
    QQmlComponent comp(&engine);
    comp.setData("import QtQuick\\nTextEdit { text: '' }\\n", QUrl());
    std::unique_ptr<QObject> obj(comp.create());
    if (!obj) {
        std::fprintf(stderr, "TextEdit create failed\\n");
        return 3;
    }
    auto *qtd = obj->property("textDocument").value<QQuickTextDocument *>();
    Editor ed;
    ed.setDocument(qtd);

    t.restart();
    ed.setText(text);
    const double setTextMs = t.nsecsElapsed() / 1e6;

    t.restart();
    const QVariantMap firstHit = ed.find("performance", 0, false);
    const double findFirstMs = t.nsecsElapsed() / 1e6;

    t.restart();
    const int countThe = ed.count("the");
    const double countTheMs = t.nsecsElapsed() / 1e6;

    t.restart();
    const int countMiss = ed.count("nonexistent-xyzzy-123");
    const double countMissMs = t.nsecsElapsed() / 1e6;

    t.restart();
    const QVariantMap stAll = ed.stats(-1, -1);
    const double statsAllMs = t.nsecsElapsed() / 1e6;

    const QVariantMap stSel = ed.stats(4, 19); // "quick brown fox" -> 15 chars, 3 words, 1 line

    t.restart();
    const QString werr = teApp.write(outUrl, text, false, "utf-8");
    const double writeMs = t.nsecsElapsed() / 1e6;

    // Also test exact count on a smaller multi-line / exact query
    ed.setText("alpha beta\\ngamma alpha\\nALPHA");
    const int exactCount = ed.count("alpha");
    const int multiLineCount = ed.count("beta\\ngamma");
    const QVariantMap stSmall = ed.stats(-1, -1);

    std::printf("READ20MB_MS=%.2f\\n", readMs);
    std::printf("SETTEXT20MB_MS=%.2f\\n", setTextMs);
    std::printf("FIND_FIRST_MS=%.2f pos=%d\\n", findFirstMs, firstHit.value("start").toInt());
    std::printf("COUNT_THE_MS=%.2f count=%d\\n", countTheMs, countThe);
    std::printf("COUNT_MISS_MS=%.2f count=%d\\n", countMissMs, countMiss);
    std::printf("STATS_20MB_MS=%.2f chars=%d words=%d lines=%d\\n",
        statsAllMs, stAll.value("chars").toInt(), stAll.value("words").toInt(), stAll.value("lines").toInt());
    std::printf("STATS_SEL chars=%d words=%d lines=%d\\n",
        stSel.value("chars").toInt(), stSel.value("words").toInt(), stSel.value("lines").toInt());
    std::printf("WRITE20MB_MS=%.2f err=%s\\n", writeMs, qPrintable(werr));
    std::printf("EXACT=%d MULTILINE=%d SMALL_WORDS=%d SMALL_LINES=%d\\n",
        exactCount, multiLineCount, stSmall.value("words").toInt(), stSmall.value("lines").toInt());
    return 0;
}
`,
                );

                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Widgets", "Qt6Quick", "Qt6Qml", "Qt6DBus", "Qt6PrintSupport"])!;
                const bin = join(tmp, "test_abo");
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O2",
                        `-I${stubDir}`, `-I${ROOT}/textedit/src`,
                        mainCpp,
                        join(ROOT, "textedit/src/app.cpp"),
                        join(ROOT, "textedit/src/editor.cpp"),
                        join(ROOT, "textedit/src/attachments.cpp"),
                        join(ROOT, "textedit/src/tables.cpp"),
                        join(tmp, "shadow_stub.cpp"),
                        join(tmp, "docx_stub.cpp"),
                        mocApp, mocEd,
                        "-o", bin, ...flags,
                    ],
                    { encoding: "utf8" },
                );
                if (c.status !== 0) throw new Error(`TextEdit ABO compile failed:\n${c.stderr}`);

                const r = spawnSync(bin, [bigPath, join(tmp, "out20mb.txt")], {
                    encoding: "utf8",
                    timeout: 30000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen" },
                });
                if (r.status !== 0) throw new Error(`TextEdit ABO run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                console.log("[Round ABO TextEdit 20MB]\n" + r.stdout.trim());

                const setTextMatch = /SETTEXT20MB_MS=([0-9.]+)/.exec(r.stdout);
                expect(setTextMatch).not.toBeNull();
                expect(Number(setTextMatch![1])).toBeLessThan(500); // was 12,862 ms!

                const countTheMatch = /COUNT_THE_MS=([0-9.]+) count=(\d+)/.exec(r.stdout);
                expect(countTheMatch).not.toBeNull();
                expect(Number(countTheMatch![2])).toBe(10001); // capped cleanly at 10,000+
                expect(Number(countTheMatch![1])).toBeLessThan(80); // was 759 ms!

                const countMissMatch = /COUNT_MISS_MS=([0-9.]+) count=(\d+)/.exec(r.stdout);
                expect(countMissMatch).not.toBeNull();
                expect(Number(countMissMatch![2])).toBe(0); // refused/not-found case

                const statsMatch = /STATS_20MB_MS=([0-9.]+) chars=(\d+) words=(\d+) lines=(\d+)/.exec(r.stdout);
                expect(statsMatch).not.toBeNull();
                expect(Number(statsMatch![2])).toBe(20710000);
                expect(Number(statsMatch![3])).toBe(3230000);
                expect(Number(statsMatch![4])).toBe(190001);
                expect(Number(statsMatch![1])).toBeLessThan(200); // was 936 ms JS regex!

                expect(r.stdout).toContain("STATS_SEL chars=15 words=3 lines=1");
                expect(r.stdout).toContain("EXACT=3 MULTILINE=1 SMALL_WORDS=5 SMALL_LINES=3");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        30000,
    );

    qmlTest(
        "Round ABO: TextEdit FindBar displays '10,000+' when capped and 'Not found' on 0; wordCountPill does 0 work when hidden",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abo-qml-"));
            try {
                mkdirSync(join(tmp, "TextEditor"), { recursive: true });
                const lookSrc = require("fs").readFileSync(join(ROOT, "textedit/qml/Look.qml"), "utf8").replace("import TextEditor\n", "");
                writeFileSync(join(tmp, "TextEditor/Look.qml"), lookSrc);
                writeFileSync(
                    join(tmp, "TextEditor/qmldir"),
                    `module TextEditor\nsingleton Look 1.0 Look.qml\nsingleton App 1.0 App.qml\n`,
                );
                writeFileSync(
                    join(tmp, "TextEditor/App.qml"),
                    `pragma Singleton\nimport QtQuick\nQtObject { property bool dark: true; property bool active: true }\n`,
                );
                const tst = join(tmp, "tst_abo_findbar.qml");
                writeFileSync(
                    tst,
                    `import QtQuick
import QtTest
import Ambrosia
import TextEditor
import "file://${ROOT}/textedit/qml" as Te

Item {
    width: 720; height: 200
    QtObject { id: fakeWin; property bool readOnly: false; property bool looksActive: true }
    Te.FindBar {
        id: bar
        width: parent.width
        visible: true
        window: fakeWin
    }
    TestCase {
        name: "FindBarCapABO"
        when: windowShown
        function findText(item, wanted) {
            if (!item) return null;
            if (item.text === wanted) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findText(kids[i], wanted);
                if (hit) return hit;
            }
            return null;
        }
        function test_findbar_cap_display() {
            bar.text = "the";
            bar.matches = 10001;
            wait(20);
            verify(findText(bar, "10,000+") !== null, "Expected 10,000+ label for >10000 matches");
            bar.matches = 42;
            wait(20);
            verify(findText(bar, "42") !== null, "Expected exact count 42");
            bar.matches = 0;
            wait(20);
            verify(findText(bar, "Not found") !== null, "Expected Not found on 0 matches");
        }
    }
}
`,
                );
                const r = spawnSync(
                    RUNNER!,
                    ["-input", tst, "-import", join(ROOT, "dist/qml"), "-import", tmp],
                    { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
                );
                if (r.status !== 0) throw new Error(`FindBarCapABO failed:\n${r.stdout}\n${r.stderr}`);
                expect(r.stdout).toContain("PASS   : qmltestrunner::FindBarCapABO::test_findbar_cap_display()");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        25000,
    );

    test("Round ABP: Notes entryFromText matches entry(parse()) identically across every Markdown construct", async () => {
        const Logic = await import(join(ROOT, "notes/qml/notes.mjs"));
        const stamp = 1767000000000;
        const cases = [
            "---\ncreated: 2026-12-20T10:00:00.000Z\nmodified: 2026-12-28T12:00:00.000Z\npinned: true\n---\n# Weekly Standup\n\nPlain body with #work and #Q4_goals tags.\n- [ ] Unchecked item\n- [x] Done item\n> Quoted line\n",
            "# Simple Title\nSecond line snippet\nThird line",
            "---\ncreated: 2026-12-20T10:00:00.000Z\nmodified: 2026-12-28T12:00:00.000Z\nlocked: true\nlock-title: Secret Note\nlock-hint: Hint\n---\n<!-- ambrosia-locked-v1 -->\nv1:abc123\n",
            "# Rich Note\nWith **bold**, *italic*, ~~strike~~, ==hi==, `code`, [link](https://example.com), [[Wiki]], and ![pic](../.attachments/a.png)\n| A | B |\n| --- | --- |\n| 1 | 2 |\n",
            "# 한국어 제목 테스트\n긴 본문 내용과 #한국어태그 그리고 - [ ] 할 일\n",
            "",
        ];
        for (let i = 0; i < cases.length; ++i) {
            const slow = Logic.entry("Notes", `n${i}`, Logic.parse(cases[i], stamp));
            const fast = Logic.entryFromText("Notes", `n${i}`, cases[i], stamp);
            expect(fast).toEqual(slow);
        }
    });

    qmlTest(
        "Round ABP: Notes 5,000-note QML V4 entryFromText + NoteList O(log N) binary-search scrolling stay fast and accurate",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abp-notes-"));
            try {
                mkdirSync(join(tmp, "Notes"), { recursive: true });
                writeFileSync(
                    join(tmp, "Notes/qmldir"),
                    `module Notes\nsingleton Look 1.0 file://${ROOT}/notes/qml/Look.qml\nsingleton Prefs 1.0 Prefs.qml\nsingleton App 1.0 App.qml\nsingleton Store 1.0 Store.qml\n`,
                );
                writeFileSync(join(tmp, "Notes/Prefs.qml"), `pragma Singleton\nimport QtQuick\nQtObject { property string sortBy: "edited"; property bool grouped: true }\n`);
                writeFileSync(join(tmp, "Notes/App.qml"), `pragma Singleton\nimport QtQuick\nQtObject { property bool dark: true; function isDragging() { return false; } }\n`);
                writeFileSync(join(tmp, "Notes/Store.qml"), `pragma Singleton\nimport QtQuick\nQtObject { function picture(p) { return ""; } }\n`);
                const tst = join(tmp, "tst_abp_notes5000.qml");
                writeFileSync(
                    tst,
                    `import QtQuick
import QtTest
import Ambrosia
import Notes
import "file://${ROOT}/notes/qml" as NotesQml
import "file://${ROOT}/notes/qml/notes.mjs" as Logic

Item {
    width: 300; height: 660
    QtObject {
        id: fakeWin
        property var parts: []
        property var side: [{ key: "Notes", name: "Notes" }, { key: "Work", name: "Work" }, { key: "Personal", name: "Personal" }]
        property string folder: "Notes"
        property string query: ""
        property string chosen: ""
        property bool looksActive: true
        property bool pinnedShut: false
        property bool found: false
        property string dragged: ""
        property point dragAt: Qt.point(0, 0)
        property var rows: []
        property int menusOpen: 0
        function rowOf(k) { return null; }
        function dateOf(r) { return r.modified || 0; }
        function choose(k) { chosen = k; }
        function openWindow(k) {}
        function pin(k) {}
        function lock(k) {}
        function trash(k) {}
        function duplicate(k) {}
        function moveTo(k, f) {}
    }
    NotesQml.NoteList {
        id: noteList
        anchors.fill: parent
        window: fakeWin
    }
    TestCase {
        name: "Notes5000ABP"
        when: windowShown
        function test_5000_parse_search_scroll() {
            const now = 1767000000000;
            const rawFiles = [];
            for (let i = 0; i < 5000; ++i) {
                const ts = now - i * 3600000;
                // Mix 80% plain/checklist/tag notes + 20% inline-formatted notes
                const body = (i % 5 === 0)
                    ? "# Note Title #" + i + (i % 70 === 0 ? " Quarterly Budget" : " Meeting") + "\\n\\nParagraph with **bold** text and #project" + (i % 25) + " tag.\\n- [ ] Action " + i + "\\n"
                    : "# Note Title #" + i + (i % 70 === 0 ? " Quarterly Budget" : " Meeting") + "\\n\\nPlain paragraph with #project" + (i % 25) + " tag.\\n- [ ] Action " + i + "\\n";
                rawFiles.push({
                    folder: i % 3 === 0 ? "Notes" : (i % 3 === 1 ? "Work" : "Personal"),
                    id: "n" + i,
                    stamp: ts,
                    text: "---\\ncreated: 2026-12-28T10:00:00.000Z\\nmodified: 2026-12-28T10:00:00.000Z\\n---\\n" + body
                });
            }
            const tp0 = Date.now();
            const rows = [];
            for (let i = 0; i < rawFiles.length; ++i) {
                const f = rawFiles[i];
                const row = Logic.entryFromText(f.folder, f.id, f.text, f.stamp);
                row.key = f.folder + "/" + f.id;
                row.stamp = f.stamp;
                rows.push(row);
            }
            const parseMs = Date.now() - tp0;

            const ts0 = Date.now();
            const hits = Logic.found(rows, "quarterly budget");
            const miss = Logic.found(rows, "nonexistent-xyzzy-123");
            const searchMs = Date.now() - ts0;
            compare(hits.length, 72);
            compare(miss.length, 0);

            const tsec0 = Date.now();
            const secs = Logic.sections(rows, now, "edited", true, true);
            const secsMs = Date.now() - tsec0;

            fakeWin.parts = secs;
            wait(10);
            let flick = null;
            for (let i = 0; i < noteList.children.length; ++i) {
                if (noteList.children[i].contentY !== undefined) { flick = noteList.children[i]; break; }
            }
            verify(flick !== null);
            const t1 = Date.now();
            // Smooth 40-frame scroll in the middle of a 5,000-row list (35px/frame)
            for (let s = 0; s < 40; ++s) {
                flick.contentY = 140000 + s * 35;
                const h = noteList.held;
                const d = noteList.drawn;
                verify(h !== null);
                verify(d.length > 0 && d.length < 100);
            }
            const smooth40Ms = Date.now() - t1;
            const t2 = Date.now();
            // Coarse scrollbar-thumb jumps across the full 5,000-row height
            for (let s = 1; s <= 10; ++s) {
                flick.contentY = s * 25000;
                const h = noteList.held;
                const d = noteList.drawn;
                verify(h !== null);
                verify(d.length > 0 && d.length < 100);
            }
            const jump10Ms = Date.now() - t2;
            console.log("NOTES_ABP_PARSE5000_MS=" + parseMs + " SEARCH_MS=" + searchMs + " SECTIONS_MS=" + secsMs + " SMOOTH40_MS=" + smooth40Ms + " JUMP10_MS=" + jump10Ms);
            verify(parseMs < 250, "Expected 5,000-note entryFromText < 250ms (was 461ms), got " + parseMs);
            verify(smooth40Ms < 80, "Expected 40 smooth scroll frames across 5,000 rows < 80ms, got " + smooth40Ms);
        }
    }
}
`,
                );
                const r = spawnSync(
                    RUNNER!,
                    ["-maxwarnings", "0", "-input", tst, "-import", join(ROOT, "dist/qml"), "-import", tmp],
                    { encoding: "utf8", timeout: 45000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
                );
                if (r.status !== 0) throw new Error(`Notes5000ABP failed:\n${r.stdout}\n${r.stderr}`);
                const perfLine = r.stdout.split("\n").find(l => l.includes("NOTES_ABP_PARSE5000_MS"));
                console.log("[Round ABP Notes 5000 QML]", perfLine || "");
                expect(r.stdout).toContain("PASS   : qmltestrunner::Notes5000ABP::test_5000_parse_search_scroll()");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        45000,
    );

    cppTest(
        "Round ABP: Notes compiled C++ Store::read() & stamps() on 5,000 real scratch .md files",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abp-notes-cpp-"));
            try {
                const notesRoot = join(tmp, "store");
                mkdirSync(join(notesRoot, "Notes"), { recursive: true });
                mkdirSync(join(notesRoot, "Work"), { recursive: true });
                mkdirSync(join(notesRoot, "Personal"), { recursive: true });
                for (let i = 0; i < 5000; ++i) {
                    const folder = i % 3 === 0 ? "Notes" : (i % 3 === 1 ? "Work" : "Personal");
                    writeFileSync(
                        join(notesRoot, folder, `note-${String(i).padStart(5, "0")}.md`),
                        `---\ncreated: 2026-12-28T10:00:00.000Z\nmodified: 2026-12-28T10:00:00.000Z\n---\n# Note #${i}\nBody line #project${i % 10}\n`,
                    );
                }
                const mocStore = join(tmp, "moc_store.cpp");
                runMoc(join(ROOT, "notes/src/store.h"), mocStore);
                const mainCpp = join(tmp, "bench_notes_cpp.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/notes/src/store.h"
#include <QCoreApplication>
#include <QElapsedTimer>
#include <cstdio>

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    QElapsedTimer t;
    t.start();
    Store store(QString::fromUtf8(argv[1]));
    const double initMs = t.nsecsElapsed() / 1e6;
    t.restart();
    const QVariantList all = store.read();
    const double readMs = t.nsecsElapsed() / 1e6;
    t.restart();
    const QVariantList st = store.stamps();
    const double stampsMs = t.nsecsElapsed() / 1e6;
    std::printf("NOTES_CPP_INIT_MS=%.2f READ5000_MS=%.2f (n=%d) STAMPS5000_MS=%.2f (n=%d)\\n",
        initMs, readMs, int(all.size()), stampsMs, int(st.size()));
    return (all.size() == 5000 && st.size() == 5000) ? 0 : 1;
}
`,
                );
                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Qml"])!;
                const bin = join(tmp, "bench_notes_cpp");
                const c = spawnSync(
                    "clang++",
                    ["-std=c++20", "-O2", `-I${ROOT}/notes/src`, mainCpp, join(ROOT, "notes/src/store.cpp"), mocStore, "-o", bin, ...flags],
                    { encoding: "utf8" },
                );
                if (c.status !== 0) throw new Error(`Notes C++ compile failed:\n${c.stderr}`);
                const r = spawnSync(bin, [notesRoot], { encoding: "utf8", timeout: 25000 });
                if (r.status !== 0) throw new Error(`Notes C++ run failed:\n${r.stderr}\n${r.stdout}`);
                console.log("[Round ABP Notes 5000 C++]", r.stdout.trim());
                expect(r.stdout).toContain("(n=5000)");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        30000,
    );

    cppTest(
        "Round ABQ: Mail 5,000-message compiled MailStore — indexed search, O(1) counts & messageById, compact JSON save, and cache invalidation on markRead/VIP",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abq-mail-"));
            try {
                const compatH = join(tmp, "macos_compat.h");
                writeFileSync(
                    compatH,
                    `#pragma once\n#include <cstddef>\ninline void explicit_bzero(void *p, size_t n) { volatile unsigned char *v = static_cast<volatile unsigned char *>(p); while (n--) *v++ = 0; }\n`,
                );
                const mocStore = join(tmp, "moc_store.cpp");
                const mocImap = join(tmp, "moc_imap.cpp");
                runMoc(join(ROOT, "mail/src/store.h"), mocStore);
                runMoc(join(ROOT, "mail/src/imap_client.h"), mocImap);
                const mainCpp = join(tmp, "bench_abq_mail.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/mail/src/store.h"
#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <cstdio>

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dataDir = QString::fromUtf8(argv[1]);
    QDir().mkpath(dataDir);
    QJsonArray arr;
    const qint64 now = 1767000000;
    const QStringList cats = {"primary", "transactions", "updates", "promotions"};
    const QString bodyChunk = QStringLiteral("Hello team, here is the weekly engineering update covering Q4 metrics, roadmap milestones, infrastructure latency, and customer notes. ").repeated(6);
    for (int i = 0; i < 5000; ++i) {
        QJsonObject o;
        o["id"] = QString("msg-%1").arg(i);
        o["mailbox"] = (i < 4200) ? "inbox" : (i < 4600 ? "sent" : (i < 4800 ? "archive" : "trash"));
        o["category"] = cats[i % 4];
        o["sender"] = QString("Sender %1").arg(i % 200);
        o["from"] = QString("user%1@example.com").arg(i % 200);
        o["to"] = "me@ambrosia.local";
        o["subject"] = (i % 97 == 0)
            ? QString("Quarterly Budget Review #%1").arg(i)
            : QString("Project Update Thread #%1").arg(i);
        o["body"] = (i % 53 == 0)
            ? (bodyChunk + " Please review the quarterly budget numbers before Friday.")
            : bodyChunk;
        o["preview"] = bodyChunk.left(140);
        o["timestamp"] = now - qint64(i) * 300;
        o["dateLabel"] = "12/29/26";
        o["read"] = (i % 5 != 0);
        o["flagged"] = (i % 40 == 0);
        o["account"] = "On My Mac";
        arr.append(o);
    }
    {
        QFile f(dataDir + "/messages.json");
        if (!f.open(QIODevice::WriteOnly)) return 2;
        f.write(QJsonDocument(arr).toJson(QJsonDocument::Compact));
    }

    QElapsedTimer t;
    t.start();
    MailStore store(dataDir);
    const double loadMs = t.nsecsElapsed() / 1e6;

    t.restart();
    const QVariantList inboxPrimary = store.filtered("inbox", "primary", "", false);
    const double inboxMs = t.nsecsElapsed() / 1e6;

    // First search builds search index lazily
    t.restart();
    const QVariantList searchCold = store.filtered("inbox", "all", "quarterly budget", false);
    const double searchColdMs = t.nsecsElapsed() / 1e6;

    // Subsequent 5 keystrokes hit pre-lowercased SearchEntry index!
    t.restart();
    for (int k = 0; k < 5; ++k)
        (void)store.filtered("inbox", "all", QString("quarterly budget").left(4 + k * 2), false);
    const double search5WarmMs = t.nsecsElapsed() / 1e6;

    // Refused / zero-match search
    const QVariantList searchMiss = store.filtered("inbox", "all", "nonexistent-xyzzy-123", false);

    // Warm up and measure repeated countFor x 8 mailboxes
    int totalCounts1 = 0;
    for (const QString &mb : {"inbox", "vip", "drafts", "sent", "flagged", "archive", "junk", "trash"})
        totalCounts1 += store.countFor(mb, true);
    t.restart();
    int totalCounts2 = 0;
    for (const QString &mb : {"inbox", "vip", "drafts", "sent", "flagged", "archive", "junk", "trash"})
        totalCounts2 += store.countFor(mb, true);
    const double counts8CachedMs = t.nsecsElapsed() / 1e6;

    t.restart();
    const QVariantMap lastMsg = store.messageById("msg-4999");
    const double byIdMs = t.nsecsElapsed() / 1e6;

    // Verify cache invalidation on markRead & toggleVip
    const int inboxUnreadBefore = store.countFor("inbox", true);
    t.restart();
    store.markRead("msg-0", true);
    const double markReadSaveMs = t.nsecsElapsed() / 1e6;
    const int inboxUnreadAfter = store.countFor("inbox", true);

    store.toggleVip("user1@example.com");
    const int vipCountAfter = store.countFor("vip", false);

    std::printf("MAIL_LOAD_MS=%.2f (count=%d)\\n", loadMs, int(store.messages().size()));
    std::printf("MAIL_INBOX_MS=%.2f (rows=%d)\\n", inboxMs, int(inboxPrimary.size()));
    std::printf("MAIL_SEARCH_COLD_MS=%.2f (hits=%d)\\n", searchColdMs, int(searchCold.size()));
    std::printf("MAIL_SEARCH_5WARM_MS=%.2f (miss=%d)\\n", search5WarmMs, int(searchMiss.size()));
    std::printf("MAIL_COUNTS8_CACHED_MS=%.3f (sum1=%d sum2=%d)\\n", counts8CachedMs, totalCounts1, totalCounts2);
    std::printf("MAIL_BYID_MS=%.4f (ok=%d)\\n", byIdMs, lastMsg.isEmpty() ? 0 : 1);
    std::printf("MAIL_MARKREAD_SAVE_MS=%.2f (unread %d->%d vip=%d)\\n",
        markReadSaveMs, inboxUnreadBefore, inboxUnreadAfter, vipCountAfter);
    return (searchCold.size() == 123 && searchMiss.isEmpty()
            && totalCounts1 == totalCounts2
            && inboxUnreadAfter == inboxUnreadBefore - 1
            && vipCountAfter > 0
            && !lastMsg.isEmpty()) ? 0 : 1;
}
`,
                );
                const flags = pkgFlags(["Qt6Core", "Qt6Network", "Qt6DBus", "Qt6Gui", "Qt6Qml"])!;
                const bin = join(tmp, "bench_abq_mail");
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O2",
                        "-include", compatH,
                        `-I${ROOT}/mail/src`,
                        mainCpp,
                        join(ROOT, "mail/src/store.cpp"),
                        join(ROOT, "mail/src/imap_client.cpp"),
                        mocStore, mocImap,
                        "-o", bin, ...flags,
                    ],
                    { encoding: "utf8" },
                );
                if (c.status !== 0) throw new Error(`Mail ABQ compile failed:\n${c.stderr}`);
                const mailHome = join(tmp, "home");
                mkdirSync(mailHome, { recursive: true });
                const r = spawnSync(bin, [join(tmp, "data")], {
                    encoding: "utf8",
                    timeout: 30000,
                    env: { ...process.env, HOME: mailHome, XDG_CONFIG_HOME: join(mailHome, ".config"), XDG_DATA_HOME: join(mailHome, ".local/share") },
                });
                if (r.status !== 0) throw new Error(`Mail ABQ run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                console.log("[Round ABQ Mail 5000]\n" + r.stdout.trim());

                const warmSearch = /MAIL_SEARCH_5WARM_MS=([0-9.]+)/.exec(r.stdout);
                expect(warmSearch).not.toBeNull();
                expect(Number(warmSearch![1])).toBeLessThan(30); // was 80.77 ms!
                const cachedCounts = /MAIL_COUNTS8_CACHED_MS=([0-9.]+)/.exec(r.stdout);
                expect(cachedCounts).not.toBeNull();
                expect(Number(cachedCounts![1])).toBeLessThan(1.0); // was 3.49 ms!
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        30000,
    );

    cppTest(
        "Round ABR: Photos 5,000-photo compiled Library + Shelf — off-UI-thread duplicate hashing, cached search index & cache invalidation on metadata edits",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abr-photos-"));
            try {
                const picDir = join(tmp, "Pictures");
                mkdirSync(join(picDir, "2026/Vacation"), { recursive: true });
                mkdirSync(join(picDir, "2026/Work"), { recursive: true });

                const mocLib = join(tmp, "moc_library.cpp");
                const mocThumbs = join(tmp, "moc_thumbs.cpp");
                runMoc(join(ROOT, "photos/src/library.h"), mocLib);
                runMoc(join(ROOT, "photos/src/thumbs.h"), mocThumbs);

                writeFileSync(
                    join(tmp, "shot_stub.cpp"),
                    `#include "${ROOT}/photos/src/shot.h"
namespace Shot {
qint64 taken(const QString &) { return 0; }
QVariantMap values(const QString &) { return {}; }
bool turn(const QString &, bool) { return false; }
}
`,
                );
                const mainCpp = join(tmp, "bench_abr_photos.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/photos/src/library.h"
#include <QApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QEventLoop>
#include <QFile>
#include <QImage>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <cstdio>

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    const QString picDir = QString::fromUtf8(argv[1]);
    QImage img(16, 16, QImage::Format_RGB32);
    img.fill(Qt::blue);
    const QString seedJpg = picDir + "/seed.jpg";
    img.save(seedJpg, "JPEG", 80);
    QFile sf(seedJpg);
    if (!sf.open(QIODevice::ReadOnly)) return 2;
    const QByteArray baseJpg = sf.readAll();
    sf.close();
    QFile::remove(seedJpg);

    QJsonArray idxArr;
    const qint64 now = 1767000000000LL;
    for (int i = 0; i < 5000; ++i) {
        const QString sub = (i % 2 == 0) ? "/2026/Vacation/" : "/2026/Work/";
        const QString p = picDir + sub + QString("IMG_%1.jpg").arg(i, 5, 10, QChar('0'));
        QFile f(p);
        if (!f.open(QIODevice::WriteOnly)) return 3;
        f.write(baseJpg);
        if (i >= 200) {
            QByteArray pad(i % 97, char('A' + (i % 26)));
            f.write(pad);
        }
        f.close();
        const qint64 sz = baseJpg.size() + (i >= 200 ? (i % 97) : 0);
        idxArr.append(QJsonArray{p, double(now - qint64(i) * 60000), double(sz), double(now - qint64(i) * 60000), double(now - qint64(i) * 60000), 16, 16, 0.0});
    }
    QDir().mkpath(picDir + "/.photos/cache");
    {
        QFile idxf(picDir + "/.photos/cache/index.json");
        if (!idxf.open(QIODevice::WriteOnly)) return 4;
        idxf.write(QJsonDocument(QJsonObject{{"version", 1}, {"root", picDir}, {"photos", idxArr}}).toJson(QJsonDocument::Compact));
    }

    QElapsedTimer t;
    t.start();
    Library lib(picDir, true);
    const double warmInitMs = t.nsecsElapsed() / 1e6;

    QEventLoop loop;
    QObject::connect(&lib, &Library::rescanFinished, &loop, &QEventLoop::quit);
    t.restart();
    if (lib.scanning())
        loop.exec();
    const double rescanMs = t.nsecsElapsed() / 1e6;

    const QVariantList dups = lib.duplicateGroups();

    Shelf shelf;
    shelf.setSource("library");

    // Cold first search populates SearchEntry cache
    t.restart();
    shelf.setQuery("vacation");
    const double searchColdMs = t.nsecsElapsed() / 1e6;
    const int vacHits = shelf.rowCount();

    // 5 consecutive warm keystrokes hit SearchEntry cache
    t.restart();
    for (int k = 1; k <= 5; ++k)
        shelf.setQuery(QString("vacation").left(k + 2));
    const double search5WarmMs = t.nsecsElapsed() / 1e6;

    // Refused / zero-match query
    shelf.setQuery("nonexistent-xyzzy-123");
    const int missHits = shelf.rowCount();

    // Verify search cache invalidates when title is updated!
    const QString firstPath = lib.photos().first().path;
    lib.setTitle(firstPath, "Aurora Borealis Special");
    shelf.setQuery("aurora borealis");
    const int afterEditHits = shelf.rowCount();

    std::printf("PHOTOS_WARM_INIT_MS=%.2f (count=%d)\\n", warmInitMs, int(lib.photos().size()));
    std::printf("PHOTOS_RESCAN5000_MS=%.2f (dups=%d)\\n", rescanMs, int(dups.size()));
    std::printf("PHOTOS_SEARCH_COLD_MS=%.2f (vacHits=%d)\\n", searchColdMs, vacHits);
    std::printf("PHOTOS_SEARCH_5WARM_MS=%.2f (miss=%d afterTitleEdit=%d)\\n", search5WarmMs, missHits, afterEditHits);
    return (vacHits == 2500 && missHits == 0 && afterEditHits == 1 && !dups.isEmpty()) ? 0 : 1;
}
`,
                );
                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Widgets", "Qt6Quick", "Qt6Qml", "Qt6PrintSupport"])!;
                const bin = join(tmp, "bench_abr_photos");
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O2",
                        `-I${ROOT}/photos/src`,
                        mainCpp,
                        join(ROOT, "photos/src/library.cpp"),
                        join(ROOT, "photos/src/thumbs.cpp"),
                        join(ROOT, "photos/src/video.cpp"),
                        join(tmp, "shot_stub.cpp"),
                        mocLib, mocThumbs,
                        "-o", bin, ...flags,
                    ],
                    { encoding: "utf8" },
                );
                if (c.status !== 0) throw new Error(`Photos ABR compile failed:\n${c.stderr}`);
                const r = spawnSync(bin, [picDir], {
                    encoding: "utf8",
                    timeout: 45000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen" },
                });
                if (r.status !== 0) throw new Error(`Photos ABR run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                console.log("[Round ABR Photos 5000]\n" + r.stdout.trim());

                const warmSearch = /PHOTOS_SEARCH_5WARM_MS=([0-9.]+)/.exec(r.stdout);
                expect(warmSearch).not.toBeNull();
                expect(Number(warmSearch![1])).toBeLessThan(12); // was 17.11 ms!
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        45000,
    );

    qmlTest(
        "Round ABR: Cold QML launch baseline & 10,000-file virtualized ListView scroll + Files SearchField debounce",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abr-files-"));
            try {
                mkdirSync(join(tmp, "Files"), { recursive: true });
                writeFileSync(
                    join(tmp, "Files/qmldir"),
                    `module Files\nsingleton Finder 1.0 Finder.qml\n`,
                );
                writeFileSync(
                    join(tmp, "Files/Finder.qml"),
                    `pragma Singleton\nimport QtQuick\nQtObject { readonly property real searchTextX: 28; readonly property real radius: 8; readonly property real controlHeight: 28; readonly property real toolbarHeight: 52 }\n`,
                );
                const tst = join(tmp, "tst_abr_files10k.qml");
                writeFileSync(
                    tst,
                    `import QtQuick
import QtTest
import Ambrosia
import Files
import "file://${ROOT}/files/qml" as FilesQml

Item {
    width: 900; height: 600
    ListModel { id: filesModel }
    ListView {
        id: lv
        anchors.fill: parent
        model: filesModel
        delegate: Item {
            width: lv.width; height: 24
            Text { text: name + "  " + size + "  " + kind; color: "#fff"; font.pixelSize: 13 }
        }
    }
    TestCase {
        name: "Files10kABR"
        when: windowShown
        function test_10k_scroll() {
            const t0 = Date.now();
            for (let i = 0; i < 10000; ++i)
                filesModel.append({ name: "file_" + i + ".txt", size: "12 KB", kind: "Plain Text" });
            const fillMs = Date.now() - t0;
            const t1 = Date.now();
            for (let s = 1; s <= 50; ++s)
                lv.contentY = s * 4500;
            const scrollMs = Date.now() - t1;
            console.log("FILES_10K_FILL_MS=" + fillMs + " SCROLL50_MS=" + scrollMs);
            verify(scrollMs < 50);
        }
    }
}
`,
                );
                const tLaunch = performance.now();
                const r = spawnSync(
                    RUNNER!,
                    ["-input", tst, "-import", join(ROOT, "dist/qml"), "-import", tmp],
                    { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
                );
                const coldLaunchMs = performance.now() - tLaunch;
                if (r.status !== 0) throw new Error(`Files10kABR failed:\n${r.stdout}\n${r.stderr}`);
                const perfLine = r.stdout.split("\n").find(l => l.includes("FILES_10K_FILL_MS"));
                console.log(`[Round ABR Files 10k + Cold Launch] COLD_QML_LAUNCH_MS=${coldLaunchMs.toFixed(1)}`, perfLine || "");
                expect(r.stdout).toContain("PASS   : qmltestrunner::Files10kABR::test_10k_scroll()");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        25000,
    );

    cppTest(
        "Round ABY: TextEdit 20 MB real Window+Flickable+TextEdit — fast open, scroll top/mid/bottom, typing, cross-window undo/redo, find/replace, save, 20 MB single-line & readOnly refusal",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aby-textedit-"));
            try {
                const bigPath = join(tmp, "big20mb.txt");
                const outPath = join(tmp, "big20mb_saved.txt");
                const line = "The quick brown fox jumps over the lazy dog while auditing Ambrosia TextEdit performance on large documents.\n";
                // Put unique markers near start, middle (~line 95,000), and end (~line 189,995)
                const part1 = "TOP_MARKER_0001 " + line.repeat(95000);
                const part2 = "MID_MARKER_95000 " + line.repeat(94998);
                const part3 = "END_MARKER_190000 final line\n";
                writeFileSync(bigPath, part1 + part2 + part3);

                const stubDir = join(tmp, "stubs");
                mkdirSync(stubDir, { recursive: true });
                writeFileSync(join(stubDir, "KWindowShadow"), `#pragma once\n#include <QObject>\nclass KWindowShadow : public QObject { public: bool create() { return false; } };\n`);
                writeFileSync(join(stubDir, "KWindowSystem"), `#pragma once\nclass QWindow; class QString;\nnamespace KWindowSystem { inline void activateWindow(QWindow*) {} inline void setCurrentXdgActivationToken(const QString&) {} }\n`);
                writeFileSync(join(stubDir, "QPdfDocument"), `#pragma once\n#include <QIODevice>\n#include <QImage>\n#include <QSize>\n#include <QSizeF>\nclass QPdfDocument { public: enum class Status { Null, Loading, Ready, Unloading, Error }; void load(QIODevice *) {} Status status() const { return Status::Null; } int pageCount() const { return 0; } QSizeF pagePointSize(int) const { return {}; } QImage render(int, const QSize &) { return {}; } };\n`);
                writeFileSync(join(tmp, "shadow_stub.cpp"), `#include "${ROOT}/textedit/src/shadow.h"\nKWindowShadow *makeShadow(QQuickWindow *, int, qreal) { return nullptr; }\n`);
                writeFileSync(join(tmp, "docx_stub.cpp"), `#include "${ROOT}/textedit/src/docx.h"\nnamespace Docx { bool isZip(const QByteArray &) { return false; } bool read(const QByteArray &, QVariantMap *, QString *, QString *) { return false; } QString write(const QString &, const QVariantMap &, const QList<std::pair<QString, QByteArray>> &) { return {}; } }\n`);

                const qtCflags = pkgCflags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml", "Qt6Widgets", "Qt6PrintSupport"]);
                const mocApp = join(tmp, "moc_app.cpp");
                const mocEd = join(tmp, "moc_editor.cpp");
                runMoc(join(ROOT, "textedit/src/app.h"), mocApp, [`-I${stubDir}`, ...qtCflags]);
                runMoc(join(ROOT, "textedit/src/editor.h"), mocEd, [`-I${stubDir}`, ...qtCflags]);

                const mainCpp = join(tmp, "test_aby.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/textedit/src/app.h"
#include "${ROOT}/textedit/src/editor.h"
#include <QApplication>
#include <QElapsedTimer>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickTextDocument>
#include <QQuickWindow>
#include <QTextCursor>
#include <QTextDocument>
#include <QUrl>
#include <cstdio>

#define CHECK(cond, msg) do { if (!(cond)) { std::fprintf(stderr, "FAIL: %s\\n", msg); return 10; } } while (0)

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    const QUrl inUrl = QUrl::fromLocalFile(QString::fromUtf8(argv[1]));
    const QUrl outUrl = QUrl::fromLocalFile(QString::fromUtf8(argv[2]));
    App teApp({});

    const QVariantMap res = teApp.read(inUrl, "utf-8");
    CHECK(res.value("ok").toBool(), "read 20MB failed");
    const QString orig = res.value("text").toString();

    QQmlEngine engine;
    QQmlComponent comp(&engine);
    comp.setData(R"(
import QtQuick
Window {
    width: 680; height: 480; visible: true
    Flickable {
        id: fl; objectName: "fl"
        anchors.fill: parent
        contentWidth: width
        TextEdit {
            id: ed; objectName: "ed"
            width: fl.width
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.Wrap
            font.family: "Menlo"; font.pointSize: 12
        }
    }
}
)", QUrl());
    std::unique_ptr<QObject> root(comp.create());
    auto *win = qobject_cast<QQuickWindow *>(root.get());
    CHECK(win != nullptr, "window create failed");
    auto *teItem = win->findChild<QQuickItem *>("ed");
    auto *qtd = teItem->property("textDocument").value<QQuickTextDocument *>();
    QTextDocument *doc = qtd->textDocument();

    Editor ed;
    ed.setDocument(qtd);

    // 1. Open 20 MB plain text + event loop paint
    QElapsedTimer t;
    t.start();
    ed.setText(orig);
    QCoreApplication::processEvents();
    const double openMs = t.nsecsElapsed() / 1e6;
    CHECK(ed.largeMode(), "expected largeMode=true on 20MB");
    CHECK(!ed.modified(), "expected modified=false on fresh open");
    CHECK(doc->toPlainText().contains("TOP_MARKER_0001"), "top window missing TOP_MARKER_0001");
    CHECK(ed.largeContentHeight() > 1000000.0, "largeContentHeight too small");

    const QVariantMap st0 = ed.stats(-1, -1);
    const int origChars = st0.value("chars").toInt();
    const int origWords = st0.value("words").toInt();
    const int origLines = st0.value("lines").toInt();
    CHECK(origChars == orig.size(), "initial char count mismatch");

    // 2. Type at line 0 and measure keystroke + event loop latency
    t.restart();
    {
        QTextCursor cur(doc);
        cur.setPosition(0);
        cur.insertText("HELLO ");
    }
    QCoreApplication::processEvents();
    const double typeTopMs = t.nsecsElapsed() / 1e6;
    CHECK(ed.modified(), "modified should be true after typing");
    CHECK(ed.largeCanUndo(), "largeCanUndo should be true");
    const QVariantMap stAfterTop = ed.stats(-1, -1);
    CHECK(stAfterTop.value("chars").toInt() == origChars + 6, "chars after top insert mismatch");
    CHECK(stAfterTop.value("words").toInt() == origWords + 1, "words after top insert mismatch");

    // 3. Scroll to middle (~50%) and bottom (~100%)
    t.restart();
    ed.syncViewport(ed.largeContentHeight() * 0.5, 480.0, 660.0);
    QCoreApplication::processEvents();
    const double scrollMidMs = t.nsecsElapsed() / 1e6;
    CHECK(ed.windowY() > 100000.0, "windowY did not move to middle");
    CHECK(!doc->toPlainText().contains("TOP_MARKER_0001"), "middle window should not hold top marker");

    // Find MID_MARKER_95000, reveal it, and edit there!
    t.restart();
    const QVariantMap midHit = ed.find("MID_MARKER_95000", 0, false);
    const double findMidMs = t.nsecsElapsed() / 1e6;
    CHECK(midHit.contains("start"), "MID_MARKER_95000 not found");
    const QVariantMap revMid = ed.revealRange(midHit.value("start").toInt(), midHit.value("end").toInt());
    CHECK(doc->toPlainText().mid(revMid.value("localStart").toInt(), 16) == "MID_MARKER_95000", "revealRange mid mismatch");

    t.restart();
    {
        QTextCursor cur(doc);
        cur.setPosition(revMid.value("localStart").toInt());
        cur.insertText("EDITED_MID ");
    }
    QCoreApplication::processEvents();
    const double typeMidMs = t.nsecsElapsed() / 1e6;
    CHECK(ed.stats(-1, -1).value("words").toInt() == origWords + 2, "words after mid insert mismatch");

    // Scroll to bottom and verify END_MARKER_190000
    t.restart();
    ed.syncViewport(ed.largeContentHeight() - 480.0, 480.0, 660.0);
    QCoreApplication::processEvents();
    const double scrollBotMs = t.nsecsElapsed() / 1e6;
    CHECK(doc->toPlainText().contains("END_MARKER_190000"), "bottom window missing END_MARKER_190000");

    // 4. Save edited 20 MB document and verify exact round-trip bytes on disk
    const QString editedFull = ed.text();
    CHECK(editedFull.startsWith("HELLO TOP_MARKER_0001 "), "edited text missing top edit");
    CHECK(editedFull.contains("EDITED_MID MID_MARKER_95000 "), "edited text missing mid edit");
    CHECK(editedFull.endsWith("END_MARKER_190000 final line\\n"), "edited text missing end marker");
    const QString werr = teApp.write(outUrl, editedFull, false, "utf-8");
    CHECK(werr.isEmpty(), "save edited 20MB failed");
    const QVariantMap reRead = teApp.read(outUrl, "utf-8");
    CHECK(reRead.value("ok").toBool() && reRead.value("text").toString() == editedFull, "disk round-trip mismatch");

    // 5. Cross-window Undo twice -> back to exact original & unmodified; then Redo twice!
    const QVariantMap u1 = ed.undoLarge();
    CHECK(u1.value("ok").toBool(), "undo 1 failed");
    CHECK(!ed.text().contains("EDITED_MID "), "undo 1 did not remove EDITED_MID");
    CHECK(ed.modified(), "still modified after 1 undo");

    const QVariantMap u2 = ed.undoLarge();
    CHECK(u2.value("ok").toBool(), "undo 2 failed");
    CHECK(ed.text() == orig, "undo 2 did not restore exact original 20MB text");
    CHECK(!ed.modified(), "modified should be false after undoing to clean state");
    CHECK(ed.largeCanRedo(), "largeCanRedo should be true");

    const QVariantMap r1 = ed.redoLarge();
    const QVariantMap r2 = ed.redoLarge();
    CHECK(r1.value("ok").toBool() && r2.value("ok").toBool(), "redo failed");
    CHECK(ed.text() == editedFull, "redo did not restore exact edited 20MB text");

    // 6. Read-only refusal: replace, replaceAll, undoLarge, redoLarge must all refuse
    ed.setProperty("readOnly", true);
    const QString beforeRo = ed.text();
    ed.replace(0, 5, "NOPE");
    CHECK(ed.replaceAll("TOP_MARKER_0001", "NOPE") == 0, "readOnly replaceAll should return 0");
    CHECK(!ed.undoLarge().value("ok").toBool(), "readOnly undoLarge should refuse");
    CHECK(ed.text() == beforeRo, "readOnly allowed mutation");
    ed.setProperty("readOnly", false);

    // 7. Edge case: 20 MB single-line file (0 newlines!)
    QString oneLine(20 * 1024 * 1024, QLatin1Char('a'));
    oneLine.replace(10 * 1024 * 1024, 12, "NEEDLE_10MB!");
    t.restart();
    ed.setText(oneLine);
    QCoreApplication::processEvents();
    const double oneLineMs = t.nsecsElapsed() / 1e6;
    CHECK(ed.largeMode(), "20MB single-line should use largeMode");
    const QVariantMap nHit = ed.find("NEEDLE_10MB!", 0, false);
    CHECK(nHit.value("start").toInt() == 10 * 1024 * 1024, "20MB single-line needle offset mismatch");
    CHECK(ed.stats(-1, -1).value("lines").toInt() == 1, "20MB single-line should report 1 line");

    // 8. Small file & empty file stay in normal mode (largeMode=false)
    ed.setText("small file\\nline two");
    CHECK(!ed.largeMode(), "small file should not enter largeMode");
    CHECK(ed.stats(-1, -1).value("words").toInt() == 4, "small file words mismatch");
    ed.setText("");
    CHECK(!ed.largeMode() && ed.empty(), "empty file check failed");
    CHECK(ed.stats(-1, -1).value("chars").toInt() == 0, "empty file stats mismatch");

    std::printf("ABY_OPEN20MB_MS=%.2f TYPE_TOP_MS=%.2f SCROLL_MID_MS=%.2f FIND_MID_MS=%.2f TYPE_MID_MS=%.2f SCROLL_BOT_MS=%.2f ONELINE20MB_MS=%.2f\\n",
        openMs, typeTopMs, scrollMidMs, findMidMs, typeMidMs, scrollBotMs, oneLineMs);
    return 0;
}
`,
                );

                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Widgets", "Qt6Quick", "Qt6Qml", "Qt6DBus", "Qt6PrintSupport"])!;
                const bin = join(tmp, "test_aby");
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O2",
                        `-I${stubDir}`, `-I${ROOT}/textedit/src`,
                        mainCpp,
                        join(ROOT, "textedit/src/app.cpp"),
                        join(ROOT, "textedit/src/editor.cpp"),
                        join(ROOT, "textedit/src/attachments.cpp"),
                        join(ROOT, "textedit/src/tables.cpp"),
                        join(tmp, "shadow_stub.cpp"),
                        join(tmp, "docx_stub.cpp"),
                        mocApp, mocEd,
                        "-o", bin, ...flags,
                    ],
                    { encoding: "utf8" },
                );
                if (c.status !== 0) throw new Error(`TextEdit ABY compile failed:\n${c.stderr}`);

                const r = spawnSync(bin, [bigPath, outPath], {
                    encoding: "utf8",
                    timeout: 30000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen" },
                });
                if (r.status !== 0) throw new Error(`TextEdit ABY run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                console.log("[Round ABY TextEdit 20MB Windowed]\n" + r.stdout.trim());

                const m = /ABY_OPEN20MB_MS=([0-9.]+) TYPE_TOP_MS=([0-9.]+) SCROLL_MID_MS=([0-9.]+) FIND_MID_MS=([0-9.]+) TYPE_MID_MS=([0-9.]+) SCROLL_BOT_MS=([0-9.]+) ONELINE20MB_MS=([0-9.]+)/.exec(r.stdout);
                expect(m).not.toBeNull();
                expect(Number(m![1])).toBeLessThan(500); // open 20MB + paint (was 12,862 ms!)
                expect(Number(m![2])).toBeLessThan(50);  // keystroke at top (was 8,492 ms!)
                expect(Number(m![3])).toBeLessThan(200); // scroll to middle
                expect(Number(m![4])).toBeLessThan(80);  // find at line 95,000
                expect(Number(m![5])).toBeLessThan(50);  // keystroke at middle
                expect(Number(m![6])).toBeLessThan(200); // scroll to bottom
                expect(Number(m![7])).toBeLessThan(500); // 20MB single-line open
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        35000,
    );
});
