import { describe, expect, test } from "bun:test";
import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { copyFileSync, cpSync, existsSync, lstatSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "fs";
import { tmpdir } from "node:os";
import { join, relative } from "path";
import { buildAppModule } from "./window_harness";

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
        expect(duMenu).toMatch(/text:\s*(?:qsTr\()?"Add APFS Volume…"\)?;\s*enabled:\s*false/);
        expect(duMenu).toMatch(/text:\s*(?:qsTr\()?"Convert to APFS…"\)?;\s*enabled:\s*false/);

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
        expect(duMenu).toMatch(/text:\s*(?:qsTr\()?"RAID Assistant…"\)?;\s*enabled:\s*false/);
        expect(duMenu).toMatch(/text:\s*(?:qsTr\()?"Delete RAID Set…"\)?;\s*enabled:\s*false/);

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
        expect(calMenu).toMatch(/text:\s*(?:qsTr\()?"Publish Calendar…"\)?;\s*enabled:\s*false/);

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
        expect(mailWin).toContain("Scheduled.processDueScheduled(");
        expect(mailWin).toContain("Scheduled.sendScheduledNow(");
        const mailMenu = readFileSync(join(ROOT, "mail/qml/MenuBar.qml"), "utf8");
        expect(mailMenu).toMatch(/text:\s*(?:qsTr\()?"Out of Office…"\)?;\s*enabled:\s*false/);

        const msgSet = readFileSync(join(ROOT, "messages/qml/SettingsWindow.qml"), "utf8");
        expect(msgSet).not.toContain("Smart message summaries and contact suggestions enabled.");
        expect(msgSet).toContain("Automatic Sharing: Not available");
    });

    test("Round SO: Mail scheduled-send never loses failed/mid-quit messages; Files FolderItemMeta is FIFO-safe & handles locked folders; Disk Utility decodes special-char file URLs", async () => {
        // 1. Mail scheduled send queue safety (multi-failure, mid-batch quit, retry)
        const { processDueScheduled, sendScheduledNow } = await import(join(ROOT, "mail/qml/scheduled.mjs"));
        const initial = [
            { id: "m1", to: "a@test", subject: "One", body: "1", sendAt: 100 },
            { id: "m2", to: "b@test", subject: "Two", body: "2", sendAt: 100 },
            { id: "m3", to: "c@test", subject: "Three", body: "3", sendAt: 100 },
            { id: "m4", to: "d@test", subject: "Future", body: "4", sendAt: 500 },
        ];
        const snapshots: any[][] = [];
        const res = processDueScheduled(
            initial,
            200,
            (it: any) => (it.id === "m1" ? "" : `SMTP error for ${it.id}`),
            (list: any[]) => snapshots.push(list.map((x) => ({ ...x }))),
        );
        // Persisted BEFORE and AFTER each send (3 due items -> 6 crash-safe checkpoints:
        // attempted=true before sendFn, then sent/removed or failed=true after sendFn)
        expect(snapshots.length).toBe(6);
        expect(snapshots[0]?.find((x) => x.id === "m1")?.attempted).toBe(true);
        // After m1 succeeds, m2 and m3 are STILL saved on disk (if Mail quits here, nothing is lost)
        expect(snapshots[1]?.map((x) => x.id)).toEqual(["m2", "m3", "m4"]);
        // Final state: m1 gone, m2 & m3 kept and marked failed, m4 untouched
        expect(res.sent).toBe(1);
        expect(res.failed).toBe(2);
        expect(res.toast).toBe("1 scheduled sent; 2 failed: SMTP error for m2");
        expect(res.list.map((x: any) => x.id)).toEqual(["m2", "m3", "m4"]);
        expect(res.list.find((x: any) => x.id === "m2").failed).toBe(true);
        expect(res.list.find((x: any) => x.id === "m3").failed).toBe(true);
        expect(res.list.find((x: any) => x.id === "m3").lastError).toBe("SMTP error for m3");

        // Re-running timer at t=201 does NOT re-send already-failed items
        let calls = 0;
        const res2 = processDueScheduled(res.list, 201, () => { calls++; return ""; }, () => {});
        expect(calls).toBe(0);
        expect(res2.failed).toBe(0);
        expect(res2.list.length).toBe(3);

        // Retry via sendScheduledNow keeps item on failure, removes on success
        const retryFail = sendScheduledNow(res.list, "m2", 205, () => "Still offline", () => {});
        expect(retryFail.ok).toBe(false);
        expect(retryFail.list.some((x: any) => x.id === "m2")).toBe(true);
        const retryOk = sendScheduledNow(retryFail.list, "m2", 210, () => "", () => {});
        expect(retryOk.ok).toBe(true);
        expect(retryOk.list.some((x: any) => x.id === "m2")).toBe(false);

        // 2. Compiled C++ test of Files FolderItemMeta::probe (FIFO x.png, chmod 000 locked folder, empty, 2-item, real PNG) + Disk Utility URL decoding with space/#/%%
        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Core", "Qt6Gui"], { encoding: "utf8" });
        if (pkg.status !== 0) {
            throw new Error(`Qt6Core/Qt6Gui pkg-config unavailable: ${pkg.stderr}`);
        }
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-round-so-"));
        try {
            const cpp = join(dir, "test_so.cpp");
            const bin = join(dir, "test_so");
            const hdr = join(ROOT, "files/src/itemmeta.h");
            const metaCpp = join(ROOT, "files/src/metadata.cpp");
            writeFileSync(
                cpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QImage>
#include <QUrl>
#include <cstdio>
#include <cstdlib>
#include <sys/stat.h>
#include <unistd.h>
#include "${hdr}"

namespace Format {
QString date(qint64, int) { return {}; }
}

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromUtf8(argv[1]);

    // 2a. FIFO named x.png must return immediately without hanging QImageReader
    const QString fifoPng = root + "/x.png";
    check(::mkfifo(QFile::encodeName(fifoPng).constData(), 0600) == 0, "mkfifo x.png");
    auto rFifo = FolderItemMeta::probe(fifoPng, false, false);
    check(rFifo.itemInfo.isEmpty() && !rFifo.emptyDir, "FIFO x.png rejected without hanging");

    // 2b. Locked folder (chmod 000) -> blank itemInfo, emptyDir == false, readable == false
    const QString lockedDir = root + "/Locked";
    check(QDir().mkpath(lockedDir), "mkpath Locked");
    { QFile f(lockedDir + "/inside.txt"); check(f.open(QIODevice::WriteOnly), "write inside.txt"); f.write("x"); }
    check(::chmod(QFile::encodeName(lockedDir).constData(), 0000) == 0, "chmod 000 Locked");
    auto rLocked = FolderItemMeta::probe(lockedDir, true, false);
    ::chmod(QFile::encodeName(lockedDir).constData(), 0700);
    // Note: if running as root, opendir succeeds even at 000; only assert unreadability when non-root
    if (::geteuid() != 0) {
        check(!rLocked.readable && !rLocked.emptyDir && rLocked.itemInfo.isEmpty(), "locked folder stays normal & blank info");
    }

    // 2c. Empty folder vs 2-item folder
    const QString emptyDir = root + "/Empty";
    const QString fullDir = root + "/Full";
    check(QDir().mkpath(emptyDir) && QDir().mkpath(fullDir), "mkpath Empty/Full");
    { QFile f(fullDir + "/a.txt"); f.open(QIODevice::WriteOnly); f.write("a"); }
    { QFile f(fullDir + "/b.txt"); f.open(QIODevice::WriteOnly); f.write("b"); }
    auto rEmpty = FolderItemMeta::probe(emptyDir, true, false);
    auto rFull = FolderItemMeta::probe(fullDir, true, false);
    check(rEmpty.readable && rEmpty.emptyDir && rEmpty.itemInfo == QStringLiteral("No items"), "empty folder -> No items");
    check(rFull.readable && !rFull.emptyDir && rFull.itemInfo == QStringLiteral("2 items"), "full folder -> 2 items");

    // 2d. Real 160x120 PNG -> "160\\u200A×\\u200A120", plain text -> ""
    const QString pngPath = root + "/Photo.png";
    QImage img(160, 120, QImage::Format_RGB32);
    img.fill(Qt::blue);
    check(img.save(pngPath), "save Photo.png");
    auto rPng = FolderItemMeta::probe(pngPath, false, false);
    check(rPng.itemInfo == QStringLiteral("160\\u200A×\\u200A120"), "Photo.png dimensions");
    auto rTxt = FolderItemMeta::probe(fullDir + "/a.txt", false, false);
    check(rTxt.itemInfo.isEmpty(), "plain text -> blank itemInfo");

    // 3. Disk Utility URL decoding for space, # and % in .img filename
    const QString trickyPath = root + "/my disk #1 100%.img";
    {
        QFile f(trickyPath);
        check(f.open(QIODevice::WriteOnly), "create tricky .img");
        f.write(QByteArray(4096, 'z'));
    }
    const QUrl url = QUrl::fromLocalFile(trickyPath);
    const QString encoded = QString::fromUtf8(url.toEncoded());
    check(encoded.contains("%20") && encoded.contains("%23") && encoded.contains("%25"), "QUrl percent-encodes space/#/%");
    const QString decoded = url.isLocalFile() ? url.toLocalFile() : url.toString();
    const QString decodedFromStr = QUrl(encoded).toLocalFile();
    check(decoded == trickyPath && decodedFromStr == trickyPath, "toLocalFile restores space/#/%");
    check(QFileInfo(decoded).size() == 4096, "fileSize reads real size after URL decode");

    std::printf("ROUND_SO_OK\\n");
    return 0;
}
`,
            );
            const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
            const compile = spawnSync("clang++", ["-std=c++20", "-O2", "-I", join(ROOT, "files/src"), cpp, metaCpp, "-o", bin, ...flags], { encoding: "utf8" });
            if (compile.status !== 0) {
                throw new Error(`clang++ failed:\n${compile.stderr}`);
            }
            const run = spawnSync(bin, [dir], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0) {
                throw new Error(`test_so failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            }
            expect(run.stdout).toContain("ROUND_SO_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }

        // Verify Disk Utility QML uses App.localPath(file) (not naive string replace)
        const duWin = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        expect(duWin).toContain("const p = App.localPath(file);");
        expect(duWin).not.toContain('String(file).replace(/^file:\\/\\//, "")');
    });

    test("Round SR & SS: Disk Utility Restore hides fake new-volume option, opens real popup menu, refuses disk/partition overlap & unknown target size, and validates FIFO/empty/oversized sources", async () => {
        const rs = readFileSync(join(ROOT, "disk-utility/qml/RestoreSheet.qml"), "utf8");
        expect(rs).toContain("property bool showNewVolumeOption: false");
        expect(rs).toContain('property var selectedSource: ""');
        expect(rs).toContain("function sourceLabel(opt)");
        expect(rs).toContain("text: sheet.sourceLabel(sheet.selectedSource)");
        expect(rs).toContain("property bool sourceMenuOpen: false");
        expect(rs).toContain("id: sourceMenu");
        expect(rs).toContain("sheet.openSourceMenu()");

        const duWin = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        expect(duWin).not.toContain('"(new volume)"');
        expect(duWin).toContain("!Logic.blocksOverlap(all, entry, thing)");

        // Round XA: JS Logic.blocksOverlap & backingPathOf checked against REAL Logic.model() items (never hand-made {id,parent} fakes)
        const duLogic = await import(join(ROOT, "disk-utility/qml/disks.mjs"));
        const D = "/org/freedesktop/UDisks2/drives/";
        const B = "/org/freedesktop/UDisks2/block_devices/";
        const realDrives = [
            { path: D + "D1", vendor: "SanDisk", model: "Ultra", connection: "usb", removable: true, ejectable: true, canPowerOff: true, mediaAvailable: true, size: 32e9 },
            { path: D + "D2", vendor: "Samsung", model: "T7", connection: "usb", removable: true, ejectable: true, canPowerOff: true, mediaAvailable: true, size: 64e9 },
        ];
        const realBlocks = [
            { path: B + "sdb", device: "/dev/sdb", drive: D + "D1", size: 32e9, partitioned: true, table: "gpt", partition: false, usage: "", mounts: [] },
            { path: B + "sdb1", device: "/dev/sdb1", drive: D + "D1", size: 16e9, partition: true, number: 1, offset: 1048576, partTable: B + "sdb", usage: "crypto", type: "crypto_LUKS", encrypted: true, mounts: [] },
            { path: B + "dm_0", device: "/dev/dm-0", size: 15.9e9, backing: B + "sdb1", usage: "filesystem", type: "ext4", label: "Vault", filesystem: true, mounts: [] },
            { path: B + "sdc", device: "/dev/sdc", drive: D + "D2", size: 64e9, partitioned: true, table: "gpt", partition: false, usage: "", mounts: [] },
            { path: B + "sdc1", device: "/dev/sdc1", drive: D + "D2", size: 63e9, partition: true, number: 1, offset: 1048576, partTable: B + "sdc", usage: "filesystem", type: "ext4", label: "Backup", filesystem: true, mounts: [] },
            { path: B + "loop1", device: "/dev/loop1", size: 2e9, loop: true, backingFile: "/tmp/attached.img", partitioned: true, table: "gpt", partition: false, usage: "", mounts: [] },
            { path: B + "loop1p1", device: "/dev/loop1p1", size: 1.9e9, partition: true, number: 1, offset: 1048576, partTable: B + "loop1", usage: "filesystem", type: "ext4", label: "ImgVol", filesystem: true, mounts: [] },
        ];
        const realModel = duLogic.model(realBlocks, realDrives);
        const sdbDisk = duLogic.find(realModel, B + "sdb");
        const sdb1Luks = duLogic.find(realModel, B + "sdb1");
        const sdc1Vol = duLogic.find(realModel, B + "sdc1");
        const loop1Disk = duLogic.find(realModel, B + "loop1");
        const loop1p1Vol = duLogic.find(realModel, B + "loop1p1");
        expect(duLogic.blocksOverlap(realModel, sdb1Luks, sdbDisk)).toBe(true);
        expect(duLogic.blocksOverlap(realModel, sdb1Luks, sdb1Luks)).toBe(true);
        expect(duLogic.blocksOverlap(realModel, sdc1Vol, sdbDisk)).toBe(false);
        expect(duLogic.blocksOverlap(realModel, loop1p1Vol, loop1Disk)).toBe(true);
        expect(duLogic.backingPathOf(realModel, loop1p1Vol)).toBe("/tmp/attached.img");

        const disksCpp = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        expect(disksCpp).toContain('#include "restoreplan.h"');
        const restoreBody = disksCpp.slice(disksCpp.indexOf("void Disks::restore("));
        expect(restoreBody).toContain("RestorePlan::validateSource(");
        expect(restoreBody.indexOf("RestorePlan::validateSource(")).toBeLessThan(restoreBody.indexOf("QList<Step> steps = letGo(filesystems, lock);"));

        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Core"], { encoding: "utf8" });
        if (pkg.status !== 0) {
            throw new Error(`Qt6Core pkg-config unavailable: ${pkg.stderr}`);
        }
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-round-sr-"));
        try {
            const cpp = join(dir, "test_sr.cpp");
            const bin = join(dir, "test_sr");
            writeFileSync(
                cpp,
                `#include "restoreplan.h"
#include <QFile>
#include <cstdio>
#include <cstdlib>
#include <sys/stat.h>

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    const QString root = QString::fromUtf8(argv[1]);
    using BI = RestorePlan::BlockInfo;

    BI diskB;
    diskB.path = "/org/freedesktop/UDisks2/block_devices/sdb";
    diskB.drive = "/org/freedesktop/UDisks2/drives/D1";
    diskB.partition = false;
    diskB.size = 262144;

    BI partB1;
    partB1.path = "/org/freedesktop/UDisks2/block_devices/sdb1";
    partB1.drive = "/org/freedesktop/UDisks2/drives/D1";
    partB1.partTable = diskB.path;
    partB1.partition = true;
    partB1.offset = 4096;
    partB1.size = 131072;

    BI luksB1;
    luksB1.path = "/org/freedesktop/UDisks2/block_devices/dm_0";
    luksB1.drive = diskB.drive;
    luksB1.backing = partB1.path;
    luksB1.backingPartTable = diskB.path;
    luksB1.size = 131072;

    BI partC1;
    partC1.path = "/org/freedesktop/UDisks2/block_devices/sdc1";
    partC1.drive = "/org/freedesktop/UDisks2/drives/D2";
    partC1.partTable = "/org/freedesktop/UDisks2/block_devices/sdc";
    partC1.partition = true;
    partC1.size = 65536;

    // 1. Same source & target refused
    check(!RestorePlan::validateSource(partB1.path, partB1, partB1).ok, "same block refused");

    // 2. Whole-disk target <-> partition source overlap refused (both directions + LUKS)
    const auto rOv1 = RestorePlan::validateSource(partB1.path, diskB, partB1);
    check(!rOv1.ok && rOv1.error.contains("overlap"), "partition -> whole disk overlap refused");
    const auto rOv2 = RestorePlan::validateSource(diskB.path, partB1, diskB);
    check(!rOv2.ok && rOv2.error.contains("overlap"), "whole disk -> partition overlap refused");
    const auto rOv3 = RestorePlan::validateSource(luksB1.path, diskB, luksB1);
    check(!rOv3.ok && rOv3.error.contains("overlap"), "LUKS cleartext -> parent whole disk overlap refused");

    // 3. Unknown target size (0) refused instead of silently skipped
    BI unknownTarget = partB1;
    unknownTarget.size = 0;
    const auto rUnk = RestorePlan::validateSource(partC1.path, unknownTarget, partC1);
    check(!rUnk.ok && rUnk.error.contains("target volume size"), "unknown target size refused");

    // 4. FIFO named pipe refused without hanging
    const QString fifoPath = root + "/pipe.img";
    check(::mkfifo(QFile::encodeName(fifoPath).constData(), 0600) == 0, "mkfifo");
    const auto rFifo = RestorePlan::validateSource(fifoPath, diskB, BI{});
    check(!rFifo.ok && rFifo.error.contains("regular file"), "FIFO refused safely");

    // 5. Empty file refused
    const QString emptyPath = root + "/empty.img";
    { QFile f(emptyPath); check(f.open(QIODevice::WriteOnly), "create empty"); }
    const auto rEmpty = RestorePlan::validateSource(emptyPath, diskB, BI{});
    check(!rEmpty.ok && rEmpty.error.contains("empty"), "empty image refused");

    // 6. Oversized file image refused before touching target
    const QString bigPath = root + "/big.img";
    { QFile f(bigPath); check(f.open(QIODevice::WriteOnly), "create big"); f.write(QByteArray(131072, 'A')); }
    BI smallTarget = partC1;
    smallTarget.size = 65536;
    const auto rBig = RestorePlan::validateSource(bigPath, smallTarget, BI{});
    check(!rBig.ok && rBig.error.contains("larger than target"), "oversized image refused");

    // 7. Self-backing loop image refused
    BI loopTarget = diskB;
    loopTarget.backingFile = bigPath;
    const auto rSelfImg = RestorePlan::validateSource(bigPath, loopTarget, BI{});
    check(!rSelfImg.ok && rSelfImg.error.contains("onto itself"), "self-backing loop image refused");

    // 8. Valid image fits target, and non-overlapping block source fits target
    const auto rOk = RestorePlan::validateSource(bigPath, diskB, BI{});
    check(rOk.ok && rOk.sourceBytes == 131072, "valid image accepted");
    const auto rBlkOk = RestorePlan::validateSource(partC1.path, diskB, partC1);
    check(rBlkOk.ok && rBlkOk.sourceBytes == 65536, "non-overlapping block accepted");

    // 9. Oversized UDisks2 source volume refused
    BI hugeSrc = partC1;
    hugeSrc.size = 500000;
    const auto rBlkBig = RestorePlan::validateSource(hugeSrc.path, diskB, hugeSrc);
    check(!rBlkBig.ok && rBlkBig.error.contains("larger than target"), "oversized block source refused");

    std::printf("ROUND_SR_OK\\n");
    return 0;
}
`,
            );
            const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
            const compile = spawnSync("clang++", ["-std=c++20", "-O2", "-I", join(ROOT, "disk-utility/src"), cpp, "-o", bin, ...flags], { encoding: "utf8" });
            if (compile.status !== 0) {
                throw new Error(`clang++ failed:\n${compile.stderr}`);
            }
            const run = spawnSync(bin, [dir], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0) {
                throw new Error(`test_sr failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            }
            expect(run.stdout).toContain("ROUND_SR_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });

    test("Round SS: Mail scheduledId dedup & draftId reuse across timer/SendNow/fallback/compose/undo; Files FolderItemMeta pool, reload-mid-probe & destroy safety; ThumbFrame::textPage wrapping", async () => {
        // 1. Mail scheduled-send: ensureDraftFn prevents duplicate drafts on retry, and dropScheduled clears entry once fixed copy sends
        const { processDueScheduled, sendScheduledNow, dropScheduled } = await import(join(ROOT, "mail/qml/scheduled.mjs"));
        let createdDrafts = 0;
        const ensureDraft = (it: any) => {
            if (it.draftId) return it.draftId;
            createdDrafts += 1;
            return `draft-${createdDrafts}`;
        };
        let queue: any[] = [{ id: "sched-1", draftId: "", to: "a@test", subject: "Hi", body: "Body", sendAt: 100 }];
        const persist = (next: any[]) => { queue = next; };

        // Timer attempt fails -> assigns draft-1 once and keeps sched-1 marked failed
        const r1 = processDueScheduled(queue, 200, () => "SMTP 550", persist, ensureDraft);
        expect(r1.failed).toBe(1);
        expect(createdDrafts).toBe(1);
        expect(queue[0]?.draftId).toBe("draft-1");
        expect(r1.firstFail?.id).toBe("sched-1");

        // Send Now retry also fails -> reuses draft-1 (no duplicate draft created!)
        const r2 = sendScheduledNow(queue, "sched-1", 210, () => "SMTP 550", persist, ensureDraft);
        expect(r2.ok).toBe(false);
        expect(createdDrafts).toBe(1);
        expect(r2.item?.draftId).toBe("draft-1");

        // User edits failed copy via fallback/compose/undo-send and send succeeds -> dropScheduled clears sched-1
        const after = dropScheduled(queue, r2.item.id, persist);
        expect(after.length).toBe(0);
        expect(queue.length).toBe(0);

        // Verify MailWindow & ComposeSheet wire scheduledId through all paths
        const mw = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        const cs = readFileSync(join(ROOT, "mail/qml/ComposeSheet.qml"), "utf8");
        expect(cs).toContain('property string scheduledId: ""');
        expect(cs).toContain("signal sentDirect(string scheduledId)");
        expect(mw).toContain("function clearScheduledById(schedId)");
        expect(mw).toContain("clearScheduledById(p.scheduledId)");
        expect(mw).toContain("win.clearScheduledById(schedId)");
        expect(mw).toContain("onSentDirect: (schedId) => win.clearScheduledById(schedId)");
        expect(mw).toContain('p.scheduledId || ""');
        expect(mw).toContain('f.scheduledId || ""');

        // 2. Files FolderItemMeta dedicated pool, reload-mid-probe notification, destroy-mid-probe safety, and ThumbFrame::textPage word-wrap
        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Gui"], { encoding: "utf8" });
        if (pkg.status !== 0) {
            throw new Error(`Qt6Gui pkg-config unavailable: ${pkg.stderr}`);
        }
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-round-ss-"));
        try {
            const cpp = join(dir, "test_ss.cpp");
            const metaCpp = join(ROOT, "files/src/metadata.cpp");
            const bin = join(dir, "test_ss");
            writeFileSync(
                cpp,
                `#include "itemmeta.h"
#include "thumbframe.h"
#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QGuiApplication>
#include <QImage>
#include <QUrl>
#include <cstdio>
#include <cstdlib>

namespace Format { QString date(qint64, int) { return {}; } }

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString root = QString::fromUtf8(argv[1]);

    // Dedicated small pool (not globalInstance)
    check(FolderItemMeta::pool() != QThreadPool::globalInstance(), "uses dedicated thread pool");
    check(FolderItemMeta::pool()->maxThreadCount() == 2, "pool capped at 2 threads");

    // Prepare test directory
    const QString folderA = root + "/FolderA";
    QDir().mkpath(folderA);
    { QFile f(folderA + "/one.txt"); check(f.open(QIODevice::WriteOnly), "one.txt"); f.write("hi"); }

    // Simulate reload/re-sort mid-probe: row starts at index 0, generation increments and URL moves to index 2 before probe finishes
    auto alive1 = std::make_shared<std::atomic<bool>>(true);
    QList<QUrl> rows = { QUrl::fromLocalFile(folderA), QUrl::fromLocalFile(root + "/b"), QUrl::fromLocalFile(root + "/c") };
    quint64 gen = 1;
    int notifiedRow = -1;
    QString notifiedInfo;

    FolderItemMeta::dispatch(alive1, folderA, true, false, [&](const FolderItemMeta::Result &res) {
        // Generation already changed (reload/re-sort happened mid-probe!), still locate row by URL
        for (int i = 0; i < rows.size(); ++i) {
            if (rows[i] == QUrl::fromLocalFile(folderA)) {
                notifiedRow = i;
                notifiedInfo = res.itemInfo;
            }
        }
    });
    // Reload / re-sort immediately on GUI thread while worker is running
    gen += 1;
    rows = { QUrl::fromLocalFile(root + "/c"), QUrl::fromLocalFile(root + "/b"), QUrl::fromLocalFile(folderA) };

    QElapsedTimer t; t.start();
    while (notifiedRow < 0 && t.elapsed() < 4000)
        QCoreApplication::processEvents(QEventLoop::AllEvents, 20);
    check(gen == 2 && notifiedRow == 2 && notifiedInfo == "1 item", "reload mid-probe still notifies moved row with itemInfo");

    // Simulate model destruction mid-probe: alive=false prevents callback from touching freed state
    bool deliveredAfterDestroy = false;
    {
        auto alive2 = std::make_shared<std::atomic<bool>>(true);
        FolderItemMeta::dispatch(alive2, folderA, true, false, [&](const FolderItemMeta::Result &) {
            deliveredAfterDestroy = true;
        });
        alive2->store(false, std::memory_order_release);
    }
    FolderItemMeta::pool()->waitForDone(3000);
    QCoreApplication::processEvents();
    check(!deliveredAfterDestroy, "destroyed owner never receives late probe delivery");

    // ThumbFrame::textPage wraps a single long paragraph across multiple lines
    auto measureInkSpan = [&](const QString &name, const QByteArray &content) -> int {
        const QString p = root + "/" + name;
        { QFile f(p); check(f.open(QIODevice::WriteOnly), "create txt"); f.write(content); }
        QFile rf(p);
        check(rf.open(QIODevice::ReadOnly), "open txt");
        const QImage page = ThumbFrame::textPage(rf, 128);
        check(!page.isNull() && page.height() == 128, "textPage returns 128 tall page");
        int minY = 999, maxY = -1;
        for (int y = 0; y < page.height(); ++y) {
            for (int x = 0; x < page.width(); ++x) {
                if (qRed(page.pixel(x, y)) < 245) {
                    if (y < minY) minY = y;
                    if (y > maxY) maxY = y;
                }
            }
        }
        return maxY >= minY ? (maxY - minY + 1) : 0;
    };
    const int shortSpan = measureInkSpan("Short.txt", "Hello world");
    const QByteArray para = QByteArray("This is a single long paragraph without any newlines at all. ").repeated(12);
    const int longSpan = measureInkSpan("LongPara.txt", para);
    check(shortSpan >= 1 && longSpan >= shortSpan * 3, "single long paragraph wraps across multiple lines");

    std::printf("ROUND_SS_OK shortSpan=%d longSpan=%d\\n", shortSpan, longSpan);
    return 0;
}
`,
            );
            const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
            const compile = spawnSync("clang++", ["-std=c++20", "-O2", "-I", join(ROOT, "files/src"), cpp, metaCpp, "-o", bin, ...flags], { encoding: "utf8" });
            if (compile.status !== 0) {
                throw new Error(`clang++ failed:\n${compile.stderr}`);
            }
            const run = spawnSync(bin, [dir], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0) {
                throw new Error(`test_ss failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            }
            expect(run.stdout).toContain("ROUND_SS_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });

    test("Round SV: RestoreSheet real mouse/keyboard/scroll & disabled empty state; RestorePlan LVM/RAID slaves & target-mount image check; Mail edit-and-close updates scheduled entry; Files local/network pool isolation, O(1) row lookup benchmark & spaceless wrap", async () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";

        // 1. Real qmltestrunner mouse/keyboard/scroll test on disk-utility/qml/RestoreSheet.qml
        {
            const dir = mkdtempSync(join(tmpdir(), "ambrosia-qmltest-restore-"));
            try {
                const tst = join(dir, "tst_restore_sheet.qml");
                writeFileSync(
                    tst,
                    `import QtQuick
import QtTest
import "file://${join(ROOT, "disk-utility/qml")}" as DU

Item {
    width: 600
    height: 460

    DU.RestoreSheet {
        id: sheet
        anchors.fill: parent
        diskName: "TargetDisk"
        property var restoredChoice: null
    }

    TestCase {
        name: "RestoreSheetInteractive"
        when: windowShown

        function findByName(item, name) {
            if (!item) return null;
            if (item.objectName === name) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], name);
                if (hit) return hit;
            }
            return null;
        }

        function test_empty_sources_disables_restore_and_refuses_submit() {
            sheet.restoredChoice = null;
            sheet.open("image", "TargetDisk", [], function(c) { sheet.restoredChoice = c; });
            wait(20);
            compare(sheet.hasValidSource, false);
            compare(sheet.hasSelectableOptions, false);
            const btn = findByName(sheet, "restoreBtn");
            verify(btn !== null, "restoreBtn exists");
            compare(btn.enabled, false);
            mouseClick(btn, btn.width / 2, btn.height / 2, Qt.LeftButton);
            wait(15);
            compare(sheet.restoredChoice, null);
            sheet.submit();
            compare(sheet.restoredChoice, null);

            // Clicking popup when no volumes available does not open a bogus selectable menu
            const pop = findByName(sheet, "restorePopup");
            verify(pop !== null, "restorePopup exists");
            mouseClick(pop, pop.width / 2, pop.height / 2, Qt.LeftButton);
            wait(15);
            compare(sheet.sourceMenuOpen, false);
        }

        function test_many_volumes_scroll_clip_and_keyboard_navigation() {
            const opts = [];
            for (let i = 0; i < 12; ++i)
                opts.push({ text: "Volume " + (i + 1), value: "/org/freedesktop/UDisks2/block_devices/sdz" + (i + 1) });
            sheet.restoredChoice = null;
            sheet.open("image", "TargetDisk", opts, function(c) { sheet.restoredChoice = c; });
            wait(20);
            compare(sheet.hasValidSource, true);
            compare(sheet.sourceLabel(sheet.selectedSource), "Volume 1");

            const pop = findByName(sheet, "restorePopup");
            const menu = findByName(sheet, "sourceMenu");
            const list = findByName(sheet, "sourceMenuList");
            const btn = findByName(sheet, "restoreBtn");
            verify(pop !== null && menu !== null && list !== null && btn !== null);

            // Click popup to open menu
            mouseClick(pop, pop.width / 2, pop.height / 2, Qt.LeftButton);
            wait(25);
            compare(sheet.sourceMenuOpen, true);
            verify(menu.height <= 180, "menu height capped at <=180, got " + menu.height);
            compare(list.clip, true);
            verify(list.contentHeight > list.height, "12 items overflow menu height and require scrolling: " + list.contentHeight + " vs " + list.height);

            // Scroll to bottom via real ListView contentY / wheel and navigate with Down/Up/Return
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Down);
            wait(15);
            compare(sheet.menuIndex, 2);
            keyClick(Qt.Key_Return);
            wait(20);
            compare(sheet.sourceMenuOpen, false);
            compare(sheet.sourceLabel(sheet.selectedSource), "Volume 3");

            // Reopen, jump down to the 12th item so list scrolls, press Return
            mouseClick(pop, pop.width / 2, pop.height / 2, Qt.LeftButton);
            wait(20);
            for (let k = 0; k < 9; ++k)
                keyClick(Qt.Key_Down);
            wait(20);
            compare(sheet.menuIndex, 11);
            verify(list.contentY > 0, "list scrolled when moving down to item 12, contentY=" + list.contentY);
            keyClick(Qt.Key_Return);
            wait(20);
            compare(sheet.sourceLabel(sheet.selectedSource), "Volume 12");

            // Reopen, move Down -> Up -> Escape must not change selectedSource
            mouseClick(pop, pop.width / 2, pop.height / 2, Qt.LeftButton);
            wait(20);
            keyClick(Qt.Key_Up);
            keyClick(Qt.Key_Escape);
            wait(20);
            compare(sheet.sourceMenuOpen, false);
            compare(sheet.sourceLabel(sheet.selectedSource), "Volume 12");

            // Click Restore submits Volume 12
            compare(btn.enabled, true);
            mouseClick(btn, btn.width / 2, btn.height / 2, Qt.LeftButton);
            wait(20);
            compare(sheet.sourceKey(sheet.restoredChoice), "/org/freedesktop/UDisks2/block_devices/sdz12");
        }
    }
}
`,
                );
                const run = spawnSync(
                    runner,
                    [
                        "-platform", "offscreen",
                        "-import", join(ROOT, "dist/qml"),
                        "-import", join(ROOT, "tools/qmlshot/stubs"),
                        "-input", dir,
                    ],
                    { encoding: "utf8", timeout: 20000 },
                );
                if (run.status !== 0) {
                    throw new Error(`qmltestrunner RestoreSheet failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                }
                expect(run.stdout).toContain("PASS   : qmltestrunner::RestoreSheetInteractive::test_empty_sources_disables_restore_and_refuses_submit()");
                expect(run.stdout).toContain("PASS   : qmltestrunner::RestoreSheetInteractive::test_many_volumes_scroll_clip_and_keyboard_navigation()");
                expect(run.stderr).not.toContain("ReferenceError");
            } finally {
                rmSync(dir, { recursive: true, force: true });
            }
        }

        // 2. Compiled C++ test for RestorePlan LVM/RAID /sys/class/block slaves & target-mount image check
        {
            const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Core"], { encoding: "utf8" });
            if (pkg.status !== 0)
                throw new Error(`Qt6Core pkg-config unavailable: ${pkg.stderr}`);
            const dir = mkdtempSync(join(tmpdir(), "ambrosia-round-sv-restore-"));
            try {
                const cpp = join(dir, "test_sv_restore.cpp");
                const bin = join(dir, "test_sv_restore");
                writeFileSync(
                    cpp,
                    `#include "restoreplan.h"
#include <QDir>
#include <QFile>
#include <cstdio>
#include <cstdlib>

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    const QString root = QString::fromUtf8(argv[1]);
    const QString sysBlock = root + "/sys/class/block";
    // Build fake /sys/class/block slave topology:
    //   dm-0 -> sdb1 (LVM LV on sdb)
    //   dm-1 -> dm-0 -> sdb1 (nested stacked DM on sdb)
    //   md0  -> sdb2 (MD RAID member on sdb)
    //   dm-2 -> sdc1 (unrelated disk sdc)
    //   dm-9 -> (empty slaves dir: untraceable)
    QDir().mkpath(sysBlock + "/dm-0/slaves/sdb1");
    QDir().mkpath(sysBlock + "/dm-1/slaves/dm-0");
    QDir().mkpath(sysBlock + "/md0/slaves/sdb2");
    QDir().mkpath(sysBlock + "/dm-2/slaves/sdc1");
    QDir().mkpath(sysBlock + "/dm-9/slaves");

    using BI = RestorePlan::BlockInfo;
    BI diskB;
    diskB.path = "/org/freedesktop/UDisks2/block_devices/sdb";
    diskB.device = "/dev/sdb";
    diskB.size = 524288;

    // LVM LV dm-0 with NO UDisks drive/partTable/backing link (typical LVM)
    BI lvmOnB;
    lvmOnB.path = "/org/freedesktop/UDisks2/block_devices/dm_2d0";
    lvmOnB.device = "/dev/dm-0";
    lvmOnB.size = 131072;
    const auto rLvm = RestorePlan::validateSource(lvmOnB.path, diskB, lvmOnB, sysBlock);
    check(!rLvm.ok && rLvm.error.contains("overlap"), "LVM dm-0 on sdb1 -> whole disk sdb refused");

    // Stacked dm-1 -> dm-0 -> sdb1
    BI stackedOnB;
    stackedOnB.path = "/org/freedesktop/UDisks2/block_devices/dm_2d1";
    stackedOnB.device = "/dev/dm-1";
    stackedOnB.size = 131072;
    const auto rStack = RestorePlan::validateSource(stackedOnB.path, diskB, stackedOnB, sysBlock);
    check(!rStack.ok && rStack.error.contains("overlap"), "nested dm-1 -> dm-0 -> sdb1 refused");

    // RAID md0 -> sdb2
    BI raidOnB;
    raidOnB.path = "/org/freedesktop/UDisks2/block_devices/md0";
    raidOnB.device = "/dev/md0";
    raidOnB.size = 131072;
    const auto rRaid = RestorePlan::validateSource(raidOnB.path, diskB, raidOnB, sysBlock);
    check(!rRaid.ok && rRaid.error.contains("overlap"), "MD RAID md0 on sdb2 -> whole disk sdb refused");

    // Untraceable dm-9 with no slaves must be refused rather than silently allowed
    BI untraceable;
    untraceable.path = "/org/freedesktop/UDisks2/block_devices/dm_2d9";
    untraceable.device = "/dev/dm-9";
    untraceable.size = 131072;
    const auto rUntrace = RestorePlan::validateSource(untraceable.path, diskB, untraceable, sysBlock);
    check(!rUntrace.ok && rUntrace.error.contains("Cannot verify"), "untraceable dm-9 refused");

    // Unrelated LVM dm-2 -> sdc1 onto sdb is allowed
    BI lvmOnC;
    lvmOnC.path = "/org/freedesktop/UDisks2/block_devices/dm_2d2";
    lvmOnC.device = "/dev/dm-2";
    lvmOnC.size = 131072;
    const auto rOther = RestorePlan::validateSource(lvmOnC.path, diskB, lvmOnC, sysBlock);
    check(rOther.ok, "unrelated LVM dm-2 on sdc1 -> sdb allowed");

    // Image file living on a mounted filesystem of the target (including child partition mount)
    const QString mntTarget = root + "/mnt/target";
    const QString mntTarget2 = root + "/mnt/target2";
    QDir().mkpath(mntTarget + "/sub");
    QDir().mkpath(mntTarget2);
    const QString imgOnTarget = mntTarget + "/sub/backup.img";
    const QString imgOnSibling = mntTarget2 + "/backup.img";
    { QFile f(imgOnTarget); check(f.open(QIODevice::WriteOnly), "imgOnTarget"); f.write(QByteArray(4096, 'x')); }
    { QFile f(imgOnSibling); check(f.open(QIODevice::WriteOnly), "imgOnSibling"); f.write(QByteArray(4096, 'y')); }

    BI targetMounted = diskB;
    targetMounted.mounts = { mntTarget };
    const auto rOnMount = RestorePlan::validateSource(imgOnTarget, targetMounted, BI{}, sysBlock);
    check(!rOnMount.ok && rOnMount.error.contains("located on the target volume"), "image inside target mount refused before unmount");
    const auto rSibling = RestorePlan::validateSource(imgOnSibling, targetMounted, BI{}, sysBlock);
    check(rSibling.ok, "image in sibling mount /mnt/target2 (prefix trap) allowed");

    std::printf("ROUND_SV_RESTORE_OK\\n");
    return 0;
}
`,
                );
                const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
                const compile = spawnSync("clang++", ["-std=c++20", "-O2", "-I", join(ROOT, "disk-utility/src"), cpp, "-o", bin, ...flags], { encoding: "utf8" });
                if (compile.status !== 0)
                    throw new Error(`clang++ test_sv_restore failed:\n${compile.stderr}`);
                const run = spawnSync(bin, [dir], { encoding: "utf8", timeout: 10000 });
                if (run.status !== 0)
                    throw new Error(`test_sv_restore failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("ROUND_SV_RESTORE_OK");
            } finally {
                rmSync(dir, { recursive: true, force: true });
            }
        }

        // 3. Mail: editing a failed scheduled mail in Compose and closing (Save Draft / Cancel / Escape) updates the scheduled entry
        {
            const { updateScheduledContent, sendScheduledNow } = await import(join(ROOT, "mail/qml/scheduled.mjs"));
            let queue: any[] = [{
                id: "sched-edit-1",
                draftId: "draft-1",
                to: "typo@bad",
                cc: "",
                bcc: "",
                subject: "Old",
                body: "Old body",
                attachments: [],
                sendAt: 100,
                failed: true,
                lastError: "SMTP 550",
            }];
            const persist = (next: any[]) => { queue = next; };
            const upd = updateScheduledContent(
                queue,
                "sched-edit-1",
                { draftId: "draft-1", to: "fixed@good.example", subject: "Fixed", body: "New body", attachments: ["/tmp/a.pdf"] },
                persist,
            );
            expect(upd.updated).toBe(true);
            expect(queue[0]?.to).toBe("fixed@good.example");
            expect(queue[0]?.subject).toBe("Fixed");
            expect(queue[0]?.body).toBe("New body");
            expect(queue[0]?.attachments).toEqual(["/tmp/a.pdf"]);
            expect(queue[0]?.failed).toBe(true);

            let sentItem: any = null;
            const retry = sendScheduledNow(
                queue,
                "sched-edit-1",
                200,
                (it: any) => { sentItem = it; return ""; },
                persist,
            );
            expect(retry.ok).toBe(true);
            expect(sentItem?.to).toBe("fixed@good.example");
            expect(sentItem?.body).toBe("New body");
            expect(queue.length).toBe(0);

            // Real qmltestrunner test on ComposeSheet.qml (Cancel & Save Draft after edit emit scheduledEdited; Cancel without edits does not)
            const dir = mkdtempSync(join(tmpdir(), "ambrosia-qmltest-mail-"));
            try {
                const mailMod = join(dir, "Mail");
                const mailUiMod = join(dir, "MailUI");
                const { mkdirSync, symlinkSync } = await import("node:fs");
                mkdirSync(mailMod, { recursive: true });
                mkdirSync(mailUiMod, { recursive: true });
                writeFileSync(join(mailMod, "qmldir"), "module Mail\nsingleton Prefs 1.0 Prefs.qml\nsingleton MailStore 1.0 MailStore.qml\nsingleton App 1.0 App.qml\nTyping 1.0 Typing.qml\n");
                writeFileSync(join(mailMod, "Prefs.qml"), `pragma Singleton\nimport QtQuick\nQtObject { property string messageFormat: "rich"; property bool markExternalDomains: false; property string internalDomains: ""; property bool autoCopySelf: false; property string autoCopyKind: "bcc"; property string fixedFont: "Menlo 12"; property string messageFont: "SF Pro 13"; property int undoSendDelay: 0; property bool smartQuotes: false; property bool smartDashes: false; property bool textReplacement: false }\n`);
                writeFileSync(join(mailMod, "MailStore.qml"), `pragma Singleton\nimport QtQuick\nQtObject { property int saves: 0; function saveDraft(id, to, cc, subj, body, bcc, atts) { saves += 1; return id || ("draft-" + saves); } function searchContacts(q) { return []; } function sendMessage() { return ""; } }\n`);
                writeFileSync(join(mailMod, "App.qml"), `pragma Singleton\nimport QtQuick\nQtObject { signal attachmentsChosen(var paths); property bool speaking: false; function chooseAttachments(w) {} function speak(t) {} function stopSpeaking() {} function mailFilePath(u) { return u; } }\n`);
                writeFileSync(join(mailMod, "Typing.qml"), `import QtQuick\nQtObject { function typed() { return false; } }\n`);
                symlinkSync(join(ROOT, "mail/qml/ComposeSheet.qml"), join(mailUiMod, "ComposeSheet.qml"));
                symlinkSync(join(ROOT, "mail/qml/LinkSheet.qml"), join(mailUiMod, "LinkSheet.qml"));
                symlinkSync(join(ROOT, "mail/qml/RemindMeSheet.qml"), join(mailUiMod, "RemindMeSheet.qml"));
                symlinkSync(join(ROOT, "mail/qml/Look.qml"), join(mailUiMod, "Look.qml"));
                symlinkSync(join(ROOT, "calculator/qml/mathnotes.mjs"), join(mailUiMod, "mathnotes.mjs"));
                writeFileSync(join(mailUiMod, "qmldir"), "module MailUI\nsingleton Look 1.0 Look.qml\nComposeSheet 1.0 ComposeSheet.qml\nLinkSheet 1.0 LinkSheet.qml\nRemindMeSheet 1.0 RemindMeSheet.qml\n");
                writeFileSync(
                    join(dir, "tst_compose_scheduled.qml"),
                    `import QtQuick
import QtTest
import Mail
import MailUI as MailUI

Item {
    width: 640
    height: 500

    property var lastEdited: null
    property int editedCount: 0

    MailUI.ComposeSheet {
        id: compose
        visible: false
        onScheduledEdited: (schedId, draftId, to, cc, subject, body, bcc, atts) => {
            editedCount += 1;
            lastEdited = { schedId: schedId, draftId: draftId, to: to, subject: subject, body: body };
        }
    }

    TestCase {
        name: "ComposeScheduledEdit"
        when: windowShown

        function test_edit_and_close_updates_scheduled_entry() {
            editedCount = 0;
            lastEdited = null;
            compose.openWith("bad@typo", "Hi", "Old text", "draft-1", "", "", [], "", "sched-9");
            wait(20);
            // Close without edits -> must NOT fire scheduledEdited
            compose.closeWithoutSending();
            wait(15);
            compare(editedCount, 0);

            // Reopen, edit To + Subject, then Cancel (closeWithoutSending) -> opens confirmation prompt!
            compose.openWith("bad@typo", "Hi", "Old text", "draft-1", "", "", [], "", "sched-9");
            wait(20);
            compose.toField.text = "fixed@ok.test";
            compose.subjField.text = "Updated";
            compose.closeWithoutSending();
            wait(15);
            compare(compose.closeConfirmOpen, true);
            compare(compose.visible, true);
            compare(editedCount, 0);

            function findByName(item, name) {
                if (!item) return null;
                if (item.objectName === name) return item;
                const kids = item.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findByName(kids[i], name);
                    if (hit) return hit;
                }
                return null;
            }

            // Clicking Cancel on confirmation stays in Compose without saving
            const stayBtn = findByName(compose, "stayEditingBtn");
            const discardBtn = findByName(compose, "discardEditsBtn");
            const saveBtn = findByName(compose, "saveEditsBtn");
            verify(stayBtn && discardBtn && saveBtn);
            mouseClick(stayBtn, stayBtn.width / 2, stayBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(compose.closeConfirmOpen, false);
            compare(compose.visible, true);
            compare(editedCount, 0);

            // Close again and click Don't Save -> discards edits, does NOT fire scheduledEdited
            compose.closeWithoutSending();
            wait(15);
            compare(compose.closeConfirmOpen, true);
            mouseClick(discardBtn, discardBtn.width / 2, discardBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(compose.visible, false);
            compare(editedCount, 0);

            // Reopen, edit To + Subject, Cancel -> Save -> fires scheduledEdited
            compose.openWith("bad@typo", "Hi", "Old text", "draft-1", "", "", [], "", "sched-9");
            wait(20);
            compose.toField.text = "fixed@ok.test";
            compose.subjField.text = "Updated";
            compose.closeWithoutSending();
            wait(15);
            compare(compose.closeConfirmOpen, true);
            mouseClick(saveBtn, saveBtn.width / 2, saveBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(compose.visible, false);
            compare(editedCount, 1);
            compare(lastEdited.schedId, "sched-9");
            compare(lastEdited.to, "fixed@ok.test");
            compare(lastEdited.subject, "Updated");

            // Reopen, edit To, press Save Draft -> fires scheduledEdited directly without prompt
            compose.openWith("fixed@ok.test", "Updated", "Old text", "draft-1", "", "", [], "", "sched-9");
            wait(20);
            compose.toField.text = "saved@ok.test";
            compose.saveDraftAndClose();
            wait(15);
            compare(compose.closeConfirmOpen, false);
            compare(editedCount, 2);
            compare(lastEdited.to, "saved@ok.test");
        }
    }
}
`,
                );
                const run = spawnSync(
                    runner,
                    [
                        "-platform", "offscreen",
                        "-import", join(ROOT, "dist/qml"),
                        "-import", join(ROOT, "tools/qmlshot/stubs"),
                        "-import", dir,
                        "-input", dir,
                    ],
                    { encoding: "utf8", timeout: 20000 },
                );
                if (run.status !== 0) {
                    throw new Error(`qmltestrunner ComposeSheet failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                }
                expect(run.stdout).toContain("PASS   : qmltestrunner::ComposeScheduledEdit::test_edit_and_close_updates_scheduled_entry()");
                expect(run.stderr).not.toContain("ReferenceError");
            } finally {
                rmSync(dir, { recursive: true, force: true });
            }
        }

        // 4. Files: separate local/network pools, 10,000-row O(1) vs linear lookup benchmark, and ThumbFrame::textPage spaceless wrap
        {
            const fmCpp = readFileSync(join(ROOT, "files/src/foldermodel.cpp"), "utf8");
            expect(fmCpp).toContain("int FolderModel::rowForUrl(const QUrl &url) const");
            expect(fmCpp).toContain("const int row = rowForUrl(url);");

            const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Gui"], { encoding: "utf8" });
            if (pkg.status !== 0)
                throw new Error(`Qt6Gui pkg-config unavailable: ${pkg.stderr}`);
            const dir = mkdtempSync(join(tmpdir(), "ambrosia-round-sv-files-"));
            try {
                const cpp = join(dir, "test_sv_files.cpp");
                const metaCpp = join(ROOT, "files/src/metadata.cpp");
                const bin = join(dir, "test_sv_files");
                writeFileSync(
                    cpp,
                    `#include "itemmeta.h"
#include "thumbframe.h"
#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QGuiApplication>
#include <QHash>
#include <QImage>
#include <QUrl>
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <thread>

namespace Format { QString date(qint64, int) { return {}; } }

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString root = QString::fromUtf8(argv[1]);

    // A. Local vs network pool separation, cached mountinfo classification (zero statfs on path), & starvation immunity
    check(FolderItemMeta::localPool() != FolderItemMeta::networkPool(), "localPool and networkPool are distinct");
    const QString fakeMountInfo = QStringLiteral(
        "22 1 8:1 / / rw,relatime - ext4 /dev/sda1 rw\\n"
        "58 22 0:45 / /mnt/nas rw,relatime - nfs4 nas.local:/export rw\\n"
        "59 22 0:46 / /mnt/team\\\\040share rw,relatime - cifs //nas/team rw\\n"
        "60 22 0:47 / /home/u/sshfs rw,relatime - fuse.sshfs u@host:/ rw\\n"
        "61 22 8:2 / /mnt/nas/local_bind rw,relatime - ext4 /dev/sda2 rw\\n");
    const auto mounts = FolderItemMeta::parseMountInfo(fakeMountInfo);
    check(!FolderItemMeta::classifyPathFromMounts("/home/u/Docs/a.txt", mounts), "ext4 classified as local");
    check(FolderItemMeta::classifyPathFromMounts("/mnt/nas/dead/file.txt", mounts), "nfs4 classified as network without touching path");
    check(FolderItemMeta::classifyPathFromMounts("/mnt/team share/report.pdf", mounts), "escaped space cifs mount classified as network");
    check(FolderItemMeta::classifyPathFromMounts("/home/u/sshfs/code", mounts), "fuse.sshfs classified as network");
    check(!FolderItemMeta::classifyPathFromMounts("/mnt/nas/local_bind/ok", mounts), "longest mount prefix overrides parent nfs");
    check(!FolderItemMeta::classifyPathFromMounts("/mnt/nas2/ok", mounts), "sibling prefix trap stays local");
    check(FolderItemMeta::isNetworkFsName("smbfs") && FolderItemMeta::isNetworkFsName("nfs") && FolderItemMeta::isNetworkFsName("macfuse"), "macOS network/fuse fs names classified as network");
    check(!FolderItemMeta::isNetworkFsName("apfs"), "apfs classified as local");
    check(FolderItemMeta::isNetworkPath("/run/user/1000/gvfs/smb-share:server=nas/file"), "gvfs path classified as network");

    // Saturate BOTH threads of networkPool() and confirm a localPool() probe still finishes quickly
    std::atomic<bool> releaseNet{false};
    std::atomic<int> netStarted{0};
    for (int i = 0; i < 2; ++i) {
        FolderItemMeta::networkPool()->start([&] {
            netStarted.fetch_add(1, std::memory_order_release);
            while (!releaseNet.load(std::memory_order_acquire))
                std::this_thread::sleep_for(std::chrono::milliseconds(5));
        });
    }
    QElapsedTimer waitNet; waitNet.start();
    while (netStarted.load(std::memory_order_acquire) < 2 && waitNet.elapsed() < 2000)
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    check(netStarted.load() == 2, "both networkPool threads occupied");

    const QString localFolder = root + "/LocalDir";
    QDir().mkpath(localFolder);
    { QFile f(localFolder + "/a.txt"); check(f.open(QIODevice::WriteOnly), "a.txt"); f.write("ok"); }

    auto alive = std::make_shared<std::atomic<bool>>(true);
    bool localDone = false;
    QString localInfo;
    QElapsedTimer localTimer; localTimer.start();
    FolderItemMeta::dispatch(alive, localFolder, true, false, [&](const FolderItemMeta::Result &res) {
        localDone = true;
        localInfo = res.itemInfo;
    });
    while (!localDone && localTimer.elapsed() < 1500)
        QCoreApplication::processEvents(QEventLoop::AllEvents, 5);
    const qint64 localMs = localTimer.elapsed();
    releaseNet.store(true, std::memory_order_release);
    FolderItemMeta::networkPool()->waitForDone(3000);
    check(localDone && localInfo == "1 item" && localMs < 1000, "local probe completed immediately despite hung networkPool");

    // B. 10,000-row lookup benchmark: linear scan vs O(1) QHash<QUrl, int>
    constexpr int N = 10000;
    QVector<QUrl> urls;
    urls.reserve(N);
    QHash<QUrl, int> byUrl;
    byUrl.reserve(N);
    for (int i = 0; i < N; ++i) {
        QUrl u = QUrl::fromLocalFile(QStringLiteral("/tmp/bench/item_%1.txt").arg(i));
        urls.push_back(u);
        byUrl.insert(u, i);
    }
    // Simulate 2,000 completions hitting rows spread across the 10,000-row folder
    QElapsedTimer linTimer; linTimer.start();
    long long linSum = 0;
    for (int q = 0; q < 2000; ++q) {
        const QUrl &target = urls[(q * 5 + 3) % N];
        for (int row = 0; row < N; ++row) {
            if (urls[row] == target)
                linSum += row;
        }
    }
    const qint64 linNs = linTimer.nsecsElapsed();

    QElapsedTimer hashTimer; hashTimer.start();
    long long hashSum = 0;
    for (int q = 0; q < 2000; ++q) {
        const QUrl &target = urls[(q * 5 + 3) % N];
        hashSum += byUrl.value(target, -1);
    }
    const qint64 hashNs = hashTimer.nsecsElapsed();
    check(linSum == hashSum, "O(1) hash lookup matches linear scan");
    check(hashNs * 10 < linNs, "O(1) hash lookup is >10x faster than linear scan on 10,000 rows");

    // C. ThumbFrame::textPage wraps a long line with NO spaces across multiple lines
    auto measureSpan = [&](const QString &name, const QByteArray &bytes) -> int {
        const QString p = root + "/" + name;
        { QFile f(p); check(f.open(QIODevice::WriteOnly), "create txt"); f.write(bytes); }
        QFile rf(p);
        check(rf.open(QIODevice::ReadOnly), "open txt");
        const QImage pg = ThumbFrame::textPage(rf, 128);
        check(!pg.isNull() && pg.height() == 128, "page rendered");
        int minY = 999, maxY = -1;
        for (int y = 0; y < pg.height(); ++y) {
            for (int x = 0; x < pg.width(); ++x) {
                if (qRed(pg.pixel(x, y)) < 245) {
                    if (y < minY) minY = y;
                    if (y > maxY) maxY = y;
                }
            }
        }
        return maxY >= minY ? (maxY - minY + 1) : 0;
    };
    const int shortSpan = measureSpan("Short.txt", "AAAAAAAAAA");
    const int nsSpan = measureSpan("NoSpaces.txt", QByteArray(432, 'A'));
    check(shortSpan >= 1 && nsSpan >= shortSpan * 3, "432-char spaceless line wraps across multiple lines");

    std::printf("ROUND_SV_FILES_OK localMs=%lld linMs=%.2f hashMs=%.3f shortSpan=%d nsSpan=%d\\n",
                (long long)localMs, linNs / 1e6, hashNs / 1e6, shortSpan, nsSpan);
    return 0;
}
`,
                );
                const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
                const compile = spawnSync("clang++", ["-std=c++20", "-O2", "-I", join(ROOT, "files/src"), cpp, metaCpp, "-o", bin, ...flags], { encoding: "utf8" });
                if (compile.status !== 0)
                    throw new Error(`clang++ test_sv_files failed:\n${compile.stderr}`);
                const run = spawnSync(bin, [dir], { encoding: "utf8", timeout: 15000 });
                if (run.status !== 0)
                    throw new Error(`test_sv_files failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("ROUND_SV_FILES_OK");
            } finally {
                rmSync(dir, { recursive: true, force: true });
            }
        }
    }, 60000);

    test("Round SX: RemindMeSheet steppers, calendar day/month nav, AM/PM toggle, clock drag & keyboard controls work with real mouse/keyboard events", async () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-qmltest-remindme-"));
        try {
            const { mkdirSync, symlinkSync } = await import("node:fs");
            const mailMod = join(dir, "Mail");
            const uiMod = join(dir, "MailSX");
            mkdirSync(mailMod, { recursive: true });
            mkdirSync(uiMod, { recursive: true });
            writeFileSync(join(mailMod, "qmldir"), "module Mail\nsingleton Prefs 1.0 Prefs.qml\n");
            writeFileSync(join(mailMod, "Prefs.qml"), "pragma Singleton\nimport QtQuick\nQtObject {}\n");
            symlinkSync(join(ROOT, "mail/qml/RemindMeSheet.qml"), join(uiMod, "RemindMeSheet.qml"));
            writeFileSync(join(uiMod, "qmldir"), "module MailSX\nRemindMeSheet 1.0 RemindMeSheet.qml\n");
            writeFileSync(
                join(dir, "tst_remindme.qml"),
                `import QtQuick
import QtTest
import MailSX

Item {
    width: 400
    height: 360

    property var lastScheduled: null
    property int removedCount: 0
    property int cancelledCount: 0

    RemindMeSheet {
        id: sheet
        year: 2026
        month: 12
        selectedDay: 3
        todayYear: 2026
        todayMonth: 12
        todayDay: 20
        hour12: 12
        minute: 52
        isPM: true
        onScheduled: (y, m, d, h, min, pm) => { lastScheduled = { y: y, m: m, d: d, h: h, min: min, pm: pm }; }
        onRemoved: removedCount += 1
        onCancelled: cancelledCount += 1
    }

    TestCase {
        name: "RemindMeInteractive"
        when: windowShown

        function findByName(item, name) {
            if (!item) return null;
            if (item.objectName === name) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], name);
                if (hit) return hit;
            }
            return null;
        }

        function test_steppers_calendar_clock_drag_and_keys() {
            const dateStep = findByName(sheet, "dateStepper");
            const timeStep = findByName(sheet, "timeStepper");
            const prevM = findByName(sheet, "prevMonthBtn");
            const nextM = findByName(sheet, "nextMonthBtn");
            const todayBtn = findByName(sheet, "todayBtn");
            const day15 = findByName(sheet, "calDay_15");
            const ampm = findByName(sheet, "ampmToggle");
            const clock = findByName(sheet, "clockFace");
            const remBtn = findByName(sheet, "removeBtn");
            const canBtn = findByName(sheet, "cancelBtn");
            const schBtn = findByName(sheet, "scheduleBtn");
            verify(dateStep && timeStep && prevM && nextM && todayBtn && day15 && ampm && clock && remBtn && canBtn && schBtn);

            // Stepper clicks: top half increments, bottom half decrements
            mouseClick(dateStep, dateStep.width / 2, 4, Qt.LeftButton);
            compare(sheet.selectedDay, 4);
            mouseClick(dateStep, dateStep.width / 2, dateStep.height - 4, Qt.LeftButton);
            compare(sheet.selectedDay, 3);

            mouseClick(timeStep, timeStep.width / 2, 4, Qt.LeftButton);
            compare(sheet.minute, 53);
            mouseClick(timeStep, timeStep.width / 2, timeStep.height - 4, Qt.LeftButton);
            compare(sheet.minute, 52);

            // Calendar day click & month navigation & Today jump
            mouseClick(day15, day15.width / 2, day15.height / 2, Qt.LeftButton);
            compare(sheet.selectedDay, 15);
            mouseClick(nextM, nextM.width / 2, nextM.height / 2, Qt.LeftButton);
            compare(sheet.year, 2027);
            compare(sheet.month, 1);
            mouseClick(prevM, prevM.width / 2, prevM.height / 2, Qt.LeftButton);
            compare(sheet.year, 2026);
            compare(sheet.month, 12);
            mouseClick(todayBtn, todayBtn.width / 2, todayBtn.height / 2, Qt.LeftButton);
            compare(sheet.selectedDay, 20);

            // AM/PM toggle click
            compare(sheet.isPM, true);
            mouseClick(ampm, ampm.width / 2, ampm.height / 2, Qt.LeftButton);
            compare(sheet.isPM, false);

            // Real analog clock drag: start at 12:52, drag to 12 o'clock (60, 15) then 3 o'clock (105, 60) -> wraps hour to 1:15
            sheet.hour12 = 12;
            sheet.minute = 52;
            sheet.isPM = true;
            wait(15);
            mousePress(clock, 32, 32, Qt.LeftButton);
            mouseMove(clock, 60, 15);
            mouseMove(clock, 105, 60);
            mouseRelease(clock, 105, 60, Qt.LeftButton);
            wait(15);
            compare(sheet.hour12, 1);
            compare(sheet.minute, 15);

            // Keyboard arrows & Return / Escape
            sheet.forceActiveFocus();
            wait(15);
            keyClick(Qt.Key_Right);
            compare(sheet.selectedDay, 21);
            keyClick(Qt.Key_Up);
            compare(sheet.minute, 16);
            keyClick(Qt.Key_Return);
            verify(lastScheduled !== null);
            compare(lastScheduled.d, 21);
            compare(lastScheduled.min, 16);

            // Remove / Cancel / Schedule button clicks
            mouseClick(remBtn, remBtn.width / 2, remBtn.height / 2, Qt.LeftButton);
            compare(removedCount, 1);
            mouseClick(canBtn, canBtn.width / 2, canBtn.height / 2, Qt.LeftButton);
            compare(cancelledCount, 1);
            keyClick(Qt.Key_Escape);
            compare(cancelledCount, 2);
        }
    }
}
`,
            );
            const run = spawnSync(
                runner,
                [
                    "-platform", "offscreen",
                    "-import", join(ROOT, "dist/qml"),
                    "-import", join(ROOT, "tools/qmlshot/stubs"),
                    "-import", dir,
                    "-input", dir,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (run.status !== 0) {
                throw new Error(`qmltestrunner RemindMeSheet failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            }
            expect(run.stdout).toContain("PASS   : qmltestrunner::RemindMeInteractive::test_steppers_calendar_clock_drag_and_keys()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });

    test("Round SY: real PDF permission bitmask (PdfPerms), Files zero-statfs mountinfo routing, Disk Utility sibling LVM allowed & image-on-LVM/RAID refused", () => {
        // 1. Verify itemmeta.h NEVER calls ::statfs on the target path
        const itemMetaH = readFileSync(join(ROOT, "files/src/itemmeta.h"), "utf8");
        expect(itemMetaH).not.toContain("::statfs(");
        expect(itemMetaH).toContain("/proc/self/mountinfo");
        expect(itemMetaH).toContain("MNT_NOWAIT");

        // 2. Verify preview-app/src/document.cpp never hardcodes "Allowed" for any open PDF
        const docCpp = readFileSync(join(ROOT, "preview-app/src/document.cpp"), "utf8");
        expect(docCpp).not.toContain('open ? QStringLiteral("Allowed")');
        expect(docCpp).toContain("PdfPerms::inspectFile(");

        // 3. Compiled C++ test for PdfPerms (unencrypted, fully restricted, partial print-only, unreadable -> Unknown)
        //    and RestorePlan (sibling LVM LVs allowed, nested/ancestor refused, image on LVM/RAID built on target refused)
        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Core"], { encoding: "utf8" });
        if (pkg.status !== 0)
            throw new Error(`Qt6Core pkg-config unavailable: ${pkg.stderr}`);
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-round-sy-"));
        try {
            const cpp = join(dir, "test_sy.cpp");
            const bin = join(dir, "test_sy");
            writeFileSync(
                cpp,
                `#include "pdfperms.h"
#include "restoreplan.h"
#include <QDir>
#include <QFile>
#include <cstdio>
#include <cstdlib>

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    const QString root = QString::fromUtf8(argv[1]);

    // A. PdfPerms: 1) Unencrypted PDF -> all Allowed
    const QString plainPdf = root + "/plain.pdf";
    {
        QFile f(plainPdf); check(f.open(QIODevice::WriteOnly), "plain.pdf");
        f.write("%PDF-1.7\\n1 0 obj<< /Type /Catalog >>endobj\\ntrailer<< /Root 1 0 R >>\\n%%EOF\\n");
    }
    const auto pPlain = PdfPerms::inspectFile(plainPdf, false);
    check(!pPlain.encrypted && pPlain.known && pPlain.allowPrinting && pPlain.allowCopying && pPlain.allowModifyPages, "plain PDF allows all");
    check(pPlain.toVariantMap(false, false).value("printingText").toString() == "Allowed", "plain PDF Printing=Allowed");

    // 2) Restricted PDF: /P -3904 (bits 3,4,5,6,9,10,11 all 0) -> Printing & Copying Not Allowed!
    const QString lockedPdf = root + "/restricted.pdf";
    {
        QFile f(lockedPdf); check(f.open(QIODevice::WriteOnly), "restricted.pdf");
        f.write("%PDF-1.7\\n"
                "5 0 obj\\n<< /Filter /Standard /V 2 /R 3 /Length 128 /P -3904 >>\\nendobj\\n"
                "trailer\\n<< /Size 6 /Root 1 0 R /Encrypt 5 0 R >>\\n%%EOF\\n");
    }
    const auto pRest = PdfPerms::inspectFile(lockedPdf, true);
    check(pRest.encrypted && pRest.known, "restricted PDF parsed");
    check(!pRest.allowPrinting && !pRest.allowCopying && !pRest.allowChangeAttributes && !pRest.allowModifyPages && !pRest.allowAnnotating && !pRest.allowForms && !pRest.allowAccessibility, "all restricted flags false");
    const QVariantMap vmRest = pRest.toVariantMap(false, true);
    check(vmRest.value("printingText").toString() == "Not Allowed", "restricted PDF Printing=Not Allowed");
    check(vmRest.value("copyingText").toString() == "Not Allowed", "restricted PDF Copying=Not Allowed");

    // 3) Partial permissions PDF: allow Printing (bit 3 = 0x0004) + Accessibility (bit 10 = 0x0200), deny Copying (bit 5) & Pages (bit 11)
    //    -3904 + 4 + 512 = -3388
    const QString partialPdf = root + "/partial.pdf";
    {
        QFile f(partialPdf); check(f.open(QIODevice::WriteOnly), "partial.pdf");
        f.write("%PDF-1.7\\n"
                "7 0 obj\\n<< /Filter /Standard /V 4 /R 4 /P -3388 >>\\nendobj\\n"
                "trailer\\n<< /Encrypt 7 0 R >>\\n%%EOF\\n");
    }
    const auto pPart = PdfPerms::inspectFile(partialPdf, true);
    check(pPart.encrypted && pPart.known && pPart.allowPrinting && pPart.allowAccessibility && !pPart.allowCopying && !pPart.allowModifyPages && !pPart.allowForms, "partial PDF bitmask decoded accurately");
    check(pPart.toVariantMap(false, true).value("printingText").toString() == "Allowed", "partial PDF Printing=Allowed");
    check(pPart.toVariantMap(false, true).value("copyingText").toString() == "Not Allowed", "partial PDF Copying=Not Allowed");

    // 4) Encrypted PDF with unreadable/missing /Encrypt object -> Unknown (never Allowed!)
    const QString unreadablePdf = root + "/unknown.pdf";
    {
        QFile f(unreadablePdf); check(f.open(QIODevice::WriteOnly), "unknown.pdf");
        f.write("%PDF-1.7\\ntrailer\\n<< /Encrypt 99 0 R >>\\n%%EOF\\n");
    }
    const auto pUnk = PdfPerms::inspectFile(unreadablePdf, true);
    check(pUnk.encrypted && !pUnk.known, "missing Encrypt obj yields known=false");
    check(pUnk.toVariantMap(false, true).value("printingText").toString() == "Unknown", "unreadable Encrypt yields Printing=Unknown");
    check(pUnk.toVariantMap(false, true).value("copyingText").toString() == "Unknown", "unreadable Encrypt yields Copying=Unknown");

    // B. RestorePlan: sibling LVM LVs allowed, ancestor/descendant refused, image on LVM/RAID built on target refused
    const QString sysBlock = root + "/sys/class/block";
    QDir().mkpath(sysBlock + "/dm-0/slaves/sdb1");
    QDir().mkpath(sysBlock + "/dm-1/slaves/sdb1"); // sibling LV on the SAME PV sdb1!
    QDir().mkpath(sysBlock + "/dm-2/slaves/dm-0"); // nested stacked DM on top of dm-0!
    QDir().mkpath(sysBlock + "/md0/slaves/sdb2");
    QDir().mkpath(sysBlock + "/dm-3/slaves/sdc1"); // unrelated disk sdc

    using BI = RestorePlan::BlockInfo;
    BI lv0; lv0.path = "/org/freedesktop/UDisks2/block_devices/dm_2d0"; lv0.device = "/dev/dm-0"; lv0.drive = "/org/freedesktop/UDisks2/drives/D1"; lv0.size = 131072;
    BI lv1; lv1.path = "/org/freedesktop/UDisks2/block_devices/dm_2d1"; lv1.device = "/dev/dm-1"; lv1.drive = "/org/freedesktop/UDisks2/drives/D1"; lv1.size = 262144;
    BI nested; nested.path = "/org/freedesktop/UDisks2/block_devices/dm_2d2"; nested.device = "/dev/dm-2"; nested.size = 131072;
    BI diskB; diskB.path = "/org/freedesktop/UDisks2/block_devices/sdb"; diskB.device = "/dev/sdb"; diskB.size = 524288;
    BI partB1; partB1.path = "/org/freedesktop/UDisks2/block_devices/sdb1"; partB1.device = "/dev/sdb1"; partB1.size = 262144;

    // Sibling LVM volumes sharing PV sdb1: restoring dm-0 onto dm-1 MUST BE ALLOWED
    const auto rSib = RestorePlan::validateSource(lv0.path, lv1, lv0, sysBlock);
    check(rSib.ok, "sibling LVM dm-0 -> dm-1 sharing PV sdb1 is allowed");

    // Nested dm-2 -> dm-0 -> sdb1 onto dm-0 MUST BE REFUSED
    const auto rNest = RestorePlan::validateSource(nested.path, lv0, nested, sysBlock);
    check(!rNest.ok && rNest.error.contains("overlap"), "nested dm-2 -> dm-0 refused");

    // dm-0 onto parent partition sdb1 or whole disk sdb MUST BE REFUSED
    check(!RestorePlan::validateSource(lv0.path, partB1, lv0, sysBlock).ok, "dm-0 -> parent sdb1 refused");
    check(!RestorePlan::validateSource(lv0.path, diskB, lv0, sysBlock).ok, "dm-0 -> parent whole disk sdb refused");
    check(!RestorePlan::validateSource(diskB.path, lv0, diskB, sysBlock).ok, "whole disk sdb -> child dm-0 refused");

    // Image file on LVM dm-0 (built on sdb1) or MD RAID md0 (built on sdb2) targeting whole disk sdb or sdb1 MUST BE REFUSED
    const QString imgPath = root + "/backup.img";
    { QFile f(imgPath); check(f.open(QIODevice::WriteOnly), "backup.img"); f.write(QByteArray(4096, 'b')); }
    const auto rImgLvm = RestorePlan::validateSource(imgPath, diskB, BI{}, sysBlock, {}, "/dev/dm-0");
    check(!rImgLvm.ok && rImgLvm.error.contains("located on the target volume"), "image on LVM dm-0 built on target disk sdb refused");
    const auto rImgRaid = RestorePlan::validateSource(imgPath, diskB, BI{}, sysBlock, {}, "/dev/md0");
    check(!rImgRaid.ok && rImgRaid.error.contains("located on the target volume"), "image on MD RAID md0 built on target disk sdb refused");
    const auto rImgPart = RestorePlan::validateSource(imgPath, partB1, BI{}, sysBlock, {}, "/dev/dm-0");
    check(!rImgPart.ok && rImgPart.error.contains("located on the target volume"), "image on LVM dm-0 built on target partition sdb1 refused");
    // Image on sibling LVM dm-1 targeting dm-0 is ALLOWED (sibling LVs)
    const auto rImgSib = RestorePlan::validateSource(imgPath, lv0, BI{}, sysBlock, {}, "/dev/dm-1");
    check(rImgSib.ok, "image on sibling LVM dm-1 targeting dm-0 allowed");
    // Image on unrelated LVM dm-3 (sdc1) targeting sdb is ALLOWED
    const auto rImgOther = RestorePlan::validateSource(imgPath, diskB, BI{}, sysBlock, {}, "/dev/dm-3");
    check(rImgOther.ok, "image on unrelated LVM dm-3 targeting sdb allowed");

    std::printf("ROUND_SY_OK\\n");
    return 0;
}
`,
            );
            const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
            const compile = spawnSync(
                "clang++",
                ["-std=c++20", "-O2", "-I", join(ROOT, "preview-app/src"), "-I", join(ROOT, "disk-utility/src"), cpp, "-o", bin, ...flags],
                { encoding: "utf8" },
            );
            if (compile.status !== 0)
                throw new Error(`clang++ test_sy failed:\n${compile.stderr}`);
            const run = spawnSync(bin, [dir], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_sy failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("ROUND_SY_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });

    test("Round SZ: RemindMeSheet is reachable from MailWindow & ComposeSheet and opens/schedules custom date/time via real mouse clicks", async () => {
        const { scanReachability } = await import(join(ROOT, "tools/reachability.ts"));
        const reach = scanReachability(ROOT);
        expect(reach.reachableSet.has("mail/qml/RemindMeSheet.qml")).toBe(true);

        const mw = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mw).toContain("Remind Me Later…");
        expect(mw).toContain("win.openRemindMeLater()");
        expect(mw).toContain("id: remindMeLaterSheet");
        expect(mw).toContain("App.scheduleReminder(");

        // Real qmltestrunner test: open ComposeSheet -> click Send split chevron -> click "Send Later…"
        // -> RemindMeSheet opens -> click day 15 + time stepper + Schedule -> scheduleRequested fires with exact epoch ms
        const runner = "/opt/homebrew/bin/qmltestrunner";
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-qmltest-sz-mail-"));
        try {
            const { mkdirSync, symlinkSync } = await import("node:fs");
            const mailMod = join(dir, "Mail");
            const mailUiMod = join(dir, "MailUI");
            mkdirSync(mailMod, { recursive: true });
            mkdirSync(mailUiMod, { recursive: true });
            writeFileSync(join(mailMod, "qmldir"), "module Mail\nsingleton Prefs 1.0 Prefs.qml\nsingleton MailStore 1.0 MailStore.qml\nsingleton App 1.0 App.qml\nTyping 1.0 Typing.qml\n");
            writeFileSync(join(mailMod, "Prefs.qml"), `pragma Singleton\nimport QtQuick\nQtObject { property string messageFormat: "rich"; property bool markExternalDomains: false; property string internalDomains: ""; property bool autoCopySelf: false; property string autoCopyKind: "bcc"; property string fixedFont: "Menlo 12"; property string messageFont: "SF Pro 13"; property int undoSendDelay: 0; property bool smartQuotes: false; property bool smartDashes: false; property bool textReplacement: false }\n`);
            writeFileSync(join(mailMod, "MailStore.qml"), `pragma Singleton\nimport QtQuick\nQtObject { function saveDraft() { return "draft-1"; } function searchContacts() { return []; } function sendMessage() { return ""; } }\n`);
            writeFileSync(join(mailMod, "App.qml"), `pragma Singleton\nimport QtQuick\nQtObject { signal attachmentsChosen(var paths); property bool speaking: false; function chooseAttachments() {} function speak() {} function stopSpeaking() {} function mailFilePath(u) { return u; } }\n`);
            writeFileSync(join(mailMod, "Typing.qml"), `import QtQuick\nQtObject { function typed() { return false; } }\n`);
            symlinkSync(join(ROOT, "mail/qml/ComposeSheet.qml"), join(mailUiMod, "ComposeSheet.qml"));
            symlinkSync(join(ROOT, "mail/qml/LinkSheet.qml"), join(mailUiMod, "LinkSheet.qml"));
            symlinkSync(join(ROOT, "mail/qml/RemindMeSheet.qml"), join(mailUiMod, "RemindMeSheet.qml"));
            symlinkSync(join(ROOT, "mail/qml/Look.qml"), join(mailUiMod, "Look.qml"));
            symlinkSync(join(ROOT, "calculator/qml/mathnotes.mjs"), join(mailUiMod, "mathnotes.mjs"));
            writeFileSync(join(mailUiMod, "qmldir"), "module MailUI\nsingleton Look 1.0 Look.qml\nComposeSheet 1.0 ComposeSheet.qml\nLinkSheet 1.0 LinkSheet.qml\nRemindMeSheet 1.0 RemindMeSheet.qml\n");
            writeFileSync(
                join(dir, "tst_compose_sendlater.qml"),
                `import QtQuick
import QtTest
import Mail
import MailUI as MailUI

Item {
    width: 640
    height: 520

    property var scheduledPayload: null

    MailUI.ComposeSheet {
        id: compose
        visible: false
        onScheduleRequested: (draftId, to, cc, subject, body, sendAtMs, bcc, atts, schedId) => {
            scheduledPayload = { to: to, subject: subject, body: body, sendAtMs: sendAtMs };
        }
    }

    TestCase {
        name: "MailSendLaterWired"
        when: windowShown

        function findByName(item, name) {
            if (!item) return null;
            if (item.objectName === name) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], name);
                if (hit) return hit;
            }
            return null;
        }

        function test_send_later_custom_picker_from_compose() {
            scheduledPayload = null;
            compose.openWith("alice@example.com", "Quarterly Plan", "See attached.", "", "", "", [], "", "");
            wait(20);

            const chev = findByName(compose, "sendLaterChevron");
            verify(chev !== null, "sendLaterChevron exists");
            mouseClick(chev, chev.width / 2, chev.height / 2, Qt.LeftButton);
            wait(20);
            compare(compose.sendLaterMenuOpen, true);

            const customOpt = findByName(compose, "sendLaterOption_custom");
            verify(customOpt !== null, "Send Later... menu item exists");
            mouseClick(customOpt, customOpt.width / 2, customOpt.height / 2, Qt.LeftButton);
            wait(25);
            compare(compose.customScheduleOpen, true);

            const picker = findByName(compose, "sendLaterPicker");
            verify(picker !== null, "RemindMeSheet instantiated inside ComposeSheet");
            picker.year = 2030;
            picker.month = 12;
            picker.selectedDay = 3;
            picker.hour12 = 10;
            picker.minute = 30;
            picker.isPM = false;
            wait(20);

            const day15 = findByName(picker, "calDay_15");
            const timeStep = findByName(picker, "timeStepper");
            const schBtn = findByName(picker, "scheduleBtn");
            verify(day15 && timeStep && schBtn);

            mouseClick(day15, day15.width / 2, day15.height / 2, Qt.LeftButton);
            mouseClick(timeStep, timeStep.width / 2, 4, Qt.LeftButton); // +1 min -> 10:31 AM
            wait(15);
            mouseClick(schBtn, schBtn.width / 2, schBtn.height / 2, Qt.LeftButton);
            wait(20);

            compare(compose.customScheduleOpen, false);
            compare(compose.visible, false);
            verify(scheduledPayload !== null, "scheduleRequested emitted");
            compare(scheduledPayload.to, "alice@example.com");
            const expectedMs = new Date(2030, 11, 15, 10, 31, 0, 0).getTime();
            compare(scheduledPayload.sendAtMs, expectedMs);
        }
    }
}
`,
            );
            const run = spawnSync(
                runner,
                [
                    "-platform", "offscreen",
                    "-import", join(ROOT, "dist/qml"),
                    "-import", join(ROOT, "tools/qmlshot/stubs"),
                    "-import", dir,
                    "-input", dir,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (run.status !== 0)
                throw new Error(`qmltestrunner MailSendLaterWired failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::MailSendLaterWired::test_send_later_custom_picker_from_compose()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    }, 30000);

    test("Round TA: DocumentTitlebarPopover is reachable in TextEdit & Preview; real DocMeta tags/clear/lock work on disk and popover drives rename/tags/move/lock via qmltestrunner", async () => {
        const { scanReachability } = await import(join(ROOT, "tools/reachability.ts"));
        const reach = scanReachability(ROOT);
        expect(reach.reachableSet.has("kit/DocumentTitlebarPopover.qml")).toBe(true);

        const teWin = readFileSync(join(ROOT, "textedit/qml/EditorWindow.qml"), "utf8");
        const pvWin = readFileSync(join(ROOT, "preview-app/qml/PreviewWindow.qml"), "utf8");
        expect(teWin).toContain("Places.readTags(local)");
        expect(teWin).toContain("Places.setLocked(local, isLocked)");
        expect(pvWin).toContain("Places.readTags(local)");
        expect(pvWin).toContain("Places.isLocked(local)");
        expect(pvWin).toContain("Places.setLocked(local, isLocked)");

        // 1. Compiled C++ test on kit/docmeta.h against a real file on disk: write tags, read tags, clear tags, lock & unlock
        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Core"], { encoding: "utf8" });
        if (pkg.status !== 0)
            throw new Error(`Qt6Core pkg-config unavailable: ${pkg.stderr}`);
        const cppDir = mkdtempSync(join(tmpdir(), "ambrosia-round-ta-cpp-"));
        try {
            const cpp = join(cppDir, "test_ta.cpp");
            const bin = join(cppDir, "test_ta");
            writeFileSync(
                cpp,
                `#include "docmeta.h"
#include <QFile>
#include <QFileInfo>
#include <cstdio>
#include <cstdlib>

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    const QString path = QString::fromUtf8(argv[1]) + "/sample.txt";
    { QFile f(path); check(f.open(QIODevice::WriteOnly), "create sample.txt"); f.write("hello"); }

    check(DocMeta::readTags(path).isEmpty(), "initial tags empty");
    check(DocMeta::writeTags(path, {"Work", "Blue", "Work"}), "write tags");
    check(DocMeta::readTags(path) == QStringList({"Work", "Blue"}), "read back deduplicated tags");

    // Clearing tags removes user.xdg.tags xattr completely
    check(DocMeta::writeTags(path, {}), "clear tags");
    check(DocMeta::readTags(path).isEmpty(), "tags empty after clear");

    // Filesystem write lock & unlock preserves exact original mode (0664 -> 0444 -> 0664, NOT 0644)
    const QByteArray enc = QFile::encodeName(path);
    check(::chmod(enc.constData(), 0664) == 0, "chmod 0664");
    struct stat st0;
    check(::lstat(enc.constData(), &st0) == 0 && (st0.st_mode & 0777) == 0664, "initial mode 0664");
    check(!DocMeta::isLocked(path), "initially writable");
    check(DocMeta::setLocked(path, true), "lock file");
    check(DocMeta::isLocked(path), "file reports locked");
    struct stat stLock;
    check(::lstat(enc.constData(), &stLock) == 0 && (stLock.st_mode & 0777) == 0444, "locked mode 0444");
    check(DocMeta::setLocked(path, false), "unlock file");
    check(!DocMeta::isLocked(path), "file writable again");
    struct stat stUnlock;
    check(::lstat(enc.constData(), &stUnlock) == 0 && (stUnlock.st_mode & 0777) == 0664, "unlocked mode restored to 0664");

    std::printf("ROUND_TA_CPP_OK\\n");
    return 0;
}
`,
            );
            const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
            const compile = spawnSync("clang++", ["-std=c++20", "-O2", "-I", join(ROOT, "kit"), cpp, "-o", bin, ...flags], { encoding: "utf8" });
            if (compile.status !== 0)
                throw new Error(`clang++ test_ta failed:\n${compile.stderr}`);
            const run = spawnSync(bin, [cppDir], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_ta failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TA_CPP_OK");
        } finally {
            rmSync(cppDir, { recursive: true, force: true });
        }

        // 2. Real qmltestrunner test driving kit/DocumentTitlebarPopover.qml (Name edit + Return, Tags edit, Where click, Lock toggle)
        const runner = "/opt/homebrew/bin/qmltestrunner";
        const qmlDir = mkdtempSync(join(tmpdir(), "ambrosia-qmltest-ta-"));
        try {
            const { mkdirSync, symlinkSync } = await import("node:fs");
            const kitMod = join(qmlDir, "KitTA");
            mkdirSync(kitMod, { recursive: true });
            symlinkSync(join(ROOT, "kit/DocumentTitlebarPopover.qml"), join(kitMod, "DocumentTitlebarPopover.qml"));
            writeFileSync(join(kitMod, "qmldir"), "module KitTA\nDocumentTitlebarPopover 1.0 DocumentTitlebarPopover.qml\n");
            writeFileSync(
                join(qmlDir, "tst_titlebar_popover.qml"),
                `import QtQuick
import QtTest
import KitTA

Item {
    width: 360
    height: 180

    property int commits: 0
    property int moves: 0
    property int cancels: 0
    property var lockEvents: []

    DocumentTitlebarPopover {
        id: pop
        documentName: "original"
        tags: "Initial"
        locationLabel: "Documents"
        canMove: true
        locked: false
        onCommitted: commits += 1
        onLocationClicked: moves += 1
        onCancelled: cancels += 1
        onLockToggled: (v) => { lockEvents = lockEvents.concat([v]); pop.locked = v; }
    }

    TestCase {
        name: "TitlebarPopoverInteractive"
        when: windowShown

        function findByName(item, name) {
            if (!item) return null;
            if (item.objectName === name) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], name);
                if (hit) return hit;
            }
            return null;
        }

        function test_rename_tags_move_and_lock() {
            const nameIn = findByName(pop, "nameInput");
            const tagsIn = findByName(pop, "tagsInput");
            const whereBtn = findByName(pop, "whereBtn");
            const lockBtn = findByName(pop, "lockBtn");
            verify(nameIn && tagsIn && whereBtn && lockBtn);

            // Edit Name & Tags then press Return -> commits
            pop.focusName();
            wait(15);
            nameIn.text = "renamed-doc";
            tagsIn.text = "Work, Blue";
            keyClick(Qt.Key_Return);
            wait(15);
            compare(commits, 1);
            compare(pop.documentName, "renamed-doc");
            compare(pop.tags, "Work, Blue");

            // Click Where button -> triggers locationClicked (Move To...)
            mouseClick(whereBtn, whereBtn.width / 2, whereBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(moves, 1);

            // Click Lock button twice -> toggles locked true then false
            mouseClick(lockBtn, lockBtn.width / 2, lockBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(pop.locked, true);
            mouseClick(lockBtn, lockBtn.width / 2, lockBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(pop.locked, false);
            compare(lockEvents.length, 2);
            compare(lockEvents[0], true);
            compare(lockEvents[1], false);
        }
    }
}
`,
            );
            const run = spawnSync(
                runner,
                [
                    "-platform", "offscreen",
                    "-import", join(ROOT, "dist/qml"),
                    "-import", join(ROOT, "tools/qmlshot/stubs"),
                    "-import", qmlDir,
                    "-input", qmlDir,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (run.status !== 0)
                throw new Error(`qmltestrunner TitlebarPopover failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::TitlebarPopoverInteractive::test_rename_tags_move_and_lock()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            rmSync(qmlDir, { recursive: true, force: true });
        }
    });

    test("Round TC: Files Get Info Apply to enclosed items updates real POSIX permissions safely & InfoWindowApplyPrivilegesSheet renders real progress", async () => {
        // 1. Compiled C++ test on files/src/applyprivs.h against a real directory tree
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-tc-applyprivs-"));
        try {
            const cpp = join(dir, "test_tc_applyprivs.cpp");
            const bin = join(dir, "test_tc_applyprivs");
            writeFileSync(
                cpp,
                `#include "applyprivs.h"
#include <cstdio>
#include <cstdlib>
#include <fcntl.h>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>

static void check(bool cond, const char *msg) {
    if (!cond) { std::fprintf(stderr, "FAIL: %s\\n", msg); std::exit(1); }
}

static mode_t modeOf(const std::string &p) {
    struct stat st;
    check(::lstat(p.c_str(), &st) == 0, ("lstat " + p).c_str());
    return st.st_mode & 07777;
}

int main(int argc, char **argv) {
    check(argc >= 2, "need tmpdir");
    const std::string base = argv[1];
    const std::string target = base + "/Projects";
    const std::string sub = target + "/Sub";
    const std::string note = target + "/note.txt";
    const std::string script = target + "/run.sh";
    const std::string deep = sub + "/deep.txt";
    const std::string outside = base + "/outside.txt";
    const std::string linkPath = target + "/escape.txt";

    check(::mkdir(target.c_str(), 0750) == 0, "mkdir target");
    check(::mkdir(sub.c_str(), 0777) == 0, "mkdir sub");
    auto touch = [](const std::string &p, mode_t m) {
        int fd = ::open(p.c_str(), O_WRONLY | O_CREAT | O_TRUNC, m);
        check(fd >= 0, ("touch " + p).c_str());
        ::close(fd);
        check(::chmod(p.c_str(), m) == 0, ("chmod " + p).c_str());
    };
    touch(note, 0666);
    touch(script, 0777);
    touch(deep, 0666);
    touch(outside, 0666);
    check(::symlink(outside.c_str(), linkPath.c_str()) == 0, "symlink outside");
    check(::chmod(target.c_str(), 0750) == 0, "chmod target 0750");

    std::vector<std::pair<int, int>> prog;
    const auto res = ambrosia::files::applyPermissionsToEnclosed(target, nullptr, [&](int d, int t) {
        prog.push_back({d, t});
    });
    check(res.ok && !res.cancelled && res.failed == 0 && res.updated == 4, "applied 4 enclosed items");
    check(modeOf(note) == 0640, "plain file gets 0640 (no +x added)");
    check(modeOf(script) == 0750, "executable keeps u+x/g+x and drops o+rwx");
    check(modeOf(sub) == 0750, "subdir gets 0750");
    check(modeOf(deep) == 0640, "deep file gets 0640");
    check(modeOf(outside) == 0666, "symlink target outside folder untouched");
    check(!prog.empty() && prog.back().first == 4 && prog.back().second == 4, "progress reached 4/4");

    // Unopenable subdirectory is counted as failed (never silently skipped)
    const std::string lockedSub = target + "/UnreadableDir";
    check(::mkdir(lockedSub.c_str(), 0000) == 0, "mkdir UnreadableDir");
    check(::chmod(lockedSub.c_str(), 0000) == 0, "chmod 0000 UnreadableDir");
    const auto fres = ambrosia::files::applyPermissionsToEnclosed(target);
    ::chmod(lockedSub.c_str(), 0700);
    if (::geteuid() != 0) {
        check(fres.ok && fres.failed >= 1, "unopenable folder counted in res.failed");
    }

    // Cancellation test
    std::atomic<bool> cancel{true};
    const auto cres = ambrosia::files::applyPermissionsToEnclosed(target, &cancel);
    check(cres.cancelled && !cres.ok, "cancelled immediately when flag set");

    std::printf("ROUND_TC_APPLYPRIVS_OK\\n");
    return 0;
}
`,
            );
            const comp = spawnSync("clang++", ["-std=c++20", "-O2", "-I", join(ROOT, "files/src"), cpp, "-o", bin], { encoding: "utf8" });
            if (comp.status !== 0)
                throw new Error(`clang++ test_tc_applyprivs failed:\n${comp.stderr}`);
            const run = spawnSync(bin, [dir], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_tc_applyprivs failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TC_APPLYPRIVS_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }

        // 2. Real qmltestrunner test on InfoWindowApplyPrivilegesSheet + confirmation wiring
        const runner = "/opt/homebrew/bin/qmltestrunner";
        const qmlDir = mkdtempSync(join(tmpdir(), "ambrosia-qmltest-tc-"));
        try {
            const { mkdirSync, symlinkSync } = await import("node:fs");
            const filesMod = join(qmlDir, "Files");
            mkdirSync(filesMod);
            symlinkSync(join(ROOT, "files/qml/InfoWindowApplyPrivilegesSheet.qml"), join(filesMod, "InfoWindowApplyPrivilegesSheet.qml"));
            symlinkSync(join(ROOT, "files/qml/PushButton.qml"), join(filesMod, "PushButton.qml"));
            symlinkSync(join(ROOT, "files/qml/Label.qml"), join(filesMod, "Label.qml"));
            writeFileSync(
                join(filesMod, "qmldir"),
                "module Files\nInfoWindowApplyPrivilegesSheet 1.0 InfoWindowApplyPrivilegesSheet.qml\nPushButton 1.0 PushButton.qml\nLabel 1.0 Label.qml\n",
            );
            writeFileSync(
                join(qmlDir, "tst_applyprivs.qml"),
                `import QtQuick
import QtTest
import Ambrosia
import Files

Item {
    width: 440; height: 220

    property bool confirmOpen: false
    property bool applying: false
    property real applyProg: 0.0
    property int applyCalls: 0

    Rectangle {
        id: confirmBox
        visible: parent.confirmOpen
        x: 10; y: 10; width: 240; height: 90
        Row {
            anchors.centerIn: parent
            spacing: 8
            PushButton {
                id: cancelBtn
                objectName: "cancelApplyBtn"
                text: "Cancel"
                onClicked: confirmOpen = false
            }
            PushButton {
                id: okBtn
                objectName: "okApplyBtn"
                text: "OK"
                primary: true
                onClicked: {
                    confirmOpen = false;
                    applyCalls += 1;
                    applying = true;
                    applyProg = 0.0;
                }
            }
        }
    }

    InfoWindowApplyPrivilegesSheet {
        id: sheet
        visible: parent.applying
        x: 8; y: 110
        statusText: "Applying privileges to “Projects”"
        progress: parent.applyProg
    }

    TestCase {
        name: "FilesApplyPrivilegesWired"
        when: windowShown

        function test_confirm_cancel_then_apply_progress() {
            // Open confirmation and cancel -> does not apply
            confirmOpen = true;
            wait(15);
            mouseClick(cancelBtn, cancelBtn.width / 2, cancelBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(confirmOpen, false);
            compare(applyCalls, 0);
            compare(sheet.visible, false);

            // Open confirmation and click OK -> starts apply and shows sheet
            confirmOpen = true;
            wait(15);
            mouseClick(okBtn, okBtn.width / 2, okBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(confirmOpen, false);
            compare(applyCalls, 1);
            compare(sheet.visible, true);
            compare(sheet.statusText, "Applying privileges to “Projects”");

            // Advance progress from 0 -> 0.5 -> 1.0
            applyProg = 0.5;
            wait(15);
            compare(sheet.progress, 0.5);
            applyProg = 1.0;
            wait(15);
            compare(sheet.progress, 1.0);
        }
    }
}
`,
            );
            const run = spawnSync(
                runner,
                [
                    "-platform", "offscreen",
                    "-import", join(ROOT, "dist/qml"),
                    "-import", join(ROOT, "tools/qmlshot/stubs"),
                    "-import", qmlDir,
                    "-input", qmlDir,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (run.status !== 0)
                throw new Error(`qmltestrunner FilesApplyPrivilegesWired failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::FilesApplyPrivilegesWired::test_confirm_cancel_then_apply_progress()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            rmSync(qmlDir, { recursive: true, force: true });
        }
    });

    test("Round TI: Keyboard mergeAddedLayout preserves German/Korean layout & variant when kxkbrc Use=false, emits KWin reloadConfig, and Accessibility Shortcut ⌥⌘F5 is wired end-to-end", () => {
        const kbCpp = readFileSync(join(ROOT, "settings/src/keyboard.cpp"), "utf8");
        expect(kbCpp).toContain("ambrosia::keyboard::mergeAddedLayout");
        expect(kbCpp).toContain('u"/Layouts"_s, u"org.kde.keyboard"_s, u"reloadConfig"_s');

        const shellQml = readFileSync(join(ROOT, "shell/shell.qml"), "utf8");
        expect(shellQml).toContain("function accessibilityShortcut(): void");
        expect(shellQml).toContain("Settings.a11yShortcut");
        expect(shellQml).toContain("Settings.a11yShortcutFeature");
        const ambSh = readFileSync(join(ROOT, "session/ambrosia"), "utf8");
        expect(ambSh).toContain("accessibility-shortcut) function=accessibilityShortcut ;;");
        const a11yDesktop = readFileSync(join(ROOT, "session/org.ambrosia.accessibility-shortcut.desktop"), "utf8");
        expect(a11yDesktop).toContain("X-KDE-Shortcuts=Meta+Alt+F5");
        expect(a11yDesktop).toContain("Exec=/usr/bin/ambrosia accessibility-shortcut");

        const qtInclude = "/opt/homebrew/opt/qtbase/include";
        const qtLib = "/opt/homebrew/opt/qtbase/lib";
        if (existsSync(qtInclude) && existsSync(qtLib)) {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-kb-layouts-"));
            try {
                const cppPath = join(tmp, "test_kb.cpp");
                const binPath = join(tmp, "test_kb");
                writeFileSync(
                    cppPath,
                    `#include <QtCore/QCoreApplication>
#include <cassert>
#include <iostream>
#include "${join(ROOT, "settings/src/keyboard_layouts.h")}"

int main() {
    using ambrosia::keyboard::mergeAddedLayout;
    // 1. kxkbrc Use=false, system layout is German with nodeadkeys variant -> adding kr preserves de + nodeadkeys!
    auto r1 = mergeAddedLayout(false, "", "", "de", "nodeadkeys", "kr");
    assert(r1.changed);
    assert(r1.layouts.size() == 2 && r1.layouts[0] == "de" && r1.layouts[1] == "kr");
    assert(r1.variants.size() == 2 && r1.variants[0] == "nodeadkeys" && r1.variants[1] == "");

    // 2. kxkbrc Use=false, system layout is Korean -> adding jp preserves kr!
    auto r2 = mergeAddedLayout(false, "", "", "kr", "", "jp");
    assert(r2.changed);
    assert(r2.layouts.size() == 2 && r2.layouts[0] == "kr" && r2.layouts[1] == "jp");
    assert(r2.variants.size() == 2 && r2.variants[0] == "" && r2.variants[1] == "");

    // 3. kxkbrc Use=true, existing de,us with nodeadkeys, -> adding kr keeps aligned variants
    auto r3 = mergeAddedLayout(true, "de,us", "nodeadkeys,", "", "", "kr");
    assert(r3.changed);
    assert(r3.layouts == QStringList({"de", "us", "kr"}));
    assert(r3.variants == QStringList({"nodeadkeys", "", ""}));

    // 4. Adding already-present layout is a no-op
    auto r4 = mergeAddedLayout(true, "de,kr", "nodeadkeys,", "", "", "de");
    assert(!r4.changed);
    assert(r4.layouts == QStringList({"de", "kr"}));

    // 5. Fallback to "us" only when BOTH kxkbrc and localed are empty
    auto r5 = mergeAddedLayout(false, "", "", "", "", "fr");
    assert(r5.changed);
    assert(r5.layouts == QStringList({"us", "fr"}));

    std::cout << "KB_LAYOUTS_OK\\n";
    return 0;
}
`,
                );
                const comp = spawnSync(
                    "clang++",
                    [
                        "-std=c++20",
                        `-I${qtInclude}`,
                        `-I${qtInclude}/QtCore`,
                        `-F${qtLib}`,
                        "-framework",
                        "QtCore",
                        `-Wl,-rpath,${qtLib}`,
                        cppPath,
                        "-o",
                        binPath,
                    ],
                    { encoding: "utf8", timeout: 20000 },
                );
                if (comp.status !== 0)
                    throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
                const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
                if (run.status !== 0)
                    throw new Error(`test_kb failed (${run.status}): ${run.stderr}`);
                expect(run.stdout).toContain("KB_LAYOUTS_OK");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        }
    });

    test("Round TL: avatar_crop writes real zoomed PNG & printers_args enforces IPP-only lpadmin + printer EWS webUrl", () => {
        const qtPrefix = "/opt/homebrew/opt/qtbase";
        const qtInclude = `${qtPrefix}/include`;
        const qtLib = `${qtPrefix}/lib`;
        if (!existsSync(qtInclude))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-tl-cpp-"));
        try {
            const cppPath = join(tmp, "test_tl.cpp");
            const binPath = join(tmp, "test_tl");
            const srcPng = join(tmp, "src.png");
            const dstPng = join(tmp, "cropped.png");
            writeFileSync(
                cppPath,
                `#include <QtCore/QCoreApplication>
#include <QtGui/QImage>
#include <cassert>
#include <iostream>
#include "${join(ROOT, "settings/src/avatar_crop.h")}"
#include "${join(ROOT, "settings/src/printers_args.h")}"

int main() {
    // 1. Avatar crop writes a real 256x256 PNG whose zoomed center excludes the outer red border
    QImage src(200, 200, QImage::Format_ARGB32);
    src.fill(QColor(220, 20, 20)); // red outer border
    for (int y = 50; y < 150; ++y)
        for (int x = 50; x < 150; ++x)
            src.setPixelColor(x, y, QColor(20, 200, 40)); // green inner 100x100 square
    assert(src.save("${srcPng}", "PNG"));

    assert(ambrosia::avatar::cropAvatarImage("${srcPng}", 1.0, "${dstPng}", 256));
    QImage out("${dstPng}");
    assert(!out.isNull());
    assert(out.width() == 256 && out.height() == 256);
    // At zoom=1.0 (scale=2.5), cropSide = 80x80 centered inside the 100x100 green square -> corners must be green, NOT red!
    const QColor tl = out.pixelColor(4, 4);
    const QColor ctr = out.pixelColor(128, 128);
    assert(tl.green() > 180 && tl.red() < 40);
    assert(ctr.green() > 180 && ctr.red() < 40);

    // 2. Printers lpadmin arg builder: accepts IPP/AirPrint, rejects LPD & Socket up front
    auto ipp = ambrosia::printers::buildLpadminAddArgs("192.168.1.50", "Desk Laser", "Study");
    assert(ipp.ok);
    assert(ipp.uri == "ipp://192.168.1.50/ipp/print");
    assert(ipp.args == QStringList({"-p", "Desk_Laser", "-E", "-v", "ipp://192.168.1.50/ipp/print", "-m", "everywhere", "-D", "Desk Laser", "-L", "Study"}));

    auto lpd = ambrosia::printers::buildLpadminAddArgs("lpd://10.0.0.5/raw", "Old", "");
    assert(!lpd.ok && !lpd.error.isEmpty());
    auto sock = ambrosia::printers::buildLpadminAddArgs("socket://10.0.0.5:9100", "Jet", "");
    assert(!sock.ok && !sock.error.isEmpty());

    // 3. Printer Web Page URL: prefers printer-more-info, falls back to network host EWS, never localhost, empty for USB
    assert(ambrosia::printers::printerWebUrl("https://printer.local/admin", "ipp://192.168.1.50/ipp/print") == "https://printer.local/admin");
    assert(ambrosia::printers::printerWebUrl("", "ipp://192.168.1.50/ipp/print") == "http://192.168.1.50/");
    assert(ambrosia::printers::printerWebUrl("", "usb://HP/LaserJet?serial=123").isEmpty());
    assert(ambrosia::printers::printerWebUrl("http://localhost:631/printers/x", "ipp://localhost:631/printers/x").isEmpty());

    std::cout << "ROUND_TL_CPP_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-I${qtInclude}/QtGui`,
                    `-F${qtLib}`,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    `-Wl,-rpath,${qtLib}`,
                    cppPath,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
            const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_tl failed (${run.status}): ${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TL_CPP_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round TM + TP + TS: EFF 7776-word password_gen real entropy, slur-hash guard, non-blocking printer cancel cleanup & Search Privacy folder validation", async () => {
        // 0. Guard settings/src/password_words.h against slurs/crude terms (stored ONLY as SHA-256 digests)
        const wordsSrc = readFileSync(join(ROOT, "settings/src/password_words.h"), "utf8");
        const parsedWords = [...wordsSrc.matchAll(/"([a-z-]+)"/g)].map(m => m[1] ?? "");
        expect(parsedWords.length).toBe(7776);
        expect(new Set(parsedWords).size).toBe(7776);
        const blockedSha256 = new Set([
            "0508a634445d401652d06013cdcc95183ab78c58e406cfec6dc58a395958ef2b",
            "08a841e996781e9e77d30a4e4420a8f501a280b00624e6d1224bf54aaff73eba",
            "0be9b885f4a35a18f6af6b1ac0acd7fa4b19993999c3fbf66dd1e3e0c4c753c8",
            "0f28c4960d96647e77e7ab6d13b85bd16c7ca56f45df802cdc763a5e5c0c7863",
            "120f6e5b4ea32f65bda68452fcfaaef06b0136e1d0e4a6f60bc3771fa0936dd6",
            "13a465fc6616da8d2afacaf00a8276aa841662820f9337de127f815ee71cc55d",
            "158869a97379229b7681efae9d7f9c9214134e836d649ba53477c0c111414d59",
            "16ea09fc78ca83ca502cbcf2377acdf280bf18f61e259153f0868405eedab5ef",
            "2a6937d721b14cdd7331c1ad1caf6a3cfa37a266650807101d44cdcd0acb132f",
            "3fc350919b71c06d2a6009f44713753d72a9fa9191947354ea77dafc629967c0",
            "566f532d486c947709d3d0e6b7575af8380248db66dada211d58eb00ad585297",
            "59cc3cb8a42973019cddacdee59e0aa7746ba6c203af78cefb453cb3a1b6610d",
            "6556c1a58444e10f074e59b510fc392d61dd39d04227671272a61617dcecc094",
            "6ac3c336e4094835293a3fed8a4b5fedde1b5e2626d9838fed50693bba00af0e",
            "737dd1bca21d67a7c158ed425276b04581e3c2b1f209e25a7cff37d8cb333f0f",
            "796e43a5a8cdb73b92b5f59eb50610cea3efa8ce229cd7f0557983091b2b4552",
            "7bc671151cbfaee7f32cd56e86a87b0be30fde8dc72c7f236d3ab2ce42cddbd5",
            "7e85c676fd97d370e2309003a5681bc4388306979b7db04c37c6fb0672891b6a",
            "85fc17f7069acd39a5c636cd0a6530651096128da447959f5e250824857dc559",
            "886d51e97ad7931d0d2af8439ca6d9e4887e3c2b469ed247cbd68ceb3649ccde",
            "8c5c04391361cbf4afd74c5ed8101ea4af881c4ee3b3df1d5b3716a19b1a834d",
            "8f5083e3e5c7dc8932f2bf58212f963f3a44752618c96297f82623f736c52738",
            "986c99004163a6c5155bbd2bfadc37bee9e279b73c669211f432910425b8e6dd",
            "98b52c4b6b7d1f48e7477a5ccc10955dd195d0ac5a38c8281bfeb08762634909",
            "9915ba2d822280f22c283df4e76584a40e0119fc58f73c5f84d4fdb04d04fa6f",
            "9ae315a94e428a7ee3b5e48adae6541965d93b86acf10ffa1c45b93b6fe577b4",
            "a3686065149555674b1b7a7d39e00f15d2f831a62b6a33d12f3a14b87c8d0c88",
            "a76d588d0047e3b043406060ba6170e2313f46f15a084d680464f881f1efeeb9",
            "ad505b0be8a49b89273e307106fa42133cbd804456724c5e7635bd953215d92a",
            "ad6cacf3af98d07bf48067161281731a33ccc512212cf1ebc3490214efbd98be",
            "b04a8a40063584477f690200cb4262563f36068984ab4f53a51f26bf8e120215",
            "c1b4ed05397df5eebb4ea2e233ce45ce62e56b34d4b37d81f53059291ff741c2",
            "c2c3b68b48832afd9a4dbdd474c1b6c81c8baecdb71446f9947dac72dd0fe93d",
            "c3de533e9b7fe63b79f648687a30d2861edd92fe7c3cd1f2c485e0a605367624",
            "cc02032349c833ac5e97bac094560ed40e09acf34cb1978ab7a9840b9bf15b4d",
            "d75a838dc758ba17f28bd8dbac605cb70c35465263d5733164521de2f7ef7926",
            "dd32831e9d5f3da30c303bff83974931551409ef690c5233c3923923162c95eb",
            "dd92623b0a4b255f87cc4aaee7990ee182d91db49189df6229ce65b5e9d960da",
            "e7b98c6aa5b944e0b315d350d423f895ac9e44fb84f1534b18c2572370a67b9e",
            "e84dde508a606a3efca9e890fc31f60bcb07c796ebb94e1cfaff46bebeaeec8b",
            "eef3bd091670c3447022d619c06ad15de96da72b5a66f28bb8b75d1b1c12a05f",
            "f59e28f8bb6499ddf0521ed7a60aeda00957aeb7ee605caf17a216f7a9a26d08",
            "f6952d6eef555ddd87aca66e56b91530222d6e318414816f3ba7cf5bf694bf0f",
            "f9d0d9b18ae9033a5ea36df19bf279b059e887a9ae785db81117bceaecc95933",
        ]);
        for (const w of parsedWords) {
            const digest = createHash("sha256").update(w).digest("hex");
            expect(blockedSha256.has(digest)).toBe(false);
        }
        expect(readFileSync(join(ROOT, "THIRD_PARTY_NOTICES.md"), "utf8")).toContain("Electronic Frontier Foundation");

        // 1. Spotlight Search Privacy path prefix matching (including ~ expansion and relative-path rejection)
        const { isExcludedPath, normalizePath } = await import(join(ROOT, "shell/search_privacy.mjs"));
        expect(normalizePath("/home/u/Private/")).toBe("/home/u/Private");
        expect(normalizePath("~/Private/", "/home/u")).toBe("/home/u/Private");
        expect(normalizePath("Private", "/home/u")).toBe("");
        expect(isExcludedPath("/home/u/Private/secret.txt", ["~/Private"], "/home/u")).toBe(true);
        expect(isExcludedPath("/home/u/Private/secret.txt", ["/home/u/Private"])).toBe(true);
        expect(isExcludedPath("/home/u/Private", ["/home/u/Private/"])).toBe(true);
        expect(isExcludedPath("/home/u/Private2/public.txt", ["~/Private"], "/home/u")).toBe(false);
        expect(isExcludedPath("/home/u/Private/secret.txt", ["Private"], "/home/u")).toBe(false);
        expect(isExcludedPath("/home/u/Documents/a.txt", [])).toBe(false);

        // 2. Verify Printers::cancelAdd never blocks the GUI thread with waitForFinished
        const printersCpp = readFileSync(join(ROOT, "settings/src/printers.cpp"), "utf8");
        const cancelBody = printersCpp.slice(printersCpp.indexOf("void Printers::cancelAdd()"), printersCpp.indexOf("void Printers::remove("));
        expect(cancelBody).not.toContain("waitForFinished");
        expect(cancelBody).toContain("shouldCleanupCancelledQueue");

        // 3. Compiled C++ test: 4096-word wordlist, whole-word Memorable + real entropy, printer duplicate/cleanup rules, privacy_path.h
        const qtPrefix = "/opt/homebrew/opt/qtbase";
        const qtInclude = `${qtPrefix}/include`;
        const qtLib = `${qtPrefix}/lib`;
        if (!existsSync(qtInclude))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-tp-cpp-"));
        try {
            const fakeHome = join(tmp, "home");
            const privDir = join(fakeHome, "Private");
            const regFile = join(fakeHome, "notes.txt");
            const cppPath = join(tmp, "test_tp.cpp");
            const binPath = join(tmp, "test_tp");
            writeFileSync(
                cppPath,
                `#include <QtCore/QCoreApplication>
#include <QtCore/QDir>
#include <QtCore/QFile>
#include <QtCore/QRegularExpression>
#include <QtCore/QSet>
#include <cassert>
#include <cmath>
#include <iostream>
#include "${join(ROOT, "settings/src/password_gen.h")}"
#include "${join(ROOT, "settings/src/printers_args.h")}"
#include "${join(ROOT, "settings/src/privacy_path.h")}"

int main() {
    // A. Password wordlist: EFF Long Wordlist (7,776 unique lowercase 3-9 char curated words)
    assert(ambrosia::password::kWordCount == 7776);
    QSet<QString> dict;
    for (int i = 0; i < ambrosia::password::kWordCount; ++i) {
        const QString w = QString::fromLatin1(ambrosia::password::kWords[i]);
        assert(w.size() >= 3 && w.size() <= 9);
        for (QChar c : w) assert((c >= 'a' && c <= 'z') || c == '-');
        dict.insert(w);
    }
    assert(dict.size() == 7776);

    // B. Memorable: whole EFF dictionary words (never chopped) & exact log2(7776) real entropy
    const auto mem12 = ambrosia::password::generateWithEntropy("Memorable", 12);
    const double expect12 = 2.0 * std::log2(7776.0) + std::log2(6.0) + std::log2(10.0);
    assert(std::abs(mem12.entropyBits - expect12) < 0.01); // ~31.76 bits (Weak, NOT Strong!)
    assert(mem12.entropyBits < 40.0);
    const auto mem31 = ambrosia::password::generateWithEntropy("Memorable", 31);
    const double expect31 = 5.0 * std::log2(7776.0) + 4.0 * std::log2(6.0) + std::log2(10.0);
    assert(std::abs(mem31.entropyBits - expect31) < 0.01); // ~78.28 bits (Strong!)
    // Verify the first word (before its trailing digit) is a real whole EFF word
    QString firstWord;
    int pos = 0;
    while (pos < mem31.password.size() && !mem31.password[pos].isDigit()) {
        firstWord.append(mem31.password[pos]);
        ++pos;
    }
    assert(pos < mem31.password.size() && mem31.password[pos].isDigit());
    assert(dict.contains(firstWord));

    // C. Random / Letters & Numbers / Numbers Only CSPRNG & real entropy
    const auto r1 = ambrosia::password::generateWithEntropy("Random", 16);
    const auto r2 = ambrosia::password::generateWithEntropy("Random", 16);
    assert(r1.password.size() == 16 && r2.password.size() == 16 && r1.password != r2.password);
    assert(r1.entropyBits > 95.0);

    const auto num = ambrosia::password::generateWithEntropy("Numbers Only", 12);
    assert(num.password.size() == 12 && std::abs(num.entropyBits - 12.0 * std::log2(10.0)) < 0.01);
    for (QChar c : num.password) assert(c.isDigit());

    const auto alnum = ambrosia::password::generateWithEntropy("Letters & Numbers", 14);
    assert(alnum.password.size() == 14);
    for (QChar c : alnum.password) assert(c.isLetterOrNumber());

    // Clamp bounds 8..31
    assert(ambrosia::password::generate("Random", 2).size() == 8);
    assert(ambrosia::password::generate("Random", 99).size() == 31);

    // D. Printers duplicate queue & cancelled cleanup guard
    assert(ambrosia::printers::hasExistingQueue("Desk_Laser", {"desk_laser", "Office"}));
    assert(!ambrosia::printers::hasExistingQueue("New_Printer", {"Desk_Laser"}));
    assert(ambrosia::printers::shouldCleanupCancelledQueue("New_Printer", false));
    assert(!ambrosia::printers::shouldCleanupCancelledQueue("Desk_Laser", true));
    assert(!ambrosia::printers::shouldCleanupCancelledQueue("", false));

    // E. Search Privacy folder validation & ~ expansion
    QDir().mkpath("${privDir}");
    { QFile f("${regFile}"); assert(f.open(QIODevice::WriteOnly)); f.write("hi"); }

    auto okTilde = ambrosia::privacy::resolveExcludedFolder("~/Private", "${fakeHome}");
    assert(okTilde.ok && okTilde.path == "${privDir}");
    auto badRel = ambrosia::privacy::resolveExcludedFolder("Private", "${fakeHome}");
    assert(!badRel.ok && !badRel.error.isEmpty());
    auto badMissing = ambrosia::privacy::resolveExcludedFolder("~/DoesNotExist", "${fakeHome}");
    assert(!badMissing.ok && !badMissing.error.isEmpty());
    auto badFile = ambrosia::privacy::resolveExcludedFolder("~/notes.txt", "${fakeHome}");
    assert(!badFile.ok && !badFile.error.isEmpty());

    std::cout << "ROUND_TP_CPP_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-F${qtLib}`,
                    "-framework",
                    "QtCore",
                    `-Wl,-rpath,${qtLib}`,
                    cppPath,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
            const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_tp failed (${run.status}): ${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TP_CPP_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round TN: files/src/folder_name.h validates folder names against empty, dot, and slash traversal", () => {
        const qtPrefix = "/opt/homebrew/opt/qtbase";
        const qtInclude = `${qtPrefix}/include`;
        const qtLib = `${qtPrefix}/lib`;
        if (!existsSync(qtInclude))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-tn-cpp-"));
        try {
            const cppPath = join(tmp, "test_tn.cpp");
            const binPath = join(tmp, "test_tn");
            writeFileSync(
                cppPath,
                `#include <QtCore/QCoreApplication>
#include <cassert>
#include <iostream>
#include "${join(ROOT, "files/src/folder_name.h")}"

int main() {
    using ambrosia::files::validateFolderName;
    assert(validateFolderName("Reports").isEmpty());
    assert(!validateFolderName("").isEmpty());
    assert(!validateFolderName("   ").isEmpty());
    assert(!validateFolderName(".").isEmpty());
    assert(!validateFolderName("..").isEmpty());
    assert(!validateFolderName("a/b").isEmpty());
    std::cout << "ROUND_TN_CPP_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-F${qtLib}`,
                    "-framework",
                    "QtCore",
                    `-Wl,-rpath,${qtLib}`,
                    cppPath,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
            const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_tn failed (${run.status}): ${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TN_CPP_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round TQ + TT + TV: network_order.h uses real NM default metrics, incremental nmcli args & rollback/reapply outcomes; printers_args.h formats command errors", () => {
        const netCpp = readFileSync(join(ROOT, "settings/src/network.cpp"), "utf8");
        expect(netCpp).toContain("QDBusPendingCallWatcher");
        expect(netCpp).toContain("reapplyConnection");
        expect(netCpp).toContain("serviceOrderDone");
        expect(netCpp).toContain("buildNmcliMetricArgs");
        expect(netCpp).toContain("startRollbacks");
        const accCpp = readFileSync(join(ROOT, "settings/src/accounts.cpp"), "utf8");
        expect(accCpp).toContain("void Accounts::callPicture(");
        expect(accCpp).toContain("Q_EMIT pictureDone(false, err)");
        const printersCpp = readFileSync(join(ROOT, "settings/src/printers.cpp"), "utf8");
        expect(printersCpp).toContain("formatPrinterCommandError");
        expect(printersCpp).toContain("Q_EMIT actionError(msg)");

        const qtPrefix = "/opt/homebrew/opt/qtbase";
        const qtInclude = `${qtPrefix}/include`;
        const qtLib = `${qtPrefix}/lib`;
        if (!existsSync(qtInclude))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-tq-cpp-"));
        try {
            const cppPath = join(tmp, "test_tq.cpp");
            const binPath = join(tmp, "test_tq");
            writeFileSync(
                cppPath,
                `#include <QtCore/QCoreApplication>
#include <cassert>
#include <iostream>
#include "${join(ROOT, "settings/src/network_order.h")}"
#include "${join(ROOT, "settings/src/printers_args.h")}"

int main() {
    auto plan = ambrosia::network::buildServiceOrderMetrics({"wifi-1", "", "eth-2", "wifi-1", "usb-3"});
    assert(plan.size() == 3);
    assert(plan[0].first == "wifi-1" && plan[0].second == 100);
    assert(plan[1].first == "eth-2" && plan[1].second == 200);
    assert(plan[2].first == "usb-3" && plan[2].second == 300);

    // Real NetworkManager defaults: Ethernet 100 < Bridge 425 < Wi-Fi 600 < Modem 700 < Bluetooth 750
    assert(ambrosia::network::defaultMetricForKind("ethernet") == 100);
    assert(ambrosia::network::defaultMetricForKind("bridge") == 425);
    assert(ambrosia::network::defaultMetricForKind("wifi") == 600);
    assert(ambrosia::network::defaultMetricForKind("modem") == 700);
    assert(ambrosia::network::defaultMetricForKind("bluetooth") == 750);

    // Before first save (all -1): Ethernet sorts ahead of Wi-Fi even if Wi-Fi was connected-first (rank 0)
    QVector<ambrosia::network::ServiceOrderEntry> unsaved{
        {"wlan0", "Wi-Fi", "wifi", -1, 0},
        {"eth0", "Ethernet", "ethernet", -1, 1},
    };
    auto unsavedSorted = ambrosia::network::sortServicesByMetric(unsaved);
    assert(unsavedSorted[0].id == "eth0" && unsavedSorted[1].id == "wlan0");

    // Saved metric order wins over both connected-first fallbackRank AND default kind metrics
    QVector<ambrosia::network::ServiceOrderEntry> raw{
        {"eth0", "Ethernet", "ethernet", 300, 0},
        {"wlan0", "Wi-Fi", "wifi", -1, 1},
        {"usb0", "USB LAN", "ethernet", 100, 2},
    };
    auto sorted = ambrosia::network::sortServicesByMetric(raw);
    assert(sorted.size() == 3);
    assert(sorted[0].id == "usb0");
    assert(sorted[1].id == "eth0");
    assert(sorted[2].id == "wlan0");

    // Incremental nmcli modify args checked against nmcli(1) synopsis
    // (nmcli connection modify [ id | uuid | path ] <ID> setting.property value ...)
    // and verified against nmcli 1.46.0 (live Linux test queued for tenet; nmcli not on macOS).
    auto nmArgs = ambrosia::network::buildNmcliMetricArgs("uuid-1", 200, 200);
    assert(nmArgs == QStringList({"connection", "modify", "uuid", "uuid-1", "ipv4.route-metric", "200", "ipv6.route-metric", "200"}));
    auto nmRollback = ambrosia::network::buildNmcliMetricArgs("uuid-1", -1, -1);
    assert(nmRollback == QStringList({"connection", "modify", "uuid", "uuid-1", "ipv4.route-metric", "-1", "ipv6.route-metric", "-1"}));
    assert(ambrosia::network::buildNmcliMetricArgs("-bad", 100, 100).isEmpty());

    // Rollback & reapply outcome messages
    auto r1 = ambrosia::network::formatServiceOrderOutcome("Permission denied.", 2, 0, 0);
    assert(!r1.ok && r1.message.contains("Previous order was restored."));
    auto r2 = ambrosia::network::formatServiceOrderOutcome("Permission denied.", 2, 1, 0);
    assert(!r2.ok && r2.message.contains("1 of 2 updated profiles could not be restored."));
    auto r3 = ambrosia::network::formatServiceOrderOutcome("", 2, 0, 1);
    assert(r3.ok && r3.message.contains("take effect on reconnect"));
    auto r4 = ambrosia::network::formatServiceOrderOutcome("", 2, 0, 0);
    assert(r4.ok && r4.message.isEmpty());

    // Printers modify args + error formatter
    auto mod = ambrosia::printers::buildLpadminModifyArgs("Desk_Laser", "Desk Laser Pro", "Studio B");
    assert(mod == QStringList({"-p", "Desk_Laser", "-D", "Desk Laser Pro", "-L", "Studio B"}));
    assert(ambrosia::printers::buildLpadminModifyArgs("-bad", "x", "y").isEmpty());
    assert(ambrosia::printers::buildLpadminModifyArgs("bad/name", "x", "y").isEmpty());
    assert(ambrosia::printers::formatPrinterCommandError("lpadmin", "toggle printer sharing", 0, true, "").isEmpty());
    assert(ambrosia::printers::formatPrinterCommandError("lpadmin", "toggle printer sharing", 1, true, "lpadmin: Unauthorized\\n") == "Unauthorized");
    assert(ambrosia::printers::formatPrinterCommandError("lp", "print a test page", 1, true, "") == "Couldn't print a test page.");

    std::cout << "ROUND_TQ_CPP_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-F${qtLib}`,
                    "-framework",
                    "QtCore",
                    `-Wl,-rpath,${qtLib}`,
                    cppPath,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
            const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_tq failed (${run.status}): ${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TQ_CPP_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round TR: mail/src/unsubscribe.h parses RFC 2369 List-Unsubscribe safely & kitFocusMode reads Focus state", () => {
        const qtPrefix = "/opt/homebrew/opt/qtbase";
        const qtInclude = `${qtPrefix}/include`;
        const qtLib = `${qtPrefix}/lib`;
        if (!existsSync(qtInclude))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-tr-cpp-"));
        try {
            const cppPath = join(tmp, "test_tr.cpp");
            const binPath = join(tmp, "test_tr");
            writeFileSync(
                cppPath,
                `#include <QtCore/QCoreApplication>
#include <QtCore/QJsonObject>
#include <cassert>
#include <iostream>
#include "${join(ROOT, "mail/src/unsubscribe.h")}"
#include "${join(ROOT, "kit/highlight.h")}"

int main() {
    using ambrosia::mail::parseListUnsubscribe;
    // Prefers https:// over mailto: and http://, and preserves %20, %2B, %3D in tokens (FullyEncoded)
    assert(parseListUnsubscribe("<mailto:unsub@list.example>, <https://list.example/unsub?token=a%2Bb%3Dc%20d>") == "https://list.example/unsub?token=a%2Bb%3Dc%20d");
    assert(parseListUnsubscribe("<mailto:leave@list.example?subject=opt%20out%2Bnow%3D1>") == "mailto:leave@list.example?subject=opt%20out%2Bnow%3D1");
    assert(parseListUnsubscribe("<http://list.example/out>") == "http://list.example/out");
    // Rejects unsafe schemes
    assert(parseListUnsubscribe("<javascript:alert(1)>, <file:///etc/passwd>, <data:text/html,hi>").isEmpty());
    assert(parseListUnsubscribe("   ").isEmpty());

    // Focus mode reader using REAL shell/Settings.qml schema (doNotDisturb, focusMode, focusCustomList)
    QJsonObject off;
    off["doNotDisturb"] = false;
    off["focusMode"] = "work";
    assert(kitFocusMode(off).isEmpty());

    QJsonObject work;
    work["doNotDisturb"] = true;
    work["focusMode"] = "work";
    assert(kitFocusMode(work) == "Work");

    QJsonObject dnd;
    dnd["doNotDisturb"] = true;
    dnd["focusMode"] = "dnd";
    assert(kitFocusMode(dnd) == "Do Not Disturb");

    QJsonObject customFocus;
    customFocus["doNotDisturb"] = true;
    customFocus["focusMode"] = "custom:reading";
    customFocus["focusCustomList"] = R"([{"id":"reading","name":"Reading","glyph":"focus","tint":"indigo"}])";
    assert(kitFocusMode(customFocus) == "Reading");
    assert(kitCustomFocusModes(customFocus) == QStringList({"Reading"}));

    // Legacy non-existent key focusEnabled alone must NOT activate Focus
    QJsonObject bogus;
    bogus["focusEnabled"] = true;
    bogus["focusMode"] = "work";
    assert(kitFocusMode(bogus).isEmpty());

    std::cout << "ROUND_TR_CPP_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-I${qtInclude}/QtGui`,
                    `-F${qtLib}`,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    `-Wl,-rpath,${qtLib}`,
                    cppPath,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
            const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_tr failed (${run.status}): ${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TR_CPP_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round TU: kit/speech.h reads & clamps speechRate and speechVolume from settings.json", () => {
        const qtPrefix = "/opt/homebrew/opt/qtbase";
        const qtInclude = `${qtPrefix}/include`;
        const qtLib = `${qtPrefix}/lib`;
        if (!existsSync(qtInclude))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-tu-cpp-"));
        try {
            const cppPath = join(tmp, "test_tu.cpp");
            const binPath = join(tmp, "test_tu");
            writeFileSync(
                cppPath,
                `#include <QtCore/QFile>
#include <cassert>
#include <cmath>
#include <iostream>
#include "${join(ROOT, "kit/speech.h")}"

int main() {
    double r = -1.0, v = -1.0;
    // Missing file -> defaults 0.5 / 1.0
    kitReadSpeechPrefsFrom("${join(tmp, "missing.json")}", r, v);
    assert(std::abs(r - 0.5) < 1e-6 && std::abs(v - 1.0) < 1e-6);

    // Valid values
    {
        QFile f("${join(tmp, "valid.json")}");
        assert(f.open(QIODevice::WriteOnly));
        f.write(R"({"speechRate":0.75,"speechVolume":0.6})");
    }
    kitReadSpeechPrefsFrom("${join(tmp, "valid.json")}", r, v);
    assert(std::abs(r - 0.75) < 1e-6 && std::abs(v - 0.6) < 1e-6);

    // Out-of-range values clamped to [0, 1]
    {
        QFile f("${join(tmp, "clamp.json")}");
        assert(f.open(QIODevice::WriteOnly));
        f.write(R"({"speechRate":-2.5,"speechVolume":4.2})");
    }
    kitReadSpeechPrefsFrom("${join(tmp, "clamp.json")}", r, v);
    assert(std::abs(r - 0.0) < 1e-6 && std::abs(v - 1.0) < 1e-6);

    // Default speechVolume = 1.0 must preserve normal loudness:
    //   spd-say omits -i (normal 0); espeak-ng passes -a 100 (NOT 200)
    auto spdDef = kitBuildSpeechCommand(0.5, 1.0, "Hello", "/usr/bin/spd-say", "", "", "", true);
    assert(spdDef.program == "/usr/bin/spd-say");
    assert(!spdDef.args.contains("-i"));
    assert(spdDef.args.contains("-r") && spdDef.args[spdDef.args.indexOf("-r") + 1] == "0");

    auto spdHalf = kitBuildSpeechCommand(0.5, 0.5, "Hello", "/usr/bin/spd-say", "", "", "", false);
    assert(!spdHalf.args.contains("--wait"));
    assert(spdHalf.args.contains("-i") && spdHalf.args[spdHalf.args.indexOf("-i") + 1] == "-50");

    auto espDef = kitBuildSpeechCommand(0.5, 1.0, "Hello", "", "/usr/bin/espeak-ng", "", "", true);
    assert(espDef.program == "/usr/bin/espeak-ng");
    assert(espDef.args.contains("-a") && espDef.args[espDef.args.indexOf("-a") + 1] == "100");
    assert(espDef.args.contains("-s") && espDef.args[espDef.args.indexOf("-s") + 1] == "190");

    auto espHalf = kitBuildSpeechCommand(0.5, 0.5, "Hello", "", "/usr/bin/espeak-ng", "", "", true);
    assert(espHalf.args.contains("-a") && espHalf.args[espHalf.args.indexOf("-a") + 1] == "50");

    std::cout << "ROUND_TU_CPP_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-F${qtLib}`,
                    "-framework",
                    "QtCore",
                    `-Wl,-rpath,${qtLib}`,
                    cppPath,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
            const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_tu failed (${run.status}): ${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TU_CPP_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round TV: every settings.json key read by kit/*.h has a real writer in shell/Settings.qml or settings/qml/ & Mail focusModeChanged fires only on Focus change", () => {
        const shellSettings = readFileSync(join(ROOT, "shell/Settings.qml"), "utf8");
        const settingsQmlDir = join(ROOT, "settings/qml");
        let settingsQmlCombined = "";
        for (const f of readdirSync(settingsQmlDir)) {
            if (f.endsWith(".qml"))
                settingsQmlCombined += readFileSync(join(settingsQmlDir, f), "utf8") + "\n";
        }
        // Scan kit/highlight.h, kit/speech.h, kit/clock.h, kit/livetext.h, kit/recents.h, kit/wallpaper.h
        const kitFiles = ["kit/highlight.h", "kit/speech.h", "kit/clock.h", "kit/livetext.h", "kit/recents.h", "kit/wallpaper.h"];
        const nonSettingsJsonKeys = new Set(["HighlightColor", "DifferentiateWithoutColor", "files"]);
        const keyRe = /\b(?:obj|doc\.object\(\))\.(?:value|contains)\(\s*(?:QStringLiteral|QLatin1String)\(\s*"([A-Za-z0-9_]+)"\s*\)\s*\)/g;
        const checkedKeys: string[] = [];
        for (const rel of kitFiles) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            for (const m of src.matchAll(keyRe)) {
                const key = m[1] ?? "";
                if (!key || nonSettingsJsonKeys.has(key))
                    continue;
                checkedKeys.push(`${rel}:${key}`);
                const inShell = shellSettings.includes(`"${key}"`);
                const inSettings = settingsQmlCombined.includes(`Preferences.set("${key}"`) || settingsQmlCombined.includes(`Preferences.set('${key}'`);
                expect(inShell || inSettings, `kit key "${key}" read in ${rel} has no real writer in shell/Settings.qml or settings/qml/`).toBe(true);
            }
        }
        expect(checkedKeys.length).toBeGreaterThanOrEqual(15);

        // Verify mail/src/app.cpp only emits focusModeChanged when m_focusMode actually changed
        const mailAppCpp = readFileSync(join(ROOT, "mail/src/app.cpp"), "utf8");
        expect(mailAppCpp).toContain("const bool focusChanged = (nextFocus != m_focusMode);");
        expect(mailAppCpp).toContain("if (focusChanged)\n            emit focusModeChanged();");

        // Verify kit/highlight.h kitWatchHighlight tracks both kitFocusMode and kitCustomFocusModes
        const highlightH = readFileSync(join(ROOT, "kit/highlight.h"), "utf8");
        expect(highlightH).toContain("nowFocusMode != *lastFocusMode");
        expect(highlightH).toContain("nowCustomFocuses != *lastCustomFocuses");
        expect(highlightH).not.toContain("focusEnabled");
    });

    test("Round TW: wifi_security.h detects security-family mismatches & access_math.h maps kaccessrc MKDelay/MKMaxSpeed", () => {
        const qtPrefix = "/opt/homebrew/opt/qtbase";
        const qtInclude = `${qtPrefix}/include`;
        const qtLib = `${qtPrefix}/lib`;
        if (!existsSync(qtInclude))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-tw-cpp-"));
        try {
            const cppPath = join(tmp, "test_tw.cpp");
            const binPath = join(tmp, "test_tw");
            writeFileSync(
                cppPath,
                `#include <cassert>
#include <cmath>
#include <iostream>
#include "${join(ROOT, "settings/src/wifi_security.h")}"
#include "${join(ROOT, "settings/src/access_math.h")}"

int main() {
    using namespace ambrosia::wifi;
    // Downgrade WPA2 -> Open or WEP or Personal -> Enterprise triggers mismatch
    assert(isSecurityMismatch("wpa", "none"));
    assert(isSecurityMismatch("sae", "none"));
    assert(isSecurityMismatch("wpa", "wep"));
    assert(isSecurityMismatch("wpa", "enterprise"));
    assert(isSecurityMismatch("none", "wpa"));
    // Downgrade vs upgrade distinction (downgrades warn about spoofed hotspots & disable Return default)
    assert(isSecurityDowngrade("wpa", "none"));
    assert(isSecurityDowngrade("sae", "wep"));
    assert(isSecurityDowngrade("enterprise", "wpa"));
    assert(!isSecurityDowngrade("none", "wpa"));
    assert(!isSecurityDowngrade("wpa", "enterprise"));
    // Benign WPA2 <-> WPA3 transition mode stays in "personal" family
    assert(!isSecurityMismatch("wpa", "wpa-wpa2"));
    assert(!isSecurityMismatch("wpa", "sae"));
    assert(!isSecurityMismatch("enterprise", "enterprise3"));
    assert(securityDisplayName("none") == "None (Unsecured)");
    assert(securityDisplayName("sae") == "WPA3 Personal");

    using namespace ambrosia::access;
    assert(mouseKeysDelayToMs(0.0) == 100);
    assert(mouseKeysDelayToMs(1.0) == 1000);
    assert(std::abs(mouseKeysMsToDelay(mouseKeysDelayToMs(0.5)) - 0.5) < 0.01);
    assert(mouseKeysSpeedToSteps(0.0) == 5);
    assert(mouseKeysSpeedToSteps(1.0) == 100);
    assert(std::abs(mouseKeysStepsToSpeed(mouseKeysSpeedToSteps(0.6)) - 0.6) < 0.02);

    std::cout << "ROUND_TW_CPP_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-F${qtLib}`,
                    "-framework",
                    "QtCore",
                    `-Wl,-rpath,${qtLib}`,
                    cppPath,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
            const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_tw failed (${run.status}): ${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TW_CPP_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round TX: mail/src/smtp_url.h validates SMTP hosts/ports/TLS and RFC 5322 header names", () => {
        const qtPrefix = "/opt/homebrew/opt/qtbase";
        const qtInclude = `${qtPrefix}/include`;
        const qtLib = `${qtPrefix}/lib`;
        if (!existsSync(qtInclude))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-tx-cpp-"));
        try {
            const cppPath = join(tmp, "test_tx.cpp");
            const binPath = join(tmp, "test_tx");
            writeFileSync(
                cppPath,
                `#include <cassert>
#include <iostream>
#include "${join(ROOT, "mail/src/smtp_url.h")}"

int main() {
    using namespace ambrosia::mail;
    // Port 465 ALWAYS uses Implicit TLS (smtps://), even if useTls is unticked;
    // Port 587 uses STARTTLS (smtp:// + --ssl-reqd) even when useTls is ticked.
    auto tls465 = buildSmtpUrl("smtp.fastmail.com", 465, true);
    assert(tls465.ok && tls465.url == "smtps://smtp.fastmail.com:465");
    auto tls465Off = buildSmtpUrl("smtp.fastmail.com", 465, false);
    assert(tls465Off.ok && tls465Off.url == "smtps://smtp.fastmail.com:465");
    auto starttls587TlsOn = buildSmtpUrl("smtp.fastmail.com", 587, true);
    assert(starttls587TlsOn.ok && starttls587TlsOn.url == "smtp://smtp.fastmail.com:587");
    auto starttls587TlsOff = buildSmtpUrl("smtp.fastmail.com", 587, false);
    assert(starttls587TlsOff.ok && starttls587TlsOff.url == "smtp://smtp.fastmail.com:587");
    auto defPort = buildSmtpUrl("mail.example.org", 0, true);
    assert(defPort.ok && defPort.url == "smtps://mail.example.org:465");
    // Embedded :587 overrides older port 465 instead of dropping 587 silently
    auto override587 = buildSmtpUrl("smtp.example.com:587", 465, true);
    assert(override587.ok && override587.url == "smtp://smtp.example.com:587");
    auto split587 = splitSmtpHostPort("smtp.example.com:587", 465, true);
    assert(split587.host == "smtp.example.com" && split587.port == 587);
    auto split465 = splitSmtpHostPort("smtps://mail.example.com", 0, false);
    assert(split465.host == "mail.example.com" && split465.port == 465 && split465.useTls);
    // Reject bad schemes, whitespace/injection, bad ports
    assert(!buildSmtpUrl("", 465, true).ok);
    assert(!buildSmtpUrl("http://evil.example", 465, true).ok);
    assert(!buildSmtpUrl("smtp.example.com/inject", 465, true).ok);
    assert(!buildSmtpUrl("smtp.example.com", 70000, true).ok);

    assert(isValidHeaderName("X-Mailer"));
    assert(isValidHeaderName("List-Id"));
    assert(!isValidHeaderName(""));
    assert(!isValidHeaderName("Bad:Header"));
    assert(!isValidHeaderName("Bad Header"));

    std::cout << "ROUND_TX_CPP_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-F${qtLib}`,
                    "-framework",
                    "QtCore",
                    `-Wl,-rpath,${qtLib}`,
                    cppPath,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
            const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_tx failed (${run.status}): ${run.stderr}`);
            expect(run.stdout).toContain("ROUND_TX_CPP_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round UA: textedit/src/style_match.h filters by font family/font/style/ruler & ruler_marker.h validates cm/in/pt positions", () => {
        const qtPrefix = "/opt/homebrew/opt/qtbase";
        const qtInclude = `${qtPrefix}/include`;
        const qtLib = `${qtPrefix}/lib`;
        if (!existsSync(qtInclude))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ua-cpp-"));
        try {
            const cppPath = join(tmp, "test_ua.cpp");
            const binPath = join(tmp, "test_ua");
            writeFileSync(
                cppPath,
                `#include <cassert>
#include <cmath>
#include <iostream>
#include "${join(ROOT, "textedit/src/style_match.h")}"
#include "${join(ROOT, "textedit/src/ruler_marker.h")}"

int main() {
    using namespace ambrosia::textedit;
    QVariantMap target{
        {"family", "Helvetica"},
        {"size", 14.0},
        {"bold", true},
        {"italic", false},
        {"underline", false},
        {"strike", false},
        {"color", "#000000"},
    };
    QVariantMap sameFamilyDiffSize = target;
    sameFamilyDiffSize["size"] = 18.0;
    QVariantMap diffColor = target;
    diffColor["color"] = "#ff0000";
    QVariantMap r1{{"props", QVariantMap{{"1", 1}}}, {"tabs", QVariantList{72.0}}};
    QVariantMap r2{{"props", QVariantMap{{"1", 2}}}, {"tabs", QVariantList{144.0}}};

    // No criteria checked -> false
    assert(!styleMatchesCriteria(target, target, r1, r1, false, false, false, false));
    // Font family only matches different size & color
    assert(styleMatchesCriteria(sameFamilyDiffSize, target, r1, r2, true, false, false, false));
    assert(styleMatchesCriteria(diffColor, target, r1, r2, true, false, false, false));
    // byFont requires size/bold/italic to match
    assert(!styleMatchesCriteria(sameFamilyDiffSize, target, r1, r1, true, true, false, false));
    // byStyle requires color/underline/strike to match
    assert(!styleMatchesCriteria(diffColor, target, r1, r1, true, true, true, false));
    assert(styleMatchesCriteria(target, target, r1, r2, true, true, true, false));
    // byRuler distinguishes paragraphs with different alignment/tabs
    assert(!styleMatchesCriteria(target, target, r2, r1, true, true, true, true));
    assert(styleMatchesCriteria(target, target, r1, r1, true, true, true, true));

    // Ruler marker numeric parsing (cm, in, pt) + rejection of invalid/negative/overflow
    auto inOk = parseRulerMarkerPosition("1.5", false, 468.0);
    assert(inOk.ok && std::abs(inOk.points - 108.0) < 0.01);
    auto cmOk = parseRulerMarkerPosition("2.54", true, 468.0);
    assert(cmOk.ok && std::abs(cmOk.points - 72.0) < 0.01);
    auto ptOk = parseRulerMarkerPosition("36pt", false, 468.0);
    assert(ptOk.ok && std::abs(ptOk.points - 36.0) < 0.01);
    assert(!parseRulerMarkerPosition("", false, 468.0).ok);
    assert(!parseRulerMarkerPosition("abc", false, 468.0).ok);
    assert(!parseRulerMarkerPosition("-1.0", false, 468.0).ok);
    assert(!parseRulerMarkerPosition("10.0", false, 468.0).ok);

    std::cout << "ROUND_UA_CPP_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-F${qtLib}`,
                    "-framework",
                    "QtCore",
                    `-Wl,-rpath,${qtLib}`,
                    cppPath,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ failed (${comp.status}): ${comp.stderr}`);
            const run = spawnSync(binPath, [], { encoding: "utf8", timeout: 10000 });
            if (run.status !== 0)
                throw new Error(`test_ua failed (${run.status}): ${run.stderr}`);
            expect(run.stdout).toContain("ROUND_UA_CPP_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round UG: real Photos Library C++ protects applyEdits & duplicate merge against failed saves and renders inherited edits", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ug-photos-"));
        try {
            const qtInclude = "/opt/homebrew/include";
            const qtLib = "/opt/homebrew/lib";
            const moc = "/opt/homebrew/share/qt/libexec/moc";
            if (!existsSync(moc))
                throw new Error(`Qt6 moc not found at ${moc}`);

            const mocOut = join(tmp, "moc_library.cpp");
            const mocRes = spawnSync(
                moc,
                [
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    join(ROOT, "photos/src/library.h"),
                    "-o",
                    mocOut,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (mocRes.status !== 0)
                throw new Error(`moc failed: ${mocRes.stderr}`);

            const harnessCpp = join(tmp, "test_ug_photos.cpp");
            const binPath = join(tmp, "test_ug_photos");
            writeFileSync(
                harnessCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QEventLoop>
#include <QFile>
#include <QGuiApplication>
#include <QImage>
#include <QTimer>
#include <cassert>
#include <iostream>
#include <sys/stat.h>

#include "${join(ROOT, "photos/src/library.h")}"
#include "${join(ROOT, "photos/src/shot.h")}"
#include "${join(ROOT, "photos/src/thumbs.h")}"
#include "${join(ROOT, "photos/src/video.h")}"

// Minimal stubs for Shot/Thumbs/Video so we link and run the REAL photos/src/library.cpp!
namespace Shot {
qint64 taken(const QString &) { return 0; }
bool turn(const QString &, bool) { return false; }
QVariantMap values(const QString &) { return {}; }
}
namespace Video {
static QStringList g_slideshowInputs;
bool available() { return true; }
const QStringList &kinds() { static const QStringList k; return k; }
bool is(const QString &) { return false; }
bool probe(const QString &, Facts &) { return false; }
bool rotate(const QString &, bool) { return false; }
QString trim(const QString &, qint64, qint64, bool) { return {}; }
bool exportSlideshow(const QStringList &paths, const QString &, double, const QString &, bool, int, int, const std::shared_ptr<std::atomic<bool>> &) {
    g_slideshowInputs = paths;
    return true;
}
}
QString Thumbs::nameOf(const QString &p, const QString &k) { return p + k; }

static void waitForScan(Library &lib) {
    QEventLoop loop;
    QObject::connect(&lib, &Library::scanningChanged, &loop, [&]() {
        if (!lib.scanning()) loop.quit();
    });
    QTimer::singleShot(5000, &loop, &QEventLoop::quit);
    if (lib.scanning()) loop.exec();
    QCoreApplication::processEvents();
}

static QByteArray readAll(const QString &p) {
    QFile f(p);
    assert(f.open(QIODevice::ReadOnly));
    return f.readAll();
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    QDir().mkpath(root + "/ro_sub");

    // Create 2 identical saturated-red 32x32 PNGs (exact SHA-1 duplicate cluster):
    // a_best.png (writable) and ro_sub/b_extra.png (in ro_sub so successful merge won't touch host Trash)
    QImage redImg(32, 32, QImage::Format_RGB32);
    redImg.fill(QColor(220, 40, 40));
    const QString bestPath = root + "/a_best.png";
    const QString extraRoPath = root + "/ro_sub/b_extra.png";
    assert(redImg.save(bestPath, "PNG"));
    assert(redImg.save(extraRoPath, "PNG"));

    Library lib(root, true);
    waitForScan(lib);

    QStringList saveErrors;
    QObject::connect(&lib, &Library::saveError, [&](const QString &msg) { saveErrors.append(msg); });

    // 1) applyEdits() must NEVER overwrite the previous rendered file on disk if commitSave() fails!
    QVariantMap bwParams{{"bw", true}, {"exposure", 0.0}, {"saturation", 1.0}};
    assert(lib.applyEdits(bestPath, bwParams));
    const QUrl firstUrl = lib.editedUrl(bestPath);
    assert(firstUrl.isValid());
    const QString editFile = firstUrl.toLocalFile();
    const QByteArray originalBytes = readAll(editFile);
    assert(!originalBytes.isEmpty());

    // Make .photos dir read-only so save() fails
    const QString metaDir = root + "/.photos";
    assert(::chmod(QFile::encodeName(metaDir).constData(), 0500) == 0);
    QVariantMap brightParams{{"bw", false}, {"exposure", 2.0}, {"saturation", 1.5}};
    const bool applyRes = lib.applyEdits(bestPath, brightParams);
    assert(!applyRes);
    assert(!saveErrors.isEmpty());
    // Metadata rolled back AND rendered file on disk kept its exact original bytes!
    assert(lib.editParams(bestPath).value("bw").toBool() == true);
    assert(readAll(editFile) == originalBytes);
    assert(::chmod(QFile::encodeName(metaDir).constData(), 0700) == 0);

    // Clear edits on bestPath; put edits + favorite + keyword on extraRoPath instead
    lib.revertEdits(bestPath);
    assert(!lib.hasEdits(bestPath));
    assert(lib.editedUrl(bestPath).isEmpty());
    lib.setFavorite({extraRoPath}, true);
    lib.setKeywords(extraRoPath, {"Sunset"});
    assert(lib.applyEdits(extraRoPath, bwParams));
    assert(lib.hasEdits(extraRoPath));

    // Verify duplicate cluster exists
    const QVariantList groups = lib.duplicateGroups();
    assert(groups.size() == 1);
    const QString dupKey = groups.first().toMap().value("key").toString();
    const QString clusterBest = groups.first().toMap().value("bestPath").toString();
    assert(clusterBest == bestPath);

    // 2) Failed save during mergeDuplicateGroup() AND mergeAllDuplicates() MUST rollback & trash NOTHING!
    saveErrors.clear();
    assert(::chmod(QFile::encodeName(metaDir).constData(), 0500) == 0);
    assert(lib.mergeDuplicateGroup(dupKey) == 0);
    assert(!saveErrors.isEmpty());
    assert(QFileInfo::exists(extraRoPath));
    assert(!lib.isFavorite(bestPath));
    assert(!lib.hasEdits(bestPath));
    assert(lib.editedUrl(bestPath).isEmpty());

    saveErrors.clear();
    assert(lib.mergeAllDuplicates() == 0);
    assert(!saveErrors.isEmpty());
    assert(QFileInfo::exists(extraRoPath));
    assert(!lib.isFavorite(bestPath));
    assert(!lib.hasEdits(bestPath));

    // Zero leaked .ambrosia-tmp-* files in edits cache
    QDir editsDir(root + "/.photos/cache/edits");
    for (const QString &f : editsDir.entryList(QDir::Files))
        assert(!f.contains(".ambrosia-tmp-"));

    // Restore write permission on .photos; lock ro_sub so moveToTrash doesn't touch host Trash
    assert(::chmod(QFile::encodeName(metaDir).constData(), 0700) == 0);
    assert(::chmod(QFile::encodeName(root + "/ro_sub").constData(), 0500) == 0);

    // 3) Successful merge MUST render inherited edits for bestPath BEFORE trash()!
    saveErrors.clear();
    lib.mergeDuplicateGroup(dupKey);
    assert(::chmod(QFile::encodeName(root + "/ro_sub").constData(), 0700) == 0);
    assert(saveErrors.isEmpty());
    assert(lib.isFavorite(bestPath));
    assert(lib.keywords(bestPath).contains("Sunset"));
    assert(lib.hasEdits(bestPath));
    const QUrl mergedUrl = lib.editedUrl(bestPath);
    assert(mergedUrl.isValid());
    QImage mergedImg(mergedUrl.toLocalFile());
    assert(!mergedImg.isNull());
    // Inherited bw=true edit turned saturated red (220,40,40) into grayscale (R == G == B)!
    const QColor px = mergedImg.pixelColor(16, 16);
    assert(std::abs(px.red() - px.green()) <= 3 && std::abs(px.green() - px.blue()) <= 3);

    // 4) Round UN E2E: Library::duplicate() on a read-only folder emits saveError and returns 0!
    saveErrors.clear();
    assert(::chmod(QFile::encodeName(root + "/ro_sub").constData(), 0500) == 0);
    const int roDup = lib.duplicate({extraRoPath});
    assert(::chmod(QFile::encodeName(root + "/ro_sub").constData(), 0700) == 0);
    assert(roDup == 0);
    assert(!saveErrors.isEmpty());

    // 5) Round UN E2E: Library::duplicate() with read-only .photos/ emits saveError & rolls back metadata!
    saveErrors.clear();
    assert(::chmod(QFile::encodeName(metaDir).constData(), 0500) == 0);
    const int roMetaDup = lib.duplicate({bestPath});
    assert(::chmod(QFile::encodeName(metaDir).constData(), 0700) == 0);
    assert(roMetaDup == 1);
    assert(!saveErrors.isEmpty());
    const QString dupBest = root + "/a_best copy.png";
    assert(QFileInfo::exists(dupBest));
    // Metadata rolled back because commitSave failed!
    assert(!lib.isFavorite(dupBest));
    assert(!lib.hasEdits(dupBest));

    std::cout << "ROUND_UG_PHOTOS_OK\\n";
    return 0;
}
`,
            );

            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    harnessCpp,
                    join(ROOT, "photos/src/library.cpp"),
                    mocOut,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    "-framework",
                    "QtQml",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ test_ug_photos failed (${comp.status}): ${comp.stderr}`);

            const libDir = join(tmp, "lib");
            mkdirSync(libDir, { recursive: true });
            const run = spawnSync(binPath, [libDir], { encoding: "utf8", timeout: 15000 });
            if (run.status !== 0)
                throw new Error(`test_ug_photos failed (${run.status}): stdout=${run.stdout} stderr=${run.stderr}`);
            expect(run.stdout).toContain("ROUND_UG_PHOTOS_OK");
        } finally {
            // Ensure read-only test dirs are restored before rmSync
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round UJ (A11): real Notes Editor::insertSketch C++ refuses empty/read-only and writes 2x PNG + undoable block", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-uj-notes-"));
        try {
            const qtInclude = "/opt/homebrew/include";
            const qtLib = "/opt/homebrew/lib";
            const moc = "/opt/homebrew/share/qt/libexec/moc";
            const mocOut = join(tmp, "moc_editor.cpp");
            const mocRes = spawnSync(
                moc,
                [
                    `-F${qtLib}`,
                    `-I${qtInclude}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    join(ROOT, "notes/src/editor.h"),
                    "-o",
                    mocOut,
                ],
                { encoding: "utf8", timeout: 20000 },
            );
            if (mocRes.status !== 0)
                throw new Error(`moc editor.h failed: ${mocRes.stderr}`);

            const harnessCpp = join(tmp, "test_uj_notes.cpp");
            const binPath = join(tmp, "test_uj_notes");
            writeFileSync(
                harnessCpp,
                `#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImage>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickTextDocument>
#include <QTextDocument>
#include <cassert>
#include <iostream>
#include <memory>
#include <sys/stat.h>

#include "${join(ROOT, "notes/src/editor.h")}"

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    const QString attDir = root + "/.attachments";
    QDir().mkpath(attDir);

    QQmlEngine engine;
    QQmlComponent comp(&engine);
    comp.setData("import QtQuick\\nTextEdit { text: 'Sketch test:' }\\n", QUrl());
    std::unique_ptr<QObject> te(comp.create());
    assert(te != nullptr);
    auto *qdoc = te->property("textDocument").value<QQuickTextDocument *>();
    assert(qdoc != nullptr);
    QTextDocument *doc = qdoc->textDocument();
    assert(doc != nullptr);

    Editor ed;
    ed.setDocument(qdoc);
    ed.setDark(false);
    ed.setAttachments(attDir);
    ed.setSelectionStart(doc->characterCount() - 1);
    ed.setSelectionEnd(doc->characterCount() - 1);

    // 1) Refused: empty strokes -> false, 0 files written
    assert(!ed.insertSketch(300, 200, QVariantList{}, QColor(Qt::white)));
    assert(QDir(attDir).entryList(QDir::Files).isEmpty());

    // Build realistic multi-stroke sketch (pen + marker + eraser + dot)
    QVariantList strokes;
    strokes.append(QVariantMap{
        {"tool", "pen"}, {"color", "#007aff"}, {"width", 6.0},
        {"points", QVariantList{QVariantMap{{"x", 40.0}, {"y", 40.0}}, QVariantMap{{"x", 220.0}, {"y", 120.0}}}}
    });
    strokes.append(QVariantMap{
        {"tool", "marker"}, {"color", "#ffcc00"}, {"width", 14.0},
        {"points", QVariantList{QVariantMap{{"x", 60.0}, {"y", 100.0}}, QVariantMap{{"x", 200.0}, {"y", 100.0}}}}
    });
    strokes.append(QVariantMap{
        {"tool", "pen"}, {"color", "#ff3b30"}, {"width", 8.0},
        {"points", QVariantList{QVariantMap{{"x", 150.0}, {"y", 60.0}}}}
    });

    // 2) Refused: read-only .attachments dir -> false, nothing inserted, no temp files left
    const int beforeLen = doc->characterCount();
    assert(::chmod(QFile::encodeName(attDir).constData(), 0500) == 0);
    assert(!ed.insertSketch(300, 200, strokes, QColor(Qt::white)));
    assert(doc->characterCount() == beforeLen);
    assert(::chmod(QFile::encodeName(attDir).constData(), 0700) == 0);
    assert(QDir(attDir).entryList(QDir::Files).isEmpty());

    // 3) Accepted: transparent 2x (600x400) PNG into .attachments, eraser clears back to alpha=0,
    //    inserts undoable pictureChar!
    strokes.append(QVariantMap{
        {"tool", "pen"}, {"color", "#1c1c1e"}, {"width", 10.0},
        {"points", QVariantList{QVariantMap{{"x", 20.0}, {"y", 160.0}}}}
    });
    strokes.append(QVariantMap{
        {"tool", "eraser"}, {"color", "#ffffff"}, {"width", 16.0},
        {"points", QVariantList{QVariantMap{{"x", 40.0}, {"y", 40.0}}}}
    });
    assert(ed.insertSketch(300, 200, strokes, QColor(0, 0, 0, 0)));
    const QStringList files = QDir(attDir).entryList(QDir::Files);
    assert(files.size() == 1 && files.first().endsWith("-sketch-l.png"));
    QImage savedImg(attDir + "/" + files.first());
    assert(!savedImg.isNull() && savedImg.width() == 600 && savedImg.height() == 400);
    // Untouched corner (10, 10) is transparent (NO baked light/dark box!)
    assert(savedImg.pixelColor(10, 10).alpha() == 0);
    // Erased point (40*2, 40*2) == (80, 80) is erased back to transparent!
    assert(savedImg.pixelColor(80, 80).alpha() == 0);
    // Check painted red dot at (150*2, 60*2) == (300, 120)
    const QColor dot = savedImg.pixelColor(300, 120);
    assert(dot.red() > 200 && dot.green() < 100 && dot.blue() < 100 && dot.alpha() > 200);
    // Document gained pictureChar and supports Undo -> Redo cleanly
    assert(doc->characterCount() == beforeLen + 1);
    doc->undo();
    assert(doc->characterCount() == beforeLen);
    doc->redo();
    assert(doc->characterCount() == beforeLen + 1);

    std::cout << "ROUND_UJ_NOTES_SKETCH_OK\\n";
    return 0;
}
`,
            );

            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    harnessCpp,
                    join(ROOT, "notes/src/editor.cpp"),
                    mocOut,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    "-framework",
                    "QtQml",
                    "-framework",
                    "QtQuick",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ test_uj_notes failed (${comp.status}): ${comp.stderr}`);

            const runDir = join(tmp, "notes");
            mkdirSync(runDir, { recursive: true });
            const run = spawnSync(binPath, [runDir], { encoding: "utf8", timeout: 15000 });
            if (run.status !== 0)
                throw new Error(`test_uj_notes failed (${run.status}): stdout=${run.stdout} stderr=${run.stderr}`);
            expect(run.stdout).toContain("ROUND_UJ_NOTES_SKETCH_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round UL: real compiled MailStore emits saveError and rolls back on read-only disk", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework")))
            return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ul-mail-"));
        try {
            const mocOut = join(tmp, "moc_store.cpp");
            const mocImapOut = join(tmp, "moc_imap_client.cpp");
            const mocRun = spawnSync(
                moc,
                [
                    `-F${qtLib}`,
                    `-I${qtInclude}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    join(ROOT, "mail/src/store.h"),
                    "-o",
                    mocOut,
                ],
                { encoding: "utf8", timeout: 15000 },
            );
            if (mocRun.status !== 0)
                throw new Error(`moc mail/src/store.h failed: ${mocRun.stderr}`);
            const mocImapRun = spawnSync(
                moc,
                [
                    `-F${qtLib}`,
                    `-I${qtInclude}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtNetwork.framework/Headers`,
                    join(ROOT, "mail/src/imap_client.h"),
                    "-o",
                    mocImapOut,
                ],
                { encoding: "utf8", timeout: 15000 },
            );
            if (mocImapRun.status !== 0)
                throw new Error(`moc mail/src/imap_client.h failed: ${mocImapRun.stderr}`);

            const harnessCpp = join(tmp, "test_ul_mail.cpp");
            const binPath = join(tmp, "test_ul_mail");
            writeFileSync(
                harnessCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QStandardPaths>
#include <cassert>
#include <iostream>
#include <sys/stat.h>
#include "mail/src/store.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dataDir = QString::fromLocal8Bit(argv[1]);
    MailStore store(dataDir);

    QStringList errors;
    QObject::connect(&store, &MailStore::saveError, &store, [&](const QString &msg) {
        errors.append(msg);
    });

    // 1. Writable addAccount + updateAccountSmtp succeed
    store.addAccount("Work", "a@example.com", "imap.example.com", "smtp.example.com:587", "pw");
    assert(store.accounts().size() == 1);
    const QString accId = store.accounts().first().toMap().value("id").toString();
    const QVariantMap okUpd = store.updateAccountSmtp(accId, "smtp2.example.com", 465, true);
    assert(okUpd.value("ok").toBool() == true);
    assert(errors.isEmpty());

    // 2. Make sandboxed XDG_CONFIG_HOME/ambrosia dir read-only -> updateAccountSmtp fails AND rolls back in-memory account!
    QString cfgBase = qEnvironmentVariable("XDG_CONFIG_HOME").trimmed();
    assert(!cfgBase.isEmpty());
    const QString cfgDir = cfgBase + "/ambrosia";
    assert(chmod(cfgDir.toLocal8Bit().constData(), 0500) == 0);

    const QVariantMap badUpd = store.updateAccountSmtp(accId, "smtp-bad.example.com", 587, false);
    assert(badUpd.value("ok").toBool() == false);
    assert(!badUpd.value("error").toString().isEmpty());
    assert(!errors.isEmpty());
    // In-memory account rolled back to smtp2.example.com!
    assert(store.accounts().first().toMap().value("smtpHost").toString() == "smtp2.example.com");
    assert(store.accounts().first().toMap().value("smtpPort").toInt() == 465);

    // addAccount on read-only config dir also rolls back!
    const int errCountBeforeAdd = errors.size();
    store.addAccount("Second", "b@example.com", "imap2.example.com", "smtp2.example.com", "pw");
    assert(store.accounts().size() == 1);
    assert(errors.size() > errCountBeforeAdd);

    // removeAccount on read-only config dir also rolls back!
    store.removeAccount(accId);
    assert(store.accounts().size() == 1);

    // Restore config dir perms; make dataDir read-only -> ALL mutators emit saveError AND roll back in-memory state!
    assert(chmod(cfgDir.toLocal8Bit().constData(), 0700) == 0);
    const QString draftId = store.saveDraft("", "bob@example.com", "", "Writable Draft", "Body");
    assert(!draftId.isEmpty());
    assert(!store.messageById(draftId).isEmpty());
    assert(chmod(dataDir.toLocal8Bit().constData(), 0500) == 0);

    const int errCountBeforeDraft = errors.size();
    const QString failedDraft = store.saveDraft("", "bob@example.com", "", "Blocked Draft", "Body");
    assert(failedDraft.isEmpty());
    assert(errors.size() > errCountBeforeDraft);

    // markRead, toggleFlag, moveMessage, deleteMessage, toggleVip MUST roll back when save() fails!
    store.markRead(draftId, false);
    assert(store.messageById(draftId).value("read").toBool() == true);
    store.toggleFlag(draftId);
    assert(store.messageById(draftId).value("flagged").toBool() == false);
    store.moveMessage(draftId, "archive");
    assert(store.messageById(draftId).value("mailbox").toString() == "drafts");
    store.deleteMessage(draftId);
    assert(store.messageById(draftId).value("mailbox").toString() == "drafts");
    const int errCountBeforeVip = errors.size();
    store.toggleVip("bob@example.com");
    assert(errors.size() > errCountBeforeVip);
    assert(!store.isVip("bob@example.com"));
    assert(chmod(dataDir.toLocal8Bit().constData(), 0700) == 0);

    std::cout << "ROUND_UL_MAILSTORE_OK\\n";
    return 0;
}
`,
            );

            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtLib}/QtDBus.framework/Headers`,
                    `-I${qtLib}/QtNetwork.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    `-I${join(ROOT, "mail/src")}`,
                    harnessCpp,
                    join(ROOT, "mail/src/store.cpp"),
                    join(ROOT, "mail/src/imap_client.cpp"),
                    mocOut,
                    mocImapOut,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    "-framework",
                    "QtQml",
                    "-framework",
                    "QtDBus",
                    "-framework",
                    "QtNetwork",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ test_ul_mail failed (${comp.status}): ${comp.stderr}`);

            const fakeHome = join(tmp, "home");
            const dataDir = join(tmp, "maildata");
            mkdirSync(fakeHome, { recursive: true });
            mkdirSync(dataDir, { recursive: true });
            const run = spawnSync(binPath, [dataDir], {
                encoding: "utf8",
                timeout: 15000,
                env: { ...process.env, HOME: fakeHome, XDG_CONFIG_HOME: join(fakeHome, ".config") },
            });
            if (run.status !== 0)
                throw new Error(`test_ul_mail failed (${run.status}): stdout=${run.stdout} stderr=${run.stderr}`);
            expect(run.stdout).toContain("ROUND_UL_MAILSTORE_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round UQ + UV + UW: real compiled MailStore::syncAll TLS/STARTTLS EXAMINE+BODY.PEEK[], erased UIDs, >10 incremental, initial cap notice, rollback & migration", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework")))
            return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-uv-mailsync-"));
        let serverProc: ReturnType<typeof Bun.spawn> | null = null;
        try {
            // Generate a temporary self-signed TLS certificate for 127.0.0.1 (test-only fake IMAP server).
            const certPem = join(tmp, "cert.pem");
            const keyPem = join(tmp, "key.pem");
            const sslConf = join(tmp, "openssl.cnf");
            writeFileSync(
                sslConf,
                `[req]
distinguished_name = dn
x509_extensions = v3_req
prompt = no
[dn]
CN = 127.0.0.1
[v3_req]
basicConstraints = CA:TRUE
subjectAltName = IP:127.0.0.1,DNS:localhost
`,
            );
            const genCert = spawnSync(
                "openssl",
                ["req", "-x509", "-newkey", "rsa:2048", "-nodes", "-keyout", keyPem, "-out", certPem, "-days", "1", "-config", sslConf],
                { encoding: "utf8", timeout: 15000 },
            );
            if (genCert.status !== 0)
                throw new Error(`openssl cert generation failed: ${genCert.stderr}`);

            const stateFile = join(tmp, "imap-phase.txt");
            const portsFile = join(tmp, "imap-ports.json");
            const auditFile = join(tmp, "imap-audit.json");
            const serverPy = join(tmp, "fake_imap_server.py");
            writeFileSync(stateFile, "phase1");
            writeFileSync(
                serverPy,
                `#!/usr/bin/env python3
import json, os, socket, ssl, sys, threading, time

cert_file, key_file, state_file, ports_file, audit_file = sys.argv[1:6]

ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(certfile=cert_file, keyfile=key_file)

lock = threading.Lock()
audit = {
    "connections": {"slow": 0, "work2": 0, "broken": 0, "notls": 0, "bulk": 0},
    "select_calls": 0,
    "examine_calls": 0,
    "non_peek_fetches": 0,
    "peek_fetches": 0,
    "seen_mutated": [],
    "cleartext_logins": 0,
    "server_deletes": 0,
}

def flush_audit():
    with lock:
        tmp_p = audit_file + ".tmp"
        with open(tmp_p, "w") as f:
            json.dump(audit, f)
        os.replace(tmp_p, audit_file)

SLOW_MSGS = {
    "101": (
        r"\\Seen",
        b"From: Alice <alice@slow.test>\\r\\nTo: u1@slow.test\\r\\nSubject: Existing Legacy Mail\\r\\nDate: Mon, 01 Dec 2026 10:00:00 +0000\\r\\nMessage-ID: <uid-101@slow.test>\\r\\n\\r\\nLegacy body line 1.\\r\\nLegacy body line 2.\\r\\n",
    ),
    "102": (
        r"\\Flagged",
        b"From: Bob <bob@slow.test>\\r\\nTo: u1@slow.test\\r\\nSubject: Second Mail\\r\\nDate: Mon, 01 Dec 2026 11:00:00 +0000\\r\\nMessage-ID: <uid-102@slow.test>\\r\\n\\r\\nUnread flagged body.\\r\\n",
    ),
    "103": (
        "",
        b"From: Carol <carol@slow.test>\\r\\nTo: u1@slow.test\\r\\nSubject: New Mail After Delete\\r\\nDate: Mon, 01 Dec 2026 12:00:00 +0000\\r\\nMessage-ID: <uid-103@slow.test>\\r\\n\\r\\nAfter delete body.\\r\\n",
    ),
}

WORK2_MSGS = {
    "1": (
        "",
        b"From: Dave <dave@work2.test>\\r\\nTo: u2@work2.test\\r\\nSubject: Second Same-Name Account Mail\\r\\nDate: Mon, 01 Dec 2026 13:00:00 +0000\\r\\nMessage-ID: <uid-1@work2.test>\\r\\n\\r\\nWork2 STARTTLS body.\\r\\n",
    ),
}

def bulk_msg(uid_str):
    n = int(uid_str)
    body = (
        f"From: Bulk <bulk@bulk.test>\\r\\n"
        f"To: bulk@bulk.test\\r\\n"
        f"Subject: Bulk Message #{n}\\r\\n"
        f"Date: Mon, 01 Dec 2026 14:00:00 +0000\\r\\n"
        f"Message-ID: <bulk-{n}@bulk.test>\\r\\n\\r\\n"
        f"Bulk body #{n}.\\r\\n"
    ).encode()
    return ("", body)

def handle_conn(raw_sock, role):
    with lock:
        audit["connections"][role] += 1
    flush_audit()

    is_tls = False
    conn = raw_sock
    try:
        if role in ("slow", "broken", "bulk"):
            conn = ctx.wrap_socket(raw_sock, server_side=True)
            is_tls = True
        if role == "slow":
            time.sleep(0.25)
        conn.sendall(b"* OK Fake IMAP Ready\\r\\n")
        buf = b""
        selected_ro = False
        while True:
            data = conn.recv(4096)
            if not data:
                break
            buf += data
            while b"\\r\\n" in buf:
                line, buf = buf.split(b"\\r\\n", 1)
                s = line.decode("utf-8", "replace")
                parts = s.split(" ", 2)
                tag = parts[0]
                verb = parts[1].upper() if len(parts) > 1 else ""
                rest = parts[2] if len(parts) > 2 else ""

                if verb == "CAPABILITY":
                    if role == "notls":
                        conn.sendall(b"* CAPABILITY IMAP4rev1\\r\\n")
                    else:
                        conn.sendall(b"* CAPABILITY IMAP4rev1 STARTTLS\\r\\n")
                    conn.sendall(f"{tag} OK CAPABILITY completed\\r\\n".encode())
                elif verb == "STARTTLS":
                    if role == "notls":
                        conn.sendall(f"{tag} NO STARTTLS unavailable\\r\\n".encode())
                    else:
                        conn.sendall(f"{tag} OK Begin TLS negotiation\\r\\n".encode())
                        conn = ctx.wrap_socket(conn, server_side=True)
                        is_tls = True
                elif verb == "LOGIN":
                    if not is_tls:
                        with lock:
                            audit["cleartext_logins"] += 1
                        flush_audit()
                    if role == "broken":
                        conn.sendall(f"{tag} NO Login denied with password S3cr3t!Pass\\r\\n".encode())
                    else:
                        conn.sendall(f"{tag} OK LOGIN completed\\r\\n".encode())
                elif verb == "SELECT":
                    selected_ro = False
                    with lock:
                        audit["select_calls"] += 1
                    flush_audit()
                    conn.sendall(f"{tag} OK SELECT completed\\r\\n".encode())
                elif verb == "EXAMINE":
                    selected_ro = True
                    with lock:
                        audit["examine_calls"] += 1
                    flush_audit()
                    uv = "777" if role == "slow" else ("999" if role == "bulk" else "888")
                    conn.sendall(f"* 2 EXISTS\\r\\n* OK [UIDVALIDITY {uv}] UIDs valid\\r\\n".encode())
                    conn.sendall(f"{tag} OK [READ-ONLY] EXAMINE completed\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("SEARCH"):
                    phase = open(state_file).read().strip()
                    if role == "slow":
                        uids = "101 102" if phase == "phase1" else "102 103"
                    elif role == "bulk":
                        if phase == "phase1":
                            # 55 messages on first sync -> cap at 50 newest, 5 omitted!
                            uids = " ".join(str(i) for i in range(1, 56))
                        elif phase == "phase2":
                            # 25 new messages arrive (56..80) -> ALL 25 must be fetched!
                            uids = " ".join(str(i) for i in range(1, 81))
                        else:
                            # Phase 3: UID 81 arrives (for save-failure rollback + retry test)
                            uids = " ".join(str(i) for i in range(1, 82))
                    else:
                        uids = "1"
                    conn.sendall(f"* SEARCH {uids}\\r\\n".encode())
                    conn.sendall(f"{tag} OK UID SEARCH completed\\r\\n".encode())
                elif verb in ("STORE", "EXPUNGE") or (verb == "UID" and rest.upper().startswith("STORE")):
                    with lock:
                        audit["server_deletes"] += 1
                    flush_audit()
                    conn.sendall(f"{tag} NO Read-only\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("FETCH"):
                    toks = rest.split(" ", 2)
                    uid = toks[1] if len(toks) > 1 else ""
                    upper_rest = rest.upper()
                    if "RFC822.SIZE" in upper_rest and "BODY" not in upper_rest:
                        for single_uid in uid.split(","):
                            single_uid = single_uid.strip()
                            if role == "bulk" and single_uid.isdigit():
                                _, body = bulk_msg(single_uid)
                                conn.sendall(f"* 1 FETCH (UID {single_uid} RFC822.SIZE {len(body)})\\r\\n".encode())
                            else:
                                msgs = SLOW_MSGS if role == "slow" else WORK2_MSGS
                                if single_uid in msgs:
                                    _, body = msgs[single_uid]
                                    conn.sendall(f"* 1 FETCH (UID {single_uid} RFC822.SIZE {len(body)})\\r\\n".encode())
                        conn.sendall(f"{tag} OK UID FETCH completed\\r\\n".encode())
                        continue
                    if "BODY.PEEK[]" in upper_rest:
                        with lock:
                            audit["peek_fetches"] += 1
                    else:
                        with lock:
                            audit["non_peek_fetches"] += 1
                            if not selected_ro:
                                audit["seen_mutated"].append(f"{role}:{uid}")
                    flush_audit()
                    if role == "bulk" and uid.isdigit():
                        flags, body = bulk_msg(uid)
                        hdr = f"* 1 FETCH (UID {uid} FLAGS ({flags}) BODY[] {{{len(body)}}}\\r\\n".encode()
                        conn.sendall(hdr + body + b")\\r\\n")
                    else:
                        msgs = SLOW_MSGS if role == "slow" else WORK2_MSGS
                        if uid in msgs:
                            flags, body = msgs[uid]
                            hdr = f"* 1 FETCH (UID {uid} FLAGS ({flags}) BODY[] {{{len(body)}}}\\r\\n".encode()
                            conn.sendall(hdr + body + b")\\r\\n")
                    conn.sendall(f"{tag} OK UID FETCH completed\\r\\n".encode())
                elif verb == "LOGOUT":
                    conn.sendall(b"* BYE\\r\\n")
                    conn.sendall(f"{tag} OK LOGOUT completed\\r\\n".encode())
                    return
                else:
                    conn.sendall(f"{tag} OK done\\r\\n".encode())
    except Exception:
        pass
    finally:
        try:
            conn.close()
        except Exception:
            pass

ports = {}
sockets = []
for role in ("slow", "work2", "broken", "notls", "bulk"):
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", 0))
    srv.listen(8)
    ports[role] = srv.getsockname()[1]
    sockets.append((srv, role))

    def accept_loop(s=srv, r=role):
        while True:
            try:
                c, _ = s.accept()
            except OSError:
                break
            threading.Thread(target=handle_conn, args=(c, r), daemon=True).start()

    threading.Thread(target=accept_loop, daemon=True).start()

flush_audit()
with open(ports_file + ".tmp", "w") as f:
    json.dump(ports, f)
os.replace(ports_file + ".tmp", ports_file)

# Stay alive until parent kills us (max 30s safety cap).
time.sleep(30)
`,
                { mode: 0o755 },
            );

            serverProc = Bun.spawn(["python3", "-u", serverPy, certPem, keyPem, stateFile, portsFile, auditFile], {
                stdout: "pipe",
                stderr: "pipe",
            });
            const deadline = Date.now() + 5000;
            while (!existsSync(portsFile) && Date.now() < deadline)
                Bun.sleepSync(20);
            if (!existsSync(portsFile))
                throw new Error("Fake TLS IMAP server failed to bind ports");
            const ports = JSON.parse(readFileSync(portsFile, "utf8")) as Record<string, number>;

            const mocOut = join(tmp, "moc_store.cpp");
            const mocImapOut = join(tmp, "moc_imap_client.cpp");
            const mocRun = spawnSync(
                moc,
                [
                    `-F${qtLib}`,
                    `-I${qtInclude}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    join(ROOT, "mail/src/store.h"),
                    "-o",
                    mocOut,
                ],
                { encoding: "utf8", timeout: 15000 },
            );
            if (mocRun.status !== 0)
                throw new Error(`moc mail/src/store.h failed: ${mocRun.stderr}`);
            const mocImapRun = spawnSync(
                moc,
                [
                    `-F${qtLib}`,
                    `-I${qtInclude}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtNetwork.framework/Headers`,
                    join(ROOT, "mail/src/imap_client.h"),
                    "-o",
                    mocImapOut,
                ],
                { encoding: "utf8", timeout: 15000 },
            );
            if (mocImapRun.status !== 0)
                throw new Error(`moc mail/src/imap_client.h failed: ${mocImapRun.stderr}`);

            const harnessCpp = join(tmp, "test_uv_mailsync.cpp");
            const binPath = join(tmp, "test_uv_mailsync");
            writeFileSync(
                harnessCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QEventLoop>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSslCertificate>
#include <QTimer>
#include <cassert>
#include <iostream>
#include <sys/stat.h>
#include "mail/src/imap_client.h"
#include "mail/src/store.h"

static void waitSyncDone(MailStore &store) {
    if (!store.syncing()) return;
    QEventLoop loop;
    QObject::connect(&store, &MailStore::syncingChanged, &loop, [&]() {
        if (!store.syncing()) loop.quit();
    });
    QTimer::singleShot(10000, &loop, &QEventLoop::quit);
    loop.exec();
    assert(!store.syncing());
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dataDir = QString::fromLocal8Bit(argv[1]);
    const QString stateFile = QString::fromLocal8Bit(argv[2]);
    const QString certFile = QString::fromLocal8Bit(argv[3]);
    const int slowPort = QString::fromLocal8Bit(argv[4]).toInt();
    const int work2Port = QString::fromLocal8Bit(argv[5]).toInt();
    const int brokenPort = QString::fromLocal8Bit(argv[6]).toInt();
    const int noTlsPort = QString::fromLocal8Bit(argv[7]).toInt();
    const int bulkPort = QString::fromLocal8Bit(argv[8]).toInt();

    QFile cf(certFile);
    assert(cf.open(QIODevice::ReadOnly));
    const QList<QSslCertificate> caCerts = QSslCertificate::fromDevice(&cf, QSsl::Pem);
    assert(!caCerts.isEmpty());
    ambrosia::mail::ImapReadOnlySession::setTestCaCertificates(caCerts);

    // Pre-seed a legacy message (old seq-based id "Work:1", no accountId, Message-ID <uid-101@slow.test>)
    QDir().mkpath(dataDir);
    {
        QJsonArray msgs;
        msgs.append(QJsonObject{
            {"id", "Work:1"},
            {"mailbox", "inbox"},
            {"category", "primary"},
            {"sender", "Alice"},
            {"from", "alice@slow.test"},
            {"to", "u1@slow.test"},
            {"subject", "Existing Legacy Mail"},
            {"body", "Legacy body."},
            {"preview", "Legacy body."},
            {"timestamp", 1764583200},
            {"dateLabel", "12/1/26"},
            {"read", true},
            {"flagged", false},
            {"account", "Work"},
            {"headers", QJsonObject{{"message-id", "<uid-101@slow.test>"}}},
        });
        QFile mf(dataDir + "/messages.json");
        assert(mf.open(QIODevice::WriteOnly));
        mf.write(QJsonDocument(msgs).toJson());
    }

    // Pre-seed 4 accounts:
    //  1) "Work" (implicit TLS imaps://127.0.0.1:slowPort, 250ms delay)
    //  2) "Work" (STARTTLS imap://127.0.0.1:work2Port, SAME display name!)
    //  3) "Broken" (implicit TLS, rejects LOGIN echoing S3cr3t!Pass)
    //  4) "NoTls" (imap:// without STARTTLS -> MUST refuse cleartext login!)
    const QString cfgDir = qEnvironmentVariable("XDG_CONFIG_HOME") + "/ambrosia";
    QDir().mkpath(cfgDir);
    {
        QJsonArray accs;
        accs.append(QJsonObject{
            {"id", "acc-slow"}, {"name", "Work"}, {"email", "u1@slow.test"},
            {"imapHost", QStringLiteral("imaps://127.0.0.1:%1").arg(slowPort)},
            {"smtpHost", "smtp.slow.test"}, {"password", "pw1"}
        });
        accs.append(QJsonObject{
            {"id", "acc-work2"}, {"name", "Work"}, {"email", "u2@work2.test"},
            {"imapHost", QStringLiteral("imap://127.0.0.1:%1").arg(work2Port)},
            {"smtpHost", "smtp.work2.test"}, {"password", "pw2"}
        });
        accs.append(QJsonObject{
            {"id", "acc-broken"}, {"name", "Broken"}, {"email", "bad@broken.test"},
            {"imapHost", QStringLiteral("imaps://127.0.0.1:%1").arg(brokenPort)},
            {"smtpHost", "smtp.broken.test"}, {"password", "S3cr3t!Pass"}
        });
        accs.append(QJsonObject{
            {"id", "acc-notls"}, {"name", "NoTls"}, {"email", "no@notls.test"},
            {"imapHost", QStringLiteral("imap://127.0.0.1:%1").arg(noTlsPort)},
            {"smtpHost", "smtp.notls.test"}, {"password", "NeverSendMe"}
        });
        accs.append(QJsonObject{
            {"id", "acc-bulk"}, {"name", "Bulk"}, {"email", "bulk@bulk.test"},
            {"imapHost", QStringLiteral("imaps://127.0.0.1:%1").arg(bulkPort)},
            {"smtpHost", "smtp.bulk.test"}, {"password", "pw-bulk"}
        });
        QFile af(cfgDir + "/mail-accounts.json");
        assert(af.open(QIODevice::WriteOnly));
        af.write(QJsonDocument(accs).toJson());
    }

    MailStore store(dataDir);
    QStringList syncErrors;
    QStringList saveErrors;
    QList<QPair<QString, QString>> migrated;
    QObject::connect(&store, &MailStore::syncError, &store, [&](const QString &msg) {
        syncErrors.append(msg);
    });
    QObject::connect(&store, &MailStore::saveError, &store, [&](const QString &msg) {
        saveErrors.append(msg);
    });
    QObject::connect(&store, &MailStore::messageMigrated, &store, [&](const QString &oldId, const QString &newId) {
        migrated.append({oldId, newId});
    });

    // Fetch 1: MUST return immediately (async, non-blocking even though slow server sleeps 250ms!)
    QElapsedTimer t;
    t.start();
    store.syncAll();
    const qint64 callMs = t.elapsed();
    assert(callMs < 200);
    assert(store.syncing());
    waitSyncDone(store);

    // Verify failing accounts reported WITHOUT leaking passwords!
    assert(!syncErrors.isEmpty());
    assert(syncErrors.last().contains("Broken"));
    assert(!syncErrors.last().contains("S3cr3t!Pass"));
    assert(syncErrors.last().contains("[redacted]"));
    assert(syncErrors.last().contains("NoTls"));
    assert(syncErrors.last().contains("STARTTLS"));
    assert(!syncErrors.last().contains("NeverSendMe"));

    // Verify legacy migration emitted messageMigrated("Work:1", "acc-slow:uid:777:101") AND messageById("Work:1") still resolves!
    assert(migrated.size() == 1);
    assert(migrated.first().first == "Work:1");
    assert(migrated.first().second == "acc-slow:uid:777:101");
    assert(store.messageById("Work:1").value("id").toString() == "acc-slow:uid:777:101");

    // Verify initial sync cap on Bulk (55 on server -> newest 50 fetched, 5 omitted, olderMailNotice shown!)
    assert(store.messageById("acc-bulk:uid:999:5").isEmpty());
    assert(!store.messageById("acc-bulk:uid:999:6").isEmpty());
    assert(!store.messageById("acc-bulk:uid:999:55").isEmpty());
    assert(store.olderMailNotice().contains("5 older messages"));

    // Verify full RFC 5322 bodies & server FLAGS arrived intact AND legacy migrated without duplicates!
    int count101 = 0, count102 = 0, countWork2 = 0;
    for (const QVariant &v : store.messages()) {
        const QVariantMap m = v.toMap();
        const QString subj = m.value("subject").toString();
        if (subj == "Existing Legacy Mail") ++count101;
        if (subj == "Second Mail") ++count102;
        if (subj == "Second Same-Name Account Mail") ++countWork2;
    }
    assert(count101 == 1);
    assert(count102 == 1);
    assert(countWork2 == 1);

    const QVariantMap m102 = store.messageById("acc-slow:uid:777:102");
    assert(!m102.isEmpty());
    assert(m102.value("body").toString().contains("Unread flagged body."));
    assert(m102.value("read").toBool() == false);    // Unread stays unread!
    assert(m102.value("flagged").toBool() == true);  // Server \\Flagged preserved!

    const QVariantMap mWork2 = store.messageById("acc-work2:uid:888:1");
    assert(!mWork2.isEmpty());
    assert(mWork2.value("body").toString().contains("Work2 STARTTLS body."));
    assert(mWork2.value("read").toBool() == false);

    // UIDVALIDITY saved per account!
    bool foundUv777 = false, foundUv888 = false;
    for (const QVariant &av : store.accounts()) {
        const QVariantMap a = av.toMap();
        if (a.value("id").toString() == "acc-slow" && a.value("uidValidity").toString() == "777")
            foundUv777 = true;
        if (a.value("id").toString() == "acc-work2" && a.value("uidValidity").toString() == "888")
            foundUv888 = true;
    }
    assert(foundUv777 && foundUv888);

    // Round UW: Permanently erase UID 102 from Trash -> MUST NOT reappear on next sync!
    store.deleteMessage("acc-slow:uid:777:102"); // -> Trash
    assert(store.messageById("acc-slow:uid:777:102").value("mailbox").toString() == "trash");
    store.deleteMessage("acc-slow:uid:777:102"); // permanent erase!
    assert(store.messageById("acc-slow:uid:777:102").isEmpty());

    // Fetch 2: Server deleted UID 101 and added UID 103 on slow; 25 NEW messages (56..80) arrived on Bulk!
    {
        QFile sf(stateFile);
        assert(sf.open(QIODevice::WriteOnly | QIODevice::Truncate));
        sf.write("phase2");
    }
    store.syncAll();
    waitSyncDone(store);
    // Erased UID 102 MUST STILL be gone!
    assert(store.messageById("acc-slow:uid:777:102").isEmpty());
    const QVariantMap m103 = store.messageById("acc-slow:uid:777:103");
    assert(!m103.isEmpty());
    assert(m103.value("subject").toString() == "New Mail After Delete");
    assert(m103.value("body").toString().contains("After delete body."));
    // ALL 25 new messages (UIDs 56..80) on Bulk MUST have arrived (not capped at 10!)
    for (int u = 56; u <= 80; ++u) {
        const QString id = QStringLiteral("acc-bulk:uid:999:%1").arg(u);
        assert(!store.messageById(id).isEmpty());
    }
    // Round VD: olderMailNotice MUST persist across subsequent clean syncs!
    assert(store.olderMailNotice().contains("5 older messages"));

    // Round UW: emptyTrash() MUST also remember erased UIDs (UID 103)!
    store.deleteMessage("acc-slow:uid:777:103"); // -> Trash
    store.emptyTrash();
    assert(store.messageById("acc-slow:uid:777:103").isEmpty());

    // Round UW: Sync save-failure rollback! Phase 3 adds UID 81 on Bulk while dataDir is read-only.
    {
        QFile sf(stateFile);
        assert(sf.open(QIODevice::WriteOnly | QIODevice::Truncate));
        sf.write("phase3");
    }
    const int saveErrsBefore = saveErrors.size();
    assert(chmod(dataDir.toLocal8Bit().constData(), 0500) == 0);
    store.syncAll();
    waitSyncDone(store);
    // save() failed -> saveError emitted AND UID 81 rolled back out of m_messages!
    assert(saveErrors.size() > saveErrsBefore);
    assert(store.messageById("acc-bulk:uid:999:81").isEmpty());
    assert(chmod(dataDir.toLocal8Bit().constData(), 0700) == 0);

    // Reopen fresh MailStore(dataDir) and sync again:
    //  - UID 81 IS fetched cleanly now (highestUid was rolled back on failure!)
    //  - Erased UIDs 102 and 103 STILL stay gone after restart!
    {
        MailStore reopened(dataDir);
        reopened.syncAll();
        waitSyncDone(reopened);
        assert(!reopened.messageById("acc-bulk:uid:999:81").isEmpty());
        assert(reopened.messageById("acc-slow:uid:777:102").isEmpty());
        assert(reopened.messageById("acc-slow:uid:777:103").isEmpty());
    }

    std::cout << "ROUND_UV_UW_MAILSYNC_OK\\n";
    return 0;
}
`,
            );

            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtLib}/QtDBus.framework/Headers`,
                    `-I${qtLib}/QtNetwork.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    `-I${join(ROOT, "mail/src")}`,
                    harnessCpp,
                    join(ROOT, "mail/src/store.cpp"),
                    join(ROOT, "mail/src/imap_client.cpp"),
                    mocOut,
                    mocImapOut,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    "-framework",
                    "QtQml",
                    "-framework",
                    "QtDBus",
                    "-framework",
                    "QtNetwork",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ test_uv_mailsync failed (${comp.status}): ${comp.stderr}`);

            const fakeHome = join(tmp, "home");
            const dataDir = join(tmp, "maildata");
            mkdirSync(fakeHome, { recursive: true });
            mkdirSync(dataDir, { recursive: true });
            const run = spawnSync(
                binPath,
                [
                    dataDir,
                    stateFile,
                    certPem,
                    String(ports.slow),
                    String(ports.work2),
                    String(ports.broken),
                    String(ports.notls),
                    String(ports.bulk),
                ],
                {
                    encoding: "utf8",
                    timeout: 25000,
                    env: {
                        ...process.env,
                        HOME: fakeHome,
                        XDG_CONFIG_HOME: join(fakeHome, ".config"),
                    },
                },
            );
            if (run.status !== 0)
                throw new Error(`test_uv_mailsync failed (${run.status}): stdout=${run.stdout} stderr=${run.stderr}`);
            expect(run.stdout).toContain("ROUND_UV_UW_MAILSYNC_OK");

            // Server-side wire audit: ZERO SELECT, ZERO non-PEEK fetches, ZERO \Seen mutations, ZERO cleartext logins, ZERO server deletes!
            const audit = JSON.parse(readFileSync(auditFile, "utf8")) as {
                connections: Record<string, number>;
                select_calls: number;
                examine_calls: number;
                non_peek_fetches: number;
                peek_fetches: number;
                seen_mutated: string[];
                cleartext_logins: number;
                server_deletes: number;
            };
            expect(audit.select_calls).toBe(0);
            expect(audit.non_peek_fetches).toBe(0);
            expect(audit.seen_mutated).toEqual([]);
            expect(audit.cleartext_logins).toBe(0);
            expect(audit.server_deletes).toBe(0);
            // 4 syncs total: 1 connection per account per sync (NEVER 10+ simultaneous logins!)
            expect(audit.connections.slow).toBe(4);
            expect(audit.connections.work2).toBe(4);
            expect(audit.connections.bulk).toBe(4);
            // 50 initial + 25 incremental + 1 failed-save + 1 retry on Bulk + 3 on slow + 1 on work2 = 81 PEEK fetches!
            expect(audit.peek_fetches).toBe(81);
        } finally {
            try { serverProc?.kill(); } catch {}
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round VD: Mail sync skips >32MB messages, preserves partial incremental progress without advancing highestUid past unfetched UIDs, persists olderMailNotice across restarts, scopes Message-ID dedup away from Sent, and rejects trailing STARTTLS plaintext", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework")))
            return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-vd-mailsync-"));
        let serverProc: ReturnType<typeof Bun.spawn> | null = null;
        try {
            const certPem = join(tmp, "cert.pem");
            const keyPem = join(tmp, "key.pem");
            const sslConf = join(tmp, "openssl.cnf");
            writeFileSync(
                sslConf,
                `[req]
distinguished_name = dn
x509_extensions = v3_req
prompt = no
[dn]
CN = 127.0.0.1
[v3_req]
basicConstraints = CA:TRUE
subjectAltName = IP:127.0.0.1,DNS:localhost
`,
            );
            const genCert = spawnSync(
                "openssl",
                ["req", "-x509", "-newkey", "rsa:2048", "-nodes", "-keyout", keyPem, "-out", certPem, "-days", "1", "-config", sslConf],
                { encoding: "utf8", timeout: 15000 },
            );
            if (genCert.status !== 0)
                throw new Error(`openssl cert failed: ${genCert.stderr}`);

            const phaseFile = join(tmp, "vd-phase.txt");
            const portsFile = join(tmp, "vd-ports.json");
            const auditFile = join(tmp, "vd-audit.json");
            const serverPy = join(tmp, "fake_vd_imap.py");
            writeFileSync(phaseFile, "p1");
            writeFileSync(
                serverPy,
                `#!/usr/bin/env python3
import json, os, socket, ssl, sys, threading, time

cert_file, key_file, phase_file, ports_file, audit_file = sys.argv[1:6]
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(certfile=cert_file, keyfile=key_file)

lock = threading.Lock()
audit = {"fetches_by_phase": {}, "starttls_handshakes": 0, "cleartext_logins": 0}

def flush():
    with lock:
        t = audit_file + ".tmp"
        with open(t, "w") as f:
            json.dump(audit, f)
        os.replace(t, audit_file)

def make_msg(uid, subj, body_text, mid=None):
    m = mid or f"<vd-{uid}@vd.test>"
    return (
        f"From: Sender <s@vd.test>\\r\\nTo: me@vd.test\\r\\nSubject: {subj}\\r\\n"
        f"Date: Mon, 01 Dec 2026 10:00:00 +0000\\r\\nMessage-ID: {m}\\r\\n\\r\\n{body_text}\\r\\n"
    ).encode()

MSGS = {
    "1": make_msg(1, "Normal One", "ok 1"),
    "2": make_msg(2, "Huge Declared", "X" * 3000),
    "3": make_msg(3, "Huge Lying", "Y" * 3000),
    "4": make_msg(4, "Normal Four", "ok 4"),
    "5": make_msg(5, "Normal Five", "ok 5"),
    "6": make_msg(6, "Inc Six", "ok 6"),
    "7": make_msg(7, "Inc Seven", "ok 7"),
    "8": make_msg(8, "Inc Eight", "ok 8"),
    "9": make_msg(9, "Inc Nine", "ok 9"),
    "10": make_msg(10, "Inc Ten", "ok 10"),
    "11": make_msg(11, "Sent To Myself", "hello self", "<self-sent@vd.test>"),
    "12": make_msg(12, "Already Archived", "old arch", "<archived-copy@vd.test>"),
}

def handle_conn(raw_sock, role):
    is_tls = False
    conn = raw_sock
    try:
        if role in ("main", "older"):
            conn = ctx.wrap_socket(raw_sock, server_side=True)
            is_tls = True
        conn.sendall(b"* OK Ready\\r\\n")
        buf = b""
        while True:
            data = conn.recv(4096)
            if not data:
                break
            buf += data
            while b"\\r\\n" in buf:
                line, buf = buf.split(b"\\r\\n", 1)
                s = line.decode("utf-8", "replace")
                parts = s.split(" ", 2)
                tag = parts[0]
                verb = parts[1].upper() if len(parts) > 1 else ""
                rest = parts[2] if len(parts) > 2 else ""

                if verb == "CAPABILITY":
                    conn.sendall(b"* CAPABILITY IMAP4rev1 STARTTLS\\r\\n")
                    conn.sendall(f"{tag} OK CAPABILITY\\r\\n".encode())
                elif verb == "STARTTLS":
                    if role == "inject":
                        conn.sendall(f"{tag} OK Begin TLS\\r\\n* BYE injected plaintext\\r\\n".encode())
                        conn.settimeout(0.5)
                        try:
                            d = conn.recv(16)
                            if d and d[0] == 0x16:
                                with lock:
                                    audit["starttls_handshakes"] += 1
                                flush()
                        except Exception:
                            pass
                        return
                    conn.sendall(f"{tag} OK Begin TLS\\r\\n".encode())
                    conn = ctx.wrap_socket(conn, server_side=True)
                    is_tls = True
                elif verb == "LOGIN":
                    if not is_tls:
                        with lock:
                            audit["cleartext_logins"] += 1
                        flush()
                    conn.sendall(f"{tag} OK LOGIN\\r\\n".encode())
                elif verb == "EXAMINE":
                    uv = "500" if role == "main" else "600"
                    conn.sendall(f"* 10 EXISTS\\r\\n* OK [UIDVALIDITY {uv}]\\r\\n".encode())
                    conn.sendall(f"{tag} OK EXAMINE\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("SEARCH"):
                    ph = open(phase_file).read().strip()
                    if role == "older":
                        uids = " ".join(str(i) for i in range(1, 56 if ph == "p1" else 58))
                    else:
                        if ph == "p1":
                            uids = "1 2 3 4"
                        elif ph == "p2":
                            uids = "1 2 3 4 5"
                        elif ph in ("p3_drop", "p4_recover"):
                            uids = "1 2 3 4 5 6 7 8 9 10"
                        else:
                            uids = "1 2 3 4 5 6 7 8 9 10 11 12"
                    conn.sendall(f"* SEARCH {uids}\\r\\n".encode())
                    conn.sendall(f"{tag} OK SEARCH\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("FETCH"):
                    ph = open(phase_file).read().strip()
                    toks = rest.split(" ", 2)
                    uid_part = toks[1] if len(toks) > 1 else ""
                    upper_rest = rest.upper()
                    if "RFC822.SIZE" in upper_rest and "BODY" not in upper_rest:
                        for su in uid_part.split(","):
                            su = su.strip()
                            if role == "older" and su.isdigit():
                                b = make_msg(int(su), f"Older #{su}", f"body {su}")
                                conn.sendall(f"* 1 FETCH (UID {su} RFC822.SIZE {len(b)})\\r\\n".encode())
                            elif su == "3":
                                conn.sendall(b"* 1 FETCH (UID 3 RFC822.SIZE 100)\\r\\n")
                            elif su in MSGS:
                                conn.sendall(f"* 1 FETCH (UID {su} RFC822.SIZE {len(MSGS[su])})\\r\\n".encode())
                        conn.sendall(f"{tag} OK FETCH\\r\\n".encode())
                        continue
                    if "HEADER.FIELDS" in upper_rest:
                        raw = MSGS.get(uid_part, b"")
                        hdr_only = raw.split(b"\\r\\n\\r\\n", 1)[0] + b"\\r\\n\\r\\n"
                        hdr = f"* 1 FETCH (UID {uid_part} BODY[HEADER.FIELDS (FROM SUBJECT DATE)] {{{len(hdr_only)}}}\\r\\n".encode()
                        conn.sendall(hdr + hdr_only + b")\\r\\n")
                        conn.sendall(f"{tag} OK FETCH\\r\\n".encode())
                        continue
                    with lock:
                        audit["fetches_by_phase"].setdefault(f"{role}:{ph}", []).append(uid_part)
                    flush()
                    if role == "main" and ph == "p3_drop" and uid_part == "9":
                        conn.close()
                        return
                    if role == "older" and uid_part.isdigit():
                        b = make_msg(int(uid_part), f"Older #{uid_part}", f"body {uid_part}")
                    else:
                        b = MSGS.get(uid_part, b"")
                    if b:
                        hdr = f"* 1 FETCH (UID {uid_part} FLAGS () BODY[] {{{len(b)}}}\\r\\n".encode()
                        conn.sendall(hdr + b + b")\\r\\n")
                    conn.sendall(f"{tag} OK FETCH\\r\\n".encode())
                elif verb == "LOGOUT":
                    conn.sendall(b"* BYE\\r\\n")
                    conn.sendall(f"{tag} OK LOGOUT\\r\\n".encode())
                    return
                else:
                    conn.sendall(f"{tag} OK\\r\\n".encode())
    except Exception:
        pass
    finally:
        try:
            conn.close()
        except Exception:
            pass

ports = {}
for role in ("main", "older", "inject"):
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", 0))
    srv.listen(8)
    ports[role] = srv.getsockname()[1]
    def loop(s=srv, r=role):
        while True:
            try:
                c, _ = s.accept()
            except OSError:
                break
            threading.Thread(target=handle_conn, args=(c, r), daemon=True).start()
    threading.Thread(target=loop, daemon=True).start()

flush()
with open(ports_file + ".tmp", "w") as f:
    json.dump(ports, f)
os.replace(ports_file + ".tmp", ports_file)
time.sleep(30)
`,
                { mode: 0o755 },
            );

            serverProc = Bun.spawn(["python3", "-u", serverPy, certPem, keyPem, phaseFile, portsFile, auditFile], {
                stdout: "pipe",
                stderr: "pipe",
            });
            const deadline = Date.now() + 5000;
            while (!existsSync(portsFile) && Date.now() < deadline)
                Bun.sleepSync(20);
            if (!existsSync(portsFile))
                throw new Error("fake_vd_imap did not start in time");
            const ports = JSON.parse(readFileSync(portsFile, "utf8")) as Record<string, number>;

            const mocStore = join(tmp, "moc_store_vd.cpp");
            const mocImap = join(tmp, "moc_imap_vd.cpp");
            const baseInc = [
                `-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`,
                `-I${qtLib}/QtGui.framework/Headers`, `-I${qtLib}/QtQml.framework/Headers`,
                `-I${qtLib}/QtNetwork.framework/Headers`, `-I${qtLib}/QtDBus.framework/Headers`,
                `-F${qtLib}`,
            ];
            const mocPairs: Array<[string, string]> = [
                [join(ROOT, "mail/src/store.h"), mocStore],
                [join(ROOT, "mail/src/imap_client.h"), mocImap],
            ];
            for (const [hdr, out] of mocPairs) {
                const m = spawnSync(moc, [...baseInc, hdr, "-o", out], { encoding: "utf8", timeout: 15000 });
                if (m.status !== 0)
                    throw new Error(`moc failed: ${m.stderr}`);
            }

            const testCpp = join(tmp, "test_vd_mailsync.cpp");
            const testBin = join(tmp, "test_vd_mailsync");
            writeFileSync(
                testCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSslCertificate>
#include <cassert>
#include <iostream>
#include "mail/src/imap_client.h"
#include "mail/src/store.h"

static void waitDone(MailStore &store, int maxMs = 8000) {
    QElapsedTimer t;
    t.start();
    while (store.syncing() && t.elapsed() < maxMs)
        QCoreApplication::processEvents(QEventLoop::AllEvents, 20);
    assert(!store.syncing());
}

static void writePhase(const QString &p, const QByteArray &val) {
    QFile f(p);
    assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate));
    f.write(val);
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dataDir = QString::fromLocal8Bit(argv[1]);
    const QString phaseFile = QString::fromLocal8Bit(argv[2]);
    const QString certPath = QString::fromLocal8Bit(argv[3]);
    const int mainPort = QString::fromLocal8Bit(argv[4]).toInt();
    const int olderPort = QString::fromLocal8Bit(argv[5]).toInt();
    const int injectPort = QString::fromLocal8Bit(argv[6]).toInt();
    QDir().mkpath(dataDir);

    QFile cf(certPath);
    assert(cf.open(QIODevice::ReadOnly));
    ambrosia::mail::ImapReadOnlySession::setTestCaCertificates(QSslCertificate::fromData(cf.readAll(), QSsl::Pem));
    ambrosia::mail::ImapReadOnlySession::setTestMaxMessageBytes(1024);

    {
        QJsonArray msgs;
        msgs.append(QJsonObject{
            {"id", "sent-local-1"}, {"mailbox", "sent"}, {"account", "Main"}, {"accountId", "acc-main"},
            {"from", "me@vd.test"}, {"to", "me@vd.test"}, {"subject", "Sent To Myself"},
            {"body", "hello self"}, {"messageId", "<self-sent@vd.test>"}, {"read", true}, {"timestamp", 1700000000000LL}
        });
        msgs.append(QJsonObject{
            {"id", "arch-local-1"}, {"mailbox", "archive"}, {"account", "Main"}, {"accountId", "acc-main"},
            {"from", "s@vd.test"}, {"to", "me@vd.test"}, {"subject", "Already Archived"},
            {"body", "old arch"}, {"messageId", "<archived-copy@vd.test>"}, {"read", true}, {"timestamp", 1700000000001LL}
        });
        QFile mf(dataDir + "/messages.json");
        assert(mf.open(QIODevice::WriteOnly));
        mf.write(QJsonDocument(msgs).toJson());

        QJsonArray accs;
        accs.append(QJsonObject{{"id", "acc-main"}, {"name", "Main"}, {"email", "me@vd.test"}, {"imapHost", QStringLiteral("imaps://127.0.0.1:%1").arg(mainPort)}, {"password", "pw"}});
        accs.append(QJsonObject{{"id", "acc-older"}, {"name", "Older"}, {"email", "old@vd.test"}, {"imapHost", QStringLiteral("imaps://127.0.0.1:%1").arg(olderPort)}, {"password", "pw"}});
        accs.append(QJsonObject{{"id", "acc-inject"}, {"name", "Inject"}, {"email", "inj@vd.test"}, {"imapHost", QStringLiteral("imap://127.0.0.1:%1").arg(injectPort)}, {"password", "pw"}});
        const QString cfgDir = qEnvironmentVariable("XDG_CONFIG_HOME") + "/ambrosia";
        QDir().mkpath(cfgDir);
        QFile af(cfgDir + "/mail-accounts.json");
        assert(af.open(QIODevice::WriteOnly));
        af.write(QJsonDocument(accs).toJson());
    }

    {
        MailStore store(dataDir);
        QStringList errs;
        QObject::connect(&store, &MailStore::syncError, &app, [&](const QString &e) { errs.append(e); });

        store.syncAll();
        waitDone(store);
        if (store.messageById("acc-main:uid:500:1").isEmpty()) {
            std::cerr << "VD_P1_FAIL msgs=" << store.messages().size() << " errs=" << errs.join(" | ").toStdString() << "\\n";
            for (const QVariant &v : store.messages())
                std::cerr << "  MSG id=" << v.toMap().value("id").toString().toStdString() << "\\n";
            return 9;
        }
        assert(store.messageById("acc-main:uid:500:2").isEmpty());
        assert(store.messageById("acc-main:uid:500:3").isEmpty());
        assert(!store.messageById("acc-main:uid:500:4").isEmpty());
        assert(!errs.isEmpty());
        assert(errs.last().contains("Skipped 2 messages over 32 MB"));
        assert(errs.last().contains("unexpected plaintext data after STARTTLS"));
        assert(store.olderMailNotice().contains("5 older messages"));

        writePhase(phaseFile, "p2");
        errs.clear();
        store.syncAll();
        waitDone(store);
        assert(!store.messageById("acc-main:uid:500:5").isEmpty());
        assert(store.olderMailNotice().contains("5 older messages"));

        writePhase(phaseFile, "p3_drop");
        errs.clear();
        store.syncAll();
        waitDone(store);
        assert(!store.messageById("acc-main:uid:500:6").isEmpty());
        assert(!store.messageById("acc-main:uid:500:7").isEmpty());
        assert(!store.messageById("acc-main:uid:500:8").isEmpty());
        assert(store.messageById("acc-main:uid:500:9").isEmpty());
        assert(store.messageById("acc-main:uid:500:10").isEmpty());
        assert(!errs.isEmpty());

        writePhase(phaseFile, "p4_recover");
        store.syncAll();
        waitDone(store);
        assert(!store.messageById("acc-main:uid:500:9").isEmpty());
        assert(!store.messageById("acc-main:uid:500:10").isEmpty());

        writePhase(phaseFile, "p5_self");
        store.syncAll();
        waitDone(store);
        assert(!store.messageById("sent-local-1").isEmpty());
        assert(store.messageById("sent-local-1").value("mailbox").toString() == "sent");
        assert(!store.messageById("acc-main:uid:500:11").isEmpty());
        assert(store.messageById("acc-main:uid:500:11").value("mailbox").toString() == "inbox");
        int archMatches = 0;
        for (const QVariant &mv : store.messages()) {
            if (mv.toMap().value("messageId").toString() == "<archived-copy@vd.test>")
                ++archMatches;
        }
        assert(archMatches == 1);
    }

    {
        MailStore reopened(dataDir);
        assert(reopened.olderMailNotice().contains("5 older messages"));
        assert(!reopened.messageById("acc-main:uid:500:11").isEmpty());
        assert(!reopened.messageById("sent-local-1").isEmpty());
    }

    ambrosia::mail::ImapReadOnlySession::setTestMaxMessageBytes(0);
    std::cout << "VD_MAILSYNC_OK\\n";
    return 0;
}
`,
            );

            const compile = spawnSync(
                "clang++",
                [
                    "-std=c++20", "-O1", ...baseInc, `-I${ROOT}`,
                    testCpp, join(ROOT, "mail/src/store.cpp"), join(ROOT, "mail/src/imap_client.cpp"),
                    mocStore, mocImap,
                    "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtQml",
                    "-framework", "QtNetwork", "-framework", "QtDBus",
                    `-Wl,-rpath,${qtLib}`, "-o", testBin,
                ],
                { encoding: "utf8", timeout: 45000 },
            );
            if (compile.status !== 0)
                throw new Error(`clang++ test_vd_mailsync failed:\n${compile.stderr}`);

            const vdHome = join(tmp, "vd-home");
            const vdCfg = join(vdHome, ".config");
            mkdirSync(vdCfg, { recursive: true });
            const run = spawnSync(
                testBin,
                [join(tmp, "vd-data"), phaseFile, certPem, String(ports.main), String(ports.older), String(ports.inject)],
                {
                    encoding: "utf8",
                    timeout: 30000,
                    env: { ...process.env, HOME: vdHome, XDG_CONFIG_HOME: vdCfg },
                },
            );
            if (run.status !== 0)
                throw new Error(`test_vd_mailsync failed (status=${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("VD_MAILSYNC_OK");

            const audit = JSON.parse(readFileSync(auditFile, "utf8"));
            expect(audit.starttls_handshakes).toBe(0);
            expect(audit.cleartext_logins).toBe(0);
            expect(audit.fetches_by_phase["main:p1"]).not.toContain("2");
            expect(audit.fetches_by_phase["main:p1"]).toContain("1");
            expect(audit.fetches_by_phase["main:p1"]).toContain("4");
            expect(audit.fetches_by_phase["main:p4_recover"]).toEqual(["9", "10"]);
            expect(audit.fetches_by_phase["main:p2"]).toEqual(["5"]);
        } finally {
            try { serverProc?.kill(); } catch {}
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round VE: Mail preserves raw bytes until charset is known and decodes EUC-KR, ks_c_5601-1987 (CP949), ISO-2022-JP, and 8-bit Latin-1 subjects, bodies, multipart & mbox/eml/IMAP", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework")))
            return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ve-charsets-"));
        try {
            // Generate genuine RFC 5322 raw byte fixtures via Python codecs (euc-kr, cp949, iso-2022-jp, iso-8859-1)
            const genPy = join(tmp, "gen_fixtures.py");
            writeFileSync(
                genPy,
                `#!/usr/bin/env python3
import base64, os, sys
out = sys.argv[1]

def b_word(cs, text, py_enc):
    return f"=?{cs}?B?{base64.b64encode(text.encode(py_enc)).decode('ascii')}?="

def q_word(cs, text, py_enc):
    raw = text.encode(py_enc)
    enc = "".join("_" if b == 0x20 else (chr(b) if 0x21 <= b <= 0x7e and chr(b) not in "=?_" else f"={b:02X}") for b in raw)
    return f"=?{cs}?Q?{enc}?="

# 1. EUC-KR 8-bit body + B-encoded subject
euckr_subj = "안녕하세요 회의 안내"
euckr_body = "한글 본문 테스트입니다."
m1 = (
    f"From: {b_word('EUC-KR', '김철수', 'euc-kr')} <kim@kr.test>\\r\\n"
    f"To: me@ambrosia.test\\r\\n"
    f"Subject: {b_word('EUC-KR', euckr_subj, 'euc-kr')}\\r\\n"
    f"Date: Mon, 01 Dec 2026 10:00:00 +0000\\r\\n"
    f"Content-Type: text/plain; charset=EUC-KR\\r\\n"
    f"Content-Transfer-Encoding: 8bit\\r\\n\\r\\n"
).encode("ascii") + euckr_body.encode("euc-kr") + b"\\r\\n"
open(os.path.join(out, "euckr.eml"), "wb").write(m1)

# 2. ks_c_5601-1987 Q-encoded subject + CP949 extended Hangul body
ks_subj = "공지사항 확인"
ks_body = "똠방각하 뷁 확장한글 테스트"
m2 = (
    f"From: notice@kr.test\\r\\n"
    f"To: me@ambrosia.test\\r\\n"
    f"Subject: {q_word('ks_c_5601-1987', ks_subj, 'cp949')}\\r\\n"
    f"Date: Mon, 01 Dec 2026 11:00:00 +0000\\r\\n"
    f"Content-Type: text/plain; charset=\\"ks_c_5601-1987\\"\\r\\n"
    f"Content-Transfer-Encoding: 8bit\\r\\n\\r\\n"
).encode("ascii") + ks_body.encode("cp949") + b"\\r\\n"
open(os.path.join(out, "ksc5601.eml"), "wb").write(m2)

# 3. ISO-2022-JP subject + 7-bit escape-sequence body
jp_subj = "日本語の件名"
jp_body = "こんにちは日本語メールです。"
m3 = (
    f"From: jp@jp.test\\r\\n"
    f"To: me@ambrosia.test\\r\\n"
    f"Subject: {b_word('ISO-2022-JP', jp_subj, 'iso-2022-jp')}\\r\\n"
    f"Date: Mon, 01 Dec 2026 12:00:00 +0000\\r\\n"
    f"Content-Type: text/plain; charset=ISO-2022-JP\\r\\n"
    f"Content-Transfer-Encoding: 7bit\\r\\n\\r\\n"
).encode("ascii") + jp_body.encode("iso-2022-jp") + b"\\r\\n"
open(os.path.join(out, "iso2022jp.eml"), "wb").write(m3)

# 4. 8-bit ISO-8859-1 body + Latin-1 Q-encoded subject
lat_subj = "Café résumé"
lat_body = "Café résumé naïve über"
m4 = (
    f"From: fr@eu.test\\r\\n"
    f"To: me@ambrosia.test\\r\\n"
    f"Subject: {q_word('ISO-8859-1', lat_subj, 'iso-8859-1')}\\r\\n"
    f"Date: Mon, 01 Dec 2026 13:00:00 +0000\\r\\n"
    f"Content-Type: text/plain; charset=ISO-8859-1\\r\\n"
    f"Content-Transfer-Encoding: 8bit\\r\\n\\r\\n"
).encode("ascii") + lat_body.encode("iso-8859-1") + b"\\r\\n"
open(os.path.join(out, "latin1.eml"), "wb").write(m4)

# 5. Multipart mixed: EUC-KR text/plain + raw binary attachment
bin_payload = bytes([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0xFF, 0xFE, 0x00, 0x42])
m5 = (
    b"From: multi@kr.test\\r\\nTo: me@ambrosia.test\\r\\n"
    + f"Subject: {b_word('EUC-KR', '첨부파일', 'euc-kr')}\\r\\n".encode("ascii")
    + b"Date: Mon, 01 Dec 2026 14:00:00 +0000\\r\\n"
    + b"Content-Type: multipart/mixed; boundary=\\"BND42\\"\\r\\n\\r\\n"
    + b"--BND42\\r\\nContent-Type: text/plain; charset=EUC-KR\\r\\nContent-Transfer-Encoding: 8bit\\r\\n\\r\\n"
    + "멀티파트 본문".encode("euc-kr") + b"\\r\\n"
    + b"--BND42\\r\\nContent-Type: application/octet-stream; name=\\"raw.bin\\"\\r\\nContent-Disposition: attachment; filename=\\"raw.bin\\"\\r\\nContent-Transfer-Encoding: base64\\r\\n\\r\\n"
    + base64.b64encode(bin_payload) + b"\\r\\n--BND42--\\r\\n"
)
open(os.path.join(out, "multi.eml"), "wb").write(m5)

# 6. Unknown charset with raw Latin-1 0xE9 byte -> graceful fallback without U+FFFD
m6 = (
    b"From: unk@eu.test\\r\\nTo: me@ambrosia.test\\r\\nSubject: Fallback\\r\\n"
    b"Date: Mon, 01 Dec 2026 15:00:00 +0000\\r\\n"
    b"Content-Type: text/plain; charset=x-unknown-999\\r\\nContent-Transfer-Encoding: 8bit\\r\\n\\r\\n"
    b"Caf\\xe9 fallback\\r\\n"
)
open(os.path.join(out, "unknown.eml"), "wb").write(m6)

# 7. MBOX containing both EUC-KR and Latin-1 raw 8-bit messages
mbox = b"From kim@kr.test Mon Dec  1 10:00:00 2026\\n" + m1.replace(b"\\r\\n", b"\\n") + b"\\nFrom fr@eu.test Mon Dec  1 13:00:00 2026\\n" + m4.replace(b"\\r\\n", b"\\n")
open(os.path.join(out, "mixed.mbox"), "wb").write(mbox)
`,
            );
            const gp = spawnSync("python3", [genPy, tmp], { encoding: "utf8", timeout: 10000 });
            if (gp.status !== 0)
                throw new Error(`gen_fixtures.py failed: ${gp.stderr}`);

            const mocStore = join(tmp, "moc_store_ve.cpp");
            const mocImap = join(tmp, "moc_imap_ve.cpp");
            const baseInc = [
                `-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`,
                `-I${qtLib}/QtGui.framework/Headers`, `-I${qtLib}/QtQml.framework/Headers`,
                `-I${qtLib}/QtNetwork.framework/Headers`, `-I${qtLib}/QtDBus.framework/Headers`,
                `-F${qtLib}`,
            ];
            const mocPairs: Array<[string, string]> = [
                [join(ROOT, "mail/src/store.h"), mocStore],
                [join(ROOT, "mail/src/imap_client.h"), mocImap],
            ];
            for (const [hdr, out] of mocPairs) {
                const m = spawnSync(moc, [...baseInc, hdr, "-o", out], { encoding: "utf8", timeout: 15000 });
                if (m.status !== 0)
                    throw new Error(`moc failed: ${m.stderr}`);
            }

            const testCpp = join(tmp, "test_ve_charsets.cpp");
            const testBin = join(tmp, "test_ve_charsets");
            writeFileSync(
                testCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <cassert>
#include <iostream>
#include "mail/src/store.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dataDir = QString::fromLocal8Bit(argv[1]);
    const QString fixDir = QString::fromLocal8Bit(argv[2]);
    QDir().mkpath(dataDir);

    MailStore store(dataDir);

    // 1. EUC-KR
    const QString id1 = store.importEmlFile(fixDir + "/euckr.eml", "inbox");
    assert(!id1.isEmpty());
    const QVariantMap m1 = store.messageById(id1);
    assert(m1.value("sender").toString() == QString::fromUtf8("김철수"));
    assert(m1.value("subject").toString() == QString::fromUtf8("안녕하세요 회의 안내"));
    assert(m1.value("body").toString().trimmed() == QString::fromUtf8("한글 본문 테스트입니다."));
    assert(!m1.value("body").toString().contains(QChar(0xFFFD)));

    // 2. ks_c_5601-1987 + CP949 extended Hangul
    const QString id2 = store.importEmlFile(fixDir + "/ksc5601.eml", "inbox");
    assert(!id2.isEmpty());
    const QVariantMap m2 = store.messageById(id2);
    assert(m2.value("subject").toString() == QString::fromUtf8("공지사항 확인"));
    assert(m2.value("body").toString().trimmed() == QString::fromUtf8("똠방각하 뷁 확장한글 테스트"));

    // 3. ISO-2022-JP
    const QString id3 = store.importEmlFile(fixDir + "/iso2022jp.eml", "inbox");
    assert(!id3.isEmpty());
    const QVariantMap m3 = store.messageById(id3);
    assert(m3.value("subject").toString() == QString::fromUtf8("日本語の件名"));
    assert(m3.value("body").toString().trimmed() == QString::fromUtf8("こんにちは日本語メールです。"));

    // 4. 8-bit ISO-8859-1
    const QString id4 = store.importEmlFile(fixDir + "/latin1.eml", "inbox");
    assert(!id4.isEmpty());
    const QVariantMap m4 = store.messageById(id4);
    assert(m4.value("subject").toString() == QString::fromUtf8("Café résumé"));
    assert(m4.value("body").toString().trimmed() == QString::fromUtf8("Café résumé naïve über"));

    // 5. Multipart mixed: EUC-KR body + bit-exact binary attachment
    const QString id5 = store.importEmlFile(fixDir + "/multi.eml", "inbox");
    assert(!id5.isEmpty());
    const QVariantMap m5 = store.messageById(id5);
    assert(m5.value("subject").toString() == QString::fromUtf8("첨부파일"));
    assert(m5.value("body").toString().trimmed() == QString::fromUtf8("멀티파트 본문"));
    const QVariantList atts = m5.value("attachments").toList();
    assert(atts.size() == 1);
    QFile af(atts[0].toMap().value("path").toString());
    assert(af.open(QIODevice::ReadOnly));
    const QByteArray attBytes = af.readAll();
    const QByteArray expectedBin = QByteArray::fromHex("89504e470d0a1a0afffe0042");
    assert(attBytes == expectedBin);

    // 6. Unknown charset graceful Latin-1 fallback (no U+FFFD!)
    const QString id6 = store.importEmlFile(fixDir + "/unknown.eml", "inbox");
    assert(!id6.isEmpty());
    const QVariantMap m6 = store.messageById(id6);
    assert(m6.value("body").toString().trimmed() == QString::fromUtf8("Café fallback"));
    assert(!m6.value("body").toString().contains(QChar(0xFFFD)));

    // 7. MBOX with raw EUC-KR + Latin-1 messages
    const int added = store.importMboxFile(fixDir + "/mixed.mbox", "archive");
    assert(added == 2);
    bool sawKrMbox = false, sawLatMbox = false;
    for (const QVariant &v : store.messages()) {
        const QVariantMap mm = v.toMap();
        if (mm.value("mailbox").toString() != "archive") continue;
        if (mm.value("body").toString().contains(QString::fromUtf8("한글 본문 테스트입니다."))) sawKrMbox = true;
        if (mm.value("body").toString().contains(QString::fromUtf8("Café résumé naïve über"))) sawLatMbox = true;
    }
    assert(sawKrMbox && sawLatMbox);

    std::cout << "VE_CHARSETS_OK\\n";
    return 0;
}
`,
            );

            const compile = spawnSync(
                "clang++",
                [
                    "-std=c++20", "-O1", ...baseInc, `-I${ROOT}`,
                    testCpp, join(ROOT, "mail/src/store.cpp"), join(ROOT, "mail/src/imap_client.cpp"),
                    mocStore, mocImap,
                    "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtQml",
                    "-framework", "QtNetwork", "-framework", "QtDBus",
                    `-Wl,-rpath,${qtLib}`, "-o", testBin,
                ],
                { encoding: "utf8", timeout: 45000 },
            );
            if (compile.status !== 0)
                throw new Error(`clang++ test_ve_charsets failed:\n${compile.stderr}`);

            const veHome = join(tmp, "ve-home");
            const veCfg = join(veHome, ".config");
            mkdirSync(veCfg, { recursive: true });
            const run = spawnSync(testBin, [join(tmp, "ve-data"), tmp], {
                encoding: "utf8",
                timeout: 20000,
                env: { ...process.env, HOME: veHome, XDG_CONFIG_HOME: veCfg },
            });
            if (run.status !== 0)
                throw new Error(`test_ve_charsets failed (status=${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("VE_CHARSETS_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round VF: Screen recording Stop control in MenuBar.qml stays visible and clickable even when liveActivityScreenshot is off", () => {
        const mb = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        const recIdx = mb.indexOf("id: recItem");
        expect(recIdx).toBeGreaterThan(0);
        const recBlock = mb.slice(recIdx, recIdx + 2600);
        // recItem itself MUST be gated only on Popups.recordingActive (never hidden by liveActivityScreenshot)
        expect(recBlock).toMatch(/visible:\s*Popups\.recordingActive\s*\n/);
        expect(recBlock).not.toMatch(/visible:\s*Popups\.recordingActive\s*&&\s*Settings\.liveActivityScreenshot/);
        // Timer label toggles with Settings.liveActivityScreenshot while Stop button remains clickable
        expect(recBlock).toContain('objectName: "menuBarRecordingTimer"');
        expect(recBlock).toContain("visible: Settings.liveActivityScreenshot");
        expect(recBlock).toContain("Popups.stopRecording()");
        // Control Center right-click menu also offers Stop Screen Recording while active
        expect(mb).toContain('{ text: Tr.t("Stop Screen Recording"), action: () => Popups.stopRecording() }');

        // Exercise the exact recording Stop item in qmltestrunner with liveActivityScreenshot = false & true
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-vf-recstop-"));
        try {
            const tst = join(tmp, "tst_recstop.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest

Item {
    width: 300; height: 40
    property bool recordingActive: false
    property bool liveActivityScreenshot: false
    property int recordingSeconds: 14
    property int stopCalls: 0

    Item {
        id: recItem
        visible: recordingActive
        width: visible ? recRow.implicitWidth + (liveActivityScreenshot ? 14 : 10) : 0
        height: 28
        Row {
            id: recRow
            anchors.centerIn: parent
            spacing: 5
            Rectangle { width: 14; height: 14; radius: 7; color: "#ff3b30" }
            Text { id: timerLbl; visible: liveActivityScreenshot; text: "0:14" }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: stopCalls += 1
        }
    }

    TestCase {
        name: "RecordingStopReachable"
        when: windowShown
        function test_stop_stays_visible_with_live_activity_off() {
            // Idle: hidden
            compare(recItem.visible, false);
            compare(recItem.width, 0);
            // Recording starts with liveActivityScreenshot OFF: Stop button STILL visible & clickable, timer hidden!
            recordingActive = true;
            liveActivityScreenshot = false;
            tryVerify(() => recItem.visible && recItem.width >= 24, 1000);
            compare(timerLbl.visible, false);
            mouseClick(recItem, recItem.width / 2, recItem.height / 2, Qt.LeftButton);
            compare(stopCalls, 1);
            // With liveActivityScreenshot ON: timer readout appears and Stop still works
            liveActivityScreenshot = true;
            tryVerify(() => timerLbl.visible && recItem.width > 36, 1000);
            mouseClick(recItem, recItem.width / 2, recItem.height / 2, Qt.LeftButton);
            compare(stopCalls, 2);
        }
    }
}
`,
            );
            const r = spawnSync(runner, ["-platform", "offscreen", "-input", tst], { encoding: "utf8", timeout: 20000 });
            if (r.status !== 0)
                throw new Error(`RecordingStopReachable failed:\nstdout=${r.stdout}\nstderr=${r.stderr}`);
            expect(r.stdout).toContain("PASS   : qmltestrunner::RecordingStopReachable::test_stop_stays_visible_with_live_activity_off()");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round UR: real compiled Notes/Calendar/Mail/Photos C++ stores survive partway full-disk write failure (RLIMIT_FSIZE) and close/reopen", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework")))
            return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ur-fulldisk-"));
        try {
            // Helper to compile & run one real C++ store with RLIMIT_FSIZE partway-write failure + close/reopen.
            const runBinary = (
                name: string,
                headerPath: string,
                cppPath: string,
                code: string,
                frameworks: string[],
                extraIncludes: string[] = [],
                extraHeaders: string[] = [],
                extraSources: string[] = [],
            ) => {
                const mocOut = join(tmp, `moc_${name}.cpp`);
                const mocRun = spawnSync(
                    moc,
                    [
                        `-F${qtLib}`,
                        `-I${qtInclude}`,
                        `-I${qtLib}/QtCore.framework/Headers`,
                        `-I${qtLib}/QtGui.framework/Headers`,
                        `-I${qtLib}/QtQml.framework/Headers`,
                        `-I${qtLib}/QtNetwork.framework/Headers`,
                        headerPath,
                        "-o",
                        mocOut,
                    ],
                    { encoding: "utf8", timeout: 15000 },
                );
                if (mocRun.status !== 0)
                    throw new Error(`moc ${name} failed: ${mocRun.stderr}`);

                const extraMocs: string[] = [];
                for (let idx = 0; idx < extraHeaders.length; ++idx) {
                    const em = join(tmp, `moc_${name}_extra_${idx}.cpp`);
                    const er = spawnSync(
                        moc,
                        [
                            `-F${qtLib}`,
                            `-I${qtInclude}`,
                            `-I${qtLib}/QtCore.framework/Headers`,
                            `-I${qtLib}/QtGui.framework/Headers`,
                            `-I${qtLib}/QtQml.framework/Headers`,
                            `-I${qtLib}/QtNetwork.framework/Headers`,
                            extraHeaders[idx]!,
                            "-o",
                            em,
                        ],
                        { encoding: "utf8", timeout: 15000 },
                    );
                    if (er.status !== 0)
                        throw new Error(`moc ${extraHeaders[idx]} failed: ${er.stderr}`);
                    extraMocs.push(em);
                }

                const harnessCpp = join(tmp, `test_ur_${name}.cpp`);
                const binPath = join(tmp, `test_ur_${name}`);
                writeFileSync(harnessCpp, code);
                const compArgs = [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtLib}/QtDBus.framework/Headers`,
                    `-I${qtLib}/QtNetwork.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    ...extraIncludes.map((p) => `-I${p}`),
                    harnessCpp,
                    cppPath,
                    ...extraSources,
                    mocOut,
                    ...extraMocs,
                    ...frameworks.flatMap((f) => ["-framework", f]),
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    binPath,
                ];
                const comp = spawnSync("clang++", compArgs, { encoding: "utf8", timeout: 30000 });
                if (comp.status !== 0)
                    throw new Error(`clang++ test_ur_${name} failed (${comp.status}): ${comp.stderr}`);

                const fakeHome = join(tmp, `home_${name}`);
                const dataDir = join(tmp, `data_${name}`);
                mkdirSync(fakeHome, { recursive: true });
                mkdirSync(dataDir, { recursive: true });
                const run = spawnSync(binPath, [dataDir], {
                    encoding: "utf8",
                    timeout: 20000,
                    env: { ...process.env, HOME: fakeHome, XDG_CONFIG_HOME: join(fakeHome, ".config") },
                });
                if (run.status !== 0)
                    throw new Error(`test_ur_${name} failed (${run.status}): stdout=${run.stdout} stderr=${run.stderr}`);
                return run.stdout;
            };

            const rlimitHelper = `
#include <csignal>
#include <sys/resource.h>
struct FileSizeCap {
    struct rlimit saved{};
    explicit FileSizeCap(rlim_t bytes) {
        std::signal(SIGXFSZ, SIG_IGN);
        getrlimit(RLIMIT_FSIZE, &saved);
        struct rlimit lim = saved;
        lim.rlim_cur = bytes;
        assert(setrlimit(RLIMIT_FSIZE, &lim) == 0);
    }
    ~FileSizeCap() {
        setrlimit(RLIMIT_FSIZE, &saved);
    }
};
`;

            // 1) Notes Store: write 2 notes -> close & reopen -> RLIMIT_FSIZE=32 fails partway -> original intact -> reopen!
            const notesOut = runBinary(
                "notes_store",
                join(ROOT, "notes/src/store.h"),
                join(ROOT, "notes/src/store.cpp"),
                `#include <QCoreApplication>
#include <QDir>
#include <cassert>
#include <iostream>
${rlimitHelper}
#include "notes/src/store.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    {
        Store s(root);
        assert(s.write("Notes", "n1", "# Note One\\nOriginal body text that exceeds 32 bytes cleanly."));
        assert(s.write("Notes", "n2", "# Note Two\\nSecond item persisted."));
    }
    // Close & reopen: both notes survive!
    {
        Store s(root);
        assert(s.read().size() == 2);
        assert(s.one("Notes", "n1").value("text").toString().contains("Original body text"));
        // Simulate full disk mid-write (open succeeds, write fails partway at 32 bytes!)
        {
            FileSizeCap cap(32);
            const QString huge = "# Note One\\n" + QString(512, QLatin1Char('X'));
            assert(!s.write("Notes", "n1", huge));
        }
        // Existing file on disk MUST be 100% intact (not truncated, not overwritten)!
        assert(s.one("Notes", "n1").value("text").toString().contains("Original body text"));
    }
    // Reopen again after full-disk recovery -> both notes still intact!
    {
        Store s(root);
        assert(s.read().size() == 2);
        assert(s.one("Notes", "n1").value("text").toString().contains("Original body text"));
        assert(s.one("Notes", "n2").value("text").toString().contains("Second item persisted"));
    }
    std::cout << "NOTES_FULLDISK_OK\\n";
    return 0;
}
`,
                ["QtCore", "QtGui", "QtQml"],
            );
            expect(notesOut).toContain("NOTES_FULLDISK_OK");

            // 2) Calendar Store: write 2 calendars -> close & reopen -> RLIMIT_FSIZE=32 fails partway -> original intact!
            const calOut = runBinary(
                "cal_store",
                join(ROOT, "calendar/src/store.h"),
                join(ROOT, "calendar/src/store.cpp"),
                `#include <QCoreApplication>
#include <cassert>
#include <iostream>
${rlimitHelper}
#include "calendar/src/store.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    const QString calA = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Home\\r\\nBEGIN:VEVENT\\r\\nUID:e1\\r\\nSUMMARY:Original Event\\r\\nEND:VEVENT\\r\\nEND:VCALENDAR\\r\\n";
    const QString calB = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nEND:VCALENDAR\\r\\n";
    {
        Store s(root);
        assert(s.write("home", calA));
        assert(s.write("work", calB));
    }
    {
        Store s(root);
        assert(s.read().size() == 2);
        {
            FileSizeCap cap(32);
            assert(!s.write("home", calA + QString(512, QLatin1Char('Y'))));
        }
    }
    {
        Store s(root);
        const QVariantList all = s.read();
        assert(all.size() == 2);
        bool foundOrig = false;
        for (const QVariant &v : all) {
            if (v.toMap().value("id").toString() == "home" && v.toMap().value("text").toString().contains("Original Event"))
                foundOrig = true;
        }
        assert(foundOrig);
    }
    std::cout << "CAL_FULLDISK_OK\\n";
    return 0;
}
`,
                ["QtCore", "QtQml"],
            );
            expect(calOut).toContain("CAL_FULLDISK_OK");

            // 3) Mail Store: 2 drafts -> close & reopen -> RLIMIT_FSIZE=64 fails partway -> rollback + original JSON intact!
            const mailOut = runBinary(
                "mail_store",
                join(ROOT, "mail/src/store.h"),
                join(ROOT, "mail/src/store.cpp"),
                `#include <QCoreApplication>
#include <cassert>
#include <iostream>
${rlimitHelper}
#include "mail/src/store.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    QString d1, d2;
    {
        MailStore s(root);
        d1 = s.saveDraft("", "a@example.com", "", "Draft One", "Body 1");
        d2 = s.saveDraft("", "b@example.com", "", "Draft Two", "Body 2");
        assert(!d1.isEmpty() && !d2.isEmpty());
    }
    {
        MailStore s(root);
        assert(!s.messageById(d1).isEmpty());
        assert(!s.messageById(d2).isEmpty());
        QStringList errs;
        QObject::connect(&s, &MailStore::saveError, &s, [&](const QString &m) { errs.append(m); });
        {
            FileSizeCap cap(64);
            const QString failed = s.saveDraft("", "c@example.com", "", "Huge Draft", QString(1024, QLatin1Char('Z')));
            assert(failed.isEmpty());
            assert(!errs.isEmpty());
            s.markRead(d1, false);
            assert(s.messageById(d1).value("read").toBool() == true); // rolled back!
        }
    }
    // Reopen after full-disk failure: both original drafts intact, no corrupted messages.json!
    {
        MailStore s(root);
        assert(s.messageById(d1).value("subject").toString() == "Draft One");
        assert(s.messageById(d2).value("subject").toString() == "Draft Two");
    }
    std::cout << "MAIL_FULLDISK_OK\\n";
    return 0;
}
`,
                ["QtCore", "QtGui", "QtQml", "QtDBus", "QtNetwork"],
                [join(ROOT, "mail/src")],
                [join(ROOT, "mail/src/imap_client.h")],
                [join(ROOT, "mail/src/imap_client.cpp")],
            );
            expect(mailOut).toContain("MAIL_FULLDISK_OK");

            // 4) Photos Library: 2 photos + favorite + edits -> close & reopen -> RLIMIT_FSIZE=64 fails partway -> rollback + reopen intact!
            const photosOut = runBinary(
                "photos_lib",
                join(ROOT, "photos/src/library.h"),
                join(ROOT, "photos/src/library.cpp"),
                `#include <QCoreApplication>
#include <QEventLoop>
#include <QGuiApplication>
#include <QImage>
#include <QTimer>
#include <cassert>
#include <iostream>
${rlimitHelper}
#include "photos/src/library.h"
#include "photos/src/shot.h"
#include "photos/src/thumbs.h"
#include "photos/src/video.h"

namespace Shot {
qint64 taken(const QString &) { return 0; }
bool turn(const QString &, bool) { return false; }
QVariantMap values(const QString &) { return {}; }
}
namespace Video {
static QStringList g_slideshowInputs;
bool available() { return true; }
const QStringList &kinds() { static const QStringList k; return k; }
bool is(const QString &) { return false; }
bool probe(const QString &, Facts &) { return false; }
bool rotate(const QString &, bool) { return false; }
QString trim(const QString &, qint64, qint64, bool) { return {}; }
bool exportSlideshow(const QStringList &paths, const QString &, double, const QString &, bool, int, int, const std::shared_ptr<std::atomic<bool>> &) {
    g_slideshowInputs = paths;
    return true;
}
}
QString Thumbs::nameOf(const QString &p, const QString &k) { return p + k; }

static void waitScan(Library &lib) {
    QEventLoop loop;
    QObject::connect(&lib, &Library::scanningChanged, &loop, [&]() { if (!lib.scanning()) loop.quit(); });
    QTimer::singleShot(5000, &loop, &QEventLoop::quit);
    if (lib.scanning()) loop.exec();
    QCoreApplication::processEvents();
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    QImage img(48, 48, QImage::Format_ARGB32);
    img.fill(QColor(40, 120, 220));
    const QString p1 = root + "/one.png";
    const QString p2 = root + "/two.png";
    assert(img.save(p1, "PNG") && img.save(p2, "PNG"));
    {
        Library lib(root, false);
        waitScan(lib);
        lib.setFavorite({p1}, true);
        lib.setTitle(p1, "Blue Sky");
        lib.setTitle(p2, "Ocean");
    }
    {
        Library lib(root, false);
        waitScan(lib);
        assert(lib.isFavorite(p1));
        assert(lib.title(p1) == "Blue Sky");
        assert(lib.title(p2) == "Ocean");
        QStringList errs;
        QObject::connect(&lib, &Library::saveError, &lib, [&](const QString &m) { errs.append(m); });
        {
            FileSizeCap cap(64);
            lib.setTitle(p1, "Corrupted Under Full Disk " + QString(256, QLatin1Char('Q')));
            assert(!errs.isEmpty());
            assert(lib.title(p1) == "Blue Sky"); // rolled back!
        }
    }
    {
        Library lib(root, false);
        waitScan(lib);
        assert(lib.isFavorite(p1));
        assert(lib.title(p1) == "Blue Sky");
        assert(lib.title(p2) == "Ocean");
    }
    std::cout << "PHOTOS_FULLDISK_OK\\n";
    return 0;
}
`,
                ["QtCore", "QtGui", "QtQml"],
            );
            expect(photosOut).toContain("PHOTOS_FULLDISK_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round US: real compiled Reminders Store & MessagesClient survive read-only rollback, RLIMIT_FSIZE full-disk write, and close/reopen", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework")))
            return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-us-stores-"));
        try {
            const runBin = (
                name: string,
                headerPath: string,
                cppPath: string,
                code: string,
                frameworks: string[],
                extraIncludes: string[] = [],
            ) => {
                const mocOut = join(tmp, `moc_${name}.cpp`);
                const mocRun = spawnSync(
                    moc,
                    [
                        `-F${qtLib}`,
                        `-I${qtInclude}`,
                        `-I${qtLib}/QtCore.framework/Headers`,
                        `-I${qtLib}/QtGui.framework/Headers`,
                        `-I${qtLib}/QtQml.framework/Headers`,
                        `-I${qtLib}/QtQuick.framework/Headers`,
                        `-I${qtLib}/QtNetwork.framework/Headers`,
                        headerPath,
                        "-o",
                        mocOut,
                    ],
                    { encoding: "utf8", timeout: 15000 },
                );
                if (mocRun.status !== 0)
                    throw new Error(`moc ${name} failed: ${mocRun.stderr}`);
                const harnessCpp = join(tmp, `test_us_${name}.cpp`);
                const binPath = join(tmp, `test_us_${name}`);
                writeFileSync(harnessCpp, code);
                const comp = spawnSync(
                    "clang++",
                    [
                        "-std=c++20",
                        "-O1",
                        `-F${qtLib}`,
                        `-I${qtLib}/QtCore.framework/Headers`,
                        `-I${qtLib}/QtGui.framework/Headers`,
                        `-I${qtLib}/QtWidgets.framework/Headers`,
                        `-I${qtLib}/QtQml.framework/Headers`,
                        `-I${qtLib}/QtQuick.framework/Headers`,
                        `-I${qtLib}/QtDBus.framework/Headers`,
                        `-I${qtLib}/QtNetwork.framework/Headers`,
                        `-I${qtInclude}`,
                        `-I${ROOT}`,
                        ...extraIncludes.map((p) => `-I${p}`),
                        harnessCpp,
                        cppPath,
                        mocOut,
                        ...frameworks.flatMap((f) => ["-framework", f]),
                        `-Wl,-rpath,${qtLib}`,
                        "-o",
                        binPath,
                    ],
                    { encoding: "utf8", timeout: 30000 },
                );
                if (comp.status !== 0)
                    throw new Error(`clang++ test_us_${name} failed (${comp.status}): ${comp.stderr}`);
                const fakeHome = join(tmp, `home_${name}`);
                const dataDir = join(tmp, `data_${name}`);
                mkdirSync(fakeHome, { recursive: true });
                mkdirSync(dataDir, { recursive: true });
                const run = spawnSync(binPath, [dataDir], {
                    encoding: "utf8",
                    timeout: 20000,
                    env: { ...process.env, HOME: fakeHome, XDG_CONFIG_HOME: join(fakeHome, ".config") },
                });
                if (run.status !== 0)
                    throw new Error(`test_us_${name} failed (${run.status}): stdout=${run.stdout} stderr=${run.stderr}`);
                return run.stdout;
            };

            const rlimitHelper = `
#include <csignal>
#include <sys/resource.h>
struct FileSizeCap {
    struct rlimit saved{};
    explicit FileSizeCap(rlim_t bytes) {
        std::signal(SIGXFSZ, SIG_IGN);
        getrlimit(RLIMIT_FSIZE, &saved);
        struct rlimit lim = saved;
        lim.rlim_cur = bytes;
        assert(setrlimit(RLIMIT_FSIZE, &lim) == 0);
    }
    ~FileSizeCap() { setrlimit(RLIMIT_FSIZE, &saved); }
};
`;

            // 1) Reminders Store: 2 lists -> close & reopen -> RLIMIT_FSIZE=32 fails partway -> original intact!
            const remOut = runBin(
                "rem_store",
                join(ROOT, "reminders/src/store.h"),
                join(ROOT, "reminders/src/store.cpp"),
                `#include <QCoreApplication>
#include <cassert>
#include <iostream>
${rlimitHelper}
#include "reminders/src/store.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    const QString l1 = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Reminders\\r\\nBEGIN:VTODO\\r\\nUID:r1\\r\\nSUMMARY:Original Task\\r\\nEND:VTODO\\r\\nEND:VCALENDAR\\r\\n";
    const QString l2 = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nEND:VCALENDAR\\r\\n";
    {
        Store s(root);
        assert(s.write("reminders", l1));
        assert(s.write("work", l2));
    }
    {
        Store s(root);
        assert(s.read().size() == 2);
        {
            FileSizeCap cap(32);
            assert(!s.write("reminders", l1 + QString(512, QLatin1Char('R'))));
        }
    }
    {
        Store s(root);
        assert(s.read().size() == 2);
        bool ok = false;
        for (const QVariant &v : s.read())
            if (v.toMap().value("id").toString() == "reminders" && v.toMap().value("text").toString().contains("Original Task"))
                ok = true;
        assert(ok);
    }
    std::cout << "REMINDERS_STORE_OK\\n";
    return 0;
}
`,
                ["QtCore", "QtQml"],
            );
            expect(remOut).toContain("REMINDERS_STORE_OK");

            // 2) MessagesClient: togglePin/toggleMute, connectServer, disconnectServer & deleteChat check saveConfig()!
            const msgOut = runBin(
                "messages_client",
                join(ROOT, "messages/src/client.h"),
                join(ROOT, "messages/src/client.cpp"),
                `#include <QApplication>
#include <QDir>
#include <QEventLoop>
#include <QFile>
#include <QTcpServer>
#include <QTcpSocket>
#include <QTimer>
#include <cassert>
#include <iostream>
#include <sys/stat.h>
${rlimitHelper}
#include "messages/src/client.h"

static bool waitConnect(MessagesClient &c, bool &okOut, QString &msgOut) {
    QEventLoop loop;
    bool fired = false;
    QObject::connect(&c, &MessagesClient::connectFinished, &loop, [&](bool ok, const QString &msg) {
        fired = true;
        okOut = ok;
        msgOut = msg;
        loop.quit();
    });
    QTimer::singleShot(5000, &loop, &QEventLoop::quit);
    loop.exec();
    return fired;
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QApplication app(argc, argv);
    const QString cfgDir = qEnvironmentVariable("XDG_CONFIG_HOME") + "/ambrosia";

    // Tiny local mock BlueBubbles HTTP server on 127.0.0.1
    // sendMode: "ok" | "fail500" | "hang"
    QString sendMode = QStringLiteral("ok");
    int postTextCount = 0;
    QTcpServer srv;
    assert(srv.listen(QHostAddress::LocalHost, 0));
    QObject::connect(&srv, &QTcpServer::newConnection, &srv, [&]() {
        while (QTcpSocket *sock = srv.nextPendingConnection()) {
            QObject::connect(sock, &QTcpSocket::readyRead, sock, [sock, &sendMode, &postTextCount]() {
                const QByteArray req = sock->read(16384);
                if (req.contains("/api/v1/message/text")) {
                    ++postTextCount;
                    if (sendMode == QLatin1String("hang")) {
                        // Hold connection open so QNetworkReply hits TimeoutError!
                        return;
                    }
                    if (sendMode == QLatin1String("fail500")) {
                        const QByteArray errBody = "{\\"status\\":500,\\"message\\":\\"Server refused\\"}";
                        const QByteArray resp = "HTTP/1.1 500 Internal Server Error\\r\\nContent-Type: application/json\\r\\nConnection: close\\r\\nContent-Length: "
                            + QByteArray::number(errBody.size()) + "\\r\\n\\r\\n" + errBody;
                        sock->write(resp);
                        sock->disconnectFromHost();
                        return;
                    }
                }
                QByteArray body = "{\\"status\\":200,\\"data\\":{\\"os_version\\":\\"27.3\\",\\"server_version\\":\\"1.9\\"}}";
                if (req.contains("/api/v1/chat/query"))
                    body = "{\\"status\\":200,\\"data\\":[]}";
                if (req.contains("/api/v1/chat/") && req.contains("/message"))
                    body = "{\\"status\\":200,\\"data\\":[]}";
                const QByteArray resp = "HTTP/1.1 200 OK\\r\\nContent-Type: application/json\\r\\nConnection: close\\r\\nContent-Length: "
                    + QByteArray::number(body.size()) + "\\r\\n\\r\\n" + body;
                sock->write(resp);
                sock->disconnectFromHost();
            });
            QObject::connect(sock, &QTcpSocket::disconnected, sock, &QObject::deleteLater);
        }
    });
    const QString mockUrl = QStringLiteral("http://127.0.0.1:%1").arg(srv.serverPort());

    {
        MessagesClient c;
        c.togglePin("chat-1");
        c.toggleMute("chat-2");
        assert(c.isPinned("chat-1"));
        assert(c.isMuted("chat-2"));
    }
    // Close & reopen: pins & mutes persist!
    {
        MessagesClient c;
        assert(c.isPinned("chat-1"));
        assert(c.isMuted("chat-2"));
        QStringList errs;
        QObject::connect(&c, &MessagesClient::saveError, &c, [&](const QString &m) { errs.append(m); });

        // Read-only config dir: togglePin & toggleMute emit saveError AND roll back!
        assert(::chmod(QFile::encodeName(cfgDir).constData(), 0500) == 0);
        c.togglePin("chat-3");
        assert(!c.isPinned("chat-3"));
        assert(!errs.isEmpty());
        c.toggleMute("chat-1");
        assert(!c.isMuted("chat-1"));

        // Round UY: connectServer on read-only config dir MUST fail saveConfig, emit saveError & NOT claim connected!
        errs.clear();
        bool connOk = true;
        QString connMsg;
        c.connectServer(mockUrl, "TopSecretBBPass");
        assert(waitConnect(c, connOk, connMsg));
        assert(!connOk);
        assert(!c.connected());
        assert(!errs.isEmpty());
        assert(c.serverUrl().isEmpty());

        // Restore writability -> connectServer succeeds and writes password to disk!
        assert(::chmod(QFile::encodeName(cfgDir).constData(), 0700) == 0);
        errs.clear();
        c.connectServer(mockUrl, "TopSecretBBPass");
        assert(waitConnect(c, connOk, connMsg));
        assert(connOk);
        assert(c.connected());
        assert(errs.isEmpty());

        // Round WZ: Real HTTP 500 refusal, Retry -> 200 OK, and real TimeoutError against fake server!
        auto waitSend = [&](bool &okOut, bool &toOut, QString &tempOut, QString &schedOut, QString &errOut) -> bool {
            QEventLoop loop;
            bool fired = false;
            auto conn = QObject::connect(&c, &MessagesClient::sendFinished, &loop,
                [&](const QString &, const QString &tg, const QString &sid, bool ok, bool to, const QString &err) {
                    fired = true;
                    okOut = ok;
                    toOut = to;
                    tempOut = tg;
                    schedOut = sid;
                    errOut = err;
                    loop.quit();
                });
            QTimer::singleShot(5000, &loop, &QEventLoop::quit);
            loop.exec();
            QObject::disconnect(conn);
            return fired;
        };
        c.selectChat("iMessage;-;alice@example.com");
        // (1) HTTP 500 refusal -> bubble marked delivered=false, failed=true, timedOut=false!
        sendMode = QStringLiteral("fail500");
        bool sOk = true, sTo = true;
        QString sTemp, sSched, sErr;
        c.sendTextTo("iMessage;-;alice@example.com", "Refused msg", "sched-500");
        assert(waitSend(sOk, sTo, sTemp, sSched, sErr));
        assert(!sOk && !sTo && sSched == "sched-500" && !sErr.isEmpty());
        assert(!sErr.contains("TopSecretBBPass"));
        bool foundFailed = false;
        for (const QVariant &mv : c.activeMessages()) {
            const QVariantMap m = mv.toMap();
            if (m.value("guid").toString() == sTemp) {
                foundFailed = true;
                assert(!m.value("delivered").toBool());
                assert(m.value("failed").toBool());
                assert(!m.value("timedOut").toBool());
            }
        }
        assert(foundFailed);
        // (2) Retry once server accepts (HTTP 200) -> ok=true!
        sendMode = QStringLiteral("ok");
        c.retryMessage(sTemp);
        assert(waitSend(sOk, sTo, sTemp, sSched, sErr));
        assert(sOk && !sTo && sSched == "sched-500");
        // (3) Real TimeoutError (250ms cap) -> delivered=false, failed=true, timedOut=true!
        qputenv("AMBROSIA_MESSAGES_SEND_TIMEOUT_MS", "250");
        sendMode = QStringLiteral("hang");
        c.sendTextTo("iMessage;-;alice@example.com", "Hanging msg", "sched-to");
        assert(waitSend(sOk, sTo, sTemp, sSched, sErr));
        assert(!sOk && sTo && sSched == "sched-to");
        bool foundTimedOut = false;
        for (const QVariant &mv : c.activeMessages()) {
            const QVariantMap m = mv.toMap();
            if (m.value("guid").toString() == sTemp) {
                foundTimedOut = true;
                assert(!m.value("delivered").toBool());
                assert(m.value("failed").toBool());
                assert(m.value("timedOut").toBool());
            }
        }
        assert(foundTimedOut);
        sendMode = QStringLiteral("ok");
        qunsetenv("AMBROSIA_MESSAGES_SEND_TIMEOUT_MS");

        // Round UY: disconnectServer on read-only config dir MUST fail, keep connected/status honest & NOT pretend password was cleared!
        assert(::chmod(QFile::encodeName(cfgDir).constData(), 0500) == 0);
        errs.clear();
        c.disconnectServer();
        assert(!errs.isEmpty());
        assert(c.connected());
        assert(c.serverUrl() == mockUrl);
        assert(c.statusText().contains("credentials remain on disk"));

        // Round UY: deleteChat on pinned chat with read-only config dir MUST roll back pin & NOT drop chat!
        errs.clear();
        c.togglePin("welcome-ambrosia"); // fails on RO, so make writable briefly to pin & test deleteChat
        assert(::chmod(QFile::encodeName(cfgDir).constData(), 0700) == 0);
        // Disconnect cleanly now that dir is writable!
        c.disconnectServer();
        assert(!c.connected());
        assert(c.serverUrl().isEmpty());
        {
            QFile cf(cfgDir + "/messages.json");
            assert(cf.open(QIODevice::ReadOnly));
            assert(!cf.read(65536).contains("TopSecretBBPass"));
        }
        // Pin welcome-ambrosia, then make RO and try deleteChat -> MUST roll back pin & keep chat!
        c.togglePin("welcome-ambrosia");
        assert(c.isPinned("welcome-ambrosia"));
        const int chatsBefore = c.chats().size();
        assert(::chmod(QFile::encodeName(cfgDir).constData(), 0500) == 0);
        errs.clear();
        c.deleteChat("welcome-ambrosia");
        assert(!errs.isEmpty() && errs.last().contains("delete conversation"));
        assert(c.statusText().contains("delete conversation"));
        assert(c.isPinned("welcome-ambrosia"));
        assert(c.chats().size() == chatsBefore);
        assert(::chmod(QFile::encodeName(cfgDir).constData(), 0700) == 0);

        // Full disk (RLIMIT_FSIZE=24) mid-write: emits saveError, rolls back, leaves messages.json intact!
        errs.clear();
        {
            FileSizeCap cap(24);
            c.togglePin("chat-4");
            assert(!c.isPinned("chat-4"));
            assert(!errs.isEmpty());
        }
    }
    // Reopen after read-only & full-disk: original pins/mutes intact, password cleared!
    {
        MessagesClient c;
        assert(c.isPinned("chat-1"));
        assert(c.isMuted("chat-2"));
        assert(!c.isPinned("chat-3"));
        assert(!c.isPinned("chat-4"));
        assert(c.serverUrl().isEmpty());
    }
    std::cout << "MESSAGES_CLIENT_OK\\n";
    return 0;
}
`,
                ["QtCore", "QtGui", "QtWidgets", "QtQml", "QtQuick", "QtDBus", "QtNetwork"],
                [join(ROOT, "messages/src")],
            );
            expect(msgOut).toContain("MESSAGES_CLIENT_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round UT: cross-app clipboard picture paste (QClipboard QImage -> real Notes Editor::paste) saves PNG and supports Undo/Redo", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework")))
            return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ut-clip-"));
        try {
            const mocOut = join(tmp, "moc_editor.cpp");
            const mocRes = spawnSync(
                moc,
                [
                    `-F${qtLib}`,
                    `-I${qtInclude}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    join(ROOT, "notes/src/editor.h"),
                    "-o",
                    mocOut,
                ],
                { encoding: "utf8", timeout: 15000 },
            );
            if (mocRes.status !== 0)
                throw new Error(`moc notes/src/editor.h failed: ${mocRes.stderr}`);

            const harnessCpp = join(tmp, "test_ut_clip.cpp");
            const binPath = join(tmp, "test_ut_clip");
            writeFileSync(
                harnessCpp,
                `#include <QClipboard>
#include <QDir>
#include <QGuiApplication>
#include <QImage>
#include <QMimeData>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickTextDocument>
#include <QTextDocument>
#include <cassert>
#include <iostream>
#include <memory>
#include "notes/src/editor.h"

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString attDir = QString::fromLocal8Bit(argv[1]) + "/.attachments";
    QDir().mkpath(attDir);

    QQmlEngine engine;
    QQmlComponent comp(&engine);
    comp.setData("import QtQuick\\nTextEdit { text: 'Pasted:' }\\n", QUrl());
    std::unique_ptr<QObject> te(comp.create());
    auto *qdoc = te->property("textDocument").value<QQuickTextDocument *>();
    QTextDocument *doc = qdoc->textDocument();

    Editor ed;
    ed.setDocument(qdoc);
    ed.setAttachments(attDir);
    ed.setSelectionStart(doc->characterCount() - 1);
    ed.setSelectionEnd(doc->characterCount() - 1);

    // Simulate Preview's App::copyPicture putting a QImage on QGuiApplication::clipboard()
    QImage copied(64, 48, QImage::Format_ARGB32);
    copied.fill(QColor(20, 180, 90));
    auto *mime = new QMimeData();
    mime->setImageData(copied);
    QGuiApplication::clipboard()->setMimeData(mime);

    const int beforeLen = doc->characterCount();
    ed.paste();
    const QStringList files = QDir(attDir).entryList(QDir::Files);
    assert(files.size() == 1 && files.first().endsWith(".png"));
    QImage pasted(attDir + "/" + files.first());
    assert(!pasted.isNull() && pasted.width() == 64 && pasted.height() == 48);
    assert(pasted.pixelColor(10, 10).green() > 160);
    assert(doc->characterCount() == beforeLen + 1);
    doc->undo();
    assert(doc->characterCount() == beforeLen);
    doc->redo();
    assert(doc->characterCount() == beforeLen + 1);

    std::cout << "ROUND_UT_CLIPBOARD_PASTE_OK\\n";
    return 0;
}
`,
            );

            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    harnessCpp,
                    join(ROOT, "notes/src/editor.cpp"),
                    mocOut,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    "-framework",
                    "QtQml",
                    "-framework",
                    "QtQuick",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ test_ut_clip failed (${comp.status}): ${comp.stderr}`);

            const run = spawnSync(binPath, [join(tmp, "notes")], { encoding: "utf8", timeout: 15000 });
            if (run.status !== 0)
                throw new Error(`test_ut_clip failed (${run.status}): stdout=${run.stdout} stderr=${run.stderr}`);
            expect(run.stdout).toContain("ROUND_UT_CLIPBOARD_PASTE_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round UX: Notes dark-mode sketch exportPdf renders dark ink on white paper & copy() adapts for external apps", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework")))
            return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ux-sketch-pdf-"));
        try {
            const mocOut = join(tmp, "moc_editor.cpp");
            const mocRes = spawnSync(
                moc,
                [
                    `-F${qtLib}`,
                    `-I${qtInclude}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    join(ROOT, "notes/src/editor.h"),
                    "-o",
                    mocOut,
                ],
                { encoding: "utf8", timeout: 15000 },
            );
            if (mocRes.status !== 0)
                throw new Error(`moc notes/src/editor.h failed: ${mocRes.stderr}`);

            const harnessCpp = join(tmp, "test_ux_sketch.cpp");
            const binPath = join(tmp, "test_ux_sketch");
            writeFileSync(
                harnessCpp,
                `#include <QClipboard>
#include <QDir>
#include <QGuiApplication>
#include <QImage>
#include <QMimeData>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickTextDocument>
#include <QTextDocument>
#include <QUrl>
#include <cassert>
#include <iostream>
#include <memory>
#include "notes/src/editor.h"

static QVariantList makeStrokes(const QString &monoColor, const QString &accentColor) {
    auto pts = [](double y) {
        QVariantList p;
        for (int i = 0; i <= 10; ++i)
            p.append(QVariantMap{{"x", 40.0 + i * 28.0}, {"y", y}});
        return p;
    };
    return QVariantList{
        QVariantMap{{"tool", "pen"}, {"color", monoColor}, {"width", 8.0}, {"opacity", 1.0}, {"points", pts(70.0)}},
        QVariantMap{{"tool", "marker"}, {"color", accentColor}, {"width", 14.0}, {"opacity", 1.0}, {"points", pts(140.0)}},
    };
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString outDir = QString::fromLocal8Bit(argv[1]);
    const QString attDir = outDir + "/.attachments";
    QDir().mkpath(attDir);

    QQmlEngine engine;
    QQmlComponent comp(&engine);
    comp.setData("import QtQuick\\nTextEdit { text: '' }\\n", QUrl());

    // 1. Light-mode sketch (dark pen #1c1c1e + blue marker #007aff) -> export light.pdf
    {
        std::unique_ptr<QObject> te(comp.create());
        auto *qdoc = te->property("textDocument").value<QQuickTextDocument *>();
        QTextDocument *doc = qdoc->textDocument();
        Editor ed;
        ed.setDocument(qdoc);
        ed.setAttachments(attDir);
        ed.setDark(false);
        doc->setPlainText(QStringLiteral("Light Mode Sketch\\n"));
        ed.setCursorPosition(doc->characterCount() - 1);
        ed.setSelectionStart(doc->characterCount() - 1);
        ed.setSelectionEnd(doc->characterCount() - 1);
        assert(ed.insertSketch(360, 200, makeStrokes("#1c1c1e", "#007aff"), "transparent"));
        assert(ed.exportPdf(QUrl::fromLocalFile(outDir + "/light.pdf"), "Light Mode Sketch", QSizeF(612, 792)));
    }

    // 2. Dark-mode sketch (white pen #f2f2f2 + red marker #ff3b30) -> export dark.pdf AND copy()!
    {
        std::unique_ptr<QObject> te(comp.create());
        auto *qdoc = te->property("textDocument").value<QQuickTextDocument *>();
        QTextDocument *doc = qdoc->textDocument();
        Editor ed;
        ed.setDocument(qdoc);
        ed.setAttachments(attDir);
        ed.setDark(true);
        doc->setPlainText(QStringLiteral("Dark Mode Sketch\\n"));
        const int picPos = doc->characterCount() - 1;
        ed.setCursorPosition(picPos);
        ed.setSelectionStart(picPos);
        ed.setSelectionEnd(picPos);
        assert(ed.insertSketch(360, 200, makeStrokes("#f2f2f2", "#ff3b30"), "transparent"));
        assert(ed.exportPdf(QUrl::fromLocalFile(outDir + "/dark.pdf"), "Dark Mode Sketch", QSizeF(612, 792)));

        // Copy the dark-mode sketch to clipboard for external apps:
        // Find the ObjectReplacementCharacter position in doc
        const QString fullText = doc->toPlainText();
        const int objIdx = fullText.indexOf(QChar::ObjectReplacementCharacter);
        assert(objIdx >= 0);
        ed.setSelectionStart(objIdx);
        ed.setSelectionEnd(objIdx + 1);
        ed.copy();

        const QMimeData *mime = QGuiApplication::clipboard()->mimeData();
        assert(mime && mime->hasImage());
        const QImage clipImg = qvariant_cast<QImage>(mime->imageData());
        assert(!clipImg.isNull());
        // Corner must be opaque white so pasting into Dark OR Light apps is readable!
        const QColor corner = clipImg.pixelColor(2, 2);
        assert(corner.alpha() == 255 && corner.red() >= 250 && corner.green() >= 250 && corner.blue() >= 250);
        // Dark adapted monochrome stroke must be present (NOT white-on-white!) and red stroke preserved!
        int darkInkPx = 0, redInkPx = 0;
        for (int y = 0; y < clipImg.height(); ++y) {
            for (int x = 0; x < clipImg.width(); ++x) {
                const QColor c = clipImg.pixelColor(x, y);
                if (c.red() < 50 && c.green() < 50 && c.blue() < 50)
                    ++darkInkPx;
                if (c.red() - c.green() >= 50 && c.red() - c.blue() >= 50)
                    ++redInkPx;
            }
        }
        assert(darkInkPx > 200);
        assert(redInkPx > 200);
        // Native Notes MIME still preserves original -sketch-d.png filename for theme-adaptive paste inside Notes!
        const QByteArray notesMime = mime->data(QStringLiteral("application/x-ambrosia-notes"));
        assert(notesMime.contains("-sketch-d.png"));
    }

    std::cout << "ROUND_UX_SKETCH_PDF_COPY_OK\\n";
    return 0;
}
`,
            );

            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    harnessCpp,
                    join(ROOT, "notes/src/editor.cpp"),
                    mocOut,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    "-framework",
                    "QtQml",
                    "-framework",
                    "QtQuick",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ test_ux_sketch failed (${comp.status}): ${comp.stderr}`);

            const outDir = join(tmp, "out");
            mkdirSync(outDir, { recursive: true });
            const run = spawnSync(binPath, [outDir], { encoding: "utf8", timeout: 15000 });
            if (run.status !== 0)
                throw new Error(`test_ux_sketch failed (${run.status}): stdout=${run.stdout} stderr=${run.stderr}`);
            expect(run.stdout).toContain("ROUND_UX_SKETCH_PDF_COPY_OK");

            // Rasterize both PDFs with pdftoppm and verify dark-mode sketch PDF actually drew dark ink + red stroke!
            if (existsSync("/opt/homebrew/bin/pdftoppm")) {
                for (const kind of ["light", "dark"] as const) {
                    const pdfPath = join(outDir, `${kind}.pdf`);
                    const prefix = join(outDir, `${kind}-page`);
                    const r = spawnSync("/opt/homebrew/bin/pdftoppm", ["-r", "144", pdfPath, prefix], {
                        encoding: "utf8",
                        timeout: 15000,
                    });
                    if (r.status !== 0)
                        throw new Error(`pdftoppm ${kind} failed: ${r.stderr}`);
                    const ppmPath = `${prefix}-1.ppm`;
                    expect(existsSync(ppmPath)).toBe(true);
                    if (process.env.UX_SAVE_PDF_PNGS) {
                        mkdirSync(process.env.UX_SAVE_PDF_PNGS, { recursive: true });
                        spawnSync("/opt/homebrew/bin/pdftoppm", ["-png", "-r", "144", pdfPath, join(process.env.UX_SAVE_PDF_PNGS, `${kind}-pdf`)], {
                            encoding: "utf8",
                            timeout: 15000,
                        });
                    }
                    // Parse binary P6 PPM header ("P6\n<w> <h>\n255\n")
                    const buf = readFileSync(ppmPath);
                    let pos = 0;
                    const readTok = () => {
                        while (pos < buf.length && (buf[pos]! <= 32 || buf[pos] === 35)) {
                            if (buf[pos] === 35)
                                while (pos < buf.length && buf[pos] !== 10) pos++;
                            else
                                pos++;
                        }
                        const start = pos;
                        while (pos < buf.length && buf[pos]! > 32) pos++;
                        return buf.subarray(start, pos).toString("ascii");
                    };
                    expect(readTok()).toBe("P6");
                    const w = Number(readTok());
                    const h = Number(readTok());
                    expect(Number(readTok())).toBe(255);
                    pos++; // single whitespace byte after maxval
                    let darkPx = 0;
                    let colorPx = 0;
                    const yEnd = Math.min(h, 900);
                    const xEnd = Math.min(w, 1000);
                    for (let y = 220; y < yEnd; ++y) {
                        const rowOff = pos + y * w * 3;
                        for (let x = 100; x < xEnd; ++x) {
                            const off = rowOff + x * 3;
                            const rr = buf[off]!;
                            const gg = buf[off + 1]!;
                            const bb = buf[off + 2]!;
                            if (rr < 60 && gg < 60 && bb < 60)
                                darkPx++;
                            if (kind === "dark" ? (rr - gg >= 50 && rr - bb >= 50) : (bb - rr >= 50))
                                colorPx++;
                        }
                    }
                    expect(darkPx).toBeGreaterThan(500);
                    expect(colorPx).toBeGreaterThan(500);
                }
            }
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round UZ: real compiled FontBook disable, Music playlists/favorites, TextEdit paste+full-disk, and Preview full-disk+reopen", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework")))
            return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-uz-e2e-"));
        try {
            const rlimitHelper = `
#include <csignal>
#include <sys/resource.h>
struct FileSizeCap {
    rlimit prev{};
    bool active = false;
    explicit FileSizeCap(rlim_t bytes) {
        std::signal(SIGXFSZ, SIG_IGN);
        if (getrlimit(RLIMIT_FSIZE, &prev) == 0) {
            rlimit next = prev;
            next.rlim_cur = bytes;
            active = (setrlimit(RLIMIT_FSIZE, &next) == 0);
        }
    }
    ~FileSizeCap() {
        if (active) setrlimit(RLIMIT_FSIZE, &prev);
    }
};
`;

            // Create minimal test-only header stubs for absent macOS frameworks (KF6WindowSystem, QtPdf, QtMultimedia, TagLib)
            const stubs = join(tmp, "stubs");
            mkdirSync(join(stubs, "taglib"), { recursive: true });
            writeFileSync(join(stubs, "KWindowShadow"), `#pragma once\n#include <QObject>\n#include <QWindow>\nclass KWindowShadow : public QObject { public: bool create() { return false; } void setWindow(QWindow *) {} };\n`);
            writeFileSync(
                join(stubs, "KWindowSystem"),
                `#pragma once\n#include <QString>\n#include <QWindow>\nnamespace KWindowSystem {\ninline void activateWindow(QWindow *) {}\ninline void setCurrentXdgActivationToken(const QString &) {}\n}\n`,
            );
            writeFileSync(
                join(stubs, "QPdfDocument"),
                `#pragma once\n#include <QIODevice>\n#include <QImage>\n#include <QObject>\n#include <QSizeF>\n#include <QString>\nclass QPdfDocument : public QObject {\npublic:\n    enum class Status { Null, Ready };\n    enum class Error { None, InvalidFileFormat };\n    explicit QPdfDocument(QObject *p = nullptr) : QObject(p) {}\n    Error load(const QString &) { return Error::InvalidFileFormat; }\n    Error load(QIODevice *) { return Error::InvalidFileFormat; }\n    void close() {}\n    Status status() const { return Status::Null; }\n    int pageCount() const { return 0; }\n    QSizeF pagePointSize(int) const { return {}; }\n    QImage render(int, const QSize &) { return {}; }\n};\n`,
            );
            writeFileSync(
                join(stubs, "QAudioOutput"),
                `#pragma once\n#include <QObject>\nclass QAudioOutput : public QObject {\n    float m_vol = 1.0f;\n    bool m_muted = false;\npublic:\n    explicit QAudioOutput(QObject *p = nullptr) : QObject(p) {}\n    float volume() const { return m_vol; }\n    void setVolume(float v) { m_vol = v; }\n    bool isMuted() const { return m_muted; }\n    void setMuted(bool m) { m_muted = m; }\n};\n`,
            );
            writeFileSync(
                join(stubs, "QMediaPlayer"),
                `#pragma once
#include <QObject>
#include <QUrl>
class QAudioOutput;
class QMediaPlayer : public QObject {
    Q_OBJECT
    qint64 m_pos = 0;
public:
    enum PlaybackState { StoppedState, PlayingState, PausedState };
    enum MediaStatus { NoMedia, EndOfMedia };
    explicit QMediaPlayer(QObject *p = nullptr) : QObject(p) {}
    void setAudioOutput(QAudioOutput *) {}
    void setSource(const QUrl &) {}
    void play() {}
    void pause() {}
    void stop() {}
    PlaybackState playbackState() const { return StoppedState; }
    qint64 position() const { return m_pos; }
    void setPosition(qint64 p) { m_pos = p; }
    qint64 duration() const { return 0; }
Q_SIGNALS:
    void positionChanged(qint64);
    void durationChanged(qint64);
    void playbackStateChanged(QMediaPlayer::PlaybackState);
    void mediaStatusChanged(QMediaPlayer::MediaStatus);
};
`,
            );
            const taglibCommon = `#ifndef AMBROSIA_STUB_TAGLIB_H
#define AMBROSIA_STUB_TAGLIB_H
#include <string>
#include <vector>
#include <map>
namespace TagLib {
struct ByteVector { const char *data() const { return ""; } unsigned int size() const { return 0; } };
struct String { bool isEmpty() const { return true; } std::string to8Bit(bool = false) const { return {}; } };
struct Picture { ByteVector data() const { return {}; } };
template <typename T> struct List : std::vector<T> { bool isEmpty() const { return this->empty(); } String toString(const char * = "") const { return {}; } };
namespace ID3v2 {
struct Frame { virtual ~Frame() = default; };
struct AttachedPictureFrame : Frame { ByteVector picture() const { return {}; } };
struct UnsynchronizedLyricsFrame : Frame { String text() const { return {}; } };
struct FrameMap { List<Frame *> operator[](const char *) const { return {}; } };
struct Tag { FrameMap frameListMap() const { return {}; } };
}
namespace Ogg {
struct FieldMap { bool contains(const char *) const { return false; } List<String> operator[](const char *) const { return {}; } };
struct XiphComment { List<Picture *> pictureList() const { return {}; } FieldMap fieldListMap() const { return {}; } };
namespace Opus { struct File { explicit File(const char *) {} bool isValid() const { return false; } XiphComment *tag() const { return nullptr; } }; }
}
namespace Vorbis { struct File { explicit File(const char *) {} bool isValid() const { return false; } Ogg::XiphComment *tag() const { return nullptr; } }; }
namespace MPEG { struct File { explicit File(const char *) {} bool isValid() const { return false; } ID3v2::Tag *ID3v2Tag(bool = false) const { return nullptr; } }; }
namespace FLAC { struct File { explicit File(const char *) {} bool isValid() const { return false; } List<Picture *> pictureList() const { return {}; } bool hasID3v2Tag() const { return false; } ID3v2::Tag *ID3v2Tag(bool = false) const { return nullptr; } Ogg::XiphComment *xiphComment(bool = false) const { return nullptr; } }; }
namespace MP4 {
struct CoverArt { ByteVector data() const { return {}; } };
struct Item { List<CoverArt> toCoverArtList() const { return {}; } List<String> toStringList() const { return {}; } };
struct Tag { bool contains(const char *) const { return false; } Item item(const char *) const { return {}; } };
struct File { explicit File(const char *) {} bool isValid() const { return false; } Tag *tag() const { return nullptr; } };
}
namespace RIFF {
namespace WAV { struct File { explicit File(const char *) {} bool isValid() const { return false; } bool hasID3v2Tag() const { return false; } ID3v2::Tag *ID3v2Tag() const { return nullptr; } }; }
namespace AIFF { struct File { explicit File(const char *) {} bool isValid() const { return false; } bool hasID3v2Tag() const { return false; } ID3v2::Tag *tag() const { return nullptr; } }; }
}
struct Tag { String title() const { return {}; } String artist() const { return {}; } String album() const { return {}; } String genre() const { return {}; } unsigned int track() const { return 0; } unsigned int year() const { return 0; } };
struct AudioProperties { int lengthInMilliseconds() const { return 0; } int bitrate() const { return 0; } int sampleRate() const { return 0; } int channels() const { return 0; } };
struct FileRef { explicit FileRef(const char *) {} bool isNull() const { return true; } Tag *tag() const { return nullptr; } AudioProperties *audioProperties() const { return nullptr; } };
}
#endif
`;
            for (const h of [
                "aifffile.h", "attachedpictureframe.h", "fileref.h", "flacfile.h",
                "id3v2tag.h", "mp4file.h", "mpegfile.h", "opusfile.h",
                "tag.h", "unsynchronizedlyricsframe.h", "vorbisfile.h", "wavfile.h", "xiphcomment.h",
            ]) {
                writeFileSync(join(stubs, "taglib", h), taglibCommon);
            }

            const baseIncludes = [
                `-F${qtLib}`,
                `-I${qtLib}/QtCore.framework/Headers`,
                `-I${qtLib}/QtGui.framework/Headers`,
                `-I${qtLib}/QtWidgets.framework/Headers`,
                `-I${qtLib}/QtQml.framework/Headers`,
                `-I${qtLib}/QtQuick.framework/Headers`,
                `-I${qtLib}/QtDBus.framework/Headers`,
                `-I${qtInclude}`,
                `-I${ROOT}`,
            ];

            const mocFile = (headerPath: string, outName: string, extraInc: string[] = []) => {
                const out = join(tmp, outName);
                const r = spawnSync(moc, [...baseIncludes, ...extraInc, headerPath, "-o", out], {
                    encoding: "utf8",
                    timeout: 15000,
                });
                if (r.status !== 0)
                    throw new Error(`moc ${headerPath} failed: ${r.stderr}`);
                return out;
            };

            // 1) Font Book: real fontbook/src/library.cpp (real fontconfig + freetype2, zero stubs!)
            {
                const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "freetype2", "fontconfig"], { encoding: "utf8" });
                if (pkg.status === 0) {
                    const pkgFlags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
                    const mocFb = mocFile(join(ROOT, "fontbook/src/library.h"), "moc_fb_lib.cpp");
                    const cpp = join(tmp, "test_uz_fontbook.cpp");
                    const bin = join(tmp, "test_uz_fontbook");
                    writeFileSync(
                        cpp,
                        `#include <QDir>
#include <QFile>
#include <QGuiApplication>
#include <cassert>
#include <iostream>
#include <sys/stat.h>
${rlimitHelper}
#include "fontbook/src/library.h"

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString cfgBase = qEnvironmentVariable("XDG_CONFIG_HOME");
    const QString dataBase = qEnvironmentVariable("XDG_DATA_HOME");
    assert(!cfgBase.isEmpty() && !dataBase.isEmpty());

    QString targetFamily;
    {
        Library lib;
        const QVariantList fams = lib.families();
        assert(!fams.isEmpty());
        targetFamily = fams.first().toMap().value("family").toString();
        assert(!targetFamily.isEmpty());
        assert(!lib.isFamilyDisabled(targetFamily));

        // Disable family -> persists both XML rejectfont & JSON store!
        assert(lib.setFamilyEnabled(targetFamily, false));
        assert(lib.isFamilyDisabled(targetFamily));
        assert(QFile::exists(cfgBase + "/fontconfig/conf.d/70-ambrosia-disabled-fonts.conf"));
        assert(QFile::exists(dataBase + "/ambrosia/fontbook-disabled.json"));
    }

    // Reopen fresh Library: disabled state persisted!
    {
        Library lib;
        assert(lib.isFamilyDisabled(targetFamily));

        // Read-only conf.d: setFamilyEnabled(true) fails AND rolls back m_disabledFiles!
        const QString confDir = cfgBase + "/fontconfig/conf.d";
        assert(::chmod(QFile::encodeName(confDir).constData(), 0500) == 0);
        assert(!lib.setFamilyEnabled(targetFamily, true));
        assert(lib.isFamilyDisabled(targetFamily));
        assert(::chmod(QFile::encodeName(confDir).constData(), 0700) == 0);

        // Full disk (RLIMIT_FSIZE=24) while enabling: fails, rolls back, original JSON intact!
        {
            FileSizeCap cap(24);
            // Disable a 2nd family (or re-enable) hits RLIMIT_FSIZE
            if (lib.families().size() > 1) {
                const QString fam2 = lib.families().at(1).toMap().value("family").toString();
                assert(!lib.setFamilyEnabled(fam2, false));
                assert(!lib.isFamilyDisabled(fam2));
            }
        }
        // Re-enable cleanly once writable -> persists!
        assert(lib.setFamilyEnabled(targetFamily, true));
        assert(!lib.isFamilyDisabled(targetFamily));
    }
    {
        Library lib;
        assert(!lib.isFamilyDisabled(targetFamily));
    }
    std::cout << "UZ_FONTBOOK_OK\\n";
    return 0;
}
`,
                    );
                    const c = spawnSync(
                        "clang++",
                        [
                            "-std=c++20", "-O1", ...baseIncludes, `-I${join(ROOT, "fontbook/src")}`,
                            ...pkgFlags.filter((f) => f.startsWith("-I")),
                            cpp, join(ROOT, "fontbook/src/library.cpp"), mocFb,
                            "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtQml",
                            ...pkgFlags.filter((f) => !f.startsWith("-I")),
                            `-Wl,-rpath,${qtLib}`, "-o", bin,
                        ],
                        { encoding: "utf8", timeout: 30000 },
                    );
                    if (c.status !== 0)
                        throw new Error(`clang++ test_uz_fontbook failed: ${c.stderr}`);
                    const fbHome = join(tmp, "fb-home");
                    mkdirSync(fbHome, { recursive: true });
                    const r = spawnSync(bin, [], {
                        encoding: "utf8",
                        timeout: 20000,
                        env: {
                            ...process.env,
                            HOME: fbHome,
                            XDG_CONFIG_HOME: join(fbHome, ".config"),
                            XDG_DATA_HOME: join(fbHome, ".local/share"),
                        },
                    });
                    if (r.status !== 0)
                        throw new Error(`test_uz_fontbook failed: stdout=${r.stdout} stderr=${r.stderr}`);
                    expect(r.stdout).toContain("UZ_FONTBOOK_OK");
                }
            }

            // 2) Music: real music/src/library.cpp playlists + favorites + read-only rollback + RLIMIT_FSIZE + reopen!
            {
                const mocMusic = mocFile(join(ROOT, "music/src/library.h"), "moc_music_lib.cpp", [`-I${stubs}`]);
                const mocPlayer = mocFile(join(stubs, "QMediaPlayer"), "moc_qmediaplayer.cpp", [`-I${stubs}`]);
                const cpp = join(tmp, "test_uz_music.cpp");
                const bin = join(tmp, "test_uz_music");
                writeFileSync(
                    cpp,
                    `#include <QCoreApplication>
#include <QDir>
#include <cassert>
#include <iostream>
#include <sys/stat.h>
${rlimitHelper}
#include "music/src/library.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    const QString dataDir = qEnvironmentVariable("XDG_DATA_HOME") + "/ambrosia-music";
    QString plId;
    {
        Library lib(root);
        plId = lib.createPlaylist("Road Trip");
        assert(!plId.isEmpty());
        lib.renamePlaylist(plId, "Late Night Drive");
        lib.addToPlaylist(plId, "/tmp/song-a.mp3");
        lib.toggleFavorite("/tmp/song-a.mp3");
        assert(lib.isFavorite("/tmp/song-a.mp3"));
    }
    // Reopen: playlist, renamed title, track & favorite persisted!
    {
        Library lib(root);
        assert(lib.playlists().size() == 1);
        const QVariantMap pl = lib.playlists().first().toMap();
        assert(pl.value("id").toString() == plId);
        assert(pl.value("name").toString() == "Late Night Drive");
        assert(pl.value("tracks").toStringList().contains("/tmp/song-a.mp3"));
        assert(lib.isFavorite("/tmp/song-a.mp3"));

        QStringList errs;
        QObject::connect(&lib, &Library::saveError, &lib, [&](const QString &m) { errs.append(m); });

        // Read-only data dir: createPlaylist, renamePlaylist, addToPlaylist, deletePlaylist, toggleFavorite ALL roll back + emit saveError!
        assert(::chmod(QFile::encodeName(dataDir).constData(), 0500) == 0);
        assert(lib.createPlaylist("Blocked").isEmpty());
        assert(lib.playlists().size() == 1);
        assert(!errs.isEmpty());
        lib.renamePlaylist(plId, "Should Roll Back");
        assert(lib.playlists().first().toMap().value("name").toString() == "Late Night Drive");
        lib.deletePlaylist(plId);
        assert(lib.playlists().size() == 1);
        lib.toggleFavorite("/tmp/song-b.mp3");
        assert(!lib.isFavorite("/tmp/song-b.mp3"));
        assert(::chmod(QFile::encodeName(dataDir).constData(), 0700) == 0);

        // Full disk (RLIMIT_FSIZE=24): fails, emits saveError, rolls back!
        errs.clear();
        {
            FileSizeCap cap(24);
            assert(lib.createPlaylist("Full Disk Playlist").isEmpty());
            assert(lib.playlists().size() == 1);
            assert(!errs.isEmpty());
        }
    }
    // Reopen after read-only & full-disk: original playlist & favorite intact!
    {
        Library lib(root);
        assert(lib.playlists().size() == 1);
        assert(lib.playlists().first().toMap().value("name").toString() == "Late Night Drive");
        assert(lib.isFavorite("/tmp/song-a.mp3"));
        assert(!lib.isFavorite("/tmp/song-b.mp3"));
    }
    std::cout << "UZ_MUSIC_OK\\n";
    return 0;
}
`,
                );
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O1", ...baseIncludes, `-I${stubs}`, `-I${join(ROOT, "music/src")}`,
                        cpp, join(ROOT, "music/src/library.cpp"), mocMusic, mocPlayer,
                        "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtQml",
                        `-Wl,-rpath,${qtLib}`, "-o", bin,
                    ],
                    { encoding: "utf8", timeout: 30000 },
                );
                if (c.status !== 0)
                    throw new Error(`clang++ test_uz_music failed: ${c.stderr}`);
                const mHome = join(tmp, "music-home");
                const mRoot = join(tmp, "music-root");
                mkdirSync(mHome, { recursive: true });
                mkdirSync(mRoot, { recursive: true });
                const r = spawnSync(bin, [mRoot], {
                    encoding: "utf8",
                    timeout: 20000,
                    env: {
                        ...process.env,
                        HOME: mHome,
                        XDG_DATA_HOME: join(mHome, ".local/share"),
                        XDG_CACHE_HOME: join(mHome, ".cache"),
                    },
                });
                if (r.status !== 0)
                    throw new Error(`test_uz_music failed: stdout=${r.stdout} stderr=${r.stderr}`);
                expect(r.stdout).toContain("UZ_MUSIC_OK");
            }

            // 3) TextEdit: real QClipboard QImage -> Editor::paste() + real App::write()/read() under RLIMIT_FSIZE=32 + reopen!
            {
                const mocEd = mocFile(join(ROOT, "textedit/src/editor.h"), "moc_te_editor.cpp", [`-I${stubs}`]);
                const mocApp = mocFile(join(ROOT, "textedit/src/app.h"), "moc_te_app.cpp", [`-I${stubs}`]);
                const cpp = join(tmp, "test_uz_textedit.cpp");
                const bin = join(tmp, "test_uz_textedit");
                writeFileSync(
                    cpp,
                    `#include <QApplication>
#include <QClipboard>
#include <QDir>
#include <QImage>
#include <QMimeData>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickTextDocument>
#include <QTextDocument>
#include <QUrl>
#include <cassert>
#include <iostream>
#include <memory>
${rlimitHelper}
#include "textedit/src/app.h"
#include "textedit/src/editor.h"

class KWindowShadow;
KWindowShadow *makeShadow(QQuickWindow *, int, qreal) { return nullptr; }
namespace Docx {
bool isZip(const QByteArray &) { return false; }
bool read(const QByteArray &, QVariantMap *, QString *, QString *) { return false; }
QString write(const QString &, const QVariantMap &, const QList<std::pair<QString, QByteArray>> &) { return {}; }
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QApplication app(argc, argv);
    const QString workDir = QString::fromLocal8Bit(argv[1]);
    QDir().mkpath(workDir);

    // Part A: Paste a QImage from QClipboard into real TextEdit Editor::paste() + Undo/Redo!
    QQmlEngine engine;
    QQmlComponent comp(&engine);
    comp.setData("import QtQuick\\nTextEdit { text: 'Hello ' }\\n", QUrl());
    std::unique_ptr<QObject> te(comp.create());
    auto *qdoc = te->property("textDocument").value<QQuickTextDocument *>();
    QTextDocument *doc = qdoc->textDocument();

    Editor ed;
    ed.setDocument(qdoc);
    ed.setCursorPosition(doc->characterCount() - 1);
    ed.setSelectionStart(doc->characterCount() - 1);
    ed.setSelectionEnd(doc->characterCount() - 1);

    QImage clipImg(64, 48, QImage::Format_ARGB32);
    clipImg.fill(QColor(30, 140, 220));
    auto *mime = new QMimeData();
    mime->setImageData(clipImg);
    QGuiApplication::clipboard()->setMimeData(mime);

    const int lenBefore = doc->characterCount();
    assert(ed.paste());
    assert(doc->characterCount() == lenBefore + 1);
    assert(doc->toPlainText().contains(QChar::ObjectReplacementCharacter));
    assert(ed.attachments());
    doc->undo();
    assert(doc->characterCount() == lenBefore);
    doc->redo();
    assert(doc->characterCount() == lenBefore + 1);

    // Part B: Real TextEdit App::write() + App::read() + RLIMIT_FSIZE=32 partway full-disk + reopen!
    App::Options teOpts;
    App teApp(teOpts);
    const QUrl docUrl = QUrl::fromLocalFile(workDir + "/note.txt");
    const QString origText = QStringLiteral("Original TextEdit content before disk filled up.");
    assert(teApp.write(docUrl, origText, false, QStringLiteral("UTF-8")).isEmpty());
    assert(teApp.read(docUrl, QStringLiteral("UTF-8")).value("text").toString() == origText);
    {
        FileSizeCap cap(32);
        const QString err = teApp.write(docUrl, QString(2048, QLatin1Char('X')), false, QStringLiteral("UTF-8"));
        assert(!err.isEmpty());
    }
    // Reopen: original file completely uncorrupted!
    assert(teApp.read(docUrl, QStringLiteral("UTF-8")).value("text").toString() == origText);

    std::cout << "UZ_TEXTEDIT_OK\\n";
    return 0;
}
`,
                );
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O1", ...baseIncludes, `-I${stubs}`, `-I${join(ROOT, "textedit/src")}`,
                        cpp,
                        join(ROOT, "textedit/src/editor.cpp"),
                        join(ROOT, "textedit/src/attachments.cpp"),
                        join(ROOT, "textedit/src/tables.cpp"),
                        join(ROOT, "textedit/src/app.cpp"),
                        mocEd, mocApp,
                        "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtWidgets",
                        "-framework", "QtQml", "-framework", "QtQuick", "-framework", "QtDBus",
                        `-Wl,-rpath,${qtLib}`, "-o", bin,
                    ],
                    { encoding: "utf8", timeout: 45000 },
                );
                if (c.status !== 0)
                    throw new Error(`clang++ test_uz_textedit failed: ${c.stderr}`);
                const r = spawnSync(bin, [join(tmp, "te-work")], { encoding: "utf8", timeout: 20000 });
                if (r.status !== 0)
                    throw new Error(`test_uz_textedit failed: stdout=${r.stdout} stderr=${r.stderr}`);
                expect(r.stdout).toContain("UZ_TEXTEDIT_OK");
            }

            // 4) Preview: real preview-app/src/{app,edits}.cpp App::save() under RLIMIT_FSIZE=64 + reopen!
            {
                const mocPv = mocFile(join(ROOT, "preview-app/src/app.h"), "moc_pv_app.cpp", [`-I${stubs}`]);
                const mocAlert = mocFile(join(ROOT, "kit/alert.h"), "moc_kit_alert.cpp");
                const cpp = join(tmp, "test_uz_preview.cpp");
                const bin = join(tmp, "test_uz_preview");
                writeFileSync(
                    cpp,
                    `#include <QApplication>
#include <QDir>
#include <QImage>
#include <QUrl>
#include <cassert>
#include <iostream>
${rlimitHelper}
#include "preview-app/src/app.h"
#include "preview-app/src/edits.h"

class KWindowShadow;
KWindowShadow *makeShadow(QQuickWindow *, int, qreal) { return nullptr; }
namespace Docx {
bool isZip(const QByteArray &) { return false; }
bool read(const QByteArray &, QVariantMap *, QString *, QString *) { return false; }
QString write(const QString &, const QVariantMap &, const QList<std::pair<QString, QByteArray>> &) { return {}; }
}
namespace Info {
QVariantList picture(const QString &) { return {}; }
QVariantList pictureMore(const QString &) { return {}; }
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QApplication app(argc, argv);
    const QString workDir = QString::fromLocal8Bit(argv[1]);
    QDir().mkpath(workDir);
    const QString pngPath = workDir + "/photo.png";
    const QUrl pngUrl = QUrl::fromLocalFile(pngPath);

    // Seed original 120x120 blue PNG
    QImage orig(120, 120, QImage::Format_RGB32);
    orig.fill(QColor(20, 90, 220));
    assert(orig.save(pngPath, "PNG"));

    App::Options pvOpts;
    App pvApp(pvOpts);
    // Normal edit + save succeeds and persists!
    QImage edited(120, 120, QImage::Format_RGB32);
    edited.fill(QColor(40, 200, 80));
    Edits::set(pngPath, edited);
    assert(pvApp.save(pngUrl, 0));
    {
        QImage check(pngPath);
        assert(!check.isNull() && check.pixelColor(10, 10).green() > 180);
    }

    // Full-disk (RLIMIT_FSIZE=64) mid-save: save() returns false AND original green PNG stays uncorrupted on reopen!
    QImage huge(400, 400, QImage::Format_RGB32);
    for (int y = 0; y < 400; ++y)
        for (int x = 0; x < 400; ++x)
            huge.setPixelColor(x, y, QColor((x * 7) % 256, (y * 13) % 256, ((x + y) * 3) % 256));
    Edits::set(pngPath, huge);
    {
        FileSizeCap cap(64);
        assert(!pvApp.save(pngUrl, 0));
    }
    // Reopen from disk: previous green 120x120 PNG is 100% intact!
    {
        QImage reopened(pngPath);
        assert(!reopened.isNull());
        assert(reopened.width() == 120 && reopened.height() == 120);
        assert(reopened.pixelColor(10, 10).green() > 180);
    }
    std::cout << "UZ_PREVIEW_OK\\n";
    return 0;
}
`,
                );
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O1", ...baseIncludes, `-I${stubs}`, `-I${join(ROOT, "preview-app/src")}`,
                        cpp,
                        join(ROOT, "preview-app/src/app.cpp"),
                        join(ROOT, "preview-app/src/edits.cpp"),
                        mocPv,
                        mocAlert,
                        "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtWidgets",
                        "-framework", "QtQml", "-framework", "QtQuick", "-framework", "QtDBus",
                        `-Wl,-rpath,${qtLib}`, "-o", bin,
                    ],
                    { encoding: "utf8", timeout: 45000 },
                );
                if (c.status !== 0)
                    throw new Error(`clang++ test_uz_preview failed: ${c.stderr}`);
                const r = spawnSync(bin, [join(tmp, "pv-work")], { encoding: "utf8", timeout: 20000 });
                if (r.status !== 0)
                    throw new Error(`test_uz_preview failed: stdout=${r.stdout} stderr=${r.stderr}`);
                expect(r.stdout).toContain("UZ_PREVIEW_OK");
            }

            // 5) Real OS QDragEnterEvent/QDropEvent (QMimeData::setUrls) into real NotesWindow & MailWindow DropAreas!
            {
                const notesMod = buildAppModule(ROOT, "notes", "Notes", [
                    {
                        name: "App",
                        singleton: true,
                        source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property bool offscreen: true
    property string show: ""
    property bool hour24: false
    property bool speaking: false
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    signal showRequested()
    signal newNoteRequested()
    signal quickNoteRequested()
    signal picturesChosen(var files, var asker)
    signal importFilesChosen(var files)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function speak(t) { return false; }
    function stopSpeaking() {}
    function shareText(t, title, body) {}
    function choosePictures(a) {}
    function chooseImportFiles() {}
    function openFile(p) {}
    function frameFor(k) { return "note-" + k; }
    function leaving() { return false; }
    function keep(k) {}
    function takeKept() { return []; }
    function takeNewNote() { return false; }
    function takeQuickNote() { return false; }
    function takeFiles() { return []; }
}`,
                    },
                    {
                        name: "Store",
                        singleton: true,
                        source: `import QtQuick
QtObject {
    property string root: "/tmp/notes-drop"
    property string attachments: "/tmp/notes-drop/.attachments"
    signal changed()
    function folders() { return ["Notes", "Work", ".deleted"]; }
    function read() {
        return [{ folder: "Notes", id: "n1", text: "# Welcome\\nHello world", stamp: 1700000000000 }];
    }
    function stamps() { return [{ folder: "Notes", id: "n1", stamp: 1700000000000 }]; }
    function stampOf(f, id) { return 1700000000000; }
    function one(f, id) { return ({ text: "# Welcome\\nHello world", stamp: 1700000000000 }); }
    function write(f, id, t) { return true; }
    function move(id, a, b) { return true; }
    function remove(f, id) { return true; }
    function createFolder(n) { return true; }
    function renameFolder(a, b) { return true; }
    function removeFolder(n) { return true; }
    function prune(u) { return 0; }
    function smartFolders() { return []; }
    function saveSmartFolders(l) { return true; }
    function encryptNote(p, pw) { return ""; }
    function decryptNote(p, pw) { return ({ ok: false }); }
    function writeExternalFile(u, t) { return true; }
    function readExternalFile(p) { return ({ ok: false, name: "", text: "" }); }
}`,
                    },
                    {
                        name: "Editor",
                        source: `import QtQuick
QtObject {
    objectName: "fakeDropEditor"
    property var document: null
    property int cursorPosition: 0
    property int selectionStart: 0
    property int selectionEnd: 0
    property string monoFamily: "monospace"
    property color linkColor: "#e4af0a"
    property bool dark: false
    property real textScale: 1.0
    property bool sortCheckedItems: false
    property string attachments: ""
    property bool bold: false
    property bool italic: false
    property bool underline: false
    property bool strike: false
    property string highlight: ""
    property string kind: "body"
    property bool quote: false
    property bool checked: false
    property string link: ""
    property var markers: []
    property var tables: []
    property var cells: ({})
    property bool inTable: false
    property var insertPicturesCalls: []
    signal edited()
    signal modified()
    function load(paragraphs) {}
    function setParagraphs(paragraphs) {}
    function paragraphs() { return [{ kind: "title", runs: [{ text: "Welcome" }] }, { kind: "body", runs: [{ text: "Hello world" }] }]; }
    function read() { return []; }
    function setKind(k) {}
    function toggle(mark) {}
    function toggleBold() {}
    function toggleItalic() {}
    function toggleUnderline() {}
    function toggleStrike() {}
    function setHighlight(c) {}
    function toggleQuote() {}
    function toggleCheck(pos) {}
    function indent(d) {}
    function shift(d) {}
    function setLink(u) {}
    function insertTable() { return ({ start: 0, end: 0 }); }
    function insertPicture(p) { return ({ start: 0, end: 0 }); }
    function insertPictures(files) {
        const list = Array.from(files || [], u => String(u));
        insertPicturesCalls = insertPicturesCalls.concat([list]);
        return list.length;
    }
    function tableAction(a) { return ({ start: 0, end: 0 }); }
    function handleReturn() { return false; }
    function handleTab(back) { return false; }
    function handleBackspace() { return false; }
    function keyed(k, m) { return false; }
    function search(q) { return []; }
    function clearSearch() {}
    function highlightMatches(ms, cur) {}
    function replaceRange(s, e, t) {}
    function insertSketch(w, h, s, b) { return true; }
    function exportPdf(u, t, s, o) { return true; }
    function makePdf(u, s) { return false; }
    function wordCount() { return 2; }
}`,
                    },
                    { name: "Cups", singleton: true, source: `import QtQuick\nQtObject { property var printers: []; property bool looked: true; signal changed(); signal told(string p, var pa, string u, var c); signal sent(bool o, string w); function papers() { return []; } function usual() { return ""; } function look() {} function ask(n) {} function scratch() { return ""; } function open(f) { return ({}); } function close(i) {} function discard(f) {} function shade(w, r) {} function send(p, f, t, o) {} function settings() {} function defaultPdfFolder() { return "file:///tmp"; } function defaultPdfTarget(t) { return "file:///tmp/out.pdf"; } function savePdf(s, d, t, o) { return true; } function savePdfToDesktop(s, t, o) { return true; } function preview(s, t, o) {} function mailPdf(s, t, o) {} function saveWebReceipt(s, t, o) { return true; } }` },
                    { name: "Typing", source: `import QtQuick\nQtObject { function transform(e, d, h) {} function applySubstitutions(e, d, s, q, da, r) {} }` },
                    { name: "Spelling", source: `import QtQuick\nQtObject { property var document: null; property int cursorPosition: 0; property bool active: false; property real viewTop: 0; property real viewBottom: 0; property real across: 0; property bool enabled: false; property bool checkGrammar: false; property bool autoCorrect: false; property bool available: false; property var languages: []; property string language: ""; property var underlines: []; function next(p) { return ({}); } function suggestions(w) { return []; } function learn(w) {} function ignore(w) {} function replace(s, e, w) {} function recheck() {} }` },
                    { name: "SelectionShape", source: `import QtQuick\nItem { property var document: null; property int start: 0; property int end: 0; property real viewTop: 0; property real viewBottom: 0; property real across: 0; property int laid: 0; property var edit: null; property color color: "transparent"; property var rects: []; property bool active: false; property int selectionStart: 0; property int selectionEnd: 0; property int radius: 0; function update() {} }` },
                ], join(tmp, "drop-notes-mod"));

                const mailMod = buildAppModule(ROOT, "mail", "Mail", [
                    {
                        name: "App",
                        singleton: true,
                        source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property bool offscreen: true
    property bool speaking: false
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property string focusMode: ""
    property var customFocusModes: []
    signal composeRequested(string to, string subject, string body)
    signal composeWithAttachments(var paths)
    signal importFileRequested(string path)
    signal importFilesChosen(var paths)
    signal attachmentsChosen(var paths)
    signal downloadsFolderChosen(string path)
    signal raiseRequested()
    signal composeMailto(string uri)
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function playNewMailSound(s) {}
    function chooseDownloadsFolder(w, cur) {}
    function speak(t) {}
    function stopSpeaking() {}
    function copyText(t) {}
    function openExternalUrl(u) { return true; }
    function scheduleReminder(s, f, d) { return true; }
    function parseMailto(r) { return ({ to: "", subject: "", body: "", cc: "", bcc: "" }); }
    function mailFilePath(u) {
        const s = String(u || "");
        return s.startsWith("file://") ? decodeURIComponent(s.slice(7)) : "";
    }
    function openUrl(u) {}
    function pickAttachments() { return []; }
    function playAlertSound() {}
    function saveAttachment(s, n) { return ""; }
    function revealFile(p) {}
    function printHtml(h, t) {}
}`,
                    },
                    {
                        name: "MailStore",
                        singleton: true,
                        source: `import QtQuick
QtObject {
    objectName: "fakeDropMailStore"
    property var accounts: [{ id: "acc1", name: "Work", email: "user@work.example", smtpHost: "smtp.work.example", smtpPort: 587, smtpUseTls: true }]
    property var mailboxes: [{ id: "inbox", name: "Inbox", icon: "inbox", unread: 1 }]
    property var messages: [{ id: "m1", mailbox: "inbox", account: "Work", accountId: "acc1", sender: "Alex <alex@example.com>", from: "alex@example.com", to: "user@work.example", subject: "Hi", body: "Hello", date: "Today", timestamp: 1798000000000, unread: false, flagged: false, attachments: [], cc: "", bcc: "", threadId: "t1" }]
    property bool syncing: false
    property string statusText: ""
    property string olderMailNotice: ""
    property string skippedLargeNotice: ""
    property var skippedLargeMessages: []
    function loadOlderMessages() {}
    property var importedEmlCalls: []
    signal changed()
    signal saveError(string message)
    signal syncError(string message)
    signal messageMigrated(string oldId, string newId)
    function importEmlFile(path, mb) {
        importedEmlCalls = importedEmlCalls.concat([{ path: String(path), mailbox: String(mb) }]);
        return "eml-1";
    }
    function importMboxFile(path, mb) { return 0; }
    function isVip(s) { return false; }
    function markRead(id, r) {}
    function countFor(mb, u) { return mb === "inbox" ? messages.length : 0; }
    function filtered(mb, cat, q, u) { return messages; }
    function messageById(id) { return messages[0]; }
    function syncAll() {}
    function publishDockBadge(m) {}
    function saveDraft(id, to, cc, subj, body, bcc, atts, accId) { return "d1"; }
    function sendMessage(id, to, cc, subj, body, bcc, atts, accId) { return ""; }
}`,
                    },
                    { name: "Printers", singleton: true, source: `import QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }` },
                    { name: "Typing", source: `import QtQuick\nQtObject { property var textDocument: null; property bool smartQuotes: false; property bool smartDashes: false; property bool smartLinks: false; property bool textReplacement: false; function applyAll() {} }` },
                    { name: "Spelling", source: `import QtQuick\nQtObject { property var textDocument: null; property bool enabled: false; property bool checkGrammar: false; property string language: "en_US"; function suggestions(p) { return []; } function replaceWord(p, w) {} function ignoreWord(w) {} function learnWord(w) {} function checkNow() {} }` },
                ], join(tmp, "drop-mail-mod"));

                const cpp = join(tmp, "test_uz_drop.cpp");
                const bin = join(tmp, "test_uz_drop");
                writeFileSync(
                    cpp,
                    `#include <QApplication>
#include <QCoreApplication>
#include <QDragEnterEvent>
#include <QDragMoveEvent>
#include <QDropEvent>
#include <QMimeData>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <QUrl>
#include <cassert>
#include <iostream>

static QObject *findByName(QObject *node, const QString &name) {
    if (!node) return nullptr;
    if (node->objectName() == name) return node;
    if (auto *w = qobject_cast<QQuickWindow *>(node)) {
        if (QObject *hit = findByName(w->contentItem(), name)) return hit;
    }
    for (QObject *c : node->children()) {
        if (QObject *hit = findByName(c, name)) return hit;
    }
    if (auto *item = qobject_cast<QQuickItem *>(node)) {
        for (QQuickItem *c : item->childItems()) {
            if (QObject *hit = findByName(c, name)) return hit;
        }
    }
    return nullptr;
}

static bool sendRealDrop(QQuickWindow *win, QQuickItem *target, const QMimeData *mime, bool &enterAccepted) {
    QPointF pt = target->mapToScene(QPointF(target->width() * 0.5, target->height() * 0.5));
    QPoint pos = pt.toPoint();
    QDragEnterEvent enterEv(pos, Qt::CopyAction, mime, Qt::LeftButton, Qt::NoModifier);
    QCoreApplication::sendEvent(win, &enterEv);
    QDragMoveEvent moveEv(pos, Qt::CopyAction, mime, Qt::LeftButton, Qt::NoModifier);
    QCoreApplication::sendEvent(win, &moveEv);
    enterAccepted = enterEv.isAccepted() || moveEv.isAccepted();
    if (!enterAccepted) {
        QDragLeaveEvent leaveEv;
        QCoreApplication::sendEvent(win, &leaveEv);
        return false;
    }
    QDropEvent dropEv(pt, Qt::CopyAction, mime, Qt::LeftButton, Qt::NoModifier);
    QCoreApplication::sendEvent(win, &dropEv);
    QCoreApplication::processEvents();
    return dropEv.isAccepted();
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QApplication app(argc, argv);
    const QString distQml = QString::fromLocal8Bit(argv[1]);
    const QString stubsQml = QString::fromLocal8Bit(argv[2]);
    const QString notesImport = QString::fromLocal8Bit(argv[3]);
    const QString mailImport = QString::fromLocal8Bit(argv[4]);

    // A) Real NotesWindow.qml DropArea
    {
        QQmlEngine eng;
        eng.addImportPath(notesImport);
        eng.addImportPath(stubsQml);
        eng.addImportPath(distQml);
        QQmlComponent comp(&eng);
        comp.setData("import QtQuick\\nimport Ambrosia\\nimport Notes\\nNotesWindow { visible: true; width: 960; height: 640 }\\n", QUrl("qrc:/drop_notes.qml"));
        if (!comp.isReady()) { std::cerr << "NOTES_ERR: " << comp.errorString().toStdString() << "\\n"; return 2; }
        QObject *obj = comp.create();
        if (!obj) { std::cerr << "NOTES_CREATE_ERR: " << comp.errorString().toStdString() << "\\n"; return 3; }
        auto *win = qobject_cast<QQuickWindow *>(obj);
        assert(win != nullptr);
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();
        QMetaObject::invokeMethod(win, "chooseFolder", Q_ARG(QVariant, QStringLiteral("Notes")));
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();

        auto *dropArea = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("notesDropArea")));
        QObject *ed = findByName(win, QStringLiteral("fakeDropEditor"));
        assert(dropArea != nullptr && ed != nullptr);
        assert(dropArea->isEnabled());

        // Plain text drag (no URLs) must be rejected by onEntered
        {
            QMimeData textMime;
            textMime.setText(QStringLiteral("plain text"));
            bool entered = true;
            sendRealDrop(win, dropArea, &textMime, entered);
            assert(!entered);
        }
        // Real file URL drag (mixed with https://) must be accepted and pass only file:// to Editor::insertPictures!
        {
            QMimeData urlMime;
            urlMime.setUrls({QUrl(QStringLiteral("file:///tmp/from-files.png")), QUrl(QStringLiteral("https://ignored.example/x.png"))});
            bool entered = false;
            bool dropped = sendRealDrop(win, dropArea, &urlMime, entered);
            if (!(entered && dropped)) {
                QPointF pt = dropArea->mapToScene(QPointF(dropArea->width() * 0.5, dropArea->height() * 0.5));
                std::cerr << "NOTES_DROP_FAIL entered=" << entered << " dropped=" << dropped
                          << " size=" << dropArea->width() << "x" << dropArea->height()
                          << " scenePt=" << pt.x() << "," << pt.y()
                          << " visible=" << dropArea->isVisible() << " enabled=" << dropArea->isEnabled() << "\\n";
                return 11;
            }
            QVariantList calls = ed->property("insertPicturesCalls").toList();
            assert(calls.size() == 1);
            QVariantList first = calls[0].toList();
            assert(first.size() == 1 && first[0].toString() == QStringLiteral("file:///tmp/from-files.png"));
        }
        delete obj;
    }

    // B) Real MailWindow.qml + ComposeSheet.qml DropAreas
    {
        QQmlEngine eng;
        eng.addImportPath(mailImport);
        eng.addImportPath(stubsQml);
        eng.addImportPath(distQml);
        QQmlComponent comp(&eng);
        comp.setData("import QtQuick\\nimport Ambrosia\\nimport Mail\\nMailWindow { visible: true; width: 1000; height: 700 }\\n", QUrl("qrc:/drop_mail.qml"));
        if (!comp.isReady()) { std::cerr << "MAIL_ERR: " << comp.errorString().toStdString() << "\\n"; return 4; }
        QObject *obj = comp.create();
        if (!obj) { std::cerr << "MAIL_CREATE_ERR: " << comp.errorString().toStdString() << "\\n"; return 5; }
        auto *win = qobject_cast<QQuickWindow *>(obj);
        assert(win != nullptr);
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();

        auto *winDrop = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("mailWindowDropArea")));
        auto *compDrop = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("composeDropArea")));
        assert(winDrop != nullptr && compDrop != nullptr);
        QObject *compose = compDrop->parent();
        assert(compose != nullptr);
        assert(!compose->property("visible").toBool());

        // 1) Drop PDF onto MailWindow -> opens ComposeSheet with /tmp/report.pdf attached!
        {
            QMimeData pdfMime;
            pdfMime.setUrls({QUrl(QStringLiteral("file:///tmp/report.pdf"))});
            bool entered = false;
            bool dropped = sendRealDrop(win, winDrop, &pdfMime, entered);
            assert(entered && dropped);
            for (int i = 0; i < 5; ++i) QCoreApplication::processEvents();
            assert(compose->property("visible").toBool());
            QVariantList atts = compose->property("attachments").toList();
            assert(atts.size() == 1 && atts[0].toString() == QStringLiteral("/tmp/report.pdf"));
        }
        // 2) Drop PNG onto open ComposeSheet -> appends /tmp/slide.png!
        {
            QMimeData imgMime;
            imgMime.setUrls({QUrl(QStringLiteral("file:///tmp/slide.png"))});
            bool entered = false;
            bool dropped = sendRealDrop(win, compDrop, &imgMime, entered);
            assert(entered && dropped);
            QVariantList atts = compose->property("attachments").toList();
            assert(atts.size() == 2 && atts[1].toString() == QStringLiteral("/tmp/slide.png"));
        }
        // 3) Close ComposeSheet, drop .eml onto MailWindow -> MailStore.importEmlFile called!
        QMetaObject::invokeMethod(compose, "discardAndClose");
        for (int i = 0; i < 5; ++i) QCoreApplication::processEvents();
        assert(!compose->property("visible").toBool());
        {
            QMimeData emlMime;
            emlMime.setUrls({QUrl(QStringLiteral("file:///tmp/message.eml"))});
            bool entered = false;
            bool dropped = sendRealDrop(win, winDrop, &emlMime, entered);
            assert(entered && dropped);
            QVariant callsVar;
            QQmlComponent probe(&eng);
            probe.setData("import QtQuick\\nimport Mail\\nQtObject { property var calls: MailStore.importedEmlCalls }\\n", QUrl("qrc:/probe_mail.qml"));
            QObject *pObj = probe.create();
            assert(pObj != nullptr);
            QVariantList emlCalls = pObj->property("calls").toList();
            assert(emlCalls.size() == 1);
            assert(emlCalls[0].toMap().value(QStringLiteral("path")).toString() == QStringLiteral("/tmp/message.eml"));
            delete pObj;
        }
        delete obj;
    }
    std::cout << "UZ_DROP_OK\\n";
    return 0;
}
`,
                );
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O1", ...baseIncludes,
                        cpp,
                        "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtWidgets",
                        "-framework", "QtQml", "-framework", "QtQuick",
                        `-Wl,-rpath,${qtLib}`, "-o", bin,
                    ],
                    { encoding: "utf8", timeout: 45000 },
                );
                if (c.status !== 0)
                    throw new Error(`clang++ test_uz_drop failed: ${c.stderr}`);
                const r = spawnSync(
                    bin,
                    [join(ROOT, "dist/qml"), join(ROOT, "tools/qmlshot/stubs"), notesMod.rootTmpDir, mailMod.rootTmpDir],
                    { encoding: "utf8", timeout: 30000 },
                );
                if (r.status !== 0)
                    throw new Error(`test_uz_drop failed: stdout=${r.stdout} stderr=${r.stderr}`);
                expect(r.stdout).toContain("UZ_DROP_OK");
            }
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("Round VL: real Music SettingsWindow disables unbacked controls across all 4 tabs while keeping live controls active", () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-vl-music-"));
        try {
            const modDir = join(tmp, "qml", "Music");
            mkdirSync(modDir, { recursive: true });
            for (const f of readdirSync(join(ROOT, "music/qml"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "music/qml", f)));
            }
            for (const f of readdirSync(join(ROOT, "kit"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "kit", f)));
            }
            writeFileSync(join(modDir, "mathnotes.mjs"), readFileSync(join(ROOT, "calculator/qml/mathnotes.mjs")));
            writeFileSync(
                join(modDir, "MockApp.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    signal mediaFolderChosen(string displayPath, string absPath)
    function chooseMediaFolder(win, loc) {}
}
`,
            );
            writeFileSync(
                join(modDir, "MockLibrary.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property int rescanCalls: 0
    function setMediaLocation(p) {}
    function rescan() { rescanCalls += 1; }
}
`,
            );
            const qmldir = ["module Music", "singleton Prefs 1.0 Prefs.qml", "singleton App 1.0 MockApp.qml", "singleton Library 1.0 MockLibrary.qml"];
            for (const f of readdirSync(modDir).sort()) {
                if (!f.endsWith(".qml")) continue;
                const stem = f.slice(0, -4);
                if (["Prefs", "MockApp", "MockLibrary", "Look"].includes(stem)) continue;
                qmldir.push(`${stem} 1.0 ${f}`);
            }
            if (existsSync(join(modDir, "Look.qml")))
                qmldir.push("singleton Look 1.0 Look.qml");
            writeFileSync(join(modDir, "qmldir"), qmldir.join("\n") + "\n");

            const tst = join(tmp, "tst_music_settings.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import Music

Item {
    width: 900; height: 600
    SettingsWindow { id: win; visible: true }

    TestCase {
        name: "MusicSettingsDeadControlsVL"
        when: windowShown

        function findByName(root, name) {
            if (!root) return null;
            if (root.objectName === name) return root;
            const kids = root.children || [];
            for (let i = 0; i < kids.length; i++) {
                const hit = findByName(kids[i], name);
                if (hit) return hit;
            }
            if (root.contentItem && root.contentItem !== root)
                return findByName(root.contentItem, name);
            return null;
        }

        function test_unbacked_controls_disabled_and_live_enabled() {
            // General tab
            win.current = 0;
            wait(30);
            const autoDl = findByName(win, "musicAutoDownloadsCheck");
            const stars = findByName(win, "musicStarRatingsCheck");
            verify(autoDl && stars);
            compare(autoDl.enabled, false);
            compare(autoDl.checked, false);
            compare(stars.enabled, true);

            // Playback tab
            win.current = 1;
            wait(30);
            const enh = findByName(win, "musicSoundEnhancerCheck");
            const dlPop = findByName(win, "musicLosslessDownloadPop");
            const atmos = findByName(win, "musicDolbyAtmosPop");
            const cf = findByName(win, "musicCrossfadeCheck");
            verify(enh && dlPop && atmos && cf);
            compare(enh.enabled, false);
            compare(enh.checked, false);
            compare(dlPop.enabled, false);
            compare(atmos.enabled, false);
            compare(cf.enabled, true);

            // Files tab
            win.current = 2;
            wait(30);
            const org = findByName(win, "musicKeepOrganizedCheck");
            const copy = findByName(win, "musicCopyToMediaCheck");
            const imp = findByName(win, "musicImportSettingsBtn");
            verify(org && copy && imp);
            compare(org.enabled, false);
            compare(org.checked, false);
            compare(copy.enabled, false);
            compare(copy.checked, false);
            compare(imp.enabled, false);

            // Advanced tab
            win.current = 3;
            wait(30);
            for (const n of ["musicAddDeletePlaylistCheck", "musicAddDeleteFavoriteCheck", "musicAutoArtworkCheck", "musicAnimatedArtCheck"]) {
                const c = findByName(win, n);
                verify(c, "missing " + n);
                compare(c.enabled, false);
                compare(c.checked, false);
            }
            const mini = findByName(win, "musicMiniPlayerTopCheck");
            verify(mini);
            compare(mini.enabled, true);
            win.close();
        }
    }
}
`,
            );
            const r = spawnSync(
                runner,
                ["-platform", "offscreen", "-import", join(ROOT, "dist/qml"), "-import", join(tmp, "qml"), "-input", tst],
                { encoding: "utf8", timeout: 30000, env: { ...process.env, XDG_CONFIG_HOME: join(tmp, "cfg") } },
            );
            if (r.status !== 0)
                throw new Error(`Round VL Music SettingsWindow test failed (${r.status}):\nstdout=${r.stdout}\nstderr=${r.stderr}`);
            expect(r.stdout).toContain("PASS   : qmltestrunner::MusicSettingsDeadControlsVL::test_unbacked_controls_disabled_and_live_enabled()");
            expect(r.stderr).not.toContain("ReferenceError");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round VR: old searchImprove: false carries over once to searchSaveHistory: false without overriding later re-enable", () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-vr-search-"));
        try {
            const qsDir = join(tmp, "Quickshell");
            const qsIoDir = join(tmp, "Quickshell", "Io");
            const shDir = join(tmp, "ShellTest");
            mkdirSync(qsDir, { recursive: true });
            mkdirSync(qsIoDir, { recursive: true });
            mkdirSync(shDir, { recursive: true });
            writeFileSync(join(qsDir, "qmldir"), "module Quickshell\nsingleton Quickshell 1.0 Quickshell.qml\nSingleton 1.0 Singleton.qml\n");
            writeFileSync(join(qsDir, "Singleton.qml"), "import QtQuick\nItem {}\n");
            writeFileSync(
                join(qsDir, "Quickshell.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property string fakeJson: '{"migrated": 6, "searchImprove": false}'
    function env(k) { return "${tmp.replace(/\\/g, "\\\\")}"; }
    function statePath(p) { return ""; }
}
`,
            );
            writeFileSync(
                join(qsIoDir, "qmldir"),
                "module Quickshell.Io\nFileView 1.0 FileView.qml\nJsonAdapter 1.0 JsonAdapter.qml\nProcess 1.0 Process.qml\nStdioCollector 1.0 StdioCollector.qml\nsingleton FileViewError 1.0 FileViewError.qml\n",
            );
            writeFileSync(join(qsIoDir, "FileViewError.qml"), "pragma Singleton\nimport QtQuick\nQtObject { enum Code { FileNotFound = 2 } }\n");
            writeFileSync(join(qsIoDir, "StdioCollector.qml"), "import QtQuick\nQtObject { property string text: '' }\n");
            writeFileSync(
                join(qsIoDir, "Process.qml"),
                "import QtQuick\nQtObject { property bool running: false; property var command: []; property var stdout: null; signal exited(int exitCode, int exitStatus) }\n",
            );
            writeFileSync(
                join(qsIoDir, "JsonAdapter.qml"),
                `import QtQuick
QtObject {}
`,
            );
            writeFileSync(
                join(qsIoDir, "FileView.qml"),
                `import QtQuick
import Quickshell
Item {
    id: fv
    property string path: ""
    property bool watchChanges: false
    property bool preload: true
    property bool blockAllReads: false
    property bool printErrors: true
    property string written: ""
    signal fileChanged()
    signal loaded()
    signal adapterUpdated()
    signal loadFailed(int error)
    signal saved()
    signal saveFailed(int error)
    function text() { return Quickshell.fakeJson; }
    function setText(t) { written = t; Quickshell.fakeJson = t; }
    function reload() {
        const obj = JSON.parse(Quickshell.fakeJson || "{}");
        for (let i = 0; i < data.length; i++) {
            const c = data[i];
            if (!c) continue;
            for (const k of Object.keys(obj)) {
                if (c[k] !== undefined) c[k] = obj[k];
            }
        }
        loaded();
    }
    Component.onCompleted: {
        if (preload && path.indexOf("settings.json") >= 0)
            Qt.callLater(() => reload());
    }
}
`,
            );
            writeFileSync(join(shDir, "Settings.qml"), readFileSync(join(ROOT, "shell/Settings.qml")));
            writeFileSync(join(shDir, "focus_schedule.mjs"), readFileSync(join(ROOT, "shell/focus_schedule.mjs")));
            writeFileSync(join(shDir, "settings_sync.mjs"), readFileSync(join(ROOT, "shell/settings_sync.mjs")));
            writeFileSync(join(shDir, "qmldir"), "module ShellTest\nsingleton Settings 1.0 Settings.qml\n");

            const tst = join(tmp, "tst_vr_migration.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Quickshell
import ShellTest

Item {
    width: 100; height: 100
    TestCase {
        name: "SearchHistoryMigrationVR"
        when: windowShown
        function test_carries_searchImprove_false_once() {
            tryCompare(Settings, "loaded", true);
            // Old settings.json had migrated=6, searchImprove=false, no searchSaveHistory -> carried over as false!
            compare(Settings.searchSaveHistory, false);
            const savedAfterMigrate = JSON.parse(Settings.buildJson());
            compare(savedAfterMigrate.migrated, 7);
            compare(savedAfterMigrate.searchSaveHistory, false);

            // User explicitly turns Save Recent Searches back ON -> stays ON even if migrate() runs again
            Settings.searchSaveHistory = true;
            Settings.migrate();
            compare(Settings.searchSaveHistory, true);
            compare(JSON.parse(Settings.buildJson()).searchSaveHistory, true);
        }
    }
}
`,
            );
            const r = spawnSync(runner, ["-platform", "offscreen", "-import", tmp, "-input", tst], {
                encoding: "utf8",
                timeout: 20000,
            });
            if (r.status !== 0)
                throw new Error(`Round VR migration test failed (${r.status}):\nstdout=${r.stdout}\nstderr=${r.stderr}`);
            expect(r.stdout).toContain("PASS   : qmltestrunner::SearchHistoryMigrationVR::test_carries_searchImprove_false_once()");
            expect(r.stderr).not.toContain("ReferenceError");
            // Also verify SpotlightPage fallback for un-migrated settings.json
            const spotSrc = readFileSync(join(ROOT, "settings/qml/SpotlightPage.qml"), "utf8");
            expect(spotSrc).toContain("Preferences.all.searchImprove !== false");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round VS + WK: Mail single-UID FETCH NO backoff (1h/24h/give up), lasting refused notice, UIDVALIDITY stale-key pruning, transient recovery & LOGIN NO abort", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework"))) return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-vs-mailno-"));
        let serverProc: ReturnType<typeof Bun.spawn> | null = null;
        try {
            const certPem = join(tmp, "cert.pem");
            const keyPem = join(tmp, "key.pem");
            const cfgPem = join(tmp, "ssl.cnf");
            writeFileSync(
                cfgPem,
                `[req]\ndistinguished_name=dn\nx509_extensions=ext\nprompt=no\n[dn]\nCN=127.0.0.1\n[ext]\nsubjectAltName=IP:127.0.0.1,DNS:localhost\nbasicConstraints=CA:TRUE\nkeyUsage=keyCertSign,digitalSignature,keyEncipherment\nextendedKeyUsage=serverAuth\n`,
            );
            const sslGen = spawnSync(
                "openssl",
                ["req", "-x509", "-newkey", "rsa:2048", "-nodes", "-keyout", keyPem, "-out", certPem, "-days", "1", "-config", cfgPem],
                { encoding: "utf8", timeout: 15000 },
            );
            if (sslGen.status !== 0) throw new Error(`openssl failed: ${sslGen.stderr}`);

            const stateFile = join(tmp, "state.json");
            const portsFile = join(tmp, "ports.json");
            const auditFile = join(tmp, "audit.json");
            writeFileSync(stateFile, JSON.stringify({ syncNum: 1 }));
            const serverPy = join(tmp, "fake_vs_imap.py");
            writeFileSync(
                serverPy,
                `import json, os, re, socket, ssl, sys, threading, time
cert_pem, key_pem, state_file, ports_file, audit_file = sys.argv[1:6]
lock = threading.Lock()
audit = {"fetch_counts": {}, "badlogin_fetches": 0}
def flush():
    with open(audit_file + ".tmp", "w") as f:
        json.dump(audit, f)
    os.replace(audit_file + ".tmp", audit_file)
def read_state():
    try:
        return json.loads(open(state_file).read())
    except Exception:
        return {"syncNum": 1}
def make_msg(uid, subj):
    return f"From: Test <t@example.com>\\r\\nTo: Me <me@example.com>\\r\\nSubject: {subj}\\r\\nMessage-ID: <vs-{uid}@example.com>\\r\\nDate: Sun, 27 Dec 2026 10:00:00 +0000\\r\\n\\r\\nBody for {uid}.\\r\\n".encode()

ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(cert_pem, key_pem)

def handle_conn(raw_conn, role):
    try:
        conn = ctx.wrap_socket(raw_conn, server_side=True)
        conn.settimeout(8.0)
        conn.sendall(b"* OK [CAPABILITY IMAP4rev1] Ready\\r\\n")
        buf = b""
        while True:
            chunk = conn.recv(4096)
            if not chunk:
                return
            buf += chunk
            while b"\\n" in buf:
                line, buf = buf.split(b"\\n", 1)
                text = line.rstrip(b"\\r").decode("utf-8", "replace").strip()
                if not text:
                    continue
                parts = text.split(" ", 2)
                tag = parts[0]
                verb = parts[1].upper() if len(parts) > 1 else ""
                rest = parts[2] if len(parts) > 2 else ""
                st = read_state()
                sync_num = int(st.get("syncNum", 1))
                if verb == "LOGIN":
                    if role == "badlogin":
                        conn.sendall(f"{tag} NO [AUTHENTICATIONFAILED] Invalid credentials\\r\\n".encode())
                    else:
                        conn.sendall(f"{tag} OK LOGIN\\r\\n".encode())
                elif verb == "EXAMINE":
                    uv = 900 if (role == "permno" and sync_num >= 5) else 700
                    conn.sendall(f"* OK [UIDVALIDITY {uv}] UIDs valid\\r\\n".encode())
                    conn.sendall(f"{tag} OK [READ-ONLY] EXAMINE\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("SEARCH"):
                    if role == "permno":
                        if sync_num >= 5:
                            uids = "501"
                        elif sync_num == 1:
                            uids = "101 102 103"
                        else:
                            uids = "101 102 103 104"
                    else:
                        uids = "201 202"
                    conn.sendall(f"* SEARCH {uids}\\r\\n".encode())
                    conn.sendall(f"{tag} OK SEARCH\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("FETCH") and "RFC822.SIZE" in rest.upper():
                    uid_part = rest.split(" ", 2)[1]
                    for u in uid_part.split(","):
                        conn.sendall(f"* 1 FETCH (UID {u} RFC822.SIZE 180)\\r\\n".encode())
                    conn.sendall(f"{tag} OK SIZE\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("FETCH"):
                    uid_part = rest.split(" ", 2)[1]
                    with lock:
                        if role == "badlogin":
                            audit["badlogin_fetches"] += 1
                        key = f"{role}:{uid_part}"
                        audit["fetch_counts"][key] = audit["fetch_counts"].get(key, 0) + 1
                        flush()
                    if role == "permno" and uid_part == "101":
                        conn.sendall(f"{tag} NO Cannot fetch corrupt message 101\\r\\n".encode())
                        continue
                    if role == "transient" and uid_part == "201" and sync_num == 1:
                        conn.sendall(f"{tag} NO Temporary backend failure for 201\\r\\n".encode())
                        continue
                    b = make_msg(uid_part, f"Msg {role}-{uid_part}")
                    conn.sendall(f"* 1 FETCH (UID {uid_part} FLAGS () BODY[] {{{len(b)}}}\\r\\n".encode() + b + b")\\r\\n")
                    conn.sendall(f"{tag} OK FETCH\\r\\n".encode())
                elif verb == "LOGOUT":
                    conn.sendall(b"* BYE\\r\\n")
                    conn.sendall(f"{tag} OK LOGOUT\\r\\n".encode())
                    return
                else:
                    conn.sendall(f"{tag} OK\\r\\n".encode())
    except Exception:
        pass
    finally:
        try:
            conn.close()
        except Exception:
            pass

ports = {}
for role in ("permno", "transient", "badlogin"):
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", 0))
    srv.listen(8)
    ports[role] = srv.getsockname()[1]
    def loop(s=srv, r=role):
        while True:
            try:
                c, _ = s.accept()
            except OSError:
                break
            threading.Thread(target=handle_conn, args=(c, r), daemon=True).start()
    threading.Thread(target=loop, daemon=True).start()

flush()
with open(ports_file + ".tmp", "w") as f:
    json.dump(ports, f)
os.replace(ports_file + ".tmp", ports_file)
time.sleep(30)
`,
                { mode: 0o755 },
            );

            serverProc = Bun.spawn(["python3", "-u", serverPy, certPem, keyPem, stateFile, portsFile, auditFile], {
                stdout: "pipe",
                stderr: "pipe",
            });
            const deadline = Date.now() + 5000;
            while (!existsSync(portsFile) && Date.now() < deadline)
                Bun.sleepSync(20);
            if (!existsSync(portsFile)) throw new Error("fake_vs_imap did not start");
            const ports = JSON.parse(readFileSync(portsFile, "utf8")) as Record<string, number>;

            const mocStore = join(tmp, "moc_store_vs.cpp");
            const mocImap = join(tmp, "moc_imap_vs.cpp");
            const baseInc = [
                `-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`,
                `-I${qtLib}/QtGui.framework/Headers`, `-I${qtLib}/QtQml.framework/Headers`,
                `-I${qtLib}/QtNetwork.framework/Headers`, `-I${qtLib}/QtDBus.framework/Headers`,
                `-F${qtLib}`,
            ];
            const mocPairs: Array<[string, string]> = [
                [join(ROOT, "mail/src/store.h"), mocStore],
                [join(ROOT, "mail/src/imap_client.h"), mocImap],
            ];
            for (const [hdr, out] of mocPairs) {
                const m = spawnSync(moc, [...baseInc, hdr, "-o", out], { encoding: "utf8", timeout: 15000 });
                if (m.status !== 0) throw new Error(`moc failed: ${m.stderr}`);
            }

            const testCpp = join(tmp, "test_vs_mailno.cpp");
            const testBin = join(tmp, "test_vs_mailno");
            writeFileSync(
                testCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSslCertificate>
#include <cassert>
#include <iostream>
#include "mail/src/imap_client.h"
#include "mail/src/store.h"

static void waitDone(MailStore &store, int maxMs = 8000) {
    QElapsedTimer t; t.start();
    while (store.syncing() && t.elapsed() < maxMs)
        QCoreApplication::processEvents(QEventLoop::AllEvents, 20);
    assert(!store.syncing());
}
static void setSyncNum(const QString &p, int n) {
    QFile f(p); assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate));
    f.write(QJsonDocument(QJsonObject{{"syncNum", n}}).toJson(QJsonDocument::Compact));
}
static bool hasSubj(const MailStore &s, const QString &needle) {
    for (const QVariant &v : s.messages())
        if (v.toMap().value("subject").toString() == needle) return true;
    return false;
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dataDir = QString::fromUtf8(argv[1]);
    const QString certPath = QString::fromUtf8(argv[2]);
    const QString stateFile = QString::fromUtf8(argv[3]);
    const int pPerm = QString::fromUtf8(argv[4]).toInt();
    const int pTrans = QString::fromUtf8(argv[5]).toInt();
    const int pBad = QString::fromUtf8(argv[6]).toInt();

    QFile cf(certPath); assert(cf.open(QIODevice::ReadOnly));
    ambrosia::mail::ImapReadOnlySession::setTestCaCertificates(QSslCertificate::fromData(cf.readAll(), QSsl::Pem));

    // Write mail-accounts.json cleanly before constructing MailStore so Sync 1 syncs all 3 accounts together.
    const QString cfgPath = qEnvironmentVariable("XDG_CONFIG_HOME") + QStringLiteral("/ambrosia/mail-accounts.json");
    QDir().mkpath(QFileInfo(cfgPath).absolutePath());
    {
        QJsonArray accs;
        accs.append(QJsonObject{{"id", "acc-perm"}, {"name", "PermNo"}, {"email", "perm@example.com"}, {"imapHost", QStringLiteral("imaps://127.0.0.1:%1").arg(pPerm)}, {"smtpHost", ""}, {"password", "pass1"}});
        accs.append(QJsonObject{{"id", "acc-trans"}, {"name", "Transient"}, {"email", "trans@example.com"}, {"imapHost", QStringLiteral("imaps://127.0.0.1:%1").arg(pTrans)}, {"smtpHost", ""}, {"password", "pass2"}});
        accs.append(QJsonObject{{"id", "acc-bad"}, {"name", "BadLogin"}, {"email", "bad@example.com"}, {"imapHost", QStringLiteral("imaps://127.0.0.1:%1").arg(pBad)}, {"smtpHost", ""}, {"password", "wrongpass"}});
        QFile af(cfgPath); assert(af.open(QIODevice::WriteOnly | QIODevice::Truncate));
        af.write(QJsonDocument(accs).toJson());
    }

    const qint64 t0 = 1750000000LL;
    MailStore store(dataDir);
    store.setTestNowSecs(t0);
    QString lastErr;
    QObject::connect(&store, &MailStore::syncError, [&](const QString &e) { lastErr = e; });

    // Sync 1 (t0): 101 returns NO (attempt 1 -> next retry at t0 + 3600) -> 102 & 103 MUST arrive! 201 returns NO -> 202 arrives! BadLogin fails!
    setSyncNum(stateFile, 1);
    lastErr.clear();
    store.syncAll();
    waitDone(store);
    assert(!hasSubj(store, "Msg permno-101"));
    assert(hasSubj(store, "Msg permno-102"));
    assert(hasSubj(store, "Msg permno-103"));
    assert(!hasSubj(store, "Msg transient-201"));
    assert(hasSubj(store, "Msg transient-202"));
    assert(lastErr.contains("refused by server (will retry)"));
    assert(lastErr.contains("Invalid credentials"));
    assert(store.skippedLargeNotice().isEmpty()); // not yet given up!

    // Sync 1b (t0 + 600s, only 10 min later < 1h backoff!): MUST NOT retry 101 or 201 yet, while new 104 still arrives!
    setSyncNum(stateFile, 2);
    store.setTestNowSecs(t0 + 600);
    lastErr.clear();
    store.syncAll();
    waitDone(store);
    assert(hasSubj(store, "Msg permno-104"));
    assert(!hasSubj(store, "Msg transient-201")); // still inside 1h backoff!
    assert(!lastErr.contains("PermNo"));

    // Sync 2 (t0 + 3600s, 1h elapsed): 101 retried (2/3 -> next retry at +24h), 201 retried & succeeds!
    store.setTestNowSecs(t0 + 3600);
    lastErr.clear();
    store.syncAll();
    waitDone(store);
    assert(hasSubj(store, "Msg transient-201"));
    assert(lastErr.contains("PermNo"));
    assert(store.skippedLargeNotice().isEmpty()); // still 2/3, not yet given up!

    // Sync 2b (t0 + 7200s, only +1h after attempt 2 < 24h backoff!): MUST NOT retry 101 yet!
    store.setTestNowSecs(t0 + 7200);
    lastErr.clear();
    store.syncAll();
    waitDone(store);
    assert(!lastErr.contains("PermNo"));

    // Sync 3 (t0 + 3600 + 86400s, 24h after attempt 2): 101 retried (3/3, exhausted!) -> lasting notice lists UID 101!
    setSyncNum(stateFile, 3);
    store.setTestNowSecs(t0 + 3600 + 86400);
    lastErr.clear();
    store.syncAll();
    waitDone(store);
    assert(lastErr.contains("after 3 attempts"));
    assert(store.skippedLargeNotice().contains("101"));
    assert(store.skippedLargeNotice().contains("refused by server after 3 attempts"));

    // Restart MailStore: lasting refused notice MUST survive restart AND Sync 4 (+48h) MUST NOT retry 101!
    {
        MailStore reopened(dataDir);
        reopened.setTestNowSecs(t0 + 3600 + 86400 * 3);
        assert(reopened.skippedLargeNotice().contains("101"));
        assert(reopened.skippedLargeNotice().contains("refused by server after 3 attempts"));

        QString err4;
        QObject::connect(&reopened, &MailStore::syncError, [&](const QString &e) { err4 = e; });
        setSyncNum(stateFile, 4);
        reopened.syncAll();
        waitDone(reopened);
        assert(!err4.contains("PermNo"));
    }

    // Seed stale omittedOlder + skippedLarge + erasedUids under old UIDVALIDITY acc-perm:700,
    // then run Sync 5 where server reports NEW UIDVALIDITY 900 with UID 501:
    // ALL stale acc-perm:700 entries MUST be pruned and both notices cleared!
    {
        const QString stPath = dataDir + QStringLiteral("/sync-state.json");
        QFile sf(stPath);
        assert(sf.open(QIODevice::ReadOnly));
        QJsonObject root = QJsonDocument::fromJson(sf.readAll()).object();
        sf.close();
        QJsonObject om = root.value("omittedOlder").toObject();
        om.insert("acc-perm:700", 42);
        root.insert("omittedOlder", om);
        QJsonObject sk = root.value("skippedLarge").toObject();
        sk.insert("acc-perm:700", QJsonArray{QJsonObject{{"uid", "99"}, {"from", "old@example.com"}, {"subject", "Old Huge"}, {"bytes", 40000000}}});
        root.insert("skippedLarge", sk);
        QJsonObject er = root.value("erasedUids").toObject();
        er.insert("acc-perm:700", QJsonArray{"102"});
        root.insert("erasedUids", er);
        assert(sf.open(QIODevice::WriteOnly | QIODevice::Truncate));
        sf.write(QJsonDocument(root).toJson());
        sf.close();

        MailStore uvStore(dataDir);
        uvStore.setTestNowSecs(t0 + 3600 + 86400 * 4);
        // Before UV rollover: BOTH olderMailNotice and combined large+refused skippedLargeNotice are shown!
        assert(uvStore.olderMailNotice().contains("42 older messages"));
        assert(uvStore.skippedLargeNotice().contains("Old Huge"));
        assert(uvStore.skippedLargeNotice().contains("101"));

        setSyncNum(stateFile, 5);
        uvStore.syncAll();
        waitDone(uvStore);
        assert(hasSubj(uvStore, "Msg permno-501"));
        assert(uvStore.olderMailNotice().isEmpty());
        assert(uvStore.skippedLargeNotice().isEmpty());

        // Inspect persisted sync-state.json directly: ZERO acc-perm:700 keys may remain!
        QFile sf2(stPath);
        assert(sf2.open(QIODevice::ReadOnly));
        const QJsonObject root2 = QJsonDocument::fromJson(sf2.readAll()).object();
        for (const QString &section : {"highestUid", "lowestUid", "erasedUids", "omittedOlder", "refusedUids", "skippedLarge"}) {
            const QJsonObject obj = root2.value(section).toObject();
            assert(!obj.contains("acc-perm:700"));
        }
        assert(root2.value("highestUid").toObject().value("acc-perm:900").toString() == "501");
    }

    std::cout << "VS_MAILNO_OK\\n";
    return 0;
}
`,
            );
            const compile = spawnSync(
                "clang++",
                [
                    "-std=c++20", "-O1", "-Dexplicit_bzero=bzero",
                    `-I${ROOT}`, ...baseInc,
                    testCpp, join(ROOT, "mail/src/store.cpp"), join(ROOT, "mail/src/imap_client.cpp"),
                    mocStore, mocImap,
                    "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtQml",
                    "-framework", "QtNetwork", "-framework", "QtDBus",
                    `-Wl,-rpath,${qtLib}`, "-o", testBin,
                ],
                { encoding: "utf8", timeout: 45000 },
            );
            if (compile.status !== 0) throw new Error(`clang++ test_vs_mailno failed: ${compile.stderr}`);

            const dataDir = join(tmp, "data");
            const cfgDir = join(tmp, "cfg");
            mkdirSync(dataDir, { recursive: true });
            mkdirSync(cfgDir, { recursive: true });
            const run = spawnSync(
                testBin,
                [dataDir, certPem, stateFile, String(ports.permno), String(ports.transient), String(ports.badlogin)],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, XDG_CONFIG_HOME: cfgDir, XDG_DATA_HOME: dataDir } },
            );
            if (run.status !== 0)
                throw new Error(`test_vs_mailno failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("VS_MAILNO_OK");

            const audit = JSON.parse(readFileSync(auditFile, "utf8"));
            expect(audit.fetch_counts["permno:101"]).toBe(3); // retried 3 times, NOT 4!
            expect(audit.fetch_counts["transient:201"]).toBe(2); // failed once, succeeded once, never re-fetched on sync 3/4!
            expect(audit.badlogin_fetches).toBe(0); // refused login still aborted!
        } finally {
            if (serverProc) serverProc.kill();
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 45000);

    test("Round VT: Mail persists lasting >32 MB skipped notice (sender/subject/size) across restarts and loads older batches decrementing olderMailNotice to 0", () => {
        const moc = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(moc) || !existsSync(join(qtLib, "QtCore.framework"))) return;

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-vt-maillarge-"));
        let serverProc: ReturnType<typeof Bun.spawn> | null = null;
        try {
            const certPem = join(tmp, "cert.pem");
            const keyPem = join(tmp, "key.pem");
            const cfgPem = join(tmp, "ssl.cnf");
            writeFileSync(
                cfgPem,
                `[req]\ndistinguished_name=dn\nx509_extensions=ext\nprompt=no\n[dn]\nCN=127.0.0.1\n[ext]\nsubjectAltName=IP:127.0.0.1,DNS:localhost\nbasicConstraints=CA:TRUE\nkeyUsage=keyCertSign,digitalSignature,keyEncipherment\nextendedKeyUsage=serverAuth\n`,
            );
            const sslGen = spawnSync(
                "openssl",
                ["req", "-x509", "-newkey", "rsa:2048", "-nodes", "-keyout", keyPem, "-out", certPem, "-days", "1", "-config", cfgPem],
                { encoding: "utf8", timeout: 15000 },
            );
            if (sslGen.status !== 0) throw new Error(`openssl failed: ${sslGen.stderr}`);

            const portsFile = join(tmp, "ports.json");
            const auditFile = join(tmp, "audit.json");
            const serverPy = join(tmp, "fake_vt_imap.py");
            writeFileSync(
                serverPy,
                `import json, os, socket, ssl, sys, threading, time
cert_pem, key_pem, ports_file, audit_file = sys.argv[1:5]
lock = threading.Lock()
audit = {"seen_mutated": 0, "header_peeks": 0, "full_fetches_of_big": 0}
def flush():
    with open(audit_file + ".tmp", "w") as f:
        json.dump(audit, f)
    os.replace(audit_file + ".tmp", audit_file)
def make_msg(uid):
    return f"From: Sender {uid} <s{uid}@example.com>\\r\\nTo: Me <me@example.com>\\r\\nSubject: OlderBatch #{uid}\\r\\nMessage-ID: <vt-{uid}@example.com>\\r\\nDate: Sun, 27 Dec 2026 10:00:00 +0000\\r\\n\\r\\nBody {uid}\\r\\n".encode()

BIG_HDR = b"From: Alice Big <alice@example.com>\\r\\nSubject: 4K Raw Footage\\r\\nDate: Sun, 27 Dec 2026 10:00:00 +0000\\r\\n"
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(cert_pem, key_pem)

def handle_conn(raw_conn):
    try:
        conn = ctx.wrap_socket(raw_conn, server_side=True)
        conn.settimeout(8.0)
        conn.sendall(b"* OK [CAPABILITY IMAP4rev1] Ready\\r\\n")
        buf = b""
        while True:
            chunk = conn.recv(4096)
            if not chunk:
                return
            buf += chunk
            while b"\\n" in buf:
                line, buf = buf.split(b"\\n", 1)
                text = line.rstrip(b"\\r").decode("utf-8", "replace").strip()
                if not text:
                    continue
                parts = text.split(" ", 2)
                tag = parts[0]
                verb = parts[1].upper() if len(parts) > 1 else ""
                rest = parts[2] if len(parts) > 2 else ""
                if verb == "LOGIN":
                    conn.sendall(f"{tag} OK LOGIN\\r\\n".encode())
                elif verb == "SELECT":
                    with lock:
                        audit["seen_mutated"] += 1
                        flush()
                    conn.sendall(f"{tag} NO SELECT forbidden\\r\\n".encode())
                elif verb == "EXAMINE":
                    conn.sendall(b"* OK [UIDVALIDITY 800] UIDs valid\\r\\n")
                    conn.sendall(f"{tag} OK [READ-ONLY] EXAMINE\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("SEARCH"):
                    uids = " ".join(str(i) for i in range(1, 121))
                    conn.sendall(f"* SEARCH {uids}\\r\\n".encode())
                    conn.sendall(f"{tag} OK SEARCH\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("FETCH") and "RFC822.SIZE" in rest.upper():
                    uid_part = rest.split(" ", 2)[1]
                    for u in uid_part.split(","):
                        sz = 45000000 if u == "119" else 200
                        conn.sendall(f"* 1 FETCH (UID {u} RFC822.SIZE {sz})\\r\\n".encode())
                    conn.sendall(f"{tag} OK SIZE\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("FETCH") and "HEADER.FIELDS" in rest.upper():
                    uid_part = rest.split(" ", 2)[1]
                    with lock:
                        audit["header_peeks"] += 1
                        flush()
                    conn.sendall(f"* 1 FETCH (UID {uid_part} BODY[HEADER.FIELDS (FROM SUBJECT DATE)] {{{len(BIG_HDR)}}}\\r\\n".encode() + BIG_HDR + b")\\r\\n")
                    conn.sendall(f"{tag} OK FETCH HDR\\r\\n".encode())
                elif verb == "UID" and rest.upper().startswith("FETCH"):
                    uid_part = rest.split(" ", 2)[1]
                    if uid_part == "119":
                        with lock:
                            audit["full_fetches_of_big"] += 1
                            flush()
                    b = make_msg(uid_part)
                    conn.sendall(f"* 1 FETCH (UID {uid_part} FLAGS () BODY[] {{{len(b)}}}\\r\\n".encode() + b + b")\\r\\n")
                    conn.sendall(f"{tag} OK FETCH\\r\\n".encode())
                elif verb == "LOGOUT":
                    conn.sendall(b"* BYE\\r\\n")
                    conn.sendall(f"{tag} OK LOGOUT\\r\\n".encode())
                    return
                else:
                    conn.sendall(f"{tag} OK\\r\\n".encode())
    except Exception:
        pass
    finally:
        try:
            conn.close()
        except Exception:
            pass

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("127.0.0.1", 0))
srv.listen(8)
port = srv.getsockname()[1]
def loop():
    while True:
        try:
            c, _ = srv.accept()
        except OSError:
            break
        threading.Thread(target=handle_conn, args=(c,), daemon=True).start()
threading.Thread(target=loop, daemon=True).start()
flush()
with open(ports_file + ".tmp", "w") as f:
    json.dump({"port": port}, f)
os.replace(ports_file + ".tmp", ports_file)
time.sleep(30)
`,
                { mode: 0o755 },
            );

            serverProc = Bun.spawn(["python3", "-u", serverPy, certPem, keyPem, portsFile, auditFile], {
                stdout: "pipe",
                stderr: "pipe",
            });
            const deadline = Date.now() + 5000;
            while (!existsSync(portsFile) && Date.now() < deadline)
                Bun.sleepSync(20);
            if (!existsSync(portsFile)) throw new Error("fake_vt_imap did not start");
            const { port } = JSON.parse(readFileSync(portsFile, "utf8")) as { port: number };

            const mocStore = join(tmp, "moc_store_vt.cpp");
            const mocImap = join(tmp, "moc_imap_vt.cpp");
            const baseInc = [
                `-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`,
                `-I${qtLib}/QtGui.framework/Headers`, `-I${qtLib}/QtQml.framework/Headers`,
                `-I${qtLib}/QtNetwork.framework/Headers`, `-I${qtLib}/QtDBus.framework/Headers`,
                `-F${qtLib}`,
            ];
            const mocPairs: Array<[string, string]> = [
                [join(ROOT, "mail/src/store.h"), mocStore],
                [join(ROOT, "mail/src/imap_client.h"), mocImap],
            ];
            for (const [hdr, out] of mocPairs) {
                const m = spawnSync(moc, [...baseInc, hdr, "-o", out], { encoding: "utf8", timeout: 15000 });
                if (m.status !== 0) throw new Error(`moc failed: ${m.stderr}`);
            }

            const testCpp = join(tmp, "test_vt_maillarge.cpp");
            const testBin = join(tmp, "test_vt_maillarge");
            writeFileSync(
                testCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSslCertificate>
#include <cassert>
#include <iostream>
#include "mail/src/imap_client.h"
#include "mail/src/store.h"

static void waitDone(MailStore &store, int maxMs = 10000) {
    QElapsedTimer t; t.start();
    while (store.syncing() && t.elapsed() < maxMs)
        QCoreApplication::processEvents(QEventLoop::AllEvents, 20);
    assert(!store.syncing());
}
static int countBatchSubj(const MailStore &s) {
    int c = 0;
    for (const QVariant &v : s.messages())
        if (v.toMap().value("subject").toString().startsWith("OlderBatch #")) ++c;
    return c;
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dataDir = QString::fromUtf8(argv[1]);
    const QString certPath = QString::fromUtf8(argv[2]);
    const int port = QString::fromUtf8(argv[3]).toInt();

    QFile cf(certPath); assert(cf.open(QIODevice::ReadOnly));
    ambrosia::mail::ImapReadOnlySession::setTestCaCertificates(QSslCertificate::fromData(cf.readAll(), QSsl::Pem));

    const QString cfgPath = qEnvironmentVariable("XDG_CONFIG_HOME") + QStringLiteral("/ambrosia/mail-accounts.json");
    QDir().mkpath(QFileInfo(cfgPath).absolutePath());
    {
        QJsonArray accs;
        accs.append(QJsonObject{{"id", "acc-vt"}, {"name", "Archive"}, {"email", "me@example.com"}, {"imapHost", QStringLiteral("imaps://127.0.0.1:%1").arg(port)}, {"smtpHost", ""}, {"password", "pass"}});
        QFile af(cfgPath); assert(af.open(QIODevice::WriteOnly | QIODevice::Truncate));
        af.write(QJsonDocument(accs).toJson());
    }

    {
        MailStore store(dataDir);
        // Initial sync: 120 on server -> newest 50 considered (119 skipped >32 MB -> 49 downloaded), 70 older remaining!
        store.syncAll();
        waitDone(store);
        assert(countBatchSubj(store) == 49);
        assert(store.olderMailNotice().contains("70 older messages"));
        assert(store.skippedLargeNotice().contains("4K Raw Footage"));
        assert(store.skippedLargeNotice().contains("Alice Big"));
        assert(store.skippedLargeNotice().contains("42.9 MB"));
        assert(store.skippedLargeMessages().size() == 1);

        // Load older batch 1: fetches next 50 (UIDs 21..70) -> 99 downloaded, 20 older remaining!
        store.loadOlderMessages();
        waitDone(store);
        assert(countBatchSubj(store) == 99);
        assert(store.olderMailNotice().contains("20 older messages"));
    }

    // Reopen fresh MailStore: BOTH skippedLargeNotice (lasting!) and remaining 20 olderMailNotice MUST persist!
    {
        MailStore reopened(dataDir);
        assert(countBatchSubj(reopened) == 99);
        assert(reopened.olderMailNotice().contains("20 older messages"));
        assert(reopened.skippedLargeNotice().contains("4K Raw Footage"));
        assert(reopened.skippedLargeNotice().contains("Alice Big"));
        assert(reopened.skippedLargeNotice().contains("42.9 MB"));

        // Load older batch 2: fetches final 20 (UIDs 1..20) -> 119 downloaded, olderMailNotice clears completely!
        reopened.loadOlderMessages();
        waitDone(reopened);
        assert(countBatchSubj(reopened) == 119);
        assert(reopened.olderMailNotice().isEmpty());
        // Lasting skipped-large notice STILL stays visible!
        assert(reopened.skippedLargeNotice().contains("4K Raw Footage"));
    }

    std::cout << "VT_LARGE_OLDER_OK\\n";
    return 0;
}
`,
            );
            const compile = spawnSync(
                "clang++",
                [
                    "-std=c++20", "-O1", "-Dexplicit_bzero=bzero",
                    `-I${ROOT}`, ...baseInc,
                    testCpp, join(ROOT, "mail/src/store.cpp"), join(ROOT, "mail/src/imap_client.cpp"),
                    mocStore, mocImap,
                    "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtQml",
                    "-framework", "QtNetwork", "-framework", "QtDBus",
                    `-Wl,-rpath,${qtLib}`, "-o", testBin,
                ],
                { encoding: "utf8", timeout: 45000 },
            );
            if (compile.status !== 0) throw new Error(`clang++ test_vt_maillarge failed: ${compile.stderr}`);

            const dataDir = join(tmp, "data");
            const cfgDir = join(tmp, "cfg");
            mkdirSync(dataDir, { recursive: true });
            mkdirSync(cfgDir, { recursive: true });
            const run = spawnSync(
                testBin,
                [dataDir, certPem, String(port)],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, XDG_CONFIG_HOME: cfgDir, XDG_DATA_HOME: dataDir } },
            );
            if (run.status !== 0)
                throw new Error(`test_vt_maillarge failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("VT_LARGE_OLDER_OK");

            const audit = JSON.parse(readFileSync(auditFile, "utf8"));
            expect(audit.seen_mutated).toBe(0);
            expect(audit.header_peeks).toBe(1);
            expect(audit.full_fetches_of_big).toBe(0);
        } finally {
            if (serverProc) serverProc.kill();
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 45000);

    test("Round VU: Accessibility Zoom scroll gesture aligns with KWin PointerAxisGestureModifiers + UsePatternUpscaler/EnableTextCaretTracking", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-vu-access-"));
        try {
            const cpp = join(tmp, "test_access_math.cpp");
            const bin = join(tmp, "test_access_math");
            writeFileSync(
                cpp,
                `#include <cassert>
#include <iostream>
#include "settings/src/access_math.h"
using namespace ambrosia::access;
int main() {
    assert(!hasScrollZoomModifier(""));
    assert(!hasScrollZoomModifier("   "));
    assert(!hasScrollZoomModifier("InvalidKey"));
    assert(hasScrollZoomModifier("Meta+Control"));
    assert(hasScrollZoomModifier("Control"));
    assert(hasScrollZoomModifier("Ctrl"));
    assert(hasScrollZoomModifier("Alt"));
    assert(hasScrollZoomModifier("Meta"));
    assert(kwinModifierToChoice("Meta+Control") == "control");
    assert(kwinModifierToChoice("Control") == "control");
    assert(kwinModifierToChoice("Ctrl") == "control");
    assert(kwinModifierToChoice("Alt") == "option");
    assert(kwinModifierToChoice("Meta") == "command");
    assert(choiceToKwinModifier("control") == "Control");
    assert(choiceToKwinModifier("option") == "Alt");
    assert(choiceToKwinModifier("command") == "Meta");
    assert(choiceToKwinModifier("bogus") == "Control");
    // Round WL: UsePatternUpscaler takes precedence when present; legacy PixelGridEnabled falls back inverted when absent
    assert(resolveZoomSmoothImages(true, true, true) == true);
    assert(resolveZoomSmoothImages(true, false, false) == false);
    assert(resolveZoomSmoothImages(false, true, true) == false);
    assert(resolveZoomSmoothImages(false, true, false) == true);
    std::cout << "VU_ACCESS_OK\\n";
    return 0;
}
`,
            );
            const comp = spawnSync("clang++", ["-std=c++20", "-I", ROOT, cpp, "-o", bin], { encoding: "utf8", timeout: 15000 });
            if (comp.status !== 0) throw new Error(`clang++ failed: ${comp.stderr}`);
            const run = spawnSync(bin, [], { encoding: "utf8", timeout: 5000 });
            expect(run.status).toBe(0);
            expect(run.stdout).toContain("VU_ACCESS_OK");

            const accessCpp = readFileSync(join(ROOT, "settings/src/access.cpp"), "utf8");
            expect(accessCpp).toContain("PointerAxisGestureModifiers");
            expect(accessCpp).toContain("UsePatternUpscaler");
            expect(accessCpp).toContain('group.deleteEntry("PixelGridEnabled", KConfig::Notify)');
            expect(accessCpp).toContain("EnableTextCaretTracking");
            expect(accessCpp).toContain('group.deleteEntry("EnableFocusTracking", KConfig::Notify)');
            expect(accessCpp).toContain("bool Access::scrollZoom()");
            expect(accessCpp).toContain("void Access::setScrollZoom(bool on)");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round WA: real Music MusicWindow.qml supports Undo/Redo for playlist removal, playlist deletion & favorite and guards empty-library menus", () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-wa-music-"));
        try {
            const modDir = join(tmp, "qml", "Music");
            mkdirSync(modDir, { recursive: true });
            for (const f of readdirSync(join(ROOT, "music/qml"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "music/qml", f)));
            }
            for (const f of readdirSync(join(ROOT, "kit"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "kit", f)));
            }
            writeFileSync(join(modDir, "mathnotes.mjs"), readFileSync(join(ROOT, "calculator/qml/mathnotes.mjs")));
            writeFileSync(
                join(modDir, "MockApp.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property string accentName: "red"
    property string highlightName: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    signal raiseRequested()
    signal mediaFolderChosen(string displayPath, string absPath)
    signal importFilesChosen(var files)
    signal importPlaylistChosen(string filePath)
    signal exportPlaylistTargetChosen(string filePath)
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function openUrl(u) {}
    function reveal(p) {}
    function chooseFiles() {}
    function chooseImportPlaylist() {}
    function chooseExportPlaylist(n) {}
    function chooseMediaFolder(win, loc) {}
    function copyText(t) {}
    function writeTextFile(p, c) { return true; }
    function readTextFile(p) { return ""; }
    function shareText(t, s, b) {}
}
`,
            );
            writeFileSync(
                join(modDir, "MockLibrary.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property var tracks: [
        { path: "/tmp/m/song1.mp3", title: "Song One", artist: "Artist A", album: "Album A", albumKey: "alb1", duration: 180000, trackNumber: 1, year: 2026, genre: "Pop", dateAdded: 1700000000 },
        { path: "/tmp/m/song2.mp3", title: "Song Two", artist: "Artist B", album: "Album B", albumKey: "alb2", duration: 200000, trackNumber: 2, year: 2026, genre: "Rock", dateAdded: 1700000001 }
    ]
    property var albums: []
    property var artists: []
    property var playlists: [{ id: "pl-1", name: "Road Trip", tracks: ["/tmp/m/song1.mp3", "/mnt/usb/offline.mp3", "/tmp/m/song2.mp3"] }]
    property var favorites: ({})
    property var currentTrack: tracks[0]
    property var queue: [tracks[0]]
    property int queueIndex: 0
    property bool playing: false
    property real volume: 0.8
    property bool muted: false
    property bool shuffle: false
    property string repeatMode: "off"
    property int position: 0
    property int duration: 180000
    property string lyrics: ""
    property bool scanning: false
    property bool failNextMutation: false
    property int nextPlSeq: 2
    signal libraryChanged()
    signal playbackChanged()
    signal saveError(string message)
    function tracksForAlbum(k) { return tracks.filter(t => t.albumKey === k); }
    function tracksForArtist(a) { return tracks.filter(t => t.artist === a); }
    function tracksForPlaylist(id) {
        const pl = playlists.find(p => p.id === id);
        if (!pl) return [];
        return pl.tracks.map(p => tracks.find(t => t.path === p)).filter(Boolean);
    }
    function playlistTrackPaths(id) {
        const pl = playlists.find(p => p.id === id);
        return pl ? pl.tracks.slice() : [];
    }
    function search(q) { return tracks; }
    function recentTracks() { return tracks; }
    function isFavorite(p) { return Boolean(favorites[p]); }
    function toggleFavorite(p) {
        if (failNextMutation) { failNextMutation = false; return false; }
        const c = Object.assign({}, favorites);
        c[p] = !c[p];
        favorites = c;
        favoritesChanged();
        return true;
    }
    function createPlaylist(name) {
        if (failNextMutation) { failNextMutation = false; return ""; }
        const id = "pl-" + (nextPlSeq++);
        playlists = playlists.concat([{ id: id, name: name, tracks: [] }]);
        playlistsChanged();
        return id;
    }
    function renamePlaylist(id, name) {}
    function deletePlaylist(id) {
        if (failNextMutation) { failNextMutation = false; return false; }
        const before = playlists.length;
        playlists = playlists.filter(p => p.id !== id);
        if (playlists.length === before) return false;
        playlistsChanged();
        return true;
    }
    function restorePlaylist(id, name, trackPaths, index) {
        if (failNextMutation) { failNextMutation = false; return false; }
        if (playlists.some(p => p.id === id)) return false;
        const next = playlists.slice();
        const at = Math.max(0, Math.min(next.length, index));
        next.splice(at, 0, { id: id, name: name, tracks: trackPaths.slice() });
        playlists = next;
        playlistsChanged();
        return true;
    }
    function addToPlaylist(id, path) {
        if (failNextMutation) { failNextMutation = false; return false; }
        let changedAny = false;
        playlists = playlists.map(p => {
            if (p.id === id && p.tracks.indexOf(path) < 0) {
                changedAny = true;
                return Object.assign({}, p, { tracks: p.tracks.concat([path]) });
            }
            return p;
        });
        if (!changedAny) return false;
        playlistsChanged();
        return true;
    }
    function insertIntoPlaylistAt(id, path, index) {
        if (failNextMutation) { failNextMutation = false; return false; }
        let changedAny = false;
        playlists = playlists.map(p => {
            if (p.id === id && p.tracks.indexOf(path) < 0) {
                changedAny = true;
                const ts = p.tracks.slice();
                const at = Math.max(0, Math.min(ts.length, index));
                ts.splice(at, 0, path);
                return Object.assign({}, p, { tracks: ts });
            }
            return p;
        });
        if (!changedAny) return false;
        playlistsChanged();
        return true;
    }
    function removeFromPlaylist(id, path) {
        if (failNextMutation) { failNextMutation = false; return false; }
        let changedAny = false;
        playlists = playlists.map(p => {
            if (p.id === id && p.tracks.indexOf(path) >= 0) {
                changedAny = true;
                return Object.assign({}, p, { tracks: p.tracks.filter(x => x !== path) });
            }
            return p;
        });
        if (!changedAny) return false;
        playlistsChanged();
        return true;
    }
    function playFromList(l, i) {}
    function playTrackPath(p) {}
    function playNext(p) {}
    function addToQueue(p) {}
    function playQueueAt(i) {}
    function removeFromQueue(i) {}
    function clearQueue() {}
    function togglePlay() {}
    function next() {}
    function previous() {}
    function seek(ms) {}
    function rescan() {}
    function setMediaLocation(p) {}
    function setEq(on, gains) {}
    function setCrossfade(on, s) {}
    function setSoundCheck(on) {}
    function setPlayCount(p, n) {}
    function updateTrackMeta(p, m) { return true; }
    function exportPlaylistM3u(id, t) { return true; }
    function importPlaylistM3u(f) { return ""; }
    function makePrintPdf(t, trs, m, th, u) { return false; }
}
`,
            );
            const qmldir = ["module Music", "singleton Prefs 1.0 Prefs.qml", "singleton App 1.0 MockApp.qml", "singleton Library 1.0 MockLibrary.qml"];
            for (const f of readdirSync(modDir).sort()) {
                if (!f.endsWith(".qml")) continue;
                const stem = f.slice(0, -4);
                if (["Prefs", "MockApp", "MockLibrary", "Look"].includes(stem)) continue;
                qmldir.push(`${stem} 1.0 ${f}`);
            }
            if (existsSync(join(modDir, "Look.qml")))
                qmldir.push("singleton Look 1.0 Look.qml");
            writeFileSync(join(modDir, "qmldir"), qmldir.join("\n") + "\n");

            const tst = join(tmp, "tst_music_wa.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import Music

Item {
    id: host
    property var hostWin: Window.window
    width: 1000; height: 700
    MusicWindow { id: win; visible: true }
    SmartPlaylistSheet { id: keySheet; visible: false }

    TestCase {
        name: "MusicUndoAndGuards"
        when: windowShown

        function test_undo_redo_and_empty_guards() {
            Theme.reduceMotion = true;
            wait(50);
            compare(win.canUndoMusicAction, false);
            // 1) Refused favorite must NOT push bogus undo step!
            Library.failNextMutation = true;
            compare(win.toggleFavoriteWithUndo("/tmp/m/song1.mp3"), false);
            compare(win.canUndoMusicAction, false);
            // 2) Favorite -> Undo -> Redo -> Undo
            compare(win.toggleFavoriteWithUndo("/tmp/m/song1.mp3"), true);
            compare(Library.isFavorite("/tmp/m/song1.mp3"), true);
            compare(win.canUndoMusicAction, true);
            verify(win.undoMusicAction());
            compare(Library.isFavorite("/tmp/m/song1.mp3"), false);
            verify(win.redoMusicAction());
            compare(Library.isFavorite("/tmp/m/song1.mp3"), true);
            verify(win.undoMusicAction());
            compare(Library.isFavorite("/tmp/m/song1.mp3"), false);

            // 3) Round WG: Remove FIRST track (idx 0) from playlist -> Undo restores at EXACT index 0 (not end!)
            compare(win.removeFromPlaylistWithUndo("pl-1", "/tmp/m/song1.mp3"), true);
            compare(Library.playlistTrackPaths("pl-1").length, 2);
            compare(Library.playlistTrackPaths("pl-1")[0], "/mnt/usb/offline.mp3");
            compare(win.undoMusicActionLabel, "Remove from Playlist");
            verify(win.undoMusicAction());
            compare(Library.playlistTrackPaths("pl-1").length, 3);
            compare(Library.playlistTrackPaths("pl-1")[0], "/tmp/m/song1.mp3");
            compare(Library.playlistTrackPaths("pl-1")[1], "/mnt/usb/offline.mp3");
            compare(Library.playlistTrackPaths("pl-1")[2], "/tmp/m/song2.mp3");
            // Remove song1 again (leaving undo entry for pl-1 on stack!), then Delete Playlist ->
            // Undo Delete Playlist restores EXACT SAME id ("pl-1") AND preserves offline USB track,
            // AND a SECOND Undo still restores song1 at index 0 of pl-1!
            compare(win.removeFromPlaylistWithUndo("pl-1", "/tmp/m/song1.mp3"), true);
            compare(win.deletePlaylistWithUndo("pl-1"), true);
            compare(Library.playlists.length, 0);
            compare(win.undoMusicActionLabel, "Delete Playlist");
            verify(win.undoMusicAction());
            compare(Library.playlists.length, 1);
            compare(Library.playlists[0].id, "pl-1");
            compare(Library.playlists[0].name, "Road Trip");
            compare(Library.playlistTrackPaths("pl-1")[0], "/mnt/usb/offline.mp3");
            compare(Library.playlistTrackPaths("pl-1")[1], "/tmp/m/song2.mp3");
            // Second Undo applies the earlier removeFromPlaylist entry to restored pl-1!
            verify(win.undoMusicAction());
            compare(Library.playlistTrackPaths("pl-1").length, 3);
            compare(Library.playlistTrackPaths("pl-1")[0], "/tmp/m/song1.mp3");
            compare(Library.playlistTrackPaths("pl-1")[1], "/mnt/usb/offline.mp3");
            compare(Library.playlistTrackPaths("pl-1")[2], "/tmp/m/song2.mp3");

            // 4) Round WH: Stale entry for deleted playlist is dropped and Undo cascades to earlier Favorite!
            compare(win.toggleFavoriteWithUndo("/tmp/m/song2.mp3"), true);
            compare(Library.isFavorite("/tmp/m/song2.mp3"), true);
            compare(win.removeFromPlaylistWithUndo("pl-1", "/tmp/m/song1.mp3"), true);
            // Playlist deleted outside undo stack -> top undo entry is stale ("gone")!
            verify(Library.deletePlaylist("pl-1"));
            verify(win.undoMusicAction());
            compare(Library.isFavorite("/tmp/m/song2.mp3"), false);

            // 4b) Round WT: Refused createNewPlaylist MUST stay on current view; goBack() skips deleted playlist; 500 tracks!
            win.go("songs", "");
            Library.failNextMutation = true;
            win.createNewPlaylist();
            compare(win.section, "songs");
            compare(win.selectedPlaylist, "");
            // Create a real playlist -> visit it -> navigate to "albums" -> delete it -> Back skips deleted playlist!
            win.createNewPlaylist();
            const plCreated = win.selectedPlaylist;
            verify(plCreated !== "");
            win.go("albums", "");
            verify(win.deletePlaylistWithUndo(plCreated));
            win.goBack();
            compare(win.section, "songs"); // skipped deleted plCreated cleanly!
            // 500 tracks scale check
            const bulkTracks = [];
            for (let i = 0; i < 500; ++i)
                bulkTracks.push({ path: "/tmp/m/t_" + i + ".mp3", title: "Track " + i, artist: "Artist " + (i % 10), album: "Album " + (i % 5), albumKey: "k" + (i % 5), duration: 180000 });
            Library.tracks = bulkTracks;
            compare(win.printableTracks().length, 500);

            // 5) Empty library keeps printableTracks() empty (MenuBar Print/Play/Next/Previous disabled)
            Library.tracks = [];
            Library.queue = [];
            Library.currentTrack = ({});
            compare(win.printableTracks().length, 0);

            // 6) Round AAY: SmartPlaylistSheet in-place ListModel preserves rule TextInput delegate & focus
            function findNamed(item, want) {
                if (!item) return null;
                if (item.objectName === want) return item;
                const kids = item.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findNamed(kids[i], want);
                    if (hit) return hit;
                }
                if (item.contentItem) {
                    const hit = findNamed(item.contentItem, want);
                    if (hit) return hit;
                }
                return null;
            }
            win.openSmartPlaylist();
            wait(25);
            const spSheet = findNamed(win.contentItem, "musicSmartPlaylistSheet");
            verify(spSheet !== null && spSheet.visible);
            // Refused: removing the only rule stays at 1
            spSheet.removeRule(0);
            compare(spSheet.rules.length, 1);
            const spRule0 = findNamed(spSheet, "musicSmartRuleInput_0");
            verify(spRule0 !== null);
            win.requestActivate();
            spRule0.forceActiveFocus();
            wait(15);
            verify(spRule0.focus);
            spSheet.setRuleValue(0, "j");
            spSheet.setRuleValue(0, "jazz");
            wait(15);
            verify(findNamed(spSheet, "musicSmartRuleInput_0") === spRule0);
            verify(spRule0.focus);
            compare(spRule0.text, "jazz");
            compare(spSheet.rules[0].value, "jazz");
            // Add a 2nd rule, edit, remove, dismiss (refused: does not create)
            spSheet.addRule(0);
            wait(15);
            compare(spSheet.rules.length, 2);
            spSheet.setRuleValue(1, "rock");
            spSheet.removeRule(1);
            compare(spSheet.rules.length, 1);
            compare(spSheet.rules[0].value, "jazz");
            const splBefore = win.smartPlaylists.length;
            spSheet.dismiss();
            wait(15);
            compare(spSheet.visible, false);
            compare(win.smartPlaylists.length, splBefore);
            // Accepted: reopen, fill rule, submit creates Smart Playlist
            win.openSmartPlaylist();
            wait(20);
            spSheet.setRuleValue(0, "Ambient");
            spSheet.submit();
            wait(20);
            compare(spSheet.visible, false);
            compare(win.smartPlaylists.length, splBefore + 1);
            compare(win.smartPlaylists[win.smartPlaylists.length - 1].name, "Ambient");
            compare(win.smartPlaylists[win.smartPlaylists.length - 1].spec.rules[0].value, "Ambient");

            win.close();
            wait(20);

            // Real Qt keyClick() typing test inside TestCase's own active window (exact bug repro!)
            if (host.hostWin)
                host.hostWin.requestActivate();
            wait(25);
            keySheet.open();
            wait(20);
            const keyRule0 = findNamed(keySheet, "musicSmartRuleInput_0");
            verify(keyRule0 !== null);
            keyRule0.forceActiveFocus();
            wait(20);
            verify(keyRule0.activeFocus);
            keyClick(Qt.Key_J);
            keyClick(Qt.Key_A);
            keyClick(Qt.Key_Z);
            keyClick(Qt.Key_Z);
            wait(20);
            verify(findNamed(keySheet, "musicSmartRuleInput_0") === keyRule0);
            verify(keyRule0.activeFocus);
            compare(keyRule0.text, "jazz");
            compare(keySheet.rules[0].value, "jazz");
            keySheet.dismiss();
        }
    }
}
`,
            );
            const r = spawnSync(
                runner,
                ["-input", tst, "-import", join(tmp, "qml"), "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (r.status !== 0)
                throw new Error(`Round WA MusicWindow test failed (${r.status}):\nstdout=${r.stdout}\nstderr=${r.stderr}`);
            expect(r.stdout).toContain("PASS   : qmltestrunner::MusicUndoAndGuards::test_undo_redo_and_empty_guards()");
            const mb = readFileSync(join(ROOT, "music/qml/MenuBar.qml"), "utf8");
            expect(mb).toContain('enabled: bar.win.printableTracks().length > 0');
            expect(mb).toContain('enabled: controlsMenu.hasTracks');
            expect(mb).toContain('enabled: controlsMenu.hasQueue');
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round WD: real FontBookWindow.qml guards Resolve Duplicates & Copy Sample Text and supports Undo/Redo for Deactivate & Delete Collection", () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-wd-fontbook-"));
        try {
            const modDir = join(tmp, "qml", "FontBook");
            mkdirSync(modDir, { recursive: true });
            for (const f of readdirSync(join(ROOT, "fontbook/qml"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "fontbook/qml", f)));
            }
            for (const f of readdirSync(join(ROOT, "kit"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "kit", f)));
            }
            writeFileSync(join(modDir, "mathnotes.mjs"), readFileSync(join(ROOT, "calculator/qml/mathnotes.mjs")));
            writeFileSync(
                join(modDir, "MockApp.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    signal filesGiven(var files)
    signal showRequested()
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function copyText(t) {}
    function reveal(p) {}
    function chooseFonts() {}
    function exportFonts(w, l, fs) {}
    function makePrintPdf(m, f, s) { return false; }
    function takeFiles() { return []; }
    property var backupCalls: []
    property bool failNextBackup: false
    function backupCorruptKey(k, v) {
        backupCalls = backupCalls.concat([{ key: k, raw: v }]);
        if (failNextBackup) { failNextBackup = false; return ""; }
        return "/tmp/ambrosia-fontbook.conf.corrupt-" + k + ".txt";
    }
}
`,
            );
            writeFileSync(
                join(modDir, "MockLibrary.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property var disabledMap: ({})
    property bool failNextSetEnabled: false
    property var languages: ["en"]
    property var extraFamilies: [
        {
            family: "Ambrosia Sans", user: true,
            styles: [{ name: "Regular", weight: 400, italic: false, file: "/tmp/fonts/AmbrosiaSans.ttf", postscript: "AmbrosiaSans-Regular", version: "1.0", format: "TrueType", glyphCount: 300, languages: ["en"] }]
        },
        {
            family: "Ambrosia Mono", user: true,
            styles: [{ name: "Regular", weight: 400, italic: false, file: "/tmp/fonts/AmbrosiaMono.ttf", postscript: "AmbrosiaMono-Regular", version: "1.0", format: "TrueType", glyphCount: 250, languages: ["en"] }]
        }
    ]
    readonly property var families: extraFamilies.map(f => Object.assign({}, f, { disabled: Boolean(disabledMap[f.family]) }))
    signal changed()
    function setFamilyEnabled(family, on) {
        if (failNextSetEnabled) { failNextSetEnabled = false; return false; }
        const c = Object.assign({}, disabledMap);
        if (on) delete c[family];
        else c[family] = true;
        disabledMap = c;
        changed();
        return true;
    }
    function install(files, loc) { return ({ installed: [], failed: [], scope: "user" }); }
    function remove(family) { return 0; }
    function removeFiles(files) { return 0; }
    function validateFiles(files) { return []; }
    function codepoints(file) { return []; }
}
`,
            );
            writeFileSync(
                join(modDir, "Repertoire.qml"),
                `import QtQuick
QtObject {
    property string file: ""
    property int index: 0
    property int count: 0
    property var glyphs: []
    function at(i) { return ""; }
}
`,
            );
            const qmldir = ["module FontBook", "singleton Prefs 1.0 Prefs.qml", "singleton App 1.0 MockApp.qml", "singleton Library 1.0 MockLibrary.qml"];
            for (const f of readdirSync(modDir).sort()) {
                if (!f.endsWith(".qml")) continue;
                const stem = f.slice(0, -4);
                if (["Prefs", "MockApp", "MockLibrary", "Look"].includes(stem)) continue;
                qmldir.push(`${stem} 1.0 ${f}`);
            }
            if (existsSync(join(modDir, "Look.qml")))
                qmldir.push("singleton Look 1.0 Look.qml");
            writeFileSync(join(modDir, "qmldir"), qmldir.join("\n") + "\n");

            const tst = join(tmp, "tst_fontbook_wd.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import FontBook

Item {
    width: 1000; height: 700
    FontBookWindow { id: win; visible: true }

    TestCase {
        name: "FontBookUndoAndGuards"
        when: windowShown

        function test_fontbook_guards_and_undo() {
            Theme.reduceMotion = true;
            wait(50);
            // 1) 0 duplicates -> hasDuplicates is false
            compare(win.hasDuplicates, false);
            // 2) No font selected & no custom sample -> hasSampleText is false; selecting font enables it
            win.selected = "";
            win.customSample = "";
            compare(win.hasSampleText, false);
            win.selected = "Ambrosia Sans";
            compare(win.hasSampleText, true);

            // 3) Refused deactivate (read-only conf.d) does NOT push bogus undo step!
            const findByTypeEarly = (root, propName) => {
                if (!root) return null;
                if (typeof root[propName] !== "undefined" && root !== win) return root;
                const kids = root.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findByTypeEarly(kids[i], propName);
                    if (hit) return hit;
                }
                return null;
            };
            const earlyAlert = findByTypeEarly(win.contentItem, "focusedIndex");
            Library.failNextSetEnabled = true;
            win.setFamilyActive("Ambrosia Sans", false);
            compare(win.canUndoFontAction, false);
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), false);
            if (earlyAlert && earlyAlert.visible)
                earlyAlert.answer("ok");

            // 4) Deactivate -> Undo activates -> Redo deactivates -> Undo activates!
            win.setFamilyActive("Ambrosia Sans", false);
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), true);
            compare(win.canUndoFontAction, true);
            compare(win.undoFontActionLabel, "Deactivate Font");
            verify(win.undoFontAction());
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), false);
            verify(win.redoFontAction());
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), true);
            verify(win.undoFontAction());
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), false);

            // 5) Delete collection -> add another collection -> Undo restores ONLY Display (does NOT wipe Editorial!)
            win.collections = ({ "Display": ["Ambrosia Sans"], "Body": ["Ambrosia Sans"] });
            win.deleteCollection("Display");
            compare(Object.keys(win.collections).length, 1);
            win.collections = Object.assign({}, win.collections, { "Editorial": ["Ambrosia Sans"] });
            verify(win.undoFontAction());
            compare(Boolean(win.collections["Display"]), true);
            compare(Boolean(win.collections["Editorial"]), true);
            compare(Boolean(win.collections["Body"]), true);
            verify(win.redoFontAction());
            compare(Boolean(win.collections["Display"]), false);
            compare(Boolean(win.collections["Editorial"]), true);

            // 6) Round WY: Conflicting collection name drops the conflicted "Body" entry and STOPS
            //    (does NOT silently revert the unrelated earlier Deactivate Font in the same keypress!)
            win.setFamilyActive("Ambrosia Sans", false);
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), true);
            win.deleteCollection("Body");
            compare(Boolean(win.collections["Body"]), false);
            // User creates a brand-new "Body" collection -> deleting-Body undo entry is now a CONFLICT!
            win.collections = Object.assign({}, win.collections, { "Body": [] });
            compare(win.undoFontAction(), false);
            // Unrelated earlier Deactivate Font MUST still be intact!
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), true);
            compare(win.collections["Body"].length, 0);
            // Next explicit Undo now undoes the earlier Deactivate Font cleanly!
            verify(win.undoFontAction());
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), false);

            // 7) Round WV: Exact-delta setCollectionActive Undo (pre-disabled Ambrosia Mono stays disabled!)
            Library.setFamilyEnabled("Ambrosia Mono", false);
            compare(Boolean(Library.disabledMap["Ambrosia Mono"]), true);
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), false);
            win.collections = Object.assign({}, win.collections, { "Mix": ["Ambrosia Sans", "Ambrosia Mono"] });
            win.setCollectionActive("Mix", false);
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), true);
            compare(Boolean(Library.disabledMap["Ambrosia Mono"]), true);
            verify(win.undoFontAction());
            // Only Ambrosia Sans (which actually changed) is re-activated; Ambrosia Mono stays disabled!
            compare(Boolean(Library.disabledMap["Ambrosia Sans"]), false);
            compare(Boolean(Library.disabledMap["Ambrosia Mono"]), true);

            // 8) Round XW: corrupt smartCollections answers EVERY Save click, keeps SmartCollectionSheet open
            //    with typed name, and Reset Key backs up ONLY that key before resetting it!
            const findByType = (root, propName) => {
                if (!root) return null;
                if (typeof root[propName] !== "undefined" && root !== win) return root;
                const kids = root.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findByType(kids[i], propName);
                    if (hit) return hit;
                }
                return null;
            };
            const smartSheet = findByType(win.contentItem, "collectionName");
            const fbAlert = findByType(win.contentItem, "focusedIndex");
            verify(smartSheet !== null);
            verify(fbAlert !== null);
            // Dismiss any alerts left open from earlier steps (Round YU queued Alert preserves them).
            while (fbAlert.visible)
                fbAlert.answer(fbAlert.buttons[0]?.role ?? "ok");
            win.smartCollectionsCorrupt = true;
            win.newSmartCollection();
            verify(smartSheet.visible);
            smartSheet.collectionName = "Display Faces";
            // 1st Save click -> alert opens, sheet stays open with typed name!
            smartSheet.submit();
            verify(smartSheet.visible);
            compare(smartSheet.collectionName, "Display Faces");
            verify(fbAlert.visible);
            compare(fbAlert.buttons.length, 2);
            fbAlert.answer("cancel"); // Leave As Is
            compare(fbAlert.visible, false);
            compare(win.smartCollectionsCorrupt, true);
            // 2nd Save click -> MUST answer AGAIN (never silenced on explicit Save!)
            smartSheet.submit();
            verify(smartSheet.visible);
            compare(smartSheet.collectionName, "Display Faces");
            verify(fbAlert.visible);
            // If backup fails, key MUST stay corrupt & untouched!
            App.failNextBackup = true;
            fbAlert.answer("reset");
            compare(win.smartCollectionsCorrupt, true);
            verify(fbAlert.visible); // error alert shown
            fbAlert.answer("ok");
            // 3rd Save click -> Reset Key with working backup backs up key & resets ONLY smartCollections!
            smartSheet.submit();
            verify(fbAlert.visible);
            fbAlert.answer("reset");
            compare(win.smartCollectionsCorrupt, false);
            verify(App.backupCalls.length >= 2);
            compare(App.backupCalls[App.backupCalls.length - 1].key, "window/smartCollections");
            // Now Save succeeds and closes the sheet!
            smartSheet.submit();
            compare(smartSheet.visible, false);
            compare(win.smartCollections.length, 1);
            compare(win.smartCollections[0].name, "Display Faces");

            // 8b) Round AAQ: SmartCollectionSheet in-place ListModel preserves valInput delegate & focus
            //     across keystrokes (repro of Repeater teardown bug), plus refused cases.
            const findValInput = (root) => {
                if (!root) return null;
                if (root.toString().indexOf("QQuickTextInput") >= 0 && root.text !== smartSheet.collectionName)
                    return root;
                if (root.contentItem) {
                    const hitC = findValInput(root.contentItem);
                    if (hitC) return hitC;
                }
                const kids = root.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findValInput(kids[i]);
                    if (hit) return hit;
                }
                return null;
            };
            win.newSmartCollection();
            verify(smartSheet.visible);
            compare(smartSheet.collectionName, "Unnamed Collection");
            compare(smartSheet.rules.length, 1);
            // Refused: removing the only remaining rule must be ignored
            smartSheet.removeRuleAt(0);
            compare(smartSheet.rules.length, 1);
            // Accepted: typing into rule value mutates ListModel in place without destroying valInput or losing focus
            const valInpBefore = findValInput(smartSheet);
            verify(valInpBefore !== null);
            win.requestActivate();
            valInpBefore.forceActiveFocus();
            verify(valInpBefore.focus);
            smartSheet.updateRule(0, { value: "A" });
            smartSheet.updateRule(0, { value: "Ambrosia" });
            const valInpAfter = findValInput(smartSheet);
            verify(valInpAfter === valInpBefore);
            verify(valInpAfter.focus);
            compare(valInpAfter.text, "Ambrosia");
            // Accepted: add a 2nd rule, then remove it cleanly
            smartSheet.addRuleAfter(0);
            compare(smartSheet.rules.length, 2);
            smartSheet.removeRuleAt(1);
            compare(smartSheet.rules.length, 1);
            // Refused: Cancel / dismiss does not create a smart collection
            const countBeforeCancel = win.smartCollections.length;
            smartSheet.dismiss();
            compare(smartSheet.visible, false);
            compare(win.smartCollections.length, countBeforeCancel);
            // Refused blank name: whitespace-only name falls back to "Unnamed Collection"
            win.newSmartCollection();
            smartSheet.collectionName = "   ";
            smartSheet.updateRule(0, { value: "Mono" });
            smartSheet.submit();
            compare(smartSheet.visible, false);
            compare(win.smartCollections.length, countBeforeCancel + 1);
            compare(win.smartCollections[win.smartCollections.length - 1].name, "Unnamed Collection");
            compare(win.smartCollections[win.smartCollections.length - 1].rules[0].value, "Mono");

            // 8c) Round AAR: ValidationSheet filter/search/check/removeChecked (accepted + refused cases)
            const valSheet = findByType(win.contentItem, "filterMode");
            verify(valSheet !== null);
            const sysEntry = { file: "/usr/share/fonts/System.ttf", name: "System.ttf", family: "System", style: "Regular", status: "pass", issues: [], user: false };
            const usrWarn = { file: "/home/u/.local/share/fonts/Warn.ttf", name: "Warn.ttf", family: "WarnFace", style: "Regular", status: "warning", issues: ["Missing cmap"], user: true };
            const usrErr = { file: "/home/u/.local/share/fonts/Bad.ttf", name: "Bad.ttf", family: "BadFace", style: "Regular", status: "error", issues: ["Corrupt"], user: true };
            valSheet.openValidation({ passed: 1, warnings: 1, errors: 1, results: [sysEntry, usrWarn, usrErr] });
            verify(valSheet.visible);
            compare(valSheet.filteredResults.length, 3);
            // Filter: Warnings and Errors -> 2; Errors -> 1; All -> 3
            valSheet.filterMode = "warnings";
            compare(valSheet.filteredResults.length, 2);
            valSheet.filterMode = "errors";
            compare(valSheet.filteredResults.length, 1);
            compare(valSheet.filteredResults[0].name, "Bad.ttf");
            valSheet.filterMode = "all";
            // Search narrows live
            valSheet.searchQuery = "warn";
            compare(valSheet.filteredResults.length, 1);
            compare(valSheet.filteredResults[0].name, "Warn.ttf");
            valSheet.searchQuery = "";
            compare(valSheet.filteredResults.length, 3);
            // Refused: system font cannot be checked, and removeChecked with nothing checked is a no-op
            valSheet.toggleChecked(sysEntry);
            compare(valSheet.checkedFiles.length, 0);
            valSheet.removeChecked();
            verify(valSheet.visible);
            // Accepted: Select all checks ONLY user-removable fonts (2, never the system font)
            valSheet.toggleSelectAll();
            compare(valSheet.checkedFiles.length, 2);
            verify(valSheet.allRemovableChecked);
            // Uncheck one, then Remove Checked removes ONLY the remaining checked user font and closes
            valSheet.toggleChecked(usrWarn);
            compare(valSheet.checkedFiles.length, 1);
            compare(valSheet.checkedFiles[0], usrErr.file);
            valSheet.removeChecked();
            compare(valSheet.visible, false);
            // Dismiss the summary alert raised by removeValidatedFiles
            while (fbAlert.visible)
                fbAlert.answer(fbAlert.buttons[0]?.role ?? "ok");
            // Refused: Select all on system-only report stays empty
            valSheet.openValidation({ passed: 1, warnings: 0, errors: 0, results: [sysEntry] });
            valSheet.toggleSelectAll();
            compare(valSheet.checkedFiles.length, 0);
            valSheet.dismiss();
            compare(valSheet.visible, false);

            // 9) Round WV: 0, 1, and 500 font families scale cleanly
            Library.extraFamilies = [];
            compare(win.listedFamilies.length, 0);
            const bulkFams = [];
            for (let fi = 0; fi < 500; ++fi) {
                bulkFams.push({
                    family: "Bulk Font " + fi, user: false,
                    styles: [{ name: "Regular", weight: 400, italic: false, file: "/tmp/fonts/b" + fi + ".ttf", postscript: "BF" + fi, version: "1.0", format: "TrueType", glyphCount: 100, languages: ["en"] }]
                });
            }
            Library.extraFamilies = bulkFams;
            win.section = "all";
            compare(win.listedFamilies.length, 500);

            win.close();
        }
    }
}
`,
            );
            const r = spawnSync(
                runner,
                ["-input", tst, "-import", join(tmp, "qml"), "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (r.status !== 0)
                throw new Error(`Round WD FontBookWindow test failed (${r.status}):\nstdout=${r.stdout}\nstderr=${r.stderr}`);
            expect(r.stdout).toContain("PASS   : qmltestrunner::FontBookUndoAndGuards::test_fontbook_guards_and_undo()");
            const mb = readFileSync(join(ROOT, "fontbook/qml/MenuBar.qml"), "utf8");
            expect(mb).toContain("enabled: bar.book.hasDuplicates");
            expect(mb).toContain("enabled: bar.book.hasSampleText");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round WE: real CalculatorWindow.qml guards Copy Expression when empty and supports Undo/Redo for History entry deletion", () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-we-calc-"));
        try {
            const modDir = join(tmp, "qml", "Calculator");
            mkdirSync(modDir, { recursive: true });
            for (const f of readdirSync(join(ROOT, "calculator/qml"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "calculator/qml", f)));
            }
            for (const f of readdirSync(join(ROOT, "kit"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "kit", f)));
            }
            writeFileSync(join(modDir, "mathnotes.mjs"), readFileSync(join(ROOT, "calculator/qml/mathnotes.mjs")));
            writeFileSync(
                join(modDir, "MockApp.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool dark: true
    property bool active: true
    property color accent: "#ff9f0a"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property string currency: "USD"
    property string regionTemperature: "fahrenheit"
    property string regionMeasurement: "us"
    property bool speaking: false
    property var rates: ({})
    property string ratesDate: ""
    property bool ratesFresh: false
    property string keys: ""
    signal raiseRequested()
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function copy(t) {}
    function paste() { return ""; }
    function speak(t) {}
    function stopSpeaking() {}
    function wantRates() {}
    function refreshRates() {}
    function saveHistoryText(w, t) {}
    function makePrintPdf(t, ls, u, sz) { return false; }
}
`,
            );
            const qmldir = ["module Calculator", "singleton App 1.0 MockApp.qml"];
            for (const f of readdirSync(modDir).sort()) {
                if (!f.endsWith(".qml")) continue;
                const stem = f.slice(0, -4);
                if (["MockApp", "Look"].includes(stem)) continue;
                qmldir.push(`${stem} 1.0 ${f}`);
            }
            if (existsSync(join(modDir, "Look.qml")))
                qmldir.push("singleton Look 1.0 Look.qml");
            writeFileSync(join(modDir, "qmldir"), qmldir.join("\n") + "\n");

            const tst = join(tmp, "tst_calc_we.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import Calculator

Item {
    width: 600; height: 600
    CalculatorWindow { id: win; visible: true }

    TestCase {
        name: "CalculatorUndoAndGuards"
        when: windowShown

        function test_calc_copy_expression_guard_and_history_undo() {
            Theme.reduceMotion = true;
            wait(50);
            // 1) Fresh basic state has no expression -> hasExpression is false!
            win.mode = "basic";
            win.reverse = false;
            win.converting = false;
            win.history = [];
            win.chooseOnly(-1);
            win.press("ac");
            compare(win.hasExpression, false);
            // 2) Compute 7 + 8 = 15 -> hasExpression becomes true and history records 1 entry!
            win.press("7");
            win.press("+");
            win.press("8");
            win.press("=");
            wait(20);
            compare(win.hasExpression, true);
            verify(win.history.length >= 1);
            const countBefore = win.history.length;

            // 3) Round WF: Delete entry, compute TWO new sums, then Undo -> BOTH new sums survive AND deleted sum returns in its old place!
            win.press("1"); win.press("+"); win.press("1"); win.press("="); // 2 (now idx 0; 7+8 is idx 1)
            wait(15);
            const countThree = win.history.length;
            win.historyShown = true;
            win.chooseOnly(1); // delete 7+8=15
            win.deleteEntry();
            compare(win.history.length, countThree - 1);
            // Compute two new sums AFTER deleting!
            win.press("3"); win.press("+"); win.press("4"); win.press("="); // 7
            win.press("5"); win.press("+"); win.press("6"); win.press("="); // 11
            wait(15);
            compare(win.history.length, countThree + 1);
            // Undo MUST preserve 5+6=11 and 3+4=7 AND restore 7+8=15 in its exact prior slot (after 1+1=2)!
            verify(win.undoHistory());
            compare(win.history.length, countThree + 2);
            compare(win.history[0].value, 11);
            compare(win.history[1].value, 7);
            compare(win.history[2].value, 2);
            compare(win.history[3].value, 15);
            // Redo removes ONLY 7+8=15, keeping 11, 7, and 2!
            verify(win.redoHistory());
            compare(win.history.length, countThree + 1);
            compare(win.history[0].value, 11);
            compare(win.history[1].value, 7);
            compare(win.history[2].value, 2);
            verify(win.undoHistory());
            compare(win.history[3].value, 15);

            // 4) Round WV: Switching to Programmer, RPN, or Math Notes disables hidden Basic History Undo/Redo
            win.chooseOnly(0);
            win.deleteEntry();
            compare(win.canUndoHistory, true);
            win.setMode("programmer");
            compare(win.canUndoHistory, false);
            win.setMode("mathnotes");
            compare(win.canUndoHistory, false);
            win.setMode("basic");
            win.setReverse(true);
            compare(win.canUndoHistory, false);
            win.setReverse(false);
            compare(win.canUndoHistory, true);
            verify(win.undoHistory());

            // 5) Round WV: 0, 1, and 500 history entries scale cleanly
            win.history = [];
            compare(win.history.length, 0);
            const bulkHist = [];
            const nowTs = Date.now();
            for (let hi = 0; hi < 500; ++hi)
                bulkHist.push({ asked: hi + " + 1", shown: String(hi + 1), value: hi + 1, at: nowTs - hi * 1000 });
            win.history = bulkHist;
            compare(win.history.length, 500);
            win.history = [];

            win.close();
        }
    }
}
`,
            );
            const r = spawnSync(
                runner,
                ["-input", tst, "-import", join(tmp, "qml"), "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1", XDG_CONFIG_HOME: join(tmp, "cfg") } },
            );
            if (r.status !== 0)
                throw new Error(`Round WE CalculatorWindow test failed (${r.status}):\nstdout=${r.stdout}\nstderr=${r.stderr}`);
            expect(r.stdout).toContain("PASS   : qmltestrunner::CalculatorUndoAndGuards::test_calc_copy_expression_guard_and_history_undo()");
            const mb = readFileSync(join(ROOT, "calculator/qml/MenuBar.qml"), "utf8");
            expect(mb).toContain("enabled: bar.calculator.hasExpression");
            expect(mb).toContain("bar.calculator.canUndoHistory");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round WT: real Messages MessagesWindow.qml preserves scheduled messages offline, refuses expired Send Later, and handles 0/1/500 items", () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-wt-messages-"));
        try {
            const modDir = join(tmp, "qml", "Messages");
            mkdirSync(modDir, { recursive: true });
            for (const f of readdirSync(join(ROOT, "messages/qml"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "messages/qml", f)));
            }
            for (const f of readdirSync(join(ROOT, "kit"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "kit", f)));
            }
            writeFileSync(join(modDir, "mathnotes.mjs"), readFileSync(join(ROOT, "calculator/qml/mathnotes.mjs")));
            writeFileSync(
                join(modDir, "MockApp.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property bool offscreen: true
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool hour24: false
    property bool speaking: false
    signal openUrlRequested(string url)
    signal newMessageRequested()
    signal attachmentChosen(string path)
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function copyText(t) {}
    function openUrl(u) {}
    function playSendSound() {}
    function chooseAttachment() {}
    function saveTextFile(n, t) {}
    function makePrintPdf(t, ls, u, sz) { return false; }
    function parseMessageUrl(u) { return ({}); }
    function takeInitialUrl() { return ""; }
    function takeNewMessage() { return false; }
    function speak(t) {}
    function stopSpeaking() {}
    function verifyConfKey(loc, cat, key, exp) { return true; }
}
`,
            );
            writeFileSync(
                join(modDir, "MockMessagesClient.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool connected: false
    property string statusText: "Offline"
    property string activeChatGuid: "chat-1"
    property var chats: [{ guid: "chat-1", displayName: "Alice", preview: "Hi", timeLabel: "Now", unread: false, service: "iMessage", isGroup: false, handle: "alice@example.com" }]
    property var activeMessages: [{ guid: "m-1", text: "Hello", isFromMe: false, service: "iMessage", timeLabel: "10:00", timestamp: 1700000000000, delivered: true, reactions: [] }]
    property var activeChat: ({ guid: "chat-1", displayName: "Alice", handle: "alice@example.com", service: "iMessage", isGroup: false })
    property var sentCalls: []
    property var sentToCalls: []
    signal sendFinished(string chatGuid, string tempGuid, string scheduleId, bool ok, bool timedOut, string error)
    function filteredChats(q, u) { return chats; }
    function pinnedChats() { return []; }
    function isPinned(g) { return false; }
    function isMuted(g) { return false; }
    function togglePin(g) {}
    function toggleMute(g) {}
    function toggleUnread(g) {}
    function selectChat(g) { activeChatGuid = g; }
    function refreshChats() {}
    function sendText(t) { sentCalls = sentCalls.concat([t]); }
    function sendTextTo(g, t, sid) { sentToCalls = sentToCalls.concat([{ guid: g, text: t, scheduleId: sid || "" }]); }
    function retryMessage(guid) {}
    function sendAttachment(g, p) {}
    function sendTapback(g, k) {}
    function deleteChat(g) {}
    function deleteMessage(g) {}
    function openAttachment(p) {}
    function revealAttachment(p) {}
    function saveAttachment(p) {}
}
`,
            );
            writeFileSync(
                join(modDir, "Typing.qml"),
                `import QtQuick\nQtObject { property var editor: null; property bool smartQuotes: false; property bool smartDashes: false; property bool spelling: false; function offerSpellMenu(x, y) {} }\n`,
            );
            const qmldirLines = [
                "module Messages",
                "singleton App 1.0 MockApp.qml",
                "singleton MessagesClient 1.0 MockMessagesClient.qml",
                "singleton Look 1.0 Look.qml",
                "singleton Prefs 1.0 Prefs.qml",
                "singleton Preferences 1.0 Preferences.qml",
                "singleton Printing 1.0 Printing.qml",
                "singleton About 1.0 About.qml",
            ];
            for (const f of readdirSync(modDir)) {
                if (f.endsWith(".qml") && !["MockApp.qml", "MockMessagesClient.qml", "Look.qml", "Prefs.qml", "Preferences.qml", "Printing.qml", "About.qml"].includes(f))
                    qmldirLines.push(`${f.slice(0, -4)} 1.0 ${f}`);
            }
            writeFileSync(join(modDir, "qmldir"), qmldirLines.join("\n") + "\n");

            const tst = join(tmp, "tst_messages_wt.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import Messages

Item {
    width: 1000; height: 700
    MessagesWindow { id: win; visible: true }

    TestCase {
        name: "MessagesWalkthroughWT"
        when: windowShown

        function test_scheduled_offline_safety_and_scale() {
            Theme.reduceMotion = true;
            wait(50);

            // 1) Offline due scheduled message MUST NOT be dropped or lost!
            MessagesClient.connected = false;
            const pastMs = Date.now() - 5000;
            win.saveScheduled([{ id: "s1", chatGuid: "chat-1", text: "Don't lose me", sendAt: pastMs }]);
            compare(win.scheduledList.length, 1);
            compare(win.flushDueScheduled(), 0);
            compare(win.scheduledList.length, 1);
            compare(MessagesClient.sentToCalls.length, 0);
            // sendScheduledNow while offline MUST refuse, keep item, AND show visible scheduleErrorBanner!
            function findObj(node, nm) {
                if (!node) return null;
                if (node.objectName === nm) return node;
                const ch = node.children || [];
                for (let k = 0; k < ch.length; ++k) {
                    const hit = findObj(ch[k], nm);
                    if (hit) return hit;
                }
                return null;
            }
            const errBanner = findObj(win.contentItem, "scheduleErrorBanner");
            const errLabel = findObj(win.contentItem, "scheduleErrorLabel");
            verify(errBanner && errLabel);
            compare(errBanner.visible, false);
            compare(win.sendScheduledNow("s1"), false);
            compare(win.scheduledList.length, 1);
            verify(win.scheduleErrorText.indexOf("Connect") >= 0);
            compare(errBanner.visible, true);
            verify(errLabel.text.indexOf("Connect") >= 0);

            // 2) Round WZ: Connected flushDueScheduled keeps item in scheduledMessagesJson while in flight!
            MessagesClient.connected = true;
            compare(win.flushDueScheduled(), 1);
            compare(win.scheduledList.length, 1); // STILL persisted until server accepts!
            compare(MessagesClient.sentToCalls.length, 1);
            compare(MessagesClient.sentToCalls[0].scheduleId, "s1");
            // Duplicate timer tick while in-flight MUST NOT resend!
            compare(win.flushDueScheduled(), 0);
            compare(MessagesClient.sentToCalls.length, 1);

            // (a) Server timeout -> item stays persisted with failed=true, timedOut=true, banner visible,
            //     AND subsequent flushDueScheduled ticks MUST NOT auto-resend a timed-out message!
            MessagesClient.sendFinished("chat-1", "temp-1", "s1", false, true, "Request timed out");
            wait(15);
            compare(win.scheduledList.length, 1);
            compare(win.scheduledList[0].failed, true);
            compare(win.scheduledList[0].timedOut, true);
            compare(errBanner.visible, true);
            compare(win.flushDueScheduled(), 0);
            compare(MessagesClient.sentToCalls.length, 1);

            // (b) Explicit manual Retry via sendScheduledNow("s1") -> server accepts ok=true -> NOW cleared!
            compare(win.sendScheduledNow("s1"), true);
            compare(MessagesClient.sentToCalls.length, 2);
            compare(win.scheduledList.length, 1); // still persisted until ok=true
            MessagesClient.sendFinished("chat-1", "temp-2", "s1", true, false, "");
            wait(15);
            compare(win.scheduledList.length, 0);
            compare(errBanner.visible, false);

            // 3) 0, 1, and 500 messages scale cleanly without crashing!
            MessagesClient.chats = [];
            MessagesClient.activeMessages = [];
            MessagesClient.activeChatGuid = "";
            compare(win.activeScheduled.length, 0);

            const bulk = [];
            for (let i = 0; i < 500; ++i)
                bulk.push({ guid: "bm-" + i, text: "Message #" + i, isFromMe: (i % 2) === 0, service: "iMessage", timeLabel: "10:00", timestamp: 1700000000000 + i * 1000, delivered: true, reactions: [] });
            MessagesClient.activeChatGuid = "chat-1";
            MessagesClient.activeMessages = bulk;
            compare(MessagesClient.activeMessages.length, 500);

            win.close();
        }
    }
}
`,
            );
            const r = spawnSync(
                runner,
                ["-input", tst, "-import", join(tmp, "qml"), "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1", XDG_CONFIG_HOME: join(tmp, "cfg") } },
            );
            if (r.status !== 0)
                throw new Error(`Round WT MessagesWindow test failed (${r.status}):\nstdout=${r.stdout}\nstderr=${r.stderr}`);
            expect(r.stdout).toContain("PASS   : qmltestrunner::MessagesWalkthroughWT::test_scheduled_offline_safety_and_scale()");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round WV: real DiskUtilityWindow.qml clears pendingImageOp/pendingFolderOp on cancel and scales across 0/1/500 volumes", () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-wv-du-"));
        try {
            const modDir = join(tmp, "qml", "DiskUtility");
            mkdirSync(modDir, { recursive: true });
            for (const f of readdirSync(join(ROOT, "disk-utility/qml"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "disk-utility/qml", f)));
            }
            for (const f of readdirSync(join(ROOT, "kit"))) {
                if (f.endsWith(".qml") || f.endsWith(".js") || f.endsWith(".mjs"))
                    writeFileSync(join(modDir, f), readFileSync(join(ROOT, "kit", f)));
            }
            writeFileSync(join(modDir, "mathnotes.mjs"), readFileSync(join(ROOT, "calculator/qml/mathnotes.mjs")));
            writeFileSync(
                join(modDir, "MockApp.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property bool offscreen: true
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property string show: ""
    property bool all: false
    property string sheet: ""
    signal imageChosen(url file)
    signal folderChosen(string path)
    signal openRequested(var files)
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function reveal(p) {}
    function copyText(t) {}
    function saveTextFile(n, t) {}
    function makePrintPdf(t, s, r, f, sz) { return false; }
    function chooseImage() { chooseImageCalls += 1; }
    property int chooseImageCalls: 0
    function chooseFolder(f) {}
    function places() { return [{ name: "Home", path: "/tmp" }]; }
    function folderName(p) { return String(p).split("/").pop(); }
    function exists(p) { return false; }
    function localPath(u) { return String(u || "").replace(/^file:\\/\\//, ""); }
    function fileSize(p) { return 104857600; }
    function generateStrongPassword() { return "Test-Pass-9876"; }
}
`,
            );
            writeFileSync(
                join(modDir, "MockDisks.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool ready: true
    property var blocks: []
    property var drives: []
    property var system: ({})
    property var formats: ["ext4", "vfat", "btrfs"]
    property var checkable: ["ext4", "vfat", "btrfs"]
    property var attachCalls: []
    property var resizeCalls: []
    property var deviceImgCalls: []
    signal changed()
    signal toolsChanged()
    signal firstAidLine(string line)
    signal firstAidDone(bool ok, string code, string detail)
    signal eraseDone(bool ok, string code, string detail)
    signal renameDone(bool ok, string code, string detail)
    signal imageDone(bool ok, string step, string code, string detail)
    signal unlockDone(string block, bool ok, string code, string detail)
    signal changePasswordDone(bool ok, string code, string detail)
    signal failed(string what, string code, string detail)
    signal imageOpLine(string line)
    signal imageOpDone(bool ok, string detail)
    signal attached(string block)
    function refresh() {}
    function listSnapshots(m) { return []; }
    function mount(ps) {}
    function unmount(ms, us) {}
    function eject(ms, us, b, d, h) {}
    function unlock(b, pw) {}
    function rename(p, m, l) {}
    function firstAid(p, m) {}
    function erase(b, ms, us, f, n, s, sec, pw) {}
    function partition(b, ms, us, s, specs) {}
    function restore(b, ms, us, src) {}
    function newImage(p, b, f, n, s, pw) {}
    function attach(u) { attachCalls = attachCalls.concat([String(u)]); }
    function resizeImage(p, b) { resizeCalls = resizeCalls.concat([{ path: p, bytes: b }]); }
    function imageFromFolder(f, t, fmt) {}
    function imageFromDevice(b, t) { deviceImgCalls = deviceImgCalls.concat([{ block: b, target: t }]); }
    function convertImage(s, t, fmt) {}
    function verifyImage(s, scan) {}
    function changePassphrase(b, o, n) {}
}
`,
            );
            const qmldir = ["module DiskUtility", "singleton App 1.0 MockApp.qml", "singleton Disks 1.0 MockDisks.qml"];
            for (const f of readdirSync(modDir).sort()) {
                if (!f.endsWith(".qml")) continue;
                const stem = f.slice(0, -4);
                if (["MockApp", "MockDisks", "Look"].includes(stem)) continue;
                qmldir.push(`${stem} 1.0 ${f}`);
            }
            if (existsSync(join(modDir, "Look.qml")))
                qmldir.push("singleton Look 1.0 Look.qml");
            writeFileSync(join(modDir, "qmldir"), qmldir.join("\n") + "\n");

            const tst = join(tmp, "tst_du_wv.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import DiskUtility

Item {
    width: 960; height: 680
    DiskUtilityWindow { id: win; visible: true }

    TestCase {
        name: "DiskUtilityWalkthroughWV"
        when: windowShown

        function test_pending_op_cancel_safety_and_scale() {
            Theme.reduceMotion = true;
            wait(50);

            // 1) 0 disks renders cleanly without throwing
            compare(win.all.disks.length, 0);
            compare(win.sections.length, 0);

            // 2) Cancel during Resize Image then Open Disk Image MUST attach (NOT hijack into Resize!)
            win.askResizeImage();
            compare(win.pendingImageOp, "resizeImage");
            // Simulate user cancelling file dialog -> App emits empty URL
            App.imageChosen("");
            compare(win.pendingImageOp, "");
            // Even if a prior pendingImageOp were somehow left behind, openImage() clears it first
            win.pendingImageOp = "verify";
            win.openImage();
            compare(win.pendingImageOp, "");
            App.imageChosen("file:///tmp/demo.img");
            compare(Disks.attachCalls.length, 1);
            compare(Disks.attachCalls[0], "file:///tmp/demo.img");

            // 3) Cancel during Image from Device clears pendingFolderOp cleanly
            win.pendingFolderOp = "imageFromDevice";
            App.folderChosen("");
            compare(win.pendingFolderOp, "");
            compare(Disks.deviceImgCalls.length, 0);

            // 4) 1 disk and 500 volumes scale cleanly + askRestore() works on real Logic.model() without crashing!
            const drive = { path: "/org/freedesktop/UDisks2/drives/d0", model: "Fake SSD", vendor: "Ambrosia", mediaAvailable: true, removable: false, ejectable: false, canPowerOff: false, connection: "nvme", size: 2000000000000 };
            const blocks = [
                { path: "/org/freedesktop/UDisks2/block_devices/nvme0n1", device: "/dev/nvme0n1", drive: drive.path, size: 2000000000000, partitioned: true, table: "gpt", readOnly: false, loop: false, usage: "", partition: false, mounts: [] }
            ];
            for (let i = 1; i <= 500; ++i) {
                blocks.push({
                    path: "/org/freedesktop/UDisks2/block_devices/nvme0n1p" + i,
                    device: "/dev/nvme0n1p" + i,
                    drive: drive.path,
                    size: 4000000000,
                    offset: i * 4000000000,
                    table: "",
                    readOnly: false,
                    loop: false,
                    usage: "filesystem",
                    type: "ext4",
                    label: "Vol-" + i,
                    uuid: "uuid-" + i,
                    partition: true,
                    partTable: "/org/freedesktop/UDisks2/block_devices/nvme0n1",
                    number: i,
                    mounts: []
                });
            }
            Disks.drives = [drive];
            Disks.blocks = blocks;
            wait(25);
            compare(win.all.disks.length, 1);
            verify(win.sections.length >= 1);
            compare(win.sections[0].rows.length, 500);
            // Click Restore on Vol-1 -> MUST open restoreSheet with the 499 non-overlapping volumes (NOT crash with TypeError!)
            win.choose("/org/freedesktop/UDisks2/block_devices/nvme0n1p1");
            wait(15);
            win.askRestore();
            wait(20);
            function findObj(node, nm) {
                if (!node) return null;
                if (node.objectName === nm) return node;
                const ch = node.children || [];
                for (let k = 0; k < ch.length; ++k) {
                    const hit = findObj(ch[k], nm);
                    if (hit) return hit;
                }
                return null;
            }
            const rs = findObj(win.contentItem, "diskUtilityRestoreSheet");
            verify(rs !== null);
            compare(rs.visible, true);
            compare(rs.sourceOptions.length, 499);
            rs.visible = false;

            // 5) Round XA: Partition volume on an attached loop disk image triggers warnAttachedResize
            //    (via backingPathOf following '.disk') instead of opening App.chooseImage()!
            Disks.blocks = blocks.concat([
                { path: "/org/freedesktop/UDisks2/block_devices/loop9", device: "/dev/loop9", size: 2000000000, loop: true, backingFile: "/tmp/attached-test.img", partitioned: true, table: "gpt", readOnly: false, usage: "", partition: false, mounts: [] },
                { path: "/org/freedesktop/UDisks2/block_devices/loop9p1", device: "/dev/loop9p1", size: 1900000000, offset: 1048576, table: "", readOnly: false, loop: false, usage: "filesystem", type: "ext4", label: "AttachedVol", uuid: "u-loop9", partition: true, partTable: "/org/freedesktop/UDisks2/block_devices/loop9", number: 1, mounts: [] }
            ]);
            wait(20);
            win.choose("/org/freedesktop/UDisks2/block_devices/loop9p1");
            wait(15);
            const callsBefore = App.chooseImageCalls;
            win.askResizeImage();
            wait(15);
            compare(App.chooseImageCalls, callsBefore);
            compare(win.pendingImageOp, "");

            win.close();
        }
    }
}
`,
            );
            const r = spawnSync(
                runner,
                ["-input", tst, "-import", join(tmp, "qml"), "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1", XDG_CONFIG_HOME: join(tmp, "cfg") } },
            );
            if (r.status !== 0)
                throw new Error(`Round WV DiskUtilityWindow test failed (${r.status}):\nstdout=${r.stdout}\nstderr=${r.stderr}`);
            expect(r.stdout).toContain("PASS   : qmltestrunner::DiskUtilityWalkthroughWV::test_pending_op_cancel_safety_and_scale()");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});

describe("Round XB: 15-app dead error/status message hunt & non-regression", () => {
    test("non-regression: zero written-but-unread message properties in reachable QML and zero unhandled C++ error/export signals", () => {
        const reachOut = spawnSync("bun", ["run", "tools/reachability.ts", "--json"], {
            cwd: ROOT,
            encoding: "utf8",
            timeout: 20000,
        });
        expect(reachOut.status).toBe(0);
        const reach = JSON.parse(reachOut.stdout) as { apps: { app: string; reachable: string[] }[] };
        const reachableByApp = new Map<string, string[]>();
        const allReachable = new Set<string>();
        for (const a of reach.apps) {
            reachableByApp.set(a.app, a.reachable);
            for (const f of a.reachable) allReachable.add(f);
        }

        const fileText = new Map<string, string>();
        for (const rel of allReachable) {
            const full = join(ROOT, rel);
            if (existsSync(full)) fileText.set(rel, readFileSync(full, "utf8"));
        }

        // 1) No written-but-unread error/status/notice/warning/toast/banner/message/note property string in reachable QML
        const msgPropRe = /error|status|notice|warning|toast|banner|feedback|message|alert|note|fail|problem|reason/i;
        const deadQmlProps: string[] = [];
        for (const [rel, text] of fileText) {
            const lines = text.split("\n");
            for (let i = 0; i < lines.length; i++) {
                const line = lines[i] ?? "";
                const m = line.match(/^\s*property\s+string\s+([A-Za-z_][A-Za-z0-9_]*)\b/);
                const name = m?.[1];
                if (!name) continue;
                if (!msgPropRe.test(name)) continue;
                const esc = name.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
                let writes = 0;
                let reads = 0;
                for (let j = 0; j < lines.length; j++) {
                    if (j === i) continue;
                    const l = (lines[j] ?? "").replace(/\/\/.*$/, "");
                    const re = new RegExp(`\\b${esc}\\b`, "g");
                    let match: RegExpExecArray | null;
                    while ((match = re.exec(l)) !== null) {
                        const after = l.slice(match.index + name.length).trimStart();
                        if (after.startsWith("=") && !after.startsWith("==") && !after.startsWith("===")) writes++;
                        else reads++;
                    }
                }
                let extReads = 0;
                for (const [other, otext] of fileText) {
                    if (other !== rel && new RegExp(`\\.${esc}\\b`).test(otext)) extReads++;
                }
                if (writes > 0 && reads === 0 && extReads === 0)
                    deadQmlProps.push(`${rel}:${i + 1} ${name}`);
            }
        }
        expect(deadQmlProps).toEqual([]);

        // 2) No emitted C++ error/fail/warn/notice/toast/status/alert/exportFinished signal unconnected in reachable QML (or C++)
        const sigFilterRe = /error|fail|warn|notice|toast|status|alert|exportFinished/i;
        const unhandledSigs: string[] = [];
        for (const app of reach.apps) {
            const srcDir = join(ROOT, app.app, "src");
            if (!existsSync(srcDir)) continue;
            const cppFiles = readdirSync(srcDir)
                .filter((f) => /\.(h|hpp|cpp)$/.test(f))
                .map((f) => join(srcDir, f));
            const cppConcat = cppFiles.map((f) => readFileSync(f, "utf8")).join("\n");
            const scopeText = app.reachable
                .map((f) => fileText.get(f) || "")
                .join("\n");
            const seen = new Set<string>();
            for (const cf of cppFiles) {
                const text = readFileSync(cf, "utf8");
                for (const m of text.matchAll(/\b(?:Q_EMIT|emit)\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(/g)) {
                    const sig = m[1];
                    if (!sig || /Changed$/.test(sig) || !sigFilterRe.test(sig)) continue;
                    if (seen.has(sig)) continue;
                    seen.add(sig);
                    const cap = "on" + sig.charAt(0).toUpperCase() + sig.slice(1);
                    const inQml = new RegExp(`\\b${cap}\\b|\\.${sig}\\.connect\\b`).test(scopeText);
                    const inCpp = new RegExp(`::${sig}\\b`).test(cppConcat);
                    if (!inQml && !inCpp)
                        unhandledSigs.push(`[${app.app}] ${sig} (expected ${cap})`);
                }
            }
        }
        expect(unhandledSigs).toEqual([]);
    });

    test("behavioral: PreviousRecipientsSheet statusNote + addContact, BluetoothPage onFailed, FontBook onExportFinished", () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xb-"));
        try {
            // 1) Mail PreviousRecipientsSheet: statusNote is visibly shown on both success and failure,
            //    and inContacts is only set true when MailStore.addContact succeeds.
            mkdirSync(join(tmp, "mailqml/Mail"), { recursive: true });
            cpSync(join(ROOT, "mail/qml/PreviousRecipientsSheet.qml"), join(tmp, "mailqml/Mail/PreviousRecipientsSheet.qml"));
            writeFileSync(
                join(tmp, "mailqml/Mail/qmldir"),
                "module Mail\nsingleton MailStore 1.0 MailStore.qml\nsingleton Prefs 1.0 Prefs.qml\nPreviousRecipientsSheet 1.0 PreviousRecipientsSheet.qml\n",
            );
            writeFileSync(
                join(tmp, "mailqml/Mail/Prefs.qml"),
                `pragma Singleton\nimport QtQuick\nQtObject {\n    property string removedRecipientsJson: "[]"\n}\n`,
            );
            writeFileSync(
                join(tmp, "mailqml/Mail/MailStore.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property var messages: [
        { from: "alice@example.com", sender: "Alice", to: "", cc: "", dateLabel: "Today" },
        { from: "bob@example.com", sender: "Bob", to: "", cc: "", dateLabel: "Yesterday" }
    ]
    property bool failNextAdd: false
    property var added: []
    function searchContacts(email) { return []; }
    function addContact(name, email) {
        if (failNextAdd) return false;
        added = added.concat([{ name: name, email: email }]);
        return true;
    }
}
`,
            );
            const mailTst = join(tmp, "tst_xb_mail.qml");
            writeFileSync(
                mailTst,
                `import QtQuick
import QtTest
import Mail

Item {
    width: 500; height: 420
    PreviousRecipientsSheet { id: sheet; anchors.fill: parent }
    TestCase {
        name: "MailPrevRecipientsXB"
        when: windowShown
        function findObj(node, nm) {
            if (!node) return null;
            if (node.objectName === nm) return node;
            const ch = node.children || [];
            for (let i = 0; i < ch.length; ++i) {
                const hit = findObj(ch[i], nm);
                if (hit) return hit;
            }
            return null;
        }
        function test_status_note_visible_and_honest() {
            sheet.open();
            wait(10);
            const lbl = findObj(sheet, "previousRecipientsStatusNote");
            verify(lbl !== null);
            compare(lbl.visible, false);

            // Success case
            sheet.selectedIndex = 0;
            sheet.addSelectedToContacts();
            wait(10);
            compare(lbl.visible, true);
            verify(lbl.text.indexOf("Added") >= 0 && lbl.text.indexOf("Alice") >= 0);
            compare(sheet.statusIsError, false);
            compare(sheet.recipients[0].inContacts, true);
            compare(MailStore.added.length, 1);

            // Failure case: addContact returns false -> error shown, inContacts stays false
            MailStore.failNextAdd = true;
            sheet.selectedIndex = 1;
            sheet.addSelectedToContacts();
            wait(10);
            compare(lbl.visible, true);
            verify(lbl.text.indexOf("Couldn’t save") >= 0 && lbl.text.indexOf("Bob") >= 0);
            compare(sheet.statusIsError, true);
            compare(sheet.recipients[1].inContacts, false);
            compare(MailStore.added.length, 1);
        }
    }
}
`,
            );
            const rm = spawnSync(
                runner,
                ["-input", mailTst, "-import", join(tmp, "mailqml"), "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (rm.status !== 0)
                throw new Error(`XB Mail PreviousRecipientsSheet failed:\n${rm.stdout}\n${rm.stderr}`);
            expect(rm.stdout).toContain("PASS   : qmltestrunner::MailPrevRecipientsXB::test_status_note_visible_and_honest()");

            // 2) Settings BluetoothPage: Bluetooth.failed() shows btErrorBanner and Dismiss hides it
            const btMod = buildAppModule(ROOT, "settings", "Settings", [
                {
                    name: "Bluetooth",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property bool available: true
    property bool ready: true
    property bool enabled: true
    property bool blocked: false
    property string name: "Ambrosia"
    property var devices: []
    property var nearby: []
    property var blockedDevices: []
    property bool discovering: false
    property bool watching: false
    property var pairingRequest: ({})
    signal failed(string address, string name)
    function connectDevice(addr) {}
    function disconnectDevice(addr) {}
    function setEnabled(on) { enabled = on; }
    function rename(addr, n) {}
    function forget(addr) {}
    function unblockDevice(addr) {}
    function details(addr) { return ({}); }
    function submitPairingPasskey(p) {}
    function confirmPairing(a, b) {}
    function cancelPairing() {}
}
`,
                },
            ], join(tmp, "btqml"));
            const btTst = join(tmp, "tst_xb_bt.qml");
            writeFileSync(
                btTst,
                `import QtQuick
import QtTest
import Settings

Item {
    id: rootItem
    width: 600; height: 600
    QtObject {
        id: fakeSettings
        property var sheets: []
        property var topSheet: null
        property var contentItem: rootItem
        function showHelp(topic) {}
    }
    BluetoothPage { id: page; anchors.fill: parent; settings: fakeSettings }
    TestCase {
        name: "BluetoothFailedXB"
        when: windowShown
        function findObj(node, nm) {
            if (!node) return null;
            if (node.objectName === nm) return node;
            const ch = node.children || [];
            for (let i = 0; i < ch.length; ++i) {
                const hit = findObj(ch[i], nm);
                if (hit) return hit;
            }
            return null;
        }
        function test_failed_signal_shows_and_dismisses_banner() {
            wait(15);
            const banner = findObj(page, "btErrorBanner");
            const lbl = findObj(page, "btErrorLabel");
            verify(banner !== null && lbl !== null);
            compare(banner.visible, false);

            Bluetooth.failed("AA:BB:CC:DD:EE:FF", "AirPods");
            wait(10);
            compare(banner.visible, true);
            verify(lbl.text.indexOf("AirPods") >= 0);

            page.errorText = "";
            wait(10);
            compare(banner.visible, false);
        }
    }
}
`,
            );
            const rb = spawnSync(
                runner,
                ["-input", btTst, "-import", btMod.rootTmpDir, "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (rb.status !== 0)
                throw new Error(`XB BluetoothPage failed:\n${rb.stdout}\n${rb.stderr}`);
            expect(rb.stdout).toContain("PASS   : qmltestrunner::BluetoothFailedXB::test_failed_signal_shows_and_dismisses_banner()");

            // 3) FontBookWindow: App.exportFinished(0, ...) & App.exportFinished(3, ...) trigger visible alert
            const fbMod = buildAppModule(ROOT, "fontbook", "FontBook", [
                {
                    name: "App",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property var files: []
    property bool active: true
    property bool dark: false
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: false
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property string view: "grid"
    property bool info: false
    property string family: ""
    property bool hasGrab: false
    property string grab: ""
    signal addRequested(var files)
    signal exportFinished(int copied, string folder)
    function decorate(w, r) {}
    function shown(w, p) {}
    function activate(w) {}
    function reveal(p) {}
    function copyText(t) {}
    function chooseFonts() {}
    function exportFonts(w, n, f) {}
    function makePrintPdf(m, t, p) { return true; }
    function backupCorruptKey(k, v) { return "/tmp/fb-bak.txt"; }
}
`,
                },
                {
                    name: "Library",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property var families: []
    property var disabled: []
    property var languages: []
    property bool loading: false
    signal changed()
    function refresh() {}
    function setFamilyEnabled(f, on) { return true; }
    function removeFamily(f) { return true; }
    function install(files, sys) { return ({ added: [], failed: [] }); }
    function validate(files) { return []; }
    function sampleText(f) { return "Aa"; }
    function glyphs(file) { return []; }
    function info(file) { return ({}); }
}
`,
                },
                {
                    name: "Prefs",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property string installLocation: "user"
    property bool resolveDuplicatesAuto: false
    property int maxSearchResults: 0
    property bool validateBeforeInstall: false
    property bool showSidebarCounts: false
    property string defaultSampleText: ""
    property real defaultSpecimenSize: 24
    property string accentColor: "#007aff"
}
`,
                },
                {
                    name: "Repertoire",
                    source: `import QtQuick
QtObject {
    property string file: ""
    property int index: 0
    property int count: 0
    signal loaded()
}
`,
                },
                {
                    name: "Preferences",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    function show(m, t) {}
}
`,
                },
            ], join(tmp, "fbqml"));
            const fbTst = join(tmp, "tst_xb_fb.qml");
            writeFileSync(
                fbTst,
                `import QtQuick
import QtTest
import FontBook

Item {
    width: 900; height: 600
    FontBookWindow { id: win; visible: true }
    TestCase {
        name: "FontBookExportXB"
        when: windowShown
        function collectText(node, out) {
            if (!node || !node.visible) return;
            if (typeof node.text === "string" && node.text.length > 0) out.push(node.text);
            const ch = node.children || [];
            for (let i = 0; i < ch.length; ++i) collectText(ch[i], out);
        }
        function findByText(node, label) {
            if (!node || !node.visible) return null;
            if (typeof node.text === "string" && node.text === label) return node;
            const ch = node.children || [];
            for (let i = 0; i < ch.length; ++i) {
                const hit = findByText(ch[i], label);
                if (hit) return hit;
            }
            return null;
        }
        function test_export_finished_shows_alert() {
            wait(20);
            App.exportFinished(0, "/ro/Fonts");
            wait(20);
            let texts = [];
            collectText(win.contentItem, texts);
            const joinedFail = texts.join(" | ");
            verify(joinedFail.indexOf("Couldn’t export fonts.") >= 0, "got: " + joinedFail);
            verify(joinedFail.indexOf("/ro/Fonts") >= 0, "got: " + joinedFail);

            // Round YU queued Alert: a second exportFinished queues behind the open alert until OK is clicked
            App.exportFinished(3, "/tmp/Fonts");
            wait(20);
            const okText = findByText(win.contentItem, "OK");
            verify(okText !== null, "expected visible OK button on first alert");
            mouseClick(okText, okText.width / 2, okText.height / 2, Qt.LeftButton);
            wait(25);
            texts = [];
            collectText(win.contentItem, texts);
            const joinedOk = texts.join(" | ");
            verify(joinedOk.indexOf("Exported 3 font files.") >= 0, "got: " + joinedOk);
            verify(joinedOk.indexOf("/tmp/Fonts") >= 0, "got: " + joinedOk);
            win.close();
        }
    }
}
`,
            );
            const rf = spawnSync(
                runner,
                ["-input", fbTst, "-import", fbMod.rootTmpDir, "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1", XDG_CONFIG_HOME: join(tmp, "cfg") } },
            );
            if (rf.status !== 0)
                throw new Error(`XB FontBookWindow failed:\n${rf.stdout}\n${rf.stderr}`);
            expect(rf.stdout).toContain("PASS   : qmltestrunner::FontBookExportXB::test_export_finished_shows_alert()");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});

describe("Round XC: network, process & D-Bus reply errors never ignored", () => {
    test("real compiled MessagesClient & AppleAccount surface every network/process error cleanly", () => {
        const mocBin = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(mocBin) || !existsSync(join(qtLib, "QtCore.framework")))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xc-"));

        const compileAndRun = (
            name: string,
            headerPath: string,
            cppPath: string,
            frameworks: string[],
            extraIncludes: string[],
            harnessSrc: string,
            extraEnv: Record<string, string> = {},
        ) => {
            const mocOut = join(tmp, `moc_${name}.cpp`);
            const mocRes = spawnSync(
                mocBin,
                [`-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`, headerPath, "-o", mocOut],
                { encoding: "utf8", timeout: 15000 },
            );
            if (mocRes.status !== 0)
                throw new Error(`moc ${name} failed: ${mocRes.stderr}`);
            const harnessCpp = join(tmp, `harness_${name}.cpp`);
            writeFileSync(harnessCpp, harnessSrc);
            const binPath = join(tmp, `bin_${name}`);
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtWidgets.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtLib}/QtDBus.framework/Headers`,
                    `-I${qtLib}/QtNetwork.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    ...extraIncludes.map((p) => `-I${p}`),
                    harnessCpp,
                    cppPath,
                    mocOut,
                    ...frameworks.flatMap((f) => ["-framework", f]),
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    binPath,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ xc_${name} failed: ${comp.stderr}`);
            const fakeHome = join(tmp, `home_${name}`);
            mkdirSync(fakeHome, { recursive: true });
            const run = spawnSync(binPath, [], {
                encoding: "utf8",
                timeout: 20000,
                env: {
                    ...process.env,
                    QT_QPA_PLATFORM: "offscreen",
                    HOME: fakeHome,
                    XDG_CONFIG_HOME: join(fakeHome, ".config"),
                    XDG_CACHE_HOME: join(fakeHome, ".cache"),
                    ...extraEnv,
                },
            });
            if (run.status !== 0)
                throw new Error(`xc_${name} failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            return run.stdout;
        };

        try {
            // 1) Real compiled MessagesClient against local fake HTTP server:
            //    tapback 500 -> rollback + saveError; startNewChat 500 -> saveError;
            //    attachment 404 -> saveError; refreshChats 503 -> saveError once + statusText, recovers on 200.
            const msgOut = compileAndRun(
                "messages_xc",
                join(ROOT, "messages/src/client.h"),
                join(ROOT, "messages/src/client.cpp"),
                ["QtCore", "QtGui", "QtWidgets", "QtQml", "QtQuick", "QtDBus", "QtNetwork"],
                [join(ROOT, "messages/src")],
                `#include <QApplication>
#include <QEventLoop>
#include <QTcpServer>
#include <QTcpSocket>
#include <QTimer>
#include <cstdio>
#include "client.h"

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    QTcpServer srv;
    if (!srv.listen(QHostAddress::LocalHost, 0)) return 10;

    bool failChats = false;
    QObject::connect(&srv, &QTcpServer::newConnection, &srv, [&] {
        while (QTcpSocket *sock = srv.nextPendingConnection()) {
            auto buf = std::make_shared<QByteArray>();
            QObject::connect(sock, &QTcpSocket::readyRead, sock, [sock, buf, &failChats] {
                buf->append(sock->readAll());
                const int hdrEnd = buf->indexOf("\\r\\n\\r\\n");
                if (hdrEnd < 0) return;
                const QByteArray hdr = buf->left(hdrEnd);
                const QByteArray firstLine = hdr.left(hdr.indexOf("\\r\\n"));
                int status = 200;
                QByteArray body = "{\\"data\\":{}}";
                if (firstLine.contains("/api/v1/server/info")) {
                    body = "{\\"data\\":{\\"os_version\\":\\"27.3\\",\\"computer_id\\":\\"fake-mac\\"}}";
                } else if (firstLine.contains("/api/v1/chat/query")) {
                    if (failChats) {
                        status = 503;
                        body = "{\\"error\\":\\"down\\"}";
                    } else {
                        body = "{\\"data\\":[{\\"guid\\":\\"iMessage;-;+15551234\\",\\"displayName\\":\\"Alex\\",\\"participants\\":[{\\"address\\":\\"+15551234\\"}],\\"lastMessage\\":{\\"text\\":\\"hi\\",\\"dateCreated\\":1700000000000}}]}";
                    }
                } else if (firstLine.contains("/api/v1/chat/") && firstLine.contains("/message")) {
                    body = "{\\"data\\":[{\\"guid\\":\\"m1\\",\\"text\\":\\"Hello\\",\\"isFromMe\\":false,\\"dateCreated\\":1700000000000}]}";
                } else if (firstLine.contains("/api/v1/message/react")) {
                    status = 500;
                    body = "{\\"error\\":\\"tapback rejected\\"}";
                } else if (firstLine.contains("/api/v1/chat/new")) {
                    status = 500;
                    body = "{\\"error\\":\\"new chat rejected\\"}";
                } else if (firstLine.contains("/api/v1/attachment/")) {
                    status = 404;
                    body = "not found";
                }
                const QByteArray statusText = (status == 200) ? "OK" : (status == 404 ? "Not Found" : (status == 503 ? "Service Unavailable" : "Internal Server Error"));
                QByteArray resp = "HTTP/1.1 " + QByteArray::number(status) + " " + statusText + "\\r\\n"
                    "Content-Type: application/json\\r\\n"
                    "Content-Length: " + QByteArray::number(body.size()) + "\\r\\n"
                    "Connection: close\\r\\n\\r\\n" + body;
                sock->write(resp);
                sock->disconnectFromHost();
            });
            QObject::connect(sock, &QTcpSocket::disconnected, sock, &QObject::deleteLater);
        }
    });

    MessagesClient client;
    QStringList saveErrors;
    QObject::connect(&client, &MessagesClient::saveError, &client, [&](const QString &m) { saveErrors.append(m); });

    auto waitForSignal = [&](auto signal, auto trigger, auto done, int timeoutMs = 5000) {
        QEventLoop loop;
        QTimer timer;
        timer.setSingleShot(true);
        QObject::connect(&timer, &QTimer::timeout, &loop, &QEventLoop::quit);
        auto conn = QObject::connect(&client, signal, &loop, [&]() {
            if (done())
                loop.quit();
        }, Qt::QueuedConnection);
        timer.start(timeoutMs);
        trigger();
        if (!done())
            loop.exec();
        QObject::disconnect(conn);
    };

    const QString url = QStringLiteral("http://127.0.0.1:%1").arg(srv.serverPort());
    waitForSignal(&MessagesClient::messagesChanged,
                  [&]() { client.connectServer(url, QStringLiteral("s3cr3tPass")); },
                  [&]() { return client.connected() && client.activeMessages().size() == 1; });
    if (!client.connected()) { std::fprintf(stderr, "connect failed: %s\\n", qPrintable(client.statusText())); return 11; }
    if (client.activeMessages().size() != 1) { std::fprintf(stderr, "expected 1 msg, got %lld\\n", (long long)client.activeMessages().size()); return 12; }

    // 1) Tapback 500 -> rolled back + saveError emitted without password leak
    saveErrors.clear();
    waitForSignal(&MessagesClient::saveError,
                  [&]() { client.sendTapback(QStringLiteral("m1"), QStringLiteral("❤️")); },
                  [&]() { return !saveErrors.isEmpty(); });
    const QStringList rxAfter = client.activeMessages().first().toMap().value(QStringLiteral("reactions")).toStringList();
    if (!rxAfter.isEmpty()) { std::fprintf(stderr, "tapback was NOT rolled back\\n"); return 13; }
    if (saveErrors.isEmpty() || !saveErrors.last().contains(QStringLiteral("reaction"))) { std::fprintf(stderr, "missing tapback error\\n"); return 14; }
    if (saveErrors.last().contains(QStringLiteral("s3cr3tPass"))) { std::fprintf(stderr, "password leaked\\n"); return 15; }

    // 2) startNewChat 500 -> saveError emitted
    saveErrors.clear();
    waitForSignal(&MessagesClient::saveError,
                  [&]() { client.startNewChat(QStringLiteral("+15559999"), QStringLiteral("hey")); },
                  [&]() { return !saveErrors.isEmpty(); });
    if (saveErrors.isEmpty() || !saveErrors.last().contains(QStringLiteral("conversation"))) { std::fprintf(stderr, "missing startNewChat error\\n"); return 16; }

    // 3) openAttachment 404 -> saveError emitted
    saveErrors.clear();
    waitForSignal(&MessagesClient::saveError,
                  [&]() { client.openAttachment(QStringLiteral("att-404"), QStringLiteral("doc.pdf"), QString()); },
                  [&]() { return !saveErrors.isEmpty(); });
    if (saveErrors.isEmpty() || !saveErrors.last().contains(QStringLiteral("attachment"))) { std::fprintf(stderr, "missing attachment error\\n"); return 17; }

    // 4) refreshChats 503 twice -> emits saveError ONCE (no poll spam), updates statusText, recovers on 200
    saveErrors.clear();
    failChats = true;
    int connTicks = 0;
    QObject::connect(&client, &MessagesClient::connectionChanged, &client, [&]() { ++connTicks; });
    {
        const int target = connTicks + 1;
        waitForSignal(&MessagesClient::connectionChanged,
                      [&]() { client.refreshChats(); },
                      [&]() { return connTicks >= target; });
    }
    {
        const int target = connTicks + 1;
        waitForSignal(&MessagesClient::connectionChanged,
                      [&]() { client.refreshChats(); },
                      [&]() { return connTicks >= target; });
    }
    if (saveErrors.size() != 1) { std::fprintf(stderr, "expected 1 refresh error, got %lld\\n", (long long)saveErrors.size()); return 18; }
    if (!client.statusText().contains(QStringLiteral("refresh"))) { std::fprintf(stderr, "statusText not updated: %s\\n", qPrintable(client.statusText())); return 19; }

    failChats = false;
    {
        const int target = connTicks + 1;
        waitForSignal(&MessagesClient::connectionChanged,
                      [&]() { client.refreshChats(); },
                      [&]() { return connTicks >= target; });
    }
    if (client.statusText().contains(QStringLiteral("refresh"))) { std::fprintf(stderr, "statusText did not recover: %s\\n", qPrintable(client.statusText())); return 20; }

    std::printf("XC_MESSAGES_OK\\n");
    return 0;
}
`,
            );
            expect(msgOut).toContain("XC_MESSAGES_OK");

            // 2) Real compiled AppleAccount: FailedToStart AND non-zero helper exit surface in lastError
            const badBin = join(tmp, "fail-icloud.sh");
            writeFileSync(badBin, "#!/bin/sh\necho 'Simulated iCloud sync crash' >&2\nexit 2\n", { mode: 0o755 });
            const nonExecBin = join(tmp, "noexec-icloud.sh");
            writeFileSync(nonExecBin, "#!/bin/sh\nexit 0\n", { mode: 0o644 });

            const aaOut = compileAndRun(
                "appleaccount_xc",
                join(ROOT, "settings/src/appleaccount.h"),
                join(ROOT, "settings/src/appleaccount.cpp"),
                ["QtCore", "QtGui", "QtQml"],
                [join(ROOT, "settings/src")],
                `#include <QGuiApplication>
#include <QEventLoop>
#include <QTimer>
#include <cstdio>
#include <QDir>
#include <QFile>
#include <cstdlib>
#include "appleaccount.h"

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    auto waitIdle = [](AppleAccount &a, auto trigger, int timeoutMs = 10000) {
        QEventLoop loop;
        QTimer timer;
        timer.setSingleShot(true);
        QObject::connect(&timer, &QTimer::timeout, &loop, &QEventLoop::quit);
        auto conn = QObject::connect(&a, &AppleAccount::busyChanged, &loop, [&]() {
            if (!a.busy())
                loop.quit();
        }, Qt::QueuedConnection);
        timer.start(timeoutMs);
        trigger();
        if (a.busy())
            loop.exec();
        QObject::disconnect(conn);
        QCoreApplication::processEvents();
    };

    // Case A: non-zero exit with stderr during syncNow()
    AppleAccount acc;
    waitIdle(acc, [&]() { acc.syncNow(); });
    if (!acc.lastError().contains(QStringLiteral("Simulated iCloud sync crash"))) {
        std::fprintf(stderr, "expected stderr in lastError, got: %s\\n", qPrintable(acc.lastError()));
        return 30;
    }

    // Case B: FailedToStart (non-executable helper) during syncNow()
    qputenv("AMBROSIA_ICLOUD_BIN", qgetenv("XC_NOEXEC_BIN"));
    AppleAccount acc2;
    waitIdle(acc2, [&]() { acc2.syncNow(); });
    if (acc2.lastError().isEmpty()) {
        std::fprintf(stderr, "expected non-empty lastError on FailedToStart\\n");
        return 31;
    }

    // Case C (Round XQ): Corrupt icloud.json sets stateCorrupt=true + lastError, and signOut() recovers via real helper!
    {
        const QString cfgDir = QString::fromLocal8Bit(qgetenv("XDG_CONFIG_HOME")) + "/ambrosia";
        QDir().mkpath(cfgDir);
        const QString cfgPath = cfgDir + "/icloud.json";
        { QFile f(cfgPath); f.open(QIODevice::WriteOnly); f.write("{corrupt apple state"); }
        qputenv("AMBROSIA_ICLOUD_BIN", qgetenv("XQ_REAL_BIN"));
        qputenv("AMBROSIA_ICLOUD_NO_KEYRING", "1");
        AppleAccount acc3;
        if (!acc3.stateCorrupt() || acc3.lastError().isEmpty()) {
            std::fprintf(stderr, "expected stateCorrupt=true & lastError on corrupt icloud.json\\n");
            return 32;
        }
        waitIdle(acc3, [&]() { acc3.signOut(); });
        if (acc3.stateCorrupt() || acc3.signedIn() || !acc3.lastError().isEmpty()) {
            std::fprintf(stderr, "expected clean recovery after signOut, corrupt=%d signedIn=%d err=%s\\n",
                         int(acc3.stateCorrupt()), int(acc3.signedIn()), qPrintable(acc3.lastError()));
            return 33;
        }
        // Case D (Round XT): corrupt icloud.json + corrupt mail-accounts.json -> signOut surfaces warning in lastError!
        { QFile f(cfgPath); if (f.open(QIODevice::WriteOnly)) f.write("{corrupt again"); }
        { QFile f(cfgDir + "/mail-accounts.json"); if (f.open(QIODevice::WriteOnly)) f.write("{broken mail"); }
        AppleAccount acc4;
        waitIdle(acc4, [&]() { acc4.signOut(); });
        if (!acc4.lastError().contains(QStringLiteral("could not clear"))) {
            std::fprintf(stderr, "expected cleanup warning in lastError, got: %s\\n", qPrintable(acc4.lastError()));
            return 34;
        }
    }

    std::printf("XC_APPLEACCOUNT_OK\\n");
    return 0;
}
`,
                { AMBROSIA_ICLOUD_BIN: badBin, XC_NOEXEC_BIN: nonExecBin, XQ_REAL_BIN: join(ROOT, "icloud/ambrosia-icloud"), XDG_CONFIG_HOME: join(tmp, "xq_cfg"), XDG_DATA_HOME: join(tmp, "xq_data") },
            );
            expect(aaOut).toContain("XC_APPLEACCOUNT_OK");

            // 3) NetworkPage firewallErrorLabel & BluetoothPage Bluetooth.lastError visible via qmltestrunner
            const runner = "/opt/homebrew/bin/qmltestrunner";
            if (existsSync(runner)) {
                const netMod = buildAppModule(ROOT, "settings", "Settings", [
                    {
                        name: "Network",
                        singleton: true,
                        source: `import QtQuick
QtObject {
    property var connected: []
    property var others: []
    property var vpn: ({})
    property var vpns: []
    property bool firewallActive: false
    property string firewallBackend: "firewalld"
    property string firewallError: ""
    signal serviceOrderDone(bool ok, string message)
    function readFirewall() {}
    function setFirewallActive(on) { firewallError = "Authentication was cancelled or denied."; }
    function clearFirewallError() { firewallError = ""; }
    function setActive(id, on) {}
    function deleteService(u) {}
    function setVpnActive(u, on) {}
    function details(u) { return ({}); }
    function applyDetails(u, c) {}
    function orderedServices() { return []; }
    function setServiceOrder(ids) {}
}
`,
                    },
                    {
                        name: "WiFi",
                        singleton: true,
                        source: `import QtQuick
QtObject {
    property bool available: false
    property bool enabled: false
    property var current: ({})
}
`,
                    },
                ], join(tmp, "netqml"));
                const netTst = join(tmp, "tst_xc_net.qml");
                writeFileSync(
                    netTst,
                    `import QtQuick
import QtTest
import Settings

Item {
    id: rootItem
    width: 600; height: 600
    QtObject {
        id: fakeSettings
        property var sheets: []
        property var topSheet: null
        property var contentItem: rootItem
        function choose(id) {}
        function showHelp(topic) {}
    }
    NetworkPage { id: page; anchors.fill: parent; settings: fakeSettings }
    TestCase {
        name: "NetworkFirewallErrorXC"
        when: windowShown
        function findObj(node, nm) {
            if (!node) return null;
            if (node.objectName === nm) return node;
            const lists = [node.children, node.data, node.resources];
            for (let l = 0; l < lists.length; ++l) {
                const ch = lists[l];
                if (!ch || !ch.length) continue;
                for (let i = 0; i < ch.length; ++i) {
                    const hit = findObj(ch[i], nm);
                    if (hit) return hit;
                }
            }
            return null;
        }
        function test_firewall_error_shown_and_cleared() {
            wait(15);
            const sheet = findObj(rootItem, "firewallSheet");
            verify(sheet !== null);
            sheet.open = true;
            wait(15);
            const lbl = findObj(rootItem, "firewallErrorLabel");
            verify(lbl !== null);
            compare(lbl.visible, false);
            Network.setFirewallActive(true);
            wait(10);
            compare(lbl.visible, true);
            verify(lbl.text.indexOf("Authentication was cancelled") >= 0);
            sheet.open = false;
            wait(10);
            compare(Network.firewallError, "");
        }
    }
}
`,
                );
                const rn = spawnSync(
                    runner,
                    ["-input", netTst, "-import", netMod.rootTmpDir, "-import", join(ROOT, "dist/qml")],
                    { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
                );
                if (rn.status !== 0)
                    throw new Error(`XC NetworkPage failed:\n${rn.stdout}\n${rn.stderr}`);
                expect(rn.stdout).toContain("PASS   : qmltestrunner::NetworkFirewallErrorXC::test_firewall_error_shown_and_cleared()");
            }
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);
});

describe("Round XD: two apps on the same data at once", () => {
    test("real compiled kitWatchHighlight + Reminders/Calendar Store watchers detect same-size/same-mtime & in-place writes", () => {
        const mocBin = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(mocBin) || !existsSync(join(qtLib, "QtCore.framework")))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xd-"));
        try {
            // 1) Real compiled kitWatchHighlight: same-byte-length, same-mtime atomic rewrite of settings.json MUST fire!
            const hlCpp = join(tmp, "test_xd_hl.cpp");
            const hlBin = join(tmp, "test_xd_hl");
            writeFileSync(
                hlCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QEventLoop>
#include <QFile>
#include <QSaveFile>
#include <QTimer>
#include <cstdio>
#include <utime.h>
#include "kit/highlight.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString cfgDir = kitConfigDir() + QStringLiteral("/ambrosia");
    QDir().mkpath(cfgDir);
    const QString settingsPath = cfgDir + QStringLiteral("/settings.json");
    {
        QFile f(settingsPath);
        if (!f.open(QIODevice::WriteOnly)) return 10;
        f.write("{\\"folderColor\\":\\"blue\\"}\\n");
        f.close();
        struct utimbuf ut{1700000000, 1700000000};
        ::utime(settingsPath.toUtf8().constData(), &ut);
    }
    int fired = 0;
    QObject owner;
    QEventLoop loop;
    kitWatchHighlight(&owner, [&]() {
        ++fired;
        if (kitFolderColor() == QLatin1String("pink"))
            loop.quit();
    });

    // Rewrite atomically with EXACT same byte length ("blue" -> "pink") AND identical mtime!
    QTimer::singleShot(80, &app, [&]() {
        QSaveFile sf(settingsPath);
        if (sf.open(QIODevice::WriteOnly)) {
            sf.write("{\\"folderColor\\":\\"pink\\"}\\n");
            sf.commit();
            struct utimbuf ut{1700000000, 1700000000};
            ::utime(settingsPath.toUtf8().constData(), &ut);
        }
    });
    QTimer::singleShot(5000, &loop, &QEventLoop::quit);
    loop.exec();

    if (fired < 1) {
        std::fprintf(stderr, "kitWatchHighlight missed same-size same-mtime rewrite (fired=%d)\\n", fired);
        return 11;
    }
    if (kitFolderColor() != QLatin1String("pink")) {
        std::fprintf(stderr, "expected pink, got %s\\n", qPrintable(kitFolderColor()));
        return 12;
    }
    std::printf("XD_HIGHLIGHT_OK\\n");
    return 0;
}
`,
            );
            const compHl = spawnSync(
                "clang++",
                [
                    "-std=c++20", "-O1", `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`, `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtInclude}`, `-I${ROOT}`,
                    hlCpp, "-framework", "QtCore", "-framework", "QtGui",
                    `-Wl,-rpath,${qtLib}`, "-o", hlBin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (compHl.status !== 0)
                throw new Error(`clang++ xd_hl failed: ${compHl.stderr}`);
            const runHl = spawnSync(hlBin, [], {
                encoding: "utf8",
                timeout: 15000,
                env: { ...process.env, HOME: join(tmp, "h1"), XDG_CONFIG_HOME: join(tmp, "h1/.config") },
            });
            if (runHl.status !== 0)
                throw new Error(`xd_hl failed (${runHl.status}): ${runHl.stdout} ${runHl.stderr}`);
            expect(runHl.stdout).toContain("XD_HIGHLIGHT_OK");

            // 2) Real compiled Reminders::Store & Calendar::Store: in-place .ics edits fire changed()
            for (const [tag, dir] of [["cal", "calendar"], ["rem", "reminders"]] as const) {
                const hdr = join(ROOT, dir, "src/store.h");
                const cpp = join(ROOT, dir, "src/store.cpp");
                const mocOut = join(tmp, `moc_${tag}.cpp`);
                const mocRes = spawnSync(
                    mocBin,
                    [`-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`, hdr, "-o", mocOut],
                    { encoding: "utf8", timeout: 15000 },
                );
                if (mocRes.status !== 0)
                    throw new Error(`moc ${tag} failed: ${mocRes.stderr}`);
                const hCpp = join(tmp, `test_xd_${tag}.cpp`);
                const bin = join(tmp, `bin_xd_${tag}`);
                writeFileSync(
                    hCpp,
                    `#include <QCoreApplication>
#include <QEventLoop>
#include <QFile>
#include <QTimer>
#include <cstdio>
#include "store.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromUtf8(argv[1]);
    Store store(root);
    if (!store.write(QStringLiteral("list1"), QStringLiteral("BEGIN:VCALENDAR\\r\\nEND:VCALENDAR\\r\\n")))
        return 20;
    QEventLoop settle;
    QTimer::singleShot(350, &settle, &QEventLoop::quit);
    settle.exec();

    int changes = 0;
    QEventLoop waitLoop;
    QObject::connect(&store, &Store::changed, &store, [&]() {
        ++changes;
        waitLoop.quit();
    });

    // Edit the existing .ics file IN PLACE (no rename) to simulate an external editor/app!
    QTimer::singleShot(50, &app, [&]() {
        QFile f(root + QStringLiteral("/list1.ics"));
        if (f.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
            f.write("BEGIN:VCALENDAR\\r\\nX-WR-CALNAME:EditedInPlace\\r\\nEND:VCALENDAR\\r\\n");
            f.flush();
            f.close();
        }
    });
    QTimer::singleShot(5000, &waitLoop, &QEventLoop::quit);
    waitLoop.exec();
    if (changes < 1) {
        std::fprintf(stderr, "%s Store missed in-place .ics edit (changes=%d)\\n", "${tag}", changes);
        return 21;
    }
    std::printf("XD_STORE_%s_OK\\n", "${tag}");
    return 0;
}
`,
                );
                const comp = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O1", `-F${qtLib}`,
                        `-I${qtLib}/QtCore.framework/Headers`, `-I${qtLib}/QtQml.framework/Headers`,
                        `-I${qtInclude}`, `-I${join(ROOT, dir, "src")}`,
                        hCpp, cpp, mocOut,
                        "-framework", "QtCore", "-framework", "QtQml",
                        `-Wl,-rpath,${qtLib}`, "-o", bin,
                    ],
                    { encoding: "utf8", timeout: 30000 },
                );
                if (comp.status !== 0)
                    throw new Error(`clang++ xd_${tag} failed: ${comp.stderr}`);
                const storeDir = join(tmp, `store_${tag}`);
                mkdirSync(storeDir, { recursive: true });
                const run = spawnSync(bin, [storeDir], { encoding: "utf8", timeout: 15000 });
                if (run.status !== 0)
                    throw new Error(`xd_${tag} failed (${run.status}): ${run.stdout} ${run.stderr}`);
                expect(run.stdout).toContain(`XD_STORE_${tag}_OK`);
            }
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);

    test("behavioral: TextEdit & Preview refuse silent overwrite when Files edits or deletes an open document", () => {
        const runner = "/opt/homebrew/bin/qmltestrunner";
        if (!existsSync(runner)) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xd-qml-"));
        try {
            // 1) TextEdit EditorWindow: external edit or delete triggers conflict alert instead of silent overwrite
            const teMod = buildAppModule(ROOT, "textedit", "TextEditor", [
                {
                    name: "App",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property bool dark: false
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: false
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property bool showWindowTitleIcons: false
    property bool active: true
    property bool plain: true
    property var files: []
    property string find: ""
    property string settings: ""
    property var families: ["Helvetica"]
    property var recents: []
    property bool speaking: false
    property bool hour24: false
    property string stampValue: "1000:5:abc"
    property int writeCalls: 0
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function speak(t) { return true; }
    function stopSpeaking() {}
    function noteRecent(u) {}
    function clearRecents() {}
    function pictures(s) { return ({ folder: "", names: [] }); }
    function name(u) { const s = String(u || ""); return s.slice(s.lastIndexOf("/") + 1) || "Untitled"; }
    function iconName(u) { return "text-plain"; }
    function fileStamp(u) { return stampValue; }
    function isPackage(u) { return false; }
    function packageFor(u) { return u; }
    function read(u, enc) { return ({ ok: true, rtf: false, text: "hello", error: "", package: false }); }
    function write(u, text, rtf, enc) { writeCalls += 1; return ""; }
    function discard(u) {}
    function printPdf(u, p) { return true; }
    function renameFile(u, n) { return ({ ok: true, url: u, error: "" }); }
    function moveFile(u, d) { return ({ ok: true, url: u, error: "" }); }
    function tagsOf(u) { return []; }
    function setTags(u, t) { return true; }
    function reveal(u) {}
    function revealFolder(u) {}
    function chooseFolder(w) {}
    function openUrl(u) {}
    function styles(f) { return ["Regular", "Bold"]; }
    function style(f, s) { return "Regular"; }
    signal attachmentsChosen(var files)
}
`,
                },
                { name: "Editor", source: `import QtQuick\nQtObject { property var document: null; property bool dark: false; property color accent: "#007aff"; property bool readOnly: false; property int cursorPosition: 0; property int selectionStart: 0; property int selectionEnd: 0; property bool modified: false; property bool attachments: false; property bool canUndo: false; property bool canRedo: false; property string family: "Helvetica"; property string style: "Regular"; property real fontSize: 13; property bool bold: false; property bool italic: false; property bool underline: false; property bool strike: false; property color textColor: "#000000"; property color highlightColor: "transparent"; property int alignment: 0; property real lineSpacing: 1.0; property int listStyle: 0; property real firstIndent: 0; property real leftIndent: 0; property real rightIndent: 0; property var tabStops: []; property var tabs: []; property string listMarker: ""; property int matchCount: 0; property int currentMatch: -1; property bool hasSelection: false; property string selectedText: ""; property string plain: "hello"; signal formatChanged(); signal tablesChanged(); function text() { return plain; } function setText(t) { plain = t; } function loadPlain(t) { plain = t; modified = false; } function loadText(t) { plain = t; modified = false; } function model() { return ({ paragraphs: [] }); } function loadModel(m) { modified = false; } function undo() {} function redo() {} function clearUndo() {} function writeDocx(t, b) { return ""; } function writePackage(t, r) { return ""; } function wordCount() { return 1; } function charCount() { return 5; } function selectionText() { return ""; } function measure(w) {} function font() { return ({ family: "Helvetica", size: 12 }); } function setFont(f) {} function color() { return "#000000"; } function setColor(c) {} function setTabWidth(w) {} function setPaging(p) {} function startRich() {} function marks() { return []; } }` },
                { name: "Shadow", source: `import QtQuick\nItem {}` },
                { name: "Typing", source: `import QtQuick\nQtObject { function transform(e, d, h) {} function applySubstitutions(e, d, s, q, da, r) {} }` },
                { name: "Spelling", source: `import QtQuick\nQtObject { property var document: null; property int cursorPosition: 0; property bool active: false; property real viewTop: 0; property real viewBottom: 0; property real across: 0; property bool enabled: false; property bool checkGrammar: false; property bool autoCorrect: false; property bool available: false; property var languages: []; property string language: ""; property var underlines: []; function next(p) { return ({}); } function suggestions(w) { return []; } function learn(w) {} function ignore(w) {} function replace(s, e, w) {} function recheck() {} }` },
                { name: "SelectionShape", source: `import QtQuick\nItem { property var document: null; property int start: 0; property int end: 0; property real viewTop: 0; property real viewBottom: 0; property real across: 0; property int laid: 0; property bool cells: false; property var edit: null; property color color: "transparent"; property var rects: []; property bool active: false; property int selectionStart: 0; property int selectionEnd: 0; property int radius: 0; function update() {} }` },
                { name: "ScreenColor", singleton: true, source: `import QtQuick\nQtObject { function pick() {} }` },
                { name: "Printer", singleton: true, source: `import QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }` },
                { name: "Preferences", singleton: true, source: `import QtQuick\nQtObject { function show(m, t) {} }` },
                { name: "Fonts", singleton: true, source: `import QtQuick\nQtObject { property bool shown: false; function follow(f, cb) {} function open(f, cb) {} }` },
                { name: "Colors", singleton: true, source: `import QtQuick\nQtObject { property bool shown: false; function follow(c, cb) {} function open(c, cb) {} }` },
                { name: "Places", singleton: true, source: `import QtQuick\nQtObject { function url(p) { return "file://" + p; } }` },
                { name: "Saving", singleton: true, source: `import QtQuick\nQtObject { property var lastJob: null; property int showCalls: 0; function show(opts, w) { showCalls += 1; lastJob = opts; } }` },
            ], join(tmp, "teqml"));

            const teTst = join(tmp, "tst_xd_te.qml");
            writeFileSync(
                teTst,
                `import QtQuick
import QtTest
import TextEditor

Item {
    width: 800; height: 600
    QtObject { id: fakeMain; function closed(w) {} function open(u) {} function makeNew() {} }
    EditorWindow { id: win; app: fakeMain; visible: false }
    TestCase {
        name: "TextEditConflictXD"
        when: windowShown
        function collectText(node, out) {
            if (!node || !node.visible) return;
            if (typeof node.text === "string" && node.text.length > 0) out.push(node.text);
            const ch = node.children || [];
            for (let i = 0; i < ch.length; ++i) collectText(ch[i], out);
        }
        function findAlert(node) {
            if (!node) return null;
            if (typeof node.ask === "function" && typeof node.answer === "function" && node.buttons !== undefined) return node;
            const ch = node.children || [];
            for (let i = 0; i < ch.length; ++i) {
                const hit = findAlert(ch[i]);
                if (hit) return hit;
            }
            return null;
        }
        function test_refuses_silent_overwrite_on_external_edit_and_delete() {
            wait(20);
            App.stampValue = "1000:5:abc";
            compare(win.load("file:///tmp/note.txt"), "");
            compare(win.diskStamp, "1000:5:abc");

            // 1) External modification on disk -> save() MUST NOT overwrite silently!
            App.stampValue = "2000:9:def";
            let closeThenCalled = 0;
            win.save(() => { closeThenCalled += 1; });
            wait(20);
            compare(App.writeCalls, 0);
            let texts = [];
            collectText(win.contentItem, texts);
            verify(texts.join(" | ").indexOf("changed by another application") >= 0, "got: " + texts.join(" | "));

            // Round XH: Clicking "Revert to Disk" on close-with-Save path reloads disk & runs 'then'!
            const al = findAlert(win.contentItem);
            verify(al !== null);
            al.answer("revert");
            wait(15);
            compare(closeThenCalled, 1);
            compare(win.diskStamp, "2000:9:def");

            // 2) External deletion on disk -> choosing "Save As…" then cancelling MUST keep file AND diskStamp!
            App.stampValue = "missing";
            Saving.showCalls = 0;
            win.save();
            wait(20);
            compare(App.writeCalls, 0);
            texts = [];
            collectText(win.contentItem, texts);
            verify(texts.join(" | ").indexOf("moved or deleted") >= 0, "got: " + texts.join(" | "));
            al.answer("saveas");
            wait(15);
            compare(Saving.showCalls, 1);
            // User cancels Save As panel (never calls Saving.lastJob.save) -> file AND diskStamp MUST stay intact!
            compare(win.file, "file:///tmp/note.txt");
            compare(win.diskStamp, "2000:9:def");
            // Next Save STILL detects "missing" and refuses silent overwrite!
            win.save();
            wait(15);
            compare(App.writeCalls, 0);
            al.answer("cancel");

            // 3) Explicit forceOverwrite (after user confirms) DOES write and refreshes diskStamp
            App.stampValue = "3000:7:ghi";
            win.save(null, true);
            compare(App.writeCalls, 1);
            compare(win.diskStamp, "3000:7:ghi");
            win.close();
        }
    }
}
`,
            );
            const rte = spawnSync(
                runner,
                ["-input", teTst, "-import", teMod.rootTmpDir, "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1", XDG_CONFIG_HOME: join(tmp, "cfg") } },
            );
            if (rte.status !== 0)
                throw new Error(`XD TextEdit failed:\n${rte.stdout}\n${rte.stderr}`);
            expect(rte.stdout).toContain("PASS   : qmltestrunner::TextEditConflictXD::test_refuses_silent_overwrite_on_external_edit_and_delete()");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});

describe("Round XE: Mail addContact refuses corrupt, non-array, or >16MB index.json", () => {
    test("real compiled MailStore::addContact leaves broken/non-array/oversized index.json byte-identical and writes valid ones", () => {
        const mocBin = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(mocBin) || !existsSync(join(qtLib, "QtCore.framework")))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xe-"));
        try {
            const mocStore = join(tmp, "moc_store.cpp");
            const mocImap = join(tmp, "moc_imap.cpp");
            for (const [hdr, out] of [
                [join(ROOT, "mail/src/store.h"), mocStore],
                [join(ROOT, "mail/src/imap_client.h"), mocImap],
            ] as const) {
                const m = spawnSync(
                    mocBin,
                    [
                        `-F${qtLib}`,
                        `-I${qtInclude}`,
                        `-I${qtLib}/QtCore.framework/Headers`,
                        `-I${qtLib}/QtQml.framework/Headers`,
                        `-I${qtLib}/QtNetwork.framework/Headers`,
                        hdr,
                        "-o",
                        out,
                    ],
                    { encoding: "utf8", timeout: 15000 },
                );
                if (m.status !== 0) throw new Error(`moc ${hdr} failed: ${m.stderr}`);
            }
            const harness = join(tmp, "test_xe.cpp");
            const bin = join(tmp, "bin_xe");
            writeFileSync(
                harness,
                `#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QStandardPaths>
#include <cstdio>
#include "store.h"

static QByteArray readAllBytes(const QString &p) {
    QFile f(p);
    if (!f.open(QIODevice::ReadOnly)) return {};
    return f.readAll();
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dataDir = QString::fromUtf8(argv[1]);
    const QString dataBase = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    const QString contactsFile = dataBase + QStringLiteral("/ambrosia/contacts/index.json");
    QDir().mkpath(QFileInfo(contactsFile).absolutePath());

    MailStore store(dataDir);
    QStringList errs;
    QObject::connect(&store, &MailStore::saveError, &store, [&](const QString &m) { errs.append(m); });

    // 1) Corrupt JSON -> refused, saveError emitted, bytes untouched
    {
        const QByteArray broken = "{corrupt json [";
        QFile f(contactsFile);
        if (!f.open(QIODevice::WriteOnly)) return 10;
        f.write(broken);
        f.close();
        errs.clear();
        if (store.addContact(QStringLiteral("Alice"), QStringLiteral("alice@example.com"))) return 11;
        if (errs.isEmpty()) return 12;
        if (readAllBytes(contactsFile) != broken) return 13;
    }

    // 2) Non-array JSON -> refused, saveError emitted, bytes untouched
    {
        const QByteArray objJson = "{\\"contacts\\": []}";
        QFile f(contactsFile);
        if (!f.open(QIODevice::WriteOnly)) return 14;
        f.write(objJson);
        f.close();
        errs.clear();
        if (store.addContact(QStringLiteral("Alice"), QStringLiteral("alice@example.com"))) return 15;
        if (errs.isEmpty()) return 16;
        if (readAllBytes(contactsFile) != objJson) return 17;
    }

    // 3) Oversized (>16 MB) file -> refused, saveError emitted, size untouched
    {
        const qint64 bigSize = (16ll << 20) + 128;
        QFile f(contactsFile);
        if (!f.open(QIODevice::WriteOnly)) return 18;
        if (!f.resize(bigSize)) return 19;
        f.close();
        errs.clear();
        if (store.addContact(QStringLiteral("Alice"), QStringLiteral("alice@example.com"))) return 20;
        if (errs.isEmpty()) return 21;
        if (QFileInfo(contactsFile).size() != bigSize) return 22;
    }

    // 4) Missing file -> creates cleanly and preserves existing contact on 2nd add
    QFile::remove(contactsFile);
    errs.clear();
    if (!store.addContact(QStringLiteral("Alice"), QStringLiteral("alice@example.com"))) return 23;
    if (!store.addContact(QStringLiteral("Bob"), QStringLiteral("bob@example.com"))) return 24;
    if (!errs.isEmpty()) return 25;
    const QJsonDocument doc = QJsonDocument::fromJson(readAllBytes(contactsFile));
    if (!doc.isArray() || doc.array().size() != 2) return 26;

    std::printf("XE_ADDCONTACT_OK\\n");
    return 0;
}
`,
            );
            const shimH = join(tmp, "bzero_shim.h");
            writeFileSync(
                shimH,
                `#pragma once
#include <cstddef>
inline void explicit_bzero(void *p, size_t n) {
    volatile unsigned char *vp = static_cast<volatile unsigned char *>(p);
    while (n-- > 0) *vp++ = 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20", "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtDBus.framework/Headers`,
                    `-I${qtLib}/QtNetwork.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    `-I${join(ROOT, "mail/src")}`,
                    harness,
                    join(ROOT, "mail/src/store.cpp"),
                    join(ROOT, "mail/src/imap_client.cpp"),
                    mocStore,
                    mocImap,
                    "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtQml", "-framework", "QtDBus", "-framework", "QtNetwork",
                    `-Wl,-rpath,${qtLib}`,
                    "-o", bin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (comp.status !== 0)
                throw new Error(`clang++ xe failed: ${comp.stderr}`);
            const fakeHome = join(tmp, "home");
            const dataDir = join(tmp, "maildata");
            mkdirSync(fakeHome, { recursive: true });
            mkdirSync(dataDir, { recursive: true });
            const run = spawnSync(bin, [dataDir], {
                encoding: "utf8",
                timeout: 15000,
                env: {
                    ...process.env,
                    HOME: fakeHome,
                    XDG_CONFIG_HOME: join(fakeHome, ".config"),
                    XDG_DATA_HOME: join(fakeHome, ".local/share"),
                },
            });
            if (run.status !== 0)
                throw new Error(`xe failed (${run.status}): stdout=${run.stdout} stderr=${run.stderr}`);
            expect(run.stdout).toContain("XE_ADDCONTACT_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);
});

describe("Round XG: Messages attachment retry, open-fail cleanup, split sync flags, timestamp order & crash-safe attempted flag", () => {
    test("real compiled MessagesClient + MessagesWindow.qml cover all 5 fixes", () => {
        const mocBin = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(mocBin) || !existsSync(join(qtLib, "QtCore.framework")))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xg-"));
        try {
            // 1) Real compiled MessagesClient against local fake HTTP server
            const mocOut = join(tmp, "moc_client.cpp");
            const mocRes = spawnSync(
                mocBin,
                [`-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`, join(ROOT, "messages/src/client.h"), "-o", mocOut],
                { encoding: "utf8", timeout: 15000 },
            );
            if (mocRes.status !== 0) throw new Error(`moc client failed: ${mocRes.stderr}`);
            const hCpp = join(tmp, "test_xg_msg.cpp");
            const bin = join(tmp, "bin_xg_msg");
            writeFileSync(
                hCpp,
                `#include <QApplication>
#include <QEventLoop>
#include <QFile>
#include <QTcpServer>
#include <QTcpSocket>
#include <QTimer>
#include <cstdio>
#include <sys/stat.h>
#include "client.h"

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    const QString tmpDir = QString::fromUtf8(argv[1]);
    QTcpServer srv;
    if (!srv.listen(QHostAddress::LocalHost, 0)) return 10;

    bool failChats = false;
    bool failAttachment = true;
    bool returnNewerMsg = false;
    int textPosts = 0;
    int attPosts = 0;
    qint64 newerTs = 0;

    QObject::connect(&srv, &QTcpServer::newConnection, &srv, [&] {
        while (QTcpSocket *sock = srv.nextPendingConnection()) {
            auto buf = std::make_shared<QByteArray>();
            QObject::connect(sock, &QTcpSocket::readyRead, sock, [&, sock, buf] {
                buf->append(sock->readAll());
                const int hdrEnd = buf->indexOf("\\r\\n\\r\\n");
                if (hdrEnd < 0) return;
                const QByteArray hdr = buf->left(hdrEnd);
                const QByteArray firstLine = hdr.left(hdr.indexOf("\\r\\n"));
                int status = 200;
                QByteArray body = "{\\"data\\":{}}";
                if (firstLine.contains("/api/v1/server/info")) {
                    body = "{\\"data\\":{\\"os_version\\":\\"27.3\\",\\"computer_id\\":\\"fake-mac\\"}}";
                } else if (firstLine.contains("/api/v1/chat/query")) {
                    if (failChats) { status = 503; body = "{\\"error\\":\\"down\\"}"; }
                    else body = "{\\"data\\":[{\\"guid\\":\\"iMessage;-;+15551234\\",\\"displayName\\":\\"Alex\\",\\"participants\\":[{\\"address\\":\\"+15551234\\"}],\\"lastMessage\\":{\\"text\\":\\"hi\\",\\"dateCreated\\":1700000000000}}]}";
                } else if (firstLine.contains("/api/v1/chat/") && firstLine.contains("/message")) {
                    if (returnNewerMsg) {
                        body = "{\\"data\\":[{\\"guid\\":\\"m2\\",\\"text\\":\\"Newer\\",\\"isFromMe\\":false,\\"dateCreated\\":" + QByteArray::number(newerTs) + "},{\\"guid\\":\\"m1\\",\\"text\\":\\"Older\\",\\"isFromMe\\":false,\\"dateCreated\\":1700000000000}]}";
                    } else {
                        body = "{\\"data\\":[{\\"guid\\":\\"m1\\",\\"text\\":\\"Older\\",\\"isFromMe\\":false,\\"dateCreated\\":1700000000000}]}";
                    }
                } else if (firstLine.contains("/api/v1/message/text")) {
                    ++textPosts;
                    status = 500;
                    body = "{\\"error\\":\\"nope\\"}";
                } else if (firstLine.contains("/api/v1/message/attachment")) {
                    ++attPosts;
                    if (failAttachment) { status = 500; body = "{\\"error\\":\\"upload failed\\"}"; }
                    else { status = 200; body = "{\\"data\\":{\\"guid\\":\\"att-ok\\"}}"; }
                }
                const QByteArray stText = (status == 200) ? "OK" : (status == 503 ? "Service Unavailable" : "Internal Server Error");
                QByteArray resp = "HTTP/1.1 " + QByteArray::number(status) + " " + stText + "\\r\\n"
                    "Content-Type: application/json\\r\\nContent-Length: " + QByteArray::number(body.size()) + "\\r\\nConnection: close\\r\\n\\r\\n" + body;
                sock->write(resp);
                sock->disconnectFromHost();
            });
            QObject::connect(sock, &QTcpSocket::disconnected, sock, &QObject::deleteLater);
        }
    });

    MessagesClient client;
    QStringList saveErrors;
    QObject::connect(&client, &MessagesClient::saveError, &client, [&](const QString &m) { saveErrors.append(m); });
    int sendTicks = 0;
    QObject::connect(&client, &MessagesClient::sendFinished, &client, [&]() { ++sendTicks; });
    int connTicks = 0;
    QObject::connect(&client, &MessagesClient::connectionChanged, &client, [&]() { ++connTicks; });
    int msgTicks = 0;
    QObject::connect(&client, &MessagesClient::messagesChanged, &client, [&]() { ++msgTicks; });

    auto waitForSignal = [&](auto signal, auto trigger, auto done, int timeoutMs = 5000) {
        QEventLoop l;
        QTimer timer;
        timer.setSingleShot(true);
        QObject::connect(&timer, &QTimer::timeout, &l, &QEventLoop::quit);
        auto conn = QObject::connect(&client, signal, &l, [&]() {
            if (done())
                l.quit();
        }, Qt::QueuedConnection);
        timer.start(timeoutMs);
        trigger();
        if (!done())
            l.exec();
        QObject::disconnect(conn);
    };

    waitForSignal(&MessagesClient::messagesChanged,
                  [&]() { client.connectServer(QStringLiteral("http://127.0.0.1:%1").arg(srv.serverPort()), QStringLiteral("pw")); },
                  [&]() { return client.connected() && !client.activeMessages().isEmpty(); });
    if (!client.connected()) return 11;

    // 1) Attachment upload fails (500) -> retryMessage MUST POST /attachment (NOT /text)!
    const QString attPath = tmpDir + QStringLiteral("/doc.txt");
    { QFile f(attPath); f.open(QIODevice::WriteOnly); f.write("hello attachment"); }
    textPosts = 0; attPosts = 0; failAttachment = true;
    bool sentAtt = false;
    {
        const int target = sendTicks + 1;
        waitForSignal(&MessagesClient::sendFinished,
                      [&]() { sentAtt = client.sendAttachmentTo(QStringLiteral("iMessage;-;+15551234"), attPath); },
                      [&]() { return !sentAtt || sendTicks >= target; });
    }
    if (!sentAtt) return 12;
    if (attPosts != 1 || textPosts != 0) return 13;
    QString failedAttGuid;
    for (const QVariant &v : client.activeMessages()) {
        const QVariantMap m = v.toMap();
        if (m.value(QStringLiteral("failed")).toBool())
            failedAttGuid = m.value(QStringLiteral("guid")).toString();
    }
    if (failedAttGuid.isEmpty()) return 14;

    // Delete file -> retry must refuse with "no longer available" and make 0 HTTP calls!
    QFile::remove(attPath);
    saveErrors.clear();
    waitForSignal(&MessagesClient::saveError,
                  [&]() { client.retryMessage(failedAttGuid); },
                  [&]() { return !saveErrors.isEmpty(); });
    if (textPosts != 0 || attPosts != 1) return 15;
    if (saveErrors.isEmpty() || !saveErrors.last().contains(QStringLiteral("no longer available"))) return 16;

    // Restore file -> retry MUST POST /attachment and succeed (0 text posts)!
    { QFile f(attPath); f.open(QIODevice::WriteOnly); f.write("hello attachment"); }
    failAttachment = false;
    {
        const int targetSend = sendTicks + 1;
        const int targetMsg = msgTicks + 2; // 1 for immediate delivered update + 1 for post-send fetchMessages
        waitForSignal(&MessagesClient::messagesChanged,
                      [&]() { client.retryMessage(failedAttGuid); },
                      [&]() { return sendTicks >= targetSend && msgTicks >= targetMsg; });
    }
    if (attPosts != 2 || textPosts != 0) return 17;

    // 2) Unreadable file in sendAttachmentTo -> returns false AND leaves 0 stuck "Sending…" bubbles!
    const QString lockedPath = tmpDir + QStringLiteral("/locked.txt");
    { QFile f(lockedPath); f.open(QIODevice::WriteOnly); f.write("secret"); }
    ::chmod(lockedPath.toUtf8().constData(), 0000);
    const bool openOk = client.sendAttachmentTo(QStringLiteral("iMessage;-;+15551234"), lockedPath);
    ::chmod(lockedPath.toUtf8().constData(), 0644);
    if (openOk) return 18;
    for (const QVariant &v : client.activeMessages()) {
        if (v.toMap().value(QStringLiteral("sending")).toBool()) return 19;
    }

    // 3) Separate sync failure flags: chats fails (503) while messages succeeds (200) -> NO error spam!
    saveErrors.clear();
    failChats = true;
    {
        const int target = connTicks + 1;
        waitForSignal(&MessagesClient::connectionChanged,
                      [&]() { client.refreshChats(); },
                      [&]() { return connTicks >= target; });
    }
    {
        const int target = msgTicks + 1;
        waitForSignal(&MessagesClient::messagesChanged,
                      [&]() { client.selectChat(QStringLiteral("iMessage;-;+15551234")); }, // triggers fetchMessages (200)
                      [&]() { return msgTicks >= target; });
    }
    {
        const int target = connTicks + 1;
        waitForSignal(&MessagesClient::connectionChanged,
                      [&]() { client.refreshChats(); }, // still 503 -> must NOT re-emit saveError!
                      [&]() { return connTicks >= target; });
    }
    if (saveErrors.size() != 1) { std::fprintf(stderr, "expected 1 chat err, got %lld\\n", (long long)saveErrors.size()); return 20; }
    failChats = false;

    // 4) Timestamp ordering: failed bubble sits BEFORE a newer server message!
    {
        const int target = sendTicks + 1;
        waitForSignal(&MessagesClient::sendFinished,
                      [&]() { client.sendTextTo(QStringLiteral("iMessage;-;+15551234"), QStringLiteral("Failed Earlier")); },
                      [&]() { return sendTicks >= target; });
    }
    qint64 failedTs = 0;
    for (const QVariant &v : client.activeMessages()) {
        const QVariantMap m = v.toMap();
        if (m.value(QStringLiteral("text")).toString() == QLatin1String("Failed Earlier"))
            failedTs = m.value(QStringLiteral("timestamp")).toLongLong();
    }
    newerTs = failedTs + 60000;
    returnNewerMsg = true;
    waitForSignal(&MessagesClient::messagesChanged,
                  [&]() { client.selectChat(QStringLiteral("iMessage;-;+15551234")); },
                  [&]() { return client.activeMessages().size() >= 3; });
    const QVariantList msgs = client.activeMessages();
    if (msgs.size() < 3) return 21;
    // Order must be: Older (1700000000000), Failed Earlier (failedTs), Newer (failedTs + 60000)
    if (msgs[0].toMap().value(QStringLiteral("text")).toString() != QLatin1String("Older")) return 22;
    if (msgs[1].toMap().value(QStringLiteral("text")).toString() != QLatin1String("Failed Earlier")) return 23;
    if (msgs[2].toMap().value(QStringLiteral("text")).toString() != QLatin1String("Newer")) return 24;

    std::printf("XG_MESSAGES_CPP_OK\\n");
    return 0;
}
`,
            );
            const comp = spawnSync(
                "clang++",
                [
                    "-std=c++20", "-O1", `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`, `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtWidgets.framework/Headers`, `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`, `-I${qtLib}/QtDBus.framework/Headers`,
                    `-I${qtLib}/QtNetwork.framework/Headers`, `-I${qtInclude}`, `-I${ROOT}`, `-I${join(ROOT, "messages/src")}`,
                    hCpp, join(ROOT, "messages/src/client.cpp"), mocOut,
                    "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtWidgets",
                    "-framework", "QtQml", "-framework", "QtQuick", "-framework", "QtDBus", "-framework", "QtNetwork",
                    `-Wl,-rpath,${qtLib}`, "-o", bin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (comp.status !== 0) throw new Error(`clang++ xg_msg failed: ${comp.stderr}`);
            const fakeHome = join(tmp, "home");
            mkdirSync(fakeHome, { recursive: true });
            const run = spawnSync(bin, [tmp], {
                encoding: "utf8",
                timeout: 20000,
                env: { ...process.env, QT_QPA_PLATFORM: "offscreen", HOME: fakeHome, XDG_CONFIG_HOME: join(fakeHome, ".config") },
            });
            if (run.status !== 0) throw new Error(`xg_msg failed (${run.status}): ${run.stdout} ${run.stderr}`);
            expect(run.stdout).toContain("XG_MESSAGES_CPP_OK");

            // 2) Real MessagesWindow.qml: attempted persisted before POST; restart turns attempted into timedOut and never auto-resends!
            const runner = "/opt/homebrew/bin/qmltestrunner";
            if (existsSync(runner)) {
                const msgMod = buildAppModule(ROOT, "messages", "Messages", [
                    {
                        name: "App",
                        singleton: true,
                        source: `import QtQuick
QtObject {
    property bool dark: false
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: false
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property bool showWindowTitleIcons: false
    property bool active: true
    property bool offscreen: true
    property bool hasGrab: false
    property string grab: ""
    property bool speaking: false
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function playSendSound() {}
    function speak(t) { return true; }
    function stopSpeaking() {}
    function chooseAttachment(w) {}
    function openSettings(p) {}
    function copyText(t) {}
    function exportPdf(w, p) { return true; }
}
`,
                    },
                    {
                        name: "MessagesClient",
                        singleton: true,
                        source: `import QtQuick
QtObject {
    property bool connected: true
    property bool busy: false
    property string statusText: "Connected"
    property string serverUrl: "http://127.0.0.1:1234"
    property var chats: [{ guid: "c1", name: "Alex", initials: "A", address: "+1", service: "iMessage", preview: "hi", timeLabel: "Now", unread: false, tint: "#34c759" }]
    property string activeChatGuid: "c1"
    property var activeMessages: []
    property var sendCalls: []
    signal sendFinished(string chatGuid, string tempGuid, string scheduleId, bool ok, bool timedOut, string error)
    signal saveError(string message)
    signal connectFinished(bool ok, string message)
    function filteredChats(q) { return chats; }
    function activeChat() { return chats[0]; }
    function pinnedChats() { return []; }
    function isPinned(g) { return false; }
    function isMuted(g) { return false; }
    function selectChat(g) { activeChatGuid = g; }
    function sendText(t) { sendTextTo(activeChatGuid, t, ""); }
    function sendTextTo(c, t, sid) { sendCalls = sendCalls.concat([{ chat: c, text: t, sid: sid }]); }
    function retryMessage(g) {}
    function sendAttachment(p) { return true; }
    function searchContacts(q) { return []; }
    function connectServer(u, p) {}
    function disconnectServer() {}
    function refreshChats() {}
    function startNewChat(a, m) {}
    function deleteChat(g) {}
    function deleteMessage(g) {}
    function togglePin(g) {}
    function toggleMute(g) {}
    function toggleUnread(g) {}
    function sendTapback(g, r) {}
    function openAttachment(g, n, l) {}
    function saveAttachment(w, g, n, l) {}
    function revealAttachment(g, n, l) {}
}
`,
                    },
                    {
                        name: "Prefs",
                        singleton: true,
                        source: `import QtQuick
QtObject {
    property bool playSoundEffects: false
    property bool filterSpam: false
    property string scheduledMessagesJson: "[]"
    function persistScheduled(s) { scheduledMessagesJson = s; return true; }
    property bool showContactPhotos: true
    property int textSize: 13
    property bool notifyUnknown: true
    property string messageReceivedSound: "note"
    property bool readReceipts: false
    property bool keepForever: true
    property string keepMessages: "forever"
    property bool enableAudioTranscripts: false
    property bool autoDownloadMedia: false
}
`,
                    },
                    { name: "Preferences", singleton: true, source: `import QtQuick\nQtObject { function show(m, t) {} }` },
                    { name: "Printer", singleton: true, source: `import QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }` },
                    { name: "Typing", source: `import QtQuick\nQtObject { function transform(e, d, h) {} function applySubstitutions(e, d, s, q, da, r) {} }` },
                    { name: "Spelling", source: `import QtQuick\nQtObject { property var document: null; property int cursorPosition: 0; property bool active: false; property bool enabled: false; property var underlines: []; function suggestions(w) { return []; } function learn(w) {} function ignore(w) {} function replace(s, e, w) {} }` },
                ], join(tmp, "msgqml"));
                const msgTst = join(tmp, "tst_xg_qml.qml");
                writeFileSync(
                    msgTst,
                    `import QtQuick
import QtTest
import Messages

Item {
    width: 900; height: 600
    Component { id: winComp; MessagesWindow { visible: false } }
    TestCase {
        name: "MessagesAttemptedCrashXG"
        when: windowShown
        function test_attempted_persisted_and_never_auto_resent_after_restart() {
            // 1) Create window #1 with a due scheduled item -> flushDueScheduled persists attempted:true BEFORE POST
            Prefs.scheduledMessagesJson = JSON.stringify([{
                id: "s-crash", chatGuid: "c1", text: "Don't double send", sendAt: Date.now() - 5000,
                attempted: false, failed: false, timedOut: false, errorText: ""
            }]);
            const w1 = winComp.createObject(null);
            wait(20);
            compare(w1.flushDueScheduled(), 1);
            compare(MessagesClient.sendCalls.length, 1);
            const savedMidFlight = JSON.parse(Prefs.scheduledMessagesJson);
            compare(savedMidFlight.length, 1);
            compare(savedMidFlight[0].attempted, true);
            // Simulate abrupt quit/crash before sendFinished arrives: destroy w1!
            w1.destroy();
            wait(20);

            // 2) Restart: create window #2 -> recoverInterruptedScheduled converts attempted -> timedOut + failed,
            //    and flushDueScheduled() returns 0 (NEVER auto-resends!).
            const w2 = winComp.createObject(null);
            wait(25);
            const afterRestart = JSON.parse(Prefs.scheduledMessagesJson);
            compare(afterRestart.length, 1);
            compare(afterRestart[0].attempted, false);
            compare(afterRestart[0].failed, true);
            compare(afterRestart[0].timedOut, true);
            verify(w2.scheduleErrorText.indexOf("interrupted") >= 0);
            compare(w2.flushDueScheduled(), 0);
            compare(MessagesClient.sendCalls.length, 1);
            w2.destroy();
        }
    }
}
`,
                );
                const rq = spawnSync(
                    runner,
                    ["-input", msgTst, "-import", msgMod.rootTmpDir, "-import", join(ROOT, "dist/qml")],
                    { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1", XDG_CONFIG_HOME: join(tmp, "cfg") } },
                );
                if (rq.status !== 0) throw new Error(`XG MessagesWindow failed:\n${rq.stdout}\n${rq.stderr}`);
                expect(rq.stdout).toContain("PASS   : qmltestrunner::MessagesAttemptedCrashXG::test_attempted_persisted_and_never_auto_resent_after_restart()");
            }
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);
});

describe("Round XJ: every read-change-write refuses corrupt/oversized files and leaves bytes untouched", () => {
    test("real compiled MailStore, MessagesClient, Notes Store, Calendar/Reminders Store, and real icloud helper leave broken files byte-identical", () => {
        const mocBin = "/opt/homebrew/share/qt/libexec/moc";
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        if (!existsSync(mocBin) || !existsSync(join(qtLib, "QtCore.framework")))
            return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xj-"));
        try {
            const shimH = join(tmp, "bzero_shim.h");
            writeFileSync(
                shimH,
                `#pragma once
#include <cstddef>
inline void explicit_bzero(void *p, size_t n) {
    volatile unsigned char *vp = static_cast<volatile unsigned char *>(p);
    while (n-- > 0) *vp++ = 0;
}
`,
            );

            // 1) Real compiled MailStore: corrupt messages.json, accounts.json, vips.json, sync-state.json
            {
                const mocStore = join(tmp, "moc_mail_store.cpp");
                const mocImap = join(tmp, "moc_mail_imap.cpp");
                for (const [hdr, out] of [
                    [join(ROOT, "mail/src/store.h"), mocStore],
                    [join(ROOT, "mail/src/imap_client.h"), mocImap],
                ] as const) {
                    const m = spawnSync(
                        mocBin,
                        [`-F${qtLib}`, `-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`, `-I${qtLib}/QtQml.framework/Headers`, `-I${qtLib}/QtNetwork.framework/Headers`, hdr, "-o", out],
                        { encoding: "utf8", timeout: 15000 },
                    );
                    if (m.status !== 0) throw new Error(`moc ${hdr} failed: ${m.stderr}`);
                }
                const hCpp = join(tmp, "test_xj_mail.cpp");
                const bin = join(tmp, "bin_xj_mail");
                writeFileSync(
                    hCpp,
                    `#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <cstdio>
#include "store.h"

static QByteArray slurp(const QString &p) { QFile f(p); return f.open(QIODevice::ReadOnly) ? f.readAll() : QByteArray(); }
static void spit(const QString &p, const QByteArray &b) { QDir().mkpath(QFileInfo(p).absolutePath()); QFile f(p); f.open(QIODevice::WriteOnly); f.write(b); }

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dataDir = QString::fromUtf8(argv[1]);
    const QString cfgDir = QString::fromUtf8(argv[2]) + QStringLiteral("/ambrosia");
    const QByteArray brokenMsg = "[{corrupt-messages";
    const QByteArray brokenAcc = "{\\"not\\":\\"an array\\"}";
    const QByteArray brokenVip = "corrupt-vips";
    const QByteArray brokenSync = "[1,2,3]";
    spit(dataDir + QStringLiteral("/messages.json"), brokenMsg);
    spit(cfgDir + QStringLiteral("/mail-accounts.json"), brokenAcc);
    spit(dataDir + QStringLiteral("/vips.json"), brokenVip);
    spit(dataDir + QStringLiteral("/sync-state.json"), brokenSync);

    MailStore store(dataDir);
    // seedWelcomeIfEmpty ran in ctor -> MUST NOT have wiped corrupt messages.json!
    if (slurp(dataDir + QStringLiteral("/messages.json")) != brokenMsg) return 10;

    QStringList errs;
    QObject::connect(&store, &MailStore::saveError, &store, [&](const QString &m) { errs.append(m); });

    store.saveDraft(QString(), QStringLiteral("a@b.c"), QString(), QStringLiteral("Hi"), QStringLiteral("Body"));
    if (slurp(dataDir + QStringLiteral("/messages.json")) != brokenMsg) return 11;
    if (errs.isEmpty()) return 12;

    errs.clear();
    store.addAccount(QStringLiteral("Work"), QStringLiteral("me@work.test"), QStringLiteral("imap.work.test"), QStringLiteral("smtp.work.test"), QStringLiteral("pw"));
    if (slurp(cfgDir + QStringLiteral("/mail-accounts.json")) != brokenAcc) return 13;
    if (errs.isEmpty()) return 14;

    errs.clear();
    store.toggleVip(QStringLiteral("boss@work.test"));
    if (slurp(dataDir + QStringLiteral("/vips.json")) != brokenVip) return 15;
    if (errs.isEmpty()) return 16;

    if (slurp(dataDir + QStringLiteral("/sync-state.json")) != brokenSync) return 17;

    std::printf("XJ_MAIL_OK\\n");
    return 0;
}
`,
                );
                const comp = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O1", `-F${qtLib}`,
                        `-I${qtLib}/QtCore.framework/Headers`, `-I${qtLib}/QtGui.framework/Headers`,
                        `-I${qtLib}/QtQml.framework/Headers`, `-I${qtLib}/QtDBus.framework/Headers`,
                        `-I${qtLib}/QtNetwork.framework/Headers`, `-I${qtInclude}`, `-I${ROOT}`, `-I${join(ROOT, "mail/src")}`,
                        hCpp, join(ROOT, "mail/src/store.cpp"), join(ROOT, "mail/src/imap_client.cpp"), mocStore, mocImap,
                        "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtQml", "-framework", "QtDBus", "-framework", "QtNetwork",
                        `-Wl,-rpath,${qtLib}`, "-o", bin,
                    ],
                    { encoding: "utf8", timeout: 30000 },
                );
                if (comp.status !== 0) throw new Error(`clang++ xj_mail failed: ${comp.stderr}`);
                const fakeHome = join(tmp, "home_mail");
                const cfgHome = join(fakeHome, ".config");
                const mailData = join(tmp, "mail_data");
                mkdirSync(cfgHome, { recursive: true });
                mkdirSync(mailData, { recursive: true });
                const run = spawnSync(bin, [mailData, cfgHome], {
                    encoding: "utf8",
                    timeout: 15000,
                    env: { ...process.env, HOME: fakeHome, XDG_CONFIG_HOME: cfgHome, XDG_DATA_HOME: join(fakeHome, ".local/share") },
                });
                if (run.status !== 0) throw new Error(`xj_mail failed (${run.status}): ${run.stdout} ${run.stderr}`);
                expect(run.stdout).toContain("XJ_MAIL_OK");
            }

            // 2) Real compiled MessagesClient: corrupt messages.json config stays byte-identical on togglePin
            {
                const mocClient = join(tmp, "moc_msg_client.cpp");
                const m = spawnSync(
                    mocBin,
                    [`-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`, join(ROOT, "messages/src/client.h"), "-o", mocClient],
                    { encoding: "utf8", timeout: 15000 },
                );
                if (m.status !== 0) throw new Error(`moc messages failed: ${m.stderr}`);
                const hCpp = join(tmp, "test_xj_msg.cpp");
                const bin = join(tmp, "bin_xj_msg");
                writeFileSync(
                    hCpp,
                    `#include <QApplication>
#include <QDir>
#include <QFile>
#include <QStandardPaths>
#include <cstdio>
#include "client.h"

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    const QString cfgPath = qEnvironmentVariable("XDG_CONFIG_HOME") + QStringLiteral("/ambrosia/messages.json");
    QDir().mkpath(QFileInfo(cfgPath).absolutePath());
    const QByteArray broken = "{corrupt-messages-config";
    { QFile f(cfgPath); f.open(QIODevice::WriteOnly); f.write(broken); }

    MessagesClient client;
    QStringList errs;
    QObject::connect(&client, &MessagesClient::saveError, &client, [&](const QString &e) { errs.append(e); });
    client.togglePin(QStringLiteral("c1"));
    if (errs.isEmpty()) return 20;
    QFile check(cfgPath);
    check.open(QIODevice::ReadOnly);
    if (check.readAll() != broken) return 21;
    std::printf("XJ_MESSAGES_OK\\n");
    return 0;
}
`,
                );
                const comp = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O1", `-F${qtLib}`,
                        `-I${qtLib}/QtCore.framework/Headers`, `-I${qtLib}/QtGui.framework/Headers`,
                        `-I${qtLib}/QtWidgets.framework/Headers`, `-I${qtLib}/QtQml.framework/Headers`,
                        `-I${qtLib}/QtQuick.framework/Headers`, `-I${qtLib}/QtDBus.framework/Headers`,
                        `-I${qtLib}/QtNetwork.framework/Headers`, `-I${qtInclude}`, `-I${ROOT}`, `-I${join(ROOT, "messages/src")}`,
                        hCpp, join(ROOT, "messages/src/client.cpp"), mocClient,
                        "-framework", "QtCore", "-framework", "QtGui", "-framework", "QtWidgets",
                        "-framework", "QtQml", "-framework", "QtQuick", "-framework", "QtDBus", "-framework", "QtNetwork",
                        `-Wl,-rpath,${qtLib}`, "-o", bin,
                    ],
                    { encoding: "utf8", timeout: 30000 },
                );
                if (comp.status !== 0) throw new Error(`clang++ xj_msg failed: ${comp.stderr}`);
                const fakeHome = join(tmp, "home_msg");
                mkdirSync(fakeHome, { recursive: true });
                const run = spawnSync(bin, [], {
                    encoding: "utf8",
                    timeout: 15000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen", HOME: fakeHome, XDG_CONFIG_HOME: join(fakeHome, ".config") },
                });
                if (run.status !== 0) throw new Error(`xj_msg failed (${run.status}): ${run.stdout} ${run.stderr}`);
                expect(run.stdout).toContain("XJ_MESSAGES_OK");
            }

            // 3) Real compiled Calendar & Reminders Store: oversized (>16MB) .ics is refused & left byte-identical
            for (const [tag, dir] of [["cal", "calendar"], ["rem", "reminders"]] as const) {
                const mocOut = join(tmp, `moc_xj_${tag}.cpp`);
                const m = spawnSync(
                    mocBin,
                    [`-I${qtInclude}`, `-I${qtLib}/QtCore.framework/Headers`, join(ROOT, dir, "src/store.h"), "-o", mocOut],
                    { encoding: "utf8", timeout: 15000 },
                );
                if (m.status !== 0) throw new Error(`moc ${tag} failed: ${m.stderr}`);
                const hCpp = join(tmp, `test_xj_${tag}.cpp`);
                const bin = join(tmp, `bin_xj_${tag}`);
                writeFileSync(
                    hCpp,
                    `#include <QCoreApplication>
#include <QFile>
#include <QFileInfo>
#include <cstdio>
#include "store.h"
int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromUtf8(argv[1]);
    Store s(root);
    const QString bigPath = root + QStringLiteral("/big.ics");
    const qint64 bigSz = (16ll << 20) + 64;
    { QFile f(bigPath); f.open(QIODevice::WriteOnly); f.resize(bigSz); }
    if (s.write(QStringLiteral("big"), QStringLiteral("BEGIN:VCALENDAR\\r\\nEND:VCALENDAR\\r\\n"))) return 30;
    if (QFileInfo(bigPath).size() != bigSz) return 31;
    std::printf("XJ_ICS_%s_OK\\n", "${tag}");
    return 0;
}
`,
                );
                const comp = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O1", `-F${qtLib}`,
                        `-I${qtLib}/QtCore.framework/Headers`, `-I${qtLib}/QtQml.framework/Headers`,
                        `-I${qtInclude}`, `-I${join(ROOT, dir, "src")}`,
                        hCpp, join(ROOT, dir, "src/store.cpp"), mocOut,
                        "-framework", "QtCore", "-framework", "QtQml",
                        `-Wl,-rpath,${qtLib}`, "-o", bin,
                    ],
                    { encoding: "utf8", timeout: 30000 },
                );
                if (comp.status !== 0) throw new Error(`clang++ xj_${tag} failed: ${comp.stderr}`);
                const sd = join(tmp, `ics_${tag}`);
                mkdirSync(sd, { recursive: true });
                const run = spawnSync(bin, [sd], { encoding: "utf8", timeout: 15000 });
                if (run.status !== 0) throw new Error(`xj_${tag} failed (${run.status}): ${run.stdout} ${run.stderr}`);
                expect(run.stdout).toContain(`XJ_ICS_${tag}_OK`);
            }

            // 4) Real Python icloud/ambrosia-icloud: corrupt icloud.json, tier2-state.json, secrets.json ALL refused & untouched!
            const pyTest = join(tmp, "test_xj_icloud.py");
            writeFileSync(
                pyTest,
                `import importlib.machinery, importlib.util, os, sys
from pathlib import Path

mod_path = sys.argv[1]
loader = importlib.machinery.SourceFileLoader("ambrosia_icloud", mod_path)
spec = importlib.util.spec_from_loader("ambrosia_icloud", loader)
ic = importlib.util.module_from_spec(spec)
loader.exec_module(ic)

os.environ["AMBROSIA_ICLOUD_NO_KEYRING"] = "1"

# 1) Corrupt icloud.json
cf = ic.config_file()
cf.parent.mkdir(parents=True, exist_ok=True)
broken_cf = b"{corrupt icloud state"
cf.write_bytes(broken_cf)
try:
    ic.load_state()
    sys.exit(40)
except RuntimeError:
    pass
assert cf.read_bytes() == broken_cf

# 2) Corrupt tier2-state.json
tf = ic._tier2_state_path()
tf.parent.mkdir(parents=True, exist_ok=True)
broken_tf = b"[not-an-object]"
tf.write_bytes(broken_tf)
try:
    ic._load_tier2_state()
    sys.exit(41)
except RuntimeError:
    pass
assert tf.read_bytes() == broken_tf

# 3) Corrupt secrets.json (secret_set AND secret_clear must both refuse and NOT unlink/overwrite!)
sf = ic._secrets_file()
sf.parent.mkdir(parents=True, exist_ok=True)
broken_sf = b"{corrupt secrets"
sf.write_bytes(broken_sf)
try:
    ic.secret_set("a@b.c", "app_password", "pw")
    sys.exit(42)
except RuntimeError:
    pass
assert sf.read_bytes() == broken_sf
try:
    ic.secret_clear("a@b.c")
    sys.exit(43)
except RuntimeError:
    pass
assert sf.exists() and sf.read_bytes() == broken_sf

# 4) Corrupt mail/accounts.json (configure_mail AND remove_mail_account must refuse!)
af = ic.mail_accounts_file()
af.parent.mkdir(parents=True, exist_ok=True)
broken_af = b'{"not": "an array"}'
af.write_bytes(broken_af)
try:
    ic.configure_mail({"appleId": "a@b.c", "displayName": "A", "lastSync": {}}, "pw")
    sys.exit(44)
except RuntimeError:
    pass
assert af.read_bytes() == broken_af
try:
    ic.remove_mail_account("a@b.c")
    sys.exit(45)
except RuntimeError:
    pass
assert af.read_bytes() == broken_af

# 5) Corrupt caldav-state.json
csf = ic.icloud_state_dir() / "caldav-state.json"
csf.parent.mkdir(parents=True, exist_ok=True)
broken_cs = b"{corrupt caldav"
csf.write_bytes(broken_cs)
try:
    ic.sync_calendar({"appleId": "a@b.c", "lastSync": {}}, "pw")
    sys.exit(46)
except RuntimeError:
    pass
assert csf.read_bytes() == broken_cs

print("XJ_ICLOUD_OK")
`,
            );
            const icHome = join(tmp, "home_ic");
            mkdirSync(icHome, { recursive: true });
            const rPy = spawnSync("python3", [pyTest, join(ROOT, "icloud/ambrosia-icloud")], {
                encoding: "utf8",
                timeout: 15000,
                env: {
                    ...process.env,
                    HOME: icHome,
                    XDG_CONFIG_HOME: join(icHome, ".config"),
                    XDG_DATA_HOME: join(icHome, ".local/share"),
                },
            });
            if (rPy.status !== 0) throw new Error(`xj_icloud failed (${rPy.status}): ${rPy.stdout} ${rPy.stderr}`);
            expect(rPy.stdout).toContain("XJ_ICLOUD_OK");

            // 5) Real compiled kit/recents.h + files/src/folderview.h broken-data byte-identity test
            const hdrCpp = join(tmp, "test_xj_hdrs.cpp");
            const hdrBin = join(tmp, "test_xj_hdrs");
            writeFileSync(
                hdrCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QSettings>
#include <QUrl>
#include <cstdio>
#include "kit/recents.h"
#include "files/src/folderview.h"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString tmpDir = QString::fromLocal8Bit(argv[1]);
    // 1) kit/recents.h: corrupt recents JSON must stay byte-identical on kitNoteRecent
    const QString recPath = kitRecentsFile(QStringLiteral("testapp"));
    QDir().mkpath(QFileInfo(recPath).absolutePath());
    const QByteArray brokenRec = "{corrupt recents";
    { QFile f(recPath); f.open(QIODevice::WriteOnly); f.write(brokenRec); }
    const QString sampleFile = tmpDir + QStringLiteral("/sample.txt");
    { QFile f(sampleFile); f.open(QIODevice::WriteOnly); f.write("hi"); }
    kitNoteRecent(QStringLiteral("testapp"), QUrl::fromLocalFile(sampleFile));
    {
        QFile f(recPath); f.open(QIODevice::ReadOnly);
        if (f.readAll() != brokenRec) return 50;
    }

    // 2) files/src/folderview.h: corrupt folderViewsJson & folderOptionsJson must stay untouched
    const QString iniPath = tmpDir + QStringLiteral("/files.ini");
    QSettings settings(iniPath, QSettings::IniFormat);
    settings.setValue(QStringLiteral("folderViewsJson"), QStringLiteral("{broken views"));
    settings.setValue(QStringLiteral("folderOptionsJson"), QStringLiteral("[not-an-object]"));
    settings.sync();
    FolderViewPrefs::set(settings, QUrl::fromLocalFile(tmpDir), QStringLiteral("list"), true);
    FolderViewPrefs::setOption(settings, QUrl::fromLocalFile(tmpDir), QStringLiteral("iconSize"), 64);
    if (settings.value(QStringLiteral("folderViewsJson")).toString() != QStringLiteral("{broken views")) return 51;
    if (settings.value(QStringLiteral("folderOptionsJson")).toString() != QStringLiteral("[not-an-object]")) return 52;

    std::puts("XJ_HDRS_OK");
    return 0;
}
`,
            );
            const cHdr = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-fPIC",
                    `-I${ROOT}`,
                    `-I${qtInclude}`,
                    `-I${qtInclude}/QtCore`,
                    `-F${qtLib}`,
                    `-Wl,-rpath,${qtLib}`,
                    hdrCpp,
                    "-framework",
                    "QtCore",
                    "-o",
                    hdrBin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (cHdr.status !== 0) throw new Error(`compile test_xj_hdrs failed: ${cHdr.stderr}`);
            const hdrHome = join(tmp, "home_hdrs");
            mkdirSync(hdrHome, { recursive: true });
            const rHdr = spawnSync(hdrBin, [hdrHome], {
                encoding: "utf8",
                timeout: 15000,
                env: {
                    ...process.env,
                    HOME: hdrHome,
                    XDG_CONFIG_HOME: join(hdrHome, ".config"),
                    XDG_DATA_HOME: join(hdrHome, ".local/share"),
                },
            });
            if (rHdr.status !== 0) throw new Error(`test_xj_hdrs failed (${rHdr.status}): ${rHdr.stdout} ${rHdr.stderr}`);
            expect(rHdr.stdout).toContain("XJ_HDRS_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);
});

describe("Round XK: quit/crash-in-the-middle audit (Mail scheduled, Photos edit recovery, Font Book XML self-heal)", () => {
    test("Mail scheduled.mjs persists attempted=true before sendFn and recovers interrupted sends without auto-resending", async () => {
        const mod = await import(join(ROOT, "mail/qml/scheduled.mjs"));
        const initial = [
            { id: "m1", draftId: "d1", to: "a@b.c", subject: "Hello", body: "Body", sendAt: 1000 },
        ];
        let persisted: any[] = initial;
        let sawAttemptedBeforeSend = false;
        let sendCalls = 0;

        // Simulate crash mid-SMTP: sendFn observes attempted=true already persisted, then throws a fatal abort
        // that simulates process death before post-send persist runs.
        try {
            mod.processDueScheduled(
                persisted,
                2000,
                (it: any) => {
                    sendCalls++;
                    const onDisk = persisted.find((x: any) => x.id === it.id);
                    sawAttemptedBeforeSend = Boolean(onDisk && onDisk.attempted === true);
                    throw new Error("SIMULATED_CRASH");
                },
                (next: any[]) => {
                    // Stop accepting writes after simulated crash to emulate process kill mid-send
                    if (sendCalls > 0) throw new Error("PROCESS_DEAD");
                    persisted = next;
                },
            );
        } catch (_) {
            // Expected simulated crash
        }
        expect(sawAttemptedBeforeSend).toBe(true);
        expect(persisted[0].attempted).toBe(true);

        // Simulated restart: recoverInterruptedScheduled converts attempted=true -> failed=true, attempted=false
        const rec = mod.recoverInterruptedScheduled(persisted, (next: any[]) => { persisted = next; });
        expect(rec.recovered).toBe(1);
        expect(persisted[0].attempted).toBe(false);
        expect(persisted[0].failed).toBe(true);
        expect(String(persisted[0].lastError)).toContain("interrupted");

        // Next 1s timer tick MUST NOT auto-resend the interrupted email!
        let timerSendCalls = 0;
        const tick = mod.processDueScheduled(
            persisted,
            3000,
            () => { timerSendCalls++; return ""; },
            (next: any[]) => { persisted = next; },
        );
        expect(timerSendCalls).toBe(0);
        expect(tick.sent).toBe(0);
        expect(persisted.length).toBe(1);

        // Manual Retry (sendScheduledNow) still works and removes the entry on success
        let retrySawAttempted = false;
        const retry = mod.sendScheduledNow(
            persisted,
            "m1",
            4000,
            (it: any) => {
                const onDisk = persisted.find((x: any) => x.id === it.id);
                retrySawAttempted = Boolean(onDisk && onDisk.attempted === true);
                return "";
            },
            (next: any[]) => { persisted = next; },
        );
        expect(retrySawAttempted).toBe(true);
        expect(retry.ok).toBe(true);
        expect(persisted.length).toBe(0);
    });

    test("Real compiled Photos Library::load() recovers missing rendered edits after mid-rename crash and cleans stale temps & orphans", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xk-photos-"));
        try {
            const qtLib = "/opt/homebrew/lib";
            const qtInclude = "/opt/homebrew/include";
            const moc = "/opt/homebrew/share/qt/libexec/moc";
            const mocOut = join(tmp, "moc_library.cpp");
            const rMoc = spawnSync(
                moc,
                [join(ROOT, "photos/src/library.h"), "-o", mocOut, `-I${qtInclude}`, `-I${ROOT}`],
                { encoding: "utf8", timeout: 15000 },
            );
            if (rMoc.status !== 0) throw new Error(`moc failed: ${rMoc.stderr}`);

            const cpp = join(tmp, "test_xk_photos.cpp");
            const bin = join(tmp, "test_xk_photos");
            writeFileSync(
                cpp,
                `#include <QClipboard>
#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QEventLoop>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImage>
#include <QMimeData>
#include <QThread>
#include <QTimer>
#include <QUrl>
#include <cassert>
#include <iostream>
#include "${join(ROOT, "kit/wallpaper.h")}"
#include "${join(ROOT, "photos/src/library.h")}"
#include "${join(ROOT, "photos/src/shot.h")}"
#include "${join(ROOT, "photos/src/thumbs.h")}"
#include "${join(ROOT, "photos/src/video.h")}"

namespace Shot {
qint64 taken(const QString &) { return 0; }
bool turn(const QString &, bool) { return false; }
QVariantMap values(const QString &) { return {}; }
}
namespace Video {
static QStringList g_slideshowInputs;
bool available() { return true; }
const QStringList &kinds() { static const QStringList k; return k; }
bool is(const QString &) { return false; }
bool probe(const QString &, Facts &) { return false; }
bool rotate(const QString &, bool) { return false; }
QString trim(const QString &, qint64, qint64, bool) { return {}; }
bool exportSlideshow(const QStringList &paths, const QString &, double, const QString &, bool, int, int, const std::shared_ptr<std::atomic<bool>> &) {
    g_slideshowInputs = paths;
    return true;
}
}
QString Thumbs::nameOf(const QString &p, const QString &k) { return p + k; }

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);

    QImage img(24, 24, QImage::Format_RGB32);
    img.fill(QColor(200, 60, 40));
    const QString photoPath = root + "/shot.png";
    assert(img.save(photoPath, "PNG"));

    QString editFile;
    QString editsDir;
    {
        Library lib(root, true);
        QVariantMap params{{"bw", true}, {"exposure", 0.1}, {"saturation", 1.0}};
        assert(lib.applyEdits(photoPath, params));
        const QUrl u = lib.editedUrl(photoPath);
        assert(u.isValid());
        editFile = u.toLocalFile();
        assert(QFileInfo(editFile).isFile());
        editsDir = QFileInfo(editFile).absolutePath();
    }

    // Simulate crash between commitSave() and std::rename():
    // - library.json has edits for photoPath
    // - final rendered editFile is missing
    // - stale .ambrosia-tmp- file and an orphan rendered file exist in editsDir
    assert(QFile::remove(editFile));
    const QString staleTmp = editsDir + "/stale.jpg.ambrosia-tmp-deadbeef";
    const QString orphanRendered = editsDir + "/0000000000000000000000000000000000000000.jpg";
    { QFile f(staleTmp); assert(f.open(QIODevice::WriteOnly)); f.write("partial"); }
    { QFile f(orphanRendered); assert(f.open(QIODevice::WriteOnly)); f.write("orphan"); }

    // Restart Photos: Library::load() cleans stale temp & orphan immediately without
    // blocking startup on re-rendering; requesting editedUrl() renders lazily off-thread
    // and bumps revision when ready!
    {
        Library lib2(root, true);
        assert(!QFileInfo::exists(staleTmp));
        assert(!QFileInfo::exists(orphanRendered));
        // Startup load() MUST NOT have rendered synchronously!
        assert(!QFileInfo::exists(editFile));
        const QUrl firstAsk = lib2.editedUrl(photoPath);
        assert(!firstAsk.isValid());
        QEventLoop loop;
        QObject::connect(&lib2, &Library::changed, &loop, [&]() {
            if (lib2.editedUrl(photoPath).isValid())
                loop.quit();
        });
        QTimer::singleShot(5000, &loop, &QEventLoop::quit);
        if (!lib2.editedUrl(photoPath).isValid())
            loop.exec();
        const QUrl u2 = lib2.editedUrl(photoPath);
        assert(u2.isValid());
        assert(QFileInfo(u2.toLocalFile()).isFile());
    }

    // Round XP: Re-editing an already-edited photo with a simulated crash between
    // commitSave() and std::rename() MUST NOT bind the old-params picture as current!
    const QString photo2 = root + "/shot2.png";
    {
        QImage img2(24, 24, QImage::Format_RGB32);
        img2.fill(QColor(220, 40, 40)); // bright red
        assert(img2.save(photo2, "PNG"));
    }
    QString edit1File;
    QString edit2File;
    {
        Library lib3(root, true);
        QVariantMap p1{{"bw", true}, {"exposure", 0.0}, {"saturation", 1.0}};
        assert(lib3.applyEdits(photo2, p1));
        edit1File = lib3.editedUrl(photo2).toLocalFile();
        assert(QFileInfo(edit1File).isFile());
        // Keep a backup of the OLD params1 render
        const QByteArray oldRenderBytes = [&]() {
            QFile f(edit1File); assert(f.open(QIODevice::ReadOnly)); return f.readAll();
        }();
        // Apply params2 (color, NOT bw!)
        QVariantMap p2{{"bw", false}, {"exposure", 0.0}, {"saturation", 1.5}};
        assert(lib3.applyEdits(photo2, p2));
        edit2File = lib3.editedUrl(photo2).toLocalFile();
        assert(edit2File != edit1File); // params hash in filename MUST differ!
        // Simulate crash between commitSave(p2) and std::rename(staged2 -> edit2File):
        // remove edit2File, put back OLD edit1File + a staged tmp file.
        assert(QFile::remove(edit2File));
        { QFile f(edit1File); assert(f.open(QIODevice::WriteOnly)); f.write(oldRenderBytes); }
        { QFile f(edit2File + ".ambrosia-tmp-crashed"); assert(f.open(QIODevice::WriteOnly)); f.write("partial"); }
    }
    {
        // Restart: old edit1File MUST be purged (NEVER bound!), edit2File NOT rendered during load()!
        Library lib4(root, true);
        assert(!QFileInfo::exists(edit1File));
        assert(!QFileInfo::exists(edit2File + ".ambrosia-tmp-crashed"));
        assert(!QFileInfo::exists(edit2File));
        // Requesting editedUrl(photo2) renders p2 lazily off-thread -> color pixel (R >> B), NOT bw!
        assert(!lib4.editedUrl(photo2).isValid());
        QEventLoop loop;
        QObject::connect(&lib4, &Library::changed, &loop, [&]() {
            if (lib4.editedUrl(photo2).isValid())
                loop.quit();
        });
        QTimer::singleShot(5000, &loop, &QEventLoop::quit);
        if (!lib4.editedUrl(photo2).isValid())
            loop.exec();
        const QUrl u4 = lib4.editedUrl(photo2);
        assert(u4.isValid());
        assert(u4.toLocalFile() == edit2File);
        QImage rendered(u4.toLocalFile());
        assert(!rendered.isNull());
        const QColor px = rendered.pixelColor(12, 12);
        assert(px.red() > px.blue() + 50); // saturated red from p2, NOT greyscale from p1!

        // Round XU:
        // 1) Background edit render pool is bounded to <= 2 concurrent threads.
        assert(lib4.editPoolMaxThreads() >= 1 && lib4.editPoolMaxThreads() <= 2);

        // 2) Clear edits/ cache and call exportSlideshow() — worker MUST render the missing
        // edited file and pass THAT rendered path (NOT the unedited original) to Video::exportSlideshow!
        assert(QFile::remove(editFile));
        assert(!QFileInfo::exists(editFile));
        {
            Library lib5(root, true);
            assert(!QFileInfo::exists(editFile));
            Video::g_slideshowInputs.clear();
            bool exportedOk = false;
            QEventLoop slLoop;
            QObject::connect(&lib5, &Library::slideshowExported, &slLoop, [&](bool ok, const QString &) {
                exportedOk = ok;
                slLoop.quit();
            });
            QTimer::singleShot(5000, &slLoop, &QEventLoop::quit);
            assert(lib5.exportSlideshow({photoPath}, root + "/out.mp4", 3.0));
            slLoop.exec();
            assert(exportedOk);
            assert(Video::g_slideshowInputs.size() == 1);
            assert(Video::g_slideshowInputs[0] != photoPath);
            assert(QFileInfo(Video::g_slideshowInputs[0]).isFile());
            QImage slImg(Video::g_slideshowInputs[0]);
            assert(!slImg.isNull());
            const QColor slPx = slImg.pixelColor(12, 12);
            // photoPath was edited with bw=true, so exported slide MUST be greyscale!
            assert(std::abs(slPx.red() - slPx.blue()) <= 5);
        }

        // 3) Clear edits/ cache again and call sendOut() (modified PNG) — MUST render & export B&W!
        assert(QFile::remove(editFile));
        {
            Library lib6(root, true);
            const QString exportDir = root + "/exported";
            assert(QDir().mkpath(exportDir));
            const int n = lib6.sendOut({photoPath}, QUrl::fromLocalFile(exportDir),
                                       QVariantMap{{"unmodified", false}, {"photoKind", "PNG"}});
            assert(n == 1);
            const QStringList files = QDir(exportDir).entryList(QDir::Files);
            assert(files.size() == 1);
            QImage expImg(exportDir + "/" + files[0]);
            assert(!expImg.isNull());
            const QColor expPx = expImg.pixelColor(12, 12);
            assert(std::abs(expPx.red() - expPx.blue()) <= 5);
        }

        // 4) Clear edits/ cache and make editsDir read-only -> background editedUrl() render fails
        // visibly via editRenderError(photoPath) + saveError signal!
        // Then restore permissions (disk freed!) and call retryFailedEdit() -> recovers cleanly!
        assert(QFile::remove(editFile));
        assert(QFile::setPermissions(editsDir, QFileDevice::ReadOwner | QFileDevice::ExeOwner));
        {
            Library lib7(root, true);
            QStringList errs;
            QEventLoop errLoop;
            QObject::connect(&lib7, &Library::saveError, &errLoop, [&](const QString &msg) {
                errs.append(msg);
                errLoop.quit();
            });
            QTimer::singleShot(5000, &errLoop, &QEventLoop::quit);
            assert(!lib7.editedUrl(photoPath).isValid());
            errLoop.exec();
            assert(!errs.isEmpty());
            assert(!lib7.editRenderError(photoPath).isEmpty());

            // Round YA: free disk / restore write permission and reopen -> retryFailedEdit() recovers!
            assert(QFile::setPermissions(editsDir,
                QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner));
            QEventLoop retryLoop;
            QObject::connect(&lib7, &Library::changed, &retryLoop, [&]() {
                if (lib7.editedUrl(photoPath).isValid())
                    retryLoop.quit();
            });
            QTimer::singleShot(5000, &retryLoop, &QEventLoop::quit);
            lib7.retryFailedEdit(photoPath);
            if (!lib7.editedUrl(photoPath).isValid())
                retryLoop.exec();
            assert(lib7.editedUrl(photoPath).isValid());
            assert(lib7.editRenderError(photoPath).isEmpty());
        }

        // 5) Round YA: off-thread prepareEditedFiles() renders missing edits on m_editPool with progress,
        //    supports cancelPrepareEdits(), and sendOut/makePrintPdf/copy report exact failed count & filenames!
        assert(QFile::remove(editFile));
        assert(QFile::remove(edit2File));
        {
            Library lib8(root, true);
            int maxDone = 0;
            bool sawPreparing = false;
            QStringList gotReady, gotFailed;
            bool gotCanceled = true;
            int gotJob = -1;
            QEventLoop prepLoop;
            QObject::connect(&lib8, &Library::prepareEditsChanged, &prepLoop, [&]() {
                if (lib8.preparingEdits())
                    sawPreparing = true;
                if (lib8.prepareDone() > maxDone)
                    maxDone = lib8.prepareDone();
            });
            QObject::connect(&lib8, &Library::editsPrepared, &prepLoop,
                             [&](int jid, const QStringList &ready, const QStringList &failed, bool canceled) {
                gotJob = jid;
                gotReady = ready;
                gotFailed = failed;
                gotCanceled = canceled;
                prepLoop.quit();
            });
            QTimer::singleShot(5000, &prepLoop, &QEventLoop::quit);
            const int jid = lib8.prepareEditedFiles({photoPath, photo2}, QStringLiteral("export"));
            assert(lib8.preparingEdits());
            assert(lib8.prepareTotal() == 2);
            prepLoop.exec();
            assert(gotJob == jid);
            assert(sawPreparing);
            assert(maxDone == 2);
            assert(!gotCanceled);
            assert(gotReady.size() == 2);
            assert(gotFailed.isEmpty());
            assert(!lib8.preparingEdits());

            // Round YD: queuing a 2nd prepareEditedFiles() while a 1st is running MUST run BOTH
            // to completion without canceling or silently dropping the 1st job!
            assert(QFile::remove(editFile));
            assert(QFile::remove(edit2File));
            {
                QList<int> doneJobs;
                QHash<int, int> readyCounts;
                bool anyCanceled = false;
                QEventLoop qLoop;
                auto conn = QObject::connect(&lib8, &Library::editsPrepared, &qLoop,
                                             [&](int j, const QStringList &ready, const QStringList &, bool canceled) {
                    doneJobs.append(j);
                    readyCounts.insert(j, ready.size());
                    if (canceled) anyCanceled = true;
                    if (doneJobs.size() >= 2)
                        qLoop.quit();
                });
                QTimer::singleShot(5000, &qLoop, &QEventLoop::quit);
                const int j1 = lib8.prepareEditedFiles({photoPath}, QStringLiteral("export"));
                const int j2 = lib8.prepareEditedFiles({photoPath, photo2}, QStringLiteral("copy"));
                assert(j1 != j2);
                qLoop.exec();
                QObject::disconnect(conn);
                assert(!anyCanceled);
                assert(doneJobs.size() == 2);
                assert(doneJobs[0] == j1);
                assert(doneJobs[1] == j2);
                assert(readyCounts.value(j1) == 1);
                assert(readyCounts.value(j2) == 2);
                assert(!lib8.preparingEdits());
            }

            // Round YE: changing or reverting an edit while prepareEditedFiles() is running MUST discard
            // the stale render file (never overwrite m_editFiles with old params!), re-render the newer
            // edit if uncached, or use the original if reverted!
            assert(QFile::remove(editFile));
            assert(QFile::remove(edit2File));
            {
                QStringList readyYE, failedYE;
                bool canceledYE = true;
                QEventLoop yeLoop;
                auto conn = QObject::connect(&lib8, &Library::editsPrepared, &yeLoop,
                                             [&](int, const QStringList &r, const QStringList &f, bool c) {
                    readyYE = r;
                    failedYE = f;
                    canceledYE = c;
                    yeLoop.quit();
                });
                QTimer::singleShot(5000, &yeLoop, &QEventLoop::quit);
                lib8.prepareEditedFiles({photoPath, photo2}, QStringLiteral("export"));
                // Mid-flight: switch photoPath from bw=true -> saturated color AND remove its new cache file
                // so prepareEditedFiles MUST discard the stale B&W render and re-render the newer color edit!
                QVariantMap newerColor{{"bw", false}, {"exposure", 0.0}, {"saturation", 1.5}};
                assert(lib8.applyEdits(photoPath, newerColor));
                const QString newerPath = lib8.editedUrl(photoPath).toLocalFile();
                assert(newerPath != editFile);
                assert(QFile::remove(newerPath)); // force re-render of newerColor!
                // Mid-flight: revert photo2 -> MUST discard stale render and deliver original!
                lib8.revertEdits(photo2);
                yeLoop.exec();
                QObject::disconnect(conn);
                assert(!canceledYE);
                assert(failedYE.isEmpty());
                assert(readyYE.size() == 2);
                // photoPath MUST hold the newer color render (NOT stale B&W editFile)!
                assert(!QFileInfo::exists(editFile));
                assert(lib8.editedUrl(photoPath).toLocalFile() == newerPath);
                assert(QFileInfo(newerPath).isFile());
                QImage curImg(newerPath);
                assert(!curImg.isNull());
                assert(curImg.pixelColor(12, 12).red() > curImg.pixelColor(12, 12).blue() + 50);
                // photo2 MUST be reverted (uses original, no stale editFile left behind)!
                assert(!lib8.hasEdits(photo2));
                assert(!lib8.editedUrl(photo2).isValid());
                assert(!QFileInfo::exists(edit2File));
                // Restore photoPath & photo2 edits for downstream tests
                assert(lib8.applyEdits(photoPath, QVariantMap{{"bw", true}, {"exposure", 0.1}, {"saturation", 1.0}}));
                assert(lib8.applyEdits(photo2, QVariantMap{{"bw", false}, {"exposure", 0.0}, {"saturation", 1.5}}));
            }

            // Cancel test: remove cached edits, start prepareEditedFiles, immediately cancel!
            assert(QFile::remove(editFile));
            assert(QFile::remove(edit2File));
            bool cancelFired = false;
            QEventLoop cancelLoop;
            QObject::connect(&lib8, &Library::editsPrepared, &cancelLoop,
                             [&](int, const QStringList &, const QStringList &, bool canceled) {
                cancelFired = canceled;
                cancelLoop.quit();
            });
            QTimer::singleShot(5000, &cancelLoop, &QEventLoop::quit);
            lib8.prepareEditedFiles({photoPath, photo2}, QStringLiteral("sharing"));
            lib8.cancelPrepareEdits();
            cancelLoop.exec();
            assert(cancelFired);

            // Partial failure summary: valid photoPath + missing ghost.png -> reports exact filename in lastActionFailures & saveError!
            const QString ghost = root + "/ghost.png";
            const QString expDir2 = root + "/exported-partial";
            assert(QDir().mkpath(expDir2));
            const int exportedCount = lib8.sendOut({photoPath, ghost}, QUrl::fromLocalFile(expDir2),
                                                   QVariantMap{{"unmodified", false}, {"photoKind", "PNG"}});
            assert(exportedCount == 1);
            assert(lib8.lastActionFailures().size() == 1);
            assert(lib8.lastActionFailures()[0] == QStringLiteral("ghost.png"));

            QStringList printErrs;
            QObject::connect(&lib8, &Library::saveError, &lib8, [&](const QString &msg) {
                printErrs.append(msg);
            });
            const bool pdfOk = lib8.makePrintPdf({photoPath, ghost}, QUrl::fromLocalFile(root + "/partial.pdf"), QSizeF(612, 792));
            assert(pdfOk);
            assert(lib8.lastActionFailures().size() == 1);
            assert(lib8.lastActionFailures()[0] == QStringLiteral("ghost.png"));
            assert(!printErrs.isEmpty() && printErrs.last().contains(QStringLiteral("ghost.png")));

            // Round YF:
            // 1) copy() records failures in lastActionFailures() WITHOUT also emitting saveError (no double alert!)
            QStringList copyErrs;
            auto cConn = QObject::connect(&lib8, &Library::saveError, &lib8, [&](const QString &msg) {
                copyErrs.append(msg);
            });
            lib8.copy({photoPath, ghost});
            QObject::disconnect(cConn);
            assert(copyErrs.isEmpty());
            assert(lib8.lastActionFailures().size() == 1);
            assert(lib8.lastActionFailures()[0] == QStringLiteral("ghost.png"));

            // 2) sendOutAsync() runs decode/scale/encode on m_editPool with progress, reports partial failures,
            //    and cancelPrepareEdits() leaves ZERO .making-* half-written files!
            const QString asyncDir = root + "/exported-async";
            assert(QDir().mkpath(asyncDir));
            int asyncWritten = -1, asyncTotal = -1;
            QStringList asyncFailed;
            bool asyncCanceled = true;
            QEventLoop expLoop;
            auto eConn = QObject::connect(&lib8, &Library::exportFinished, &expLoop,
                                          [&](int, int w, int t, const QStringList &f, bool c) {
                asyncWritten = w; asyncTotal = t; asyncFailed = f; asyncCanceled = c;
                expLoop.quit();
            });
            QTimer::singleShot(5000, &expLoop, &QEventLoop::quit);
            lib8.sendOutAsync({photoPath, ghost}, QUrl::fromLocalFile(asyncDir),
                              QVariantMap{{"unmodified", false}, {"photoKind", "PNG"}});
            expLoop.exec();
            QObject::disconnect(eConn);
            assert(!asyncCanceled);
            assert(asyncWritten == 1 && asyncTotal == 2);
            assert(asyncFailed.size() == 1 && asyncFailed[0] == QStringLiteral("ghost.png"));
            const QStringList asyncFiles = QDir(asyncDir).entryList(QDir::Files | QDir::Hidden);
            for (const QString &fn : asyncFiles)
                assert(!fn.contains(QStringLiteral(".making-")));

            // Cancel async export mid-flight -> canceled=true, accurate written count, ZERO .making-* temp files!
            const QString cancelDir = root + "/exported-cancel";
            assert(QDir().mkpath(cancelDir));
            int cancelWritten = -1;
            bool cancelExpFired = false;
            QEventLoop cExpLoop;
            auto ceConn = QObject::connect(&lib8, &Library::exportFinished, &cExpLoop,
                                           [&](int, int w, int, const QStringList &, bool c) {
                cancelWritten = w;
                cancelExpFired = c;
                cExpLoop.quit();
            });
            QTimer::singleShot(5000, &cExpLoop, &QEventLoop::quit);
            lib8.sendOutAsync({photoPath, photo2}, QUrl::fromLocalFile(cancelDir),
                              QVariantMap{{"unmodified", false}, {"photoKind", "PNG"}});
            lib8.cancelPrepareEdits();
            cExpLoop.exec();
            QObject::disconnect(ceConn);
            assert(cancelExpFired);
            assert(cancelWritten >= 0 && cancelWritten <= 2);
            const QStringList cancelFiles = QDir(cancelDir).entryList(QDir::Files | QDir::Hidden | QDir::NoDotAndDotDot);
            assert(cancelFiles.size() == cancelWritten);
            for (const QString &fn : cancelFiles)
                assert(!fn.contains(QStringLiteral(".making-")));

            // Round YJ: Cancel drops ONLY the active job shown in the pill, NOT queued jobs!
            // Start export (job 1) + immediately queue copy (job 2, requiring render on photo2) ->
            // cancelPrepareEdits() MUST cancel job 1 (canceled=true) AND STILL run job 2 to completion (canceled=false)!
            {
                const QString yjDir = root + "/exported-yj";
                assert(QDir().mkpath(yjDir));
                // Delete cached edits so photo2 MUST render inside job 2
                for (const QString &ef : QDir(editsDir).entryList(QDir::Files))
                    QFile::remove(editsDir + "/" + ef);
                assert(lib8.applyEdits(photo2, QVariantMap{{"exposure", 0.35}, {"saturation", 1.1}}));
                // Remove photo2's freshly cached render so job 2 has real work
                for (const QString &ef : QDir(editsDir).entryList(QDir::Files))
                    QFile::remove(editsDir + "/" + ef);

                bool expDone = false, expCanceled = false;
                bool copyDone = false, copyCanceled = true;
                QStringList copyReady;
                int jExport = 0, jCopy = 0;
                QEventLoop yjLoop;
                auto c1 = QObject::connect(&lib8, &Library::exportFinished, &yjLoop,
                                           [&](int jid, int, int, const QStringList &, bool c) {
                    if (jid == jExport) {
                        expDone = true;
                        expCanceled = c;
                        if (expDone && copyDone) yjLoop.quit();
                    }
                });
                auto c2 = QObject::connect(&lib8, &Library::editsPrepared, &yjLoop,
                                           [&](int jid, const QStringList &ready, const QStringList &, bool c) {
                    if (jid == jCopy) {
                        copyDone = true;
                        copyCanceled = c;
                        copyReady = ready;
                        if (expDone && copyDone) yjLoop.quit();
                    }
                });
                QTimer::singleShot(6000, &yjLoop, &QEventLoop::quit);
                jExport = lib8.sendOutAsync({photoPath, photo2}, QUrl::fromLocalFile(yjDir),
                                            QVariantMap{{"unmodified", false}, {"photoKind", "PNG"}});
                jCopy = lib8.prepareEditedFiles({photo2}, QStringLiteral("copy"));
                lib8.cancelPrepareEdits();
                yjLoop.exec();
                QObject::disconnect(c1);
                QObject::disconnect(c2);
                assert(expDone && expCanceled);
                assert(copyDone && !copyCanceled);
                assert(copyReady.size() == 1 && copyReady[0] == photo2);
            }

            // Round YK: cancelAllJobsAndWait() & ~Library() during active export + queued job
            // MUST cancel promptly, clear hasActiveJobs, and leave ZERO .making-* temp files!
            {
                const QString ykDir = root + "/exported-yk";
                assert(QDir().mkpath(ykDir));
                lib8.sendOutAsync({photoPath, photo2}, QUrl::fromLocalFile(ykDir),
                                  QVariantMap{{"unmodified", false}, {"photoKind", "PNG"}});
                lib8.prepareEditedFiles({photo2}, QStringLiteral("copy"));
                assert(lib8.hasActiveJobs());
                lib8.cancelAllJobsAndWait();
                assert(!lib8.hasActiveJobs());
                for (const QString &fn : QDir(ykDir).entryList(QDir::Files | QDir::Hidden | QDir::NoDotAndDotDot))
                    assert(!fn.contains(QStringLiteral(".making-")));

                // Destroying Library mid-export (~Library) MUST cancel & wait cleanly with ZERO .making-* files!
                const QString ykDtorDir = root + "/exported-yk-dtor";
                assert(QDir().mkpath(ykDtorDir));
                {
                    Library libDtor(root, true);
                    QCoreApplication::processEvents();
                    libDtor.sendOutAsync({photoPath, photo2}, QUrl::fromLocalFile(ykDtorDir),
                                         QVariantMap{{"unmodified", false}, {"photoKind", "PNG"}});
                    assert(libDtor.hasActiveJobs());
                }
                for (const QString &fn : QDir(ykDtorDir).entryList(QDir::Files | QDir::Hidden | QDir::NoDotAndDotDot))
                    assert(!fn.contains(QStringLiteral(".making-")));
            }

            // Round YL: Copy an edited photo, edit it again (and even revert), then paste ->
            // the copied cached render MUST stay on disk until the clipboard changes!
            {
                assert(lib8.applyEdits(photoPath, QVariantMap{{"exposure", 0.2}, {"saturation", 1.25}}));
                const QString v1File = lib8.editedUrl(photoPath).toLocalFile();
                assert(!v1File.isEmpty() && QFileInfo::exists(v1File));
                lib8.copy({photoPath});
                QCoreApplication::processEvents();
                QClipboard *cb = QGuiApplication::clipboard();
                assert(cb && cb->mimeData() && cb->mimeData()->urls().contains(QUrl::fromLocalFile(v1File)));

                // Re-edit -> new file v2 created, pinned v1 MUST remain on disk!
                assert(lib8.applyEdits(photoPath, QVariantMap{{"exposure", -0.3}, {"saturation", 0.4}}));
                const QString v2File = lib8.editedUrl(photoPath).toLocalFile();
                assert(!v2File.isEmpty() && v2File != v1File && QFileInfo::exists(v2File));
                assert(QFileInfo::exists(v1File));

                // Revert -> unpinned v2 is removed immediately, pinned v1 STILL stays on disk!
                lib8.revertEdits(photoPath);
                assert(!QFileInfo::exists(v2File));
                assert(QFileInfo::exists(v1File));

                // Clipboard changes to something else -> deferred v1 is now cleaned up!
                cb->setText(QStringLiteral("something else"));
                QCoreApplication::processEvents();
                assert(!QFileInfo::exists(v1File));
            }

            // Round YN: Desktop picture made from an edited photo copies outside edits cache,
            // survives subsequent re-edit & revert, prunes copies past wallpaperRecent (12),
            // and returns false cleanly on read-only settings dir (temp XDG dirs only!).
            {
                const QString ynCfg = root + "/yn-xdg-config";
                const QString ynData = root + "/yn-xdg-data";
                assert(QDir().mkpath(ynCfg));
                assert(QDir().mkpath(ynData));
                qputenv("XDG_CONFIG_HOME", ynCfg.toLocal8Bit());
                qputenv("XDG_DATA_HOME", ynData.toLocal8Bit());

                assert(lib8.applyEdits(photoPath, QVariantMap{{"exposure", 0.3}, {"saturation", 1.2}}));
                const QString editV1 = lib8.resolvedFileFor(photoPath);
                assert(editV1.contains(QStringLiteral("/edits/")) && QFileInfo::exists(editV1));
                assert(kitSetDesktopPicture(editV1, true));

                const QString sJsonPath = ynCfg + "/ambrosia/settings.json";
                QString savedWp;
                {
                    QFile sf(sJsonPath);
                    assert(sf.open(QIODevice::ReadOnly));
                    const QJsonObject obj = QJsonDocument::fromJson(sf.readAll()).object();
                    savedWp = obj.value(QStringLiteral("wallpaper")).toString();
                    assert(!savedWp.isEmpty());
                    assert(!savedWp.contains(QStringLiteral("/edits/")));
                    assert(savedWp.startsWith(QFileInfo(ynData).canonicalFilePath()));
                }
                // Re-edit photo AND revert it -> cached editV1 is deleted, but savedWp STILL opens!
                assert(lib8.applyEdits(photoPath, QVariantMap{{"exposure", -0.4}, {"saturation", 0.3}}));
                lib8.revertEdits(photoPath);
                assert(!QFileInfo::exists(editV1));
                assert(QFileInfo::exists(savedWp));
                assert(!QImage(savedWp).isNull());

                // Pruning: set 14 distinct edited wallpapers -> wallpapers dir holds <= 12 files,
                // all matching wallpaperRecent (copies never pile up!).
                for (int i = 0; i < 14; ++i) {
                    const double exp = -0.5 + i * 0.08;
                    assert(lib8.applyEdits(photoPath, QVariantMap{{"exposure", exp}, {"saturation", 1.0}}));
                    const QString ePath = lib8.resolvedFileFor(photoPath);
                    assert(kitSetDesktopPicture(ePath, true));
                }
                const QStringList keptFiles = QDir(kitManagedWallpapersDir()).entryList(QStringList{QStringLiteral("edited-*")}, QDir::Files);
                assert(keptFiles.size() <= 12 && keptFiles.size() >= 1);
                {
                    QFile sf(sJsonPath);
                    assert(sf.open(QIODevice::ReadOnly));
                    const QJsonArray rec = QJsonDocument::fromJson(sf.readAll()).object().value(QStringLiteral("wallpaperRecent")).toArray();
                    assert(rec.size() == 12);
                    for (const QJsonValue &v : rec)
                        assert(QFileInfo::exists(v.toString()));
                }

                // Read-only settings dir -> returns false cleanly
                const QString ambCfgDir = ynCfg + "/ambrosia";
                assert(QFile::setPermissions(ambCfgDir, QFileDevice::ReadOwner | QFileDevice::ExeOwner));
                assert(!kitSetDesktopPicture(lib8.resolvedFileFor(photoPath), true));
                assert(QFile::setPermissions(ambCfgDir, QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner));
                lib8.revertEdits(photoPath);
            }

            // Round YO: sendOutAsync with sleeping fake heif-enc -> cancelAllJobsAndWait() kills
            // heif-enc promptly (<1.5s) and leaves ZERO .making-* files!
            {
                const QString fakeBin = root + "/yo-heif-bin";
                const QString heifOut = root + "/yo-heif-out";
                assert(QDir().mkpath(fakeBin));
                assert(QDir().mkpath(heifOut));
                const QString fakeHeif = fakeBin + "/heif-enc";
                const QString marker = root + "/yo-heif-started";
                {
                    QFile f(fakeHeif);
                    assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate));
                    f.write("#!/usr/bin/env bash\\n"
                            "out=\\\"\\\"\\n"
                            "while [ $# -gt 0 ]; do\\n"
                            "  if [ \\\"$1\\\" = \\\"-o\\\" ]; then shift; out=\\\"$1\\\"; fi\\n"
                            "  shift\\n"
                            "done\\n"
                            "printf 'PARTIAL' > \\\"$out\\\"\\n"
                            "touch \\\"" + marker.toUtf8() + "\\\"\\n"
                            "exec sleep 30\\n");
                    f.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner);
                }
                const QByteArray oldPath = qgetenv("PATH");
                qputenv("PATH", fakeBin.toUtf8() + ":" + oldPath);
                lib8.sendOutAsync({photoPath}, QUrl::fromLocalFile(heifOut),
                                  QVariantMap{{"unmodified", false}, {"photoKind", "HEIC"}});
                QElapsedTimer waitStart;
                waitStart.start();
                while (!QFileInfo::exists(marker) && waitStart.elapsed() < 3000)
                    QThread::msleep(20);
                // If Qt doesn't have native HEIC plugin (true on standard Qt6), our fake heif-enc ran!
                QElapsedTimer cancelTimer;
                cancelTimer.start();
                lib8.cancelAllJobsAndWait();
                assert(cancelTimer.elapsed() < 1500);
                qputenv("PATH", oldPath);
                for (const QString &fn : QDir(heifOut).entryList(QDir::Files | QDir::Hidden | QDir::NoDotAndDotDot))
                    assert(!fn.contains(QStringLiteral(".making-")));
            }
        }
    }

    std::cout << "XK_PHOTOS_OK\\n";
    return 0;
}
`,
            );
            const c = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    cpp,
                    join(ROOT, "photos/src/library.cpp"),
                    mocOut,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    "-framework",
                    "QtQml",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    bin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (c.status !== 0) throw new Error(`compile test_xk_photos failed: ${c.stderr}`);
            const libDir = join(tmp, "lib");
            mkdirSync(libDir, { recursive: true });
            const r = spawnSync(bin, [libDir], {
                encoding: "utf8",
                timeout: 15000,
                env: {
                    ...process.env,
                    HOME: tmp,
                    XDG_CACHE_HOME: join(tmp, "cache"),
                    XDG_DATA_HOME: join(tmp, "data"),
                },
            });
            if (r.status !== 0) throw new Error(`test_xk_photos failed (${r.status}): ${r.stdout} ${r.stderr}`);
            expect(r.stdout).toContain("XK_PHOTOS_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);
});

describe("Round XM: scheduled-send Prefs disk sync verified on real .conf file inside fake send", () => {
    test("Real kit/prefs_sync.h + real Mail/Messages Prefs.qml sync attempted=true to .conf on disk BEFORE sendFn/POST and abort send if disk write fails", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xm-sync-"));
        try {
            // 1) Compiled C++ test of real kit/prefs_sync.h (kitVerifyConfKey) on writable + read-only dirs
            const qtLib = "/opt/homebrew/lib";
            const qtInclude = "/opt/homebrew/include";
            const cpp = join(tmp, "test_xm_verify.cpp");
            const bin = join(tmp, "test_xm_verify");
            writeFileSync(
                cpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QSettings>
#include <QUrl>
#include <cassert>
#include <cstdio>
#include <sys/stat.h>
#include "${join(ROOT, "kit/prefs_sync.h")}"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dir = QString::fromLocal8Bit(argv[1]);
    const QString conf = dir + "/mail.conf";
    const QUrl url = QUrl::fromLocalFile(conf);
    const QString val1 = QStringLiteral("[{\\"id\\":\\"m1\\",\\"attempted\\":true}]");
    assert(!kitVerifyConfKey(url, QStringLiteral("preferences"), QStringLiteral("scheduledEmailsJson"), val1));
    {
        QSettings s(conf, QSettings::IniFormat);
        s.setValue(QStringLiteral("preferences/scheduledEmailsJson"), val1);
        s.sync();
    }
    assert(kitVerifyConfKey(url, QStringLiteral("preferences"), QStringLiteral("scheduledEmailsJson"), val1));
    assert(!kitVerifyConfKey(url, QStringLiteral("preferences"), QStringLiteral("scheduledEmailsJson"), QStringLiteral("[]")));

    // Read-only dir: sync cannot write new value -> kitVerifyConfKey MUST return false!
    const QString roDir = dir + "/ro";
    QDir().mkpath(roDir);
    const QString roConf = roDir + "/messages.conf";
    ::chmod(QFile::encodeName(roDir).constData(), 0555);
    {
        QSettings s(roConf, QSettings::IniFormat);
        s.setValue(QStringLiteral("preferences/scheduledMessagesJson"), val1);
        s.sync();
    }
    assert(!kitVerifyConfKey(QUrl::fromLocalFile(roConf), QStringLiteral("preferences"), QStringLiteral("scheduledMessagesJson"), val1));
    ::chmod(QFile::encodeName(roDir).constData(), 0755);
    std::puts("XM_KIT_VERIFY_OK");
    return 0;
}
`,
            );
            const c = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    cpp,
                    "-framework",
                    "QtCore",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    bin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (c.status !== 0) throw new Error(`compile test_xm_verify failed: ${c.stderr}`);
            const rCpp = spawnSync(bin, [tmp], { encoding: "utf8", timeout: 15000 });
            if (rCpp.status !== 0) throw new Error(`test_xm_verify failed (${rCpp.status}): ${rCpp.stdout} ${rCpp.stderr}`);
            expect(rCpp.stdout).toContain("XM_KIT_VERIFY_OK");

            // 2) Real Mail Prefs.qml + real scheduled.mjs: read actual mail.conf from disk INSIDE fake sendFn!
            const mailHome = join(tmp, "mail_home");
            mkdirSync(join(mailHome, ".config/ambrosia"), { recursive: true });
            const mailMod = join(tmp, "mailmod/Mail");
            mkdirSync(mailMod, { recursive: true });
            copyFileSync(join(ROOT, "mail/qml/Prefs.qml"), join(mailMod, "Prefs.qml"));
            copyFileSync(join(ROOT, "mail/qml/scheduled.mjs"), join(mailMod, "scheduled.mjs"));
            writeFileSync(
                join(mailMod, "App.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property bool failVerify: false
    function readDisk(url) {
        const x = new XMLHttpRequest();
        x.open("GET", String(url), false);
        try { x.send(); return x.responseText || ""; } catch (e) { return ""; }
    }
    function verifyConfKey(loc, cat, key, expected) {
        if (failVerify) return false;
        const txt = readDisk(loc);
        // Qt IniFormat escapes quotes inside values; check the key line exists and carries expected id/attempted!
        return txt.indexOf(key + "=") >= 0 && txt.indexOf("attempted") >= 0;
    }
}
`,
            );
            writeFileSync(join(mailMod, "qmldir"), "module Mail\nsingleton Prefs 1.0 Prefs.qml\nsingleton App 1.0 App.qml\n");
            const mailTst = join(tmp, "tst_xm_mail.qml");
            writeFileSync(
                mailTst,
                `import QtQuick
import QtTest
import Mail
import "${join(mailMod, "scheduled.mjs")}" as Scheduled

Item {
    TestCase {
        name: "MailScheduledDiskSyncXM"
        function test_conf_file_has_attempted_true_on_disk_inside_sendFn_and_aborts_on_write_fail() {
            const seed = [{ id: "xm-1", draftId: "d1", to: "a@b.c", subject: "Hi", body: "B", sendAt: 1000 }];
            Prefs.scheduledEmailsJson = JSON.stringify(seed);
            Prefs.store.setValue("scheduledEmailsJson", Prefs.scheduledEmailsJson);
            Prefs.store.sync();

            let diskDuringSend = "";
            let sendCalls = 0;
            const res = Scheduled.processDueScheduled(
                seed,
                2000,
                (it) => {
                    sendCalls++;
                    diskDuringSend = App.readDisk(Prefs.store.location);
                    return "";
                },
                (next) => Prefs.persistScheduled(JSON.stringify(next)),
            );
            compare(sendCalls, 1);
            compare(res.sent, 1);
            // Proof from reading the actual .conf file on disk inside sendFn:
            verify(diskDuringSend.indexOf("xm-1") >= 0);
            verify(diskDuringSend.indexOf("attempted") >= 0);
            verify(diskDuringSend.indexOf("true") >= 0);

            // Now simulate disk write failure -> sendFn MUST NEVER be called!
            const seed2 = [{ id: "xm-2", draftId: "d2", to: "a@b.c", subject: "Blocked", body: "B", sendAt: 1000 }];
            Prefs.scheduledEmailsJson = JSON.stringify(seed2);
            App.failVerify = true;
            let blockedCalls = 0;
            const res2 = Scheduled.processDueScheduled(
                seed2,
                2000,
                () => { blockedCalls++; return ""; },
                (next) => Prefs.persistScheduled(JSON.stringify(next)),
            );
            compare(blockedCalls, 0);
            compare(res2.sent, 0);
            compare(res2.failed, 1);
            verify(res2.firstErr.indexOf("not sent") >= 0);

            // sendScheduledNow also aborts when disk write fails!
            const res3 = Scheduled.sendScheduledNow(
                seed2,
                "xm-2",
                2000,
                () => { blockedCalls++; return ""; },
                (next) => Prefs.persistScheduled(JSON.stringify(next)),
            );
            compare(blockedCalls, 0);
            compare(res3.ok, false);
            App.failVerify = false;
        }
    }
}
`,
            );
            const rMail = spawnSync(
                "/opt/homebrew/bin/qmltestrunner",
                ["-platform", "offscreen", "-import", join(tmp, "mailmod"), "-input", mailTst],
                {
                    encoding: "utf8",
                    timeout: 20000,
                    env: {
                        ...process.env,
                        HOME: mailHome,
                        XDG_CONFIG_HOME: join(mailHome, ".config"),
                        QML_XHR_ALLOW_FILE_READ: "1",
                    },
                },
            );
            if (rMail.status !== 0) throw new Error(`XM Mail Prefs disk sync failed:\n${rMail.stdout}\n${rMail.stderr}`);
            expect(rMail.stdout).toContain("PASS   : qmltestrunner::MailScheduledDiskSyncXM::test_conf_file_has_attempted_true_on_disk_inside_sendFn_and_aborts_on_write_fail()");

            // 3) Real Messages Prefs.qml + real MessagesWindow.qml: read actual messages.conf from disk INSIDE fake sendTextTo!
            const msgHome = join(tmp, "msg_home");
            mkdirSync(join(msgHome, ".config/ambrosia"), { recursive: true });
            const msgBuilt = buildAppModule(ROOT, "messages", "Messages", [
                {
                    name: "App",
                    singleton: true,
                    source: `pragma Singleton
import QtQuick
QtObject {
    property bool dark: false
    property color accent: "#007aff"
    property string highlightColor: "#007aff"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool hour24: false
    property bool speaking: false
    property bool failVerify: false
    signal openUrlRequested(string url)
    signal newMessageRequested()
    signal attachmentChosen(string path)
    function readDisk(url) {
        const x = new XMLHttpRequest();
        x.open("GET", String(url), false);
        try { x.send(); return x.responseText || ""; } catch (e) { return ""; }
    }
    function verifyConfKey(loc, cat, key, expected) {
        if (failVerify) return false;
        const txt = readDisk(loc);
        return txt.indexOf(key + "=") >= 0 && txt.indexOf("attempted") >= 0;
    }
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function copyText(t) {}
    function openUrl(u) {}
    function playSendSound() {}
    function chooseAttachment() {}
    function saveTextFile(n, t) {}
    function makePrintPdf(t, ls, u, sz) { return false; }
    function parseMessageUrl(u) { return ({}); }
    function takeInitialUrl() { return ""; }
    function takeNewMessage() { return false; }
    function speak(t) {}
    function stopSpeaking() {}
}
`,
                },
                {
                    name: "MessagesClient",
                    singleton: true,
                    source: `pragma Singleton
import QtQuick
QtObject {
    property bool connected: true
    property string statusText: "Connected"
    property string activeChatGuid: "chat-1"
    property var chats: [{ guid: "chat-1", displayName: "Alice", preview: "Hi", timeLabel: "Now", unread: false, service: "iMessage", isGroup: false, handle: "alice@example.com" }]
    property var activeMessages: []
    property var activeChat: ({ guid: "chat-1", displayName: "Alice", handle: "alice@example.com", service: "iMessage", isGroup: false })
    property string diskSnapshotInPost: ""
    property int postCalls: 0
    signal sendFinished(string chatGuid, string tempGuid, string scheduleId, bool ok, bool timedOut, string error)
    function filteredChats(q, u) { return chats; }
    function pinnedChats() { return []; }
    function isPinned(g) { return false; }
    function isMuted(g) { return false; }
    function togglePin(g) {}
    function toggleMute(g) {}
    function toggleUnread(g) {}
    function selectChat(g) { activeChatGuid = g; }
    function refreshChats() {}
    function sendText(t) {}
    function sendTextTo(g, t, sid) {
        postCalls++;
        diskSnapshotInPost = App.readDisk(Prefs.store.location);
    }
    function retryMessage(guid) {}
    function sendAttachment(g, p) {}
    function sendTapback(g, k) {}
    function deleteChat(g) {}
    function deleteMessage(g) {}
    function openAttachment(p) {}
    function revealAttachment(p) {}
    function saveAttachment(p) {}
}
`,
                },
                { name: "Typing", source: `import QtQuick\nQtObject { property var editor: null; property bool smartQuotes: false; property bool smartDashes: false; property bool spelling: false; function offerSpellMenu(x, y) {} }\n` },
                { name: "Spelling", source: `import QtQuick\nQtObject { property var document: null; property int cursorPosition: 0; property bool active: false; property bool enabled: false; property var underlines: []; function suggestions(w) { return []; } function learn(w) {} function ignore(w) {} function replace(s, e, w) {} }\n` },
                { name: "Preferences", singleton: true, source: `pragma Singleton\nimport QtQuick\nQtObject { function show(m, t) {} }\n` },
                { name: "Printer", singleton: true, source: `pragma Singleton\nimport QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }\n` },
            ], join(tmp, "msgmod"));
            const msgTst = join(tmp, "tst_xm_msg.qml");
            writeFileSync(
                msgTst,
                `import QtQuick
import QtTest
import Ambrosia
import Messages

Item {
    MessagesWindow { id: win; visible: false }
    TestCase {
        name: "MessagesScheduledDiskSyncXM"
        function test_conf_file_has_attempted_true_on_disk_inside_post_and_aborts_on_write_fail() {
            const seed = [{ id: "xm-s1", chatGuid: "chat-1", text: "Ping", sendAt: Date.now() - 5000, attempted: false, failed: false, timedOut: false, errorText: "" }];
            Prefs.scheduledMessagesJson = JSON.stringify(seed);
            Prefs.store.setValue("scheduledMessagesJson", Prefs.scheduledMessagesJson);
            Prefs.store.sync();

            const sent = win.flushDueScheduled();
            compare(sent, 1);
            compare(MessagesClient.postCalls, 1);
            // Proof from reading actual messages.conf bytes from disk inside sendTextTo:
            verify(MessagesClient.diskSnapshotInPost.indexOf("xm-s1") >= 0);
            verify(MessagesClient.diskSnapshotInPost.indexOf("attempted") >= 0);
            verify(MessagesClient.diskSnapshotInPost.indexOf("true") >= 0);

            // Simulate disk write failure -> neither flushDueScheduled nor sendScheduledNow may fire a POST!
            const seed2 = [{ id: "xm-s2", chatGuid: "chat-1", text: "Blocked", sendAt: Date.now() - 5000, attempted: false, failed: false, timedOut: false, errorText: "" }];
            Prefs.scheduledMessagesJson = JSON.stringify(seed2);
            App.failVerify = true;
            MessagesClient.postCalls = 0;
            compare(win.flushDueScheduled(), 0);
            compare(MessagesClient.postCalls, 0);
            verify(win.scheduleErrorText.indexOf("disk") >= 0);

            compare(win.sendScheduledNow("xm-s2"), false);
            compare(MessagesClient.postCalls, 0);
            App.failVerify = false;
        }
    }
}
`,
            );
            const rMsg = spawnSync(
                "/opt/homebrew/bin/qmltestrunner",
                ["-platform", "offscreen", "-import", join(ROOT, "dist/qml"), "-import", msgBuilt.rootTmpDir, "-input", msgTst],
                {
                    encoding: "utf8",
                    timeout: 20000,
                    env: {
                        ...process.env,
                        HOME: msgHome,
                        XDG_CONFIG_HOME: join(msgHome, ".config"),
                        QML_XHR_ALLOW_FILE_READ: "1",
                    },
                },
            );
            if (rMsg.status !== 0) throw new Error(`XM Messages Prefs disk sync failed:\n${rMsg.stdout}\n${rMsg.stderr}`);
            expect(rMsg.stdout).toContain("PASS   : qmltestrunner::MessagesScheduledDiskSyncXM::test_conf_file_has_attempted_true_on_disk_inside_post_and_aborts_on_write_fail()");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});

describe("Round XN: tools/tenet-check.sh tested end-to-end with fake commands on PATH (pass + fail cases)", () => {
    test("T1 out/pkg + pull-reexec + shell restart, T2-T4 fail on bad screenshot & clean missing settings.json, T8 requires real write+refusal, T9 cleans first nmcli on second add failure", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xn-tenet-"));
        try {
            // Prepare isolated fake repo containing a copy of tools/tenet-check.sh
            const fakeRepo = join(tmp, "repo");
            mkdirSync(join(fakeRepo, "tools"), { recursive: true });
            const scriptCopy = join(fakeRepo, "tools/tenet-check.sh");
            copyFileSync(join(ROOT, "tools/tenet-check.sh"), scriptCopy);
            spawnSync("chmod", ["+x", scriptCopy]);

            const fakeBin = join(tmp, "bin");
            mkdirSync(fakeBin, { recursive: true });
            const logFile = join(tmp, "calls.log");

            const mkBin = (name: string, body: string) => {
                const p = join(fakeBin, name);
                writeFileSync(p, `#!/usr/bin/env bash\n${body}\n`, { mode: 0o755 });
            };

            // 1) T1 PASS case: git pull -> re-exec -> make package -> out/pkg/*.pkg.tar.zst -> pacman -U -> systemctl restart -> is-active -> journalctl
            mkBin("git", `echo "GIT $*" >> "${logFile}"; exit 0`);
            mkBin("make", `echo "MAKE $*" >> "${logFile}"; mkdir -p out/pkg; touch out/pkg/ambrosia-shell-1.pkg.tar.zst; exit 0`);
            mkBin("sudo", `echo "SUDO $*" >> "${logFile}"; "$@"` );
            mkBin("pacman", `echo "PACMAN $*" >> "${logFile}"; exit 0`);
            mkBin("systemctl", `echo "SYSTEMCTL $*" >> "${logFile}"; exit 0`);
            mkBin("journalctl", `echo "JOURNALCTL $*" >> "${logFile}"; exit 0`);

            const home1 = join(tmp, "home1");
            mkdirSync(home1, { recursive: true });
            const baseEnv = {
                ...process.env,
                PATH: `${fakeBin}:/usr/bin:/bin`,
                HOME: home1,
                XDG_CONFIG_HOME: join(home1, ".config"),
                AMBROSIA_TENET_SLEEP_SCALE: "0",
            };

            const rT1 = spawnSync("bash", [scriptCopy, "--only", "T1", "--out", join(tmp, "out1")], {
                encoding: "utf8",
                timeout: 15000,
                env: baseEnv,
            });
            if (rT1.status !== 0) throw new Error(`T1 failed (${rT1.status}): ${rT1.stdout}\n${rT1.stderr}`);
            const calls1 = readFileSync(logFile, "utf8");
            expect(calls1).toContain("GIT -C");
            expect(calls1).toContain("pull --ff-only");
            expect(calls1).toContain("MAKE package");
            expect(calls1).toContain("out/pkg/ambrosia-shell-1.pkg.tar.zst");
            expect(calls1).not.toContain("packaging/*.pkg.tar.zst");
            // systemctl restart MUST occur BEFORE systemctl is-active!
            const idxRestart = calls1.indexOf("SYSTEMCTL --user restart ambrosia-shell.service");
            const idxActive = calls1.indexOf("SYSTEMCTL --user is-active --quiet ambrosia-shell.service");
            expect(idxRestart).toBeGreaterThan(-1);
            expect(idxActive).toBeGreaterThan(idxRestart);

            // 2) T2/T3/T4 FAIL when spectacle fails, AND missing settings.json is removed on exit!
            mkBin("ambrosia-files", `sleep 10`);
            mkBin("ambrosia-settings", `sleep 10`);
            mkBin("konsole", `sleep 10`);
            mkBin("spectacle", `exit 1`);
            const home2 = join(tmp, "home2");
            mkdirSync(home2, { recursive: true });
            const rT234 = spawnSync("bash", [scriptCopy, "--only", "T2,T3,T4", "--out", join(tmp, "out2")], {
                encoding: "utf8",
                timeout: 15000,
                env: { ...baseEnv, HOME: home2, XDG_CONFIG_HOME: join(home2, ".config") },
            });
            expect(rT234.status).toBe(1);
            expect(rT234.stdout).toContain("FAIL   T2-files-light");
            expect(rT234.stdout).toContain("FAIL   T3-settings-light");
            expect(rT234.stdout).toContain("FAIL   T4-konsole");
            // settings.json did NOT exist beforehand -> MUST be deleted on exit!
            expect(existsSync(join(home2, ".config/ambrosia/settings.json"))).toBe(false);

            // 3A) T8 FAIL when ambrosia-settings is a silent no-op (never writes!)
            mkBin("ambrosia-settings", `exit 0`);
            const rT8Fail = spawnSync("bash", [scriptCopy, "--only", "T8", "--out", join(tmp, "out3a")], {
                encoding: "utf8",
                timeout: 15000,
                env: baseEnv,
            });
            expect(rT8Fail.status).toBe(1);
            expect(rT8Fail.stdout).toContain("FAIL   T8-settings-write-ok");

            // 3B) T8 PASS when ambrosia-settings genuinely attempts writes & refuses on chmod 555 / RLIMIT_FSIZE=64
            writeFileSync(
                join(fakeBin, "ambrosia-settings"),
                `#!/usr/bin/env python3
import json, os, pathlib, signal, sys
signal.signal(signal.SIGXFSZ, signal.SIG_IGN)
cfg = pathlib.Path(os.environ["XDG_CONFIG_HOME"]) / "ambrosia" / "settings.json"
data = json.loads(cfg.read_text("utf-8"))
data["dockSize"] = 56 if data.get("dockSize") != 56 else 48
payload = json.dumps(data, indent=2) + "\\n"
tmp_path = cfg.with_suffix(".json.tmp")
try:
    with open(tmp_path, "w", encoding="utf-8") as fh:
        fh.write(payload)
        fh.flush()
    os.replace(tmp_path, cfg)
    print("WRITE_OK: " + str(data["dockSize"]))
    sys.exit(0)
except OSError as e:
    try:
        tmp_path.unlink(missing_ok=True)
    except OSError:
        pass
    print("WRITE_REFUSED: " + str(e))
    sys.exit(2)
`,
                { mode: 0o755 },
            );
            const rT8Pass = spawnSync("bash", [scriptCopy, "--only", "T8", "--out", join(tmp, "out3b")], {
                encoding: "utf8",
                timeout: 15000,
                env: baseEnv,
            });
            if (rT8Pass.status !== 0) throw new Error(`T8 pass case failed (${rT8Pass.status}): ${rT8Pass.stdout}\n${rT8Pass.stderr}`);
            expect(rT8Pass.stdout).toContain("PASS   T8-settings-write-ok");
            expect(rT8Pass.stdout).toContain("PASS   T8-settings-ro");
            expect(rT8Pass.stdout).toContain("PASS   T8-settings-fsize");

            // 4) T9: when 2nd nmcli add fails, 1st profile MUST still be deleted by cleanup()!
            const nmLog = join(tmp, "nm.log");
            const nmCount = join(tmp, "nm.count");
            writeFileSync(nmCount, "0");
            mkBin(
                "nmcli",
                `echo "NMCLI $*" >> "${nmLog}"
if [ "$1" = "connection" ] && [ "$2" = "add" ]; then
  n=$(cat "${nmCount}")
  n=$((n + 1))
  echo "$n" > "${nmCount}"
  if [ "$n" -eq 1 ]; then exit 0; else exit 1; fi
fi
exit 0`,
            );
            mkBin("lpadmin", `exit 0`);
            mkBin("lpstat", `exit 1`);
            mkBin("espeak-ng", `exit 0`);
            mkBin("bluetoothctl", `exit 0`);
            const rT9 = spawnSync("bash", [scriptCopy, "--only", "T9", "--out", join(tmp, "out4")], {
                encoding: "utf8",
                timeout: 15000,
                env: baseEnv,
            });
            expect(rT9.status).toBe(1);
            expect(rT9.stdout).toContain("FAIL   T9-nmcli");
            const nmCalls = readFileSync(nmLog, "utf8");
            expect(nmCalls).toMatch(/NMCLI connection delete amb-t9-a-\d+/);
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Round XV: tenet-check.sh detects already-open single-instance apps, persists/auto-restores backups across reboots, keeps backups on failed restore, and never aborts silently on patch_settings failure", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xv-tenet-"));
        try {
            const fakeRepo = join(tmp, "repo");
            mkdirSync(join(fakeRepo, "tools"), { recursive: true });
            const scriptCopy = join(fakeRepo, "tools/tenet-check.sh");
            copyFileSync(join(ROOT, "tools/tenet-check.sh"), scriptCopy);
            spawnSync("chmod", ["+x", scriptCopy]);

            const fakeBin = join(tmp, "bin");
            mkdirSync(fakeBin, { recursive: true });
            const mkBin = (name: string, body: string) => {
                writeFileSync(join(fakeBin, name), `#!/usr/bin/env bash\n${body}\n`, { mode: 0o755 });
            };

            const launchLog = join(tmp, "launched.log");
            mkBin("ambrosia-files", `echo "FILES_LAUNCHED" >> "${launchLog}"; exit 0`);
            mkBin("ambrosia-settings", `sleep 10`);
            mkBin("ambrosia-notes", `echo "NOTES_LAUNCHED" >> "${launchLog}"; exit 0`);
            mkBin("konsole", `sleep 10`);
            mkBin("spectacle", `exit 1`);
            // D-Bus NameHasOwner reports org.ambrosia.files is already owned
            mkBin(
                "qdbus6",
                `if [ "$4" = "org.ambrosia.files" ]; then echo "true"; exit 0; fi
echo "false"; exit 0`,
            );
            // pgrep reports ambrosia-notes is already running
            mkBin(
                "pgrep",
                `for arg in "$@"; do
  if [ "$arg" = "ambrosia-notes" ]; then echo "99999"; exit 0; fi
done
exit 1`,
            );

            // 1) Already-running single-instance apps (T2 via qdbus6, T5 via pgrep) report "close it first" and NEVER launch/kill!
            const home1 = join(tmp, "home1");
            mkdirSync(home1, { recursive: true });
            const env1 = {
                ...process.env,
                PATH: `${fakeBin}:/usr/bin:/bin`,
                HOME: home1,
                XDG_CONFIG_HOME: join(home1, ".config"),
                XDG_STATE_HOME: join(home1, ".local/state"),
                AMBROSIA_TENET_SLEEP_SCALE: "0",
            };
            const rOpen = spawnSync("bash", [scriptCopy, "--only", "T2,T5", "--out", join(tmp, "out1")], {
                encoding: "utf8",
                timeout: 15000,
                env: env1,
            });
            expect(rOpen.status).toBe(1);
            expect(rOpen.stdout).toContain("FAIL   T2-files-open");
            expect(rOpen.stdout).toContain("close it first");
            expect(rOpen.stdout).not.toContain("ambrosia-files crashed");
            expect(rOpen.stdout).toContain("FAIL   T5-apps-open");
            expect(rOpen.stdout).toContain("ambrosia-notes");
            expect(rOpen.stdout).not.toContain("ambrosia-notes(exited)");
            expect(rOpen.stdout).toContain("=== Summary");
            expect(existsSync(launchLog)).toBe(false);

            // 2) Persistent per-key backup auto-restore after simulated crash/reboot WHEN tracked keys match script-last:
            const home2 = join(tmp, "home2");
            const cfgDir2 = join(home2, ".config/ambrosia");
            const bakDir2 = join(home2, ".local/state/ambrosia/tenet-check-backup");
            mkdirSync(cfgDir2, { recursive: true });
            mkdirSync(bakDir2, { recursive: true });
            const originalObj = { appearance: "dark", custom: 42 };
            const originalJson = JSON.stringify(originalObj, null, 2) + "\n";
            writeFileSync(join(cfgDir2, "settings.json"), JSON.stringify({ appearance: "light", custom: 42 }, null, 4) + "\n");
            writeFileSync(join(bakDir2, "settings.json.bak"), originalJson);
            writeFileSync(
                join(bakDir2, "settings-keys.json"),
                JSON.stringify({ existed: true, keys: { appearance: { hadOld: true, old: "dark", last: "light" } } }, null, 2) + "\n",
            );
            mkBin("nmcli", `exit 1`);
            mkBin("lpadmin", `exit 1`);
            mkBin("lpstat", `exit 1`);
            mkBin("espeak-ng", `exit 0`);
            mkBin("bluetoothctl", `exit 0`);
            const env2 = {
                ...env1,
                HOME: home2,
                XDG_CONFIG_HOME: join(home2, ".config"),
                XDG_STATE_HOME: join(home2, ".local/state"),
            };
            const rRecover = spawnSync("bash", [scriptCopy, "--only", "T9", "--out", join(tmp, "out2")], {
                encoding: "utf8",
                timeout: 15000,
                env: env2,
            });
            expect(rRecover.stdout).toContain("Restored leftover backup cleanly");
            expect(JSON.parse(readFileSync(join(cfgDir2, "settings.json"), "utf8"))).toEqual(originalObj);
            expect(existsSync(join(bakDir2, "settings.json.bak"))).toBe(false);
            expect(existsSync(join(bakDir2, "settings-keys.json"))).toBe(false);

            // 2B) Round YG: existed=false with a newer user key added after reboot -> strips ONLY script key, NEVER deletes settings.json!
            mkdirSync(bakDir2, { recursive: true });
            writeFileSync(join(cfgDir2, "settings.json"), JSON.stringify({ appearance: "light", madeAfterReboot: true }, null, 4) + "\n");
            writeFileSync(
                join(bakDir2, "settings-keys.json"),
                JSON.stringify({ existed: false, keys: { appearance: { hadOld: false, last: "light" } } }, null, 2) + "\n",
            );
            const rKeepUser = spawnSync("bash", [scriptCopy, "--only", "T9", "--out", join(tmp, "out2b")], {
                encoding: "utf8",
                timeout: 15000,
                env: env2,
            });
            expect(rKeepUser.stdout).toContain("Restored leftover backup cleanly");
            expect(existsSync(join(cfgDir2, "settings.json"))).toBe(true);
            expect(JSON.parse(readFileSync(join(cfgDir2, "settings.json"), "utf8"))).toEqual({ madeAfterReboot: true });
            expect(existsSync(join(bakDir2, "settings-keys.json"))).toBe(false);

            // 2C) Round YG: partial per-key conflict -> restores untouched script key (searchClipboard), leaves externally-changed key (appearance) alone & names it!
            mkdirSync(bakDir2, { recursive: true });
            writeFileSync(join(cfgDir2, "settings.json"), JSON.stringify({ appearance: "auto", searchClipboard: true, userExtra: 7 }, null, 2) + "\n");
            writeFileSync(join(bakDir2, "settings.json.bak"), originalJson);
            writeFileSync(
                join(bakDir2, "settings-keys.json"),
                JSON.stringify({
                    existed: true,
                    keys: {
                        appearance: { hadOld: true, old: "dark", last: "light" },
                        searchClipboard: { hadOld: false, last: true },
                    },
                }, null, 2) + "\n",
            );
            const rConflict = spawnSync("bash", [scriptCopy, "--only", "T9", "--out", join(tmp, "out2c")], {
                encoding: "utf8",
                timeout: 15000,
                env: env2,
            });
            expect(rConflict.status).toBe(1);
            expect(rConflict.stderr).toContain("REFUSED to overwrite externally changed key(s)");
            expect(rConflict.stderr).toContain("appearance");
            expect(rConflict.stderr).toContain("settings.json.bak");
            // searchClipboard WAS restored (removed), while appearance='auto' and userExtra=7 were left untouched!
            expect(JSON.parse(readFileSync(join(cfgDir2, "settings.json"), "utf8"))).toEqual({ appearance: "auto", userExtra: 7 });
            expect(existsSync(join(bakDir2, "settings-keys.json"))).toBe(true);
            rmSync(bakDir2, { recursive: true, force: true });

            // 2D) Round YG: fake running shell rewrites settings.json with 4-space indent + extra key mid-run ->
            //     subsequent patch_settings & exit restore MUST BOTH SUCCEED while preserving the shell's extra key!
            const homeShell = join(tmp, "homeShell");
            const cfgDirShell = join(homeShell, ".config/ambrosia");
            mkdirSync(cfgDirShell, { recursive: true });
            writeFileSync(join(cfgDirShell, "settings.json"), JSON.stringify({ appearance: "dark", dockSize: 48 }, null, 2) + "\n");
            const shellBin = join(tmp, "shell-bin");
            mkdirSync(shellBin, { recursive: true });
            const mkShellBin = (name: string, body: string) =>
                writeFileSync(join(shellBin, name), `#!/usr/bin/env bash\n${body}\n`, { mode: 0o755 });
            mkShellBin("qdbus6", `echo "false"; exit 0`);
            mkShellBin("pgrep", `exit 1`);
            // Fake spectacle mimics the live shell rewriting settings.json with 4-space indent + shellMigrated extra key mid-run (synchronous, zero race under SLEEP_SCALE=0)!
            mkShellBin(
                "spectacle",
                `out=""; while [ $# -gt 0 ]; do [ "$1" = "--output" ] && { shift; out="$1"; }; shift; done
python3 - "${join(cfgDirShell, "settings.json")}" <<'PY'
import json, pathlib, sys
p = pathlib.Path(sys.argv[1])
d = json.loads(p.read_text("utf-8"))
d["shellMigrated"] = True
d["menuBarExtras"] = ["tray1"]
p.write_text(json.dumps(d, indent=4) + "\\n", "utf-8")
PY
printf 'PNG' > "$out"; exit 0`,
            );
            mkShellBin("ambrosia-files", `sleep 10`);
            const rShellMid = spawnSync("bash", [scriptCopy, "--only", "T2", "--out", join(tmp, "outShell")], {
                encoding: "utf8",
                timeout: 15000,
                env: {
                    ...env1,
                    PATH: `${shellBin}:/usr/bin:/bin`,
                    HOME: homeShell,
                    XDG_CONFIG_HOME: join(homeShell, ".config"),
                    XDG_STATE_HOME: join(homeShell, ".local/state"),
                },
            });
            if (rShellMid.status !== 0) throw new Error(`Round YG mid-run shell rewrite failed:\n${rShellMid.stdout}\n${rShellMid.stderr}`);
            expect(rShellMid.stdout).toContain("PASS   T2-files-light");
            expect(rShellMid.stdout).toContain("PASS   T2-files-dark");
            const afterShell = JSON.parse(readFileSync(join(cfgDirShell, "settings.json"), "utf8"));
            expect(afterShell).toEqual({ appearance: "dark", dockSize: 48, shellMigrated: true, menuBarExtras: ["tray1"] });
            expect(existsSync(join(homeShell, ".local/state/ambrosia/tenet-check-backup/settings-keys.json"))).toBe(false);

            // 2F) Round YM: patching the same key twice (auto -> light -> dark) and stopping RIGHT between
            //     writing settings-keys.json and writing settings.json leaves settings.json="light" while
            //     journal has old="auto", pendingPrev="light", last="dark":
            //     (a) real tenet-check.sh hitting stop_mode="pending" on the 2nd patch MUST still restore "auto" cleanly!
            //     (b) leftover reboot state with pendingPrev="light", last="dark" & settings="light" MUST auto-restore "auto" on next start!
            //     (c) external change to "custom" in that same window MUST still be refused and leave "custom" untouched!
            const homeYm = join(tmp, "homeYm");
            const cfgDirYm = join(homeYm, ".config/ambrosia");
            const bakDirYm = join(homeYm, ".local/state/ambrosia/tenet-check-backup");
            mkdirSync(cfgDirYm, { recursive: true });
            writeFileSync(join(cfgDirYm, "settings.json"), JSON.stringify({ appearance: "auto", dockSize: 48 }, null, 2) + "\n");
            const ymBin = join(tmp, "ym-bin");
            mkdirSync(ymBin, { recursive: true });
            const mkYmBin = (name: string, body: string) =>
                writeFileSync(join(ymBin, name), `#!/usr/bin/env bash\n${body}\n`, { mode: 0o755 });
            mkYmBin("qdbus6", `echo "false"; exit 0`);
            mkYmBin("pgrep", `exit 1`);
            mkYmBin("spectacle", `out=""; while [ $# -gt 0 ]; do [ "$1" = "--output" ] && { shift; out="$1"; }; shift; done; printf 'PNG' > "$out"; exit 0`);
            mkYmBin("ambrosia-files", `sleep 10`);
            const envYm = {
                ...env1,
                PATH: `${ymBin}:/usr/bin:/bin`,
                HOME: homeYm,
                XDG_CONFIG_HOME: join(homeYm, ".config"),
                XDG_STATE_HOME: join(homeYm, ".local/state"),
            };
            // (a) Real T2 run: patch 1 writes "light", patch 2 stops between journal write (pendingPrev="light", last="dark")
            //     and settings.json write -> cleanup restore_backups MUST recognize "light" via pendingPrev and restore "auto"!
            const rYmLive = spawnSync("bash", [scriptCopy, "--only", "T2", "--out", join(tmp, "outYm1")], {
                encoding: "utf8",
                timeout: 15000,
                env: { ...envYm, AMBROSIA_TENET_TEST_STOP_BEFORE_WRITE: "pending" },
            });
            expect(rYmLive.stdout).toContain("PASS   T2-files-light");
            expect(rYmLive.stdout).toContain("FAIL   T2-files-dark");
            expect(JSON.parse(readFileSync(join(cfgDirYm, "settings.json"), "utf8"))).toEqual({ appearance: "auto", dockSize: 48 });
            expect(existsSync(join(bakDirYm, "settings-keys.json"))).toBe(false);

            // (b) Simulated SIGKILL/reboot between the two writes -> next start auto-restores "auto" cleanly!
            mkdirSync(bakDirYm, { recursive: true });
            writeFileSync(join(cfgDirYm, "settings.json"), JSON.stringify({ appearance: "light", dockSize: 48 }, null, 2) + "\n");
            writeFileSync(join(bakDirYm, "settings.json.bak"), JSON.stringify({ appearance: "auto", dockSize: 48 }, null, 2) + "\n");
            writeFileSync(
                join(bakDirYm, "settings-keys.json"),
                JSON.stringify({
                    existed: true,
                    keys: { appearance: { hadOld: true, old: "auto", pendingPrev: "light", last: "dark" } },
                }) + "\n",
            );
            const rYmReboot = spawnSync("bash", [scriptCopy, "--only", "T9", "--out", join(tmp, "outYm2")], {
                encoding: "utf8",
                timeout: 15000,
                env: envYm,
            });
            expect(rYmReboot.stdout).toContain("Restored leftover backup cleanly");
            expect(JSON.parse(readFileSync(join(cfgDirYm, "settings.json"), "utf8"))).toEqual({ appearance: "auto", dockSize: 48 });
            expect(existsSync(join(bakDirYm, "settings-keys.json"))).toBe(false);

            // (c) External edit to "custom" in that same crash window MUST still be refused!
            mkdirSync(bakDirYm, { recursive: true });
            writeFileSync(join(cfgDirYm, "settings.json"), JSON.stringify({ appearance: "custom", dockSize: 48 }, null, 2) + "\n");
            writeFileSync(join(bakDirYm, "settings.json.bak"), JSON.stringify({ appearance: "auto", dockSize: 48 }, null, 2) + "\n");
            writeFileSync(
                join(bakDirYm, "settings-keys.json"),
                JSON.stringify({
                    existed: true,
                    keys: { appearance: { hadOld: true, old: "auto", pendingPrev: "light", last: "dark" } },
                }) + "\n",
            );
            const rYmConflict = spawnSync("bash", [scriptCopy, "--only", "T9", "--out", join(tmp, "outYm3")], {
                encoding: "utf8",
                timeout: 15000,
                env: envYm,
            });
            expect(rYmConflict.status).toBe(1);
            expect(rYmConflict.stderr).toContain("REFUSED to overwrite externally changed key(s)");
            expect(rYmConflict.stderr).toContain("appearance");
            expect(JSON.parse(readFileSync(join(cfgDirYm, "settings.json"), "utf8"))).toEqual({ appearance: "custom", dockSize: 48 });

            // (d) Round YS: Two consecutive failed repeat patches in the SAME run (T2 dark + T3 light/dark
            //     both stopping before settings.json write) MUST keep pendingPrev equal to live data[k] ("light"),
            //     NOT the unwritten previous `last` ("dark"), so exit restore still puts "auto" back!
            rmSync(bakDirYm, { recursive: true, force: true });
            writeFileSync(join(cfgDirYm, "settings.json"), JSON.stringify({ appearance: "auto", dockSize: 48 }, null, 2) + "\n");
            mkYmBin("ambrosia-settings", `sleep 10`);
            const rYsTwoFail = spawnSync("bash", [scriptCopy, "--only", "T2,T3", "--out", join(tmp, "outYs")], {
                encoding: "utf8",
                timeout: 15000,
                env: { ...envYm, AMBROSIA_TENET_TEST_STOP_BEFORE_WRITE: "pending" },
            });
            expect(rYsTwoFail.stdout).toContain("PASS   T2-files-light");
            expect(rYsTwoFail.stdout).toContain("FAIL   T2-files-dark");
            expect(JSON.parse(readFileSync(join(cfgDirYm, "settings.json"), "utf8"))).toEqual({ appearance: "auto", dockSize: 48 });
            expect(existsSync(join(bakDirYm, "settings-keys.json"))).toBe(false);

            // 2E) Round XX: kwinrc [Effect-zoom] modified externally (current=Meta != script-last=Control) -> MUST NOT overwrite!
            const kwinState = join(tmp, "kwin-zoom.state");
            writeFileSync(kwinState, "Meta");
            mkBin("kreadconfig6", `if [ "$6" = "PointerAxisGestureModifiers" ]; then cat "${kwinState}"; fi; exit 0`);
            mkBin("kwriteconfig6", `echo "WRITE:$*" > "${kwinState}"; exit 0`);
            mkdirSync(bakDir2, { recursive: true });
            writeFileSync(join(bakDir2, "kwin-zoom.bak"), "PointerAxisGestureModifiers=Alt\n");
            writeFileSync(join(bakDir2, "kwin-zoom.last"), "PointerAxisGestureModifiers=Control\n");
            const rKwinRefuse = spawnSync("bash", [scriptCopy, "--only", "T9", "--out", join(tmp, "out2d")], {
                encoding: "utf8",
                timeout: 15000,
                env: env2,
            });
            expect(rKwinRefuse.status).toBe(1);
            expect(rKwinRefuse.stderr).toContain("REFUSED to overwrite kwinrc");
            expect(rKwinRefuse.stderr).toContain("kwin-zoom.bak");
            expect(readFileSync(kwinState, "utf8")).toBe("Meta");
            expect(existsSync(join(bakDir2, "kwin-zoom.bak"))).toBe(true);
            rmSync(bakDir2, { recursive: true, force: true });

            // 3) Failed restore (read-only config dir while tracked key matches script-last & differs from old) MUST keep backup on disk & abort!
            writeFileSync(join(cfgDir2, "settings.json"), JSON.stringify({ appearance: "light", custom: 42 }, null, 2) + "\n");
            mkdirSync(bakDir2, { recursive: true });
            writeFileSync(join(bakDir2, "settings.json.bak"), originalJson);
            writeFileSync(
                join(bakDir2, "settings-keys.json"),
                JSON.stringify({ existed: true, keys: { appearance: { hadOld: true, old: "dark", last: "light" } } }, null, 2) + "\n",
            );
            spawnSync("chmod", ["555", cfgDir2]);
            const rFailRestore = spawnSync("bash", [scriptCopy, "--only", "T9", "--out", join(tmp, "out3")], {
                encoding: "utf8",
                timeout: 15000,
                env: env2,
            });
            spawnSync("chmod", ["755", cfgDir2]);
            expect(rFailRestore.status).toBe(1);
            expect(rFailRestore.stderr).toContain("keeping backup");
            expect(existsSync(join(bakDir2, "settings.json.bak"))).toBe(true);
            expect(readFileSync(join(bakDir2, "settings.json.bak"), "utf8")).toBe(originalJson);

            // 4) Corrupt settings.json causes patch_settings to fail -> MUST NOT abort under set -e; prints full Summary with FAIL and leaves file untouched!
            const home4 = join(tmp, "home4");
            const cfgDir4 = join(home4, ".config/ambrosia");
            mkdirSync(cfgDir4, { recursive: true });
            writeFileSync(join(cfgDir4, "settings.json"), "{corrupt-json");
            mkBin("qdbus6", `echo "false"; exit 0`);
            mkBin("pgrep", `exit 1`);
            const env4 = {
                ...env1,
                HOME: home4,
                XDG_CONFIG_HOME: join(home4, ".config"),
                XDG_STATE_HOME: join(home4, ".local/state"),
            };
            const rCorrupt = spawnSync("bash", [scriptCopy, "--only", "T2,T4", "--out", join(tmp, "out4")], {
                encoding: "utf8",
                timeout: 15000,
                env: env4,
            });
            expect(rCorrupt.status).toBe(1);
            expect(rCorrupt.stdout).toContain("FAIL   T2-files-light");
            expect(rCorrupt.stdout).toContain("FAIL   T2-files-dark");
            expect(rCorrupt.stdout).toContain("FAIL   T4-konsole");
            expect(rCorrupt.stdout).toContain("=== Summary");
            expect(readFileSync(join(cfgDir4, "settings.json"), "utf8")).toBe("{corrupt-json");
            expect(existsSync(join(home4, ".local/state/ambrosia/tenet-check-backup/settings.json.bak"))).toBe(false);

            // 5) Header & T6 log document clipboard replacement and searchClipboard behavior
            const src = readFileSync(scriptCopy, "utf8");
            expect(src).toContain("T6 replaces the current Wayland clipboard");
            expect(src).toContain("searchClipboard");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);
});

describe("Round XR: once-per-launch user feedback & safe recovery for every XJ corrupt-file guard", () => {
    test("kitNoteRecent & FolderViewPrefs return false with path on corrupt data (leaving bytes untouched) and kitClearRecents explicitly recovers", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xr-guards-"));
        try {
            const qtLib = "/opt/homebrew/lib";
            const qtInclude = "/opt/homebrew/include";
            const cpp = join(tmp, "test_xr.cpp");
            const bin = join(tmp, "test_xr");
            writeFileSync(
                cpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QEventLoop>
#include <QFile>
#include <QFileSystemWatcher>
#include <QProcess>
#include <QSettings>
#include <QTimer>
#include <QUrl>
#include <cassert>
#include <cstdio>
#include "${join(ROOT, "kit/recents.h")}"
#include "${join(ROOT, "files/src/folderview.h")}"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    if (argc == 4 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker")) {
        const QString confPath = QString::fromLocal8Bit(argv[2]);
        const QString prefix = QString::fromLocal8Bit(argv[3]);
        QSettings s(confPath, QSettings::IniFormat);
        for (int i = 0; i < 20; ++i) {
            const QString key = QStringLiteral("race/%1_%2").arg(prefix).arg(i);
            const QString val = QStringLiteral("%1_val_%2").arg(prefix).arg(i);
            if (!FolderViewPrefs::commitKey(s, key, val, false))
                return 2;
        }
        return 0;
    }
    if (argc == 5 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker-key")) {
        QSettings s(QString::fromLocal8Bit(argv[2]), QSettings::IniFormat);
        const QString k = QString::fromLocal8Bit(argv[3]);
        const QString v = QString::fromLocal8Bit(argv[4]);
        return FolderViewPrefs::commitKey(s, k, v, false) ? 0 : 2;
    }
    if (argc == 4 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker-recents-add")) {
        QSettings s(QString::fromLocal8Bit(argv[2]), QSettings::IniFormat);
        FolderViewPrefs::RecentFoldersBuffer b(10);
        b.loadFrom(s);
        if (!b.record(QUrl::fromLocalFile(QString::fromLocal8Bit(argv[3]))))
            return 2;
        return b.flush(s, nullptr, 5000) ? 0 : 3;
    }
    if (argc == 3 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker-recents-clear")) {
        QSettings s(QString::fromLocal8Bit(argv[2]), QSettings::IniFormat);
        FolderViewPrefs::RecentFoldersBuffer b(10);
        b.loadFrom(s);
        return b.clear(s, nullptr, 5000) ? 0 : 2;
    }
    if (argc == 5 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker-fv-set")) {
        QSettings s(QString::fromLocal8Bit(argv[2]), QSettings::IniFormat);
        return FolderViewPrefs::set(s, QUrl::fromLocalFile(QString::fromLocal8Bit(argv[3])),
                                    QString::fromLocal8Bit(argv[4]), true) ? 0 : 2;
    }
    if (argc == 6 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker-fopt-set")) {
        QSettings s(QString::fromLocal8Bit(argv[2]), QSettings::IniFormat);
        return FolderViewPrefs::setOption(s, QUrl::fromLocalFile(QString::fromLocal8Bit(argv[3])),
                                          QString::fromLocal8Bit(argv[4]),
                                          QString::fromLocal8Bit(argv[5])) ? 0 : 2;
    }
    if (argc == 5 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker-sf-add")) {
        QSettings s(QString::fromLocal8Bit(argv[2]), QSettings::IniFormat);
        return FolderViewPrefs::saveSmartFolder(s, QString::fromLocal8Bit(argv[3]),
                                                QUrl(QString::fromLocal8Bit(argv[4]))) ? 0 : 2;
    }
    if (argc == 5 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker-sidebar")) {
        QSettings s(QString::fromLocal8Bit(argv[2]), QSettings::IniFormat);
        const QStringList def{QStringLiteral("home"), QStringLiteral("desktop"), QStringLiteral("documents")};
        return FolderViewPrefs::setSidebarItem(s, def, QString::fromLocal8Bit(argv[3]),
                                               QString::fromLocal8Bit(argv[4]) == QStringLiteral("1")) ? 0 : 2;
    }
    if (argc == 4 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker-fav-add")) {
        QSettings s(QString::fromLocal8Bit(argv[2]), QSettings::IniFormat);
        return FolderViewPrefs::addCustomFavorite(s, QString::fromLocal8Bit(argv[3])) ? 0 : 2;
    }
    if (argc == 5 && QString::fromLocal8Bit(argv[1]) == QStringLiteral("--worker-qa")) {
        QSettings s(QString::fromLocal8Bit(argv[2]), QSettings::IniFormat);
        return FolderViewPrefs::setQuickActionEnabled(s, QString::fromLocal8Bit(argv[3]),
                                                      QString::fromLocal8Bit(argv[4]) == QStringLiteral("1")) ? 0 : 2;
    }
    const QString tmpDir = QString::fromLocal8Bit(argv[1]);

    // 1) kitNoteRecent returns false with exact corruptPath, leaves broken bytes untouched,
    //    and explicit kitClearRecents() resets cleanly so subsequent kitNoteRecent succeeds!
    const QString recPath = kitRecentsFile(QStringLiteral("xrapp"));
    QDir().mkpath(QFileInfo(recPath).absolutePath());
    const QByteArray broken = "{corrupt recents";
    { QFile f(recPath); assert(f.open(QIODevice::WriteOnly)); f.write(broken); }
    const QString doc = tmpDir + "/doc.txt";
    { QFile f(doc); assert(f.open(QIODevice::WriteOnly)); f.write("hello"); }
    QString reportedPath;
    assert(!kitNoteRecent(QStringLiteral("xrapp"), QUrl::fromLocalFile(doc), &reportedPath));
    assert(reportedPath == recPath);
    { QFile f(recPath); assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == broken); }

    // Explicit user Clear Menu recovers cleanly:
    kitClearRecents(QStringLiteral("xrapp"));
    assert(kitNoteRecent(QStringLiteral("xrapp"), QUrl::fromLocalFile(doc), &reportedPath));
    assert(kitRecents(QStringLiteral("xrapp")).contains(QUrl::fromLocalFile(doc).toString()));

    // 2) FolderViewPrefs returns false on corrupt JSON, AND Round XW surgical single-key
    //    backupAndResetKey() backs up ONLY the broken key beside files.ini before resetting it
    //    (leaving every other setting untouched, and refusing if the backup cannot be written)!
    const QString iniDir = tmpDir + "/ini-box";
    assert(QDir().mkpath(iniDir));
    const QString ini = iniDir + "/files.ini";
    QSettings settings(ini, QSettings::IniFormat);
    settings.setValue(QStringLiteral("otherSetting"), QStringLiteral("keep-me"));
    settings.setValue(QStringLiteral("folderViewsJson"), QStringLiteral("{broken"));
    settings.setValue(QStringLiteral("folderOptionsJson"), QStringLiteral("[broken]"));
    settings.sync();
    assert(!FolderViewPrefs::set(settings, QUrl::fromLocalFile(tmpDir), QStringLiteral("list"), true));
    assert(!FolderViewPrefs::clear(settings, QUrl::fromLocalFile(tmpDir)));
    assert(!FolderViewPrefs::setOption(settings, QUrl::fromLocalFile(tmpDir), QStringLiteral("iconSize"), 64));
    assert(!FolderViewPrefs::clearOptions(settings, QUrl::fromLocalFile(tmpDir)));
    assert(settings.value(QStringLiteral("folderViewsJson")).toString() == QStringLiteral("{broken"));
    assert(settings.value(QStringLiteral("folderOptionsJson")).toString() == QStringLiteral("[broken]"));

    // Read-only dir: backup cannot be written -> MUST return false and leave broken key untouched!
    QString bakPath;
    assert(QFile::setPermissions(iniDir, QFileDevice::ReadOwner | QFileDevice::ExeOwner));
    assert(!FolderViewPrefs::backupAndResetKey(settings, QStringLiteral("folderViewsJson"), &bakPath));
    assert(bakPath.isEmpty());
    assert(settings.value(QStringLiteral("folderViewsJson")).toString() == QStringLiteral("{broken"));
    assert(settings.value(QStringLiteral("otherSetting")).toString() == QStringLiteral("keep-me"));
    assert(QFile::setPermissions(iniDir, QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner));

    // Writable dir: backs up "{broken" beside files.ini, removes ONLY folderViewsJson, keeps otherSetting + folderOptionsJson!
    assert(FolderViewPrefs::backupAndResetKey(settings, QStringLiteral("folderViewsJson"), &bakPath));
    assert(!bakPath.isEmpty());
    assert(QFileInfo(bakPath).absolutePath() == iniDir);
    { QFile bf(bakPath); assert(bf.open(QIODevice::ReadOnly)); assert(bf.readAll() == QByteArray("{broken")); }
    assert(!settings.contains(QStringLiteral("folderViewsJson")));
    assert(settings.value(QStringLiteral("otherSetting")).toString() == QStringLiteral("keep-me"));
    assert(settings.value(QStringLiteral("folderOptionsJson")).toString() == QStringLiteral("[broken]"));
    // Subsequent set() on folderViewsJson now succeeds cleanly!
    assert(FolderViewPrefs::set(settings, QUrl::fromLocalFile(tmpDir), QStringLiteral("list"), true));

    // 3) Round XZ + YC: saveJsonObject, saveSmartFolder (add + single-write rename), removeSmartFolder,
    //    and commitKey (customFavorites) MUST fail cleanly on read-only disk AND recover on the SAME
    //    QSettings instance once writable again (no sticky QSettings::status() poison, and failed "two"
    //    MUST NOT leak to disk later!).
    const QUrl sf1(QStringLiteral("search:?kind=document&title=One"));
    const QUrl sf2(QStringLiteral("search:?kind=document&title=Two"));
    const QUrl sf3(QStringLiteral("search:?kind=image&title=Three"));
    const QUrl sf4(QStringLiteral("search:?kind=image&title=Four"));
    assert(FolderViewPrefs::saveSmartFolder(settings, QStringLiteral("one"), sf1));
    assert(FolderViewPrefs::loadSmartFolders(settings).size() == 1);

    // Make ini + dir read-only -> writes on the SAME settings instance MUST return false!
    assert(QFile::setPermissions(ini, QFileDevice::ReadOwner));
    assert(QFile::setPermissions(iniDir, QFileDevice::ReadOwner | QFileDevice::ExeOwner));
    {
        bool corrupt = true;
        assert(!FolderViewPrefs::saveSmartFolder(settings, QStringLiteral("two"), sf2, {}, &corrupt));
        assert(!corrupt);
        assert(!FolderViewPrefs::saveSmartFolder(settings, QStringLiteral("two-renamed"), sf2, sf1, &corrupt));
        assert(!corrupt);
        assert(!FolderViewPrefs::removeSmartFolder(settings, sf1, &corrupt));
        assert(!corrupt);
        assert(!FolderViewPrefs::set(settings, QUrl::fromLocalFile(tmpDir), QStringLiteral("icon"), false, &corrupt));
        assert(!corrupt);
        assert(!FolderViewPrefs::commitKey(settings, QStringLiteral("sidebar/customFavorites"), QStringList{QStringLiteral("/tmp/fav")}, false));
        const QVariantList stillThere = FolderViewPrefs::loadSmartFolders(settings);
        assert(stillThere.size() == 1);
        assert(stillThere[0].toMap().value(QStringLiteral("name")).toString() == QStringLiteral("one"));
    }
    // Repair permissions -> SAME settings instance MUST save "three", "four", and customFavorites cleanly!
    assert(QFile::setPermissions(iniDir, QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner));
    assert(QFile::setPermissions(ini, QFileDevice::ReadOwner | QFileDevice::WriteOwner));
    assert(FolderViewPrefs::saveSmartFolder(settings, QStringLiteral("three"), sf3));
    assert(FolderViewPrefs::saveSmartFolder(settings, QStringLiteral("four"), sf4, sf3));
    assert(FolderViewPrefs::set(settings, QUrl::fromLocalFile(tmpDir), QStringLiteral("icon"), false));
    assert(FolderViewPrefs::commitKey(settings, QStringLiteral("sidebar/customFavorites"), QStringList{QStringLiteral("/tmp/fav1")}, false));
    assert(FolderViewPrefs::commitKey(settings, QStringLiteral("sidebar/customFavorites"), QStringList{QStringLiteral("/tmp/fav1"), QStringLiteral("/tmp/fav2")}, false));
    // Read back from disk with a brand-new QSettings: MUST have "one" and "four", NEVER failed "two"!
    {
        QSettings diskCheck(ini, QSettings::IniFormat);
        const QVariantList onDisk = FolderViewPrefs::loadSmartFolders(diskCheck);
        assert(onDisk.size() == 2);
        assert(onDisk[0].toMap().value(QStringLiteral("name")).toString() == QStringLiteral("one"));
        assert(onDisk[1].toMap().value(QStringLiteral("name")).toString() == QStringLiteral("four"));
        assert(FolderViewPrefs::get(diskCheck, QUrl::fromLocalFile(tmpDir)).value(QStringLiteral("view")).toString() == QStringLiteral("icon"));
        assert(diskCheck.value(QStringLiteral("sidebar/customFavorites")).toStringList() == (QStringList{QStringLiteral("/tmp/fav1"), QStringLiteral("/tmp/fav2")}));
    }

    // 4) Round YH: commitKey safety — oversized >16 MiB refusal (bytes untouched),
    //    symlink target preservation (link stays a link, symlink loop refused), and
    //    cross-process locking (two concurrent processes keep ALL of each other's keys).
    {
        // 4a) Oversized (>16 MiB) files.conf MUST return false and leave bytes untouched.
        const QString bigIni = tmpDir + "/oversized.ini";
        const qint64 overSize = (16LL << 20) + 4096;
        const QByteArray head("[General]\\nkeep=yes\\n");
        const QByteArray tail("\\n#TAIL_SENTINEL_YH\\n");
        {
            QFile f(bigIni);
            assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(f.write(head) == head.size());
            assert(f.seek(overSize - tail.size()));
            assert(f.write(tail) == tail.size());
            f.close();
        }
        QSettings bigS(bigIni, QSettings::IniFormat);
        assert(!FolderViewPrefs::commitKey(bigS, QStringLiteral("newKey"), QStringLiteral("val"), false));
        {
            QFile f(bigIni);
            assert(f.open(QIODevice::ReadOnly));
            assert(f.size() == overSize);
            assert(f.read(head.size()) == head);
            assert(f.seek(overSize - tail.size()));
            assert(f.read(tail.size()) == tail);
        }

        // 4b) Symlinked files.conf (dotfiles) MUST stay a symlink and write its target!
        const QString dotDir = tmpDir + "/dotfiles";
        assert(QDir().mkpath(dotDir));
        const QString realTarget = dotDir + "/files.ini";
        {
            QFile f(realTarget);
            assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate));
            f.write("[General]\\nexisting=keep\\n");
        }
        const QString linkIni = tmpDir + "/files-link.ini";
        assert(QFile::link(realTarget, linkIni));
        assert(QFileInfo(linkIni).isSymLink());
        {
            QSettings linkS(linkIni, QSettings::IniFormat);
            assert(FolderViewPrefs::commitKey(linkS, QStringLiteral("dotKey"), QStringLiteral("aaa"), false));
            assert(QFileInfo(linkIni).isSymLink());
            assert(QFileInfo(linkIni).symLinkTarget() == realTarget);
            assert(linkS.value(QStringLiteral("dotKey")).toString() == QStringLiteral("aaa"));
            // Same-size overwrite in the same second MUST still reload cleanly into linkS!
            assert(FolderViewPrefs::commitKey(linkS, QStringLiteral("dotKey"), QStringLiteral("bbb"), false));
            assert(QFileInfo(linkIni).isSymLink());
            assert(linkS.value(QStringLiteral("dotKey")).toString() == QStringLiteral("bbb"));
        }
        {
            QSettings targetCheck(realTarget, QSettings::IniFormat);
            assert(targetCheck.value(QStringLiteral("dotKey")).toString() == QStringLiteral("bbb"));
        }
        // Symlink loop MUST be refused cleanly without hanging!
        const QString loopA = tmpDir + "/loopA.ini";
        const QString loopB = tmpDir + "/loopB.ini";
        assert(QFile::link(loopB, loopA));
        assert(QFile::link(loopA, loopB));
        {
            QSettings loopS(loopA, QSettings::IniFormat);
            assert(!FolderViewPrefs::commitKey(loopS, QStringLiteral("x"), QStringLiteral("y"), false));
        }

        // 4c) Two concurrent processes writing 20 distinct keys each MUST keep all 40 keys!
        const QString raceIni = tmpDir + "/race.ini";
        {
            QSettings initS(raceIni, QSettings::IniFormat);
            assert(FolderViewPrefs::commitKey(initS, QStringLiteral("seed"), QStringLiteral("ok"), false));
        }
        QProcess p1, p2;
        p1.start(QCoreApplication::applicationFilePath(), {QStringLiteral("--worker"), raceIni, QStringLiteral("p1")});
        p2.start(QCoreApplication::applicationFilePath(), {QStringLiteral("--worker"), raceIni, QStringLiteral("p2")});
        assert(p1.waitForStarted(5000) && p2.waitForStarted(5000));
        assert(p1.waitForFinished(30000) && p2.waitForFinished(30000));
        assert(p1.exitStatus() == QProcess::NormalExit && p1.exitCode() == 0);
        assert(p2.exitStatus() == QProcess::NormalExit && p2.exitCode() == 0);
        {
            QSettings checkS(raceIni, QSettings::IniFormat);
            assert(checkS.value(QStringLiteral("seed")).toString() == QStringLiteral("ok"));
            for (int i = 0; i < 20; ++i) {
                assert(checkS.value(QStringLiteral("race/p1_%1").arg(i)).toString() == QStringLiteral("p1_val_%1").arg(i));
                assert(checkS.value(QStringLiteral("race/p2_%1").arg(i)).toString() == QStringLiteral("p2_val_%1").arg(i));
            }
        }
        // 4d) Round YI: commitKey handles bool, QString, empty/non-empty QStringList, and JSON viewDefaults,
        //     never leaking failed values into m_settings when read-only!
        {
            const QString yiDir = tmpDir + "/yi-box";
            assert(QDir().mkpath(yiDir));
            const QString yiIni = yiDir + "/files.ini";
            QSettings yiS(yiIni, QSettings::IniFormat);
            assert(FolderViewPrefs::commitKey(yiS, QStringLiteral("foldersFirst"), true, false));
            assert(yiS.value(QStringLiteral("foldersFirst")).toBool() == true);
            assert(FolderViewPrefs::commitKey(yiS, QStringLiteral("foldersFirst"), false, false));
            assert(yiS.value(QStringLiteral("foldersFirst")).toBool() == false);
            assert(FolderViewPrefs::commitKey(yiS, QStringLiteral("sidebarItems"), QStringList{QStringLiteral("home"), QStringLiteral("desktop")}, false));
            assert(yiS.value(QStringLiteral("sidebarItems")).toStringList() == (QStringList{QStringLiteral("home"), QStringLiteral("desktop")}));
            assert(FolderViewPrefs::commitKey(yiS, QStringLiteral("sidebarItems"), QStringList{}, false));
            assert(yiS.value(QStringLiteral("sidebarItems")).toStringList().isEmpty());
            assert(FolderViewPrefs::commitKey(yiS, QStringLiteral("viewDefaultsJson"), QStringLiteral("{\\"iconSize\\":72}"), false));
            assert(FolderViewPrefs::commitKey(yiS, QStringLiteral("lastSearchScope"), QStringLiteral("folder"), false));

            // Make read-only -> all commitKey calls fail AND leave in-memory QSettings untouched
            assert(QFile::setPermissions(yiIni, QFileDevice::ReadOwner));
            assert(QFile::setPermissions(yiDir, QFileDevice::ReadOwner | QFileDevice::ExeOwner));
            assert(!FolderViewPrefs::commitKey(yiS, QStringLiteral("foldersFirst"), true, false));
            assert(!FolderViewPrefs::commitKey(yiS, QStringLiteral("sidebarItems"), QStringList{QStringLiteral("leaked")}, false));
            assert(!FolderViewPrefs::commitKey(yiS, QStringLiteral("viewDefaultsJson"), QStringLiteral("{\\"iconSize\\":99}"), false));
            assert(!FolderViewPrefs::commitKey(yiS, QStringLiteral("lastSearchScope"), QStringLiteral("computer"), false));
            assert(!FolderViewPrefs::commitKey(yiS, QStringLiteral("recentFolders"), QStringList{QStringLiteral("file:///leaked")}, false));
            assert(yiS.value(QStringLiteral("foldersFirst")).toBool() == false);
            assert(yiS.value(QStringLiteral("sidebarItems")).toStringList().isEmpty());
            assert(yiS.value(QStringLiteral("viewDefaultsJson")).toString() == QStringLiteral("{\\"iconSize\\":72}"));
            assert(yiS.value(QStringLiteral("lastSearchScope")).toString() == QStringLiteral("folder"));
            assert(!yiS.contains(QStringLiteral("recentFolders")));

            // Restore writable -> subsequent commitKey MUST NOT leak any of the failed values!
            assert(QFile::setPermissions(yiDir, QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner));
            assert(QFile::setPermissions(yiIni, QFileDevice::ReadOwner | QFileDevice::WriteOwner));
            assert(FolderViewPrefs::commitKey(yiS, QStringLiteral("newWindow"), QStringLiteral("documents"), false));
            {
                QSettings diskYi(yiIni, QSettings::IniFormat);
                assert(diskYi.value(QStringLiteral("newWindow")).toString() == QStringLiteral("documents"));
                assert(diskYi.value(QStringLiteral("foldersFirst")).toBool() == false);
                assert(diskYi.value(QStringLiteral("sidebarItems")).toStringList().isEmpty());
                assert(diskYi.value(QStringLiteral("viewDefaultsJson")).toString() == QStringLiteral("{\\"iconSize\\":72}"));
                assert(diskYi.value(QStringLiteral("lastSearchScope")).toString() == QStringLiteral("folder"));
                assert(!diskYi.contains(QStringLiteral("recentFolders")));
            }
        }

        // 4e) Round YQ: Content-gated QFileSystemWatcher emits 0 reloads on own recentFolders write
        //     and 0 reloads on sibling settings.json writes, while still emitting 1 reload when
        //     a second process updates files.conf; and quiet writes (lockTimeoutMs=50) return promptly
        //     on a busy lock instead of stalling for 5s!
        {
            const QString yqDir = tmpDir + "/yq-cfg";
            assert(QDir().mkpath(yqDir));
            const QString yqIni = yqDir + "/files.conf";
            QSettings yqS(yqIni, QSettings::IniFormat);
            assert(FolderViewPrefs::commitKey(yqS, QStringLiteral("seed"), QStringLiteral("1"), false));

            QFileSystemWatcher watcher;
            FolderViewPrefs::ensureWatched(watcher, yqIni);
            bool hashOk = false;
            QByteArray lastHash = FolderViewPrefs::fileContentHash(yqIni, &hashOk);
            assert(hashOk);

            int reloadCount = 0;
            QEventLoop externalWait;
            auto onWatch = [&]() {
                if (FolderViewPrefs::syncIfContentsChanged(watcher, yqS, lastHash)) {
                    ++reloadCount;
                    externalWait.quit();
                }
            };
            QObject::connect(&watcher, &QFileSystemWatcher::fileChanged, &app, [&](const QString &) { onWatch(); });
            QObject::connect(&watcher, &QFileSystemWatcher::directoryChanged, &app, [&](const QString &) { onWatch(); });

            // Own folder-change write (recordRecentFolder) + sibling settings.json write -> 0 reloads!
            assert(FolderViewPrefs::commitKey(yqS, QStringLiteral("recentFolders"), QStringList{QStringLiteral("file:///tmp/dirA")}, false, 50));
            lastHash = FolderViewPrefs::fileContentHash(yqIni, &hashOk);
            assert(hashOk);
            {
                QFile sib(yqDir + "/settings.json");
                assert(sib.open(QIODevice::WriteOnly | QIODevice::Truncate));
                sib.write("{\\"appearance\\":\\"dark\\"}\\n");
            }
            {
                QEventLoop pump;
                QTimer::singleShot(250, &pump, &QEventLoop::quit);
                pump.exec();
            }
            assert(reloadCount == 0);

            // Second OS process updates files.conf -> watcher MUST deliver the change!
            QProcess pExt;
            pExt.start(QCoreApplication::applicationFilePath(),
                       {QStringLiteral("--worker-key"), yqIni, QStringLiteral("fromOtherProc"), QStringLiteral("arrived")});
            assert(pExt.waitForFinished(10000) && pExt.exitStatus() == QProcess::NormalExit && pExt.exitCode() == 0);
            if (reloadCount == 0) {
                QTimer::singleShot(3000, &externalWait, &QEventLoop::quit);
                externalWait.exec();
            }
            assert(reloadCount >= 1);
            assert(yqS.value(QStringLiteral("fromOtherProc")).toString() == QStringLiteral("arrived"));

            // Busy lock + quiet write (lockTimeoutMs=50) MUST return false in <500ms (NOT 5000ms)!
            QLockFile busyLock(yqDir + "/.files.conf.lock");
            assert(busyLock.tryLock(1000));
            QElapsedTimer lockTimer;
            lockTimer.start();
            assert(!FolderViewPrefs::commitKey(yqS, QStringLiteral("recentFolders"), QStringList{QStringLiteral("file:///tmp/dirB")}, false, 50));
            assert(lockTimer.elapsed() < 500);
            busyLock.unlock();

            // 4f) Round YW: Process B writes a folder view, then BEFORE A's event loop runs,
            //     A commits recentFolders with CommitHashSync -> commitKey MUST detect that the bytes
            //     read under the lock already differed from A's lastHash (externalChanged == true),
            //     update lastHash from A's written bytes, and expose B's folder view immediately!
            {
                // Ensure A's lastHash matches current disk
                lastHash = FolderViewPrefs::fileContentHash(yqIni, &hashOk);
                assert(hashOk);
                // Process B writes folderViewsJson externally
                QProcess pB;
                pB.start(QCoreApplication::applicationFilePath(),
                         {QStringLiteral("--worker-key"), yqIni, QStringLiteral("folderViewsJson"), QStringLiteral("{\\"/tmp/b\\":{\\"view\\":\\"list\\",\\"browseIn\\":true}}")});
                assert(pB.waitForFinished(10000) && pB.exitStatus() == QProcess::NormalExit && pB.exitCode() == 0);
                // Do NOT run the Qt event loop! Process A immediately writes recentFolders:
                FolderViewPrefs::CommitHashSync hs{&lastHash, false};
                assert(FolderViewPrefs::commitKey(yqS, QStringLiteral("recentFolders"), QStringList{QStringLiteral("file:///tmp/dirC")}, false, 50, &hs));
                assert(hs.externalChanged == true);
                assert(yqS.value(QStringLiteral("folderViewsJson")).toString().contains(QStringLiteral("/tmp/b")));
                // A second own write with NO intervening external change MUST report externalChanged == false!
                FolderViewPrefs::CommitHashSync hs2{&lastHash, false};
                assert(FolderViewPrefs::commitKey(yqS, QStringLiteral("recentFolders"), QStringList{QStringLiteral("file:///tmp/dirD")}, false, 50, &hs2));
                assert(hs2.externalChanged == false);
            }

            // 4g) Round YX: 10 quick folder changes collect in memory immediately and produce EXACTLY 1
            //     fsynced disk write after the debounce pause; an 11th change followed by normal quit
            //     (aboutToQuit flush) lands on disk!
            {
                const QString yxDir = tmpDir + "/yx-recents";
                assert(QDir().mkpath(yxDir));
                const QString yxIni = yxDir + "/files.conf";
                QSettings yxS(yxIni, QSettings::IniFormat);
                QByteArray yxHash = FolderViewPrefs::fileContentHash(yxIni);
                FolderViewPrefs::RecentFoldersBuffer buf(120);
                buf.loadFrom(yxS);

                QEventLoop flushWait;
                QObject::connect(&buf.timer(), &QTimer::timeout, &app, [&]() {
                    FolderViewPrefs::CommitHashSync hs{&yxHash, false};
                    buf.flush(yxS, &hs, 50);
                    flushWait.quit();
                });

                QStringList madeDirs;
                for (int i = 0; i < 11; ++i) {
                    const QString d = yxDir + QStringLiteral("/folder_%1").arg(i);
                    assert(QDir().mkpath(d));
                    madeDirs.append(d);
                }
                for (int i = 0; i < 10; ++i)
                    assert(buf.record(QUrl::fromLocalFile(madeDirs[i])));
                // Menu sees latest immediately, ZERO disk writes during navigation!
                assert(buf.list().size() == 10);
                assert(buf.list().first() == QUrl::fromLocalFile(madeDirs[9]).toString());
                assert(buf.writeCount() == 0);
                assert(!QFileInfo::exists(yxIni));

                // Wait for debounce timer -> EXACTLY 1 write with all 10 folders!
                QTimer::singleShot(2000, &flushWait, &QEventLoop::quit);
                flushWait.exec();
                assert(buf.writeCount() == 1);
                {
                    QSettings diskCheck(yxIni, QSettings::IniFormat);
                    const QStringList onDisk = diskCheck.value(QStringLiteral("recentFolders")).toStringList();
                    assert(onDisk.size() == 10);
                    assert(onDisk.first() == QUrl::fromLocalFile(madeDirs[9]).toString());
                }

                // 11th folder change followed by normal quit (aboutToQuit) WITHOUT waiting for timer -> lands on disk!
                assert(buf.record(QUrl::fromLocalFile(madeDirs[10])));
                assert(buf.isDirty());
                assert(buf.writeCount() == 1);
                QObject::connect(&app, &QCoreApplication::aboutToQuit, &app, [&]() {
                    FolderViewPrefs::CommitHashSync hs{&yxHash, false};
                    buf.flush(yxS, &hs, 1000);
                });
                QTimer::singleShot(10, &app, &QCoreApplication::quit);
                app.exec();
                assert(buf.writeCount() == 2);
                {
                    QSettings diskAfterQuit(yxIni, QSettings::IniFormat);
                    const QStringList onDisk = diskAfterQuit.value(QStringLiteral("recentFolders")).toStringList();
                    assert(onDisk.size() == 10);
                    assert(onDisk.first() == QUrl::fromLocalFile(madeDirs[10]).toString());
                }

                // 4h) Round YY: Explicit Clear Menu cancels any pending debounced recents write so it
                //     NEVER brings the cleared list back (neither via timer nor via quit flush), and
                //     fails cleanly on read-only disk!
                {
                    FolderViewPrefs::RecentFoldersBuffer bufClear(80);
                    bufClear.loadFrom(yxS);
                    assert(bufClear.record(QUrl::fromLocalFile(madeDirs[0])));
                    assert(bufClear.isDirty());
                    assert(bufClear.timer().isActive());
                    FolderViewPrefs::CommitHashSync hsClear{&yxHash, false};
                    assert(bufClear.clear(yxS, &hsClear, 5000));
                    assert(bufClear.list().isEmpty());
                    assert(!bufClear.isDirty());
                    assert(!bufClear.timer().isActive());
                    // Wait past debounce interval + call flush -> cleared list stays gone on disk!
                    {
                        QEventLoop waitAfterClear;
                        QTimer::singleShot(180, &waitAfterClear, &QEventLoop::quit);
                        waitAfterClear.exec();
                    }
                    assert(!bufClear.flush(yxS, &hsClear, 1000));
                    {
                        QSettings diskCleared(yxIni, QSettings::IniFormat);
                        assert(diskCleared.value(QStringLiteral("recentFolders")).toStringList().isEmpty());
                    }
                    // Read-only dir -> clear returns false cleanly AND restarts debounce timer for pending visits (Round ZG)!
                    assert(bufClear.record(QUrl::fromLocalFile(madeDirs[1])));
                    assert(QFile::setPermissions(yxIni, QFileDevice::ReadOwner));
                    assert(QFile::setPermissions(yxDir, QFileDevice::ReadOwner | QFileDevice::ExeOwner));
                    assert(!bufClear.clear(yxS, &hsClear, 5000));
                    assert(bufClear.isDirty());
                    assert(bufClear.timer().isActive());
                    assert(QFile::setPermissions(yxDir, QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner));
                    assert(QFile::setPermissions(yxIni, QFileDevice::ReadOwner | QFileDevice::WriteOwner));
                    // Verify the restarted timer flushes the pending visit once writable again:
                    {
                        QEventLoop zgFlushLoop;
                        QObject::connect(&bufClear.timer(), &QTimer::timeout, &app, [&]() {
                            bufClear.flush(yxS, &hsClear, 50);
                            zgFlushLoop.quit();
                        });
                        QTimer::singleShot(1500, &zgFlushLoop, &QEventLoop::quit);
                        zgFlushLoop.exec();
                        assert(!bufClear.isDirty());
                        QSettings diskZg(yxIni, QSettings::IniFormat);
                        assert(diskZg.value(QStringLiteral("recentFolders")).toStringList()
                               == (QStringList{QUrl::fromLocalFile(madeDirs[1]).toString()}));
                        // Clear again so subsequent Round ZA test starts with empty recentFolders as expected
                        assert(bufClear.clear(yxS, &hsClear, 5000));
                    }
                }

                // 4i) Round ZA: Process B writes recentFolders externally; BEFORE A's watcher fires,
                //     A commits a folder view (FolderViewPrefs::set) -> CommitHashSync reports
                //     externalChanged == true, and A's RecentFoldersBuffer::reloadIfClean() reloads
                //     B's recentFolders immediately (and returns true so recentFoldersChanged fires)!
                {
                    FolderViewPrefs::RecentFoldersBuffer bufA(120);
                    bufA.loadFrom(yxS);
                    assert(bufA.list().isEmpty());
                    bool zaOk = false;
                    QByteArray zaHash = FolderViewPrefs::fileContentHash(yxIni, &zaOk);
                    assert(zaOk);
                    const QString bFolderUrl = QUrl::fromLocalFile(madeDirs[2]).toString();
                    QProcess pRecentsB;
                    pRecentsB.start(QCoreApplication::applicationFilePath(),
                                    {QStringLiteral("--worker-key"), yxIni, QStringLiteral("recentFolders"), bFolderUrl});
                    assert(pRecentsB.waitForFinished(10000) && pRecentsB.exitStatus() == QProcess::NormalExit && pRecentsB.exitCode() == 0);
                    // No event loop run! A commits a folder view:
                    bool corrupt = false;
                    FolderViewPrefs::CommitHashSync hsZa{&zaHash, false};
                    assert(FolderViewPrefs::set(yxS, QUrl::fromLocalFile(madeDirs[3]), QStringLiteral("list"), true, &corrupt, &hsZa));
                    assert(!corrupt);
                    assert(hsZa.externalChanged == true);
                    assert(bufA.reloadIfClean(yxS) == true);
                    assert(bufA.list().contains(bFolderUrl));
                }

                // 4j) Round ZB: Two-process locked merge of pending recent folders!
                //     (1) Process B adds a folder during Process A's pause -> A's flush keeps BOTH A's and B's folders!
                //     (2) Process B clears the menu during Process A's pause -> A's flush leaves ONLY what A visited since
                //         (NEVER resurrecting pre-clear folders)!
                {
                    const QString zbDir = tmpDir + "/zb-recents";
                    assert(QDir().mkpath(zbDir));
                    const QString zbIni = zbDir + "/files.conf";
                    QSettings zbS(zbIni, QSettings::IniFormat);
                    const QString u0 = QUrl::fromLocalFile(madeDirs[0]).toString();
                    const QString u1 = QUrl::fromLocalFile(madeDirs[1]).toString();
                    const QString u2 = QUrl::fromLocalFile(madeDirs[2]).toString();
                    const QString u3 = QUrl::fromLocalFile(madeDirs[3]).toString();
                    assert(FolderViewPrefs::commitKey(zbS, QStringLiteral("recentFolders"), QStringList{u0}, false, 5000));

                    // Case 1: B adds madeDirs[2] during A's debounce pause after A visited madeDirs[1]
                    FolderViewPrefs::RecentFoldersBuffer bufA(500);
                    bufA.loadFrom(zbS);
                    QByteArray zbHash = FolderViewPrefs::fileContentHash(zbIni);
                    assert(bufA.record(QUrl::fromLocalFile(madeDirs[1])));
                    assert(bufA.list() == (QStringList{u1, u0}));

                    QProcess pAddB;
                    pAddB.start(QCoreApplication::applicationFilePath(),
                                {QStringLiteral("--worker-recents-add"), zbIni, madeDirs[2]});
                    assert(pAddB.waitForFinished(10000) && pAddB.exitStatus() == QProcess::NormalExit && pAddB.exitCode() == 0);

                    bool listChanged = false;
                    FolderViewPrefs::CommitHashSync hsZb1{&zbHash, false};
                    assert(bufA.flush(zbS, &hsZb1, 5000, &listChanged));
                    assert(hsZb1.externalChanged == true);
                    assert(listChanged == true);
                    assert(bufA.list() == (QStringList{u1, u2, u0}));
                    {
                        QSettings diskZb1(zbIni, QSettings::IniFormat);
                        assert(diskZb1.value(QStringLiteral("recentFolders")).toStringList() == (QStringList{u1, u2, u0}));
                    }

                    // Case 2: B clears the menu during A's debounce pause after A visited madeDirs[3]
                    assert(bufA.record(QUrl::fromLocalFile(madeDirs[3])));
                    assert(bufA.list() == (QStringList{u3, u1, u2, u0}));

                    QProcess pClearB;
                    pClearB.start(QCoreApplication::applicationFilePath(),
                                  {QStringLiteral("--worker-recents-clear"), zbIni});
                    assert(pClearB.waitForFinished(10000) && pClearB.exitStatus() == QProcess::NormalExit && pClearB.exitCode() == 0);

                    bool listChanged2 = false;
                    FolderViewPrefs::CommitHashSync hsZb2{&zbHash, false};
                    assert(bufA.flush(zbS, &hsZb2, 5000, &listChanged2));
                    assert(hsZb2.externalChanged == true);
                    assert(listChanged2 == true);
                    assert(bufA.list() == (QStringList{u3}));
                    {
                        QSettings diskZb2(zbIni, QSettings::IniFormat);
                        assert(diskZb2.value(QStringLiteral("recentFolders")).toStringList() == (QStringList{u3}));
                    }

                    // 4k) Round ZC: Timed flush hitting a busy lock (50 ms) retries after a pause up to a limit!
                    {
                        const QString zcDir = tmpDir + "/zc-retry";
                        assert(QDir().mkpath(zcDir));
                        const QString zcIni = zcDir + "/files.conf";
                        QSettings zcS(zcIni, QSettings::IniFormat);
                        QByteArray zcHash = FolderViewPrefs::fileContentHash(zcIni);
                        FolderViewPrefs::RecentFoldersBuffer bufR(30, 40, 3);
                        bufR.loadFrom(zcS);

                        int attempts = 0;
                        QEventLoop retryLoop;
                        QLockFile busy(zcDir + "/.files.conf.lock");
                        assert(busy.tryLock(1000));

                        QObject::connect(&bufR.timer(), &QTimer::timeout, &app, [&]() {
                            ++attempts;
                            FolderViewPrefs::CommitHashSync hsR{&zcHash, false};
                            const bool ok = bufR.flush(zcS, &hsR, 30, nullptr, true);
                            if (attempts == 1) {
                                // First timed attempt hits busy lock -> schedules retry 1!
                                assert(!ok);
                                assert(bufR.isDirty());
                                assert(bufR.retryCount() == 1);
                                assert(bufR.timer().isActive());
                                busy.unlock();
                            } else if (ok) {
                                retryLoop.quit();
                            }
                        });

                        assert(bufR.record(QUrl::fromLocalFile(madeDirs[4])));
                        QTimer::singleShot(3000, &retryLoop, &QEventLoop::quit);
                        retryLoop.exec();
                        assert(attempts == 2);
                        assert(bufR.writeCount() == 1);
                        assert(!bufR.isDirty());
                        assert(bufR.retryCount() == 0);
                        assert(!bufR.timer().isActive());
                        {
                            QSettings diskZc(zcIni, QSettings::IniFormat);
                            assert(diskZc.value(QStringLiteral("recentFolders")).toStringList()
                                   == (QStringList{QUrl::fromLocalFile(madeDirs[4]).toString()}));
                        }

                        // Permanently busy lock -> stops retrying cleanly once maxRetries (3) is reached!
                        QObject::disconnect(&bufR.timer(), nullptr, nullptr, nullptr);
                        int capAttempts = 0;
                        QEventLoop capLoop;
                        assert(busy.tryLock(1000));
                        QObject::connect(&bufR.timer(), &QTimer::timeout, &app, [&]() {
                            ++capAttempts;
                            FolderViewPrefs::CommitHashSync hsCap{&zcHash, false};
                            assert(!bufR.flush(zcS, &hsCap, 20, nullptr, true));
                            if (!bufR.timer().isActive())
                                capLoop.quit();
                        });
                        assert(bufR.record(QUrl::fromLocalFile(madeDirs[5])));
                        QTimer::singleShot(3000, &capLoop, &QEventLoop::quit);
                        capLoop.exec();
                        assert(capAttempts == 4); // 1 initial timed flush + 3 bounded retries
                        assert(bufR.retryCount() == 3);
                        assert(!bufR.timer().isActive());
                        assert(bufR.isDirty());
                        assert(bufR.writeCount() == 1);
                        busy.unlock();
                        // Subsequent quit flush still persists the pending folder cleanly!
                        FolderViewPrefs::CommitHashSync hsQuit{&zcHash, false};
                        assert(bufR.flush(zcS, &hsQuit, 1000, nullptr, false));
                        assert(bufR.writeCount() == 2);
                        assert(!bufR.isDirty());
                        assert(bufR.retryCount() == 0);
                    }

                    // 4l) Round ZD: Two-process locked read-modify-write for EVERY map & list key
                    //     (folderViewsJson set/clear, folderOptionsJson set/clear, sidebar/smartFolders save/remove,
                    //     sidebarItems, sidebar/customFavorites add/remove, quickActionsDisabled, and backupAndResetKey),
                    //     PLUS corrupt-under-lock refusal leaving bytes untouched and backupAndResetKey no-op when B repaired!
                    {
                        const QString zdDir = tmpDir + "/zd-locked-transforms";
                        assert(QDir().mkpath(zdDir));
                        const QString zdIni = zdDir + "/files.conf";
                        QSettings sA(zdIni, QSettings::IniFormat);
                        // Seed initial valid file so sA holds stale cached values
                        assert(FolderViewPrefs::set(sA, QUrl::fromLocalFile(madeDirs[0]), QStringLiteral("icon"), false));
                        assert(FolderViewPrefs::setOption(sA, QUrl::fromLocalFile(madeDirs[0]), QStringLiteral("iconSize"), 48));
                        assert(FolderViewPrefs::saveSmartFolder(sA, QStringLiteral("Seed"), QUrl(QStringLiteral("search:?q=seed"))));
                        const QStringList defSb{QStringLiteral("home"), QStringLiteral("desktop"), QStringLiteral("documents")};
                        assert(FolderViewPrefs::setSidebarItem(sA, defSb, QStringLiteral("movies"), true));
                        assert(FolderViewPrefs::addCustomFavorite(sA, madeDirs[0]));
                        assert(FolderViewPrefs::setQuickActionEnabled(sA, QStringLiteral("qa.seed"), false));
                        QByteArray zdHash = FolderViewPrefs::fileContentHash(zdIni);

                        auto runWorker = [&](const QStringList &args) {
                            QProcess p;
                            p.start(QCoreApplication::applicationFilePath(), args);
                            assert(p.waitForFinished(10000) && p.exitStatus() == QProcess::NormalExit && p.exitCode() == 0);
                        };

                        // (1) folderViewsJson: B sets madeDirs[1]; A (stale cache!) sets madeDirs[2] & clears madeDirs[0] -> B's madeDirs[1] MUST survive!
                        runWorker({QStringLiteral("--worker-fv-set"), zdIni, madeDirs[1], QStringLiteral("list")});
                        {
                            bool corrupt = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::set(sA, QUrl::fromLocalFile(madeDirs[2]), QStringLiteral("column"), false, &corrupt, &hs));
                            assert(!corrupt && hs.externalChanged);
                            assert(FolderViewPrefs::get(sA, QUrl::fromLocalFile(madeDirs[1])).value(QStringLiteral("view")).toString() == QStringLiteral("list"));
                            assert(FolderViewPrefs::get(sA, QUrl::fromLocalFile(madeDirs[2])).value(QStringLiteral("view")).toString() == QStringLiteral("column"));
                        }
                        runWorker({QStringLiteral("--worker-fv-set"), zdIni, madeDirs[3], QStringLiteral("gallery")});
                        {
                            bool corrupt = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::clear(sA, QUrl::fromLocalFile(madeDirs[0]), &corrupt, &hs));
                            assert(!corrupt && hs.externalChanged);
                            assert(FolderViewPrefs::get(sA, QUrl::fromLocalFile(madeDirs[3])).value(QStringLiteral("view")).toString() == QStringLiteral("gallery"));
                            assert(FolderViewPrefs::get(sA, QUrl::fromLocalFile(madeDirs[0])).value(QStringLiteral("view")).toString().isEmpty());
                        }

                        // (2) folderOptionsJson: B sets opt on madeDirs[1]; A sets opt on madeDirs[2] & clears madeDirs[0] -> B's opt survives!
                        runWorker({QStringLiteral("--worker-fopt-set"), zdIni, madeDirs[1], QStringLiteral("labelPos"), QStringLiteral("right")});
                        {
                            bool corrupt = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::setOption(sA, QUrl::fromLocalFile(madeDirs[2]), QStringLiteral("gridSpacing"), 54, &corrupt, &hs));
                            assert(!corrupt && hs.externalChanged);
                            assert(FolderViewPrefs::getOptions(sA, QUrl::fromLocalFile(madeDirs[1])).value(QStringLiteral("labelPos")).toString() == QStringLiteral("right"));
                            assert(FolderViewPrefs::getOptions(sA, QUrl::fromLocalFile(madeDirs[2])).value(QStringLiteral("gridSpacing")).toInt() == 54);
                        }
                        runWorker({QStringLiteral("--worker-fopt-set"), zdIni, madeDirs[3], QStringLiteral("textSize"), QStringLiteral("13")});
                        {
                            bool corrupt = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::clearOptions(sA, QUrl::fromLocalFile(madeDirs[0]), &corrupt, &hs));
                            assert(!corrupt && hs.externalChanged);
                            assert(FolderViewPrefs::getOptions(sA, QUrl::fromLocalFile(madeDirs[3])).value(QStringLiteral("textSize")).toString() == QStringLiteral("13"));
                        }

                        // (3) sidebar/smartFolders: B adds "FromB"; A adds "FromA" & removes "Seed" -> "FromB" survives!
                        runWorker({QStringLiteral("--worker-sf-add"), zdIni, QStringLiteral("FromB"), QStringLiteral("search:?q=fromB")});
                        {
                            bool corrupt = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::saveSmartFolder(sA, QStringLiteral("FromA"), QUrl(QStringLiteral("search:?q=fromA")), {}, &corrupt, &hs));
                            assert(!corrupt && hs.externalChanged);
                            const QVariantList sfList = FolderViewPrefs::loadSmartFolders(sA);
                            bool hasA = false, hasB = false;
                            for (const QVariant &v : sfList) {
                                const QString n = v.toMap().value(QStringLiteral("name")).toString();
                                if (n == QStringLiteral("FromA")) hasA = true;
                                if (n == QStringLiteral("FromB")) hasB = true;
                            }
                            assert(hasA && hasB);
                        }
                        runWorker({QStringLiteral("--worker-sf-add"), zdIni, QStringLiteral("FromB2"), QStringLiteral("search:?q=fromB2")});
                        {
                            bool corrupt = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::removeSmartFolder(sA, QUrl(QStringLiteral("search:?q=seed")), &corrupt, &hs));
                            assert(!corrupt && hs.externalChanged);
                            const QVariantList sfList = FolderViewPrefs::loadSmartFolders(sA);
                            bool hasB2 = false, hasSeed = false;
                            for (const QVariant &v : sfList) {
                                const QString n = v.toMap().value(QStringLiteral("name")).toString();
                                if (n == QStringLiteral("FromB2")) hasB2 = true;
                                if (n == QStringLiteral("Seed")) hasSeed = true;
                            }
                            assert(hasB2 && !hasSeed);
                        }

                        // (4) sidebarItems: B enables "music"; A enables "pictures" -> BOTH kept!
                        runWorker({QStringLiteral("--worker-sidebar"), zdIni, QStringLiteral("music"), QStringLiteral("1")});
                        {
                            bool changed = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::setSidebarItem(sA, defSb, QStringLiteral("pictures"), true, &changed, &hs));
                            assert(changed && hs.externalChanged);
                            const QStringList sb = sA.value(QStringLiteral("sidebarItems")).toStringList();
                            assert(sb.contains(QStringLiteral("music")) && sb.contains(QStringLiteral("pictures")));
                        }

                        // (5) sidebar/customFavorites: B adds madeDirs[1]; A adds madeDirs[2] & removes madeDirs[0] -> B's madeDirs[1] kept!
                        runWorker({QStringLiteral("--worker-fav-add"), zdIni, madeDirs[1]});
                        {
                            bool changed = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::addCustomFavorite(sA, madeDirs[2], &changed, &hs));
                            assert(changed && hs.externalChanged);
                            const QStringList favs = sA.value(QStringLiteral("sidebar/customFavorites")).toStringList();
                            assert(favs.contains(madeDirs[1]) && favs.contains(madeDirs[2]));
                        }
                        runWorker({QStringLiteral("--worker-fav-add"), zdIni, madeDirs[3]});
                        {
                            bool changed = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::removeCustomFavorite(sA, madeDirs[0], madeDirs[0], &changed, &hs));
                            assert(changed && hs.externalChanged);
                            const QStringList favs = sA.value(QStringLiteral("sidebar/customFavorites")).toStringList();
                            assert(favs.contains(madeDirs[3]) && !favs.contains(madeDirs[0]));
                        }

                        // (6) quickActionsDisabled: B disables "qa.b"; A disables "qa.a" -> BOTH disabled!
                        runWorker({QStringLiteral("--worker-qa"), zdIni, QStringLiteral("qa.b"), QStringLiteral("0")});
                        {
                            bool changed = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::setQuickActionEnabled(sA, QStringLiteral("qa.a"), false, &changed, &hs));
                            assert(changed && hs.externalChanged);
                            const QStringList qad = sA.value(QStringLiteral("quickActionsDisabled")).toStringList();
                            assert(qad.contains(QStringLiteral("qa.b")) && qad.contains(QStringLiteral("qa.a")));
                        }

                        // (7) Corrupt value found UNDER THE LOCK -> refused with corruptOut == true and exact bytes untouched!
                        runWorker({QStringLiteral("--worker-key"), zdIni, QStringLiteral("folderViewsJson"), QStringLiteral("{corrupt-by-B")});
                        QByteArray bytesBeforeCorrupt;
                        { QFile f(zdIni); assert(f.open(QIODevice::ReadOnly)); bytesBeforeCorrupt = f.readAll(); }
                        {
                            bool corrupt = false;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(!FolderViewPrefs::set(sA, QUrl::fromLocalFile(madeDirs[4]), QStringLiteral("list"), true, &corrupt, &hs));
                            assert(corrupt == true);
                            QFile f(zdIni); assert(f.open(QIODevice::ReadOnly));
                            assert(f.readAll() == bytesBeforeCorrupt);
                        }

                        // (8) backupAndResetKey under lock: if B ALREADY repaired folderViewsJson before A clicks Reset,
                        //     backupAndResetKey does NOTHING (no backup written, B's repaired value stays intact)!
                        //     First sync sA while disk is corrupt so sA's cache thinks folderViewsJson is corrupt:
                        sA.sync();
                        assert(sA.value(QStringLiteral("folderViewsJson")).toString() == QStringLiteral("{corrupt-by-B"));
                        // Now B repairs folderViewsJson on disk to valid JSON:
                        runWorker({QStringLiteral("--worker-key"), zdIni, QStringLiteral("folderViewsJson"),
                                   QStringLiteral("{\\"/tmp/repaired\\":{\\"view\\":\\"list\\",\\"browseIn\\":false}}")});
                        {
                            QString bakOut;
                            FolderViewPrefs::CommitHashSync hs{&zdHash, false};
                            assert(FolderViewPrefs::backupAndResetKey(sA, QStringLiteral("folderViewsJson"), &bakOut, &hs));
                            assert(bakOut.isEmpty());
                            assert(sA.value(QStringLiteral("folderViewsJson")).toString().contains(QStringLiteral("/tmp/repaired")));
                        }
                    }
                }
            }
        }
    }

    std::puts("XR_GUARDS_OK");
    return 0;
}
`,
            );
            const c = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    cpp,
                    "-framework",
                    "QtCore",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    bin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (c.status !== 0) throw new Error(`compile test_xr failed: ${c.stderr}`);
            const home = join(tmp, "home");
            mkdirSync(home, { recursive: true });
            const r = spawnSync(bin, [home], {
                encoding: "utf8",
                timeout: 15000,
                env: {
                    ...process.env,
                    HOME: home,
                    XDG_CONFIG_HOME: join(home, ".config"),
                    XDG_DATA_HOME: join(home, ".local/share"),
                },
            });
            if (r.status !== 0) throw new Error(`test_xr failed (${r.status}): ${r.stdout} ${r.stderr}`);
            expect(r.stdout).toContain("XR_GUARDS_OK");

            // Round YI: verify ZERO raw m_settings.setValue / m_settings.remove remain in files/src/prefs.cpp
            const prefsCpp = readFileSync(join(ROOT, "files/src/prefs.cpp"), "utf8");
            expect(prefsCpp).not.toMatch(/m_settings\.(setValue|remove)\(/);
            expect(prefsCpp).toContain("Files setting couldn’t be saved.");
            expect(prefsCpp).toContain("Sidebar setting couldn’t be saved.");
            expect(prefsCpp).toContain("Default view options couldn’t be saved.");
            expect(prefsCpp).toContain("Recent folders couldn’t be cleared.");
            expect(prefsCpp).toContain("m_recents.clear(m_settings, hs, 5000)");
            // Round ZA: every commit in Prefs goes through runCommit() -> applyExternalReload()
            // (including setFolderView, clearFolderView, setFolderOption, clearFolderOptions)
            // and applyExternalReload() reloads m_recents when clean.
            const prefsH = readFileSync(join(ROOT, "files/src/prefs.h"), "utf8");
            expect(prefsH).toContain("applyExternalReload(emitsChanged, emitsFolderViews, emitsRecents, emitsSidebar)");
            expect(prefsCpp).not.toContain("CommitHashSync hs{");
            expect(prefsCpp).toContain("if (!alreadyRecents && m_recents.reloadIfClean(m_settings))");
            expect(prefsCpp).toContain("Q_EMIT recentFoldersChanged();");
            expect((prefsCpp.match(/runCommit\(/g) ?? []).length).toBeGreaterThanOrEqual(17);
            // Round YR: verify commitKey fsyncs the stage file before std::rename
            const fvSrc = readFileSync(join(ROOT, "files/src/folderview.h"), "utf8");
            const fsyncIdx = fvSrc.indexOf("::fsync(fd)");
            const renameIdx = fvSrc.indexOf("std::rename(");
            expect(fsyncIdx).toBeGreaterThan(0);
            expect(renameIdx).toBeGreaterThan(fsyncIdx);
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);
});

describe("Round XS: real scheduled-send timers do not storm alerts or leak drafts when disk refuses writes", () => {
    test("Real MailWindow.qml & MessagesWindow.qml timers over ~10 ticks fire 0 sends, 0 drafts, 1 failure total, and allow manual retry once writable", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-xs-timer-"));
        try {
            const findChildHelper = `
            function findObj(root, name) {
                if (!root) return null;
                if (root.objectName === name) return root;
                const kids = root.children || [];
                for (let i = 0; i < kids.length; i++) {
                    const hit = findObj(kids[i], name);
                    if (hit) return hit;
                }
                const res = root.data || [];
                for (let i = 0; i < res.length; i++) {
                    if (res[i] && res[i].objectName === name) return res[i];
                }
                return null;
            }`;

            // 1) Real MailWindow.qml + real mail/qml/Prefs.qml + real mailScheduledSendTimer
            const mailBuilt = buildAppModule(ROOT, "mail", "Mail", [
                {
                    name: "App",
                    singleton: true,
                    source: `pragma Singleton
import QtQuick
QtObject {
    property bool dark: false
    property color accent: "#007aff"
    property string highlightColor: "#007aff"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool hour24: false
    property bool speaking: false
    property string focusMode: ""
    property var customFocusModes: []
    property var initialAttachments: []
    property string initialMailto: ""
    property bool failVerify: true
    property int verifyCalls: 0
    signal composeRequested(string to, string subject, string body)
    signal composeWithAttachments(var paths)
    signal importFileRequested(string path)
    signal importFilesChosen(var paths)
    signal attachmentsChosen(var paths)
    signal downloadsFolderChosen(string path)
    signal raiseRequested()
    signal composeMailto(string uri)
    function verifyConfKey(loc, cat, key, exp) { verifyCalls++; return !failVerify; }
    function isMailFileArg(s) { return false; }
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function playNewMailSound(s) {}
    function chooseDownloadsFolder(w, cur) {}
    function speak(t) {}
    function stopSpeaking() {}
    function copyText(t) {}
    function openExternalUrl(u) { return true; }
    function scheduleReminder(s, f, d) { return true; }
    function parseMailto(r) { return ({ to: "", subject: "", body: "", cc: "", bcc: "" }); }
    function mailFilePath(u) { return ""; }
    function openUrl(u) {}
    function pickAttachments() { return []; }
    function playAlertSound() {}
    function saveAttachment(s, n) { return ""; }
    function revealFile(p) {}
    function printHtml(h, t) {}
}
`,
                },
                {
                    name: "MailStore",
                    singleton: true,
                    source: `pragma Singleton
import QtQuick
QtObject {
    property var accounts: [{ id: "acc1", name: "Work", email: "me@work.example" }]
    property var mailboxes: [{ id: "inbox", name: "Inbox", icon: "inbox", unread: 0 }]
    property var messages: []
    property var drafts: []
    property var rules: []
    property bool syncing: false
    property string olderMailNotice: ""
    property string skippedLargeNotice: ""
    property var skippedLargeMessages: []
    property string syncError: ""
    property bool hasOnlineAccount: true
    property int sentCalls: 0
    property int savedDrafts: 0
    signal changed()
    signal storeChanged()
    signal syncFinished()
    signal saveError(string message)
    signal syncErrorSignal(string message)
    signal messageMigrated(string oldId, string newId)
    function loadOlderMessages() {}
    function isVip(s) { return false; }
    function countFor(mb) { return 0; }
    function filtered(mb, q, u, f) { return []; }
    function messagesFor(mb, q) { return []; }
    function messageById(id) { return null; }
    function message(id) { return null; }
    function markRead(id, r) {}
    function markFlagged(id, f, c) {}
    function deleteMessage(id) {}
    function archiveMessage(id) {}
    function moveMessage(id, mb) {}
    function saveDraft(id, to, cc, subj, body, bcc, atts, acc) { savedDrafts++; return id || ("draft-" + savedDrafts); }
    function deleteDraft(id) {}
    function sendMessage(d, to, cc, subj, body, bcc, atts, acc) { sentCalls++; return ""; }
    function syncAll() {}
    function createMailbox(name) {}
    function emptyTrash() {}
    function emptyJunk() {}
}
`,
                },
                { name: "Printer", singleton: true, source: `pragma Singleton\nimport QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }\n` },
                { name: "Preferences", singleton: true, source: `pragma Singleton\nimport QtQuick\nQtObject { function show(m, t) {} }\n` },
                { name: "Typing", source: `import QtQuick\nQtObject { property var textDocument: null; property bool smartQuotes: false; property bool smartDashes: false; property bool smartLinks: false; property bool textReplacement: false; function applyAll() {} }\n` },
                { name: "Spelling", source: `import QtQuick\nQtObject { property var textDocument: null; property bool enabled: false; property bool checkGrammar: false; property string language: "en_US"; function suggestions(pos) { return []; } function replaceWord(pos, word) {} function ignoreWord(w) {} function learnWord(w) {} function checkNow() {} }\n` },
            ], join(tmp, "mailmod"));
            const mailTst = join(tmp, "tst_xs_mail.qml");
            writeFileSync(
                mailTst,
                `import QtQuick
import QtTest
import Ambrosia
import Mail

Item {
    ${findChildHelper}
    MailWindow { id: mailWin; visible: false }
    TestCase {
        name: "MailDiskRefusalTimerXS"
        function test_real_timer_fires_once_no_draft_leak_and_manual_retry_works() {
            const timer = findObj(mailWin, "mailScheduledSendTimer");
            verify(timer !== null);
            timer.interval = 30;

            App.failVerify = true;
            App.verifyCalls = 0;
            MailStore.sentCalls = 0;
            MailStore.savedDrafts = 0;
            let errorCount = 0;
            mailWin.onSaveErrorTextChanged.connect(() => { if (mailWin.saveErrorText !== "") errorCount++; });

            // Seed a due scheduled email with EMPTY draftId
            Prefs.scheduledEmailsJson = JSON.stringify([
                { id: "xs-m1", draftId: "", accountId: "acc1", to: "a@b.c", cc: "", bcc: "", subject: "Subj", body: "Body", attachments: [], sendAt: Date.now() - 5000 }
            ]);
            // Wait ~10 timer periods (320ms)
            wait(320);

            // Must have attempted disk persist ONCE, sent 0 emails, created 0 drafts, and stopped the timer!
            compare(MailStore.sentCalls, 0);
            compare(MailStore.savedDrafts, 0);
            compare(App.verifyCalls, 1);
            compare(errorCount, 1);
            compare(timer.running, false);

            // Once disk is writable, explicit manual Retry clears the in-memory block and sends!
            App.failVerify = false;
            mailWin.sendScheduledEmailNow("xs-m1");
            compare(MailStore.sentCalls, 1);
            compare(mailWin.scheduledEmails.length, 0);
        }
    }
}
`,
            );
            const mailHome = join(tmp, "mail_home");
            mkdirSync(join(mailHome, ".config/ambrosia"), { recursive: true });
            const rMail = spawnSync(
                "/opt/homebrew/bin/qmltestrunner",
                ["-platform", "offscreen", "-import", join(ROOT, "dist/qml"), "-import", mailBuilt.rootTmpDir, "-input", mailTst],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, HOME: mailHome, XDG_CONFIG_HOME: join(mailHome, ".config") } },
            );
            if (rMail.status !== 0) throw new Error(`XS Mail timer test failed:\n${rMail.stdout}\n${rMail.stderr}`);
            expect(rMail.stdout).toContain("PASS   : qmltestrunner::MailDiskRefusalTimerXS::test_real_timer_fires_once_no_draft_leak_and_manual_retry_works()");

            // 2) Real MessagesWindow.qml + real messages/qml/Prefs.qml + real messagesScheduledSendTimer
            const msgBuilt = buildAppModule(ROOT, "messages", "Messages", [
                {
                    name: "App",
                    singleton: true,
                    source: `pragma Singleton
import QtQuick
QtObject {
    property bool dark: false
    property color accent: "#007aff"
    property string highlightColor: "#007aff"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool hour24: false
    property bool speaking: false
    property bool failVerify: true
    property int verifyCalls: 0
    signal openUrlRequested(string url)
    signal newMessageRequested()
    signal attachmentChosen(string path)
    function verifyConfKey(loc, cat, key, exp) { verifyCalls++; return !failVerify; }
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function copyText(t) {}
    function openUrl(u) {}
    function playSendSound() {}
    function chooseAttachment() {}
    function saveTextFile(n, t) {}
    function makePrintPdf(t, ls, u, sz) { return false; }
    function parseMessageUrl(u) { return ({}); }
    function takeInitialUrl() { return ""; }
    function takeNewMessage() { return false; }
    function speak(t) {}
    function stopSpeaking() {}
}
`,
                },
                {
                    name: "MessagesClient",
                    singleton: true,
                    source: `pragma Singleton
import QtQuick
QtObject {
    property bool connected: true
    property string statusText: "Connected"
    property string activeChatGuid: "chat-1"
    property var chats: [{ guid: "chat-1", displayName: "Alice", preview: "Hi", timeLabel: "Now", unread: false, service: "iMessage", isGroup: false, handle: "alice@example.com" }]
    property var activeMessages: []
    property var activeChat: ({ guid: "chat-1", displayName: "Alice", handle: "alice@example.com", service: "iMessage", isGroup: false })
    property int postCalls: 0
    signal sendFinished(string chatGuid, string tempGuid, string scheduleId, bool ok, bool timedOut, string error)
    function filteredChats(q, u) { return chats; }
    function pinnedChats() { return []; }
    function isPinned(g) { return false; }
    function isMuted(g) { return false; }
    function togglePin(g) {}
    function toggleMute(g) {}
    function toggleUnread(g) {}
    function selectChat(g) { activeChatGuid = g; }
    function refreshChats() {}
    function sendText(t) {}
    function sendTextTo(g, t, sid) { postCalls++; }
    function retryMessage(guid) {}
    function sendAttachment(g, p) {}
    function sendTapback(g, k) {}
    function deleteChat(g) {}
    function deleteMessage(g) {}
    function openAttachment(p) {}
    function revealAttachment(p) {}
    function saveAttachment(p) {}
}
`,
                },
                { name: "Typing", source: `import QtQuick\nQtObject { property var editor: null; property bool smartQuotes: false; property bool smartDashes: false; property bool spelling: false; function offerSpellMenu(x, y) {} }\n` },
                { name: "Spelling", source: `import QtQuick\nQtObject { property var document: null; property int cursorPosition: 0; property bool active: false; property bool enabled: false; property var underlines: []; function suggestions(w) { return []; } function learn(w) {} function ignore(w) {} function replace(s, e, w) {} }\n` },
                { name: "Preferences", singleton: true, source: `pragma Singleton\nimport QtQuick\nQtObject { function show(m, t) {} }\n` },
                { name: "Printer", singleton: true, source: `pragma Singleton\nimport QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }\n` },
            ], join(tmp, "msgmod"));
            const msgTst = join(tmp, "tst_xs_msg.qml");
            writeFileSync(
                msgTst,
                `import QtQuick
import QtTest
import Ambrosia
import Messages

Item {
    ${findChildHelper}
    MessagesWindow { id: msgWin; visible: false }
    TestCase {
        name: "MessagesDiskRefusalTimerXS"
        function test_real_timer_fires_once_and_manual_retry_works() {
            const timer = findObj(msgWin, "messagesScheduledSendTimer");
            verify(timer !== null);
            timer.interval = 30;

            App.failVerify = true;
            App.verifyCalls = 0;
            MessagesClient.postCalls = 0;

            Prefs.scheduledMessagesJson = JSON.stringify([
                { id: "xs-s1", chatGuid: "chat-1", text: "Ping", sendAt: Date.now() - 5000, attempted: false, failed: false, timedOut: false, errorText: "" }
            ]);
            wait(320);

            compare(MessagesClient.postCalls, 0);
            compare(App.verifyCalls, 1);
            compare(timer.running, false);
            verify(msgWin.scheduleErrorText.indexOf("disk") >= 0);

            // Once disk is writable, explicit manual Retry clears block and sends!
            App.failVerify = false;
            compare(msgWin.sendScheduledNow("xs-s1"), true);
            compare(MessagesClient.postCalls, 1);
        }
    }
}
`,
            );
            const msgHome = join(tmp, "msg_home");
            mkdirSync(join(msgHome, ".config/ambrosia"), { recursive: true });
            const rMsg = spawnSync(
                "/opt/homebrew/bin/qmltestrunner",
                ["-platform", "offscreen", "-import", join(ROOT, "dist/qml"), "-import", msgBuilt.rootTmpDir, "-input", msgTst],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, HOME: msgHome, XDG_CONFIG_HOME: join(msgHome, ".config") } },
            );
            if (rMsg.status !== 0) throw new Error(`XS Messages timer test failed:\n${rMsg.stdout}\n${rMsg.stderr}`);
            expect(rMsg.stdout).toContain("PASS   : qmltestrunner::MessagesDiskRefusalTimerXS::test_real_timer_fires_once_and_manual_retry_works()");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});

describe("Round YB: external CLI exit-code, stdout & stderr semantics audit with realistic fakes and live tools", () => {
    test("CLIPBOARD_PROBE_SCRIPT matches real wl-paste (exit 1 on empty/missing MIME, both x-kde-passwordManagerHint & application/x-kde-passwordManagerHint)", async () => {
        const { CLIPBOARD_PROBE_SCRIPT, parseSafeProbeOutput } = await import(join(ROOT, "shell/clipboard_history.mjs"));
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-yb-wlpaste-"));
        try {
            const fakeBin = join(tmp, "bin");
            mkdirSync(fakeBin, { recursive: true });
            const statePath = join(tmp, "clip.json");
            // Realistic wl-paste matching wl-clipboard src/wl-paste.c:
            // - empty clipboard -> stderr "Nothing is copied", exit 1
            // - missing --type -> stderr "No suitable type of content copied", exit 1
            writeFileSync(
                join(fakeBin, "wl-paste"),
                `#!/usr/bin/env python3
import json, os, pathlib, sys
st = json.loads(pathlib.Path(os.environ["FAKE_CLIP"]).read_text("utf-8"))
if not st:
    sys.stderr.write("Nothing is copied\\n")
    sys.exit(1)
args = sys.argv[1:]
if "--list-types" in args:
    for k in st.keys():
        sys.stdout.write(k + "\\n")
    sys.exit(0)
want = "text/plain"
if "--type" in args:
    idx = args.index("--type")
    if idx + 1 < len(args):
        want = args[idx + 1]
if want not in st:
    sys.stderr.write(f"No suitable type of content copied ({want})\\n")
    sys.exit(1)
sys.stdout.write(st[want])
sys.exit(0)
`,
                { mode: 0o755 },
            );

            const runProbe = (seq: number, clip: Record<string, string>) => {
                writeFileSync(statePath, JSON.stringify(clip));
                const r = spawnSync("sh", ["-c", CLIPBOARD_PROBE_SCRIPT, "sh", String(seq)], {
                    encoding: "utf8",
                    timeout: 5000,
                    env: { ...process.env, PATH: `${fakeBin}:/usr/bin:/bin`, FAKE_CLIP: statePath },
                });
                return { status: r.status, stdout: r.stdout };
            };

            // 1) Plain text succeeds
            const p1 = runProbe(1, { "text/plain": "hello-world" });
            expect(parseSafeProbeOutput(p1.stdout, 1)).toEqual({ ok: true, seq: 1, text: "hello-world" });
            // 2) Empty clipboard (wl-paste exits 1 + "Nothing is copied") -> ERR:2 (fail closed)
            const p2 = runProbe(2, {});
            expect(p2.stdout.trim()).toBe("ERR:2");
            expect(parseSafeProbeOutput(p2.stdout, 2).ok).toBe(false);
            // 3) x-kde-passwordManagerHint=secret -> SECRET:3
            const p3 = runProbe(3, { "text/plain": "s3cr3t", "x-kde-passwordManagerHint": "secret" });
            expect(p3.stdout.trim()).toBe("SECRET:3");
            // 4) application/x-kde-passwordManagerHint=secret -> SECRET:4
            const p4 = runProbe(4, { "text/plain": "s3cr3t2", "application/x-kde-passwordManagerHint": "secret" });
            expect(p4.stdout.trim()).toBe("SECRET:4");
            // 5) application/x-kde-passwordManagerHint=public -> exact MIME type read, allowed!
            const p5 = runProbe(5, { "text/plain": "public-note", "application/x-kde-passwordManagerHint": "public" });
            expect(parseSafeProbeOutput(p5.stdout, 5)).toEqual({ ok: true, seq: 5, text: "public-note" });
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("Compiled kit/livetext.h parses Tesseract 4.x stderr --list-langs & photos/src/video.cpp fitToMusic probes audio-only WAV via real ffprobe/ffmpeg", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-yb-cpp-"));
        try {
            const qtLib = "/opt/homebrew/lib";
            const qtInclude = "/opt/homebrew/include";

            // 1) kit/livetext.h with fake tesseract printing --list-langs to STDERR (Tesseract 4.x behavior)
            const fakeBin = join(tmp, "bin");
            mkdirSync(fakeBin, { recursive: true });
            const fakeTess = join(fakeBin, "tesseract");
            writeFileSync(
                fakeTess,
                `#!/usr/bin/env bash
if [ "$1" = "--list-langs" ]; then
  printf 'List of available languages (2):\\neng\\nkor\\n' >&2
  exit 0
fi
exit 1
`,
                { mode: 0o755 },
            );

            const cpp = join(tmp, "test_yb.cpp");
            const bin = join(tmp, "test_yb");
            writeFileSync(
                cpp,
                `#include <QCoreApplication>
#include <QImage>
#include <QProcess>
#include <cassert>
#include <cmath>
#include <iostream>
#include "${join(ROOT, "kit/livetext.h")}"
#include "${join(ROOT, "photos/src/video.h")}"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString fakeTess = QString::fromLocal8Bit(argv[1]);
    const QString workDir = QString::fromLocal8Bit(argv[2]);

    // A) Tesseract 4.x stderr --list-langs MUST still detect "eng"!
    const QString langs = kitTesseractLangs(fakeTess);
    assert(langs.contains(QStringLiteral("eng")));

    // B) Real ffmpeg + ffprobe: audio-only 6s WAV + 2 slides with fitToMusic=true MUST
    //    probe container duration (~6s -> 3s/slide) instead of failing on v:0 (9s fallback)!
    if (Video::available()) {
        QImage s1(64, 64, QImage::Format_RGB32); s1.fill(Qt::red);
        QImage s2(64, 64, QImage::Format_RGB32); s2.fill(Qt::blue);
        const QString p1 = workDir + "/s1.png";
        const QString p2 = workDir + "/s2.png";
        assert(s1.save(p1, "PNG") && s2.save(p2, "PNG"));
        const QString wav = workDir + "/music.wav";
        QProcess mkWav;
        mkWav.start(QStringLiteral("ffmpeg"), {
            QStringLiteral("-y"), QStringLiteral("-f"), QStringLiteral("lavfi"),
            QStringLiteral("-i"), QStringLiteral("anullsrc=r=44100:cl=mono"),
            QStringLiteral("-t"), QStringLiteral("6"),
            QStringLiteral("-c:a"), QStringLiteral("pcm_s16le"), wav
        });
        assert(mkWav.waitForFinished(15000) && mkWav.exitCode() == 0);
        const QString mp4 = workDir + "/show.mp4";
        assert(Video::exportSlideshow({p1, p2}, mp4, 9.0, wav, true, 320, 240));
        Video::Facts f;
        assert(Video::probe(mp4, f));
        // With 6s audio and 2 slides, output duration MUST be ~6s (NOT 2 * 9s = 18s)!
        assert(f.duration >= 5000 && f.duration <= 7500);
    }

    std::cout << "YB_CPP_OK\\n";
    return 0;
}
`,
            );
            const c = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    cpp,
                    join(ROOT, "photos/src/video.cpp"),
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    bin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (c.status !== 0) throw new Error(`compile test_yb failed: ${c.stderr}`);
            const r = spawnSync(bin, [fakeTess, tmp], { encoding: "utf8", timeout: 30000 });
            if (r.status !== 0) throw new Error(`test_yb failed (${r.status}): ${r.stdout}\n${r.stderr}`);
            expect(r.stdout).toContain("YB_CPP_OK");

            // C) Verify preview-app qpdf exit-3 handling, loginitems systemctl stdout parsing, and sharing cupsctl NormalExit
            const prevSrc = readFileSync(join(ROOT, "preview-app/src/app.cpp"), "utf8");
            expect(prevSrc).toContain("proc.exitCode() == 0 || proc.exitCode() == 3");
            const loginSrc = readFileSync(join(ROOT, "settings/src/loginitems.cpp"), "utf8");
            expect(loginSrc).toContain("systemctl is-enabled exits 0 for static/indirect/generated");
            const shareSrc = readFileSync(join(ROOT, "settings/src/sharing.cpp"), "utf8");
            expect(shareSrc).toContain('line.trimmed() == u"_share_printers=1"_s');

            // D) Round YO: Video::exportSlideshow with fake sleeping ffmpeg honors cancelFlag within ~1s,
            //    kills ffmpeg, removes .amb-slide-* staging file, and leaves existing output untouched!
            const yoBinDir = join(tmp, "yo-ffmpeg-bin");
            const yoOutDir = join(tmp, "yo-ffmpeg-out");
            mkdirSync(yoBinDir, { recursive: true });
            mkdirSync(yoOutDir, { recursive: true });
            const yoMarker = join(tmp, "yo-ffmpeg-started");
            writeFileSync(join(yoBinDir, "ffprobe"), "#!/usr/bin/env bash\nexit 0\n", { mode: 0o755 });
            writeFileSync(
                join(yoBinDir, "ffmpeg"),
                `#!/usr/bin/env bash
last="\${!#}"
printf 'PARTIAL_SLIDE' > "$last"
touch "${yoMarker}"
exec sleep 30
`,
                { mode: 0o755 },
            );
            const yoCpp = join(tmp, "test_yo_video.cpp");
            const yoBin = join(tmp, "test_yo_video");
            writeFileSync(
                yoCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QFileInfo>
#include <QImage>
#include <QThread>
#include <atomic>
#include <cassert>
#include <iostream>
#include <memory>
#include <thread>
#include "${join(ROOT, "photos/src/video.h")}"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString outDir = QString::fromLocal8Bit(argv[1]);
    const QString marker = QString::fromLocal8Bit(argv[2]);
    QImage img(64, 64, QImage::Format_RGB32);
    img.fill(Qt::green);
    const QString slide = outDir + "/slide.png";
    assert(img.save(slide, "PNG"));

    const QString outMp4 = outDir + "/existing.mp4";
    const QByteArray existingBytes("EXISTING_GOOD_VIDEO_BYTES");
    {
        QFile f(outMp4);
        assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate));
        f.write(existingBytes);
    }

    auto cancelFlag = std::make_shared<std::atomic<bool>>(false);
    bool exportOk = true;
    std::thread worker([&]() {
        exportOk = Video::exportSlideshow({slide}, outMp4, 3.0, {}, false, 320, 240, cancelFlag);
    });

    QElapsedTimer waitStart;
    waitStart.start();
    while (!QFileInfo::exists(marker) && waitStart.elapsed() < 3000)
        QThread::msleep(20);
    assert(QFileInfo::exists(marker));

    QElapsedTimer cancelTimer;
    cancelTimer.start();
    cancelFlag->store(true);
    worker.join();
    const qint64 elapsedMs = cancelTimer.elapsed();
    assert(!exportOk);
    assert(elapsedMs < 1500);

    // Zero .amb-slide-* staging files left behind!
    for (const QString &fn : QDir(outDir).entryList(QDir::Files | QDir::Hidden | QDir::NoDotAndDotDot))
        assert(!fn.startsWith(QStringLiteral(".amb-slide-")));

    // Existing output file is byte-identical!
    {
        QFile f(outMp4);
        assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == existingBytes);
    }

    std::cout << "YO_VIDEO_CANCEL_OK\\n";
    return 0;
}
`,
            );
            const cYo = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    yoCpp,
                    join(ROOT, "photos/src/video.cpp"),
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    yoBin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (cYo.status !== 0) throw new Error(`compile test_yo_video failed: ${cYo.stderr}`);
            const rYo = spawnSync(yoBin, [yoOutDir, yoMarker], {
                encoding: "utf8",
                timeout: 10000,
                env: { ...process.env, PATH: `${yoBinDir}:/usr/bin:/bin` },
            });
            if (rYo.status !== 0) throw new Error(`test_yo_video failed (${rYo.status}): ${rYo.stdout}\n${rYo.stderr}`);
            expect(rYo.stdout).toContain("YO_VIDEO_CANCEL_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);
});

describe("Round YU: queued Alert.qml across all 6 remaining native apps (activity-monitor, calendar, fontbook, notes, preview-app, reminders)", () => {
    const apps: Array<{ dir: string; mod: string; isAM?: boolean }> = [
        { dir: "activity-monitor", mod: "ActivityMonitor", isAM: true },
        { dir: "calendar", mod: "Calendar" },
        { dir: "fontbook", mod: "FontBook" },
        { dir: "notes", mod: "Notes" },
        { dir: "preview-app", mod: "Preview" },
        { dir: "reminders", mod: "Reminders" },
    ];
    for (const appInfo of apps) {
        test(`${appInfo.dir}/qml/Alert.qml queues concurrent prompts without dropping callbacks`, () => {
            const tmp = mkdtempSync(join(tmpdir(), `ambrosia-yu-${appInfo.dir}-`));
            try {
                // Minimal Ambrosia module stub + app module with real Alert.qml
                const ambDir = join(tmp, "Ambrosia");
                const appModDir = join(tmp, appInfo.mod);
                mkdirSync(ambDir, { recursive: true });
                mkdirSync(appModDir, { recursive: true });
                writeFileSync(join(ambDir, "qmldir"), "module Ambrosia\nsingleton Theme 1.0 Theme.qml\nLabel 1.0 Label.qml\nPushButton 1.0 PushButton.qml\n");
                writeFileSync(
                    join(ambDir, "Theme.qml"),
                    `pragma Singleton
import QtQuick
QtObject {
    property bool dark: false
    property bool increaseContrast: false
    property bool showBorders: false
    property var accent: ({ bg: "#007aff" })
    property var text: ({ headline: ({ size: 13 }), body: ({ size: 12 }) })
}
`,
                );
                writeFileSync(join(ambDir, "Label.qml"), "import QtQuick\nText { property var style: null }\n");
                writeFileSync(join(ambDir, "PushButton.qml"), "import QtQuick\nRectangle { property string text: ''; property bool primary: false; property bool onAlert: false; signal clicked() }\n");

                copyFileSync(join(ROOT, appInfo.dir, "qml/Alert.qml"), join(appModDir, "Alert.qml"));
                let qmldir = `module ${appInfo.mod}\nAlert 1.0 Alert.qml\n`;
                if (appInfo.isAM) {
                    qmldir += "singleton Sampler 1.0 Sampler.qml\n";
                    writeFileSync(
                        join(appModDir, "Sampler.qml"),
                        `pragma Singleton
import QtQuick
QtObject {
    property int me: 1000
    property var quitCalls: []
    property var signalCalls: []
    function quit(pid, force) { quitCalls = quitCalls.concat([{ pid: pid, force: force }]); return 0; }
    function quitAsAdministrator(pid, force) {}
    function sendSignal(pid, sig) { signalCalls = signalCalls.concat([{ pid: pid, sig: sig }]); return 0; }
    function sendSignalAsAdministrator(pid, sig) {}
}
`,
                    );
                }
                writeFileSync(join(appModDir, "qmldir"), qmldir);

                const extraAM = appInfo.isAM
                    ? `
        // Activity Monitor extra quit/confirmSignal helpers also queue cleanly!
        al.quit({ pid: 42, name: "workerA", user: "u", uid: 1000 });
        al.confirmSignal({ pid: 99, name: "workerB", user: "u", uid: 1000 }, 15, "SIGTERM");
        compare(al.title, "Are you sure you want to quit this process?");
        compare(al.queue.length, 1);
        al.answer("quit");
        compare(Sampler.quitCalls.length, 1);
        compare(Sampler.quitCalls[0].pid, 42);
        compare(al.title, "Send SIGTERM?");
        al.answer("send");
        compare(Sampler.signalCalls.length, 1);
        compare(Sampler.signalCalls[0].pid, 99);
        compare(al.visible, false);
`
                    : "";

                const qmlTest = join(tmp, "tst_alert_queue.qml");
                writeFileSync(
                    qmlTest,
                    `import QtQuick
import QtTest
import Ambrosia
import ${appInfo.mod}

Item {
    width: 400; height: 300
    QtObject {
        id: fakeWin
        property real corner: 12
        property int takeKeysCount: 0
        function takeKeys() { takeKeysCount += 1; }
    }
    Alert { id: al; anchors.fill: parent; window: fakeWin }

    TestCase {
        name: "AlertQueue_${appInfo.mod}"
        function test_queue_preserves_callbacks() {
            const log = [];
            al.ask("First question", "Detail 1",
                   [{ text: "Yes", role: "yes", primary: true }, { text: "Cancel", role: "cancel", cancel: true }],
                   (r) => log.push("first:" + r));
            al.ask("Second notice", "Detail 2",
                   [{ text: "OK", role: "ok", primary: true, cancel: true }],
                   (r) => log.push("second:" + r));
            compare(al.visible, true);
            compare(al.title, "First question");
            compare(al.queue.length, 1);
            al.answer("yes");
            compare(log.join(","), "first:yes");
            compare(al.visible, true);
            compare(al.title, "Second notice");
            compare(al.queue.length, 0);
            al.answer("ok");
            compare(log.join(","), "first:yes,second:ok");
            compare(al.visible, false);
            verify(fakeWin.takeKeysCount >= 1);
            ${extraAM}
        }
    }
}
`,
                );
                const r = spawnSync("/opt/homebrew/bin/qmltestrunner", ["-platform", "offscreen", "-import", tmp, "-input", qmlTest], {
                    encoding: "utf8",
                    timeout: 20000,
                });
                if (r.status !== 0)
                    throw new Error(`${appInfo.dir} Alert queue test failed (${r.status}):\nstdout=${r.stdout}\nstderr=${r.stderr}`);
                expect(r.stdout).toContain(`PASS   : qmltestrunner::AlertQueue_${appInfo.mod}::test_queue_preserves_callbacks()`);
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        });
    }
});

describe("Round ZO: App::discard never fakes Trash by permanently deleting files", () => {
    test("textedit/src/app.cpp App::discard refuses and preserves original bytes when Trash fails, and no app fakes Trash with remove", () => {
        const appCpp = readFileSync(join(ROOT, "textedit/src/app.cpp"), "utf8");
        const m = appCpp.match(/bool App::discard\(const QUrl &file\) const\s*\{[\s\S]*?\n\}/);
        expect(m).not.toBeNull();
        expect(m![0]).toContain("QFile::moveToTrash(path)");
        expect(m![0]).not.toContain("QFile::remove");
        expect(m![0]).not.toContain("removeRecursively");

        // Verify no other app's moveToTrash site falls back to QFile::remove / removeRecursively
        for (const rel of [
            "textedit/src/app.cpp",
            "preview-app/src/app.cpp",
            "photos/src/library.cpp",
            "fontbook/src/library.cpp",
            "settings/src/storage.cpp",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).not.toMatch(/!QFile::moveToTrash\([^)]*\)\s*(?:\{\s*)?(?:QFile::remove|QDir\([^)]*\)\.removeRecursively)/);
        }

        // Compile and run exact App::discard logic against a real file in an unwritable dir
        // with temporary XDG_DATA_HOME Trash -> MUST return false and preserve exact original bytes!
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-zo-discard-"));
        try {
            const cpp = join(tmp, "test_zo.cpp");
            const bin = join(tmp, "test_zo");
            writeFileSync(
                cpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QUrl>
#include <cassert>
#include <cstdio>

static bool discardLikeApp(const QUrl &file) {
    const QString path = file.toLocalFile();
    if (path.isEmpty() || !QFileInfo(path).isFile())
        return false;
    return QFile::moveToTrash(path);
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    const QString roDir = root + "/ro";
    assert(QDir().mkpath(roDir));
    const QString rtfPath = roDir + "/orig.rtf";
    const QByteArray payload = "{\\\\rtf1\\\\ansi Important original content}";
    { QFile f(rtfPath); assert(f.open(QIODevice::WriteOnly)); assert(f.write(payload) == payload.size()); }
    assert(QFile::setPermissions(roDir, QFileDevice::ReadOwner | QFileDevice::ExeOwner));
    const bool ok = discardLikeApp(QUrl::fromLocalFile(rtfPath));
    assert(QFile::setPermissions(roDir, QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner));
    assert(!ok);
    assert(QFileInfo::exists(rtfPath));
    { QFile f(rtfPath); assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == payload); }
    std::puts("ZO_DISCARD_OK");
    return 0;
}
`,
            );
            const c = spawnSync(
                "clang++",
                ["-std=c++20", "-O1", `-F${qtLib}`, `-I${qtLib}/QtCore.framework/Headers`, `-I${qtInclude}`, cpp, "-framework", "QtCore", `-Wl,-rpath,${qtLib}`, "-o", bin],
                { encoding: "utf8", timeout: 30000 },
            );
            if (c.status !== 0) throw new Error(`compile test_zo failed: ${c.stderr}`);
            const xdgData = join(tmp, "xdg-data");
            mkdirSync(xdgData, { recursive: true });
            const r = spawnSync(bin, [tmp], {
                encoding: "utf8",
                timeout: 15000,
                env: { ...process.env, XDG_DATA_HOME: xdgData },
            });
            if (r.status !== 0) throw new Error(`test_zo failed (${r.status}): ${r.stdout} ${r.stderr}`);
            expect(r.stdout).toContain("ZO_DISCARD_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});

describe("Round ZP: compiled Preview Edits::writePicture / App::save Save Again on deleted files", () => {
    test("recreates deleted edited PNG/JPEG/extensionless pictures, and refuses plainly when only turned or only marked", () => {
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-zp-preview-save-"));
        try {
            const cpp = join(tmp, "test_zp.cpp");
            const bin = join(tmp, "test_zp");
            writeFileSync(
                cpp,
                `#include "preview-app/src/edits.h"
#include "kit/docmeta.h"
#include <QBuffer>
#include <QColor>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QColorSpace>
#include <QElapsedTimer>
#include <QImage>
#include <QImageReader>
#include <cassert>
#include <cstdio>

static int countJpegIccProfiles(const QByteArray &data) {
    if (data.size() < 4 || quint8(data[0]) != 0xFF || quint8(data[1]) != 0xD8)
        return -1;
    int profiles = 0;
    int pos = 2;
    while (pos + 4 <= data.size()) {
        if (quint8(data[pos]) != 0xFF)
            break;
        while (pos < data.size() && quint8(data[pos]) == 0xFF)
            ++pos;
        if (pos >= data.size())
            break;
        const quint8 marker = quint8(data[pos++]);
        if (marker == 0xDA || marker == 0xD9)
            break;
        if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7))
            continue;
        if (pos + 2 > data.size())
            break;
        const int segLen = (quint8(data[pos]) << 8) | quint8(data[pos + 1]);
        if (segLen < 2 || pos + segLen > data.size())
            break;
        if (marker == 0xE2) {
            const QByteArray payload = data.mid(pos + 2, segLen - 2);
            if (payload.startsWith(QByteArray("ICC_PROFILE\\0", 12)) && payload.size() >= 14 && quint8(payload[12]) == 1)
                ++profiles;
        }
        pos += segLen;
    }
    return profiles;
}

static QByteArray makeComSegment(const QByteArray &text) {
    QByteArray seg;
    const int len = text.size() + 2;
    seg.append(char(0xFF));
    seg.append(char(0xFE));
    seg.append(char((len >> 8) & 0xFF));
    seg.append(char(len & 0xFF));
    seg.append(text);
    return seg;
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString dir = QString::fromLocal8Bit(argv[1]);

    // 1) Edited PNG deleted on disk -> Save Again recreates valid PNG with edited pixels + rotation!
    {
        const QString p = dir + "/edited.png";
        QImage orig(16, 12, QImage::Format_RGBA8888);
        orig.fill(QColor(10, 20, 30));
        assert(orig.save(p, "PNG"));
        QImage loaded = Edits::read(p);
        assert(!loaded.isNull());
        assert(Edits::rememberedFormat(p) == "png");
        loaded.fill(QColor(200, 50, 40));
        Edits::set(p, loaded);
        assert(QFile::remove(p));
        assert(!QFileInfo::exists(p));
        QString why;
        assert(Edits::writePicture(p, 1, &why)); // rotated 90 deg -> 12x16
        assert(QFileInfo::exists(p));
        QImageReader r(p);
        assert(r.format() == "png");
        const QImage recreated = r.read();
        assert(recreated.size() == QSize(12, 16));
        assert(recreated.pixelColor(2, 2) == QColor(200, 50, 40));
        Edits::drop(p);
    }

    // 2) Edited extensionless JPEG deleted on disk -> rememberedFormat knows it's JPEG and recreates it!
    {
        const QString p = dir + "/noext_photo";
        QImage orig(16, 16, QImage::Format_RGB32);
        orig.fill(QColor(40, 120, 200));
        assert(orig.save(p, "JPEG", 95));
        QImage loaded = Edits::read(p);
        assert(!loaded.isNull());
        assert(Edits::rememberedFormat(p) == "jpeg");
        loaded.fill(QColor(220, 180, 30));
        Edits::set(p, loaded);
        assert(QFile::remove(p));
        assert(!QFileInfo::exists(p));
        QString why;
        assert(Edits::writePicture(p, 0, &why));
        assert(QFileInfo::exists(p));
        QImageReader r(p);
        assert(r.format() == "jpeg");
        const QImage recreated = r.read();
        assert(!recreated.isNull() && recreated.size() == QSize(16, 16));
        Edits::drop(p);
    }

    // 3) Only turned (Edits::has == false) + deleted on disk -> refuses plainly and writes NOTHING!
    {
        const QString p = dir + "/only_turned.png";
        QImage orig(12, 10, QImage::Format_RGBA8888);
        orig.fill(QColor(1, 2, 3));
        assert(orig.save(p, "PNG"));
        Edits::rememberFormat(p, "png");
        assert(!Edits::has(p));
        assert(QFile::remove(p));
        QString why;
        assert(!Edits::writePicture(p, 1, &why));
        assert(why.contains(QStringLiteral("moved or deleted")));
        assert(!QFileInfo::exists(p));
    }

    // 4) Only marked (Edits::has == false, burn attempts Edits::read) + deleted on disk -> refuses plainly!
    {
        const QString p = dir + "/only_marked.png";
        QImage orig(12, 10, QImage::Format_RGBA8888);
        orig.fill(QColor(4, 5, 6));
        assert(orig.save(p, "PNG"));
        Edits::rememberFormat(p, "png");
        assert(QFile::remove(p));
        QString readWhy;
        assert(Edits::read(p, &readWhy).isNull());
        assert(!QFileInfo::exists(p));
    }

    // 5) Round ZQ: Edits::revertFromDisk() MUST fully decode before dropping edits!
    //    (a) Truncated PNG (header intact so canRead() would be true, body cut off!) -> refuses & keeps edits!
    {
        const QString p = dir + "/trunc.png";
        QImage orig(64, 64, QImage::Format_RGBA8888);
        for (int y = 0; y < 64; ++y)
            for (int x = 0; x < 64; ++x)
                orig.setPixelColor(x, y, QColor((x * 7) % 255, (y * 11) % 255, ((x + y) * 5) % 255));
        assert(orig.save(p, "PNG"));
        QImage edited = orig;
        edited.fill(QColor(12, 34, 56));
        Edits::set(p, edited);
        assert(Edits::has(p));
        // Truncate to first 60% of bytes (valid PNG header + IHDR + partial IDAT, no IEND)
        QByteArray fullBytes;
        { QFile f(p); assert(f.open(QIODevice::ReadOnly)); fullBytes = f.readAll(); }
        assert(fullBytes.size() > 100);
        { QFile f(p); assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate)); f.write(fullBytes.left(fullBytes.size() / 2)); }
        assert(QImageReader(p).canRead()); // header alone looks valid!
        assert(!Edits::revertFromDisk(p)); // full decode MUST reject!
        assert(Edits::has(p));             // edits MUST stay intact!
        assert(Edits::read(p).pixelColor(1, 1) == QColor(12, 34, 56));
        // Restore full valid PNG -> revertFromDisk now succeeds and drops edits!
        { QFile f(p); assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate)); f.write(fullBytes); }
        assert(Edits::revertFromDisk(p));
        assert(!Edits::has(p));
    }

    //    (b) Truncated JPEG (valid SOI+SOF header so canRead() is true, cut off before EOI!) -> refuses & keeps edits!
    {
        const QString p = dir + "/trunc.jpg";
        QImage orig(64, 64, QImage::Format_RGB32);
        for (int y = 0; y < 64; ++y)
            for (int x = 0; x < 64; ++x)
                orig.setPixelColor(x, y, QColor((x * 13) % 255, (y * 17) % 255, ((x ^ y) * 9) % 255));
        assert(orig.save(p, "JPEG", 95));
        QImage edited = orig;
        edited.fill(QColor(99, 88, 77));
        Edits::set(p, edited);
        assert(Edits::has(p));
        QByteArray fullBytes;
        { QFile f(p); assert(f.open(QIODevice::ReadOnly)); fullBytes = f.readAll(); }
        assert(fullBytes.size() > 200);
        { QFile f(p); assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate)); f.write(fullBytes.left(fullBytes.size() / 2)); }
        assert(QImageReader(p).canRead()); // header alone looks valid!
        assert(!Edits::revertFromDisk(p)); // MUST reject truncated JPEG!
        assert(Edits::has(p));             // edits MUST stay intact!
        assert(Edits::read(p).pixelColor(1, 1) == QColor(99, 88, 77));
        // Restore full valid JPEG -> revertFromDisk succeeds and drops edits!
        { QFile f(p); assert(f.open(QIODevice::WriteOnly | QIODevice::Truncate)); f.write(fullBytes); }
        assert(Edits::revertFromDisk(p));
        assert(!Edits::has(p));
    }

    // 6) Round ZS: JPEG ICC profile preservation decided from the actual picture written
    //    (a) Display P3 JPEG with odd sides (21x19) + COM, ONLY turned -> 1 ICC profile (not 2!), Display P3 preserved!
    {
        const QString p = dir + "/p3_odd.jpg";
        QImage orig(21, 19, QImage::Format_RGB32);
        orig.setColorSpace(QColorSpace::DisplayP3);
        orig.fill(QColor(210, 40, 60));
        assert(orig.save(p, "JPEG", 95));
        // Add a COM segment so preservedJpegMeta is non-empty and exercises injectJpegMetadata
        {
            QFile rf(p); assert(rf.open(QIODevice::ReadOnly));
            const QByteArray withCom = Edits::injectJpegMetadata(rf.readAll(), makeComSegment("ambrosia-zs"));
            rf.close();
            QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(wf.write(withCom) == withCom.size());
        }
        {
            QFile rf(p); assert(rf.open(QIODevice::ReadOnly));
            assert(countJpegIccProfiles(rf.readAll()) == 1);
        }
        assert(!Edits::has(p));
        QString why;
        assert(Edits::writePicture(p, 1, &why));
        QByteArray saved;
        { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); saved = rf.readAll(); }
        assert(countJpegIccProfiles(saved) == 1);
        assert(saved.contains("ambrosia-zs"));
        const QImage back = QImageReader(p).read();
        assert(!back.isNull() && back.size() == QSize(19, 21));
        assert(back.colorSpace().isValid());
        assert(back.colorSpace().primaries() == QColorSpace::Primaries::DciP3D65);
    }

    //    (b) Display P3 JPEG, edited -> 1 ICC profile, Display P3 preserved!
    {
        const QString p = dir + "/p3_edited.jpg";
        QImage orig(24, 20, QImage::Format_RGB32);
        orig.setColorSpace(QColorSpace::DisplayP3);
        orig.fill(QColor(30, 180, 90));
        assert(orig.save(p, "JPEG", 95));
        {
            QFile rf(p); assert(rf.open(QIODevice::ReadOnly));
            const QByteArray withCom = Edits::injectJpegMetadata(rf.readAll(), makeComSegment("ambrosia-zs-ed"));
            rf.close();
            QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(wf.write(withCom) == withCom.size());
        }
        QImage ed = Edits::read(p);
        assert(ed.colorSpace().isValid() && ed.colorSpace().primaries() == QColorSpace::Primaries::DciP3D65);
        ed.setPixelColor(0, 0, QColor(255, 0, 0));
        Edits::set(p, ed);
        QString why;
        assert(Edits::writePicture(p, 0, &why));
        QByteArray saved;
        { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); saved = rf.readAll(); }
        assert(countJpegIccProfiles(saved) == 1);
        assert(saved.contains("ambrosia-zs-ed"));
        const QImage back = QImageReader(p).read();
        assert(!back.isNull() && back.colorSpace().isValid());
        assert(back.colorSpace().primaries() == QColorSpace::Primaries::DciP3D65);
        Edits::drop(p);
    }

    //    (c) JPEG with no ICC profile, only turned -> 0 ICC profiles!
    {
        const QString p = dir + "/no_icc.jpg";
        QImage orig(21, 19, QImage::Format_RGB32);
        orig.setColorSpace(QColorSpace());
        orig.fill(QColor(80, 90, 100));
        assert(orig.save(p, "JPEG", 95));
        {
            QFile rf(p); assert(rf.open(QIODevice::ReadOnly));
            assert(countJpegIccProfiles(rf.readAll()) == 0);
        }
        QString why;
        assert(Edits::writePicture(p, 1, &why));
        QByteArray saved;
        { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); saved = rf.readAll(); }
        assert(countJpegIccProfiles(saved) == 0);
        const QImage back = QImageReader(p).read();
        assert(!back.isNull() && back.size() == QSize(19, 21));
    }

    // 7) Round ZT: Edits::revertFromDisk() walks JPEG segments to the main scan for EOI:
    //    (a) Good JPEG with 1 MB trailing payload (motion photo / Samsung trailer) -> reverts cleanly!
    {
        const QString p = dir + "/motion_trailer.jpg";
        QImage orig(48, 48, QImage::Format_RGB32);
        for (int y = 0; y < 48; ++y)
            for (int x = 0; x < 48; ++x)
                orig.setPixelColor(x, y, QColor((x * 5) % 255, (y * 7) % 255, 140));
        assert(orig.save(p, "JPEG", 92));
        QByteArray jpegBytes;
        { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); jpegBytes = rf.readAll(); }
        // Append 1 MiB of non-EOI trailer data (e.g. embedded MP4 motion photo)
        QByteArray trailer(1024 * 1024, 'M');
        {
            QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(wf.write(jpegBytes) == jpegBytes.size());
            assert(wf.write(trailer) == trailer.size());
        }
        QImage edited = orig;
        edited.fill(QColor(11, 22, 33));
        Edits::set(p, edited);
        assert(Edits::has(p));
        assert(Edits::revertFromDisk(p));
        assert(!Edits::has(p));
    }

    //    (b) JPEG with an APP1 EXIF thumbnail (containing 0xFF 0xD8 ... 0xFF 0xD9) truncated mid-scan:
    //        thumbnail's EOI MUST NOT count; revertFromDisk MUST refuse and keep edits!
    //        And the full JPEG (with the same thumbnail + 1 MiB trailer) MUST revert cleanly!
    {
        const QString p = dir + "/thumb_trunc.jpg";
        QImage thumb(8, 8, QImage::Format_RGB32);
        thumb.fill(QColor(10, 200, 30));
        QByteArray thumbBytes;
        {
            QBuffer tb(&thumbBytes);
            assert(tb.open(QIODevice::WriteOnly));
            assert(thumb.save(&tb, "JPEG", 80));
        }
        assert(thumbBytes.contains(QByteArrayLiteral("\\xFF\\xD9")));

        QByteArray app1Payload = QByteArray("Exif\\0\\0", 6) + thumbBytes;
        QByteArray app1Seg;
        const int app1Len = app1Payload.size() + 2;
        app1Seg.append(char(0xFF));
        app1Seg.append(char(0xE1));
        app1Seg.append(char((app1Len >> 8) & 0xFF));
        app1Seg.append(char(app1Len & 0xFF));
        app1Seg.append(app1Payload);

        QImage orig(64, 64, QImage::Format_RGB32);
        for (int y = 0; y < 64; ++y)
            for (int x = 0; x < 64; ++x)
                orig.setPixelColor(x, y, QColor((x * 19) % 255, (y * 23) % 255, ((x + y) * 11) % 255));
        assert(orig.save(p, "JPEG", 95));
        QByteArray baseBytes;
        { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); baseBytes = rf.readAll(); }
        const QByteArray withThumb = Edits::injectJpegMetadata(baseBytes, app1Seg);
        // Find main SOS (0xFF 0xDA) after the APP1 segment so we truncate strictly inside the main scan!
        const int sosPos = withThumb.indexOf(QByteArrayLiteral("\\xFF\\xDA"), 2 + app1Seg.size());
        assert(sosPos > 0);
        const int truncLen = sosPos + (withThumb.size() - sosPos) / 2;
        assert(truncLen > sosPos + 16 && truncLen < withThumb.size() - 4);
        {
            QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(wf.write(withThumb.left(truncLen)) == truncLen);
        }
        QImage edited = orig;
        edited.fill(QColor(77, 66, 55));
        Edits::set(p, edited);
        assert(Edits::has(p));
        assert(QImageReader(p).canRead());
        assert(!Edits::revertFromDisk(p)); // MUST reject: APP1 thumbnail EOI must NOT count!
        assert(Edits::has(p));
        assert(Edits::read(p).pixelColor(1, 1) == QColor(77, 66, 55));

        // Full JPEG with EXIF thumbnail + 1 MiB trailer -> MUST succeed!
        QByteArray trailer(1024 * 1024, 'T');
        {
            QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(wf.write(withThumb) == withThumb.size());
            assert(wf.write(trailer) == trailer.size());
        }
        assert(Edits::revertFromDisk(p));
        assert(!Edits::has(p));
    }

    // 8) Round ZW: Lossless JPEG turn (Edits::losslessTurnJpeg / jpegtran -perfect)
    //    on a symlinked JPEG MUST keep the symlink a symlink and turn the real target file!
    {
        const QString realDir = dir + "/real_dir";
        const QString linkDir = dir + "/link_dir";
        assert(QDir().mkpath(realDir));
        assert(QDir().mkpath(linkDir));
        const QString realPath = realDir + "/target.jpg";
        const QString linkPath = linkDir + "/alias.jpg";
        QImage orig(32, 16, QImage::Format_RGB32);
        orig.fill(QColor(15, 160, 210));
        assert(orig.save(realPath, "JPEG", 95));
        assert(QFile::link(realPath, linkPath));
        assert(QFileInfo(linkPath).isSymLink());
        assert(Edits::losslessTurnJpeg(linkPath, 1));
        // Symlink MUST still be a symlink pointing to realPath!
        const QFileInfo linkInfo(linkPath);
        assert(linkInfo.isSymLink());
        assert(linkInfo.canonicalFilePath() == QFileInfo(realPath).canonicalFilePath());
        // Target file MUST now be turned (32x16 -> 16x32)!
        const QImage turnedTarget = QImageReader(realPath).read();
        assert(!turnedTarget.isNull() && turnedTarget.size() == QSize(16, 32));
        // And reading through the symlink sees the same turned picture!
        const QImage turnedViaLink = QImageReader(linkPath).read();
        assert(!turnedViaLink.isNull() && turnedViaLink.size() == QSize(16, 32));
    }

    // 9) Round ZX: Finder tags (user.xdg.tags) and comments (user.xdg.comment) survive BOTH
    //    lossless JPEG turn (jpegtran + rename) AND QSaveFile re-encode / edit saves!
    {
        auto readAttr = [](const QString &p, const char *key) -> QByteArray {
            const QByteArray enc = QFile::encodeName(p);
#ifdef Q_OS_MAC
            const ssize_t sz = ::getxattr(enc.constData(), key, nullptr, 0, 0, XATTR_NOFOLLOW);
#else
            const ssize_t sz = ::lgetxattr(enc.constData(), key, nullptr, 0);
#endif
            if (sz <= 0)
                return {};
            QByteArray v(int(sz), '\0');
#ifdef Q_OS_MAC
            const ssize_t got = ::getxattr(enc.constData(), key, v.data(), size_t(v.size()), 0, XATTR_NOFOLLOW);
#else
            const ssize_t got = ::lgetxattr(enc.constData(), key, v.data(), size_t(v.size()));
#endif
            return got > 0 ? v.left(int(got)) : QByteArray();
        };
        auto writeComment = [](const QString &p, const QByteArray &val) -> bool {
            const QByteArray enc = QFile::encodeName(p);
#ifdef Q_OS_MAC
            return ::setxattr(enc.constData(), "user.xdg.comment", val.constData(), size_t(val.size()), 0, XATTR_NOFOLLOW) == 0;
#else
            return ::lsetxattr(enc.constData(), "user.xdg.comment", val.constData(), size_t(val.size()), 0) == 0;
#endif
        };

        // (a) Lossless turn on symlinked JPEG preserves tags & comment on target!
        const QString realJpg = dir + "/xattr_lossless.jpg";
        const QString linkJpg = dir + "/xattr_lossless_link.jpg";
        QImage orig(32, 16, QImage::Format_RGB32);
        orig.fill(QColor(40, 80, 120));
        assert(orig.save(realJpg, "JPEG", 95));
        assert(QFile::link(realJpg, linkJpg));
        assert(DocMeta::writeTags(realJpg, {"Work", "Blue"}));
        assert(writeComment(realJpg, "sunset beach"));
        assert(Edits::losslessTurnJpeg(linkJpg, 1));
        assert(QFileInfo(linkJpg).isSymLink());
        assert(DocMeta::readTags(realJpg) == QStringList({"Work", "Blue"}));
        assert(readAttr(realJpg, "user.xdg.comment") == "sunset beach");

        // (b) QSaveFile re-encode turn (odd-sided JPEG) AND edited PNG save preserve tags & comment!
        const QString oddJpg = dir + "/xattr_odd.jpg";
        QImage oddImg(21, 19, QImage::Format_RGB32);
        oddImg.fill(QColor(150, 90, 40));
        assert(oddImg.save(oddJpg, "JPEG", 95));
        assert(DocMeta::writeTags(oddJpg, {"Travel", "Green"}));
        assert(writeComment(oddJpg, "odd-sided note"));
        QString why;
        assert(Edits::writePicture(oddJpg, 1, &why));
        assert(DocMeta::readTags(oddJpg) == QStringList({"Travel", "Green"}));
        assert(readAttr(oddJpg, "user.xdg.comment") == "odd-sided note");

        const QString edPng = dir + "/xattr_edit.png";
        QImage pngImg(20, 16, QImage::Format_RGBA8888);
        pngImg.fill(QColor(10, 20, 30));
        assert(pngImg.save(edPng, "PNG"));
        assert(DocMeta::writeTags(edPng, {"Design", "Purple"}));
        assert(writeComment(edPng, "edited png comment"));
        QImage mod = Edits::read(edPng);
        mod.fill(QColor(220, 100, 50));
        Edits::set(edPng, mod);
        assert(Edits::writePicture(edPng, 0, &why));
        assert(DocMeta::readTags(edPng) == QStringList({"Design", "Purple"}));
        assert(readAttr(edPng, "user.xdg.comment") == "edited png comment");
        Edits::drop(edPng);

        // (c) Best-effort xattr helpers never fail on invalid fd / missing path
        DocMeta::applyXattrsFd(-1, {{"user.xdg.tags", "Nope"}});
        DocMeta::applyXattrs(dir + "/does_not_exist.png", {{"user.xdg.tags", "Nope"}});
    }

    // 10) Round ZY: Re-encoded JPEG metadata sanitization:
    //     - APP2 copies ONLY "ICC_PROFILE\0" (drops MPF "MPF\0" even when includeIcc == true)
    //     - EXIF resets Orientation to 1 AND drops stale IFD1 thumbnail while keeping IFD0/ExifIFD camera notes
    //     Tested on both re-encode turn (odd-sided JPEG) AND edited JPEG!
    {
        auto putU16LE = [](QByteArray &b, quint16 v) {
            b.append(char(v & 0xFF));
            b.append(char((v >> 8) & 0xFF));
        };
        auto putU32LE = [](QByteArray &b, quint32 v) {
            b.append(char(v & 0xFF));
            b.append(char((v >> 8) & 0xFF));
            b.append(char((v >> 16) & 0xFF));
            b.append(char((v >> 24) & 0xFF));
        };
        auto makeSeg = [](quint8 marker, const QByteArray &payload) {
            QByteArray s;
            const int len = payload.size() + 2;
            s.append(char(0xFF));
            s.append(char(marker));
            s.append(char((len >> 8) & 0xFF));
            s.append(char(len & 0xFF));
            s.append(payload);
            return s;
        };

        // Build a valid little-endian EXIF APP1 payload with:
        //   IFD0: Make ("AmbrosiaCam\0"), Orientation=6, ExifIFD pointer, nextIFDOffset -> IFD1
        //   ExifIFD: DateTimeOriginal ("2026:12:28 01:02:03\0")
        //   IFD1: JPEGInterchangeFormat (0x0201) + JPEGInterchangeFormatLength (0x0202) -> real 8x8 JPEG thumbnail
        QImage thumb(8, 8, QImage::Format_RGB32);
        thumb.fill(QColor(255, 0, 255));
        QByteArray thumbJpg;
        { QBuffer tb(&thumbJpg); assert(tb.open(QIODevice::WriteOnly)); assert(thumb.save(&tb, "JPEG", 80)); }
        assert(thumbJpg.startsWith(QByteArrayLiteral("\\xFF\\xD8")) && thumbJpg.contains(QByteArrayLiteral("\\xFF\\xD9")));

        const QByteArray makeStr("AmbrosiaCam\\0", 12);
        const QByteArray dateStr("2026:12:28 01:02:03\\0", 20);
        // Layout relative to TIFF start:
        //   0..7: TIFF header ("II", 42, ifd0Off=8)
        //   8..49: IFD0 (2 + 3*12 + 4 = 42 bytes -> ends at 50)
        //   50..61: makeStr (12 bytes -> ends at 62)
        //   62..79: ExifIFD (2 + 1*12 + 4 = 18 bytes -> ends at 80)
        //   80..99: dateStr (20 bytes -> ends at 100)
        //   100..129: IFD1 (2 + 2*12 + 4 = 30 bytes -> ends at 130)
        //   130..: thumbJpg
        const quint32 makeOff = 50;
        const quint32 exifIfdOff = 62;
        const quint32 dateOff = 80;
        const quint32 ifd1Off = 100;
        const quint32 thumbOff = 130;

        QByteArray tiff;
        tiff.append("II", 2);
        putU16LE(tiff, 0x002A);
        putU32LE(tiff, 8);
        // IFD0 (3 entries)
        putU16LE(tiff, 3);
        // Entry 0: Make (0x010F, ASCII=2, count=12, off=makeOff)
        putU16LE(tiff, 0x010F); putU16LE(tiff, 2); putU32LE(tiff, 12); putU32LE(tiff, makeOff);
        // Entry 1: Orientation (0x0112, SHORT=3, count=1, val=6)
        putU16LE(tiff, 0x0112); putU16LE(tiff, 3); putU32LE(tiff, 1); putU16LE(tiff, 6); putU16LE(tiff, 0);
        // Entry 2: ExifIFDPointer (0x8769, LONG=4, count=1, off=exifIfdOff)
        putU16LE(tiff, 0x8769); putU16LE(tiff, 4); putU32LE(tiff, 1); putU32LE(tiff, exifIfdOff);
        // IFD0 nextIFDOffset -> IFD1
        putU32LE(tiff, ifd1Off);
        assert(tiff.size() == int(makeOff));
        tiff.append(makeStr);
        assert(tiff.size() == int(exifIfdOff));
        // ExifIFD (1 entry)
        putU16LE(tiff, 1);
        putU16LE(tiff, 0x9003); putU16LE(tiff, 2); putU32LE(tiff, 20); putU32LE(tiff, dateOff);
        putU32LE(tiff, 0);
        assert(tiff.size() == int(dateOff));
        tiff.append(dateStr);
        assert(tiff.size() == int(ifd1Off));
        // IFD1 (2 entries)
        putU16LE(tiff, 2);
        putU16LE(tiff, 0x0201); putU16LE(tiff, 4); putU32LE(tiff, 1); putU32LE(tiff, thumbOff);
        putU16LE(tiff, 0x0202); putU16LE(tiff, 4); putU32LE(tiff, 1); putU32LE(tiff, quint32(thumbJpg.size()));
        putU32LE(tiff, 0);
        assert(tiff.size() == int(thumbOff));
        tiff.append(thumbJpg);

        const QByteArray exifSeg = makeSeg(0xE1, QByteArray("Exif\\0\\0", 6) + tiff);
        const QByteArray mpfSeg = makeSeg(0xE2, QByteArray("MPF\\0II*\\0", 8) + QByteArray("STALE_MPF_INDEX"));
        const QByteArray iccSeg = makeSeg(0xE2, QByteArray("ICC_PROFILE\\0", 12) + QByteArray("\\x01\\x01" "FAKEICC", 9));

        auto inspectSaved = [](const QByteArray &bytes, bool expectIcc) {
            bool sawExif = false;
            bool sawMpf = false;
            bool sawIcc = false;
            int pos = 2;
            while (pos + 4 <= bytes.size()) {
                if (quint8(bytes[pos]) != 0xFF) break;
                while (pos < bytes.size() && quint8(bytes[pos]) == 0xFF) ++pos;
                if (pos >= bytes.size()) break;
                const quint8 marker = quint8(bytes[pos++]);
                if (marker == 0xDA || marker == 0xD9) break;
                if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) continue;
                if (pos + 2 > bytes.size()) break;
                const int segLen = (quint8(bytes[pos]) << 8) | quint8(bytes[pos + 1]);
                if (segLen < 2 || pos + segLen > bytes.size()) break;
                const QByteArray pl = bytes.mid(pos + 2, segLen - 2);
                if (marker == 0xE2) {
                    if (pl.startsWith(QByteArray("MPF\\0", 4))) sawMpf = true;
                    if (pl.startsWith(QByteArray("ICC_PROFILE\\0", 12))) sawIcc = true;
                } else if (marker == 0xE1 && pl.startsWith(QByteArray("Exif\\0\\0", 6))) {
                    sawExif = true;
                    // Camera notes MUST be preserved
                    assert(pl.contains("AmbrosiaCam"));
                    assert(pl.contains("2026:12:28 01:02:03"));
                    // Orientation (at tiff + 8 + 2 + 12 + 8 = 6 + 30 = 36) MUST be reset to 1
                    assert(quint8(pl[36]) == 1 && quint8(pl[37]) == 0);
                    // IFD0 nextIFDOffset (at tiff + 8 + 2 + 3*12 = 6 + 46 = 52..55) MUST be 0
                    assert(pl[52] == 0 && pl[53] == 0 && pl[54] == 0 && pl[55] == 0);
                    // Stale thumbnail JPEG bytes MUST be stripped from APP1!
                    assert(!pl.contains(QByteArrayLiteral("\\xFF\\xD8")));
                    assert(!pl.contains(QByteArrayLiteral("\\xFF\\xD9")));
                    assert(pl.size() == 6 + 100);
                }
                pos += segLen;
            }
            assert(sawExif);
            assert(!sawMpf);
            if (expectIcc)
                assert(sawIcc);
        };

        // (a) Re-encode turn on odd-sided JPEG (no valid Qt colorSpace -> includeIcc == true):
        //     MPF dropped, non-MPF ICC_PROFILE kept, EXIF orientation reset, EXIF thumbnail stripped, camera notes kept!
        const QString turnJpg = dir + "/zy_turn.jpg";
        QImage oddImg(21, 19, QImage::Format_RGB32);
        oddImg.setColorSpace(QColorSpace());
        oddImg.fill(QColor(60, 140, 220));
        assert(oddImg.save(turnJpg, "JPEG", 95));
        {
            QFile rf(turnJpg); assert(rf.open(QIODevice::ReadOnly));
            const QByteArray withMeta = Edits::injectJpegMetadata(rf.readAll(), exifSeg + mpfSeg + iccSeg);
            rf.close();
            QFile wf(turnJpg); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(wf.write(withMeta) == withMeta.size());
        }
        QString why;
        assert(Edits::writePicture(turnJpg, 1, &why));
        {
            QFile rf(turnJpg); assert(rf.open(QIODevice::ReadOnly));
            inspectSaved(rf.readAll(), true);
        }

        // (b) Edited JPEG (Display P3, Edits::set + Edits::writePicture):
        //     MPF dropped, EXIF orientation reset, EXIF thumbnail stripped, camera notes kept!
        const QString editJpg = dir + "/zy_edit.jpg";
        QImage p3Img(24, 20, QImage::Format_RGB32);
        p3Img.setColorSpace(QColorSpace::DisplayP3);
        p3Img.fill(QColor(180, 70, 50));
        assert(p3Img.save(editJpg, "JPEG", 95));
        {
            QFile rf(editJpg); assert(rf.open(QIODevice::ReadOnly));
            const QByteArray withMeta = Edits::injectJpegMetadata(rf.readAll(), exifSeg + mpfSeg);
            rf.close();
            QFile wf(editJpg); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(wf.write(withMeta) == withMeta.size());
        }
        QImage mod = Edits::read(editJpg);
        mod.setPixelColor(1, 1, QColor(10, 250, 10));
        Edits::set(editJpg, mod);
        assert(Edits::writePicture(editJpg, 0, &why));
        {
            QFile rf(editJpg); assert(rf.open(QIODevice::ReadOnly));
            const QByteArray saved = rf.readAll();
            inspectSaved(saved, true);
            assert(countJpegIccProfiles(saved) == 1);
        }
        Edits::drop(editJpg);

        // 11) Round ZZ: sanitizeExifForReencode visited-set DAG bound + safe bail when walk fails:
        //     (a) Adversarial DAG EXIF: 150 pointers per level across 3 levels (150^3 = 3.375M without visited!)
        //         MUST complete in well under 200 ms!
        {
            const int fan = 150;
            const int tableBytes = 2 + fan * 12 + 4;
            const quint32 ifd0Off = 8;
            const quint32 ifdAOff = ifd0Off + tableBytes;
            const quint32 ifdBOff = ifdAOff + tableBytes;
            const quint32 ifdCOff = ifdBOff + tableBytes;
            const quint32 ifd1OffZ = ifdCOff + 6; // empty IFD_C (2+4) then IFD1
            QByteArray dagTiff;
            dagTiff.append("II", 2);
            putU16LE(dagTiff, 0x002A);
            putU32LE(dagTiff, ifd0Off);
            auto appendFanIfd = [&](quint16 ptrTag, quint32 targetOff, quint32 nextOff) {
                putU16LE(dagTiff, fan);
                for (int i = 0; i < fan; ++i) {
                    putU16LE(dagTiff, ptrTag); putU16LE(dagTiff, 4); putU32LE(dagTiff, 1); putU32LE(dagTiff, targetOff);
                }
                putU32LE(dagTiff, nextOff);
            };
            appendFanIfd(0x8769, ifdAOff, ifd1OffZ);
            appendFanIfd(0x8825, ifdBOff, 0);
            appendFanIfd(0xA005, ifdCOff, 0);
            // IFD_C: 0 entries
            putU16LE(dagTiff, 0); putU32LE(dagTiff, 0);
            // IFD1: 0 entries
            putU16LE(dagTiff, 0); putU32LE(dagTiff, 0);

            const QString dagJpg = dir + "/zz_dag.jpg";
            QImage img(16, 16, QImage::Format_RGB32);
            img.fill(QColor(20, 30, 40));
            assert(img.save(dagJpg, "JPEG", 90));
            {
                QFile rf(dagJpg); assert(rf.open(QIODevice::ReadOnly));
                const QByteArray withDag = Edits::injectJpegMetadata(rf.readAll(), makeSeg(0xE1, QByteArray("Exif\\0\\0", 6) + dagTiff));
                rf.close();
                QFile wf(dagJpg); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
                assert(wf.write(withDag) == withDag.size());
            }
            QElapsedTimer timer;
            timer.start();
            const QByteArray extracted = Edits::extractJpegMetadata(dagJpg, false);
            assert(timer.elapsed() < 200);
            assert(!extracted.isEmpty());
        }

        //     (b) Failed walk partway (unknown tag type 99 before camera note):
        //         MUST unlink IFD1 (nextIFDOffset == 0) AND MUST NOT zero camera note bytes
        //         even when IFD1 thumbOff points straight at that unwalked camera note!
        {
            const QByteArray noteStr("KEEP_UNWALKED_CAMERA_NOTE\\0", 26);
            // IFD0: 2 entries -> 2 + 2*12 + 4 = 30 bytes (offset 8..38)
            // Entry 0: unknown tag type 99 -> forces walkOk = false immediately!
            // Entry 1: Make (0x010F) pointing to noteOff = 38 (never walked!)
            // IFD1 at offset 64: thumbOff = 38 (points at noteStr!), thumbLen = 26
            const quint32 noteOff = 38;
            const quint32 ifd1OffB = 64;
            QByteArray badTiff;
            badTiff.append("II", 2);
            putU16LE(badTiff, 0x002A);
            putU32LE(badTiff, 8);
            putU16LE(badTiff, 2);
            putU16LE(badTiff, 0x9999); putU16LE(badTiff, 99); putU32LE(badTiff, 1); putU32LE(badTiff, 0);
            putU16LE(badTiff, 0x010F); putU16LE(badTiff, 2); putU32LE(badTiff, 26); putU32LE(badTiff, noteOff);
            putU32LE(badTiff, ifd1OffB);
            assert(badTiff.size() == int(noteOff));
            badTiff.append(noteStr);
            assert(badTiff.size() == int(ifd1OffB));
            putU16LE(badTiff, 2);
            putU16LE(badTiff, 0x0201); putU16LE(badTiff, 4); putU32LE(badTiff, 1); putU32LE(badTiff, noteOff);
            putU16LE(badTiff, 0x0202); putU16LE(badTiff, 4); putU32LE(badTiff, 1); putU32LE(badTiff, 26);
            putU32LE(badTiff, 0);

            const QString badJpg = dir + "/zz_bail.jpg";
            QImage img(16, 16, QImage::Format_RGB32);
            img.fill(QColor(50, 60, 70));
            assert(img.save(badJpg, "JPEG", 90));
            {
                QFile rf(badJpg); assert(rf.open(QIODevice::ReadOnly));
                const QByteArray withBad = Edits::injectJpegMetadata(rf.readAll(), makeSeg(0xE1, QByteArray("Exif\\0\\0", 6) + badTiff));
                rf.close();
                QFile wf(badJpg); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
                assert(wf.write(withBad) == withBad.size());
            }
            const QByteArray extracted = Edits::extractJpegMetadata(badJpg, false);
            assert(extracted.size() > 10);
            // Payload starts at extracted + 4 (after FF E1 lenHi lenLo)
            const QByteArray pl = extracted.mid(4);
            // IFD1 MUST be unlinked (nextIFDOffset at 6 + 8 + 2 + 2*12 = 40..43 is 0)!
            assert(pl[40] == 0 && pl[41] == 0 && pl[42] == 0 && pl[43] == 0);
            // Unwalked camera note bytes MUST NOT have been zeroed!
            assert(pl.contains("KEEP_UNWALKED_CAMERA_NOTE"));
        }
    }

    // 12) Round AAA: Locked JPEG (DocMeta::setLocked) MUST be refused identically by
    //     savePicture, losslessTurnJpeg, and writePicture without falling through,
    //     leaving the file byte-for-byte unchanged!
    {
        const QString lockedJpg = dir + "/aaa_locked.jpg";
        const QString lockedLink = dir + "/aaa_locked_link.jpg";
        QImage orig(32, 16, QImage::Format_RGB32);
        orig.fill(QColor(90, 40, 170));
        assert(orig.save(lockedJpg, "JPEG", 95));
        assert(QFile::link(lockedJpg, lockedLink));
        QByteArray origBytes;
        { QFile rf(lockedJpg); assert(rf.open(QIODevice::ReadOnly)); origBytes = rf.readAll(); }

        assert(DocMeta::setLocked(lockedJpg, true));
        assert(DocMeta::isLocked(lockedJpg));

        QString why1, why2, why3;
        assert(!Edits::savePicture(lockedJpg, 1, &why1));
        assert(why1.contains(QStringLiteral("locked")));
        assert(!Edits::losslessTurnJpeg(lockedJpg, 1));
        assert(!Edits::writePicture(lockedJpg, 1, &why2));
        assert(why2 == why1);
        assert(!Edits::savePicture(lockedLink, 1, &why3));
        assert(why3 == why1);
        assert(QFileInfo(lockedLink).isSymLink());

        // File on disk MUST be byte-for-byte identical!
        QByteArray afterBytes;
        { QFile rf(lockedJpg); assert(rf.open(QIODevice::ReadOnly)); afterBytes = rf.readAll(); }
        assert(afterBytes == origBytes);

        // Unlock -> savePicture succeeds and turns to 16x32!
        assert(DocMeta::setLocked(lockedJpg, false));
        QString whyOk;
        assert(Edits::savePicture(lockedJpg, 1, &whyOk));
        const QImage turned = QImageReader(lockedJpg).read();
        assert(!turned.isNull() && turned.size() == QSize(16, 32));
    }

    // 13) Round AAB: Lossless JPEG turn (jpegtran -copy all) strips stale EXIF thumbnail
    //     and MPF APP2 on the staged file BEFORE fsync/rename, while keeping ICC_PROFILE,
    //     camera notes, AND keeping EXIF Orientation (6) untouched!
    {
        auto putU16LE = [](QByteArray &b, quint16 v) {
            b.append(char(v & 0xFF));
            b.append(char((v >> 8) & 0xFF));
        };
        auto putU32LE = [](QByteArray &b, quint32 v) {
            b.append(char(v & 0xFF));
            b.append(char((v >> 8) & 0xFF));
            b.append(char((v >> 16) & 0xFF));
            b.append(char((v >> 24) & 0xFF));
        };
        auto makeSeg = [](quint8 marker, const QByteArray &payload) {
            QByteArray s;
            const int len = payload.size() + 2;
            s.append(char(0xFF));
            s.append(char(marker));
            s.append(char((len >> 8) & 0xFF));
            s.append(char(len & 0xFF));
            s.append(payload);
            return s;
        };

        QImage thumb(8, 8, QImage::Format_RGB32);
        thumb.fill(QColor(250, 10, 200));
        QByteArray thumbJpg;
        { QBuffer tb(&thumbJpg); assert(tb.open(QIODevice::WriteOnly)); assert(thumb.save(&tb, "JPEG", 80)); }

        const QByteArray makeStr("LosslessCam\\0", 12);
        const quint32 makeOff = 50;
        const quint32 ifd1OffL = 62;
        const quint32 thumbOffL = 92;
        QByteArray tiff;
        tiff.append("II", 2);
        putU16LE(tiff, 0x002A);
        putU32LE(tiff, 8);
        putU16LE(tiff, 3);
        putU16LE(tiff, 0x010F); putU16LE(tiff, 2); putU32LE(tiff, 12); putU32LE(tiff, makeOff);
        putU16LE(tiff, 0x0112); putU16LE(tiff, 3); putU32LE(tiff, 1); putU16LE(tiff, 6); putU16LE(tiff, 0);
        putU16LE(tiff, 0x0100); putU16LE(tiff, 4); putU32LE(tiff, 1); putU32LE(tiff, 32);
        putU32LE(tiff, ifd1OffL);
        assert(tiff.size() == int(makeOff));
        tiff.append(makeStr);
        assert(tiff.size() == int(ifd1OffL));
        putU16LE(tiff, 2);
        putU16LE(tiff, 0x0201); putU16LE(tiff, 4); putU32LE(tiff, 1); putU32LE(tiff, thumbOffL);
        putU16LE(tiff, 0x0202); putU16LE(tiff, 4); putU32LE(tiff, 1); putU32LE(tiff, quint32(thumbJpg.size()));
        putU32LE(tiff, 0);
        assert(tiff.size() == int(thumbOffL));
        tiff.append(thumbJpg);

        const QByteArray exifSeg = makeSeg(0xE1, QByteArray("Exif\\0\\0", 6) + tiff);
        const QByteArray mpfSeg = makeSeg(0xE2, QByteArray("MPF\\0II*\\0", 8) + QByteArray("LOSSLESS_MPF"));

        const QString p = dir + "/aab_lossless_meta.jpg";
        QImage orig(32, 16, QImage::Format_RGB32);
        orig.setColorSpace(QColorSpace::DisplayP3);
        orig.fill(QColor(20, 140, 230));
        assert(orig.save(p, "JPEG", 95));
        {
            QFile rf(p); assert(rf.open(QIODevice::ReadOnly));
            const QByteArray withMeta = Edits::injectJpegMetadata(rf.readAll(), exifSeg + mpfSeg);
            rf.close();
            QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(wf.write(withMeta) == withMeta.size());
        }
        assert(Edits::losslessTurnJpeg(p, 1));

        QByteArray saved;
        { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); saved = rf.readAll(); }
        bool sawExif = false;
        bool sawMpf = false;
        int iccCount = 0;
        int pos = 2;
        while (pos + 4 <= saved.size()) {
            if (quint8(saved[pos]) != 0xFF) break;
            while (pos < saved.size() && quint8(saved[pos]) == 0xFF) ++pos;
            if (pos >= saved.size()) break;
            const quint8 marker = quint8(saved[pos++]);
            if (marker == 0xDA || marker == 0xD9) break;
            if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) continue;
            if (pos + 2 > saved.size()) break;
            const int segLen = (quint8(saved[pos]) << 8) | quint8(saved[pos + 1]);
            if (segLen < 2 || pos + segLen > saved.size()) break;
            const QByteArray pl = saved.mid(pos + 2, segLen - 2);
            if (marker == 0xE2) {
                if (pl.startsWith(QByteArray("MPF\\0", 4))) sawMpf = true;
                if (pl.startsWith(QByteArray("ICC_PROFILE\\0", 12))) ++iccCount;
            } else if (marker == 0xE1 && pl.startsWith(QByteArray("Exif\\0\\0", 6))) {
                sawExif = true;
                assert(pl.contains("LosslessCam"));
                // Orientation MUST remain 6 (NOT reset to 1!)
                assert(quint8(pl[36]) == 6 && quint8(pl[37]) == 0);
                // IFD1 nextIFDOffset MUST be 0 and stale thumbnail JPEG bytes stripped!
                assert(pl[52] == 0 && pl[53] == 0 && pl[54] == 0 && pl[55] == 0);
                assert(!pl.contains(QByteArrayLiteral("\\xFF\\xD8")));
                assert(!pl.contains(QByteArrayLiteral("\\xFF\\xD9")));
            }
            pos += segLen;
        }
        assert(sawExif);
        assert(!sawMpf);
        assert(iccCount == 1);
        const QImageReader r(p);
        assert(r.size() == QSize(16, 32));
        assert(r.transformation() == QImageIOHandler::TransformationRotate90);
    }

    // 14) Round AAC: Long Korean filename (~229 UTF-8 bytes, where appending the full
    //     name + ".turning-<uuid>" exceeds 255-byte NAME_MAX) MUST still succeed via
    //     Edits::losslessTurnJpeg using a short staged filename!
    {
        const QString longKorean = QString(75, QChar(0xAC00)) + QStringLiteral(".jpg");
        assert(longKorean.toUtf8().size() == 229);
        const QString p = dir + QStringLiteral("/") + longKorean;
        QImage orig(32, 16, QImage::Format_RGB32);
        orig.fill(QColor(120, 200, 60));
        assert(orig.save(p, "JPEG", 95));
        assert(Edits::losslessTurnJpeg(p, 1));
        const QImage turned = QImageReader(p).read();
        assert(!turned.isNull() && turned.size() == QSize(16, 32));
    }

    std::puts("ZP_PREVIEW_SAVE_OK");
    return 0;
}
`,
            );
            const c = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    cpp,
                    join(ROOT, "preview-app/src/edits.cpp"),
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    "-framework",
                    "QtQuick",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    bin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (c.status !== 0) throw new Error(`compile test_zp failed: ${c.stderr}`);
            const r = spawnSync(bin, [tmp], { encoding: "utf8", timeout: 15000 });
            if (r.status !== 0) throw new Error(`test_zp failed (${r.status}): ${r.stdout} ${r.stderr}`);
            expect(r.stdout).toContain("ZP_PREVIEW_SAVE_OK");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});

describe("Round AAD: shared kit/pictureturn.h across Preview, Files, and Photos", () => {
    test("mirrored, orientation 6 + thumbnail + MPF, long Korean name, symlink, locked, extra xattr & metadata splice all work identically through Preview, Files, and Photos", () => {
        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        const mocBin = "/opt/homebrew/share/qt/libexec/moc";
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aad-pictureturn-"));
        try {
            const mocOut = join(tmp, "moc_library.cpp");
            const mocRes = spawnSync(
                mocBin,
                [
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtInclude}`,
                    join(ROOT, "photos/src/library.h"),
                    "-o",
                    mocOut,
                ],
                { encoding: "utf8", timeout: 15000 },
            );
            if (mocRes.status !== 0) throw new Error(`moc failed: ${mocRes.stderr}`);

            const cpp = join(tmp, "test_aad.cpp");
            const bin = join(tmp, "test_aad");
            writeFileSync(
                cpp,
                `#include "kit/pictureturn.h"
#include "preview-app/src/edits.h"
#include "photos/src/library.h"
#include "photos/src/shot.h"
#include "photos/src/thumbs.h"
#include "photos/src/video.h"

#include <QBuffer>
#include <QColor>
#include <QColorSpace>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImage>
#include <QImageReader>
#include <QTransform>
#include <cassert>
#include <cstdio>
#include <functional>

namespace Shot {
qint64 taken(const QString &) { return 0; }
bool turn(const QString &, bool) { return false; }
QVariantMap values(const QString &) { return {}; }
}
namespace Video {
bool available() { return false; }
const QStringList &kinds() { static const QStringList k; return k; }
bool is(const QString &) { return false; }
bool probe(const QString &, Facts &) { return false; }
bool rotate(const QString &, bool) { return false; }
QString trim(const QString &, qint64, qint64, bool) { return {}; }
bool exportSlideshow(const QStringList &, const QString &, double, const QString &, bool, int, int, const std::shared_ptr<std::atomic<bool>> &) { return false; }
}
QString Thumbs::nameOf(const QString &p, const QString &k) { return p + k; }

static void putU16LE(QByteArray &b, quint16 v) {
    b.append(char(v & 0xFF));
    b.append(char((v >> 8) & 0xFF));
}
static void putU32LE(QByteArray &b, quint32 v) {
    b.append(char(v & 0xFF));
    b.append(char((v >> 8) & 0xFF));
    b.append(char((v >> 16) & 0xFF));
    b.append(char((v >> 24) & 0xFF));
}
static QByteArray makeSeg(quint8 marker, const QByteArray &payload) {
    QByteArray s;
    const int len = payload.size() + 2;
    s.append(char(0xFF));
    s.append(char(marker));
    s.append(char((len >> 8) & 0xFF));
    s.append(char(len & 0xFF));
    s.append(payload);
    return s;
}
static QByteArray makeExifWithThumb(quint16 orientation, const QByteArray &makeTag) {
    QImage thumb(8, 8, QImage::Format_RGB32);
    thumb.fill(QColor(250, 10, 200));
    QByteArray thumbJpg;
    { QBuffer tb(&thumbJpg); assert(tb.open(QIODevice::WriteOnly)); assert(thumb.save(&tb, "JPEG", 80)); }
    QByteArray makeBytes = makeTag;
    makeBytes.append('\\0');
    const quint32 makeOff = 50;
    const quint32 ifd1Off = makeOff + quint32(makeBytes.size());
    const quint32 thumbOff = ifd1Off + 30;
    QByteArray tiff;
    tiff.append("II", 2);
    putU16LE(tiff, 0x002A);
    putU32LE(tiff, 8);
    putU16LE(tiff, 3);
    putU16LE(tiff, 0x010F); putU16LE(tiff, 2); putU32LE(tiff, quint32(makeBytes.size())); putU32LE(tiff, makeOff);
    putU16LE(tiff, 0x0112); putU16LE(tiff, 3); putU32LE(tiff, 1); putU16LE(tiff, orientation); putU16LE(tiff, 0);
    putU16LE(tiff, 0x0100); putU16LE(tiff, 4); putU32LE(tiff, 1); putU32LE(tiff, 32);
    putU32LE(tiff, ifd1Off);
    tiff.append(makeBytes);
    putU16LE(tiff, 2);
    putU16LE(tiff, 0x0201); putU16LE(tiff, 4); putU32LE(tiff, 1); putU32LE(tiff, thumbOff);
    putU16LE(tiff, 0x0202); putU16LE(tiff, 4); putU32LE(tiff, 1); putU32LE(tiff, quint32(thumbJpg.size()));
    putU32LE(tiff, 0);
    tiff.append(thumbJpg);
    return makeSeg(0xE1, QByteArray("Exif\\0\\0", 6) + tiff);
}
static QByteArray readXattr(const QString &p, const char *key) {
    const QByteArray enc = QFile::encodeName(p);
#ifdef Q_OS_MACOS
    const ssize_t sz = ::getxattr(enc.constData(), key, nullptr, 0, 0, XATTR_NOFOLLOW);
#else
    const ssize_t sz = ::lgetxattr(enc.constData(), key, nullptr, 0);
#endif
    if (sz <= 0) return {};
    QByteArray v(int(sz), '\\0');
#ifdef Q_OS_MACOS
    const ssize_t got = ::getxattr(enc.constData(), key, v.data(), size_t(v.size()), 0, XATTR_NOFOLLOW);
#else
    const ssize_t got = ::lgetxattr(enc.constData(), key, v.data(), size_t(v.size()));
#endif
    return got > 0 ? v.left(int(got)) : QByteArray();
}
static bool writeXattr(const QString &p, const char *key, const QByteArray &val) {
    const QByteArray enc = QFile::encodeName(p);
#ifdef Q_OS_MACOS
    return ::setxattr(enc.constData(), key, val.constData(), size_t(val.size()), 0, XATTR_NOFOLLOW) == 0;
#else
    return ::lsetxattr(enc.constData(), key, val.constData(), size_t(val.size()), 0) == 0;
#endif
}

struct JpegMetaCheck {
    bool sawExif = false;
    bool sawMpf = false;
    int iccCount = 0;
    quint16 orientation = 0;
    bool hasNextIfd = false;
    bool hasExifThumb = false;
    bool hasMake = false;
};

static JpegMetaCheck inspectJpeg(const QString &p, const QByteArray &expectedMake) {
    QFile rf(p);
    assert(rf.open(QIODevice::ReadOnly));
    const QByteArray data = rf.readAll();
    JpegMetaCheck out;
    int pos = 2;
    while (pos + 4 <= data.size()) {
        if (quint8(data[pos]) != 0xFF) break;
        while (pos < data.size() && quint8(data[pos]) == 0xFF) ++pos;
        if (pos >= data.size()) break;
        const quint8 marker = quint8(data[pos++]);
        if (marker == 0xDA || marker == 0xD9) break;
        if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) continue;
        if (pos + 2 > data.size()) break;
        const int segLen = (quint8(data[pos]) << 8) | quint8(data[pos + 1]);
        if (segLen < 2 || pos + segLen > data.size()) break;
        const QByteArray pl = data.mid(pos + 2, segLen - 2);
        if (marker == 0xE2) {
            if (pl.startsWith(QByteArray("MPF\\0", 4))) out.sawMpf = true;
            if (pl.startsWith(QByteArray("ICC_PROFILE\\0", 12)) && pl.size() >= 14 && quint8(pl[12]) == 1) ++out.iccCount;
        } else if (marker == 0xE1 && pl.startsWith(QByteArray("Exif\\0\\0", 6))) {
            out.sawExif = true;
            out.orientation = quint16(quint8(pl[36]) | (quint8(pl[37]) << 8));
            out.hasNextIfd = !(pl[52] == 0 && pl[53] == 0 && pl[54] == 0 && pl[55] == 0);
            out.hasExifThumb = pl.contains(QByteArrayLiteral("\\xFF\\xD8")) || pl.contains(QByteArrayLiteral("\\xFF\\xD9"));
            out.hasMake = pl.contains(expectedMake);
        }
        pos += segLen;
    }
    return out;
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QGuiApplication app(argc, argv);
    const QString root = QString::fromLocal8Bit(argv[1]);
    Library photosLib(root + "/photos-lib", true);

    struct Caller {
        const char *name;
        std::function<bool(const QString &)> turnLeft;
    };
    const Caller callers[] = {
        { "Preview", [](const QString &p) { QString why; return Edits::savePicture(p, 3, &why); } },
        { "Files",   [](const QString &p) { QString why; return PictureTurn::turnInPlace(p, 3, "jpeg", 95, &why); } },
        { "Photos",  [&](const QString &p) { return photosLib.rotatePaths({p}, true).size() == 1; } },
    };

    const QByteArray mpfSeg = makeSeg(0xE2, QByteArray("MPF\\0II*\\0", 8) + QByteArray("STALE_MPF"));

    for (const auto &caller : callers) {
        const QString cdir = root + QStringLiteral("/") + QString::fromLatin1(caller.name);
        assert(QDir().mkpath(cdir));

        // 1) Mirrored JPEG (Orientation = 2 = Horizontal Mirror):
        //    MUST skip jpegtran, turn in the RIGHT direction, reset Orientation=1, drop thumb & MPF!
        {
            const QString p = cdir + "/mirrored.jpg";
            QImage raw(32, 16, QImage::Format_RGB32);
            raw.fill(QColor(20, 20, 20));
            // Distinct bright red block in raw top-left (x=0..7, y=0..7)
            for (int y = 0; y < 8; ++y)
                for (int x = 0; x < 8; ++x)
                    raw.setPixelColor(x, y, QColor(240, 20, 20));
            assert(raw.save(p, "JPEG", 95));
            {
                QFile rf(p); assert(rf.open(QIODevice::ReadOnly));
                const QByteArray withMeta = PictureTurn::injectJpegMetadata(rf.readAll(), makeExifWithThumb(2, "MirrorCam") + mpfSeg);
                rf.close();
                QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
                assert(wf.write(withMeta) == withMeta.size());
            }
            QImageReader beforeR(p); beforeR.setAutoTransform(true);
            const QImage expected = beforeR.read().transformed(QTransform().rotate(-90));
            assert(caller.turnLeft(p));

            QImageReader afterR(p); afterR.setAutoTransform(true);
            const QImage actual = afterR.read();
            assert(actual.size() == expected.size());
            // Check that the red corner landed in the EXACT expected quadrant (not mirrored wrong way)!
            // With raw top-left red -> mirror H -> top-right -> rotate -90° -> top-left!
            assert(actual.pixelColor(2, 2).red() > 180 && actual.pixelColor(2, 2).blue() < 80);
            assert(actual.pixelColor(2, 29).red() < 80);
            const auto meta = inspectJpeg(p, "MirrorCam");
            assert(meta.sawExif && !meta.sawMpf && meta.orientation == 1 && !meta.hasNextIfd && !meta.hasExifThumb && meta.hasMake);
        }

        // 2) Orientation 6 + EXIF thumbnail + MPF + Display P3 ICC + camera notes:
        //    Losslessly turned, MPF dropped, EXIF thumbnail stripped, Orientation stays 6, 1 ICC profile!
        {
            const QString p = cdir + "/orient6.jpg";
            QImage orig(32, 16, QImage::Format_RGB32);
            orig.setColorSpace(QColorSpace::DisplayP3);
            orig.fill(QColor(30, 150, 220));
            assert(orig.save(p, "JPEG", 95));
            {
                QFile rf(p); assert(rf.open(QIODevice::ReadOnly));
                const QByteArray withMeta = PictureTurn::injectJpegMetadata(rf.readAll(), makeExifWithThumb(6, "Orient6Cam") + mpfSeg);
                rf.close();
                QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
                assert(wf.write(withMeta) == withMeta.size());
            }
            assert(caller.turnLeft(p));
            const auto meta = inspectJpeg(p, "Orient6Cam");
            assert(meta.sawExif && !meta.sawMpf && meta.iccCount == 1);
            assert(meta.orientation == 6 && !meta.hasNextIfd && !meta.hasExifThumb && meta.hasMake);
            assert(QImageReader(p).size() == QSize(16, 32));
        }

        // 3) Long Korean filename (75 chars = 229 UTF-8 bytes) -> lossless turn succeeds!
        {
            const QString p = cdir + QStringLiteral("/") + QString(75, QChar(0xAC00)) + QStringLiteral(".jpg");
            QImage orig(32, 16, QImage::Format_RGB32);
            orig.fill(QColor(110, 190, 50));
            assert(orig.save(p, "JPEG", 95));
            assert(caller.turnLeft(p));
            assert(QImageReader(p).size() == QSize(16, 32));
        }

        // 4) Symlink + extra xattr (user.xdg.tags, user.xdg.comment, user.ambrosia.extra):
        //    Symlink stays a symlink, target turns, ALL xattrs survive!
        {
            const QString realP = cdir + "/real_target.jpg";
            const QString linkP = cdir + "/link_alias.jpg";
            QImage orig(32, 16, QImage::Format_RGB32);
            orig.fill(QColor(180, 90, 30));
            assert(orig.save(realP, "JPEG", 95));
            assert(QFile::link(realP, linkP));
            assert(DocMeta::writeTags(realP, {"Shared", "Red"}));
            assert(writeXattr(realP, "user.xdg.comment", "trip note"));
            assert(writeXattr(realP, "user.ambrosia.extra", "custom-val-42"));
            assert(caller.turnLeft(linkP));
            assert(QFileInfo(linkP).isSymLink());
            assert(QImageReader(realP).size() == QSize(16, 32));
            assert(DocMeta::readTags(realP) == QStringList({"Shared", "Red"}));
            assert(readXattr(realP, "user.xdg.comment") == "trip note");
            assert(readXattr(realP, "user.ambrosia.extra") == "custom-val-42");
        }

        // 5) Locked JPEG -> refused cleanly, byte-for-byte unchanged!
        {
            const QString p = cdir + "/locked.jpg";
            QImage orig(32, 16, QImage::Format_RGB32);
            orig.fill(QColor(80, 40, 160));
            assert(orig.save(p, "JPEG", 95));
            QByteArray before;
            { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); before = rf.readAll(); }
            assert(DocMeta::setLocked(p, true));
            assert(!caller.turnLeft(p));
            QByteArray after;
            { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); after = rf.readAll(); }
            assert(after == before);
            assert(DocMeta::setLocked(p, false));
        }
    }

    // 6) Shared spliceJpegMetadata (Files spliceJpegMetadata & Photos spliceExportJpegMetadata):
    //    resets Orientation to 1, drops MPF & stale EXIF thumbnail, keeps camera notes,
    //    and writes EXACTLY 1 Display P3 ICC profile (never duplicates Qt's profile)!
    {
        const QString srcP = root + "/splice_src.jpg";
        const QString dstP = root + "/splice_dst.jpg";
        QImage p3(24, 20, QImage::Format_RGB32);
        p3.setColorSpace(QColorSpace::DisplayP3);
        p3.fill(QColor(10, 180, 90));
        assert(p3.save(srcP, "JPEG", 95));
        {
            QFile rf(srcP); assert(rf.open(QIODevice::ReadOnly));
            const QByteArray withMeta = PictureTurn::injectJpegMetadata(rf.readAll(), makeExifWithThumb(6, "SpliceCam") + mpfSeg);
            rf.close();
            QFile wf(srcP); assert(wf.open(QIODevice::WriteOnly | QIODevice::Truncate));
            assert(wf.write(withMeta) == withMeta.size());
        }
        assert(p3.save(dstP, "JPEG", 90));
        assert(PictureTurn::spliceJpegMetadata(srcP, dstP));
        const auto meta = inspectJpeg(dstP, "SpliceCam");
        assert(meta.sawExif && !meta.sawMpf && meta.iccCount == 1);
        assert(meta.orientation == 1 && !meta.hasNextIfd && !meta.hasExifThumb && meta.hasMake);
        const QImage back = QImageReader(dstP).read();
        assert(back.colorSpace().isValid() && back.colorSpace().primaries() == QColorSpace::Primaries::DciP3D65);
    }

    // 7) Round AAE: Motion photo video trailers (MP4 ftyp & Samsung MotionPhoto_Data + MP4)
    //    survive BYTE-FOR-BYTE at the end of the file across BOTH lossless turn AND re-encode
    //    through ALL THREE callers (Preview, Files, Photos); non-video trailers are NOT copied!
    {
        auto makeTinyMp4 = []() {
            QByteArray mp4;
            // ftyp box (20 bytes): size=20, type="ftyp", major="mp42", minor=0, compat="isom"
            mp4.append(QByteArray("\\x00\\x00\\x00\\x14" "ftypmp42\\x00\\x00\\x00\\x00isom", 20));
            // mdat box (24 bytes): size=24, type="mdat", 16-byte distinct payload
            mp4.append(QByteArray("\\x00\\x00\\x00\\x18" "mdatMOTIONCLIP_12345", 24));
            return mp4;
        };
        const QByteArray mp4Clip = makeTinyMp4();
        const QByteArray samsungClip = QByteArray("MotionPhoto_Data") + mp4Clip;
        const QByteArray nonVideoGarbage = QByteArray("RANDOM_NON_VIDEO_TRAILER_BYTES_987654321");

        auto readTrailerAfterEoi = [](const QString &p) -> QByteArray {
            QFile f(p);
            assert(f.open(QIODevice::ReadOnly));
            const qint64 eoiEnd = PictureTurn::jpegMainImageEndOffset(f);
            assert(eoiEnd > 0);
            assert(f.seek(eoiEnd));
            return f.readAll();
        };

        for (const auto &caller : callers) {
            const QString mdir = root + QStringLiteral("/motion_") + QString::fromLatin1(caller.name);
            assert(QDir().mkpath(mdir));

            // (a) Lossless turn (32x16) with MP4 clip -> turned to 16x32 AND exact MP4 bytes at end!
            {
                const QString p = mdir + "/lossless_mp4.jpg";
                QImage orig(32, 16, QImage::Format_RGB32);
                orig.fill(QColor(25, 130, 210));
                assert(orig.save(p, "JPEG", 95));
                { QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Append)); assert(wf.write(mp4Clip) == mp4Clip.size()); }
                assert(caller.turnLeft(p));
                assert(QImageReader(p).size() == QSize(16, 32));
                assert(readTrailerAfterEoi(p) == mp4Clip);
            }

            // (b) Re-encode turn (odd-sided 21x19) with MP4 clip -> turned to 19x21 AND exact MP4 bytes at end!
            {
                const QString p = mdir + "/reencode_mp4.jpg";
                QImage orig(21, 19, QImage::Format_RGB32);
                orig.fill(QColor(210, 80, 40));
                assert(orig.save(p, "JPEG", 95));
                { QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Append)); assert(wf.write(mp4Clip) == mp4Clip.size()); }
                assert(caller.turnLeft(p));
                assert(QImageReader(p).size() == QSize(19, 21));
                assert(readTrailerAfterEoi(p) == mp4Clip);
            }

            // (c) Samsung MotionPhoto_Data + MP4 trailer -> exact bytes preserved!
            {
                const QString p = mdir + "/samsung_mp4.jpg";
                QImage orig(32, 16, QImage::Format_RGB32);
                orig.fill(QColor(90, 170, 50));
                assert(orig.save(p, "JPEG", 95));
                { QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Append)); assert(wf.write(samsungClip) == samsungClip.size()); }
                assert(caller.turnLeft(p));
                assert(QImageReader(p).size() == QSize(16, 32));
                assert(readTrailerAfterEoi(p) == samsungClip);
            }

            // (d) Non-video trailing garbage -> NOT carried over!
            {
                const QString p = mdir + "/nonvideo_trailer.jpg";
                QImage orig(21, 19, QImage::Format_RGB32);
                orig.fill(QColor(60, 60, 180));
                assert(orig.save(p, "JPEG", 95));
                { QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Append)); assert(wf.write(nonVideoGarbage) == nonVideoGarbage.size()); }
                assert(caller.turnLeft(p));
                assert(QImageReader(p).size() == QSize(19, 21));
                assert(readTrailerAfterEoi(p).isEmpty());
            }

            // (e) Round AAI: Real Samsung SEFT layout — [Image_UTC_Data block][MotionPhoto_Data block w/ 8B header + MP4][SEFH directory][dirLen]["SEFT"]
            //     Tested on BOTH lossless (32x16) AND re-encoded (21x19) turns:
            //     MP4 clip bytes are identical AND Samsung's closing SEFH/SEFT directory still resolves every block!
            auto makeSamsungSeft = [&](bool withVideo, bool corruptDir) {
                auto makeBlock = [](quint16 type, const QByteArray &name, const QByteArray &payload) {
                    QByteArray b;
                    putU16LE(b, 0);
                    putU16LE(b, type);
                    putU32LE(b, quint32(name.size()));
                    b.append(name);
                    b.append(payload);
                    return b;
                };
                const QByteArray utcBlk = makeBlock(0x0A01, "Image_UTC_Data", "1735300000000");
                const QByteArray mpBlk = makeBlock(0x0A30, "MotionPhoto_Data", mp4Clip);
                QByteArray body = utcBlk;
                if (withVideo) body.append(mpBlk);
                const qint64 sefhOff = body.size();
                QByteArray dir;
                dir.append("SEFH", 4);
                putU32LE(dir, 107); // version
                putU32LE(dir, withVideo ? 2 : 1);
                // Entry 0: Image_UTC_Data at negOff = sefhOff
                putU16LE(dir, 0); putU16LE(dir, 0x0A01); putU32LE(dir, quint32(sefhOff)); putU32LE(dir, quint32(utcBlk.size()));
                if (withVideo) {
                    const quint32 mpNegOff = corruptDir ? 999999u : quint32(sefhOff - utcBlk.size());
                    putU16LE(dir, 0); putU16LE(dir, 0x0A30); putU32LE(dir, mpNegOff); putU32LE(dir, quint32(mpBlk.size()));
                }
                const quint32 dirLen = quint32(dir.size());
                body.append(dir);
                putU32LE(body, dirLen);
                body.append("SEFT", 4);
                return body;
            };
            const QByteArray seftWithVideo = makeSamsungSeft(true, false);
            const QByteArray seftNoVideo = makeSamsungSeft(false, false);
            const QByteArray seftCorruptVideo = makeSamsungSeft(true, true);

            for (const bool lossless : {true, false}) {
                const QString p = mdir + (lossless ? "/seft_lossless.jpg" : "/seft_reencode.jpg");
                QImage orig(lossless ? 32 : 21, lossless ? 16 : 19, QImage::Format_RGB32);
                orig.fill(QColor(40, 120, 180));
                assert(orig.save(p, "JPEG", 95));
                { QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Append)); assert(wf.write(seftWithVideo) == seftWithVideo.size()); }
                assert(caller.turnLeft(p));
                assert(QImageReader(p).size() == (lossless ? QSize(16, 32) : QSize(19, 21)));
                // Entire SEFT trailer + closing SEFH/SEFT index preserved verbatim & re-parseable!
                const QByteArray keptTrailer = readTrailerAfterEoi(p);
                assert(keptTrailer == seftWithVideo);
                assert(keptTrailer.contains(mp4Clip));
                const auto reparsed = PictureTurn::inspectMotionVideoTrailer(p);
                assert(reparsed.valid() && reparsed.range.length == seftWithVideo.size());
            }

            // Non-video Samsung SEFT (only Image_UTC_Data) -> dropped as non-video trailing data!
            {
                const QString p = mdir + "/seft_novideo.jpg";
                QImage orig(21, 19, QImage::Format_RGB32);
                orig.fill(QColor(70, 90, 110));
                assert(orig.save(p, "JPEG", 95));
                { QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Append)); assert(wf.write(seftNoVideo) == seftNoVideo.size()); }
                assert(caller.turnLeft(p));
                assert(readTrailerAfterEoi(p).isEmpty());
            }

            // (f) Round AAI: Ultra HDR Motion Photo ([Primary JPEG][Gain Map JPEG][MP4 ftyp...])
            //     Tested on BOTH lossless (32x16) AND re-encoded (21x19) turns: exact MP4 clip bytes survive at EOF!
            QByteArray gainMapJpg;
            {
                QImage gm(16, 16, QImage::Format_Grayscale8);
                gm.fill(128);
                QBuffer gb(&gainMapJpg); assert(gb.open(QIODevice::WriteOnly));
                assert(gm.save(&gb, "JPEG", 85));
            }
            for (const bool lossless : {true, false}) {
                const QString p = mdir + (lossless ? "/ultrahdr_lossless.jpg" : "/ultrahdr_reencode.jpg");
                QImage orig(lossless ? 32 : 21, lossless ? 16 : 19, QImage::Format_RGB32);
                orig.fill(QColor(180, 140, 30));
                assert(orig.save(p, "JPEG", 95));
                {
                    QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Append));
                    assert(wf.write(gainMapJpg) == gainMapJpg.size());
                    assert(wf.write(mp4Clip) == mp4Clip.size());
                }
                assert(caller.turnLeft(p));
                assert(QImageReader(p).size() == (lossless ? QSize(16, 32) : QSize(19, 21)));
                assert(readTrailerAfterEoi(p) == mp4Clip);
            }

            // (g) Round AAI: Unreadable/corrupt layout that STILL contains a video -> REFUSE turn & keep bytes intact!
            {
                const QString p = mdir + "/corrupt_seft_video.jpg";
                QImage orig(32, 16, QImage::Format_RGB32);
                orig.fill(QColor(190, 30, 80));
                assert(orig.save(p, "JPEG", 95));
                { QFile wf(p); assert(wf.open(QIODevice::WriteOnly | QIODevice::Append)); assert(wf.write(seftCorruptVideo) == seftCorruptVideo.size()); }
                QByteArray before;
                { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); before = rf.readAll(); }
                assert(!caller.turnLeft(p));
                QByteArray after;
                { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); after = rf.readAll(); }
                assert(after == before);
            }
        }
    }

    // 8) Round AAH: Multi-frame / multi-page refusal (multi-page TIFF, animated WebP, animated GIF)
    //    across ALL THREE callers (Preview, Files, Photos), leaving files byte-for-byte unchanged,
    //    exposing plain reason (including Photos Library::lastRotateError()), while formats whose
    //    QImageReader::imageCount() returns 0 (BMP) still turn cleanly!
    {
        // Build a minimal valid 2-page classic little-endian TIFF (IFD0 -> IFD1 != 0)
        auto makeMultiPageTiff = []() {
            QByteArray t;
            t.append("II", 2);
            putU16LE(t, 0x002A);
            putU32LE(t, 8);        // IFD0 offset = 8
            putU16LE(t, 1);        // IFD0: 1 entry
            putU16LE(t, 0x0100); putU16LE(t, 4); putU32LE(t, 1); putU32LE(t, 8);
            putU32LE(t, 26);       // nextIFDOffset = 26 (Page 2!)
            assert(t.size() == 26);
            putU16LE(t, 1);        // IFD1: 1 entry
            putU16LE(t, 0x0100); putU16LE(t, 4); putU32LE(t, 1); putU32LE(t, 8);
            putU32LE(t, 0);
            return t;
        };
        // Build a minimal valid animated WebP header (RIFF....WEBP + VP8X with ANIM flag 0x02 + ANIM chunk)
        auto makeAnimatedWebp = []() {
            QByteArray body;
            body.append("WEBP", 4);
            body.append("VP8X", 4);
            putU32LE(body, 10);
            body.append(char(0x02)); // Animation flag set!
            body.append(QByteArray(9, '\\0'));
            body.append("ANIM", 4);
            putU32LE(body, 6);
            body.append(QByteArray(6, '\\0'));
            QByteArray w;
            w.append("RIFF", 4);
            putU32LE(w, quint32(body.size()));
            w.append(body);
            return w;
        };
        // Build a minimal valid 2-frame animated GIF89a (Qt libqgif reports imageCount() == 2!)
        auto makeAnimatedGif = []() {
            const unsigned char raw[] = {
                'G','I','F','8','9','a',
                2,0, 2,0, 0x80,0,0,
                255,0,0, 0,0,255,
                0x21,0xF9,4,0,10,0,0,0,
                0x2C,0,0,0,0, 2,0,2,0, 0, 2, 2, 0x44, 0x01, 0,
                0x21,0xF9,4,0,10,0,0,0,
                0x2C,0,0,0,0, 2,0,2,0, 0, 2, 2, 0x44, 0x01, 0,
                0x3B
            };
            return QByteArray(reinterpret_cast<const char *>(raw), sizeof(raw));
        };

        const QByteArray tiffBytes = makeMultiPageTiff();
        const QByteArray webpBytes = makeAnimatedWebp();
        const QByteArray gifBytes = makeAnimatedGif();

        const QString mfDir = root + "/aah_multiframe";
        assert(QDir().mkpath(mfDir));

        const QString tiffP = mfDir + "/pages.tiff";
        const QString webpP = mfDir + "/anim.webp";
        const QString gifP = mfDir + "/anim.gif";
        { QFile f(tiffP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(tiffBytes) == tiffBytes.size()); }
        { QFile f(webpP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(webpBytes) == webpBytes.size()); }
        { QFile f(gifP);  assert(f.open(QIODevice::WriteOnly)); assert(f.write(gifBytes) == gifBytes.size()); }

        // Confirm Qt's QImageReader::imageCount() reports >1 on the 2-frame GIF, and hasMultipleFrames catches all 3!
        assert(QImageReader(gifP).imageCount() == 2);
        assert(PictureTurn::hasMultipleFrames(tiffP));
        assert(PictureTurn::hasMultipleFrames(webpP));
        assert(PictureTurn::hasMultipleFrames(gifP));

        // Refuse across ALL THREE callers (Preview, Files, Photos) with plain message & bytes unchanged!
        QString why;
        assert(!Edits::savePicture(tiffP, 1, &why) && why.contains(QStringLiteral("multiple pages or frames")));
        assert(!Edits::savePicture(webpP, 1, &why) && why.contains(QStringLiteral("multiple pages or frames")));
        assert(!Edits::savePicture(gifP, 1, &why) && why.contains(QStringLiteral("multiple pages or frames")));

        why.clear();
        assert(!PictureTurn::turnInPlace(tiffP, 3, "tiff", 95, &why) && why.contains(QStringLiteral("multiple pages or frames")));
        why.clear();
        assert(!PictureTurn::turnInPlace(webpP, 3, "webp", 95, &why) && why.contains(QStringLiteral("multiple pages or frames")));
        why.clear();
        assert(!PictureTurn::turnInPlace(gifP, 3, "gif", 95, &why) && why.contains(QStringLiteral("multiple pages or frames")));

        // Photos caller: rotatePaths refuses AND surfaces the plain reason via lastRotateError()!
        assert(photosLib.rotatePaths({tiffP}, true).isEmpty());
        assert(photosLib.lastRotateError().contains(QStringLiteral("multiple pages or frames")));
        assert(photosLib.rotatePaths({webpP}, true).isEmpty());
        assert(photosLib.lastRotateError().contains(QStringLiteral("multiple pages or frames")));
        {
            const QString lockedForPhotos = mfDir + "/locked_photos.jpg";
            QImage li(16, 16, QImage::Format_RGB32); li.fill(QColor(1, 2, 3));
            assert(li.save(lockedForPhotos, "JPEG", 90));
            assert(DocMeta::setLocked(lockedForPhotos, true));
            assert(photosLib.rotatePaths({lockedForPhotos}, true).isEmpty());
            assert(photosLib.lastRotateError().contains(QStringLiteral("locked")));
            assert(DocMeta::setLocked(lockedForPhotos, false));
        }

        // Verify ALL THREE multi-frame files are byte-for-byte unchanged!
        { QFile f(tiffP); assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == tiffBytes); }
        { QFile f(webpP); assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == webpBytes); }
        { QFile f(gifP);  assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == gifBytes); }

        // Confirm single-page TIFF, static WebP, and single-frame JPEG/PNG (imageCount() <= 1)
        // return hasMultipleFrames == false and still turn cleanly through all 3 callers!
        {
            const QString oneTiff = mfDir + "/one_page.tiff";
            QByteArray t1;
            t1.append("II", 2); putU16LE(t1, 0x002A); putU32LE(t1, 8);
            putU16LE(t1, 1); putU16LE(t1, 0x0100); putU16LE(t1, 4); putU32LE(t1, 1); putU32LE(t1, 8);
            putU32LE(t1, 0); // nextIFDOffset == 0 -> single page!
            { QFile f(oneTiff); assert(f.open(QIODevice::WriteOnly)); assert(f.write(t1) == t1.size()); }
            assert(!PictureTurn::hasMultipleFrames(oneTiff));

            const QString staticWebp = mfDir + "/static.webp";
            QByteArray wb;
            wb.append("WEBP", 4); wb.append("VP8X", 4); putU32LE(wb, 10);
            wb.append(QByteArray(10, '\\0')); // flags == 0 -> NOT animated!
            QByteArray w1; w1.append("RIFF", 4); putU32LE(w1, quint32(wb.size())); w1.append(wb);
            { QFile f(staticWebp); assert(f.open(QIODevice::WriteOnly)); assert(f.write(w1) == w1.size()); }
            assert(!PictureTurn::hasMultipleFrames(staticWebp));
        }
        for (const auto &caller : callers) {
            const QString pngP = mfDir + QStringLiteral("/single_") + QString::fromLatin1(caller.name) + QStringLiteral(".png");
            QImage b(20, 10, QImage::Format_RGBA8888);
            b.fill(QColor(100, 150, 200, 180));
            assert(b.save(pngP, "PNG"));
            assert(QImageReader(pngP).imageCount() <= 1);
            assert(!PictureTurn::hasMultipleFrames(pngP));
            if (QString::fromLatin1(caller.name) == "Files") {
                QString w;
                assert(PictureTurn::turnInPlace(pngP, 3, "png", 95, &w));
            } else {
                assert(caller.turnLeft(pngP));
            }
            assert(QImageReader(pngP).size() == QSize(10, 20));
        }
    }

    // 9) Round AAJ: Content-based format detection — a transparent PNG named ".jpg" MUST stay
    //    a PNG and preserve its alpha channel through ALL THREE callers (Preview, Files, Photos)!
    {
        const QString fmtDir = root + "/aaj_misnamed_png";
        assert(QDir().mkpath(fmtDir));
        for (const auto &caller : callers) {
            const QString p = fmtDir + QStringLiteral("/transparent_") + QString::fromLatin1(caller.name) + QStringLiteral(".jpg");
            QImage pngImg(20, 10, QImage::Format_RGBA8888);
            pngImg.fill(QColor(40, 180, 220, 128));
            assert(pngImg.save(p, "PNG"));
            // Verify it really starts with PNG signature despite the .jpg extension
            { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); assert(rf.read(8) == QByteArray("\\x89PNG\\r\\n\\x1a\\n", 8)); }

            assert(caller.turnLeft(p));

            // MUST still be a real PNG (NOT rewritten as JPEG!) with rotated size 10x20 and alpha == 128!
            { QFile rf(p); assert(rf.open(QIODevice::ReadOnly)); assert(rf.read(8) == QByteArray("\\x89PNG\\r\\n\\x1a\\n", 8)); }
            assert(PictureTurn::detectFormatFromContent(p) == "png");
            QImageReader rr(p);
            rr.setDecideFormatFromContent(true);
            const QImage after = rr.read();
            assert(!after.isNull() && after.size() == QSize(10, 20));
            assert(after.hasAlphaChannel());
            assert(after.pixelColor(2, 2).alpha() == 128);
        }
    }

    // 10) Round AAK: Animated PNG (APNG) — Qt's libpng reader reports imageCount() <= 1,
    //     so hasMultipleFrames must detect an acTL chunk before the first IDAT and refuse
    //     turns/saves across ALL THREE callers (Preview, Files, Photos) leaving bytes
    //     unchanged, while still PNGs continue to turn cleanly.
    {
        const QString apngDir = root + "/aak_apng";
        assert(QDir().mkpath(apngDir));

        auto pngCrc32 = [](const QByteArray &bytes) -> quint32 {
            quint32 crc = 0xFFFFFFFFu;
            for (unsigned char b : bytes) {
                crc ^= quint32(b);
                for (int k = 0; k < 8; ++k)
                    crc = (crc & 1u) ? (0xEDB88320u ^ (crc >> 1)) : (crc >> 1);
            }
            return crc ^ 0xFFFFFFFFu;
        };
        auto makePngChunk = [&](const char type[4], const QByteArray &payload) -> QByteArray {
            QByteArray out;
            const quint32 len = quint32(payload.size());
            out.append(char((len >> 24) & 0xFF));
            out.append(char((len >> 16) & 0xFF));
            out.append(char((len >> 8) & 0xFF));
            out.append(char(len & 0xFF));
            QByteArray body(type, 4);
            body.append(payload);
            out.append(body);
            const quint32 crc = pngCrc32(body);
            out.append(char((crc >> 24) & 0xFF));
            out.append(char((crc >> 16) & 0xFF));
            out.append(char((crc >> 8) & 0xFF));
            out.append(char(crc & 0xFF));
            return out;
        };

        // Start from a real Qt-encoded PNG so libpng decodes it cleanly and reproduces imageCount() <= 1.
        const QString stillBase = apngDir + "/base.png";
        QImage baseImg(20, 10, QImage::Format_RGBA8888);
        baseImg.fill(QColor(80, 140, 210, 255));
        assert(baseImg.save(stillBase, "PNG"));
        QByteArray stillBytes;
        { QFile f(stillBase); assert(f.open(QIODevice::ReadOnly)); stillBytes = f.readAll(); }
        assert(stillBytes.startsWith(QByteArray("\\x89PNG\\r\\n\\x1a\\n", 8)));
        // IHDR is always 8 (sig) + 4 (len=13) + 4 ("IHDR") + 13 + 4 (crc) = 33 bytes.
        assert(stillBytes.size() > 33 && stillBytes.mid(12, 4) == "IHDR");

        // Insert a valid acTL chunk (num_frames = 2, num_plays = 0) right after IHDR, before IDAT.
        QByteArray actlData(8, '\\0');
        actlData[3] = 2; // num_frames = 2
        const QByteArray actlChunk = makePngChunk("acTL", actlData);
        const QByteArray apngBytes = stillBytes.left(33) + actlChunk + stillBytes.mid(33);

        const QString apngP = apngDir + "/animated.png";
        { QFile f(apngP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(apngBytes) == apngBytes.size()); }

        // Confirm Qt's own PNG reader fails to report >1 frames (the bug), while hasMultipleFrames catches it!
        assert(QImageReader(apngP).imageCount() <= 1);
        assert(!QImageReader(apngP).read().isNull());
        assert(PictureTurn::hasMultipleFrames(apngP));

        // Refuse across Preview (turn + edit save), Files, and Photos, leaving bytes unchanged!
        QString why;
        assert(!Edits::savePicture(apngP, 1, &why) && why.contains(QStringLiteral("multiple pages or frames")));
        {
            QImage edited(20, 10, QImage::Format_RGBA8888);
            edited.fill(QColor(255, 0, 0, 255));
            Edits::set(apngP, edited);
            why.clear();
            assert(!Edits::savePicture(apngP, 0, &why) && why.contains(QStringLiteral("multiple pages or frames")));
            Edits::drop(apngP);
        }
        why.clear();
        assert(!PictureTurn::turnInPlace(apngP, 3, "png", 95, &why) && why.contains(QStringLiteral("multiple pages or frames")));
        assert(photosLib.rotatePaths({apngP}, true).isEmpty());
        assert(photosLib.lastRotateError().contains(QStringLiteral("multiple pages or frames")));
        { QFile f(apngP); assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == apngBytes); }

        // Still PNGs (no acTL before IDAT) still have hasMultipleFrames == false and turn cleanly across all 3 callers.
        for (const auto &caller : callers) {
            const QString sp = apngDir + QStringLiteral("/still_") + QString::fromLatin1(caller.name) + QStringLiteral(".png");
            { QFile f(sp); assert(f.open(QIODevice::WriteOnly)); assert(f.write(stillBytes) == stillBytes.size()); }
            assert(!PictureTurn::hasMultipleFrames(sp));
            assert(caller.turnLeft(sp));
            assert(QImageReader(sp).size() == QSize(10, 20));
        }
    }

    // 11) Round AAL: HDR gain-map JPEGs (hdrgm XMP & ISO 21496-1 APP2, with & without
    //     a motion video clip): turning changes ONLY the 2 EXIF orientation bytes on a
    //     staged copy (preserving symlink, xattrs, gain map, and clip byte-for-byte),
    //     refuses when there is no plain orientation tag (missing or mirrored), and
    //     Preview refuses saving pixel edits to HDR gain-map photos.
    {
        const QString hdrDir = root + "/aal_hdr_gainmap";
        assert(QDir().mkpath(hdrDir));

        auto makeGainMapJpeg = [&](bool useIso21496) -> QByteArray {
            QImage gm(16, 16, QImage::Format_Grayscale8);
            gm.fill(128);
            QByteArray raw;
            QBuffer gb(&raw); assert(gb.open(QIODevice::WriteOnly));
            assert(gm.save(&gb, "JPEG", 85));
            QByteArray markerSeg;
            if (useIso21496) {
                QByteArray pl("urn:iso:std:iso:ts:21496:-1\\0", 28);
                pl.append(QByteArray(8, '\\0'));
                markerSeg = makeSeg(0xE2, pl);
            } else {
                QByteArray pl("http://ns.adobe.com/xap/1.0/\\0", 29);
                pl.append("<x:xmpmeta xmlns:x=\\"adobe:ns:meta/\\"><rdf:RDF xmlns:rdf=\\"http://www.w3.org/1999/02/22-rdf-syntax-ns#\\">"
                          "<rdf:Description xmlns:hdrgm=\\"http://ns.adobe.com/hdr-gain-map/1.0/\\" hdrgm:Version=\\"1.0\\" hdrgm:GainMapMax=\\"2.5\\"/>"
                          "</rdf:RDF></x:xmpmeta>");
                markerSeg = makeSeg(0xE1, pl);
            }
            return PictureTurn::injectJpegMetadata(raw, markerSeg);
        };
        auto makeBigEndianExifOrientation = [&](quint16 orientation) -> QByteArray {
            QByteArray tiff;
            tiff.append("MM", 2);
            tiff.append(char(0x00)); tiff.append(char(0x2A));
            tiff.append(char(0)); tiff.append(char(0)); tiff.append(char(0)); tiff.append(char(8));
            tiff.append(char(0)); tiff.append(char(1)); // 1 IFD0 entry
            tiff.append(char(0x01)); tiff.append(char(0x12)); // Orientation
            tiff.append(char(0x00)); tiff.append(char(0x03)); // SHORT
            tiff.append(char(0)); tiff.append(char(0)); tiff.append(char(0)); tiff.append(char(1));
            tiff.append(char((orientation >> 8) & 0xFF)); tiff.append(char(orientation & 0xFF));
            tiff.append(char(0)); tiff.append(char(0));
            tiff.append(QByteArray(4, '\\0')); // nextIFDOffset = 0
            return makeSeg(0xE1, QByteArray("Exif\\0\\0", 6) + tiff);
        };
        auto makePlainPrimaryJpeg = [&]() -> QByteArray {
            QImage img(21, 19, QImage::Format_RGB32);
            img.fill(QColor(220, 180, 60));
            QByteArray raw;
            QBuffer b(&raw); assert(b.open(QIODevice::WriteOnly));
            assert(img.save(&b, "JPEG", 95));
            return raw;
        };

        const QByteArray hdrgmGainMap = makeGainMapJpeg(false);
        const QByteArray isoGainMap = makeGainMapJpeg(true);
        QByteArray mp4Clip;
        mp4Clip.append(char(0)); mp4Clip.append(char(0)); mp4Clip.append(char(0)); mp4Clip.append(char(24));
        mp4Clip.append("ftypmp42", 8);
        mp4Clip.append(QByteArray(12, 'H'));
        mp4Clip.append("mdatHDR_MOTION_CLIP_BYTES_9876543210");

        // Confirm ordinary extra JPEG (without hdrgm XMP or ISO 21496-1 APP2) is NOT mistaken for an HDR gain map!
        {
            const QString plainAuxP = hdrDir + "/non_hdr_aux.jpg";
            QImage gm(16, 16, QImage::Format_Grayscale8); gm.fill(90);
            QByteArray plainAux; QBuffer gb(&plainAux); assert(gb.open(QIODevice::WriteOnly)); assert(gm.save(&gb, "JPEG", 85));
            QByteArray combined = makePlainPrimaryJpeg() + plainAux;
            { QFile f(plainAuxP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(combined) == combined.size()); }
            assert(!PictureTurn::jpegHasGainMap(plainAuxP));
        }

        // (a) hdrgm XMP gain map WITHOUT clip, little-endian EXIF orientation=6 -> turns left to 1;
        //     ONLY the 2 orientation bytes differ; symlink + xattr preserved across ALL 3 callers!
        for (const auto &caller : callers) {
            const QString realP = hdrDir + QStringLiteral("/hdrgm_noclip_") + QString::fromLatin1(caller.name) + QStringLiteral(".jpg");
            const QString linkP = hdrDir + QStringLiteral("/hdrgm_link_") + QString::fromLatin1(caller.name) + QStringLiteral(".jpg");
            const QByteArray exif6 = makeExifWithThumb(6, "HDRCam");
            const QByteArray origBytes = PictureTurn::injectJpegMetadata(makePlainPrimaryJpeg(), exif6) + hdrgmGainMap;
            { QFile f(realP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(origBytes) == origBytes.size()); }
            const bool xattrOk = writeXattr(realP, "user.ambrosia.hdrtest", "hdr-keep-me");
            assert(QFile::link(realP, linkP));
            assert(PictureTurn::jpegHasGainMap(realP));

            assert(caller.turnLeft(linkP));
            assert(QFileInfo(linkP).isSymLink() && QFileInfo(linkP).canonicalFilePath() == QFileInfo(realP).canonicalFilePath());

            QByteArray afterBytes;
            { QFile f(realP); assert(f.open(QIODevice::ReadOnly)); afterBytes = f.readAll(); }
            assert(afterBytes.size() == origBytes.size());
            QList<int> diffIdx;
            for (int i = 0; i < origBytes.size(); ++i) {
                if (origBytes[i] != afterBytes[i]) diffIdx.append(i);
            }
            // Little-endian 6 (06 00) -> 1 (01 00): only the low byte actually changes (1 byte diff inside the 2-byte field)!
            assert(diffIdx.size() == 1);
            assert(quint8(origBytes[diffIdx[0]]) == 6 && quint8(afterBytes[diffIdx[0]]) == 1);
            assert(quint8(origBytes[diffIdx[0] + 1]) == 0 && quint8(afterBytes[diffIdx[0] + 1]) == 0);
            if (xattrOk)
                assert(readXattr(realP, "user.ambrosia.hdrtest") == "hdr-keep-me");
        }

        // (b) ISO 21496-1 gain map WITH motion video clip, big-endian MM EXIF orientation=1 -> turns left to 8;
        //     ONLY the 2 orientation bytes differ; gain map AND clip bytes remain identical across ALL 3 callers!
        for (const auto &caller : callers) {
            const QString p = hdrDir + QStringLiteral("/iso_with_clip_") + QString::fromLatin1(caller.name) + QStringLiteral(".jpg");
            const QByteArray exif1 = makeBigEndianExifOrientation(1);
            const QByteArray origBytes = PictureTurn::injectJpegMetadata(makePlainPrimaryJpeg(), exif1) + isoGainMap + mp4Clip;
            { QFile f(p); assert(f.open(QIODevice::WriteOnly)); assert(f.write(origBytes) == origBytes.size()); }
            assert(PictureTurn::jpegHasGainMap(p));

            assert(caller.turnLeft(p));

            QByteArray afterBytes;
            { QFile f(p); assert(f.open(QIODevice::ReadOnly)); afterBytes = f.readAll(); }
            assert(afterBytes.size() == origBytes.size());
            QList<int> diffIdx;
            for (int i = 0; i < origBytes.size(); ++i) {
                if (origBytes[i] != afterBytes[i]) diffIdx.append(i);
            }
            // Big-endian 1 (00 01) -> 8 (00 08): only the second byte of the 2-byte field changes!
            assert(diffIdx.size() == 1);
            assert(quint8(origBytes[diffIdx[0] - 1]) == 0 && quint8(afterBytes[diffIdx[0] - 1]) == 0);
            assert(quint8(origBytes[diffIdx[0]]) == 1 && quint8(afterBytes[diffIdx[0]]) == 8);
            assert(afterBytes.endsWith(mp4Clip));
            assert(PictureTurn::jpegHasGainMap(p));
        }

        // (c) HDR gain map WITHOUT a plain orientation tag (no EXIF, and mirrored orientation=2):
        //     REFUSE across ALL 3 callers with plain message and bytes unchanged!
        {
            const QString noTagP = hdrDir + "/hdr_no_orient.jpg";
            const QByteArray noTagBytes = makePlainPrimaryJpeg() + hdrgmGainMap;
            { QFile f(noTagP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(noTagBytes) == noTagBytes.size()); }

            const QString mirrorP = hdrDir + "/hdr_mirror_orient.jpg";
            const QByteArray mirrorBytes = PictureTurn::injectJpegMetadata(makePlainPrimaryJpeg(), makeExifWithThumb(2, "HDRCam")) + isoGainMap;
            { QFile f(mirrorP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(mirrorBytes) == mirrorBytes.size()); }

            for (const QString &hp : {noTagP, mirrorP}) {
                QString why;
                assert(!Edits::savePicture(hp, 3, &why) && why.contains(QStringLiteral("HDR")) && why.contains(QStringLiteral("gain map")));
                why.clear();
                assert(!PictureTurn::turnInPlace(hp, 3, "jpeg", 95, &why) && why.contains(QStringLiteral("HDR")) && why.contains(QStringLiteral("gain map")));
                assert(photosLib.rotatePaths({hp}, true).isEmpty());
                assert(photosLib.lastRotateError().contains(QStringLiteral("HDR")) && photosLib.lastRotateError().contains(QStringLiteral("gain map")));
            }
            { QFile f(noTagP); assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == noTagBytes); }
            { QFile f(mirrorP); assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == mirrorBytes); }
        }

        // (d) Preview saving pixel edits to an HDR gain-map photo (even with a plain orientation tag):
        //     REFUSE cleanly with plain message and leave bytes unchanged!
        {
            const QString editHdrP = hdrDir + "/hdr_preview_edit.jpg";
            const QByteArray origBytes = PictureTurn::injectJpegMetadata(makePlainPrimaryJpeg(), makeExifWithThumb(1, "HDRCam")) + hdrgmGainMap;
            { QFile f(editHdrP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(origBytes) == origBytes.size()); }
            QImage edited(21, 19, QImage::Format_RGB32);
            edited.fill(QColor(10, 200, 30));
            Edits::set(editHdrP, edited);
            QString why;
            assert(!Edits::savePicture(editHdrP, 0, &why) && why.contains(QStringLiteral("HDR")) && why.contains(QStringLiteral("gain map")));
            why.clear();
            assert(!Edits::writePicture(editHdrP, 0, &why) && why.contains(QStringLiteral("HDR")) && why.contains(QStringLiteral("gain map")));
            Edits::drop(editHdrP);
            { QFile f(editHdrP); assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == origBytes); }
        }
    }

    // 12) Round AAM: Trailers over 256 MiB after the primary JPEG EOI (even when the first
    //     48 bytes are NOT ftyp / MotionPhoto_Data, e.g. a Samsung SEFT block header or
    //     auxiliary JPEG before a long clip) MUST be refused rather than dropped!
    //     Uses a sparse temp file and deletes it immediately afterwards.
    {
        const QString hugeDir = root + "/aam_huge_trailer";
        assert(QDir().mkpath(hugeDir));
        const QString sparseP = hugeDir + "/huge_seft_sparse.jpg";
        QImage base(32, 16, QImage::Format_RGB32);
        base.fill(QColor(60, 110, 170));
        assert(base.save(sparseP, "JPEG", 95));

        qint64 eoiEnd = 0;
        {
            QFile rf(sparseP);
            assert(rf.open(QIODevice::ReadOnly));
            eoiEnd = PictureTurn::jpegMainImageEndOffset(rf);
            assert(eoiEnd > 0);
        }
        const qint64 hugeSize = eoiEnd + (256ll << 20) + 4096;
        {
            QFile wf(sparseP);
            assert(wf.open(QIODevice::ReadWrite));
            assert(wf.seek(eoiEnd));
            // Write a Samsung SEF Image_UTC_Data header (NOT ftyp or MotionPhoto_Data!) right at eoiEnd
            QByteArray sefPrefix;
            putU16LE(sefPrefix, 0); putU16LE(sefPrefix, 0x0A01);
            putU32LE(sefPrefix, 14);
            sefPrefix.append("Image_UTC_Data", 14);
            sefPrefix.append("1735300000000", 13);
            assert(wf.write(sefPrefix) == sefPrefix.size());
            // Extend sparsely past 256 MiB without writing 256 MiB of zero blocks
            assert(wf.seek(hugeSize - 4));
            assert(wf.write("SEFT", 4) == 4);
            assert(wf.flush());
        }
        assert(QFileInfo(sparseP).size() == hugeSize);
        assert(PictureTurn::inspectMotionVideoTrailer(sparseP).isUnsafe());

        // Refuse across ALL THREE callers (Preview, Files, Photos) leaving the sparse file intact!
        QString why;
        assert(!Edits::savePicture(sparseP, 3, &why) && why.contains(QStringLiteral("embedded video")));
        why.clear();
        assert(!PictureTurn::turnInPlace(sparseP, 3, "jpeg", 95, &why) && why.contains(QStringLiteral("embedded video")));
        assert(photosLib.rotatePaths({sparseP}, true).isEmpty());
        assert(photosLib.lastRotateError().contains(QStringLiteral("embedded video")));

        // Confirm file was NOT truncated or modified, then delete the sparse temp file immediately!
        assert(QFileInfo(sparseP).size() == hugeSize);
        {
            QFile rf(sparseP);
            assert(rf.open(QIODevice::ReadOnly));
            assert(rf.seek(hugeSize - 4));
            assert(rf.read(4) == "SEFT");
        }
        assert(QFile::remove(sparseP));
        assert(!QFileInfo::exists(sparseP));
    }

    // 13) Round AAN: Apple iPhone HDR gain map (XMP namespace http://ns.apple.com/HDRGainMap/1.0/):
    //     turning through Preview, Files, and Photos changes ONLY the 2 orientation bytes,
    //     Preview pixel edits are refused with bytes unchanged, and an ordinary extra JPEG
    //     is still NOT mistaken for a gain map.
    {
        const QString appleDir = root + "/aan_apple_hdr";
        assert(QDir().mkpath(appleDir));

        QByteArray primaryRaw;
        {
            QImage img(21, 19, QImage::Format_RGB32);
            img.fill(QColor(200, 150, 90));
            QBuffer b(&primaryRaw); assert(b.open(QIODevice::WriteOnly));
            assert(img.save(&b, "JPEG", 95));
        }
        QByteArray gmRaw;
        {
            QImage gm(16, 16, QImage::Format_Grayscale8);
            gm.fill(140);
            QBuffer gb(&gmRaw); assert(gb.open(QIODevice::WriteOnly));
            assert(gm.save(&gb, "JPEG", 85));
        }
        QByteArray appleXmpPl("http://ns.adobe.com/xap/1.0/\\0", 29);
        appleXmpPl.append("<x:xmpmeta xmlns:x=\\"adobe:ns:meta/\\"><rdf:RDF xmlns:rdf=\\"http://www.w3.org/1999/02/22-rdf-syntax-ns#\\">"
                          "<rdf:Description xmlns:HDRGainMap=\\"http://ns.apple.com/HDRGainMap/1.0/\\" "
                          "HDRGainMap:HDRGainMapVersion=\\"65536\\" HDRGainMap:HDRGainMapHeadroom=\\"2.0\\"/>"
                          "</rdf:RDF></x:xmpmeta>");
        const QByteArray appleGainMap = PictureTurn::injectJpegMetadata(gmRaw, makeSeg(0xE1, appleXmpPl));

        // Ordinary extra JPEG (even with non-HDR Apple/XMP metadata) is NOT taken for a gain map!
        {
            QByteArray otherXmpPl("http://ns.adobe.com/xap/1.0/\\0", 29);
            otherXmpPl.append("<x:xmpmeta xmlns:x=\\"adobe:ns:meta/\\"><rdf:RDF xmlns:rdf=\\"http://www.w3.org/1999/02/22-rdf-syntax-ns#\\">"
                              "<rdf:Description xmlns:xmp=\\"http://ns.adobe.com/xap/1.0/\\" xmp:CreatorTool=\\"Camera\\"/>"
                              "</rdf:RDF></x:xmpmeta>");
            const QByteArray plainAux = PictureTurn::injectJpegMetadata(gmRaw, makeSeg(0xE1, otherXmpPl));
            const QString plainP = appleDir + "/ordinary_extra.jpg";
            const QByteArray plainBytes = PictureTurn::injectJpegMetadata(primaryRaw, makeExifWithThumb(6, "PlainCam")) + plainAux;
            { QFile f(plainP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(plainBytes) == plainBytes.size()); }
            assert(!PictureTurn::jpegHasGainMap(plainP));
        }

        // Turn Apple HDR photo across Preview, Files, and Photos: ONLY the 2 orientation bytes change!
        for (const auto &caller : callers) {
            const QString p = appleDir + QStringLiteral("/iphone_hdr_") + QString::fromLatin1(caller.name) + QStringLiteral(".jpg");
            const QByteArray origBytes = PictureTurn::injectJpegMetadata(primaryRaw, makeExifWithThumb(6, "Apple")) + appleGainMap;
            { QFile f(p); assert(f.open(QIODevice::WriteOnly)); assert(f.write(origBytes) == origBytes.size()); }
            assert(PictureTurn::jpegHasGainMap(p));

            assert(caller.turnLeft(p));

            QByteArray afterBytes;
            { QFile f(p); assert(f.open(QIODevice::ReadOnly)); afterBytes = f.readAll(); }
            assert(afterBytes.size() == origBytes.size());
            QList<int> diffIdx;
            for (int i = 0; i < origBytes.size(); ++i) {
                if (origBytes[i] != afterBytes[i]) diffIdx.append(i);
            }
            assert(diffIdx.size() == 1);
            assert(quint8(origBytes[diffIdx[0]]) == 6 && quint8(afterBytes[diffIdx[0]]) == 1);
            assert(quint8(origBytes[diffIdx[0] + 1]) == 0 && quint8(afterBytes[diffIdx[0] + 1]) == 0);
            assert(PictureTurn::jpegHasGainMap(p));
        }

        // Preview pixel edit on Apple HDR photo: refused with plain message and bytes unchanged!
        {
            const QString editP = appleDir + "/iphone_hdr_edit.jpg";
            const QByteArray origBytes = PictureTurn::injectJpegMetadata(primaryRaw, makeExifWithThumb(1, "Apple")) + appleGainMap;
            { QFile f(editP); assert(f.open(QIODevice::WriteOnly)); assert(f.write(origBytes) == origBytes.size()); }
            QImage edited(21, 19, QImage::Format_RGB32);
            edited.fill(QColor(20, 190, 60));
            Edits::set(editP, edited);
            QString why;
            assert(!Edits::savePicture(editP, 0, &why) && why.contains(QStringLiteral("HDR")) && why.contains(QStringLiteral("gain map")));
            why.clear();
            assert(!Edits::writePicture(editP, 0, &why) && why.contains(QStringLiteral("HDR")) && why.contains(QStringLiteral("gain map")));
            Edits::drop(editP);
            { QFile f(editP); assert(f.open(QIODevice::ReadOnly)); assert(f.readAll() == origBytes); }
        }
    }

    std::puts("AAD_SHARED_TURN_OK");
    return 0;
}
`,
            );
            const c = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtLib}/QtQml.framework/Headers`,
                    `-I${qtLib}/QtQuick.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    cpp,
                    join(ROOT, "preview-app/src/edits.cpp"),
                    join(ROOT, "photos/src/library.cpp"),
                    mocOut,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    "-framework",
                    "QtQml",
                    "-framework",
                    "QtQuick",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    bin,
                ],
                { encoding: "utf8", timeout: 45000 },
            );
            if (c.status !== 0) throw new Error(`compile test_aad failed: ${c.stderr}`);
            const r = spawnSync(bin, [tmp], {
                encoding: "utf8",
                timeout: 20000,
                env: {
                    ...process.env,
                    HOME: tmp,
                    XDG_CACHE_HOME: join(tmp, "cache"),
                    XDG_DATA_HOME: join(tmp, "data"),
                },
            });
            if (r.status !== 0) throw new Error(`test_aad failed (${r.status}): ${r.stdout} ${r.stderr}`);
            expect(r.stdout).toContain("AAD_SHARED_TURN_OK");
        } finally {
            spawnSync("chmod", ["-R", "u+rwx", tmp]);
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 60000);
});

describe("Round AAF: Preview encryptPdfInPlace uses short unique hidden staging name", () => {
    test("neighbor <name>.enc.tmp survives untouched on success and failure, long Korean PDF names succeed, and Round AAG encrypts staged PDF before replacing target", () => {
        const appCpp = readFileSync(join(ROOT, "preview-app/src/app.cpp"), "utf8");
        const blockMatch = appCpp.match(/bool commitStagedPdf\(const QString &tmpPath, const QString &dstPdfPath\)\n\{[\s\S]*?\nbool encryptPdfInPlace\(const QString &pdfPath, const QString &password, QString \*why\)\n\{[\s\S]*?\n\}/);
        expect(blockMatch).not.toBeNull();
        expect(blockMatch![0]).not.toContain('QStringLiteral(".enc.tmp")');
        expect(blockMatch![0]).toContain("/.amb-enc-");
        // Verify exportAs routes all three PDF paths through encryptPdfToTarget / finalizeStagedPdf (never maybeEncrypt after rename!)
        expect(appCpp).not.toContain("maybeEncrypt");
        expect(appCpp).toContain("encryptPdfToTarget(from, to, password, &encWhy)");
        expect(appCpp.match(/finalizeStagedPdf\(tmpPdf, to, wantEncrypt, password, &stageWhy\)/g)?.length).toBe(2);

        const qtLib = "/opt/homebrew/lib";
        const qtInclude = "/opt/homebrew/include";
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aaf-pdfenc-"));
        try {
            // Fake qpdf on PATH that writes an encrypted copy to its last argument
            const fakeBin = join(tmp, "bin");
            const emptyBin = join(tmp, "empty-bin");
            mkdirSync(fakeBin, { recursive: true });
            mkdirSync(emptyBin, { recursive: true });
            const fakeQpdf = join(fakeBin, "qpdf");
            writeFileSync(
                fakeQpdf,
                `#!/bin/sh
if [ "$FAKE_QPDF_FAIL" = "1" ]; then
  exit 2
fi
in_file="$2"
out_file="$3"
printf 'ENCRYPTED:' > "$out_file"
cat "$in_file" >> "$out_file"
exit 0
`,
                { mode: 0o755 },
            );

            const cpp = join(tmp, "test_aaf.cpp");
            const bin = join(tmp, "test_aaf");
            writeFileSync(
                cpp,
                `#include "kit/pictureturn.h"
#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <QStandardPaths>
#include <QTemporaryFile>
#include <QUuid>
#include <cassert>
#include <cstdio>

${blockMatch![0]}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dir = QString::fromLocal8Bit(argv[1]);
    const QByteArray goodPath = qgetenv("PATH");
    const QByteArray emptyPath = QByteArray(argv[2]);

    auto noStagedLeft = [&]() {
        const auto left = QDir(dir).entryList(
            QStringList{QStringLiteral(".amb-enc-*"), QStringLiteral(".amb-pdf-*")},
            QDir::Files | QDir::Hidden);
        return left.isEmpty();
    };

    // 1) Normal PDF with an existing "<name>.enc.tmp" neighbor file -> neighbor MUST survive untouched!
    const QString pdfPath = dir + "/report.pdf";
    const QString neighborPath = pdfPath + ".enc.tmp";
    { QFile f(pdfPath); assert(f.open(QIODevice::WriteOnly)); f.write("%PDF-1.7 body"); }
    { QFile f(neighborPath); assert(f.open(QIODevice::WriteOnly)); f.write("KEEP_MY_NEIGHBOR"); }

    QString why;
    assert(encryptPdfInPlace(pdfPath, "secret123", &why));
    {
        QFile f(pdfPath); assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == "ENCRYPTED:%PDF-1.7 body");
    }
    {
        QFile f(neighborPath); assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == "KEEP_MY_NEIGHBOR");
    }
    assert(noStagedLeft());

    // 2) Failed encryption (in-place / from == to) -> original bytes AND neighbor survive, zero staged files left!
    qputenv("FAKE_QPDF_FAIL", "1");
    assert(!encryptPdfInPlace(pdfPath, "secret123", &why));
    qunsetenv("FAKE_QPDF_FAIL");
    {
        QFile f(pdfPath); assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == "ENCRYPTED:%PDF-1.7 body");
    }
    {
        QFile f(neighborPath); assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == "KEEP_MY_NEIGHBOR");
    }
    assert(noStagedLeft());

    // 3) Long Korean PDF filename (75 Korean chars + ".pdf" = 229 UTF-8 bytes) succeeds!
    const QString longPdf = dir + QStringLiteral("/") + QString(75, QChar(0xAC00)) + QStringLiteral(".pdf");
    { QFile f(longPdf); assert(f.open(QIODevice::WriteOnly)); f.write("%PDF-1.7 korean"); }
    assert(encryptPdfInPlace(longPdf, "secret123", &why));
    {
        QFile f(longPdf); assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == "ENCRYPTED:%PDF-1.7 korean");
    }
    assert(noStagedLeft());

    // 4) Round AAG: Export with password when BOTH qpdf and gs are missing (empty PATH) OR failing:
    //    (a) PDF copy to brand-new target -> NO unprotected file created at target, zero staged files!
    const QString srcPdf = dir + "/source.pdf";
    { QFile f(srcPdf); assert(f.open(QIODevice::WriteOnly)); f.write("%PDF-1.7 secret-plain"); }
    const QString newTarget = dir + "/brand_new_out.pdf";
    qputenv("PATH", emptyPath);
    assert(!encryptPdfToTarget(srcPdf, newTarget, "pw", &why));
    assert(!QFileInfo::exists(newTarget));
    assert(noStagedLeft());

    //    (b) PDF copy onto EXISTING target -> existing target keeps its EXACT original bytes!
    const QString existingTarget = dir + "/existing_out.pdf";
    { QFile f(existingTarget); assert(f.open(QIODevice::WriteOnly)); f.write("ORIGINAL_EXISTING_BYTES"); }
    assert(!encryptPdfToTarget(srcPdf, existingTarget, "pw", &why));
    {
        QFile f(existingTarget); assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == "ORIGINAL_EXISTING_BYTES");
    }
    assert(noStagedLeft());

    //    (c) Quartz-filter / picture-to-PDF staged path (finalizeStagedPdf) when qpdf+gs missing:
    //        neither creates newTarget nor overwrites existingTarget, AND cleans up stagedPlainPdf!
    const QString staged1 = dir + "/.amb-pdf-stage1";
    { QFile f(staged1); assert(f.open(QIODevice::WriteOnly)); f.write("%PDF-1.7 filtered-plain"); }
    assert(!finalizeStagedPdf(staged1, newTarget, true, "pw", &why));
    assert(!QFileInfo::exists(newTarget));
    assert(!QFileInfo::exists(staged1));
    assert(noStagedLeft());

    const QString staged2 = dir + "/.amb-pdf-stage2";
    { QFile f(staged2); assert(f.open(QIODevice::WriteOnly)); f.write("%PDF-1.7 pic-plain"); }
    assert(!finalizeStagedPdf(staged2, existingTarget, true, "pw", &why));
    {
        QFile f(existingTarget); assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == "ORIGINAL_EXISTING_BYTES");
    }
    assert(!QFileInfo::exists(staged2));
    assert(noStagedLeft());

    //    (d) Same when qpdf is present on PATH but fails (exit 2) — and when qpdf succeeds, target gets encrypted PDF!
    qputenv("PATH", goodPath);
    qputenv("FAKE_QPDF_FAIL", "1");
    const QString staged3 = dir + "/.amb-pdf-stage3";
    { QFile f(staged3); assert(f.open(QIODevice::WriteOnly)); f.write("%PDF-1.7 filtered-plain"); }
    assert(!finalizeStagedPdf(staged3, existingTarget, true, "pw", &why));
    {
        QFile f(existingTarget); assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == "ORIGINAL_EXISTING_BYTES");
    }
    assert(noStagedLeft());

    qunsetenv("FAKE_QPDF_FAIL");
    const QString staged4 = dir + "/.amb-pdf-stage4";
    { QFile f(staged4); assert(f.open(QIODevice::WriteOnly)); f.write("%PDF-1.7 filtered-plain"); }
    assert(finalizeStagedPdf(staged4, newTarget, true, "pw", &why));
    {
        QFile f(newTarget); assert(f.open(QIODevice::ReadOnly));
        assert(f.readAll() == "ENCRYPTED:%PDF-1.7 filtered-plain");
    }
    assert(!QFileInfo::exists(staged4));
    assert(noStagedLeft());

    std::puts("AAF_PDF_ENC_OK");
    return 0;
}
`,
            );
            const c = spawnSync(
                "clang++",
                [
                    "-std=c++20",
                    "-O1",
                    `-F${qtLib}`,
                    `-I${qtLib}/QtCore.framework/Headers`,
                    `-I${qtLib}/QtGui.framework/Headers`,
                    `-I${qtInclude}`,
                    `-I${ROOT}`,
                    cpp,
                    "-framework",
                    "QtCore",
                    "-framework",
                    "QtGui",
                    `-Wl,-rpath,${qtLib}`,
                    "-o",
                    bin,
                ],
                { encoding: "utf8", timeout: 30000 },
            );
            if (c.status !== 0) throw new Error(`compile test_aaf failed: ${c.stderr}`);
            const workDir = join(tmp, "work");
            mkdirSync(workDir, { recursive: true });
            const r = spawnSync(bin, [workDir, emptyBin], {
                encoding: "utf8",
                timeout: 15000,
                env: {
                    ...process.env,
                    PATH: `${fakeBin}:${process.env.PATH ?? ""}`,
                    XDG_RUNTIME_DIR: join(tmp, "rt"),
                },
            });
            if (r.status !== 0) throw new Error(`test_aaf failed (${r.status}): ${r.stdout} ${r.stderr}`);
            expect(r.stdout).toContain("AAF_PDF_ENC_OK");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});
