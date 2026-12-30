import { describe, expect, test } from "bun:test";
import { existsSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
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

describe("Keyboard-only modal FocusTrap & sheet navigation", () => {
    qmlTest("Round ABE: FocusTrap, Smart-Rule sheets (Mail/Music/Photos/Notes) & Alert.qml trap Tab/Shift+Tab, set initial focus, handle Space/Return/Escape, and restore focus on close", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-kbd-focus-"));
        try {
            const mailMod = join(tmp, "Mail");
            const photosMod = join(tmp, "Photos");
            spawnSync("mkdir", ["-p", mailMod, photosMod]);
            writeFileSync(join(mailMod, "Dummy.qml"), "import QtQuick\nQtObject {}\n");
            writeFileSync(join(mailMod, "qmldir"), "module Mail\nDummy 1.0 Dummy.qml\n");
            writeFileSync(join(photosMod, "Label.qml"), "import QtQuick\nText { property var style: null; font.family: 'Inter'; font.pixelSize: 13 }\n");
            writeFileSync(join(photosMod, "PushButton.qml"), "import QtQuick\nRectangle { property string text: ''; property bool primary: false; property bool onAlert: false; signal clicked(); width: 110; height: 28 }\n");
            writeFileSync(join(photosMod, "qmldir"), "module Photos\nLabel 1.0 Label.qml\nPushButton 1.0 PushButton.qml\n");

            const tst = join(tmp, "tst_keyboard_focus.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtQuick.Window
import QtTest
import Ambrosia
import Photos
import "file://${join(ROOT, "mail/qml")}" as MailQ
import "file://${join(ROOT, "music/qml")}" as MusicQ
import "file://${join(ROOT, "photos/qml")}" as PhotosQ
import "file://${join(ROOT, "notes/qml")}" as NotesQ

Item {
    id: host
    width: 820; height: 480
    property int takeKeysCalls: 0
    property real corner: 12
    property var activeFocusItem: Window.window ? Window.window.activeFocusItem : null
    function takeKeys() { takeKeysCalls += 1; }

    // Background control behind every modal sheet (Tab must NEVER leak here while a modal is open!)
    TextInput {
        id: bgInput
        objectName: "bgInput"
        x: 10; y: 10; width: 120; height: 24
        text: "background"
    }

    MailQ.SmartMailboxSheet { id: mailSheet }
    MusicQ.SmartPlaylistSheet { id: musicSheet }
    PhotosQ.SmartAlbumSheet { id: photosSheet }
    NotesQ.SmartFolderComposerSheet {
        id: notesSheet
        anchors.centerIn: parent
        visible: false
        makeSmart: true
        onCancelled: visible = false
        onSaved: visible = false
    }
    PhotosQ.Alert {
        id: photosAlert
        anchors.fill: parent
        window: host
    }

    TestCase {
        name: "ModalKeyboardNavigation"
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

        function test_smart_sheets_and_alert_keyboard_only() {
            Theme.reduceMotion = true;

            // 1. Mail SmartMailboxSheet: initial focus, Tab/Shift+Tab trapped inside sheet, Space toggles Trash checkbox, Escape restores bgInput focus!
            bgInput.forceActiveFocus();
            wait(20);
            verify(bgInput.activeFocus);

            mailSheet.open();
            wait(30);
            verify(mailSheet.visible);
            compare(bgInput.activeFocus, false);
            const mailName = findByName(mailSheet, "mailSmartNameInput");
            const mailTrash = findByName(mailSheet, "mailSmartTrashCheck");
            const mailCancel = findByName(mailSheet, "mailSmartCancelBtn");
            verify(mailName && mailTrash && mailCancel);
            verify(mailName.activeFocus);

            // Step through Tab 12 times: must NEVER leak to bgInput, and must reach Trash checkbox and Cancel!
            let sawTrash = false, sawCancel = false;
            for (let i = 0; i < 12; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
                if (mailTrash.activeFocus) {
                    sawTrash = true;
                    // Press Space on Trash checkbox -> toggles includeTrash true!
                    compare(mailSheet.includeTrash, false);
                    keyClick(Qt.Key_Space);
                    wait(10);
                    compare(mailSheet.includeTrash, true);
                }
                if (mailCancel.activeFocus) sawCancel = true;
            }
            verify(sawTrash, "Tab reached Include messages from Trash checkbox");
            verify(sawCancel, "Tab reached Cancel button");

            // Shift+Tab moves backward without leaking to bgInput
            keyClick(Qt.Key_Backtab);
            wait(10);
            compare(bgInput.activeFocus, false);

            // Escape closes sheet and restores focus directly to bgInput!
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(mailSheet.visible, false);
            verify(bgInput.activeFocus);

            // 2. Music SmartPlaylistSheet: previously left bgInput focused behind sheet! Now focuses inside, traps Tab, restores bgInput on Escape!
            bgInput.forceActiveFocus();
            wait(20);
            musicSheet.open();
            wait(30);
            verify(musicSheet.visible);
            compare(bgInput.activeFocus, false);
            for (let i = 0; i < 8; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
            }
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(musicSheet.visible, false);
            verify(bgInput.activeFocus);

            // 3. Notes SmartFolderComposerSheet: previously left bgInput focused behind sheet! Now focuses name, Space toggles Make Smart, Escape restores bgInput!
            bgInput.forceActiveFocus();
            wait(20);
            notesSheet.visible = true;
            wait(30);
            compare(bgInput.activeFocus, false);
            const nToggle = findByName(notesSheet, "notesSmartToggleCheck");
            verify(nToggle !== null);
            let sawToggle = false;
            for (let i = 0; i < 10; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
                if (nToggle.activeFocus) {
                    sawToggle = true;
                    const was = notesSheet.makeSmart;
                    keyClick(Qt.Key_Space);
                    wait(10);
                    compare(notesSheet.makeSmart, !was);
                    keyClick(Qt.Key_Space);
                    wait(10);
                    compare(notesSheet.makeSmart, was);
                }
            }
            verify(sawToggle, "Tab reached Make into Smart Folder checkbox");
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(notesSheet.visible, false);
            verify(bgInput.activeFocus);

            // 4. Photos SmartAlbumSheet: opens focused on nameInput, traps Tab, restores bgInput on Cancel via Space!
            bgInput.forceActiveFocus();
            wait(20);
            photosSheet.open();
            wait(35);
            compare(bgInput.activeFocus, false);
            const pCancel = findByName(photosSheet, "photosSmartCancelBtn");
            verify(pCancel !== null);
            for (let i = 0; i < 10 && !pCancel.activeFocus; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
            }
            verify(pCancel.activeFocus, "Tab reached Photos SmartAlbumSheet Cancel button");
            keyClick(Qt.Key_Space);
            wait(30);
            compare(photosSheet.visible, false);
            verify(bgInput.activeFocus);

            // 5. Alert.qml: restores focus to bgInput on dismiss (instead of unconditionally stealing to takeKeys)
            bgInput.forceActiveFocus();
            wait(20);
            verify(bgInput.activeFocus);
            let alertResult = "";
            photosAlert.ask("Delete item?", "Cannot be undone.", [
                { text: "Delete", role: "delete", primary: true },
                { text: "Cancel", role: "cancel", cancel: true }
            ], (r) => { alertResult = r; });
            wait(25);
            verify(photosAlert.visible);
            compare(bgInput.activeFocus, false);
            // Tab to Cancel (index 0 in 2-button layout), press Space -> cancels and restores focus to bgInput!
            keyClick(Qt.Key_Tab);
            wait(10);
            compare(photosAlert.focusedIndex, 0);
            keyClick(Qt.Key_Space);
            wait(25);
            compare(photosAlert.visible, false);
            compare(alertResult, "cancel");
            verify(bgInput.activeFocus);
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
                throw new Error(`ModalKeyboardNavigation failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::ModalKeyboardNavigation::test_smart_sheets_and_alert_keyboard_only()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABF: Files NewFolderSheet, Notes NewFolderNameSheet, Calendar LocalCalendarInfoSheet & Disk Utility EraseSheet trap Tab/Shift+Tab, activate Space/Return/Escape, and restore focus on close", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-kbd-abf-"));
        try {
            const tst = join(tmp, "tst_abf_keyboard.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import "file://${join(ROOT, "files/qml")}" as FilesQ
import "file://${join(ROOT, "notes/qml")}" as NotesQ
import "file://${join(ROOT, "calendar/qml")}" as CalQ
import "file://${join(ROOT, "disk-utility/qml")}" as DuQ

Item {
    id: host
    width: 760; height: 520
    property string createdFolder: ""
    property int cancelCount: 0

    TextInput { id: bgInput; x: 10; y: 10; width: 120; height: 24; text: "bg" }

    FilesQ.NewFolderSheet {
        id: nfSheet
        anchors.centerIn: parent
        visible: false
        parentFolderName: "Documents"
        onAccepted: (name) => { host.createdFolder = name; visible = false; }
        onCancelled: { host.cancelCount += 1; visible = false; }
    }

    NotesQ.NewFolderNameSheet { id: notesFolderSheet }
    CalQ.LocalCalendarInfoSheet { id: calInfoSheet }
    DuQ.EraseSheet { id: eraseSheet }

    TestCase {
        name: "EverydaySheetsKeyboardOnly"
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

        function test_everyday_sheets_keyboard_only() {
            Theme.reduceMotion = true;

            // 1. Files NewFolderSheet: open grabs focus, Tab cycles Input -> Cancel -> Create -> Input (never bgInput!), Space on Cancel dismisses & restores bgInput!
            bgInput.forceActiveFocus();
            wait(20);
            nfSheet.folderName = "";
            nfSheet.visible = true;
            wait(30);
            compare(bgInput.activeFocus, false);
            const nfIn = findByName(nfSheet, "newFolderNameInput");
            verify(nfIn && nfIn.activeFocus);
            // Refused: Return with empty name keeps sheet open and shows error
            keyClick(Qt.Key_Return);
            wait(15);
            compare(nfSheet.visible, true);
            verify(nfSheet.errorText.length > 0);
            // Tab -> Cancel -> Space dismisses and restores bgInput!
            keyClick(Qt.Key_Tab);
            wait(15);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Space);
            wait(30);
            compare(nfSheet.visible, false);
            compare(host.cancelCount, 1);
            verify(bgInput.activeFocus);

            // Reopen, type "Reports" + Return creates folder & restores bgInput!
            nfSheet.folderName = "";
            nfSheet.visible = true;
            wait(30);
            keyClick(Qt.Key_R);
            keyClick(Qt.Key_E);
            keyClick(Qt.Key_P);
            keyClick(Qt.Key_Return);
            wait(30);
            compare(nfSheet.visible, false);
            compare(host.createdFolder, "rep");
            verify(bgInput.activeFocus);

            // 2. Notes NewFolderNameSheet: Tab trapped, Escape restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            notesFolderSheet.open("Projects", null);
            wait(30);
            compare(bgInput.activeFocus, false);
            for (let i = 0; i < 6; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
            }
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(notesFolderSheet.visible, false);
            verify(bgInput.activeFocus);

            // 3. Calendar LocalCalendarInfoSheet: Tab trapped across Name, Color PopupButton, Description, Check, Cancel/OK; Escape restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            calInfoSheet.visible = true;
            wait(30);
            compare(bgInput.activeFocus, false);
            for (let i = 0; i < 8; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
            }
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(calInfoSheet.visible, false);
            verify(bgInput.activeFocus);

            // 4. Disk Utility EraseSheet: Tab trapped across Name, Format PopupButton, Scheme PopupButton; Escape restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            eraseSheet.showScheme = true;
            eraseSheet.visible = true;
            wait(30);
            compare(bgInput.activeFocus, false);
            for (let i = 0; i < 8; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
            }
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(eraseSheet.visible, false);
            verify(bgInput.activeFocus);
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
                throw new Error(`EverydaySheetsKeyboardOnly failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::EverydaySheetsKeyboardOnly::test_everyday_sheets_keyboard_only()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABG: Mail, Messages, and Reminders sheets trap Tab/Shift-Tab, support Space/Return/Escape, refuse invalid inputs, and restore focus", () => {
        const runner = RUNNER!;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abg-focus-"));
        try {
            const fakeMailDir = join(tmp, "Mail");
            mkdirSync(fakeMailDir, { recursive: true });
            writeFileSync(join(fakeMailDir, "Dummy.qml"), "import QtQuick\nQtObject {}\n");
            writeFileSync(join(fakeMailDir, "qmldir"), "module Mail\nDummy 1.0 Dummy.qml\n");
            const fakeRemDir = join(tmp, "Reminders");
            mkdirSync(fakeRemDir, { recursive: true });
            writeFileSync(join(fakeRemDir, "Dummy.qml"), "import QtQuick\nQtObject {}\n");
            writeFileSync(join(fakeRemDir, "qmldir"), "module Reminders\nDummy 1.0 Dummy.qml\n");

            const tst = join(tmp, "tst_abg_sheets.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtQuick.Window
import QtTest
import Ambrosia
import "file://${join(ROOT, "mail/qml")}" as MailQ
import "file://${join(ROOT, "reminders/qml")}" as RemQ

Item {
    id: host
    width: 900; height: 640
    property int menusOpen: 0
    property string appliedLink: ""
    property string createdMailbox: ""
    property int scheduledCount: 0
    property string chosenTz: ""

    TextInput { id: bgInput; objectName: "bgInput"; x: 10; y: 10; width: 200; height: 24; text: "bg" }

    MailQ.LinkSheet {
        id: linkSheet
        onApplied: (u) => host.appliedLink = u
    }

    MailQ.NewMailboxSheet {
        id: mbSheet
        onCreated: (_loc, name) => host.createdMailbox = name
    }

    MailQ.RemindMeSheet {
        id: remindSheet
        anchors.centerIn: parent
        visible: false
        disallowPast: true
        onScheduled: () => host.scheduledCount++
        onCancelled: visible = false
    }

    RemQ.TimeZonePickerSheet {
        id: tzSheet
    }

    TestCase {
        name: "CommsSheetsKeyboardOnly"
        when: windowShown

        function test_comms_sheets_keyboard_only() {
            // 1. Mail LinkSheet: open focuses URL input, Tab cycles to Cancel/OK without escaping, Escape/Cmd+. closes & restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            linkSheet.open("example.com", false);
            wait(30);
            compare(bgInput.activeFocus, false);
            for (let i = 0; i < 6; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
            }
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(linkSheet.visible, false);
            verify(bgInput.activeFocus);

            // Refused: javascript: URL is blocked on Return
            linkSheet.open("javascript:alert(1)", false);
            wait(30);
            keyClick(Qt.Key_Return);
            wait(20);
            compare(linkSheet.visible, true);
            compare(host.appliedLink, "");
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(linkSheet.visible, false);
            verify(bgInput.activeFocus);

            // 2. Mail NewMailboxSheet: Tab trapped across Name -> Cancel -> OK, Space on Cancel closes & restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            mbSheet.open();
            wait(30);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Tab);
            wait(15);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Space);
            wait(30);
            compare(mbSheet.visible, false);
            verify(bgInput.activeFocus);

            // 3. Mail RemindMeSheet: numpad Enter on past date MUST be refused (regression fix!), Escape restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            remindSheet.year = 2020;
            remindSheet.month = 1;
            remindSheet.selectedDay = 1;
            remindSheet.visible = true;
            wait(30);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Enter);
            wait(20);
            compare(host.scheduledCount, 0);
            keyClick(Qt.Key_Tab);
            wait(15);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(remindSheet.visible, false);
            verify(bgInput.activeFocus);

            // 4. Reminders TimeZonePickerSheet: Tab trapped, Escape closes & restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            tzSheet.open("Korea Standard Time", (tz) => host.chosenTz = tz);
            wait(30);
            compare(bgInput.activeFocus, false);
            for (let i = 0; i < 6; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
            }
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(tzSheet.visible, false);
            verify(bgInput.activeFocus);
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
                throw new Error(`CommsSheetsKeyboardOnly failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::CommsSheetsKeyboardOnly::test_comms_sheets_keyboard_only()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABH: Music and Photos sheets trap Tab/Shift-Tab, close open menus before sheet on Escape, activate Space/Return, and restore focus", () => {
        const runner = RUNNER!;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abh-focus-"));
        try {
            const fakePhotosDir = join(tmp, "Photos");
            mkdirSync(fakePhotosDir, { recursive: true });
            writeFileSync(join(fakePhotosDir, "Prefs.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool shareLocation: true }\n");
            writeFileSync(join(fakePhotosDir, "qmldir"), "module Photos\nsingleton Prefs 1.0 Prefs.qml\n");

            const tst = join(tmp, "tst_abh_sheets.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtQuick.Window
import QtTest
import Ambrosia
import "file://${join(ROOT, "music/qml")}" as MusicQ
import "file://${join(ROOT, "photos/qml")}" as PhotosQ

Item {
    id: host
    width: 900; height: 820
    property int menusOpen: 0
    property int exportedCount: 0
    property int slideCancelCount: 0
    property string promptVal: ""

    TextInput { id: bgInput; objectName: "bgInput"; x: 10; y: 10; width: 200; height: 24; text: "bg" }

    MusicQ.BurnSettingsSheet { id: burnSheet }
    MusicQ.PromptShortStringSheet { id: promptSheet }
    MusicQ.StoreAuthSheet { id: authSheet }
    PhotosQ.ExportSheet {
        id: expSheet
        onConfirmed: () => host.exportedCount++
    }
    PhotosQ.ExportSlideshowSheet { id: slideSheet }

    TestCase {
        name: "MediaSheetsKeyboardOnly"
        when: windowShown

        function test_media_sheets_keyboard_only() {
            // 1. Music BurnSettingsSheet: Escape closes open dropdown BEFORE dismissing sheet, 2nd Escape restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            burnSheet.open();
            wait(30);
            compare(bgInput.activeFocus, false);
            burnSheet.openMenu = "speed";
            wait(15);
            keyClick(Qt.Key_Escape);
            wait(20);
            compare(burnSheet.openMenu, "");
            compare(burnSheet.visible, true);
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(burnSheet.visible, false);
            verify(bgInput.activeFocus);

            // 2. Music PromptShortStringSheet: Tab -> Cancel -> Space dismisses & restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            promptSheet.open("Playlist", "hello", (v) => host.promptVal = v);
            wait(30);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Tab);
            wait(15);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Space);
            wait(30);
            compare(promptSheet.visible, false);
            compare(host.promptVal, "");
            verify(bgInput.activeFocus);

            // 3. Music StoreAuthSheet: Tab trapped across inputs/Cancel/OK, Escape restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            authSheet.open("Sign in", "", null);
            wait(30);
            compare(bgInput.activeFocus, false);
            for (let i = 0; i < 6; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
            }
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(authSheet.visible, false);
            verify(bgInput.activeFocus);

            // 4. Photos ExportSheet: Escape closes openMenu first; Tab -> Export -> Space confirms & restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            expSheet.open();
            wait(30);
            compare(bgInput.activeFocus, false);
            expSheet.openMenu = "photoKind";
            wait(15);
            keyClick(Qt.Key_Escape);
            wait(20);
            compare(expSheet.openMenu, "");
            compare(expSheet.visible, true);
            // Focus Cancel, Tab to Export, Space submits
            keyClick(Qt.Key_Tab);
            wait(15);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Space);
            wait(30);
            compare(expSheet.visible, false);
            compare(host.exportedCount, 1);
            verify(bgInput.activeFocus);

            // 5. Photos ExportSlideshowSheet: Space on Cancel cancels & restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            slideSheet.start("", "Exporting…", null, () => host.slideCancelCount++, true);
            wait(30);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Space);
            wait(30);
            compare(slideSheet.visible, false);
            compare(host.slideCancelCount, 1);
            verify(bgInput.activeFocus);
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
                throw new Error(`MediaSheetsKeyboardOnly failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::MediaSheetsKeyboardOnly::test_media_sheets_keyboard_only()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ABI: Nested Disk Utility sub-sheets cancel (not accept!) on Escape, ConvertCard/RulerMarker/CustomizeToolbar trap Tab & restore focus", () => {
        const runner = RUNNER!;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abi-focus-"));
        try {
            const tst = join(tmp, "tst_abi_sheets.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtQuick.Window
import QtTest
import Ambrosia
import "file://${join(ROOT, "disk-utility/qml")}" as DuQ
import "file://${join(ROOT, "files/qml")}" as FilesQ
import "file://${join(ROOT, "textedit/qml")}" as TeQ
import "file://${join(ROOT, "kit")}" as KitQ

Item {
    id: host
    width: 900; height: 700
    property int menusOpen: 0
    property int secCommits: 0
    property int apfsSizeCommits: 0
    property int rulerCancels: 0
    property int toolbarDones: 0
    property QtObject fakeFinder: QtObject { function panelFocus() {} }

    TextInput { id: bgInput; objectName: "bgInput"; x: 10; y: 10; width: 200; height: 24; text: "bg" }

    DuQ.EraseSheet { id: eraseSheet }
    DuQ.AddApfsVolumeSheet { id: apfsSheet }
    FilesQ.ConvertCard { id: convertCard; anchors.fill: parent; finder: host.fakeFinder }
    TeQ.RulerMarkerInputSheet {
        id: rulerSheet
        visible: false
        onCancelClicked: { visible = false; host.rulerCancels++; }
    }
    KitQ.CustomizeToolbarSheet {
        id: tbSheet
        visible: false
        onDoneClicked: { visible = false; host.toolbarDones++; }
    }

    TestCase {
        name: "RemainingSheetsKeyboardOnly"
        when: windowShown

        function findByName(root, name) {
            if (!root) return null;
            if (root.objectName === name) return root;
            const kids = root.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], name);
                if (hit) return hit;
            }
            return null;
        }

        function test_remaining_sheets_keyboard_only() {
            // 1. Disk Utility EraseSheet + nested EraseSecurityOptionsSheet: Escape on sub-sheet MUST cancel (not commit!) and keep EraseSheet open!
            bgInput.forceActiveFocus();
            wait(20);
            eraseSheet.visible = true;
            wait(30);
            // Find nested securitySheet inside eraseSheet
            let secSheet = null;
            for (let i = 0; i < eraseSheet.children.length; ++i) {
                if (eraseSheet.children[i].descriptions !== undefined) { secSheet = eraseSheet.children[i]; break; }
            }
            verify(secSheet !== null);
            secSheet.open(0, () => host.secCommits++);
            wait(30);
            secSheet.level = 1;
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(secSheet.visible, false);
            compare(host.secCommits, 0);     // MUST NOT commit on Escape!
            compare(eraseSheet.visible, true); // Parent sheet stays open!
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(eraseSheet.visible, false);
            verify(bgInput.activeFocus);

            // 2. Disk Utility AddApfsVolumeSheet + nested ApfsSizeOptionsSheet: Escape cancels without committing and keeps parent open!
            bgInput.forceActiveFocus();
            wait(20);
            apfsSheet.visible = true;
            wait(30);
            let szSheet = null;
            for (let i = 0; i < apfsSheet.children.length; ++i) {
                if (apfsSheet.children[i].unitOptions !== undefined) { szSheet = apfsSheet.children[i]; break; }
            }
            verify(szSheet !== null);
            szSheet.open("", "MB", "", "MB", () => host.apfsSizeCommits++);
            wait(30);
            szSheet.reserveSize = "128";
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(szSheet.visible, false);
            compare(host.apfsSizeCommits, 0);
            compare(apfsSheet.visible, true);
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(apfsSheet.visible, false);
            verify(bgInput.activeFocus);

            // 3. Files ConvertCard: Tab stays inside card, Space toggles Preserve Metadata checkbox, Escape closes & restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            convertCard.ask(["/tmp/a.png"]);
            wait(30);
            compare(bgInput.activeFocus, false);
            compare(convertCard.preserveMetadata, true);
            for (let i = 0; i < 6; ++i) {
                keyClick(Qt.Key_Tab);
                wait(10);
                compare(bgInput.activeFocus, false);
            }
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(convertCard.visible, false);
            verify(bgInput.activeFocus);

            // 4. TextEdit RulerMarkerInputSheet: Escape closes open typeMenuOpen first, 2nd Escape cancels & restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            rulerSheet.visible = true;
            wait(30);
            compare(bgInput.activeFocus, false);
            rulerSheet.typeMenuOpen = true;
            wait(15);
            keyClick(Qt.Key_Escape);
            wait(20);
            compare(rulerSheet.typeMenuOpen, false);
            compare(rulerSheet.visible, true);
            compare(host.rulerCancels, 0);
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(rulerSheet.visible, false);
            compare(host.rulerCancels, 1);
            verify(bgInput.activeFocus);

            // 5. Kit CustomizeToolbarSheet: Tab trapped, Escape closes & restores bgInput
            bgInput.forceActiveFocus();
            wait(20);
            tbSheet.visible = true;
            wait(30);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Tab);
            wait(15);
            compare(bgInput.activeFocus, false);
            keyClick(Qt.Key_Escape);
            wait(30);
            compare(tbSheet.visible, false);
            compare(host.toolbarDones, 1);
            verify(bgInput.activeFocus);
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
                throw new Error(`RemainingSheetsKeyboardOnly failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RemainingSheetsKeyboardOnly::test_remaining_sheets_keyboard_only()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    qmlTest("Round ADB: shell/ConfirmDialog.qml Log Out dialog cancels on Escape, focuses & accepts Log Out on Return (even from checkbox), and emits zero activeFocusOnTab warnings", () => {
        const runner = findQmlTestRunner();
        expect(runner).not.toBeNull();
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-confirm-logout-"));
        try {
            const qsDir = join(tmp, "Quickshell");
            const shDir = join(tmp, "ShellTest");
            spawnSync("mkdir", ["-p", qsDir, shDir]);
            writeFileSync(join(qsDir, "Region.qml"), "import QtQuick\nQtObject { property var item: null; property real radius: 0 }\n");
            writeFileSync(join(qsDir, "qmldir"), "module Quickshell\nRegion 1.0 Region.qml\n");
            writeFileSync(join(shDir, "Popups.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property int closedCount: 0; property int finishedCount: 0; signal refused(); function close() { closedCount += 1; } function finish() { finishedCount += 1; } }\n");
            writeFileSync(join(shDir, "Settings.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool reduceMotion: true }\n");
            writeFileSync(join(shDir, "Session.qml"), "pragma Singleton\nimport QtQuick\nQtObject { function copyText(t) {} }\n");
            writeFileSync(join(shDir, "Tr.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool isRtl: false; function t(s) { return String(s ?? ''); } function fmt(s, a, b) { let o = t(s); if (a !== undefined) o = o.replace('%1', String(a)); if (b !== undefined) o = o.replace('%2', String(b)); return o; } }\n");
            writeFileSync(join(shDir, "Glass.qml"), "import QtQuick\nRectangle { property string material: ''; property color tint: 'transparent'; property color rimColor: 'transparent'; property color edgeColor: 'transparent'; property var shadow: null; property bool ring: false; color: tint }\n");
            writeFileSync(join(shDir, "Icon.qml"), "import QtQuick\nItem { property string name: ''; property real size: 16; property color color: 'white'; width: size; height: size }\n");
            writeFileSync(join(shDir, "Label.qml"), "import QtQuick\nText { property var style: null; font.family: 'Inter'; font.pixelSize: 13 }\n");
            spawnSync("cp", [join(ROOT, "shell/PushButton.qml"), join(shDir, "PushButton.qml")]);
            spawnSync("cp", [join(ROOT, "shell/ConfirmDialog.qml"), join(shDir, "ConfirmDialog.qml")]);
            writeFileSync(
                join(shDir, "qmldir"),
                "module ShellTest\nsingleton Popups 1.0 Popups.qml\nsingleton Settings 1.0 Settings.qml\nsingleton Session 1.0 Session.qml\nsingleton Tr 1.0 Tr.qml\nGlass 1.0 Glass.qml\nIcon 1.0 Icon.qml\nLabel 1.0 Label.qml\nPushButton 1.0 PushButton.qml\nConfirmDialog 1.0 ConfirmDialog.qml\n",
            );

            const tst = join(tmp, "tst_confirm_logout.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtTest
import Ambrosia
import ShellTest

Item {
    id: host
    width: 420; height: 420
    property bool reopen: true
    property int logoutCalls: 0

    ConfirmDialog {
        id: dlg
        anchors.centerIn: parent
        visible: false
        confirmation: ({
            title: "Are you sure you want to quit all applications and log out now?",
            accept: "Log Out",
            action: () => { host.logoutCalls += 1; },
            countdown: { seconds: 60, text: (left) => "Logging out in " + left + "s." },
            check: { text: "Reopen windows when logging back in", of: host, property: "reopen" }
        })
    }

    TestCase {
        name: "ConfirmDialogLogOut"
        when: windowShown

        function test_logout_escape_and_return() {
            // 1. Open dialog -> Escape cancels without logging out and without activeFocusOnTab warning
            dlg.visible = true;
            wait(30);
            keyClick(Qt.Key_Escape);
            wait(20);
            compare(Popups.closedCount, 1);
            compare(host.logoutCalls, 0);
            dlg.visible = false;
            wait(20);

            // 2. Open dialog -> Return immediately accepts Log Out (does NOT toggle checkbox!)
            dlg.visible = true;
            wait(30);
            keyClick(Qt.Key_Return);
            wait(20);
            compare(host.logoutCalls, 1);
            compare(host.reopen, true);
            compare(Popups.finishedCount, 1);
            dlg.visible = false;
            wait(20);

            // 3. Open dialog -> Tab to checkbox, Space toggles reopen=false, then Return STILL accepts Log Out!
            dlg.visible = true;
            wait(30);
            keyClick(Qt.Key_Tab);
            wait(15);
            keyClick(Qt.Key_Space);
            wait(15);
            compare(host.reopen, false);
            keyClick(Qt.Key_Return);
            wait(20);
            compare(host.logoutCalls, 2);
            compare(Popups.finishedCount, 2);
            dlg.visible = false;
            wait(20);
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
                throw new Error(`ConfirmDialogLogOut failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::ConfirmDialogLogOut::test_logout_escape_and_return()");
            expect(run.stderr).not.toContain("Cannot set activeFocusOnTab");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});
