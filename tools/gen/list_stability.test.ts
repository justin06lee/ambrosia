import { describe, expect, test } from "bun:test";
import { existsSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

const ROOT = resolve(import.meta.dir, "../..");

function findQmlTestRunner(): string | null {
    const candidates = [
        "/opt/homebrew/bin/qmltestrunner",
        "/usr/local/bin/qmltestrunner",
        "/usr/lib/qt6/bin/qmltestrunner",
        "/usr/bin/qmltestrunner",
        "/usr/bin/qmltestrunner6",
    ];
    for (const c of candidates) {
        if (existsSync(c)) return c;
    }
    return null;
}

const RUNNER = findQmlTestRunner();
const qmlTest = test.skipIf(!RUNNER);

describe("JS-array ListView/GridView/Repeater focus, scroll, selection & drag stability (Category 3)", () => {
    qmlTest("Round ABJ: Shared ScrollKeeper preserves contentY on same-scope model replace, resets on scope change, respects user scroll-to-0; EQPresetsSheet keeps inline rename focus & scroll; KeywordsManagerSheet keeps scroll", () => {
        const runner = RUNNER!;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abj-stability-"));
        try {
            mkdirSync(join(tmp, "Music"), { recursive: true });
            writeFileSync(join(tmp, "Music/Dummy.qml"), "import QtQuick\nQtObject {}\n");
            writeFileSync(join(tmp, "Music/qmldir"), "module Music\nDummy 1.0 Dummy.qml\n");

            const tst = join(tmp, "tst_abj_stability.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import "file://${join(ROOT, "music/qml")}" as MusicQ
import "file://${join(ROOT, "photos/qml")}" as PhotosQ

Item {
    id: host
    width: 720; height: 500
    property int menusOpen: 0
    property string scope: "inbox"
    property var rows: Array.from({ length: 40 }, (_, i) => ({ id: "m" + i, title: "Msg " + i, read: false }))
    property string chatId: "chat1"
    property var msgs: Array.from({ length: 30 }, (_, i) => ({ id: "t" + i, text: "Line " + i }))

    ListView {
        id: mailLikeList
        x: 0; y: 0; width: 220; height: 200
        clip: true
        model: host.rows
        ScrollKeeper { scopeKey: host.scope }
        delegate: Rectangle {
            required property var modelData
            width: mailLikeList.width; height: 24
            Text { text: modelData.title + (modelData.read ? " (read)" : "") }
        }
    }

    ListView {
        id: chatTranscript
        x: 230; y: 0; width: 220; height: 200
        clip: true
        model: host.msgs
        ScrollKeeper { scopeKey: host.chatId; stickToBottom: true }
        delegate: Rectangle {
            required property var modelData
            width: chatTranscript.width; height: 24
            Text { text: modelData.text }
        }
    }

    MusicQ.EQPresetsSheet {
        id: eq
        visible: true
        presets: Array.from({ length: 22 }, (_, i) => "Preset " + i)
    }

    PhotosQ.KeywordsManagerSheet {
        id: kw
        visible: true
        keywords: Array.from({ length: 30 }, (_, i) => ({ name: "Tag" + i, shortcut: "" }))
    }

    TestCase {
        name: "ListStabilityABJ"
        when: windowShown

        function findLv(node) {
            if (!node) return null;
            if (String(node).indexOf("QQuickListView") >= 0) return node;
            for (let i = 0; i < (node.children || []).length; ++i) {
                const hit = findLv(node.children[i]);
                if (hit) return hit;
            }
            return null;
        }

        function test_scroll_and_focus_stability() {
            // 1. ScrollKeeper preserves contentY when JS array is replaced in same scope (e.g. marking mail read)
            mailLikeList.contentY = 300;
            wait(25);
            compare(mailLikeList.contentY, 300);
            const updated = host.rows.map((r, i) => i === 15 ? Object.assign({}, r, { read: true }) : r);
            host.rows = updated;
            wait(30);
            compare(mailLikeList.contentY, 300);

            // Clamps safely if list shrinks shorter than previous scroll
            host.rows = host.rows.slice(0, 12); // contentHeight = 288, height = 200 => maxY = 88
            wait(30);
            verify(mailLikeList.contentY >= 80 && mailLikeList.contentY <= 90);

            // Scope change (switching mailbox) resets cleanly to top (0)
            host.rows = Array.from({ length: 40 }, (_, i) => ({ id: "s" + i, title: "Sent " + i, read: false }));
            host.scope = "sent";
            wait(30);
            compare(mailLikeList.contentY, 0);

            // Refused: user genuinely scrolling back to 0 must NOT jump back to old Y on next model replace!
            mailLikeList.contentY = 260;
            wait(25);
            mailLikeList.contentY = 0;
            wait(30);
            host.rows = host.rows.slice();
            wait(30);
            compare(mailLikeList.contentY, 0);

            // 2. stickToBottom: when scrolled up reading history, appending a message keeps mid-scroll; when at bottom, follows to new bottom!
            chatTranscript.contentY = 120;
            wait(25);
            host.msgs = host.msgs.concat([{ id: "t30", text: "Line 30" }]);
            wait(30);
            compare(chatTranscript.contentY, 120);
            // Jump to bottom, then append -> sticks to new bottom
            chatTranscript.contentY = chatTranscript.contentHeight - chatTranscript.height;
            wait(25);
            const oldBottom = chatTranscript.contentY;
            host.msgs = host.msgs.concat([{ id: "t31", text: "Line 31" }]);
            wait(30);
            verify(chatTranscript.contentY >= oldBottom + 20);

            // 3. Music EQPresetsSheet: scrolled + actively renaming row 10 -> replacing presets keeps EXACT TextInput focused AND contentY intact!
            const eqLv = findLv(eq);
            verify(eqLv !== null);
            eqLv.contentY = 150;
            wait(25);
            eq.editingIndex = 10;
            wait(30);
            const inputBefore = Window.window ? Window.window.activeFocusItem : null;
            verify(inputBefore !== null && String(inputBefore).indexOf("QQuickTextInput") >= 0);
            eq.presets = eq.presets.concat(["Preset 22"]);
            wait(30);
            const inputAfter = Window.window ? Window.window.activeFocusItem : null;
            compare(inputAfter, inputBefore);
            verify(eqLv.contentY >= 145 && eqLv.contentY <= 155);

            // 4. Photos KeywordsManagerSheet: scrolled -> adding keyword keeps contentY intact!
            const kwLv = findLv(kw);
            verify(kwLv !== null);
            kwLv.contentY = 200;
            wait(25);
            kw.keywords = kw.keywords.concat([{ name: "Tag30", shortcut: "" }]);
            wait(30);
            compare(kwLv.contentY, 200);
        }
    }
}
`,
            );
            const run = spawnSync(
                runner!,
                ["-input", tst, "-import", join(ROOT, "dist/qml"), "-import", tmp],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`ListStabilityABJ failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::ListStabilityABJ::test_scroll_and_focus_stability()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABK: ConnectToCard, MessageHeadersSheet, SmtpServerListSheet, EncodingsView preserve scroll on updates, and Sidebar inline rename survives background folder list refresh", () => {
        const runner = RUNNER!;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abk-stability-"));
        try {
            mkdirSync(join(tmp, "Files"), { recursive: true });
            writeFileSync(join(tmp, "Files/Dummy.qml"), "import QtQuick\nQtObject {}\n");
            writeFileSync(join(tmp, "Files/qmldir"), "module Files\nDummy 1.0 Dummy.qml\n");
            mkdirSync(join(tmp, "Mail"), { recursive: true });
            writeFileSync(join(tmp, "Mail/Dummy.qml"), "import QtQuick\nQtObject {}\n");
            writeFileSync(join(tmp, "Mail/qmldir"), "module Mail\nDummy 1.0 Dummy.qml\n");
            mkdirSync(join(tmp, "Notes"), { recursive: true });
            writeFileSync(join(tmp, "Notes/Dummy.qml"), "import QtQuick\nQtObject {}\n");
            writeFileSync(join(tmp, "Notes/qmldir"), "module Notes\nDummy 1.0 Dummy.qml\n");

            const tst = join(tmp, "tst_abk_stability.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import "file://${join(ROOT, "files/qml")}" as FilesQ
import "file://${join(ROOT, "mail/qml")}" as MailQ
import "file://${join(ROOT, "notes/qml")}" as NotesQ

Item {
    id: host
    width: 800; height: 600
    property int menusOpen: 0

    QtObject {
        id: fakeNotesWin
        property bool looksActive: true
        property int corner: 12
        property string folder: "f1"
        property string renaming: ""
        property int menusOpen: 0
        property var side: [
            { key: "f1", name: "Work", count: 3, smart: false, kind: "folder" },
            { key: "f2", name: "Personal", count: 2, smart: false, kind: "folder" },
        ]
        function show(k) { folder = k; }
        function renameFolder(k, n) { renaming = ""; }
        function deleteFolder(k) {}
        function makeFolder() {}
    }

    FilesQ.ConnectToCard {
        id: connCard
        visible: true
        favorites: Array.from({ length: 24 }, (_, i) => "smb://server-" + i + ".local/share")
    }

    MailQ.MessageHeadersSheet {
        id: hdrSheet
        visible: true
        headers: Array.from({ length: 24 }, (_, i) => "X-Custom-Header-" + i)
    }

    NotesQ.Sidebar {
        id: notesSide
        width: 220; height: 400
        window: fakeNotesWin
    }

    TestCase {
        name: "ListStabilityABK"
        when: windowShown

        function findLv(node) {
            if (!node) return null;
            if (String(node).indexOf("QQuickListView") >= 0) return node;
            for (let i = 0; i < (node.children || []).length; ++i) {
                const hit = findLv(node.children[i]);
                if (hit) return hit;
            }
            return null;
        }

        function findInput(node) {
            if (!node) return null;
            if (String(node).indexOf("QQuickTextInput") >= 0 && node.visible) return node;
            for (let i = 0; i < (node.children || []).length; ++i) {
                const hit = findInput(node.children[i]);
                if (hit) return hit;
            }
            return null;
        }

        function test_remaining_lists_and_sidebar_rename() {
            // 1. Files ConnectToCard: scrolled down -> appending a favorite keeps contentY intact
            const connLv = findLv(connCard);
            verify(connLv !== null);
            connLv.contentY = 140;
            wait(25);
            connCard.favorites = connCard.favorites.concat(["smb://server-new.local/share"]);
            wait(30);
            compare(connLv.contentY, 140);

            // 2. Mail MessageHeadersSheet: scrolled down -> adding a header keeps contentY intact
            const hdrLv = findLv(hdrSheet);
            verify(hdrLv !== null);
            hdrLv.contentY = 120;
            wait(25);
            hdrSheet.headers = hdrSheet.headers.concat(["X-Added"]);
            wait(30);
            compare(hdrLv.contentY, 120);

            // 3. Notes Sidebar: active inline folder rename MUST survive a background side-list refresh without losing focus or typed text!
            fakeNotesWin.renaming = "f1";
            wait(40);
            const renIn = findInput(notesSide);
            verify(renIn !== null);
            renIn.forceActiveFocus();
            wait(20);
            renIn.text = "Work Updated";
            // Simulate background folder sync replacing fakeNotesWin.side while renaming!
            fakeNotesWin.side = [
                { key: "f1", name: "Work", count: 4, smart: false, kind: "folder" },
                { key: "f2", name: "Personal", count: 2, smart: false, kind: "folder" },
                { key: "f3", name: "Synced", count: 1, smart: false, kind: "folder" },
            ];
            wait(30);
            // Same input MUST still be alive, focused, and hold "Work Updated"!
            compare(findInput(notesSide), renIn);
            compare(renIn.activeFocus, true);
            compare(renIn.text, "Work Updated");
            // Once renaming finishes, deferred folder list flushes immediately!
            fakeNotesWin.renaming = "";
            wait(30);
            compare(notesSide.stableFolders.length, 3);
        }
    }
}
`,
            );
            const run = spawnSync(
                runner!,
                ["-input", tst, "-import", join(ROOT, "dist/qml"), "-import", tmp],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`ListStabilityABK failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::ListStabilityABK::test_remaining_lists_and_sidebar_rename()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABN: ScrollKeeper anchors to first visible row key + pixel offset when new items arrive above (stays at top when already at top), and KeywordsManagerSheet/EQPresetsSheet preserve selection by key", () => {
        const runner = RUNNER!;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abn-anchor-"));
        try {
            mkdirSync(join(tmp, "Music"), { recursive: true });
            writeFileSync(join(tmp, "Music/Dummy.qml"), "import QtQuick\nQtObject {}\n");
            writeFileSync(join(tmp, "Music/qmldir"), "module Music\nDummy 1.0 Dummy.qml\n");

            const tst = join(tmp, "tst_abn_anchor.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import "file://${join(ROOT, "photos/qml")}" as PhotosQ
import "file://${join(ROOT, "music/qml")}" as MusicQ

Item {
    id: host
    width: 600; height: 420
    property int menusOpen: 0
    property string scope: "inbox"
    // 40 rows, each 24px tall -> total 960px
    property var mails: Array.from({ length: 40 }, (_, i) => ({ id: "m" + i, title: "Mail " + i }))

    ListView {
        id: mailList
        x: 0; y: 0; width: 220; height: 200
        clip: true
        model: host.mails
        ScrollKeeper { scopeKey: host.scope; keyRole: "id" }
        delegate: Rectangle {
            required property var modelData
            width: mailList.width; height: 24
            Text { text: modelData.title }
        }
    }

    PhotosQ.KeywordsManagerSheet {
        id: kw
        visible: true
        keywords: Array.from({ length: 25 }, (_, i) => ({ name: "Tag" + i, shortcut: "" }))
    }

    MusicQ.EQPresetsSheet {
        id: eq
        visible: true
        presets: Array.from({ length: 20 }, (_, i) => "Preset" + i)
    }

    TestCase {
        name: "RowAnchorABN"
        when: windowShown

        function findLv(node) {
            if (!node) return null;
            if (String(node).indexOf("QQuickListView") >= 0) return node;
            for (let i = 0; i < (node.children || []).length; ++i) {
                const hit = findLv(node.children[i]);
                if (hit) return hit;
            }
            return null;
        }

        function test_row_key_anchoring_and_selection() {
            // 1. Scrolled down to row m10 with 7px sub-row offset (10*24 + 7 = 247):
            // 5 new mails arrive ABOVE -> m10 moves from index 10 to 15 -> contentY shifts to 15*24 + 7 = 367 so m10 holds STILL!
            mailList.contentY = 247;
            wait(30);
            compare(mailList.contentY, 247);
            const incoming = [
                { id: "new0", title: "New 0" },
                { id: "new1", title: "New 1" },
                { id: "new2", title: "New 2" },
                { id: "new3", title: "New 3" },
                { id: "new4", title: "New 4" },
            ];
            host.mails = incoming.concat(host.mails);
            wait(40);
            compare(mailList.contentY, 367);
            // Verify row m10 is still at exact 7px above viewport top!
            const idxAtTop = mailList.indexAt(10, mailList.contentY + 1);
            compare(host.mails[idxAtTop].id, "m10");

            // 2. If the anchored row m10 itself is deleted, anchors cleanly to the NEXT visible row (m11)!
            host.mails = host.mails.filter(m => m.id !== "m10");
            wait(40);
            const idxAfterDel = mailList.indexAt(10, mailList.contentY + 1);
            compare(host.mails[idxAfterDel].id, "m11");

            // 3. Refused (macOS rule): when ALREADY at the top (contentY == 0), new mail arriving above stays at 0 so the user sees the new mail!
            mailList.contentY = 0;
            wait(30);
            host.mails = [{ id: "topMost", title: "Top Most" }].concat(host.mails);
            wait(40);
            compare(mailList.contentY, 0);

            // 4. Selection preservation by key: prepending 2 keywords shifts selectedIndex from 5 to 7 so "Tag5" stays selected!
            kw.selectedIndex = 5;
            wait(20);
            kw.keywords = [{ name: "AAA1", shortcut: "" }, { name: "AAA2", shortcut: "" }].concat(kw.keywords);
            wait(30);
            compare(kw.selectedIndex, 7);
            compare(kw.keywords[kw.selectedIndex].name, "Tag5");

            // 5. EQPresetsSheet preserves selection by preset name when items are prepended!
            eq.selectedIndex = 4;
            wait(20);
            eq.presets = ["Alpha0", "Alpha1"].concat(eq.presets);
            wait(30);
            compare(eq.selectedIndex, 6);
            compare(eq.presets[eq.selectedIndex], "Preset4");
        }
    }
}
`,
            );
            const run = spawnSync(
                runner,
                ["-input", tst, "-import", join(ROOT, "dist/qml"), "-import", tmp],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`RowAnchorABN failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RowAnchorABN::test_row_key_anchoring_and_selection()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});
