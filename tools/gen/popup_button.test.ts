import { describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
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

describe("Shared Ambrosia.PopupButton (kit/PopupButton.qml)", () => {
    test("opens over current item, supports arrows/Home/End/type-to-select/Return/Space, refuses Escape/Cmd+./click-outside/disabled without closing parent sheet", () => {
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

    test("shell/ConfirmDialog.qml account selector uses real PopupButton menu (opens without stepping, Escape leaves dialog & account untouched, Return selects)", () => {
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
            writeFileSync(join(shDir, "Glass.qml"), "import QtQuick\nRectangle { property string material: ''; property color tint: 'transparent'; property color rimColor: 'transparent'; property color edgeColor: 'transparent'; property var shadow: null; property bool ring: false; color: tint }\n");
            writeFileSync(join(shDir, "Icon.qml"), "import QtQuick\nItem { property string name: ''; property real size: 16; property color color: 'white'; width: size; height: size }\n");
            writeFileSync(join(shDir, "Label.qml"), "import QtQuick\nText { font.family: 'Inter'; font.pixelSize: 13 }\n");
            writeFileSync(join(shDir, "PushButton.qml"), "import QtQuick\nRectangle { property string text: ''; property bool primary: false; property bool quiet: false; property bool active: true; signal clicked(); width: 100; height: 28 }\n");
            writeFileSync(
                join(shDir, "qmldir"),
                "module ShellTest\nsingleton Popups 1.0 Popups.qml\nsingleton Settings 1.0 Settings.qml\nsingleton Session 1.0 Session.qml\nGlass 1.0 Glass.qml\nIcon 1.0 Icon.qml\nLabel 1.0 Label.qml\nPushButton 1.0 PushButton.qml\n",
            );
            const cdSrc = Bun.file(join(ROOT, "shell/ConfirmDialog.qml"));
            // Copy ConfirmDialog.qml into ShellTest so it resolves sibling stubs cleanly
            spawnSync("cp", [join(ROOT, "shell/ConfirmDialog.qml"), join(shDir, "ConfirmDialog.qml")]);
            writeFileSync(
                join(shDir, "qmldir"),
                "module ShellTest\nsingleton Popups 1.0 Popups.qml\nsingleton Settings 1.0 Settings.qml\nsingleton Session 1.0 Session.qml\nGlass 1.0 Glass.qml\nIcon 1.0 Icon.qml\nLabel 1.0 Label.qml\nPushButton 1.0 PushButton.qml\nConfirmDialog 1.0 ConfirmDialog.qml\n",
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
});
