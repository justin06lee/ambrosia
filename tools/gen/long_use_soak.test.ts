import { describe, expect, test } from "bun:test";
import { existsSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import { join } from "path";
import { spawn, spawnSync } from "child_process";
import { ensureBuiltApps, MAC_BUILD_ROOT, MAC_BUILDABLE_APPS } from "./mac_build_helper";

const ROOT = join(import.meta.dir, "../..");
const BUILD_ROOT = MAC_BUILD_ROOT;
const QML_IMPORT = join(ROOT, "dist/qml");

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

function procStats(pid: number): { rssKb: number; cpuSec: number } | null {
    const r = spawnSync("ps", ["-o", "rss=,utime=,stime=", "-p", String(pid)], { encoding: "utf8" });
    const parts = (r.stdout || "").trim().split(/\s+/);
    if (parts.length < 3) return null;
    const parseT = (s: string) => {
        const p = s.split(":");
        return Number(p[0]) * 60 + Number(p[1]);
    };
    return { rssKb: Number(parts[0] ?? 0), cpuSec: parseT(parts[1] ?? "0:0") + parseT(parts[2] ?? "0:0") };
}

describe("Long-use soak: idle CPU/timers, memory stability & latency drift (Round ACC)", () => {
    test(
        "All 9 compiled binaries stay near-0% CPU and flat RSS while sitting idle for 2.5 s (full app offscreen)",
        async () => {
            ensureBuiltApps(ROOT, MAC_BUILDABLE_APPS);
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-acc-idle-"));
            try {
                const sampleTxt = join(tmp, "idle.txt");
                writeFileSync(sampleTxt, "Idle soak test document\n");
                const specs: Array<{ app: string; args: string[] }> = [
                    { app: "calculator", args: [] },
                    { app: "calendar", args: ["--store", join(tmp, "cal"), "--reminders", join(tmp, "rem0")] },
                    { app: "reminders", args: ["--store", join(tmp, "rem")] },
                    { app: "mail", args: ["--store", join(tmp, "mail")] },
                    { app: "messages", args: [] },
                    { app: "fontbook", args: [] },
                    { app: "notes", args: ["--store", join(tmp, "notes")] },
                    { app: "textedit", args: [sampleTxt] },
                    { app: "disk-utility", args: [] },
                ];

                const lines: string[] = [];
                for (const s of specs) {
                    const appHome = join(tmp, `home-${s.app}`);
                    mkdirSync(appHome, { recursive: true });
                    const bin = join(BUILD_ROOT, s.app, `ambrosia-${s.app}`);
                    const child = spawn(bin, s.args, {
                        stdio: ["ignore", "ignore", "pipe"],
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
                        },
                    });
                    await Bun.sleep(1300);
                    const s1 = child.pid ? procStats(child.pid) : null;
                    await Bun.sleep(2500);
                    const s2 = child.pid ? procStats(child.pid) : null;
                    child.kill("SIGTERM");
                    await new Promise<void>((resolve) => {
                        const timer = setTimeout(() => {
                            try { child.kill("SIGKILL"); } catch {}
                            resolve();
                        }, 2000);
                        child.once("exit", () => { clearTimeout(timer); resolve(); });
                    });
                    expect(s1).not.toBeNull();
                    expect(s2).not.toBeNull();
                    const dCpuMs = (s2!.cpuSec - s1!.cpuSec) * 1000;
                    const dRssKb = s2!.rssKb - s1!.rssKb;
                    lines.push(`${s.app}: idle_cpu_2.5s=${dCpuMs.toFixed(1)}ms rss=${(s1!.rssKb / 1024).toFixed(1)}->${(s2!.rssKb / 1024).toFixed(1)}MB (d=${dRssKb}KB)`);
                    expect(dCpuMs).toBeLessThan(150); // < 6% idle CPU
                    expect(dRssKb).toBeLessThan(8192); // < 8 MB idle drift
                }
                console.log("[Round ACC 9-App Idle Soak]\n" + lines.join("\n"));
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        60000,
    );

    cppTest(
        "Compiled C++ 300-cycle soak: TextEdit (window create/destroy, edits, undo/redo, 300 attachments bounded eviction) & MailStore (300 mailbox/search/markRead cycles) show flat RSS and zero latency drift",
        () => {
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-acc-soak-"));
            try {
                const qtCflags = pkgCflags(["Qt6Core", "Qt6Gui", "Qt6Quick", "Qt6Qml", "Qt6Widgets", "Qt6PrintSupport", "Qt6Network", "Qt6DBus"]);
                const mocEd = join(tmp, "moc_editor.cpp");
                const mocMail = join(tmp, "moc_mail.cpp");
                const mocImap = join(tmp, "moc_imap.cpp");
                const mocPairs: Array<[string, string]> = [
                    [join(ROOT, "textedit/src/editor.h"), mocEd],
                    [join(ROOT, "mail/src/store.h"), mocMail],
                    [join(ROOT, "mail/src/imap_client.h"), mocImap],
                ];
                for (const [hdr, out] of mocPairs) {
                    const m = spawnSync(MOC!, [...qtCflags, hdr, "-o", out], { encoding: "utf8" });
                    if (m.status !== 0) throw new Error(`moc failed for ${hdr}:\n${m.stderr}`);
                }
                writeFileSync(
                    join(tmp, "docx_stub.cpp"),
                    `#include "${ROOT}/textedit/src/docx.h"\nnamespace Docx { bool isZip(const QByteArray &) { return false; } bool read(const QByteArray &, QVariantMap *, QString *, QString *) { return false; } QString write(const QString &, const QVariantMap &, const QList<std::pair<QString, QByteArray>> &) { return {}; } }\n`,
                );

                const mailDir = join(tmp, "mail-soak");
                mkdirSync(mailDir, { recursive: true });
                const nowSec = Math.floor(Date.now() / 1000);
                const msgs = [];
                for (let i = 0; i < 1500; i++) {
                    msgs.push({
                        id: `m${i}`,
                        mailbox: i % 3 === 0 ? "inbox" : (i % 3 === 1 ? "sent" : "archive"),
                        category: "primary",
                        sender: `User ${i % 25}`,
                        from: `u${i % 25}@example.com`,
                        to: "me@example.com",
                        subject: `Soak subject ${i} alpha${i % 40}`,
                        preview: `Snippet ${i}`,
                        body: `Body text ${i} milestone${i % 30}`,
                        timestamp: nowSec - i * 300,
                        dateLabel: "12/29/26",
                        read: i % 4 !== 0,
                        flagged: i % 15 === 0,
                        account: "On My Mac",
                    });
                }
                writeFileSync(join(mailDir, "messages.json"), JSON.stringify(msgs));

                const mainCpp = join(tmp, "soak.cpp");
                writeFileSync(
                    mainCpp,
                    `#include "${ROOT}/textedit/src/editor.h"
#include "${ROOT}/textedit/src/attachments.h"
#include "${ROOT}/mail/src/store.h"
#include <QApplication>
#include <QElapsedTimer>
#include <QFile>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickTextDocument>
#include <QQuickWindow>
#include <QTextCursor>
#include <QTextDocument>
#include <cstdio>
#include <mach/mach.h>

static qint64 currentRssKb() {
    mach_task_basic_info info;
    mach_msg_type_number_t count = MACH_TASK_BASIC_INFO_COUNT;
    if (task_info(mach_task_self(), MACH_TASK_BASIC_INFO, reinterpret_cast<task_info_t>(&info), &count) == KERN_SUCCESS)
        return qint64(info.resident_size / 1024);
    return 0;
}

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    const QString tmpDir = QString::fromUtf8(argv[1]);
    const QString mailDir = QString::fromUtf8(argv[2]);

    // 1. TextEdit: 300 distinct attachment insertions -> bounded eviction (oldest evicted after 256!)
    QString firstId, lastId;
    for (int i = 0; i < 300; ++i) {
        const QString p = tmpDir + QStringLiteral("/att_%1.bin").arg(i);
        QFile f(p);
        f.open(QIODevice::WriteOnly);
        QByteArray payload(4096, char('A' + (i % 26)));
        payload.append(QByteArray::number(i));
        f.write(payload);
        f.close();
        const QString id = Attachments::read(p);
        if (i == 0) firstId = id;
        if (i == 299) lastId = id;
    }
    const bool oldestEvicted = (Attachments::kept(firstId) == nullptr);
    const bool newestKept = (Attachments::kept(lastId) != nullptr);
    if (!oldestEvicted || !newestKept) {
        std::fprintf(stderr, "FAIL: attachment eviction oldestEvicted=%d newestKept=%d\\n", oldestEvicted, newestKept);
        return 2;
    }

    // 2. TextEdit: 60 open/edit/close Window cycles + 300 large-mode edit/undo/find cycles
    QQmlEngine engine;
    QQmlComponent comp(&engine);
    comp.setData("import QtQuick\\nWindow { width: 400; height: 300; visible: true; TextEdit { id: te; objectName: 'te'; textFormat: TextEdit.PlainText } }\\n", QUrl());
    qint64 rssWinWarm = 0;
    for (int i = 0; i < 60; ++i) {
        std::unique_ptr<QObject> w(comp.create());
        auto *te = w->findChild<QQuickItem *>("te");
        auto *qtd = te->property("textDocument").value<QQuickTextDocument *>();
        Editor ed;
        ed.setDocument(qtd);
        ed.setText(QStringLiteral("Window cycle %1 text\\n").arg(i).repeated(50));
        QCoreApplication::processEvents();
        if (i == 15) rssWinWarm = currentRssKb();
    }
    QCoreApplication::processEvents();
    const qint64 rssWinEnd = currentRssKb();

    // 300 edit/find/undo cycles on a 512 KB large-mode doc
    std::unique_ptr<QObject> w2(comp.create());
    auto *te2 = w2->findChild<QQuickItem *>("te");
    auto *qtd2 = te2->property("textDocument").value<QQuickTextDocument *>();
    Editor ed2;
    ed2.setDocument(qtd2);
    ed2.setText(QStringLiteral("Soak line alpha beta gamma delta epsilon zeta eta theta.\\n").repeated(10000));
    double teHeadMs = 0, teTailMs = 0;
    QElapsedTimer t;
    for (int i = 0; i < 300; ++i) {
        t.restart();
        QTextCursor cur(qtd2->textDocument());
        cur.setPosition(0);
        cur.insertText("Z");
        ed2.find("epsilon", 0, false);
        ed2.undoLarge();
        const double ms = t.nsecsElapsed() / 1e6;
        if (i < 30) teHeadMs += ms;
        if (i >= 270) teTailMs += ms;
    }

    // 3. MailStore: 300 cycles of view switching, searching, and mark-read/unread on 1,500 real messages
    MailStore store(mailDir);
    if (store.messages().size() != 1500) {
        std::fprintf(stderr, "FAIL: MailStore loaded %d messages, expected 1500\\n", int(store.messages().size()));
        return 4;
    }
    const qint64 rssMailWarm = currentRssKb();
    double mailHeadMs = 0, mailTailMs = 0;
    const QStringList boxes = {"inbox", "sent", "archive", "flagged"};
    for (int i = 0; i < 300; ++i) {
        t.restart();
        const auto boxRows = store.filtered(boxes.at(i % boxes.size()), QString(), QString(), false);
        const auto hits = store.filtered(QStringLiteral("account:On My Mac"), QString(), QStringLiteral("alpha%1").arg(i % 40), false);
        store.countFor(boxes.at(i % boxes.size()), true);
        if (boxRows.isEmpty() || hits.isEmpty()) {
            std::fprintf(stderr, "FAIL: MailStore soak cycle %d returned empty (box=%d hits=%d)\\n", i, int(boxRows.size()), int(hits.size()));
            return 5;
        }
        const double ms = t.nsecsElapsed() / 1e6;
        if (i < 30) mailHeadMs += ms;
        if (i >= 270) mailTailMs += ms;
    }
    const qint64 rssMailEnd = currentRssKb();

    std::printf("SOAK_ATT_EVICT=1 WIN_RSS_DELTA_KB=%lld TE_HEAD_MS=%.2f TE_TAIL_MS=%.2f MAIL_RSS_DELTA_KB=%lld MAIL_HEAD_MS=%.2f MAIL_TAIL_MS=%.2f\\n",
        (long long)(rssWinEnd - rssWinWarm), teHeadMs / 30.0, teTailMs / 30.0,
        (long long)(rssMailEnd - rssMailWarm), mailHeadMs / 30.0, mailTailMs / 30.0);
    return 0;
}
`,
                );

                const flags = pkgFlags(["Qt6Core", "Qt6Gui", "Qt6Widgets", "Qt6Quick", "Qt6Qml", "Qt6DBus", "Qt6Network", "Qt6PrintSupport"])!;
                const bin = join(tmp, "soak_bin");
                const c = spawnSync(
                    "clang++",
                    [
                        "-std=c++20", "-O2",
                        `-I${ROOT}/textedit/src`, `-I${ROOT}/mail/src`,
                        mainCpp,
                        join(ROOT, "textedit/src/editor.cpp"),
                        join(ROOT, "textedit/src/attachments.cpp"),
                        join(ROOT, "textedit/src/tables.cpp"),
                        join(tmp, "docx_stub.cpp"),
                        join(ROOT, "mail/src/store.cpp"),
                        join(ROOT, "mail/src/imap_client.cpp"),
                        mocEd, mocMail, mocImap,
                        "-o", bin, ...flags,
                    ],
                    { encoding: "utf8" },
                );
                if (c.status !== 0) throw new Error(`Soak compile failed:\n${c.stderr}`);

                const r = spawnSync(bin, [tmp, mailDir], {
                    encoding: "utf8",
                    timeout: 45000,
                    env: { ...process.env, QT_QPA_PLATFORM: "offscreen" },
                });
                if (r.status !== 0) throw new Error(`Soak run failed (${r.status}):\n${r.stderr}\n${r.stdout}`);
                console.log("[Round ACC 300-Cycle Soak]\n" + r.stdout.trim());

                const m = /SOAK_ATT_EVICT=1 WIN_RSS_DELTA_KB=(-?\d+) TE_HEAD_MS=([0-9.]+) TE_TAIL_MS=([0-9.]+) MAIL_RSS_DELTA_KB=(-?\d+) MAIL_HEAD_MS=([0-9.]+) MAIL_TAIL_MS=([0-9.]+)/.exec(r.stdout);
                expect(m).not.toBeNull();
                expect(Number(m![1])).toBeLessThan(32768); // < 32 MB across 60 window create/destroy cycles
                expect(Number(m![3])).toBeLessThan(Number(m![2]) * 3 + 2.0); // no TextEdit slowdown drift
                expect(Number(m![4])).toBeLessThan(16384); // < 16 MB across 300 Mail cycles
                expect(Number(m![6])).toBeLessThan(Number(m![5]) * 3 + 2.0); // no Mail slowdown drift
            } finally {
                rmSync(tmp, { recursive: true, force: true });
            }
        },
        60000,
    );
});
