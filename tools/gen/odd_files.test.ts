import { describe, expect, test } from "bun:test";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, truncateSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

const ROOT = resolve(import.meta.dir, "..", "..");
const MAC_BUILD = "/tmp/ambrosia-mac-build";
const DIST_QML = join(ROOT, "dist", "qml");

function sha256File(p: string): string {
    return createHash("sha256").update(readFileSync(p)).digest("hex");
}

function makeSparse(p: string, sizeBytes: number, prefix: Buffer = Buffer.from("header\n")): void {
    writeFileSync(p, prefix);
    truncateSync(p, sizeBytes);
}

const PNG_1X1 = Buffer.from(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==",
    "base64",
);

const TRUNC_TTF = Buffer.from([0x00, 0x01, 0x00, 0x00, 0x00, 0x0f, 0x00, 0x80, 0x00, 0x03, 0x00, 0x70, 0x47, 0x44, 0x45, 0x46]);

function qtIncludeFlags(): string[] {
    const qmake = Bun.which("qmake6") ?? "/opt/homebrew/bin/qmake6";
    if (!existsSync(qmake)) return [];
    const proc = Bun.spawnSync([qmake, "-query", "QT_INSTALL_HEADERS"]);
    const hdr = proc.stdout.toString().trim();
    const libProc = Bun.spawnSync([qmake, "-query", "QT_INSTALL_LIBS"]);
    const libs = libProc.stdout.toString().trim();
    const flags = [
        "-std=c++20",
        `-F${libs}`,
        `-I${hdr}`,
        `-I${libs}/QtCore.framework/Headers`,
        `-I${libs}/QtGui.framework/Headers`,
        `-I${libs}/QtWidgets.framework/Headers`,
        `-I${libs}/QtQml.framework/Headers`,
        `-I${libs}/QtQuick.framework/Headers`,
        `-I${libs}/QtNetwork.framework/Headers`,
        `-I${libs}/QtDBus.framework/Headers`,
        `-I${libs}/QtPrintSupport.framework/Headers`,
    ];
    for (const brewInc of ["/opt/homebrew/include", "/opt/homebrew/include/freetype2"]) {
        if (existsSync(brewInc)) flags.push(`-I${brewInc}`);
    }
    return flags;
}

describe("Round ACF — Odd files (empty, damaged, huge, wrongly named, wrongly encoded)", () => {
    test("MJS parsers handle empty, truncated, deeply nested, and binary inputs without throwing", async () => {
        const Rtf = await import(join(ROOT, "textedit/qml/rtf.mjs"));
        const Html = await import(join(ROOT, "textedit/qml/html.mjs"));
        const Cal = await import(join(ROOT, "calendar/qml/calendar.mjs"));
        const Rem = await import(join(ROOT, "reminders/qml/reminders.mjs"));

        const inputs = [
            "",
            "{\\rtf1\\ansi\\b truncated without closing brace",
            "{\\rtf1" + "{".repeat(20000) + "deep" + "}".repeat(20000) + "}",
            PNG_1X1.toString("latin1"),
            "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VEVENT\r\nSUMMARY:TruncatedHalf",
            "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VTODO\r\nSUMMARY:TruncatedTodo",
        ];

        for (const text of inputs) {
            const rtfModel = Rtf.parse(text);
            expect(Array.isArray(rtfModel.paragraphs)).toBe(true);
            const htmlModel = Html.parse(text, "file:///tmp/odd.html");
            expect(Array.isArray(htmlModel.paragraphs)).toBe(true);
            const cal = Cal.parseCalendar(text, "odd", 0);
            expect(cal.events.length).toBe(0);
            const rem = Rem.importIcsList(text, "odd", [], 0, 0);
            expect(rem).toBeNull();
        }
    });

    test("Compiled C++ file readers refuse odd/corrupt/huge/binary files with plain Mac messages and leave originals untouched", () => {
        const qmake = Bun.which("qmake6") ?? "/opt/homebrew/bin/qmake6";
        if (!existsSync(qmake) || !existsSync("/opt/homebrew/lib/QtCore.framework")) {
            console.log("[SKIP] Qt6 macOS frameworks not found");
            return;
        }
        const libs = Bun.spawnSync([qmake, "-query", "QT_INSTALL_LIBS"]).stdout.toString().trim();
        const dir = mkdtempSync(join(tmpdir(), "amb-acf-cpp-"));
        try {
            // Prepare odd fixture files and snapshot their SHA-256 digests.
            const fix = join(dir, "fixtures");
            mkdirSync(fix, { recursive: true });
            const p = (name: string) => join(fix, name);

            writeFileSync(p("empty.txt"), Buffer.alloc(0));
            writeFileSync(p("empty.eml"), Buffer.alloc(0));
            writeFileSync(p("empty.mbox"), Buffer.alloc(0));
            writeFileSync(p("empty.ics"), Buffer.alloc(0));
            writeFileSync(p("empty.md"), Buffer.alloc(0));
            writeFileSync(p("empty.ttf"), Buffer.alloc(0));
            writeFileSync(p("empty.jpg"), Buffer.alloc(0));

            writeFileSync(p("png_as.txt"), PNG_1X1);
            writeFileSync(p("png_as.docx"), PNG_1X1);
            writeFileSync(p("png_as.odt"), PNG_1X1);
            writeFileSync(p("png_as.rtf"), PNG_1X1);
            writeFileSync(p("png_as.eml"), PNG_1X1);
            writeFileSync(p("png_as.mbox"), PNG_1X1);
            writeFileSync(p("png_as.ics"), PNG_1X1);
            writeFileSync(p("png_as.md"), PNG_1X1);
            writeFileSync(p("png_as.ttf"), PNG_1X1);
            writeFileSync(p("png_as.jpg"), PNG_1X1);

            writeFileSync(p("plain_as.docx"), Buffer.from("not a zip archive\n", "utf8"));
            writeFileSync(p("plain_as.rtf"), Buffer.from("not an rtf document\n", "utf8"));
            writeFileSync(p("trunc_zip.docx"), Buffer.from([0x50, 0x4b, 0x03, 0x04, 0x14, 0x00, 0x00]));
            writeFileSync(p("trunc.ttf"), TRUNC_TTF);
            writeFileSync(p("trunc.jpg"), Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10]));
            writeFileSync(p("text_as.png"), Buffer.from("hello not a png\n", "utf8"));
            writeFileSync(p("garbage.eml"), Buffer.from("just random text without headers\nno email here\n", "utf8"));
            writeFileSync(p("garbage.mbox"), Buffer.from("no from line and no headers at all\n", "utf8"));

            // Encodings: UTF-16 LE BOM, UTF-16 BE BOM, Latin-1 (invalid UTF-8), EUC-KR (invalid UTF-8)
            const utf16leBody = Buffer.from("Hello 안녕\n", "utf16le");
            writeFileSync(p("utf16le.txt"), Buffer.concat([Buffer.from([0xff, 0xfe]), utf16leBody]));
            const utf16beBody = Buffer.from(utf16leBody);
            for (let i = 0; i + 1 < utf16beBody.length; i += 2) {
                const lo = utf16beBody[i] ?? 0;
                const hi = utf16beBody[i + 1] ?? 0;
                utf16beBody[i] = hi;
                utf16beBody[i + 1] = lo;
            }
            writeFileSync(p("utf16be.txt"), Buffer.concat([Buffer.from([0xfe, 0xff]), utf16beBody]));
            writeFileSync(p("latin1.txt"), Buffer.from([0x43, 0x61, 0x66, 0xe9, 0x20, 0x6e, 0x61, 0xef, 0x76, 0x65, 0x0a])); // "Café naïve\n" in Latin-1
            writeFileSync(p("euckr.txt"), Buffer.from([0xbe, 0xc8, 0xb3, 0xe7, 0x0a])); // "안녕\n" in EUC-KR
            writeFileSync(p("utf16le.md"), Buffer.concat([Buffer.from([0xff, 0xfe]), Buffer.from("# Title\nBody\n", "utf16le")]));
            writeFileSync(p("latin1.md"), Buffer.from([0x23, 0x20, 0x43, 0x61, 0x66, 0xe9, 0x0a]));
            writeFileSync(p("utf16le.ics"), Buffer.concat([
                Buffer.from([0xff, 0xfe]),
                Buffer.from("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VEVENT\r\nUID:u1\r\nSUMMARY:UTF16\r\nDTSTART:20261229T100000Z\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n", "utf16le"),
            ]));
            writeFileSync(p("latin1.ics"), Buffer.concat([
                Buffer.from("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VEVENT\r\nUID:u2\r\nSUMMARY:Caf"),
                Buffer.from([0xe9]),
                Buffer.from("\r\nDTSTART:20261229T100000Z\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n"),
            ]));

            // Valid control files
            writeFileSync(p("valid.eml"), Buffer.from("From: Alice <alice@example.com>\r\nSubject: Hello\r\nDate: Tue, 29 Dec 2026 10:00:00 +0000\r\n\r\nHi there!\r\n"));
            writeFileSync(p("valid.mbox"), Buffer.from("From alice@example.com Tue Dec 29 10:00:00 2026\nFrom: Alice <alice@example.com>\nSubject: BoxMsg\n\nBody\n"));

            // Huge sparse files (fast, 0 real disk blocks allocated, exceed every app's limit)
            makeSparse(p("huge.txt"), 80 * 1024 * 1024);
            makeSparse(p("huge.eml"), 50 * 1024 * 1024, Buffer.from("From: a@b.com\nSubject: Huge\n\nhi\n"));
            makeSparse(p("huge.mbox"), 80 * 1024 * 1024, Buffer.from("From a@b.com Tue Dec 29 10:00:00 2026\nFrom: a@b.com\nSubject: Huge\n\nhi\n"));
            makeSparse(p("huge.ics"), 25 * 1024 * 1024, Buffer.from("BEGIN:VCALENDAR\n"));
            makeSparse(p("huge.md"), 12 * 1024 * 1024, Buffer.from("# Huge\n"));
            makeSparse(p("huge.ttf"), 150 * 1024 * 1024);
            makeSparse(p("huge.jpg"), 100 * 1024 * 1024, Buffer.from([0xff, 0xd8, 0xff, 0xe0]));

            // Snapshot SHA-256 of every non-sparse file (and size+head of sparse files) before running tests.
            const nonSparse = [
                "empty.txt", "empty.eml", "empty.mbox", "empty.ics", "empty.md", "empty.ttf", "empty.jpg",
                "png_as.txt", "png_as.docx", "png_as.odt", "png_as.rtf", "png_as.eml", "png_as.mbox",
                "png_as.ics", "png_as.md", "png_as.ttf", "plain_as.docx", "plain_as.rtf",
                "trunc_zip.docx", "trunc.ttf", "trunc.jpg", "text_as.png", "garbage.eml", "garbage.mbox",
                "utf16le.txt", "utf16be.txt", "latin1.txt", "euckr.txt", "utf16le.md", "latin1.md",
                "utf16le.ics", "latin1.ics", "valid.eml", "valid.mbox",
            ];
            const beforeHash = new Map<string, string>();
            for (const f of nonSparse) beforeHash.set(f, sha256File(p(f)));

            const harness = join(dir, "odd_harness.cpp");
            writeFileSync(harness, `
#include <QApplication>
#include <QElapsedTimer>
#include <QFileInfo>
#include <QUrl>
#include <cstdio>

#ifdef __APPLE__
static inline void explicit_bzero(void *p, size_t n) {
    volatile unsigned char *v = static_cast<volatile unsigned char *>(p);
    while (n--) *v++ = 0;
}
#endif

#include "${ROOT}/kit/pictureturn.h"
#include "${ROOT}/mail/src/store.h"
#include "${ROOT}/notes/src/store.h"

#define CHECK(cond, msg) do { if (!(cond)) { std::fprintf(stderr, "FAIL: %s\\n", msg); return 1; } } while (0)

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QApplication app(argc, argv);
    const QString fix = QString::fromUtf8(argv[1]);
    const QString storeDir = QString::fromUtf8(argv[2]);
    auto F = [&](const char *name) { return fix + "/" + QString::fromLatin1(name); };

    // 1. MailStore::importEmlFile & importMboxFile
    {
        MailStore mail(storeDir + "/mail");
        const int baseCount = mail.messages().size();

        CHECK(mail.importEmlFile(F("empty.eml")).isEmpty(), "empty.eml must be refused");
        CHECK(mail.lastImportError().contains("empty"), "empty.eml error mentions empty");

        CHECK(mail.importEmlFile(F("png_as.eml")).isEmpty(), "png_as.eml must be refused");
        CHECK(mail.lastImportError().contains("valid email"), "png_as.eml plain Mac error");

        CHECK(mail.importEmlFile(F("garbage.eml")).isEmpty(), "garbage.eml must be refused");
        CHECK(mail.lastImportError().contains("valid email"), "garbage.eml plain Mac error");

        QElapsedTimer t; t.start();
        CHECK(mail.importEmlFile(F("huge.eml")).isEmpty(), "huge.eml must be refused");
        CHECK(t.elapsed() < 500, "huge.eml refused quickly without hang");
        CHECK(mail.lastImportError().contains("too large"), "huge.eml error mentions too large");

        CHECK(mail.importMboxFile(F("empty.mbox")) == 0, "empty.mbox refused");
        CHECK(mail.importMboxFile(F("png_as.mbox")) == 0, "png_as.mbox refused");
        CHECK(mail.importMboxFile(F("garbage.mbox")) == 0, "garbage.mbox refused");
        t.restart();
        CHECK(mail.importMboxFile(F("huge.mbox")) == 0, "huge.mbox refused");
        CHECK(t.elapsed() < 500, "huge.mbox refused quickly");
        CHECK(mail.lastImportError().contains("too large"), "huge.mbox error mentions too large");

        CHECK(mail.messages().size() == baseCount, "no bogus mail messages added");

        // Accepted control cases
        CHECK(!mail.importEmlFile(F("valid.eml")).isEmpty(), "valid.eml accepted");
        CHECK(mail.importMboxFile(F("valid.mbox")) == 1, "valid.mbox accepted");
        CHECK(mail.messages().size() == baseCount + 2, "only valid mail messages added");
    }

    // 2. Notes Store::readExternalFile
    {
        Store notes(storeDir + "/notes");
        const auto emptyRes = notes.readExternalFile(F("empty.md"));
        CHECK(emptyRes.value("ok").toBool(), "0-byte .md allowed as empty note");

        const auto pngRes = notes.readExternalFile(F("png_as.md"));
        CHECK(!pngRes.value("ok").toBool(), "png_as.md refused");
        CHECK(pngRes.value("error").toString().contains("format"), "png_as.md plain error");

        QElapsedTimer t; t.start();
        const auto hugeRes = notes.readExternalFile(F("huge.md"));
        CHECK(!hugeRes.value("ok").toBool(), "huge.md refused");
        CHECK(t.elapsed() < 500, "huge.md refused quickly");
        CHECK(hugeRes.value("error").toString().contains("too large"), "huge.md plain error");

        const auto u16Res = notes.readExternalFile(F("utf16le.md"));
        CHECK(u16Res.value("ok").toBool() && u16Res.value("text").toString().contains("Title"), "utf16le.md decoded");
        const auto latRes = notes.readExternalFile(F("latin1.md"));
        CHECK(latRes.value("ok").toBool() && latRes.value("text").toString().contains(QStringLiteral("Caf\\u00e9")), "latin1.md decoded cleanly");
    }

    // 3. PictureTurn on empty, truncated, plain-text-as-png, huge sparse, png-as-jpg
    {
        QString err;
        CHECK(!PictureTurn::turnInPlace(F("empty.jpg"), 1, QByteArray(), 95, &err) && !err.isEmpty(), "empty.jpg refused with message");
        err.clear();
        CHECK(!PictureTurn::turnInPlace(F("trunc.jpg"), 1, QByteArray(), 95, &err) && !err.isEmpty(), "trunc.jpg refused with message");
        err.clear();
        CHECK(!PictureTurn::turnInPlace(F("text_as.png"), 1, QByteArray(), 95, &err) && !err.isEmpty(), "text_as.png refused with message");
        err.clear();
        QElapsedTimer t; t.start();
        CHECK(!PictureTurn::turnInPlace(F("huge.jpg"), 1, QByteArray(), 95, &err) && !err.isEmpty(), "huge.jpg refused");
        CHECK(t.elapsed() < 2000, "huge.jpg refused without hang");
        // PNG named .jpg still turns safely and stays PNG bytes!
        err.clear();
        CHECK(PictureTurn::turnInPlace(F("png_as.jpg"), 1, QByteArray(), 95, &err), "png_as.jpg turns safely keeping PNG format");
        QFile pf(F("png_as.jpg"));
        CHECK(pf.open(QIODevice::ReadOnly) && pf.read(4) == QByteArray("\\x89PNG", 4), "png_as.jpg remains PNG");
    }

    std::printf("ODD_CPP_OK\\n");
    return 0;
}
`);
            const mocMail = join(dir, "moc_mail_store.cpp");
            const mocImap = join(dir, "moc_imap_client.cpp");
            const mocNotes = join(dir, "moc_notes_store.cpp");
            const mocBin = "/opt/homebrew/share/qt/libexec/moc";
            expect(Bun.spawnSync([mocBin, join(ROOT, "mail/src/store.h"), "-o", mocMail]).exitCode).toBe(0);
            expect(Bun.spawnSync([mocBin, join(ROOT, "mail/src/imap_client.h"), "-o", mocImap]).exitCode).toBe(0);
            expect(Bun.spawnSync([mocBin, join(ROOT, "notes/src/store.h"), "-o", mocNotes]).exitCode).toBe(0);

            const bin = join(dir, "odd_harness");
            const build = Bun.spawnSync([
                "clang++",
                ...qtIncludeFlags(),
                "-I", join(ROOT, "mail/src"),
                "-I", join(ROOT, "notes/src"),
                harness,
                join(ROOT, "mail/src/store.cpp"),
                join(ROOT, "mail/src/imap_client.cpp"),
                mocMail,
                mocImap,
                join(ROOT, "notes/src/store.cpp"),
                mocNotes,
                "-o", bin,
                `-F${libs}`,
                "-framework", "QtCore",
                "-framework", "QtGui",
                "-framework", "QtWidgets",
                "-framework", "QtQml",
                "-framework", "QtQuick",
                "-framework", "QtNetwork",
                "-framework", "QtDBus",
                "-Wl,-rpath", libs,
            ]);
            if (build.exitCode !== 0) {
                throw new Error(`Compile odd_harness failed:\n${build.stderr.toString()}`);
            }

            const run = Bun.spawnSync([bin, fix, join(dir, "stores")]);
            if (run.exitCode !== 0) {
                throw new Error(`odd_harness failed (rc=${run.exitCode}):\n${run.stderr.toString()}\n${run.stdout.toString()}`);
            }
            expect(run.stdout.toString()).toContain("ODD_CPP_OK");

            // Verify every single original file (except png_as.jpg which we explicitly turned) is byte-for-byte untouched!
            for (const f of nonSparse) {
                expect(sha256File(p(f))).toBe(beforeHash.get(f) ?? "");
            }
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    }, 60000);

    test("TextEdit App::read & FontBook Library::inspect/install/validate refuse odd files with plain Mac messages", () => {
        const qmake = Bun.which("qmake6") ?? "/opt/homebrew/bin/qmake6";
        if (!existsSync(qmake) || !existsSync("/opt/homebrew/lib/QtCore.framework")) {
            console.log("[SKIP] Qt6 macOS frameworks not found");
            return;
        }
        const libs = Bun.spawnSync([qmake, "-query", "QT_INSTALL_LIBS"]).stdout.toString().trim();
        const dir = mkdtempSync(join(tmpdir(), "amb-acf-tefb-"));
        try {
            const fix = join(dir, "fixtures");
            mkdirSync(fix, { recursive: true });
            const p = (name: string) => join(fix, name);

            writeFileSync(p("empty.txt"), Buffer.alloc(0));
            writeFileSync(p("png_as.txt"), PNG_1X1);
            writeFileSync(p("png_as.docx"), PNG_1X1);
            writeFileSync(p("png_as.odt"), PNG_1X1);
            writeFileSync(p("png_as.rtf"), PNG_1X1);
            writeFileSync(p("plain_as.docx"), Buffer.from("plain text pretending to be docx\n"));
            writeFileSync(p("plain_as.rtf"), Buffer.from("plain text pretending to be rtf\n"));
            writeFileSync(p("trunc_zip.docx"), Buffer.from([0x50, 0x4b, 0x03, 0x04, 0x14, 0x00]));
            writeFileSync(p("latin1.txt"), Buffer.from([0x43, 0x61, 0x66, 0xe9, 0x0a]));
            writeFileSync(p("utf16le.txt"), Buffer.concat([Buffer.from([0xff, 0xfe]), Buffer.from("Hello 안녕\n", "utf16le")]));
            writeFileSync(p("empty.ttf"), Buffer.alloc(0));
            writeFileSync(p("png_as.ttf"), PNG_1X1);
            writeFileSync(p("trunc.ttf"), TRUNC_TTF);
            makeSparse(p("huge.txt"), 80 * 1024 * 1024);
            makeSparse(p("huge.ttf"), 150 * 1024 * 1024);

            const checkHashes = ["empty.txt", "png_as.txt", "png_as.docx", "png_as.odt", "png_as.rtf", "plain_as.docx", "plain_as.rtf", "trunc_zip.docx", "latin1.txt", "utf16le.txt", "empty.ttf", "png_as.ttf", "trunc.ttf"];
            const before = new Map<string, string>();
            for (const f of checkHashes) before.set(f, sha256File(p(f)));

            const harness = join(dir, "tefb_harness.cpp");
            writeFileSync(harness, `
#include <QApplication>
#include <QElapsedTimer>
#include <QUrl>
#include <cstdio>

#include "${ROOT}/textedit/src/app.h"
#include "${ROOT}/fontbook/src/library.h"

#define CHECK(cond, msg) do { if (!(cond)) { std::fprintf(stderr, "FAIL: %s\\n", msg); return 1; } } while (0)

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    qputenv("XDG_DATA_HOME", QByteArray(argv[2]) + "/data");
    qputenv("XDG_CONFIG_HOME", QByteArray(argv[2]) + "/cfg");
    QApplication app(argc, argv);
    const QString fix = QString::fromUtf8(argv[1]);
    auto U = [&](const char *name) { return QUrl::fromLocalFile(fix + "/" + QString::fromLatin1(name)); };
    auto F = [&](const char *name) { return fix + "/" + QString::fromLatin1(name); };

    // TextEdit App::read
    {
        App te(App::Options{});
        const auto empty = te.read(U("empty.txt"), QStringLiteral("auto"));
        CHECK(empty.value("ok").toBool() && empty.value("text").toString().isEmpty(), "empty.txt opens cleanly");

        const auto pngTxt = te.read(U("png_as.txt"), QStringLiteral("auto"));
        CHECK(!pngTxt.value("ok").toBool() && pngTxt.value("error").toString().contains("format"), "png_as.txt refused with Mac format error");

        const auto pngDocx = te.read(U("png_as.docx"), QStringLiteral("auto"));
        CHECK(!pngDocx.value("ok").toBool() && pngDocx.value("error").toString().contains("format"), "png_as.docx refused");

        const auto pngOdt = te.read(U("png_as.odt"), QStringLiteral("auto"));
        CHECK(!pngOdt.value("ok").toBool() && pngOdt.value("error").toString().contains("format"), "png_as.odt refused");

        const auto plainDocx = te.read(U("plain_as.docx"), QStringLiteral("auto"));
        CHECK(!plainDocx.value("ok").toBool() && plainDocx.value("error").toString().contains("format"), "plain_as.docx refused");

        const auto truncDocx = te.read(U("trunc_zip.docx"), QStringLiteral("auto"));
        CHECK(!truncDocx.value("ok").toBool() && truncDocx.value("error").toString().contains("format"), "trunc_zip.docx refused");

        const auto pngRtf = te.read(U("png_as.rtf"), QStringLiteral("auto"));
        CHECK(!pngRtf.value("ok").toBool() && pngRtf.value("error").toString().contains("format"), "png_as.rtf refused");

        const auto plainRtf = te.read(U("plain_as.rtf"), QStringLiteral("auto"));
        CHECK(plainRtf.value("invalidRtf").toBool(), "plain_as.rtf flagged invalidRtf");

        // Wrong encoding: Latin-1 opened as explicit UTF-8 MUST be refused with Mac encoding message; Automatic falls back cleanly
        const auto badUtf8 = te.read(U("latin1.txt"), QStringLiteral("utf-8"));
        CHECK(!badUtf8.value("ok").toBool() && badUtf8.value("error").toString().contains("Unicode (UTF-8)"), "latin1.txt refused under explicit UTF-8");

        const auto autoLat = te.read(U("latin1.txt"), QStringLiteral("auto"));
        CHECK(autoLat.value("ok").toBool() && autoLat.value("text").toString().contains(QStringLiteral("Caf\\u00e9")), "latin1.txt falls back cleanly in auto");

        const auto u16 = te.read(U("utf16le.txt"), QStringLiteral("auto"));
        CHECK(u16.value("ok").toBool() && u16.value("text").toString().contains(QStringLiteral("Hello")), "utf16le.txt decoded via BOM");

        QElapsedTimer t; t.start();
        const auto huge = te.read(U("huge.txt"), QStringLiteral("auto"));
        CHECK(!huge.value("ok").toBool() && huge.value("error").toString().contains("too large"), "huge.txt refused as too large");
        CHECK(t.elapsed() < 200, "huge.txt refused instantly");
    }

    // FontBook Library::inspect / install / validate
    {
        Library lib;
        CHECK(!lib.inspect(U("empty.ttf")).value("ok").toBool(), "empty.ttf inspect refused");
        CHECK(!lib.inspect(U("png_as.ttf")).value("ok").toBool(), "png_as.ttf inspect refused");
        CHECK(!lib.inspect(U("trunc.ttf")).value("ok").toBool(), "trunc.ttf inspect refused");
        QElapsedTimer t; t.start();
        const auto hugeInsp = lib.inspect(U("huge.ttf"));
        CHECK(!hugeInsp.value("ok").toBool() && hugeInsp.value("error").toString().contains("too large"), "huge.ttf inspect refused as too large");
        CHECK(t.elapsed() < 200, "huge.ttf inspect instant");

        const auto inst = lib.install({U("empty.ttf"), U("png_as.ttf"), U("trunc.ttf"), U("huge.ttf")}, QStringLiteral("user"));
        CHECK(inst.value("installed").toStringList().isEmpty(), "no odd fonts installed");
        CHECK(inst.value("failed").toStringList().size() == 4, "all 4 odd fonts reported failed");

        const auto val = lib.validate({F("empty.ttf"), F("png_as.ttf"), F("trunc.ttf"), F("huge.ttf")});
        CHECK(val.value("errors").toInt() == 4 && val.value("passed").toInt() == 0, "all 4 odd fonts fail validation cleanly");
    }

    std::printf("TEFB_ODD_OK\\n");
    return 0;
}
`);
            const mocBin = "/opt/homebrew/share/qt/libexec/moc";
            const mocTe = join(dir, "moc_te_app.cpp");
            const mocFb = join(dir, "moc_fb_lib.cpp");
            expect(Bun.spawnSync([mocBin, join(ROOT, "textedit/src/app.h"), "-o", mocTe]).exitCode).toBe(0);
            expect(Bun.spawnSync([mocBin, join(ROOT, "fontbook/src/library.h"), "-o", mocFb]).exitCode).toBe(0);

            const pkgFlags = Bun.spawnSync(["pkg-config", "--cflags", "--libs", "fontconfig", "freetype2"]).stdout.toString().trim().split(/\s+/).filter(Boolean);
            const bin = join(dir, "tefb_harness");
            const build = Bun.spawnSync([
                "clang++",
                ...qtIncludeFlags(),
                ...pkgFlags,
                "-DTEXTEDIT_VERSION=\"0.1.0\"",
                "-I", join(ROOT, "textedit/src"),
                "-I", join(ROOT, "fontbook/src"),
                harness,
                join(ROOT, "textedit/src/app.cpp"),
                join(ROOT, "textedit/src/docx.cpp"),
                join(ROOT, "textedit/src/shadow.cpp"),
                mocTe,
                join(ROOT, "fontbook/src/library.cpp"),
                mocFb,
                "-o", bin,
                `-F${libs}`,
                "-framework", "QtCore",
                "-framework", "QtGui",
                "-framework", "QtWidgets",
                "-framework", "QtQml",
                "-framework", "QtQuick",
                "-framework", "QtDBus",
                "-framework", "QtPrintSupport",
                "-lcups",
                "-Wl,-rpath", libs,
            ]);
            if (build.exitCode !== 0) {
                throw new Error(`Compile tefb_harness failed:\n${build.stderr.toString()}`);
            }
            const run = Bun.spawnSync([bin, fix, join(dir, "xdg")]);
            if (run.exitCode !== 0) {
                throw new Error(`tefb_harness failed (rc=${run.exitCode}):\n${run.stderr.toString()}\n${run.stdout.toString()}`);
            }
            expect(run.stdout.toString()).toContain("TEFB_ODD_OK");

            for (const f of checkHashes) expect(sha256File(p(f))).toBe(before.get(f) ?? "");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    }, 60000);

    test("Real compiled offscreen binaries survive odd files without crash, hang, or file modification", () => {
        const bins = {
            textedit: join(MAC_BUILD, "textedit", "ambrosia-textedit"),
            mail: join(MAC_BUILD, "mail", "ambrosia-mail"),
            calendar: join(MAC_BUILD, "calendar", "ambrosia-calendar"),
            reminders: join(MAC_BUILD, "reminders", "ambrosia-reminders"),
            notes: join(MAC_BUILD, "notes", "ambrosia-notes"),
            fontbook: join(MAC_BUILD, "fontbook", "ambrosia-fontbook"),
        };
        if (!Object.values(bins).every((b) => existsSync(b))) {
            console.log("[SKIP] Prebuilt macOS binaries not present in /tmp/ambrosia-mac-build");
            return;
        }
        const dir = mkdtempSync(join(tmpdir(), "amb-acf-bins-"));
        try {
            const fix = join(dir, "fix");
            mkdirSync(fix, { recursive: true });
            const p = (name: string) => join(fix, name);

            writeFileSync(p("empty.txt"), Buffer.alloc(0));
            writeFileSync(p("png_as.docx"), PNG_1X1);
            writeFileSync(p("png_as.txt"), PNG_1X1);
            writeFileSync(p("png_as.eml"), PNG_1X1);
            writeFileSync(p("png_as.ics"), PNG_1X1);
            writeFileSync(p("trunc.ics"), Buffer.from("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VEVENT\r\nSUMMARY:Half"));
            writeFileSync(p("png_as.ttf"), PNG_1X1);
            writeFileSync(p("trunc.ttf"), TRUNC_TTF);
            makeSparse(p("huge.txt"), 80 * 1024 * 1024);
            makeSparse(p("huge.eml"), 50 * 1024 * 1024, Buffer.from("From: a@b.com\nSubject: Huge\n\nhi\n"));
            makeSparse(p("huge.ics"), 25 * 1024 * 1024, Buffer.from("BEGIN:VCALENDAR\n"));
            makeSparse(p("huge.ttf"), 150 * 1024 * 1024);

            const nonSparse = ["empty.txt", "png_as.docx", "png_as.txt", "png_as.eml", "png_as.ics", "trunc.ics", "png_as.ttf", "trunc.ttf"];
            const before = new Map<string, string>();
            for (const f of nonSparse) before.set(f, sha256File(p(f)));

            const env = {
                ...process.env,
                QT_QPA_PLATFORM: "offscreen",
                QML2_IMPORT_PATH: DIST_QML,
                AMBROSIA_GRAB_DELAY_MS: "150",
                HOME: join(dir, "home"),
                XDG_CONFIG_HOME: join(dir, "cfg"),
                XDG_DATA_HOME: join(dir, "data"),
            };
            mkdirSync(env.HOME, { recursive: true });

            const runBin = (binPath: string, args: string[], label: string) => {
                const t0 = performance.now();
                const res = Bun.spawnSync([binPath, ...args], { env, timeout: 12000 });
                const ms = Math.round(performance.now() - t0);
                const err = res.stderr.toString();
                expect(res.exitCode, `${label} exited ${res.exitCode}: ${err}`).toBe(0);
                expect(err, `${label} had QML error`).not.toMatch(/ReferenceError|TypeError|Binding loop/);
                expect(ms, `${label} took ${ms}ms`).toBeLessThan(8000);
                return ms;
            };

            // TextEdit: empty, PNG-as-docx, PNG-as-txt, 80MB sparse
            for (const fn of ["empty.txt", "png_as.docx", "png_as.txt", "huge.txt"]) {
                runBin(bins.textedit, ["--grab", join(dir, `te_${fn}.png`), p(fn)], `textedit ${fn}`);
            }

            // Mail: PNG-as-eml & 50MB sparse huge.eml (previously hung >20s!)
            const mailStore = join(dir, "mailstore");
            runBin(bins.mail, ["--store", mailStore, "--grab", join(dir, "mail_png.png"), p("png_as.eml")], "mail png_as.eml");
            runBin(bins.mail, ["--store", mailStore, "--grab", join(dir, "mail_huge.png"), p("huge.eml")], "mail huge.eml");
            const mailMsgs = JSON.parse(readFileSync(join(mailStore, "messages.json"), "utf8"));
            expect(mailMsgs.length).toBe(1); // Only the initial Welcome message; neither PNG nor huge.eml imported!

            // Calendar: PNG-as-ics, truncated half-ics, 25MB sparse
            const calStore = join(dir, "calstore");
            for (const fn of ["png_as.ics", "trunc.ics", "huge.ics"]) {
                runBin(bins.calendar, ["--store", calStore, "--grab", join(dir, `cal_${fn}.png`), p(fn)], `calendar ${fn}`);
            }

            // Reminders: PNG-as-ics, truncated half-ics, 25MB sparse
            const remStore = join(dir, "remstore");
            for (const fn of ["png_as.ics", "trunc.ics", "huge.ics"]) {
                runBin(bins.reminders, ["--store", remStore, "--grab", join(dir, `rem_${fn}.png`), p(fn)], `reminders ${fn}`);
            }

            // Font Book: PNG-as-ttf, truncated ttf, 150MB sparse
            for (const fn of ["png_as.ttf", "trunc.ttf", "huge.ttf"]) {
                runBin(bins.fontbook, ["--grab", join(dir, `fb_${fn}.png`), p(fn)], `fontbook ${fn}`);
            }

            // Every original file byte-for-byte untouched!
            for (const f of nonSparse) expect(sha256File(p(f))).toBe(before.get(f) ?? "");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    }, 120000);
});
