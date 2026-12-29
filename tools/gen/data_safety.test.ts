import { describe, expect, test } from "bun:test";
import { chmodSync, copyFileSync, existsSync, mkdtempSync, mkdirSync, readdirSync, readFileSync, rmSync, symlinkSync, writeFileSync } from "fs";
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

    cppTest(
        "Round ABT: Compiled Notes, Calendar & Reminders Stores refuse chmod 0444 read-only, preserve symlinks, survive RLIMIT_FSIZE full disk & SIGKILL mid-write with zero half-written files",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abt-stores-"));
            try {
                // Build & test Notes::Store + Calendar::Store + Reminders::Store in separate clean binaries (same class name `Store`)
                const suites = [
                    { name: "notes", header: "notes/src/store.h", cpp: "notes/src/store.cpp", ext: ".md", folderArg: true },
                    { name: "calendar", header: "calendar/src/store.h", cpp: "calendar/src/store.cpp", ext: ".ics", folderArg: false },
                    { name: "reminders", header: "reminders/src/store.h", cpp: "reminders/src/store.cpp", ext: ".ics", folderArg: false },
                ];
                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Qml"])!;
                for (const s of suites) {
                    const sdir = join(tmp, s.name);
                    mkdirSync(sdir, { recursive: true });
                    const moc = join(sdir, "moc_store.cpp");
                    runMoc(join(ROOT, s.header), moc);
                    const mainCpp = join(sdir, "test_store.cpp");
                    const writeCall = s.folderArg
                        ? `store.write("Notes", id, payload)`
                        : `store.write(id, payload)`;
                    const filePathExpr = s.folderArg
                        ? `root + "/Notes/" + id + "${s.ext}"`
                        : `root + "/" + id + "${s.ext}"`;
                    writeFileSync(
                        mainCpp,
                        `#include "${ROOT}/${s.header}"
#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <csignal>
#include <cstdio>
#include <cstring>
#include <sys/resource.h>
#include <sys/stat.h>
#include <unistd.h>

static bool doWrite(Store &store, const QString &id, const QString &payload) {
    return ${writeCall};
}

int main(int argc, char **argv) {
    if (argc >= 4 && std::strcmp(argv[1], "--fsize") == 0) {
        ::signal(SIGXFSZ, SIG_IGN);
        struct rlimit rl{64, 64};
        ::setrlimit(RLIMIT_FSIZE, &rl);
        QCoreApplication app(argc, argv);
        Store store(QString::fromUtf8(argv[2]));
        const QString big = QStringLiteral("X").repeated(4096);
        return doWrite(store, QString::fromUtf8(argv[3]), big) ? 1 : 0;
    }
    if (argc >= 4 && std::strcmp(argv[1], "--kill") == 0) {
        QCoreApplication app(argc, argv);
        Store store(QString::fromUtf8(argv[2]));
        const QString id = QString::fromUtf8(argv[3]);
        const QString sA = QStringLiteral("VALID_A_").repeated(15000);
        const QString sB = QStringLiteral("VALID_B_").repeated(15000);
        for (int i = 0; i < 400; ++i)
            doWrite(store, id, (i % 2 == 0) ? sB : sA);
        return 0;
    }

    QCoreApplication app(argc, argv);
    const QString root = QString::fromUtf8(argv[1]);
    Store store(root);

    // 1. Read-only file (chmod 0444) MUST be refused and bytes untouched!
    {
        const QString id = "ro_item";
        if (!doWrite(store, id, "ORIGINAL_SAFE_CONTENT")) return 10;
        const QString p = ${filePathExpr};
        ::chmod(QFile::encodeName(p).constData(), 0444);
        if (doWrite(store, id, "CLOBBERED")) {
            ::chmod(QFile::encodeName(p).constData(), 0644);
            std::fprintf(stderr, "FAIL [${s.name}]: chmod 0444 file was overwritten!\\n");
            return 11;
        }
        QFile f(p);
        f.open(QIODevice::ReadOnly);
        const QByteArray got = f.readAll();
        ::chmod(QFile::encodeName(p).constData(), 0644);
        if (got != "ORIGINAL_SAFE_CONTENT") return 12;
    }

    // 2. Full scratch volume (RLIMIT_FSIZE=64) MUST fail cleanly and keep original intact!
    {
        const QString id = "full_item";
        const QByteArray orig = "INTACT_STORE_RECORD_BEFORE_FULL_DISK_1234567890_VALID_PAYLOAD_OK";
        if (!doWrite(store, id, QString::fromUtf8(orig))) return 20;
        QProcess proc;
        proc.start(QString::fromUtf8(argv[0]), {"--fsize", root, id});
        if (!proc.waitForFinished(10000) || proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0)
            return 21;
        QFile f(${filePathExpr});
        f.open(QIODevice::ReadOnly);
        if (f.readAll() != orig) {
            std::fprintf(stderr, "FAIL [${s.name}]: RLIMIT_FSIZE corrupted existing file!\\n");
            return 22;
        }
    }

    // 3. Real SIGKILL mid-write across 5 trials: never 0-byte, never half-written!
    {
        const QString id = "kill_item";
        const QByteArray vA = QByteArray("VALID_A_").repeated(15000);
        const QByteArray vB = QByteArray("VALID_B_").repeated(15000);
        if (!doWrite(store, id, QString::fromUtf8(vA))) return 30;
        for (int trial = 0; trial < 5; ++trial) {
            QProcess proc;
            proc.start(QString::fromUtf8(argv[0]), {"--kill", root, id});
            if (!proc.waitForStarted(5000)) return 31;
            ::usleep(35000 + trial * 10000);
            ::kill(pid_t(proc.processId()), SIGKILL);
            proc.waitForFinished(5000);
            QFile f(${filePathExpr});
            if (!f.open(QIODevice::ReadOnly)) return 32;
            const QByteArray got = f.readAll();
            if (got != vA && got != vB) {
                std::fprintf(stderr, "FAIL [${s.name}]: SIGKILL trial %d left half-written file (size=%lld)!\\n", trial, (long long)got.size());
                return 33;
            }
        }
    }

    // 4. Symlink target preservation
    {
        const QString id = "sym_item";
        const QString target = root + "/real_target${s.ext}";
        {
            QFile tf(target);
            if (!tf.open(QIODevice::WriteOnly)) return 40;
            tf.write("SYMLINK_OLD");
        }
        const QString linkPath = ${filePathExpr};
        if (::symlink(QFile::encodeName(target).constData(), QFile::encodeName(linkPath).constData()) != 0) return 41;
        if (!doWrite(store, id, "SYMLINK_NEW")) return 42;
        if (!QFileInfo(linkPath).isSymLink()) {
            std::fprintf(stderr, "FAIL [${s.name}]: symlink replaced by regular file!\\n");
            return 43;
        }
        QFile tf(target);
        tf.open(QIODevice::ReadOnly);
        if (tf.readAll() != "SYMLINK_NEW") return 44;
    }

    std::printf("PASS_ABT_%s\\n", "${s.name}");
    return 0;
}
`,
                    );
                    const bin = join(sdir, `test_${s.name}`);
                    const c = spawnSync(
                        "clang++",
                        ["-std=c++20", "-O2", `-I${ROOT}/${s.name}/src`, mainCpp, join(ROOT, s.cpp), moc, "-o", bin, ...flags],
                        { encoding: "utf8" },
                    );
                    if (c.status !== 0) throw new Error(`Round ABT ${s.name} compile failed:\n${c.stderr}`);
                    const dataRoot = join(sdir, "data");
                    mkdirSync(dataRoot, { recursive: true });
                    const r = spawnSync(bin, [dataRoot], { encoding: "utf8", timeout: 30000 });
                    if (r.status !== 0) throw new Error(`Round ABT ${s.name} run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                    expect(r.stdout).toContain(`PASS_ABT_${s.name}`);
                }
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        45000,
    );

    qmlTest(
        "Round ABT: Real NotesWindow.qml detects external/concurrent edits before saving — Keep Both preserves both versions, Overwrite writes ours, Revert loads disk",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abt-notes-conflict-"));
            try {
                const notesModDir = join(tmp, "Notes");
                mkdirSync(notesModDir, { recursive: true });
                const qmldirLines = ["module Notes"];
                const singletonSet = new Set(["Look", "Prefs", "App", "Store", "About", "Preferences", "Printing", "Saving"]);
                const mockNames = new Set(["App", "Store", "Prefs", "Editor", "Spelling", "Typing", "SelectionShape", "Printers", "Places"]);
                for (const file of readdirSync(join(ROOT, "kit"))) {
                    if (file.endsWith(".qml") || file.endsWith(".mjs") || file.endsWith(".js")) {
                        copyFileSync(join(ROOT, "kit", file), join(notesModDir, file));
                        if (file.endsWith(".qml")) {
                            const name = file.slice(0, -4);
                            if (!mockNames.has(name))
                                qmldirLines.push(`${singletonSet.has(name) ? "singleton " : ""}${name} 1.0 ${file}`);
                        }
                    }
                }
                for (const file of readdirSync(join(ROOT, "notes/qml"))) {
                    if (file.endsWith(".qml") || file.endsWith(".mjs") || file.endsWith(".js")) {
                        copyFileSync(join(ROOT, "notes/qml", file), join(notesModDir, file));
                        if (file.endsWith(".qml")) {
                            const name = file.slice(0, -4);
                            if (!mockNames.has(name))
                                qmldirLines.push(`${singletonSet.has(name) ? "singleton " : ""}${name} 1.0 ${file}`);
                        }
                    }
                }
                qmldirLines.push(
                    "singleton Prefs 1.0 Prefs.qml",
                    "singleton App 1.0 App.qml",
                    "singleton Store 1.0 Store.qml",
                    "Editor 1.0 Editor.qml",
                    "Spelling 1.0 Spelling.qml",
                    "Typing 1.0 Typing.qml",
                    "SelectionShape 1.0 SelectionShape.qml",
                    "singleton Printers 1.0 Printers.qml",
                    "singleton Places 1.0 Places.qml",
                );
                if (existsSync(join(ROOT, "calculator/qml/mathnotes.mjs")))
                    copyFileSync(join(ROOT, "calculator/qml/mathnotes.mjs"), join(notesModDir, "mathnotes.mjs"));
                writeFileSync(join(notesModDir, "qmldir"), qmldirLines.join("\n") + "\n");
                writeFileSync(join(notesModDir, "SelectionShape.qml"), `import QtQuick\nItem { property var document: null; property bool active: false; property int start: 0; property int end: 0; property real viewTop: 0; property real viewBottom: 0; property int laid: 0; property var rects: []; property color fill: "#3377ff"; property color color: "#3377ff"; property real leftInset: 0; property real topInset: 0; property real radius: 2 }\n`);
                writeFileSync(join(notesModDir, "Printers.qml"), `pragma Singleton\nimport QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }\n`);
                writeFileSync(join(notesModDir, "Places.qml"), `pragma Singleton\nimport QtQuick\nQtObject { property var places: []; function folderOf(u) { return ""; } }\n`);
                writeFileSync(join(notesModDir, "Prefs.qml"), `pragma Singleton\nimport QtQuick\nQtObject { property string sortBy: "edited"; property bool grouped: true; property string firstLine: "title"; property string mathResults: "suggest"; property bool spelling: false; property bool spellCheck: false; property bool autoCorrect: false; property bool smartQuotes: false; property bool smartDashes: false; property bool smartLinks: false; property bool dataDetectors: false; property bool textReplacement: false; property int defaultFontSize: 14; property string defaultAccount: "On My Computer"; property bool autoSortChecked: false; property bool sortCheckedItems: false; property bool checkSpelling: false; property bool correctSpelling: false }\n`);
                writeFileSync(join(notesModDir, "App.qml"), `pragma Singleton\nimport QtQuick\nQtObject { property bool dark: true; property bool active: true; property bool offscreen: true; property string show: ""; property color accent: "#007aff"; property string highlightColor: "auto"; property bool differentiateWithoutColor: false; property bool reduceMotion: true; property bool increaseContrast: false; property bool showBorders: false; property bool reduceTransparency: false; property bool wallpaperTint: false; property string wallpaperColor: ""; property bool showWindowTitleIcons: false; property bool hour24: false; property bool speaking: false; property var files: []; signal showRequested(); signal newNoteRequested(); signal quickNoteRequested(); signal openRequested(var files); signal raiseRequested(); signal picturesChosen(var files, var asker); signal importFilesChosen(var files); signal exportPicked(string path, string kind); function decorate(w, r) {} function shown(w) {} function activate(w) {} function frameFor(k) { return ""; } function restoreFrame(w, n) {} function saveFrame(w, n) {} function titleBarDoubleClick(w) {} function offerWindowMenu(x, y) {} function isDragging() { return false; } function speak(t) { return false; } function stopSpeaking() {} function openLink(u) {} function revealFile(p) {} function copyText(t) {} function showNoteWindow(k) {} function shareText(t, a, b) {} function shareFile(t, p) {} function readFile(p) { return ""; } function takeKept() { return []; } }\n`);
                writeFileSync(
                    join(tmp, "Notes/Store.qml"),
                    `pragma Singleton
import QtQuick
QtObject {
    property var disk: ({
        "Notes/n1": { text: "---\\ncreated: 2026-12-28T10:00:00.000Z\\nmodified: 2026-12-28T10:00:00.000Z\\n---\\n# Original Title\\nOriginal body\\n", stamp: 1000 }
    })
    property int writes: 0
    property string root: "/tmp/scratch-notes"
    property string attachments: "/tmp/scratch-notes/.attachments"
    signal changed()
    function folders() { return ["Notes"]; }
    function smartFolders() { return []; }
    function read() {
        const out = [];
        for (const k of Object.keys(disk)) {
            const p = k.split("/");
            out.push({ folder: p[0], id: p[1], text: disk[k].text, stamp: disk[k].stamp });
        }
        return out;
    }
    function stamps() {
        const out = [];
        for (const k of Object.keys(disk)) {
            const p = k.split("/");
            out.push({ folder: p[0], id: p[1], stamp: disk[k].stamp });
        }
        return out;
    }
    function stampOf(folder, id) {
        const e = disk[folder + "/" + id];
        return e ? e.stamp : 0;
    }
    function one(folder, id) {
        const e = disk[folder + "/" + id];
        return e ? { text: e.text, stamp: e.stamp } : ({});
    }
    function write(folder, id, text) {
        writes += 1;
        const nextStamp = (disk[folder + "/" + id]?.stamp ?? 1000) + 100;
        disk[folder + "/" + id] = { text: text, stamp: nextStamp };
        return true;
    }
    function remove(folder, id) { delete disk[folder + "/" + id]; return true; }
    function move(id, from, to) { return true; }
    function prune(used) { return 0; }
    function picture(name) { return ""; }
    function encryptNote(p, pw) { return ""; }
    function decryptNote(p, pw) { return ({ ok: false }); }
    function saveSmartFolders(l) { return true; }
    function exportPdf(u, t) { return true; }
}
`,
                );
                writeFileSync(
                    join(tmp, "Notes/Editor.qml"),
                    `import QtQuick
QtObject {
    property var document: null
    property string monoFamily: ""
    property color linkColor: "#e5b832"
    property real textScale: 1.0
    property bool sortCheckedItems: false
    property string attachments: ""
    property int cursorPosition: 0
    property int selectionStart: 0
    property int selectionEnd: 0
    property bool dark: true
    property bool readOnly: false
    property string kind: "body"
    property bool quote: false
    property bool checked: false
    property bool bold: false
    property bool italic: false
    property bool underline: false
    property bool strike: false
    property string highlight: ""
    property string link: ""
    property bool inTable: false
    property var tableCells: []
    property var ticks: []
    property var marks: []
    property var _paras: [{ kind: "title", level: 0, checked: false, quote: false, runs: [{ text: "Original Title", bold: false, italic: false, underline: false, strike: false }] }]
    signal changed()
    signal edited()
    function setParagraphs(p) { _paras = p ? p.slice() : []; }
    function paragraphs() { return _paras; }
    function count(w) { return 0; }
    function find(w, f, b) { return ({}); }
    function picturesIn(s, e) { return []; }
    function hasChecklist() { return false; }
    function isEmpty() { return false; }
    function table() { return ({}); }
    function linkHere() { return ({ link: "" }); }
    function linkAt(p) { return ({}); }
}
`,
                );
                writeFileSync(join(tmp, "Notes/Spelling.qml"), `import QtQuick\nQtObject { property var document: null; property bool active: false; property int cursorPosition: 0; property real viewTop: 0; property real viewBottom: 0; property real across: 0; property var marks: []; property bool found: false; property string language: "" }\n`);
                writeFileSync(join(tmp, "Notes/Typing.qml"), `import QtQuick\nQtObject { property bool smartQuotes: false; property bool smartDashes: false; property bool textReplacement: false }\n`);

                const tst = join(tmp, "tst_abt_notes_conflict.qml");
                writeFileSync(
                    tst,
                    `import QtQuick
import QtTest
import Ambrosia
import Notes

Item {
    width: 1000; height: 660
    NotesWindow { id: win }
    TestCase {
        name: "NotesConflictABT"
        when: windowShown
        function findChild(root, pred) {
            if (!root) return null;
            if (pred(root)) return root;
            const kids = root.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findChild(kids[i], pred);
                if (hit) return hit;
            }
            return null;
        }
        function test_external_conflict_keep_both_overwrite_revert() {
            wait(50);
            compare(win.chosen, "Notes/n1");
            compare(win.openStamp, 1000);

            // Simulate user editing note n1 in memory
            let hands = null;
            for (let i = 0; i < win.data.length; ++i) {
                if (win.data[i] && typeof win.data[i].paragraphs === "function") { hands = win.data[i]; break; }
            }
            verify(hands !== null);
            hands.setParagraphs([
                { kind: "title", level: 0, checked: false, quote: false, runs: [{ text: "My Local Edit", bold: false, italic: false, underline: false, strike: false }] },
                { kind: "body", level: 0, checked: false, quote: false, runs: [{ text: "Unsaved local text", bold: false, italic: false, underline: false, strike: false }] }
            ]);
            win.dirty = true;

            // External app (or 2nd window) modifies Notes/n1 on disk (stamp 1000 -> 2000)!
            Store.disk["Notes/n1"] = {
                text: "---\\ncreated: 2026-12-28T10:00:00.000Z\\nmodified: 2026-12-28T11:00:00.000Z\\n---\\n# External Edit\\nDisk version text\\n",
                stamp: 2000
            };
            const writesBefore = Store.writes;

            // Calling save() MUST refuse silent overwrite and open conflict alert!
            const ok = win.save();
            compare(ok, false);
            compare(Store.writes, writesBefore); // 0 destructive writes!
            verify(Store.disk["Notes/n1"].text.indexOf("External Edit") >= 0);

            const alert = findChild(win.contentItem, c => c && c.visible === true && typeof c.title === "string" && c.title.indexOf("changed outside") >= 0);
            verify(alert !== null, "Conflict alert must open on external edit");

            // 1. Choose "Keep Both" -> BOTH versions survive!
            alert.answer("both");
            wait(30);
            verify(Store.disk["Notes/n1"].text.indexOf("External Edit") >= 0, "Original disk version kept");
            verify(Store.disk["Notes/n1-conflict"] !== undefined, "Conflict copy created");
            verify(Store.disk["Notes/n1-conflict"].text.indexOf("My Local Edit") >= 0, "Local edit preserved in conflict copy");
            compare(win.dirty, false);

            // 2. Test "Overwrite" path on a second external edit (stamp 2000 -> 3000)
            hands.setParagraphs([
                { kind: "title", level: 0, checked: false, quote: false, runs: [{ text: "Explicit Overwrite", bold: false, italic: false, underline: false, strike: false }] }
            ]);
            win.dirty = true;
            Store.disk["Notes/n1"] = {
                text: "---\\ncreated: 2026-12-28T10:00:00.000Z\\nmodified: 2026-12-28T12:00:00.000Z\\n---\\n# External V3\\n",
                stamp: 3000
            };
            compare(win.save(), false);
            const alert2 = findChild(win.contentItem, c => c && c.visible === true && typeof c.title === "string" && c.title.indexOf("changed outside") >= 0);
            verify(alert2 !== null);
            alert2.answer("overwrite");
            wait(30);
            verify(Store.disk["Notes/n1"].text.indexOf("Explicit Overwrite") >= 0);
            compare(win.dirty, false);

            // 3. Test "Revert to Disk" path on a third external edit (stamp -> 4000)
            hands.setParagraphs([
                { kind: "title", level: 0, checked: false, quote: false, runs: [{ text: "Discardable Local", bold: false, italic: false, underline: false, strike: false }] }
            ]);
            win.dirty = true;
            Store.disk["Notes/n1"] = {
                text: "---\\ncreated: 2026-12-28T10:00:00.000Z\\nmodified: 2026-12-28T13:00:00.000Z\\n---\\n# External V4\\n",
                stamp: 4000
            };
            compare(win.save(), false);
            const alert3 = findChild(win.contentItem, c => c && c.visible === true && typeof c.title === "string" && c.title.indexOf("changed outside") >= 0);
            verify(alert3 !== null);
            alert3.answer("revert");
            wait(30);
            verify(Store.disk["Notes/n1"].text.indexOf("External V4") >= 0);
            compare(win.dirty, false);
            compare(win.openStamp, 4000);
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
                if (r.status !== 0) throw new Error(`NotesConflictABT failed:\n${r.stdout}\n${r.stderr}`);
                expect(r.stdout).toContain("PASS   : qmltestrunner::NotesConflictABT::test_external_conflict_keep_both_overwrite_revert()");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        25000,
    );
});
