import { describe, expect, test } from "bun:test";
import { chmodSync, existsSync, mkdtempSync, mkdirSync, readFileSync, rmSync, symlinkSync, writeFileSync } from "fs";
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

const RUNNER = findQmlTestRunner();
const MOC = findMoc();
const qmlTest = test.skipIf(!RUNNER);
const cppTest = test.skipIf(!MOC || !pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml"]));

function runMoc(header: string, outCpp: string, extraArgs: string[] = []) {
    if (!MOC) throw new Error("moc unavailable");
    const r = spawnSync(MOC, [...extraArgs, header, "-o", outCpp], { encoding: "utf8" });
    if (r.status !== 0) throw new Error(`moc failed for ${header}:\n${r.stderr}`);
}

describe("Losing nothing — atomic saves, SIGKILL mid-write, full volume, read-only, external change & two windows (Real-Usage Queue #2)", () => {
    cppTest(
        "Round ABS: TextEdit compiled App::write refuses chmod 0444 read-only, preserves symlink & xattrs, survives RLIMIT_FSIZE full disk & SIGKILL mid-write with zero half-written files",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abs-textedit-"));
            try {
                const stubDir = join(tmp, "stubs");
                mkdirSync(stubDir, { recursive: true });
                writeFileSync(join(stubDir, "KWindowShadow"), `#pragma once\n#include <QObject>\nclass KWindowShadow : public QObject { public: bool create() { return false; } };\n`);
                writeFileSync(join(stubDir, "KWindowSystem"), `#pragma once\nclass QWindow; class QString;\nnamespace KWindowSystem { inline void activateWindow(QWindow*) {} inline void setCurrentXdgActivationToken(const QString&) {} }\n`);
                writeFileSync(join(tmp, "shadow_stub.cpp"), `#include "${ROOT}/textedit/src/shadow.h"\nKWindowShadow *makeShadow(QQuickWindow *, int, qreal) { return nullptr; }\n`);
                writeFileSync(join(tmp, "docx_stub.cpp"), `#include "${ROOT}/textedit/src/docx.h"\nnamespace Docx { bool isZip(const QByteArray &) { return false; } bool read(const QByteArray &, QVariantMap *, QString *, QString *) { return false; } QString write(const QString &, const QVariantMap &, const QList<std::pair<QString, QByteArray>> &) { return {}; } }\n`);

                const qtCflags = pkgCflags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml", "Qt6Widgets"]);
                const mocApp = join(tmp, "moc_app.cpp");
                runMoc(join(ROOT, "textedit/src/app.h"), mocApp, [`-I${stubDir}`, ...qtCflags]);

                const mainCpp = join(tmp, "test_abs.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/textedit/src/app.h"
#include "${ROOT}/kit/docmeta.h"
#include <QApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <QUrl>
#include <csignal>
#include <cstdio>
#include <cstring>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

int main(int argc, char **argv) {
    // Subprocess modes (clean fresh process — avoids macOS CoreFoundation post-init fork() abort!)
    if (argc >= 3 && std::strcmp(argv[1], "--child-fsize") == 0) {
        ::signal(SIGXFSZ, SIG_IGN);
        struct rlimit rl{64, 64};
        ::setrlimit(RLIMIT_FSIZE, &rl);
        QApplication app(argc, argv);
        App teApp({});
        const QString big = QStringLiteral("Z").repeated(4096);
        const QString err = teApp.write(QUrl::fromLocalFile(QString::fromUtf8(argv[2])), big, false, "utf-8");
        return err.isEmpty() ? 1 : 0;
    }
    if (argc >= 3 && std::strcmp(argv[1], "--child-kill") == 0) {
        QApplication app(argc, argv);
        App teApp({});
        const QString path = QString::fromUtf8(argv[2]);
        const QString sA = QStringLiteral("VERSION_A_").repeated(20000);
        const QString sB = QStringLiteral("VERSION_B_").repeated(20000);
        for (int iter = 0; iter < 500; ++iter)
            teApp.write(QUrl::fromLocalFile(path), (iter % 2 == 0) ? sB : sA, false, "utf-8");
        return 0;
    }

    QApplication app(argc, argv);
    const QString work = QString::fromUtf8(argv[1]);
    App teApp({});

    // 1. Read-only (chmod 0444) file MUST be refused and bytes untouched!
    const QString roPath = work + "/readonly.txt";
    {
        QFile f(roPath);
        if (!f.open(QIODevice::WriteOnly)) return 10;
        f.write("ORIGINAL_READONLY_BYTES");
    }
    ::chmod(QFile::encodeName(roPath).constData(), 0444);
    const QString roErr = teApp.write(QUrl::fromLocalFile(roPath), "OVERWRITTEN!", false, "utf-8");
    if (roErr.isEmpty() || !roErr.contains("locked", Qt::CaseInsensitive)) {
        std::fprintf(stderr, "FAIL: read-only file was not refused: err=[%s]\\n", qPrintable(roErr));
        ::chmod(QFile::encodeName(roPath).constData(), 0644);
        return 11;
    }
    {
        QFile f(roPath);
        f.open(QIODevice::ReadOnly);
        if (f.readAll() != "ORIGINAL_READONLY_BYTES") {
            std::fprintf(stderr, "FAIL: read-only file bytes mutated!\\n");
            ::chmod(QFile::encodeName(roPath).constData(), 0644);
            return 12;
        }
    }
    ::chmod(QFile::encodeName(roPath).constData(), 0644);

    // 2. Symlink + xattrs preservation + canonicalUrl deduplication
    const QString realDir = work + "/real";
    const QString linkDir = work + "/links";
    QDir().mkpath(realDir);
    QDir().mkpath(linkDir);
    const QString targetPath = realDir + "/doc.txt";
    const QString linkPath = linkDir + "/alias.txt";
    {
        QFile f(targetPath);
        if (!f.open(QIODevice::WriteOnly)) return 20;
        f.write("BEFORE_SYMLINK_SAVE");
    }
    DocMeta::writeTags(targetPath, {"Blue", "Important"});
    if (::symlink(QFile::encodeName(targetPath).constData(), QFile::encodeName(linkPath).constData()) != 0) return 21;

    const QString cReal = teApp.canonicalUrl(QUrl::fromLocalFile(targetPath));
    const QString cLink = teApp.canonicalUrl(QUrl::fromLocalFile(linkPath));
    const QString cDotDot = teApp.canonicalUrl(QUrl::fromLocalFile(realDir + "/../real/doc.txt"));
    if (cReal.isEmpty() || cReal != cLink || cReal != cDotDot) {
        std::fprintf(stderr, "FAIL: canonicalUrl mismatch: [%s] vs [%s] vs [%s]\\n",
            qPrintable(cReal), qPrintable(cLink), qPrintable(cDotDot));
        return 22;
    }

    const QString symErr = teApp.write(QUrl::fromLocalFile(linkPath), "AFTER_SYMLINK_SAVE", false, "utf-8");
    if (!symErr.isEmpty()) {
        std::fprintf(stderr, "FAIL: symlink write failed: %s\\n", qPrintable(symErr));
        return 23;
    }
    if (!QFileInfo(linkPath).isSymLink()) {
        std::fprintf(stderr, "FAIL: symlink was replaced with a regular file!\\n");
        return 24;
    }
    {
        QFile f(targetPath);
        f.open(QIODevice::ReadOnly);
        if (f.readAll() != "AFTER_SYMLINK_SAVE") {
            std::fprintf(stderr, "FAIL: symlink target not updated!\\n");
            return 25;
        }
    }
    const QStringList tagsAfter = DocMeta::readTags(targetPath);
    if (tagsAfter != QStringList{"Blue", "Important"}) {
        std::fprintf(stderr, "FAIL: xattr tags lost across save!\\n");
        return 26;
    }

    // 3. Full scratch volume (RLIMIT_FSIZE=64 in fresh subprocess) leaves original 100% intact!
    const QString fullPath = work + "/fulldisk.txt";
    const QByteArray fullOrig = "INTACT_BEFORE_FULL_DISK_WRITE_1234567890_VALID_DOCUMENT_CONTENT_OK";
    {
        QFile f(fullPath);
        if (!f.open(QIODevice::WriteOnly)) return 30;
        f.write(fullOrig);
    }
    {
        QProcess proc;
        proc.start(QString::fromUtf8(argv[0]), {"--child-fsize", fullPath});
        if (!proc.waitForFinished(10000) || proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0) {
            std::fprintf(stderr, "FAIL: RLIMIT_FSIZE child did not fail cleanly (exit=%d, status=%d)\\n",
                proc.exitCode(), int(proc.exitStatus()));
            return 31;
        }
    }
    {
        QFile f(fullPath);
        f.open(QIODevice::ReadOnly);
        if (f.readAll() != fullOrig) {
            std::fprintf(stderr, "FAIL: RLIMIT_FSIZE corrupted/truncated existing file!\\n");
            return 32;
        }
    }

    // 4. Real SIGKILL mid-write across 6 trials: never 0-byte, never half-written!
    const QString killPath = work + "/sigkill.txt";
    const QByteArray verA = QByteArray("VERSION_A_").repeated(20000); // 200 KB
    const QByteArray verB = QByteArray("VERSION_B_").repeated(20000); // 200 KB
    {
        QFile f(killPath);
        if (!f.open(QIODevice::WriteOnly)) return 40;
        f.write(verA);
    }
    for (int trial = 0; trial < 6; ++trial) {
        QProcess proc;
        proc.start(QString::fromUtf8(argv[0]), {"--child-kill", killPath});
        if (!proc.waitForStarted(5000)) return 43;
        ::usleep(60000 + trial * 15000); // kill mid-write!
        ::kill(pid_t(proc.processId()), SIGKILL);
        proc.waitForFinished(5000);
        QFile check(killPath);
        if (!check.open(QIODevice::ReadOnly)) {
            std::fprintf(stderr, "FAIL: SIGKILL trial %d missing file!\\n", trial);
            return 41;
        }
        const QByteArray got = check.readAll();
        if (got != verA && got != verB) {
            std::fprintf(stderr, "FAIL: SIGKILL trial %d left half-written/corrupt file (size=%lld)!\\n", trial, (long long)got.size());
            return 42;
        }
    }

    std::printf("PASS_ABS_TEXTEDIT_DATA_SAFETY\\n");
    return 0;
}
`,
                );
                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Widgets", "Qt6Quick", "Qt6Qml", "Qt6DBus"])!;
                const bin = join(tmp, "test_abs");
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O2",
                        `-I${stubDir}`, `-I${ROOT}/textedit/src`,
                        mainCpp,
                        join(ROOT, "textedit/src/app.cpp"),
                        join(tmp, "shadow_stub.cpp"),
                        join(tmp, "docx_stub.cpp"),
                        mocApp,
                        "-o", bin, ...flags,
                    ],
                    { encoding: "utf8" },
                );
                if (c.status !== 0) throw new Error(`Round ABS compile failed:\n${c.stderr}`);
                const workDir = join(tmp, "work");
                mkdirSync(workDir, { recursive: true });
                const r = spawnSync(bin, [workDir], {
                    encoding: "utf8",
                    timeout: 30000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen" },
                });
                if (r.status !== 0) throw new Error(`Round ABS run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                expect(r.stdout).toContain("PASS_ABS_TEXTEDIT_DATA_SAFETY");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        30000,
    );

    qmlTest(
        "Round ABS: TextEdit Main.qml and Preview Main.qml deduplicate open windows across symlinks, .. paths, and in-flight opening",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abs-twowin-"));
            try {
                // Real scratch file + real symlink
                const realDir = join(tmp, "real");
                const linkDir = join(tmp, "links");
                mkdirSync(realDir, { recursive: true });
                mkdirSync(linkDir, { recursive: true });
                const docPath = join(realDir, "note.txt");
                const linkPath = join(linkDir, "note-alias.txt");
                writeFileSync(docPath, "hello");
                symlinkSync(docPath, linkPath);

                mkdirSync(join(tmp, "TextEditor"), { recursive: true });
                writeFileSync(
                    join(tmp, "TextEditor/qmldir"),
                    "module TextEditor\nsingleton App 1.0 App.qml\nsingleton Prefs 1.0 Prefs.qml\n",
                );
                writeFileSync(
                    join(tmp, "TextEditor/App.qml"),
                    `pragma Singleton
import QtQuick
QtObject {
    property bool plain: true
    property string settings: ""
    property var files: []
    property var activated: []
    signal openRequested(var files)
    signal newDocumentRequested()
    signal raiseRequested()
    function takeKept() { return []; }
    function frameFor(f) { return ""; }
    function activate(w) { activated.push(w); }
    function leaving() { return false; }
    function canonicalUrl(u) {
        const s = String(u || "");
        if (s.indexOf("note-alias.txt") >= 0 || s.indexOf("/../real/note.txt") >= 0)
            return "file://${docPath}";
        return s;
    }
}
`,
                );
                writeFileSync(join(tmp, "TextEditor/Prefs.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool rich: false }\n");

                // Load real textedit/qml/Main.qml with lightweight stub EditorWindow component
                const mainSrc = readFileSync(join(ROOT, "textedit/qml/Main.qml"), "utf8");
                writeFileSync(join(tmp, "RealTextEditMain.qml"), mainSrc);
                writeFileSync(
                    join(tmp, "EditorWindow.qml"),
                    `import QtQuick
QtObject {
    property var app: null
    property bool rich: false
    property string untitledName: ""
    property string opening: ""
    property string file: ""
    property string frameName: ""
    property bool edited: false
    property bool pristine: file === "" && opening === "" && !edited
    function close() { if (app) app.closed(this); }
    function destroy() {}
}
`,
                );
                writeFileSync(join(tmp, "SettingsWindow.qml"), "import QtQuick\nQtObject { property bool visible: false; property int tab: 0 }\n");

                const tst = join(tmp, "tst_abs_twowin.qml");
                writeFileSync(
                    tst,
                    `import QtQuick
import QtTest
import TextEditor
import "." as Local

Item {
    width: 200; height: 200
    Local.RealTextEditMain { id: teMain }
    TestCase {
        name: "TwoWinDedupeABS"
        when: windowShown
        function test_canonical_dedupe() {
            // Starts with 1 pristine untitled window
            compare(teMain.windows.length, 1);
            // Open real path -> replaces pristine window (still opening, file not set yet!)
            teMain.open(["file://${docPath}"]);
            compare(teMain.windows.length, 1);
            const w1 = teMain.windows[0];
            compare(w1.opening, "file://${docPath}");

            // Re-open via symlink WHILE STILL OPENING (w1.file === "") -> MUST NOT open a 2nd window!
            App.activated = [];
            teMain.open(["file://${linkPath}"]);
            compare(teMain.windows.length, 1);
            compare(App.activated.length, 1);
            compare(App.activated[0], w1);

            // Finish load (w1.file set), re-open via .. path -> STILL 1 window!
            w1.file = "file://${docPath}";
            w1.opening = "";
            App.activated = [];
            teMain.open(["file://${realDir}/../real/note.txt"]);
            compare(teMain.windows.length, 1);
            compare(App.activated.length, 1);
            compare(App.activated[0], w1);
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
                if (r.status !== 0) throw new Error(`TwoWinDedupeABS failed:\n${r.stdout}\n${r.stderr}`);
                expect(r.stdout).toContain("PASS   : qmltestrunner::TwoWinDedupeABS::test_canonical_dedupe()");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        25000,
    );
});
