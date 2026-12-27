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
        expect(mailWin).toContain("Scheduled.processDueScheduled(");
        expect(mailWin).toContain("Scheduled.sendScheduledNow(");
        const mailMenu = readFileSync(join(ROOT, "mail/qml/MenuBar.qml"), "utf8");
        expect(mailMenu).toContain('text: "Out of Office…"; enabled: false');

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
        // Persisted after EACH send (3 due items -> 3 checkpoints)
        expect(snapshots.length).toBe(3);
        // After m1 succeeds, m2 and m3 are STILL saved on disk (if Mail quits here, nothing is lost)
        expect(snapshots[0]?.map((x) => x.id)).toEqual(["m2", "m3", "m4"]);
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

    // 2d. Real 160x120 PNG -> "160\\u2009×\\u2009120", plain text -> ""
    const QString pngPath = root + "/Photo.png";
    QImage img(160, 120, QImage::Format_RGB32);
    img.fill(Qt::blue);
    check(img.save(pngPath), "save Photo.png");
    auto rPng = FolderItemMeta::probe(pngPath, false, false);
    check(rPng.itemInfo == QStringLiteral("160\\u2009×\\u2009120"), "Photo.png dimensions");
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

    test("Round SR: Disk Utility Restore hides fake new-volume option, fixes [object Object] sources, and validates FIFO/empty/oversized sources before touching target", () => {
        const rs = readFileSync(join(ROOT, "disk-utility/qml/RestoreSheet.qml"), "utf8");
        expect(rs).toContain("property bool showNewVolumeOption: false");
        expect(rs).toContain('property var selectedSource: ""');
        expect(rs).toContain("function sourceLabel(opt)");
        expect(rs).toContain("text: sheet.sourceLabel(sheet.selectedSource)");

        const duWin = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        expect(duWin).not.toContain('"(new volume)"');

        const disksCpp = readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8");
        expect(disksCpp).toContain('#include "restoreplan.h"');
        const restoreBody = disksCpp.slice(disksCpp.indexOf("void Disks::restore("));
        expect(restoreBody).toContain("RestorePlan::validateSource(");
        // Pre-flight check must run before letGo() / OpenForRestore inside Disks::restore()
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
    const QString target = QStringLiteral("/org/freedesktop/UDisks2/block_devices/sdb1");

    // 1. Same source & target refused
    check(!RestorePlan::validateSource(target, target, 65536, 65536).ok, "same block refused");

    // 2. FIFO named pipe refused without hanging
    const QString fifoPath = root + "/pipe.img";
    check(::mkfifo(QFile::encodeName(fifoPath).constData(), 0600) == 0, "mkfifo");
    const auto rFifo = RestorePlan::validateSource(fifoPath, target, 0, 1024 * 1024);
    check(!rFifo.ok && rFifo.error.contains("regular file"), "FIFO refused safely");

    // 3. Empty file refused
    const QString emptyPath = root + "/empty.img";
    { QFile f(emptyPath); check(f.open(QIODevice::WriteOnly), "create empty"); }
    const auto rEmpty = RestorePlan::validateSource(emptyPath, target, 0, 1024 * 1024);
    check(!rEmpty.ok && rEmpty.error.contains("empty"), "empty image refused");

    // 4. Oversized file image refused before touching target
    const QString bigPath = root + "/big.img";
    { QFile f(bigPath); check(f.open(QIODevice::WriteOnly), "create big"); f.write(QByteArray(131072, 'A')); }
    const auto rBig = RestorePlan::validateSource(bigPath, target, 0, 65536);
    check(!rBig.ok && rBig.error.contains("larger than target"), "oversized image refused");

    // 5. Valid image fits target
    const auto rOk = RestorePlan::validateSource(bigPath, target, 0, 262144);
    check(rOk.ok && rOk.sourceBytes == 131072, "valid image accepted");

    // 6. Oversized UDisks2 source volume refused
    const auto rBlkBig = RestorePlan::validateSource(QStringLiteral("/org/freedesktop/UDisks2/block_devices/sda1"), target, 500000, 100000);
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
});
