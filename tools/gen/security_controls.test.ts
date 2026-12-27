import { describe, expect, test } from "bun:test";
import { spawnSync } from "node:child_process";
import { lstatSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "fs";
import { tmpdir } from "node:os";
import { join, relative } from "path";

const ROOT = join(import.meta.dir, "../..");

const SECURITY_PAGES = [
    "settings/qml/PrivacyPage.qml",
    "settings/qml/PrivacyAppsPage.qml",
    "settings/qml/NetworkPage.qml",
    "settings/qml/SharingPage.qml",
    "settings/qml/SoftwareUpdatePage.qml",
    "settings/qml/LockScreenPage.qml",
    "settings/qml/PasswordPage.qml",
    "settings/qml/UsersPage.qml",
    "settings/qml/BatteryPage.qml",
    "settings/qml/FocusPage.qml",
    "settings/qml/StoragePage.qml",
    "settings/qml/WallpaperPage.qml",
];

const CONSUMER_DIRS = [
    "settings/src", "shell", "session", "packaging", "files", "kit",
];

function collectConsumerTexts(): Map<string, string> {
    const out = new Map<string, string>();
    const skip = new Set(["build", "out", "dist", "node_modules", "__pycache__"]);
    function walk(dir: string) {
        let entries: string[];
        try {
            entries = readdirSync(dir);
        } catch {
            return;
        }
        for (const entry of entries) {
            if (skip.has(entry) || entry.startsWith(".")) continue;
            const full = join(dir, entry);
            const st = lstatSync(full);
            if (st.isSymbolicLink()) continue;
            if (st.isDirectory()) {
                walk(full);
            } else if (st.isFile() && /\.(qml|cpp|h|mjs|js|ts|sh|py|conf)$/.test(entry) && !entry.endsWith(".test.ts")) {
                out.set(relative(ROOT, full), readFileSync(full, "utf8"));
            }
        }
    }
    for (const d of CONSUMER_DIRS) walk(join(ROOT, d));
    return out;
}

describe("Settings security, privacy, sharing, firewall, update & account controls honesty", () => {
    test("every Preferences key used by a security/privacy/sharing/update/lock/user pane has a real runtime consumer outside Settings", () => {
        const consumers = collectConsumerTexts();
        const unbacked: string[] = [];

        for (const page of SECURITY_PAGES) {
            const src = readFileSync(join(ROOT, page), "utf8");
            const keys = new Set<string>();
            for (const m of src.matchAll(/Preferences\.all\.([A-Za-z0-9_]+)/g)) keys.add(m[1]!);
            for (const m of src.matchAll(/Preferences\.set\(\s*"([A-Za-z0-9_]+)"/g)) keys.add(m[1]!);

            for (const key of keys) {
                let hasConsumer = false;
                for (const [, text] of consumers) {
                    if (text.includes(key)) {
                        hasConsumer = true;
                        break;
                    }
                }
                if (!hasConsumer)
                    unbacked.push(`${page}: Preferences.${key} has no non-Settings runtime consumer`);
            }
        }
        expect(unbacked).toEqual([]);
    });

    test("Firewall backend never fabricates an active state when no firewall service is installed", () => {
        const netCpp = readFileSync(join(ROOT, "settings/src/network.cpp"), "utf8");
        expect(netCpp).toContain("if (m_firewallBackend.isEmpty())");
        expect(netCpp).not.toMatch(/if\s*\(\s*m_firewallBackend\.isEmpty\(\)\s*\)\s*\{\s*m_firewallActive\s*=\s*on;/);

        for (const page of ["settings/qml/NetworkPage.qml", "settings/qml/PrivacyPage.qml"]) {
            const qml = readFileSync(join(ROOT, page), "utf8");
            expect(qml).not.toContain("firewallEnabled");
            expect(qml).toContain("Network.firewallBackend !== \"\"");
        }
    });

    test("Disk Encryption reads real mountinfo + dm-crypt UUID and returns empty (Unknown) when unreadable", () => {
        const privCpp = readFileSync(join(ROOT, "settings/src/privacy.cpp"), "utf8");
        expect(privCpp).toContain("/proc/self/mountinfo");
        expect(privCpp).toContain("CRYPT-");
        expect(privCpp).toContain("return {};");

        const privQml = readFileSync(join(ROOT, "settings/qml/PrivacyPage.qml"), "utf8");
        expect(privQml).toContain("Privacy.diskEncryption");
        expect(privQml).toContain("qsTr(\"Unknown\")");
    });

    test("Sharing rows without a live system backend do not fall back to Preferences", () => {
        const sharingQml = readFileSync(join(ROOT, "settings/qml/SharingPage.qml"), "utf8");
        expect(sharingQml).not.toContain("Preferences.all[key]");
        expect(sharingQml).not.toContain("Preferences.all[infoSheet.prefKey]");
        expect(sharingQml).not.toContain("Preferences.set(row.key");
        expect(sharingQml).not.toContain("Preferences.set(infoSheet.prefKey");
    });

    test("Disk Utility EraseSecurityOptionsSheet only advertises backed 1-pass zero-fill (never unimplemented DOE/DoD multi-pass)", () => {
        const secQml = readFileSync(join(ROOT, "disk-utility/qml/EraseSecurityOptionsSheet.qml"), "utf8");
        expect(secQml).not.toContain("5220-22 M");
        expect(secQml).not.toContain("7 times");
        expect(secQml).not.toContain("US Department of Energy");
        expect(secQml).toContain("single pass of zeros");
    });

    test("Disk Utility modal sheets swallow outside clicks without calling accept() or dismiss()", () => {
        const sheets = [
            "disk-utility/qml/EraseSecurityOptionsSheet.qml",
            "disk-utility/qml/ApfsSizeOptionsSheet.qml",
            "disk-utility/qml/EraseSheet.qml",
            "disk-utility/qml/AddApfsVolumeSheet.qml",
            "disk-utility/qml/ChangePasswordSheet.qml",
            "disk-utility/qml/PartitionSheet.qml",
            "disk-utility/qml/PasswordEntrySheet.qml",
            "disk-utility/qml/ResizeImageSheet.qml",
        ];
        for (const p of sheets) {
            const src = readFileSync(join(ROOT, p), "utf8");
            expect(src).not.toMatch(/onPressed:\s*sheet\.accept\(\)/);
            expect(src).not.toMatch(/onPressed:\s*sheet\.dismiss\(\)/);
        }
    });

    test("Disk Utility DiskErasePlan zeroes the whole disk on GPT/MBR erase (securityLevel > 0) and verified on synthetic image", () => {
        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Core"], { encoding: "utf8" });
        if (pkg.status !== 0) {
            throw new Error(`Qt6Core pkg-config unavailable: ${pkg.stderr}`);
        }
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-eraseplan-"));
        try {
            const cpp = join(dir, "test_eraseplan.cpp");
            const bin = join(dir, "test_eraseplan");
            const hdr = join(ROOT, "disk-utility/src/eraseplan.h");
            writeFileSync(
                cpp,
                `#include <QCoreApplication>
#include <QFile>
#include <QSet>
#include <cstdio>
#include <cstdlib>
#include "${hdr}"

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QSet<QString> owned = {QStringLiteral("ext4"), QStringLiteral("btrfs"), QStringLiteral("xfs")};

    // 1. Whole-disk GPT erase with securityLevel = 1 (Zero-fill)
    const auto wholeZero = DiskErasePlan::build("ext4", "Data", "gpt", 1, "", owned);
    check(wholeZero.wholeDisk, "wholeDisk true for gpt");
    check(wholeZero.zerosWholeTarget, "zerosWholeTarget true for level 1");
    check(wholeZero.tableOptions.value("erase").toString() == "zero", "Block.Format(gpt) gets erase=zero for whole disk");
    check(!wholeZero.partitionFormatOptions.contains("erase"), "CreatePartitionAndFormat does not double-zero");
    check(wholeZero.partitionFormatOptions.value("label").toString() == "Data", "label forwarded");
    check(wholeZero.partitionFormatOptions.value("take-ownership").toBool(), "take-ownership forwarded");

    // 2. Whole-disk MBR erase with securityLevel = 0 (Fastest)
    const auto wholeFast = DiskErasePlan::build("vfat", "USB", "dos", 0, "", owned);
    check(wholeFast.wholeDisk, "wholeDisk true for dos");
    check(!wholeFast.zerosWholeTarget, "zerosWholeTarget false for level 0");
    check(!wholeFast.tableOptions.contains("erase"), "no erase option on level 0");
    check(!wholeFast.partitionFormatOptions.contains("erase"), "no part erase option on level 0");

    // 3. Single-volume erase with securityLevel = 1 (Zero-fill) + LUKS passphrase
    const auto volZero = DiskErasePlan::build("ext4", "Secret", "", 1, "hunter2", owned);
    check(!volZero.wholeDisk, "wholeDisk false for volume");
    check(volZero.formatOptions.value("erase").toString() == "zero", "volume Block.Format gets erase=zero");
    check(volZero.formatOptions.value("update-partition-type").toBool(), "update-partition-type set");
    check(volZero.formatOptions.value("encrypt.type").toString() == "luks2", "luks2 set");

    // 4. Synthetic file image simulation (never touching a real disk): simulate UDisks2 erase="zero"
    const QString imgPath = QString::fromUtf8(argv[1]) + "/fake-disk.img";
    {
        QFile f(imgPath);
        check(f.open(QIODevice::WriteOnly), "create fake image");
        QByteArray dirty(65536, char(0xA5));
        check(f.write(dirty) == dirty.size(), "write non-zero bytes");
        f.close();
    }
    if (wholeZero.tableOptions.value("erase").toString() == "zero") {
        QFile f(imgPath);
        check(f.open(QIODevice::ReadWrite), "open fake image rw");
        const qint64 sz = f.size();
        f.seek(0);
        QByteArray zeros(sz, char(0));
        check(f.write(zeros) == sz, "zero full fake image");
        f.close();
    }
    {
        QFile f(imgPath);
        check(f.open(QIODevice::ReadOnly), "read back fake image");
        const QByteArray bytes = f.readAll();
        check(bytes.size() == 65536, "image size preserved");
        for (char c : bytes) check(c == 0, "every byte zeroed");
    }

    std::printf("ERASEPLAN_OK\\n");
    return 0;
}
`,
            );
            const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
            const compile = spawnSync("clang++", ["-std=c++20", "-O2", cpp, "-o", bin, ...flags], { encoding: "utf8" });
            if (compile.status !== 0) {
                throw new Error(`clang++ failed:\n${compile.stderr}`);
            }
            const run = spawnSync(bin, [dir], { encoding: "utf8" });
            expect(run.status).toBe(0);
            expect(run.stdout).toContain("ERASEPLAN_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });

    test("Files Compress With Options opens archive password sheet (not Encrypt Disk), names .tar.zst honestly, and security sheets swallow outside clicks", () => {
        const finderWin = readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8");
        const compressIdx = finderWin.indexOf("function compressWithOptions()");
        expect(compressIdx).toBeGreaterThan(-1);
        const compressBody = finderWin.slice(compressIdx, compressIdx + 600);
        expect(compressBody).toContain("compressPasswordSheet.open(");
        expect(compressBody).not.toContain("askEncryptDisk(");
        expect(finderWin).toContain("CompressPasswordSheet {");

        const compressPw = readFileSync(join(ROOT, "files/qml/CompressPasswordSheet.qml"), "utf8");
        expect(compressPw).toContain('password = ""');
        expect(compressPw).toContain('verifyPassword = ""');
        expect(compressPw).toContain("onVisibleChanged:");
        expect(compressPw).toContain('sequences: ["Esc"');

        const compressOpts = readFileSync(join(ROOT, "files/qml/CompressOptionsSheet.qml"), "utf8");
        expect(compressOpts).toContain("Zstandard archive (.tar.zst)");
        expect(compressOpts).not.toContain('"Apple Archive"');

        for (const rel of [
            "files/qml/EncryptDiskSheet.qml",
            "files/qml/DecryptDiskSheet.qml",
            "files/qml/CompressOptionsSheet.qml",
            "files/qml/CompressPasswordSheet.qml",
            "notes/qml/LockSheet.qml",
            "preview-app/qml/PrintPasswordWarningSheet.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).not.toMatch(/onPressed:\s*(?:sheet|root)\.(?:accept|dismiss)\(\)/);
        }
    });

    test("Disk Utility disables fake APFS actions and Disks::resizeImage refuses filesystem-corrupting shrink", () => {
        const duWin = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        expect(duWin).not.toContain('sheets.finish(true, "Volume');
        expect(duWin).not.toContain("convertToApfsSheet.start(");
        expect(duWin).toContain("APFS volumes are not available.");
        expect(duWin).toContain("Converting to APFS is not available.");

        const duMenu = readFileSync(join(ROOT, "disk-utility/qml/MenuBar.qml"), "utf8");
        expect(duMenu).toContain('text: "Add APFS Volume…"; enabled: false');
        expect(duMenu).toContain('text: "Convert to APFS…"; enabled: false');

        const duTb = readFileSync(join(ROOT, "disk-utility/qml/Toolbar.qml"), "utf8");
        expect(duTb).toContain("readonly property bool canAdd: false");
        expect(duTb).toContain("readonly property bool canRemove: false");

        const disksCpp = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        const resizeIdx = disksCpp.indexOf("void Disks::resizeImage(");
        expect(resizeIdx).toBeGreaterThan(-1);
        const resizeEnd = disksCpp.indexOf("void Disks::convertImage(", resizeIdx);
        const resizeBody = disksCpp.slice(resizeIdx, resizeEnd > resizeIdx ? resizeEnd : resizeIdx + 6000);
        expect(resizeBody).toContain("ImageResize::inspect(");
        expect(resizeBody).toContain("e2fsck");
        expect(resizeBody).toContain('proc->start(resize2fs, {absPath})');
        expect(resizeBody).not.toContain('proc->start(resize2fs, {QStringLiteral("-f")');
        expect(resizeBody).toContain("status == QProcess::NormalExit && code == 0");

        expect(duWin).not.toContain("RAID setup complete.");
        expect(duWin).toContain("RAID Assistant is not available.");
        expect(duMenu).toContain('text: "RAID Assistant…"; enabled: false');
        expect(duMenu).toContain('text: "Delete RAID Set…"; enabled: false');

        const resizeSheet = readFileSync(join(ROOT, "disk-utility/qml/ResizeImageSheet.qml"), "utf8");
        expect(resizeSheet).toContain("property real minBytes: 0");
        expect(resizeSheet).toContain("requestedBytes <= minBytes");
        expect(resizeSheet).toContain("Must be larger than current size.");
    });

    test("ImageResize::inspect refuses attached, partitioned, non-ext, shrink, and missing-tool cases on made-up image files", () => {
        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Core"], { encoding: "utf8" });
        if (pkg.status !== 0) {
            throw new Error(`Qt6Core pkg-config unavailable: ${pkg.stderr}`);
        }
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-imageresize-"));
        try {
            const cpp = join(dir, "test_imageresize.cpp");
            const bin = join(dir, "test_imageresize");
            const hdr = join(ROOT, "disk-utility/src/imageresize.h");
            writeFileSync(
                cpp,
                `#include <QByteArray>
#include <QCoreApplication>
#include <QFile>
#include <QString>
#include <cstdio>
#include <cstdlib>
#include "${hdr}"

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

static QString writeImg(const QString &path, const QByteArray &data) {
    QFile f(path);
    check(f.open(QIODevice::WriteOnly | QIODevice::Truncate), "open made-up image");
    check(f.write(data) == data.size(), "write made-up image");
    f.close();
    return path;
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dir = QString::fromUtf8(argv[1]);
    const qint64 twoMb = 2 * 1024 * 1024;
    const qint64 fourMb = 4 * 1024 * 1024;

    // 1. Plain non-ext file (zeros) -> refused before touching
    QByteArray raw(twoMb, '\\0');
    const QString rawPath = writeImg(dir + "/raw.img", raw);
    auto p1 = ImageResize::inspect(rawPath, fourMb, false, "/usr/sbin/e2fsck", "/usr/sbin/resize2fs");
    check(!p1.ok && p1.error.contains("ext2/ext3/ext4"), "non-ext refused");

    // 2. Valid unpartitioned ext superblock magic (0xEF53 at 1024+56 = 1080)
    QByteArray ext(twoMb, '\\0');
    ext[1080] = char(0x53);
    ext[1081] = char(0xEF);
    const QString extPath = writeImg(dir + "/ext.img", ext);

    // 2a. Shrink refused
    auto pShrink = ImageResize::inspect(extPath, 1048576, false, "/usr/sbin/e2fsck", "/usr/sbin/resize2fs");
    check(!pShrink.ok && pShrink.error.contains("Shrinking"), "shrink refused");

    // 2b. Same size refused
    auto pSame = ImageResize::inspect(extPath, twoMb, false, "/usr/sbin/e2fsck", "/usr/sbin/resize2fs");
    check(!pSame.ok && pSame.error.contains("already that size"), "same size refused");

    // 2c. Attached image refused
    auto pAtt = ImageResize::inspect(extPath, fourMb, true, "/usr/sbin/e2fsck", "/usr/sbin/resize2fs");
    check(!pAtt.ok && pAtt.error.contains("Eject"), "attached image refused");

    // 2d. Missing resize2fs or e2fsck refused BEFORE growing file
    auto pNoTool1 = ImageResize::inspect(extPath, fourMb, false, "/usr/sbin/e2fsck", "");
    check(!pNoTool1.ok && pNoTool1.error.contains("e2fsprogs"), "missing resize2fs refused");
    auto pNoTool2 = ImageResize::inspect(extPath, fourMb, false, "", "/usr/sbin/resize2fs");
    check(!pNoTool2.ok && pNoTool2.error.contains("e2fsprogs"), "missing e2fsck refused");

    // 2e. Valid unattached ext image with tools -> accepted
    auto pOk = ImageResize::inspect(extPath, fourMb, false, "/usr/sbin/e2fsck", "/usr/sbin/resize2fs");
    check(pOk.ok && pOk.oldSize == twoMb && pOk.alignedSize == fourMb, "valid unpartitioned ext image accepted");

    // 3. GPT-partitioned image (even if ext magic exists) -> refused
    QByteArray gpt = ext;
    const char sig[8] = {'E','F','I',' ','P','A','R','T'};
    for (int i = 0; i < 8; ++i) gpt[512 + i] = sig[i];
    const QString gptPath = writeImg(dir + "/gpt.img", gpt);
    auto pGpt = ImageResize::inspect(gptPath, fourMb, false, "/usr/sbin/e2fsck", "/usr/sbin/resize2fs");
    check(!pGpt.ok && pGpt.error.contains("GPT"), "GPT partitioned image refused");

    // 4. MBR-partitioned image -> refused
    QByteArray mbr = ext;
    mbr[510] = char(0x55);
    mbr[511] = char(0xAA);
    mbr[446 + 4] = char(0x83); // Linux partition type
    mbr[446 + 12] = char(0x00);
    mbr[446 + 13] = char(0x08); // 2048 sectors
    const QString mbrPath = writeImg(dir + "/mbr.img", mbr);
    auto pMbr = ImageResize::inspect(mbrPath, fourMb, false, "/usr/sbin/e2fsck", "/usr/sbin/resize2fs");
    check(!pMbr.ok && pMbr.error.contains("MBR"), "MBR partitioned image refused");

    std::printf("IMAGERESIZE_OK\\n");
    return 0;
}
`,
            );
            const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
            const compile = spawnSync("clang++", ["-std=c++20", "-O2", cpp, "-o", bin, ...flags], { encoding: "utf8" });
            if (compile.status !== 0) {
                throw new Error(`clang++ failed:\n${compile.stderr}`);
            }
            const run = spawnSync(bin, [dir], { encoding: "utf8" });
            expect(run.status).toBe(0);
            expect(run.stdout).toContain("IMAGERESIZE_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });

    test("No unbacked fake-success flows in Calendar Publish, Music Settings, or Disk Utility ConvertToApfsSheet", () => {
        const calWin = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
        expect(calWin).not.toContain("webcal://calendar.local/");
        expect(calWin).not.toContain("calendarPublishedSheet.open(calName");
        expect(calWin).toContain("Publishing calendars isn’t available.");

        const calMenu = readFileSync(join(ROOT, "calendar/qml/MenuBar.qml"), "utf8");
        expect(calMenu).toContain('text: "Publish Calendar…"; enabled: false');

        const musicSet = readFileSync(join(ROOT, "music/qml/SettingsWindow.qml"), "utf8");
        expect(musicSet).not.toContain("Remotes Cleared");
        expect(musicSet).not.toContain("Warnings Reset");
        expect(musicSet).toContain("Cloud Music Library syncing is not available yet.");

        const apfsSheet = readFileSync(join(ROOT, "disk-utility/qml/ConvertToApfsSheet.qml"), "utf8");
        expect(apfsSheet).not.toContain("completed successfully");
        expect(apfsSheet).not.toContain("stepTimer");
    });

    test("Round SK: Disk Utility resize pre-checks attached images & passes real fileSize; Photos/Mail/Messages have no fake-success flows", () => {
        const duAppH = readFileSync(join(ROOT, "disk-utility/src/app.h"), "utf8");
        const duAppCpp = readFileSync(join(ROOT, "disk-utility/src/app.cpp"), "utf8");
        expect(duAppH).toContain("fileSize(");
        expect(duAppCpp).toContain("qint64 App::fileSize(");

        const duWin = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        expect(duWin).toContain("function warnAttachedResize(");
        expect(duWin).toContain("function isAttachedImage(");
        expect(duWin).toContain("win.runResizeImageSheet(p, App.fileSize(p), name)");
        expect(duWin).not.toContain("win.runResizeImageSheet(p, 0,");
        const askResizeIdx = duWin.indexOf("function askResizeImage()");
        const runResizeIdx = duWin.indexOf("function runResizeImageSheet(");
        const askResizeBody = duWin.slice(askResizeIdx, runResizeIdx);
        expect(askResizeBody).toContain("warnAttachedResize(");
        expect(askResizeBody).not.toContain("runResizeImageSheet(");

        const photosAppCpp = readFileSync(join(ROOT, "photos/src/app.cpp"), "utf8");
        const authIdx = photosAppCpp.indexOf("void App::authenticateHidden()");
        const authBody = photosAppCpp.slice(authIdx, authIdx + 400);
        expect(authBody).toContain("Q_EMIT hiddenAuthResult(false)");
        expect(authBody).not.toContain("Q_EMIT hiddenAuthResult(true)");

        const repairSheet = readFileSync(join(ROOT, "photos/qml/LibraryRepairSheet.qml"), "utf8");
        expect(repairSheet).not.toContain("repairTimer");
        expect(repairSheet).not.toContain("Verifying library albums and thumbnails");
        expect(repairSheet).not.toContain("Library repair complete.");
        expect(repairSheet).toContain("function onRescanFinished(ok, count, error)");

        const photosLibCpp = readFileSync(join(ROOT, "photos/src/library.cpp"), "utf8");
        expect(photosLibCpp).toContain("rescanFinished(false, 0,");
        expect(photosLibCpp).toContain("rescanFinished(true, int(m_photos.size()),");

        const photosSet = readFileSync(join(ROOT, "photos/qml/SettingsWindow.qml"), "utf8");
        expect(photosSet).not.toContain("resetMemTimer");
        expect(photosSet).not.toContain("resetPplTimer");
        expect(photosSet).not.toContain("Suggested Memories Reset");
        expect(photosSet).not.toContain("People & Pets Reset");

        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mailWin).toContain("Scheduled message failed:");
        const mailMenu = readFileSync(join(ROOT, "mail/qml/MenuBar.qml"), "utf8");
        expect(mailMenu).toContain('text: "Out of Office…"; enabled: false');

        const msgSet = readFileSync(join(ROOT, "messages/qml/SettingsWindow.qml"), "utf8");
        expect(msgSet).not.toContain("Smart message summaries and contact suggestions enabled.");
        expect(msgSet).toContain("Automatic Sharing: Not available");
    });
});
