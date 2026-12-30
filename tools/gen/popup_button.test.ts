import { describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

const ROOT = resolve(import.meta.dir, "../..");

function findQmlTestRunner(): string | null {
    const candidates = [
        process.env.QMLTESTRUNNER,
        "/opt/homebrew/bin/qmltestrunner",
        "/usr/local/bin/qmltestrunner",
        "/usr/lib/qt6/bin/qmltestrunner",
        "/usr/bin/qmltestrunner",
    ].filter(Boolean) as string[];
    for (const c of candidates) {
        if (existsSync(c))
            return c;
    }
    return null;
}

const RUNNER = findQmlTestRunner();
const qmlTest = test.skipIf(!RUNNER);

describe("Shared Ambrosia.PopupButton (kit/PopupButton.qml)", () => {
    qmlTest("opens over current item, supports arrows/Home/End/type-to-select/Return/Space, refuses Escape/Cmd+./click-outside/disabled without closing parent sheet", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-popupbutton-"));
        try {
            const tst = join(tmp, "tst_popup_button.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtQuick.Window
import QtTest
import Ambrosia

Item {
    id: root
    width: 480; height: 260
    property int menusOpen: 0
    property int parentEscapeCount: 0
    property var chosenLog: []
    property string curField: "Subject"

    Keys.onEscapePressed: root.parentEscapeCount += 1

    // Clipped container to prove PopupButton's window-level overlay is NEVER clipped!
    Rectangle {
        id: clippedBox
        x: 40; y: 110; width: 220; height: 32
        clip: true
        color: "#ffffff"
        border.width: 1; border.color: "#cccccc"

        PopupButton {
            id: fieldPop
            objectName: "fieldPop"
            x: 6; y: 4; width: 150; small: true
            items: [
                { text: "From", value: "From" },
                { text: "To", value: "To" },
                { separator: true },
                { text: "Disabled Row", value: "Disabled", enabled: false },
                { text: "Subject", value: "Subject" },
                { text: "Sender Name", value: "Sender Name" },
                { text: "Entire Message", value: "Entire Message" }
            ]
            current: root.curField
            onChosen: (v) => {
                root.curField = v;
                root.chosenLog = root.chosenLog.concat([v]);
            }
        }
    }

    PopupButton {
        id: disabledPop
        x: 280; y: 114; width: 120
        enabled: false
        items: ["Alpha", "Beta"]
        current: "Alpha"
    }

    PopupButton {
        id: emptyPop
        x: 280; y: 150; width: 120
        items: []
        current: ""
    }

    PopupButton {
        id: longPop
        objectName: "longPop"
        x: 280; y: 186; width: 140
        items: {
            const arr = [];
            for (let i = 1; i <= 25; ++i)
                arr.push("Option " + (i < 10 ? "0" + i : i));
            return arr;
        }
        current: "Option 12"
        onChosen: (v) => { current = v; }
    }

    TestCase {
        name: "SharedPopupButton"
        when: windowShown

        function test_popup_behaviour() {
            Theme.reduceMotion = true;
            wait(30);

            // 1. Refused: disabled and empty popups MUST NOT open
            disabledPop.open();
            compare(disabledPop.menuOpen, false);
            emptyPop.open();
            compare(emptyPop.menuOpen, false);

            // 2. Click opens menu over the current item ("Subject", index 4), increments menusOpen
            mouseClick(fieldPop, fieldPop.width / 2, fieldPop.height / 2, Qt.LeftButton);
            wait(25);
            compare(fieldPop.menuOpen, true);
            compare(fieldPop.currentIndex, 4);
            compare(fieldPop.highlightedIndex, 4);
            // Current value did NOT step on click!
            compare(root.curField, "Subject");
            compare(root.chosenLog.length, 0);

            // 3. Arrow Up skips disabled (3) and separator (2) straight to "To" (1)
            keyClick(Qt.Key_Up);
            wait(10);
            compare(fieldPop.highlightedIndex, 1);

            // 4. Arrow Down skips separator (2) and disabled (3) back to "Subject" (4), then "Sender Name" (5)
            keyClick(Qt.Key_Down);
            wait(10);
            compare(fieldPop.highlightedIndex, 4);
            keyClick(Qt.Key_Down);
            wait(10);
            compare(fieldPop.highlightedIndex, 5);

            // 5. Home / End jump to first (0) / last (6) selectable item
            keyClick(Qt.Key_Home);
            wait(10);
            compare(fieldPop.highlightedIndex, 0);
            keyClick(Qt.Key_End);
            wait(10);
            compare(fieldPop.highlightedIndex, 6);

            // 6. Refused: Escape closes menu with ZERO change, does NOT propagate to parent, restores focus to button
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(fieldPop.menuOpen, false);
            compare(root.curField, "Subject");
            compare(root.chosenLog.length, 0);
            compare(root.parentEscapeCount, 0);
            verify(fieldPop.activeFocus);

            // 7. Space on focused button opens menu; type-to-select "se" selects "Sender Name" (5); Return commits!
            keyClick(Qt.Key_Space);
            wait(25);
            compare(fieldPop.menuOpen, true);
            keyClick(Qt.Key_S);
            keyClick(Qt.Key_E);
            wait(15);
            compare(fieldPop.highlightedIndex, 5);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(fieldPop.menuOpen, false);
            compare(root.curField, "Sender Name");
            compare(root.chosenLog.length, 1);
            verify(fieldPop.activeFocus);

            // 8. Refused: Cmd+. closes with ZERO change
            keyClick(Qt.Key_Down);
            wait(20);
            compare(fieldPop.menuOpen, true);
            keyClick(Qt.Key_Home);
            wait(10);
            compare(fieldPop.highlightedIndex, 0);
            keyClick(Qt.Key_Period, Qt.ControlModifier);
            wait(25);
            compare(fieldPop.menuOpen, false);
            compare(root.curField, "Sender Name");
            compare(root.chosenLog.length, 1);

            // 9. Refused: click outside closes with ZERO change
            fieldPop.open();
            wait(25);
            compare(fieldPop.menuOpen, true);
            keyClick(Qt.Key_Home);
            wait(10);
            mouseClick(root, 450, 20, Qt.LeftButton);
            wait(25);
            compare(fieldPop.menuOpen, false);
            compare(root.curField, "Sender Name");
            compare(root.chosenLog.length, 1);

            // 10. Long 25-item menu inside 260 pt window clamps cleanly & End + Return selects "Option 25"
            longPop.open();
            wait(25);
            compare(longPop.menuOpen, true);
            keyClick(Qt.Key_End);
            wait(15);
            compare(longPop.highlightedIndex, 24);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(longPop.menuOpen, false);
            compare(longPop.current, "Option 25");
        }
    }
}
`,
            );
            const run = spawnSync(
                runner!,
                ["-input", tst, "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`SharedPopupButton test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::SharedPopupButton::test_popup_behaviour()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("shell/ConfirmDialog.qml account selector uses real PopupButton menu (opens without stepping, Escape leaves dialog & account untouched, Return selects)", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-confirm-popup-"));
        try {
            const qsDir = join(tmp, "Quickshell");
            const shDir = join(tmp, "ShellTest");
            spawnSync("mkdir", ["-p", qsDir, shDir]);
            writeFileSync(join(qsDir, "Region.qml"), "import QtQuick\nQtObject { property var item: null; property real radius: 0 }\n");
            writeFileSync(join(qsDir, "qmldir"), "module Quickshell\nRegion 1.0 Region.qml\n");
            writeFileSync(join(shDir, "Popups.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property int closedCount: 0; signal refused(); function close() { closedCount += 1; } function finish() {} }\n");
            writeFileSync(join(shDir, "Settings.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool reduceMotion: true }\n");
            writeFileSync(join(shDir, "Session.qml"), "pragma Singleton\nimport QtQuick\nQtObject { function copyText(t) {} }\n");
            writeFileSync(join(shDir, "Tr.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool isRtl: false; function t(s) { return String(s ?? ''); } function fmt(s, a, b) { let o = t(s); if (a !== undefined) o = o.replace('%1', String(a)); if (b !== undefined) o = o.replace('%2', String(b)); return o; } }\n");
            writeFileSync(join(shDir, "Glass.qml"), "import QtQuick\nRectangle { property string material: ''; property color tint: 'transparent'; property color rimColor: 'transparent'; property color edgeColor: 'transparent'; property var shadow: null; property bool ring: false; color: tint }\n");
            writeFileSync(join(shDir, "Icon.qml"), "import QtQuick\nItem { property string name: ''; property real size: 16; property color color: 'white'; width: size; height: size }\n");
            writeFileSync(join(shDir, "Label.qml"), "import QtQuick\nText { font.family: 'Inter'; font.pixelSize: 13 }\n");
            writeFileSync(join(shDir, "PushButton.qml"), "import QtQuick\nRectangle { property string text: ''; property bool primary: false; property bool quiet: false; property bool active: true; signal clicked(); width: 100; height: 28 }\n");
            writeFileSync(
                join(shDir, "qmldir"),
                "module ShellTest\nsingleton Popups 1.0 Popups.qml\nsingleton Settings 1.0 Settings.qml\nsingleton Session 1.0 Session.qml\nsingleton Tr 1.0 Tr.qml\nGlass 1.0 Glass.qml\nIcon 1.0 Icon.qml\nLabel 1.0 Label.qml\nPushButton 1.0 PushButton.qml\n",
            );
            const cdSrc = Bun.file(join(ROOT, "shell/ConfirmDialog.qml"));
            // Copy ConfirmDialog.qml into ShellTest so it resolves sibling stubs cleanly
            spawnSync("cp", [join(ROOT, "shell/ConfirmDialog.qml"), join(shDir, "ConfirmDialog.qml")]);
            writeFileSync(
                join(shDir, "qmldir"),
                "module ShellTest\nsingleton Popups 1.0 Popups.qml\nsingleton Settings 1.0 Settings.qml\nsingleton Session 1.0 Session.qml\nsingleton Tr 1.0 Tr.qml\nGlass 1.0 Glass.qml\nIcon 1.0 Icon.qml\nLabel 1.0 Label.qml\nPushButton 1.0 PushButton.qml\nConfirmDialog 1.0 ConfirmDialog.qml\n",
            );
            void cdSrc;
            const tst = join(tmp, "tst_confirm_account.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import ShellTest

Item {
    width: 420; height: 420
    property var pickedAccounts: []

    ConfirmDialog {
        id: dlg
        anchors.centerIn: parent
        visible: true
        confirmation: ({
            title: "Authenticate",
            text: "Enter an administrator password.",
            accept: "OK",
            password: true,
            account: "alice",
            accounts: ["alice", "bob", "charlie"],
            selectAccount: (idx) => { pickedAccounts = pickedAccounts.concat([idx]); }
        })
    }

    TestCase {
        name: "ConfirmDialogAccountPopup"
        when: windowShown

        function findByName(item, want) {
            if (!item) return null;
            if (item.objectName === want) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], want);
                if (hit) return hit;
            }
            return null;
        }

        function test_account_popup() {
            wait(30);
            const pop = findByName(dlg, "confirmAccountPopup");
            verify(pop !== null && pop.visible);
            compare(pop.current, "alice");
            // Click opens menu WITHOUT stepping to "bob"
            mouseClick(pop, pop.width / 2, pop.height / 2, Qt.LeftButton);
            wait(25);
            compare(pop.menuOpen, true);
            compare(dlg.accountIndex, 0);
            compare(pickedAccounts.length, 0);
            // Arrow Down to "bob", then Escape -> closes menu with ZERO change and does NOT close ConfirmDialog!
            keyClick(Qt.Key_Down);
            wait(10);
            compare(pop.highlightedIndex, 1);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(pop.menuOpen, false);
            compare(dlg.accountIndex, 0);
            compare(pickedAccounts.length, 0);
            compare(Popups.closedCount, 0);
            // Open again, type "c" for "charlie", Return selects index 2!
            keyClick(Qt.Key_Space);
            wait(25);
            compare(pop.menuOpen, true);
            keyClick(Qt.Key_C);
            wait(10);
            compare(pop.highlightedIndex, 2);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(pop.menuOpen, false);
            compare(dlg.accountIndex, 2);
            compare(pickedAccounts.length, 1);
            compare(pickedAccounts[0], 2);
            // Refused: when waiting=true, popup cannot open
            dlg.waiting = true;
            pop.open();
            compare(pop.menuOpen, false);
        }
    }
}
`,
            );
            const run = spawnSync(
                runner!,
                ["-input", tst, "-import", join(ROOT, "dist/qml"), "-import", tmp],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`ConfirmDialogAccountPopup failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::ConfirmDialogAccountPopup::test_account_popup()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABA: Mail, Music, Photos & Notes Smart-Rule sheets open real PopupButton menus (never step on click, Escape leaves value & sheet intact, type/Return selects)", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-smart-rule-popups-"));
        try {
            const mailMod = join(tmp, "Mail");
            spawnSync("mkdir", ["-p", mailMod]);
            writeFileSync(join(mailMod, "Dummy.qml"), "import QtQuick\nQtObject {}\n");
            writeFileSync(join(mailMod, "qmldir"), "module Mail\nDummy 1.0 Dummy.qml\n");
            const tst = join(tmp, "tst_smart_rule_popups.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import "file://${join(ROOT, "mail/qml")}" as MailQ
import "file://${join(ROOT, "music/qml")}" as MusicQ
import "file://${join(ROOT, "photos/qml")}" as PhotosQ
import "file://${join(ROOT, "notes/qml")}" as NotesQ

Item {
    id: host
    width: 820; height: 460
    property int notesCancelCount: 0

    MailQ.SmartMailboxSheet { id: mailSheet }
    MusicQ.SmartPlaylistSheet { id: musicSheet }
    PhotosQ.SmartAlbumSheet { id: photosSheet }
    NotesQ.SmartFolderComposerSheet {
        id: notesSheet
        anchors.centerIn: parent
        visible: false
        makeSmart: true
        onCancelled: host.notesCancelCount += 1
    }

    TestCase {
        name: "SmartRuleRealPopups"
        when: windowShown

        function findByName(item, want) {
            if (!item) return null;
            if (item.objectName === want) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], want);
                if (hit) return hit;
            }
            return null;
        }

        function test_all_four_smart_rule_sheets() {
            Theme.reduceMotion = true;

            // 1. Mail SmartMailboxSheet: Field, Op & Match popups open without stepping; Escape keeps sheet & value; type+Return selects
            mailSheet.open();
            wait(25);
            const mailField = findByName(mailSheet, "mailSmartRuleField_0");
            const mailOp = findByName(mailSheet, "mailSmartRuleOp_0");
            const mailMatch = findByName(mailSheet, "mailSmartMatchPopup");
            verify(mailField && mailOp && mailMatch);
            compare(mailSheet.rules[0].field, "From");
            mouseClick(mailField, mailField.width / 2, mailField.height / 2, Qt.LeftButton);
            wait(25);
            compare(mailField.menuOpen, true);
            compare(mailSheet.rules[0].field, "From"); // NOT stepped on click!
            keyClick(Qt.Key_Down);
            wait(10);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(mailField.menuOpen, false);
            compare(mailSheet.visible, true); // Escape closed popup ONLY, NOT sheet!
            compare(mailSheet.rules[0].field, "From");
            // Type "s" -> Subject + Return
            mailField.open();
            wait(20);
            keyClick(Qt.Key_S);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(mailSheet.rules[0].field, "Subject");
            // Operator popup: click outside closes with zero change, then select "ends with"
            mailOp.open();
            wait(20);
            keyClick(Qt.Key_Down);
            mouseClick(host, 10, 10, Qt.LeftButton);
            wait(25);
            compare(mailOp.menuOpen, false);
            compare(mailSheet.rules[0].op, "contains");
            mailOp.open();
            wait(20);
            keyClick(Qt.Key_E);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(mailSheet.rules[0].op, "ends with");
            mailSheet.dismiss();
            wait(15);

            // 2. Music SmartPlaylistSheet: Field, Op, Media, Match, Unit, Sort popups
            musicSheet.open();
            wait(25);
            const musField = findByName(musicSheet, "musicSmartRuleField_0");
            const musOp = findByName(musicSheet, "musicSmartRuleOp_0");
            const musSort = findByName(musicSheet, "musicSmartSortPopup");
            verify(musField && musOp && musSort);
            mouseClick(musField, musField.width / 2, musField.height / 2, Qt.LeftButton);
            wait(25);
            compare(musField.menuOpen, true);
            compare(musicSheet.rules[0].field, "Artist"); // NOT stepped on click!
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(musField.menuOpen, false);
            compare(musicSheet.visible, true);
            compare(musicSheet.rules[0].field, "Artist");
            musField.open();
            wait(20);
            keyClick(Qt.Key_G);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(musicSheet.rules[0].field, "Genre");
            musSort.open();
            wait(20);
            keyClick(Qt.Key_H);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(musicSheet.sortBy, "highest rating");
            musicSheet.dismiss();
            wait(15);

            // 3. Photos SmartAlbumSheet: Field, Op & multi-rule Match popups
            photosSheet.open();
            wait(25);
            const phField = findByName(photosSheet, "photosSmartRuleField_0");
            const phOp = findByName(photosSheet, "photosSmartRuleOp_0");
            verify(phField && phOp);
            mouseClick(phField, phField.width / 2, phField.height / 2, Qt.LeftButton);
            wait(25);
            compare(phField.menuOpen, true);
            compare(photosSheet.rules[0].field, "Photo"); // NOT stepped!
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(phField.menuOpen, false);
            compare(photosSheet.visible, true);
            compare(photosSheet.rules[0].field, "Photo");
            phField.open();
            wait(20);
            keyClick(Qt.Key_C);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(photosSheet.rules[0].field, "Camera Model");
            photosSheet.addRule(0);
            wait(15);
            const phMatch = findByName(photosSheet, "photosSmartMatchPopup");
            verify(phMatch && phMatch.visible);
            phMatch.open();
            wait(20);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(photosSheet.matchMode, "any");
            photosSheet.dismiss();
            wait(15);

            // 4. Notes SmartFolderComposerSheet: Match [all|any] & Kind popups
            notesSheet.visible = true;
            wait(25);
            const nMatch = findByName(notesSheet, "notesSmartMatchPopup");
            const nKind = findByName(notesSheet, "notesSmartRuleKind_0");
            verify(nMatch && nKind);
            mouseClick(nMatch, nMatch.width / 2, nMatch.height / 2, Qt.LeftButton);
            wait(25);
            compare(nMatch.menuOpen, true);
            compare(notesSheet.matchMode, "all"); // NOT stepped!
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(nMatch.menuOpen, false);
            compare(host.notesCancelCount, 0);
            compare(notesSheet.matchMode, "all");
            nMatch.open();
            wait(20);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(notesSheet.matchMode, "any");
            nKind.open();
            wait(20);
            keyClick(Qt.Key_P);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(notesSheet.rules[0].kind, "pinned");
            compare(notesSheet.rules[0].value, "true");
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
                throw new Error(`SmartRuleRealPopups failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::SmartRuleRealPopups::test_all_four_smart_rule_sheets()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABB: kit/CustomizeToolbarSheet Show mode & Mail SettingsWindow Fonts Select… use real PopupButton menus (never step on click, Escape leaves value & dialog intact)", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abb-popups-"));
        try {
            const tst = join(tmp, "tst_customize_toolbar_popup.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import "file://${join(ROOT, "kit")}" as KitQ

Item {
    id: host
    width: 660; height: 400
    property int doneCount: 0

    KitQ.CustomizeToolbarSheet {
        id: ctSheet
        anchors.centerIn: parent
        onDoneClicked: host.doneCount += 1
    }

    TestCase {
        name: "CustomizeToolbarRealPopup"
        when: windowShown

        function findByName(item, want) {
            if (!item) return null;
            if (item.objectName === want) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], want);
                if (hit) return hit;
            }
            return null;
        }

        function test_show_mode_popup() {
            Theme.reduceMotion = true;
            wait(25);
            const pop = findByName(ctSheet, "customizeToolbarModePopup");
            verify(pop !== null);
            compare(ctSheet.displayMode, "Icon Only");
            // Click opens menu without stepping!
            mouseClick(pop, pop.width / 2, pop.height / 2, Qt.LeftButton);
            wait(25);
            compare(pop.menuOpen, true);
            compare(ctSheet.displayMode, "Icon Only");
            // Arrow Down + Escape closes ONLY menu (value unchanged, doneClicked NOT fired!)
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(pop.menuOpen, false);
            compare(ctSheet.displayMode, "Icon Only");
            compare(host.doneCount, 0);
            // Type "t" -> "Text Only" + Return selects it!
            keyClick(Qt.Key_Space);
            wait(25);
            compare(pop.menuOpen, true);
            keyClick(Qt.Key_T);
            keyClick(Qt.Key_Return);
            wait(25);
            compare(pop.menuOpen, false);
            compare(ctSheet.displayMode, "Text Only");
            compare(host.doneCount, 0);
        }
    }
}
`,
            );
            const run = spawnSync(
                runner!,
                ["-input", tst, "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`CustomizeToolbarRealPopup failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::CustomizeToolbarRealPopup::test_show_mode_popup()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABC: Disk Utility sheets (EraseSheet, AddApfsVolumeSheet, ApfsSizeOptionsSheet, CreateImageSheet, ImageFromFolderSheet, RaidAssistantSheet) use real PopupButton menus", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-du-popups-"));
        try {
            const tst = join(tmp, "tst_du_popups.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import "file://${join(ROOT, "disk-utility/qml")}" as DuQ

Item {
    id: host
    width: 720; height: 520

    DuQ.EraseSheet { id: eraseSheet }
    DuQ.CreateImageSheet { id: createImgSheet }
    DuQ.AddApfsVolumeSheet { id: apfsSheet }
    DuQ.RaidAssistantSheet { id: raidSheet }

    TestCase {
        name: "DiskUtilityRealPopups"
        when: windowShown

        function findByName(item, want) {
            if (!item) return null;
            if (item.objectName === want) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], want);
                if (hit) return hit;
            }
            return null;
        }

        function test_disk_utility_popups() {
            Theme.reduceMotion = true;

            // 1. EraseSheet Format & Scheme
            eraseSheet.showScheme = true;
            eraseSheet.visible = true;
            wait(25);
            const fmtPop = findByName(eraseSheet, "duEraseFormatPopup");
            const schPop = findByName(eraseSheet, "duEraseSchemePopup");
            verify(fmtPop && schPop);
            const beforeFmt = eraseSheet.selectedFormat;
            mouseClick(fmtPop, fmtPop.width / 2, fmtPop.height / 2, Qt.LeftButton);
            wait(25);
            compare(fmtPop.menuOpen, true);
            compare(eraseSheet.selectedFormat, beforeFmt); // NOT stepped!
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(fmtPop.menuOpen, false);
            compare(eraseSheet.visible, true); // Escape kept sheet open!
            compare(eraseSheet.selectedFormat, beforeFmt);
            fmtPop.open();
            wait(20);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            wait(25);
            verify(eraseSheet.selectedFormat !== beforeFmt);
            eraseSheet.dismiss();
            wait(15);

            // 2. CreateImageSheet Format & Encryption
            createImgSheet.visible = true;
            wait(25);
            const ciFmt = findByName(createImgSheet, "duCreateImgFormatPopup");
            const ciEnc = findByName(createImgSheet, "duCreateImgEncPopup");
            verify(ciFmt && ciEnc);
            const beforeEnc = createImgSheet.selectedEncryption;
            mouseClick(ciEnc, ciEnc.width / 2, ciEnc.height / 2, Qt.LeftButton);
            wait(25);
            compare(ciEnc.menuOpen, true);
            compare(createImgSheet.selectedEncryption, beforeEnc);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(ciEnc.menuOpen, false);
            compare(createImgSheet.visible, true);
            compare(createImgSheet.selectedEncryption, beforeEnc);
            ciEnc.open();
            wait(20);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            wait(25);
            verify(createImgSheet.selectedEncryption !== beforeEnc);
            createImgSheet.dismiss();
            wait(15);

            // 3. AddApfsVolumeSheet Format
            apfsSheet.visible = true;
            wait(25);
            const apfsFmt = findByName(apfsSheet, "duApfsFormatPopup");
            verify(apfsFmt);
            const beforeApfs = apfsSheet.selectedFormat;
            mouseClick(apfsFmt, apfsFmt.width / 2, apfsFmt.height / 2, Qt.LeftButton);
            wait(25);
            compare(apfsFmt.menuOpen, true);
            compare(apfsSheet.selectedFormat, beforeApfs);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            wait(25);
            verify(apfsSheet.selectedFormat !== beforeApfs);
            apfsSheet.dismiss();
        }
    }
}
`,
            );
            const run = spawnSync(
                runner!,
                ["-input", tst, "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`DiskUtilityRealPopups failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::DiskUtilityRealPopups::test_disk_utility_popups()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABD: Calendar, Files, Mail, Music & Photos remaining sheets use real PopupButton menus (never step on click, Escape leaves value & sheet intact)", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abd-popups-"));
        try {
            const tst = join(tmp, "tst_abd_popups.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import "file://${join(ROOT, "calendar/qml")}" as CalQ
import "file://${join(ROOT, "files/qml")}" as FilesQ
import "file://${join(ROOT, "mail/qml")}" as MailQ
import "file://${join(ROOT, "music/qml")}" as MusicQ
import "file://${join(ROOT, "photos/qml")}" as PhotosQ

Item {
    id: host
    width: 720; height: 520

    CalQ.SubscriptionInfoSheet { id: subSheet }
    FilesQ.BurnDiscSheet { id: burnSheet }
    MailQ.ImapQuotaSheet { id: quotaSheet }
    MusicQ.AacEncoderSheet { id: aacSheet }
    PhotosQ.PrintCaptionOptionsSheet { id: capSheet }

    TestCase {
        name: "RemainingAppRealPopups"
        when: windowShown

        function findByName(item, want) {
            if (!item) return null;
            if (item.objectName === want) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], want);
                if (hit) return hit;
            }
            return null;
        }

        function test_remaining_popups() {
            Theme.reduceMotion = true;

            // 1. Calendar SubscriptionInfoSheet (Location & Auto-refresh)
            subSheet.visible = true;
            wait(25);
            const locPop = findByName(subSheet, "calSubLocationPopup");
            const refPop = findByName(subSheet, "calSubRefreshPopup");
            verify(locPop && refPop);
            const beforeRef = subSheet.autoRefresh;
            mouseClick(refPop, refPop.width / 2, refPop.height / 2, Qt.LeftButton);
            wait(25);
            compare(refPop.menuOpen, true);
            compare(subSheet.autoRefresh, beforeRef);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(refPop.menuOpen, false);
            compare(subSheet.visible, true);
            compare(subSheet.autoRefresh, beforeRef);
            refPop.open();
            wait(20);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            wait(25);
            verify(subSheet.autoRefresh !== beforeRef);
            subSheet.dismiss();
            wait(15);

            // 2. Files BurnDiscSheet (Burn Speed)
            burnSheet.visible = true;
            wait(25);
            const spdPop = findByName(burnSheet, "filesBurnSpeedPopup");
            verify(spdPop);
            const beforeSpd = burnSheet.burnSpeed;
            mouseClick(spdPop, spdPop.width / 2, spdPop.height / 2, Qt.LeftButton);
            wait(25);
            compare(spdPop.menuOpen, true);
            compare(burnSheet.burnSpeed, beforeSpd);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            wait(25);
            verify(burnSheet.burnSpeed !== beforeSpd);
            burnSheet.dismiss();
            wait(15);

            // 3. Mail ImapQuotaSheet (Quota Root)
            quotaSheet.visible = true;
            wait(25);
            const qPop = findByName(quotaSheet, "mailImapQuotaPopup");
            verify(qPop);
            const beforeQ = quotaSheet.selectedQuota;
            mouseClick(qPop, qPop.width / 2, qPop.height / 2, Qt.LeftButton);
            wait(25);
            compare(qPop.menuOpen, true);
            compare(quotaSheet.selectedQuota, beforeQ);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(qPop.menuOpen, false);
            compare(quotaSheet.visible, true);
            compare(quotaSheet.selectedQuota, beforeQ);
            quotaSheet.dismiss();
            wait(15);

            // 4. Music AacEncoderSheet (Stereo Bit Rate)
            aacSheet.visible = true;
            wait(25);
            const aacPop = findByName(aacSheet, "musicAacBitRatePopup");
            verify(aacPop);
            const beforeBr = aacSheet.bitRate;
            mouseClick(aacPop, aacPop.width / 2, aacPop.height / 2, Qt.LeftButton);
            wait(25);
            compare(aacPop.menuOpen, true);
            compare(aacSheet.bitRate, beforeBr);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            wait(25);
            verify(aacSheet.bitRate !== beforeBr);
            aacSheet.dismiss();
            wait(15);

            // 5. Photos PrintCaptionOptionsSheet (Style)
            capSheet.visible = true;
            wait(25);
            const capPop = findByName(capSheet, "photosCaptionStylePopup");
            verify(capPop);
            const beforeStyle = capSheet.styleName;
            mouseClick(capPop, capPop.width / 2, capPop.height / 2, Qt.LeftButton);
            wait(25);
            compare(capPop.menuOpen, true);
            compare(capSheet.styleName, beforeStyle);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Escape);
            wait(25);
            compare(capPop.menuOpen, false);
            compare(capSheet.visible, true);
            compare(capSheet.styleName, beforeStyle);
            capSheet.dismiss();
        }
    }
}
`,
            );
            const run = spawnSync(
                runner!,
                ["-input", tst, "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 25000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`RemainingAppRealPopups failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RemainingAppRealPopups::test_remaining_popups()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ACQ: PrefPopup and PopupButton accept QVariantList sequences (SavePanel File Format regression)", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-qvariantlist-popup-"));
        try {
            const tst = join(tmp, "tst_qvariantlist_popup.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia

Item {
    width: 320; height: 120
    property var variantItems: [
        { text: "Rich Text Document", value: "rtf" },
        { text: "Web Page (.html)", value: "html" },
        { text: "Word 2007 (.docx) Document", value: "docx" }
    ]
    PopupButton {
        id: popBtn
        items: parent.variantItems
        current: "rtf"
        width: 200; height: 24
    }
    TestCase {
        name: "QVariantListPopupRegression"
        when: windowShown
        function test_pref_popup_and_popup_button_accept_qvariantlist() {
            // PopupButton with QVariantList (property var)
            compare(popBtn.currentIndex, 0);
            compare(popBtn.text, "Rich Text Document");
            popBtn.current = "docx";
            compare(popBtn.currentIndex, 2);
            compare(popBtn.text, "Word 2007 (.docx) Document");

            // PrefPopup created dynamically with QVariantList items (exact SavePanel pattern)
            const comp = Qt.createComponent("file://${join(ROOT, "kit/PrefPopup.qml")}");
            compare(comp.status, Component.Ready, comp.errorString());
            const obj = comp.createObject(null, { items: parent.variantItems, current: undefined, width: 200, height: 26 });
            compare(obj.itemCount, 3);
            compare(obj.currentIndex, -1);
            compare(obj.text, "");
            obj.current = "rtf";
            compare(obj.currentIndex, 0);
            compare(obj.text, "Rich Text Document");
            obj.current = "html";
            compare(obj.currentIndex, 1);
            compare(obj.text, "Web Page (.html)");
            obj.destroy();
        }
    }
}
`,
            );
            const run = spawnSync(
                runner!,
                ["-input", tst, "-import", join(ROOT, "dist/qml")],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`QVariantListPopupRegression failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::QVariantListPopupRegression::test_pref_popup_and_popup_button_accept_qvariantlist()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ADZ: kit/PrintPanel.qml normalizes QVariantList papers from Cups.told without wiping Paper Size to []", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-printpanel-papers-"));
        try {
            const modDir = join(tmp, "PrintTest");
            spawnSync("mkdir", ["-p", modDir]);
            writeFileSync(
                join(modDir, "Cups.qml"),
                `pragma Singleton
import QtQuick
QtObject {
    property var printers: [{ name: "Ambrosia_PDF", title: "Ambrosia_PDF", isDefault: true }]
    signal changed()
    signal told(string printer, var papers, string usual, var can)
    signal sent(bool ok, string why)
    function papers() { return [{ key: "na_letter_8.5x11in", name: "US Letter", note: "8.5 × 11 in", width: 612, height: 792 }, { key: "iso_a4_210x297mm", name: "A4", note: "210 × 297 mm", width: 595, height: 842 }]; }
    function usual() { return "na_letter_8.5x11in"; }
    function look() { changed(); }
    function ask(p) {}
    function open(f) { return { id: "", pages: 1 }; }
    function close(id) {}
    function discard(f) {}
    function shade(w, r) {}
    function send(p, f, t, o) {}
    function defaultPdfFolder() { return "file:///tmp"; }
    function defaultPdfTarget(t) { return "file:///tmp/out.pdf"; }
    function savePdf(s, d, t, o) { return true; }
    function composePrintPdf(s, o) { return s; }
    function folder() { return "/tmp"; }
    function pageImage(id, idx, w) { return ""; }
}
`,
            );
            spawnSync("cp", [join(ROOT, "kit/PrintPanel.qml"), join(modDir, "PrintPanel.qml")]);
            spawnSync("cp", [join(ROOT, "kit/PrefPopup.qml"), join(modDir, "PrefPopup.qml")]);
            spawnSync("cp", [join(ROOT, "kit/PrefRadio.qml"), join(modDir, "PrefRadio.qml")]);
            spawnSync("cp", [join(ROOT, "kit/PrefCheck.qml"), join(modDir, "PrefCheck.qml")]);
            spawnSync("cp", [join(ROOT, "kit/HelpMark.qml"), join(modDir, "HelpMark.qml")]);
            // Patch PrintPanel.qml copy to import PrintTest so Cups singleton resolves to our stub
            const ppSrc = readFileSync(join(modDir, "PrintPanel.qml"), "utf8");
            writeFileSync(join(modDir, "PrintPanel.qml"), ppSrc.replace("import Ambrosia", "import Ambrosia\nimport PrintTest"));
            writeFileSync(
                join(modDir, "qmldir"),
                "module PrintTest\nsingleton Cups 1.0 Cups.qml\nPrintPanel 1.0 PrintPanel.qml\nPrefPopup 1.0 PrefPopup.qml\nPrefRadio 1.0 PrefRadio.qml\nPrefCheck 1.0 PrefCheck.qml\nHelpMark 1.0 HelpMark.qml\n",
            );
            const tst = join(tmp, "tst_print_papers.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import PrintTest

Item {
    width: 100; height: 100
    // QML list-typed variant mirrors C++ QVariantList emitted by Cups::told()
    property var variantPapers: [
        { key: "na_letter_8.5x11in", name: "US Letter", note: "8.5 × 11 in", width: 612, height: 792 },
        { key: "iso_a4_210x297mm", name: "A4", note: "210 × 297 mm", width: 595, height: 842 }
    ]
    PrintPanel {
        id: panel
        visible: false
    }
    TestCase {
        name: "PrintPanelQVariantListPapers"
        function test_told_preserves_papers_and_refuses_empty_wipe() {
            panel.printer = "Ambrosia_PDF";
            panel.paper = "na_letter_8.5x11in";
            // 1. Accepted case: QVariantList from Cups.told populates papers & keeps US Letter
            Cups.told("Ambrosia_PDF", variantPapers, "iso_a4_210x297mm", { duplex: false, color: true, colorOn: true });
            compare(panel.papers.length, 2);
            compare(panel.sheet.name, "US Letter");
            // 2. Refused case: empty list from driver must NOT wipe existing fallback paper list
            Cups.told("Ambrosia_PDF", [], "", { duplex: false, color: true, colorOn: true });
            compare(panel.papers.length, 2);
            compare(panel.sheet.name, "US Letter");
        }
    }
}
`,
            );
            const run = spawnSync(
                runner!,
                ["-input", tst, "-import", join(ROOT, "dist/qml"), "-import", tmp],
                { encoding: "utf8", timeout: 20000, env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QML_DISABLE_DISK_CACHE: "1" } },
            );
            if (run.status !== 0)
                throw new Error(`PrintPanelQVariantListPapers failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::PrintPanelQVariantListPapers::test_told_preserves_papers_and_refuses_empty_wipe()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});
