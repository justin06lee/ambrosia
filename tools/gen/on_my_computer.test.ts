import { describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { execFileSync, spawnSync } from "node:child_process";
import { scanReachability } from "../reachability";

const ROOT = resolve(import.meta.dir, "../..");

function findMoc(): string {
    const cands = [
        "/opt/homebrew/share/qt/libexec/moc",
        "/usr/local/share/qt/libexec/moc",
        "/usr/lib/qt6/moc",
        "/usr/lib/qt6/libexec/moc",
    ];
    for (const c of cands) {
        if (existsSync(c)) return c;
    }
    const qtPrefix = execFileSync("brew", ["--prefix", "qt"], { encoding: "utf8" }).trim();
    return join(qtPrefix, "share/qt/libexec/moc");
}

function pkgFlags(mode: "--cflags" | "--libs", pkgs: string[]): string[] {
    const r = spawnSync("pkg-config", [mode, ...pkgs], { encoding: "utf8" });
    if (r.status !== 0) throw new Error(`pkg-config ${mode} failed: ${r.stderr}`);
    return r.stdout.trim().split(/\s+/).filter(Boolean);
}

describe("Round ADJ: On My Computer wording & legacy On My Mac data compatibility", () => {
    test("zero reachable non-BlueBubbles QML files call this computer a Mac in user-visible text", () => {
        const rep = scanReachability(ROOT);
        const re = /"[^"]*(?:On My Mac|this Mac|your Mac|on a Mac|Mac's|Mac’s)[^"]*"/g;
        const hits: string[] = [];
        for (const rel of rep.reachableSet) {
            if (rel.startsWith("messages/")) continue; // BlueBubbles genuinely refers to a separate Mac server
            const lines = readFileSync(join(ROOT, rel), "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (/^\s*\/\//.test(line)) return;
                // Ignore backward-compat alias lines that map legacy saved "On My Mac" keys -> "On My Computer"
                if (
                    /(?:key === "account:On My Mac" \? "account:On My Computer"|s === "On My Mac"\) \? "On My Computer"|"account:On My Computer", "account:On My Mac"|location\s*===?\s*"On My Mac"|location\s*!==?\s*"On My Mac")/.test(
                        line,
                    )
                )
                    return;
                const m = line.match(re);
                if (m) hits.push(`${rel}:${idx + 1}: ${m.join(" | ")}`);
            });
        }
        expect(hits).toEqual([]);
    });

    test("compiled MailStore writes On My Computer and seamlessly reads/counts/marks legacy On My Mac messages", () => {
        const work = mkdtempSync(join(tmpdir(), "ambrosia-adj-"));
        try {
            const moc = findMoc();
            const pkgs = ["Qt6Core", "Qt6Gui", "Qt6Qml", "Qt6Quick", "Qt6Network", "Qt6DBus"];
            const cflags = pkgFlags("--cflags", pkgs);
            const libs = pkgFlags("--libs", pkgs);
            const mocMail = join(work, "moc_mail.cpp");
            const mocImap = join(work, "moc_imap.cpp");
            execFileSync(moc, [...cflags, join(ROOT, "mail/src/store.h"), "-o", mocMail], { stdio: "pipe" });
            execFileSync(moc, [...cflags, join(ROOT, "mail/src/imap_client.h"), "-o", mocImap], { stdio: "pipe" });

            const harnessCpp = join(work, "harness.cpp");
            const bin = join(work, "harness");
            writeFileSync(
                harnessCpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QTemporaryDir>
#include <cstdio>
#include "${join(ROOT, "mail/src/store.h")}"

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    QTemporaryDir dir;
    if (!dir.isValid()) return 10;

    // 1. Fresh seeded store writes "On My Computer", not "On My Mac"
    const QString freshDir = dir.path() + "/fresh";
    {
        MailStore fresh(freshDir);
        const auto all = fresh.filtered("account:On My Computer", "all", "", false);
        if (all.size() != 1) { std::fprintf(stderr, "fresh count=%d\\n", int(all.size())); return 11; }
        const QString acc = all.first().toMap().value("account").toString();
        if (acc != "On My Computer") { std::fprintf(stderr, "fresh account=%s\\n", acc.toUtf8().constData()); return 12; }
        // Legacy query still finds new "On My Computer" messages
        if (fresh.countFor("account:On My Mac", false) != 1) return 13;
    }

    // 2. Legacy saved store containing "account": "On My Mac" + a separate "Work" account
    const QString legacyDir = dir.path() + "/legacy";
    QDir().mkpath(legacyDir);
    QJsonArray msgs;
    msgs.append(QJsonObject{
        {"id", "legacy-1"},
        {"mailbox", "inbox"},
        {"category", "primary"},
        {"sender", "Alice"},
        {"from", "alice@example.com"},
        {"to", "me@ambrosia.local"},
        {"subject", "Old Local Message"},
        {"body", "Saved before Round ADJ"},
        {"preview", "Saved before Round ADJ"},
        {"timestamp", 1700000000},
        {"dateLabel", "11/14/23"},
        {"read", false},
        {"flagged", false},
        {"account", "On My Mac"},
    });
    msgs.append(QJsonObject{
        {"id", "work-1"},
        {"mailbox", "inbox"},
        {"category", "primary"},
        {"sender", "Boss"},
        {"from", "boss@work.example"},
        {"to", "me@work.example"},
        {"subject", "Work Message"},
        {"body", "Separate account"},
        {"preview", "Separate account"},
        {"timestamp", 1700000100},
        {"dateLabel", "11/14/23"},
        {"read", false},
        {"flagged", false},
        {"account", "Work"},
    });
    // Round AEH: legacy message missing sender/preview/category/dateLabel (repro of aea-legacy-001)
    msgs.append(QJsonObject{
        {"id", "broken-from-only"},
        {"mailbox", "inbox"},
        {"from", "Upgrade Test <test@example.com>"},
        {"subject", "AEA Legacy On My Mac Msg"},
        {"body", "Body text   with   spaces"},
        {"account", "On My Mac"},
    });
    // Round AEH: completely minimal / null-typed broken record
    msgs.append(QJsonObject{
        {"id", "broken-empty"},
        {"sender", QJsonValue::Null},
        {"subject", 42},
    });
    QFile f(legacyDir + "/messages.json");
    if (!f.open(QIODevice::WriteOnly)) return 20;
    f.write(QJsonDocument(msgs).toJson());
    f.close();

    {
        MailStore legacy(legacyDir);
        const auto localHits = legacy.filtered("account:On My Computer", "all", "", false);
        if (localHits.size() != 3) {
            std::fprintf(stderr, "legacy filtered size=%d\\n", int(localHits.size()));
            return 21;
        }
        bool sawFromOnly = false, sawEmpty = false;
        for (const QVariant &v : localHits) {
            const QVariantMap m = v.toMap();
            const QString id = m.value("id").toString();
            const QString sender = m.value("sender").toString();
            const QString subject = m.value("subject").toString();
            if (sender.isEmpty() || sender == "undefined" || subject.isEmpty() || subject == "undefined") {
                std::fprintf(stderr, "bad normalized fields for %s: sender=%s subject=%s\\n",
                             id.toUtf8().constData(), sender.toUtf8().constData(), subject.toUtf8().constData());
                return 27;
            }
            if (id == "broken-from-only") {
                if (sender != "Upgrade Test") { std::fprintf(stderr, "expected Upgrade Test, got %s\\n", sender.toUtf8().constData()); return 28; }
                if (m.value("preview").toString() != "Body text with spaces") return 29;
                if (m.value("category").toString() != "primary") return 30;
                sawFromOnly = true;
            } else if (id == "broken-empty") {
                if (sender != "Unknown Sender") { std::fprintf(stderr, "expected Unknown Sender, got %s\\n", sender.toUtf8().constData()); return 31; }
                if (subject != "(No Subject)") return 32;
                if (m.value("account").toString() != "On My Computer") return 33;
                if (m.value("mailbox").toString() != "inbox") return 34;
                sawEmpty = true;
            }
        }
        if (!sawFromOnly || !sawEmpty) return 35;
        if (legacy.countFor("account:On My Computer", false) != 3) return 22;
        if (legacy.countFor("account:On My Computer", true) != 3) return 23;
        // Refused case: Work account stays isolated
        if (legacy.countFor("account:Work", false) != 1) return 24;
        // markAllRead("account:On My Computer") marks legacy "On My Mac" read without touching "Work"
        legacy.markAllRead("account:On My Computer");
        if (legacy.countFor("account:On My Computer", true) != 0) return 25;
        if (legacy.countFor("account:Work", true) != 1) return 26;
    }

    std::printf("ADJ_OK\\n");
    return 0;
}
`,
            );
            execFileSync(
                "clang++",
                [
                    "-std=c++20",
                    "-fPIC",
                    ...cflags,
                    `-I${join(ROOT, "mail/src")}`,
                    harnessCpp,
                    join(ROOT, "mail/src/store.cpp"),
                    join(ROOT, "mail/src/imap_client.cpp"),
                    mocMail,
                    mocImap,
                    "-o",
                    bin,
                    ...libs,
                ],
                { stdio: "pipe" },
            );
            const out = execFileSync(bin, { encoding: "utf8", env: { ...process.env, QT_QPA_PLATFORM: "offscreen" } });
            expect(out).toContain("ADJ_OK");
        } finally {
            rmSync(work, { recursive: true, force: true });
        }
    }, 60000);
});
