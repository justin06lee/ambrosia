import { describe, expect, test } from "bun:test";
import { existsSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";
import { buildAppModule, QML_FIND_HELPER, runQmlWindowTest } from "./window_harness";

const ROOT = resolve(import.meta.dir, "../..");
const RUNNER = existsSync("/opt/homebrew/bin/qmltestrunner")
    ? "/opt/homebrew/bin/qmltestrunner"
    : existsSync("/usr/bin/qmltestrunner")
        ? "/usr/bin/qmltestrunner"
        : "";

describe("Undo/Redo naming & LIFO order + Session Restore across quit/reopen (Real-Usage Queue #4)", () => {
    test.skipIf(!RUNNER)(
        "Round ABW: Calendar CalendarWindow.qml + MenuBar.qml name every Undo/Redo action in LIFO order and clear stale Redo on new mutation",
        () => {
            const mod = buildAppModule(ROOT, "calendar", "Calendar", [
                {
                    name: "App",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property bool offscreen: true
    property bool hour24: false
    property bool dayFirst: false
    property bool speaking: false
    property int weekStarts: 0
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
    signal newEventRequested()
    signal dayAsked(string day)
    signal filesGiven(var files)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function copy(t) {}
    function speak(t) { return false; }
    function stopSpeaking() {}
    function takeFiles() { return []; }
    function takeNewEvent() { return false; }
    function askedDay() { return "2026-12-15"; }
    function askedView() { return "month"; }
    function reminderFiles() { return []; }
    function writeReminders(id, t) { return true; }
    function openUrl(u) {}
    function reveal(p) {}
    function shareText(t, s, b) {}
    function makePrintPdf() { return false; }
    function chooseImportFiles() {}
    function exportIcs() { return true; }
    function zoneHere() { return "UTC"; }
    function zoneOffset() { return 0; }
    function timeZones() { return ["UTC"]; }
    function birthdays() { return []; }
    function contactVcards() { return []; }
    function notify() {}
    function clearNotifications() {}
}`,
                },
                {
                    name: "Store",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property string root: "/tmp/calendars"
    property var diskMap: ({})
    signal changed()
    signal remindersChanged()
    function read() {
        const base = [{
            id: "work-1", stamp: 1700000000000,
            text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nX-APPLE-CALENDAR-COLOR:#007AFF\\r\\nX-AMBROSIA-ORDER:0\\r\\nEND:VCALENDAR\\r\\n"
        }];
        return base.map(c => diskMap[c.id] !== undefined ? ({ id: c.id, stamp: Date.now(), text: diskMap[c.id] }) : c);
    }
    function readReminders() { return []; }
    function write(id, text) {
        const next = Object.assign({}, diskMap);
        next[id] = text;
        diskMap = next;
        return true;
    }
    function remove(id) { return true; }
    function saveReminder() { return true; }
}`,
                },
            ]);
            try {
                const run = runQmlWindowTest(
                    ROOT,
                    mod.rootTmpDir,
                    "tst_calendar_undo.qml",
                    `import QtQuick
import QtTest
import Ambrosia
import Calendar

Item {
    width: 960; height: 680
    ${QML_FIND_HELPER}

    CalendarWindow {
        id: calWin
        visible: true

        TestCase {
            name: "CalendarNamedUndoRedo"
            when: windowShown

            function test_calendar_named_undo_redo_lifo_and_clear_redo() {
                wait(60);
                // Empty stack -> no label, undo/redo no-op
                compare(calWin.undone.length, 0);
                compare(calWin.undoLabel, "");
                compare(calWin.redoLabel, "");

                // 1. New Event -> "New Event"
                calWin.newEvent("2026-12-15", "10:00", 60);
                wait(30);
                compare(calWin.undoLabel, "New Event");
                compare(calWin.calendarOf("work-1").events.length, 1);
                const k1 = calWin.chosen;

                // 2. Move Event -> "Move Event"
                calWin.moveBy(k1, 2, 0);
                wait(20);
                compare(calWin.undoLabel, "Move Event");
                compare(calWin.calendarOf("work-1").events[0].start.date, "2026-12-17");

                // 3. Duplicate Event -> "Duplicate Event"
                calWin.duplicateBy(calWin.chosen, 1, 0);
                wait(20);
                compare(calWin.undoLabel, "Duplicate Event");
                compare(calWin.calendarOf("work-1").events.length, 2);

                // LIFO Undo: Duplicate Event -> Move Event -> New Event
                calWin.undo();
                compare(calWin.calendarOf("work-1").events.length, 1);
                compare(calWin.redoLabel, "Duplicate Event");
                compare(calWin.undoLabel, "Move Event");

                calWin.undo();
                compare(calWin.calendarOf("work-1").events[0].start.date, "2026-12-15");
                compare(calWin.redoLabel, "Move Event");
                compare(calWin.undoLabel, "New Event");

                // Redo restores Move Event
                calWin.redo();
                compare(calWin.calendarOf("work-1").events[0].start.date, "2026-12-17");
                compare(calWin.undoLabel, "Move Event");
                compare(calWin.redoLabel, "Duplicate Event");

                // New mutation (Delete Event) clears stale Redo stack!
                calWin.choose(calWin.events[0].key);
                calWin.deleteChosen();
                wait(20);
                compare(calWin.undoLabel, "Delete Event");
                compare(calWin.redone.length, 0, "new mutation clears Redo stack");
                compare(calWin.redoLabel, "");
                compare(calWin.calendarOf("work-1").events.length, 0);

                // Undo Delete Event brings it back
                calWin.undo();
                compare(calWin.calendarOf("work-1").events.length, 1);
                compare(calWin.redoLabel, "Delete Event");
            }
        }
    }
}
`,
                );
                if (run.status !== 0)
                    throw new Error(`Calendar Undo test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("PASS   : qmltestrunner::CalendarNamedUndoRedo::test_calendar_named_undo_redo_lifo_and_clear_redo()");
            } finally {
                rmSync(mod.rootTmpDir, { recursive: true, force: true });
            }
        },
        30000,
    );

    test.skipIf(!RUNNER)(
        "Round ABW: Reminders RemindersWindow.qml + MenuBar.qml name every Undo/Redo action in LIFO order and clear stale Redo on new mutation",
        () => {
            const mod = buildAppModule(ROOT, "reminders", "Reminders", [
                {
                    name: "App",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property bool offscreen: true
    property bool hour24: false
    property bool dayFirst: false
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
    signal newReminderRequested()
    signal filesGiven(var files)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function copy(t) {}
    function speak(t) { return false; }
    function stopSpeaking() {}
    function takeFiles() { return []; }
    function takeNewReminder() { return false; }
    function openUrl(u) {}
    function reveal(p) {}
    function shareText(t, s, b) {}
    function makePrintPdf() { return false; }
    function chooseImportFiles() {}
    function exportIcs() { return true; }
    function timeZones() { return ["UTC"]; }
    function systemTimeZone() { return "UTC"; }
    function shortDate(d) { return String(d || ""); }
}`,
                },
                {
                    name: "Store",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property string root: "/tmp/reminders"
    property var diskMap: ({})
    signal changed()
    function read() {
        const base = [{
            id: "reminders",
            stamp: 1700000000000,
            text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Reminders\\r\\nBEGIN:VTODO\\r\\nUID:r1\\r\\nSUMMARY:Buy milk\\r\\nEND:VTODO\\r\\nEND:VCALENDAR\\r\\n"
        }, {
            id: "work",
            stamp: 1700000000000,
            text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nEND:VCALENDAR\\r\\n"
        }];
        return base.map(l => diskMap[l.id] !== undefined ? ({ id: l.id, stamp: Date.now(), text: diskMap[l.id] }) : l);
    }
    function write(id, text) {
        const next = Object.assign({}, diskMap);
        next[id] = text;
        diskMap = next;
        return true;
    }
    function remove(id) { return true; }
    function readTemplates() { return []; }
    function writeTemplate() { return true; }
    function removeTemplate() { return true; }
}`,
                },
            ]);
            try {
                const run = runQmlWindowTest(
                    ROOT,
                    mod.rootTmpDir,
                    "tst_reminders_undo.qml",
                    `import QtQuick
import QtTest
import Ambrosia
import Reminders

Item {
    width: 960; height: 680
    ${QML_FIND_HELPER}

    RemindersWindow {
        id: remWin
        visible: true

        TestCase {
            name: "RemindersNamedUndoRedo"
            when: windowShown

            function test_reminders_named_undo_redo_lifo_and_clear_redo() {
                wait(60);
                remWin.show("list:reminders");
                wait(30);
                compare(remWin.undoLabel, "");
                compare(remWin.redoLabel, "");

                const key = "reminders/r1";
                // 1. Flag Reminder
                remWin.toggleFlag(key);
                compare(remWin.undoLabel, "Flag Reminder");
                verify(remWin.find(key).reminder.flagged);

                // 2. Complete Reminder
                remWin.toggleDone(key);
                compare(remWin.undoLabel, "Complete Reminder");
                verify(remWin.find(key).reminder.completed > 0);

                // 3. Move Reminder to Work
                remWin.moveTo(key, "work");
                compare(remWin.undoLabel, "Move Reminder");
                verify(remWin.find("work/r1") !== null);

                // LIFO Undo: Move Reminder -> Complete Reminder -> Flag Reminder
                remWin.undo();
                compare(remWin.redoLabel, "Move Reminder");
                compare(remWin.undoLabel, "Complete Reminder");
                verify(remWin.find(key) !== null);

                remWin.undo();
                compare(remWin.redoLabel, "Complete Reminder");
                compare(remWin.undoLabel, "Flag Reminder");
                compare(remWin.find(key).reminder.completed, 0);

                // New mutation (Change Priority) clears Redo stack
                remWin.setPriority(key, "high");
                compare(remWin.undoLabel, "Change Priority");
                compare(remWin.redone.length, 0, "new mutation clears Redo stack");
                compare(remWin.redoLabel, "");

                // Redo after Undo restores Change Priority
                remWin.undo();
                compare(remWin.redoLabel, "Change Priority");
                remWin.redo();
                compare(remWin.undoLabel, "Change Priority");
                compare(remWin.find(key).reminder.priority, 1);
            }
        }
    }
}
`,
                );
                if (run.status !== 0)
                    throw new Error(`Reminders Undo test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("PASS   : qmltestrunner::RemindersNamedUndoRedo::test_reminders_named_undo_redo_lifo_and_clear_redo()");
            } finally {
                rmSync(mod.rootTmpDir, { recursive: true, force: true });
            }
        },
        30000,
    );

    test.skipIf(!RUNNER)(
        "Round ABW: Preview ImageView.qml + MenuBar.qml name every Undo/Redo action (Rotate, Flip, Add/Delete Markup) in LIFO order and clear stale Redo",
        () => {
            const mod = buildAppModule(ROOT, "preview-app", "Preview", [
                {
                    name: "App",
                    singleton: true,
                    source: `import QtQuick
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
    property bool showWindowTitleIcons: true
    property bool canMarkup: true
    property var files: []
    property var recents: []
    property string find: ""
    property real zoom: 0
    property string sidebar: ""
    property bool markup: false
    property string settings: ""
    property int revision: 0
    property bool clipboardHasImage: false
    property bool speaking: false
    property int undoCalls: 0
    property int redoCalls: 0
    signal openRequested(var files)
    signal openMarkupRequested(var files)
    signal chooseCancelled()
    function takeKept() { return []; }
    function revert() { return true; }
    function fileStamp(p) { return "st:" + p; }
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function canonicalUrl(p) { return String(p || ""); }
    function isPdf(p) { return String(p).toLowerCase().endsWith(".pdf"); }
    function name(p) { return String(p).split("/").pop(); }
    function nameOf(p) { return String(p).split("/").pop(); }
    function shownAs(p) { return p; }
    function imageSize(p) { return Qt.size(800, 600); }
    function imageDpi(p) { return 72; }
    function fileSize(p) { return 12000; }
    function edited(p) { return false; }
    function flip(p, q, side) { return true; }
    function crop() { return true; }
    function resize() { return true; }
    function draw() { return true; }
    function adjustColor() { return true; }
    function save() { return true; }
    function undo(p) { undoCalls += 1; }
    function redo(p) { redoCalls += 1; }
    function info() { return []; }
    function moreInfo() { return []; }
    function colorProfile() { return "sRGB"; }
    function colorHistogram() { return ({}); }
    function relocate() { return ""; }
    function renameFile() { return true; }
    function copy() {}
    function copyText() {}
    function chooseFiles() {}
    function noteRecent() {}
    function clearRecents() {}
    function frameFor() { return ""; }
    function leaving() { return false; }
    function keep() {}
    function exportFormats() { return ["PDF", "PNG"]; }
    function hasAlpha() { return false; }
    function openDialog() { return []; }
    function saveDialog() { return ""; }
    function reveal() {}
    function revealInFiles() {}
    function share() {}
    function shareFile() {}
    function exportPdf() { return true; }
    function exportImage() { return true; }
    function alert() {}
    function openPath() {}
    function moveToTrash() { return true; }
    function speak() { return false; }
    function stopSpeaking() {}
    function makePrintPdf() { return false; }
    function isLocked() { return false; }
    function setLocked() { return true; }
    function tagsOf() { return []; }
    function applyTags() { return true; }
}`,
                },
                {
                    name: "Places",
                    singleton: true,
                    source: `import QtQuick\nQtObject { property var recent: []; property var tags: []; function tagsOf() { return []; } function applyTags() { return true; } function isLocked() { return false; } function setLocked() { return true; } }`,
                },
                {
                    name: "Document",
                    source: `import QtQuick\nQtObject { property url source: ""; property int pageCount: 0; property int status: 0; property string title: ""; property string error: ""; property bool encrypted: false; property var outline: []; property var bookmarks: []; property var matches: []; property bool searching: false; function pageSize() { return Qt.size(612, 792); } function search() {} function stopSearch() {} function selectText() { return ""; } }`,
                },
            ]);
            try {
                const run = runQmlWindowTest(
                    ROOT,
                    mod.rootTmpDir,
                    "tst_preview_undo.qml",
                    `import QtQuick
import QtTest
import Ambrosia
import Preview

Item {
    width: 960; height: 680
    ${QML_FIND_HELPER}

    PreviewWindow {
        id: prevWin
        visible: true
        files: ["file:///tmp/sample.png"]

        TestCase {
            name: "PreviewNamedUndoRedo"
            when: windowShown

            function test_preview_named_undo_redo_lifo_and_clear_redo() {
                wait(80);
                const view = prevWin.view;
                verify(view !== null, "ImageView loaded");
                compare(view.canUndo, false);
                compare(view.undoLabel, "");
                compare(view.redoLabel, "");

                // 1. Rotate Left -> "Rotate Left"
                view.rotate(-1);
                compare(view.canUndo, true);
                compare(view.undoLabel, "Rotate Left");
                compare(view.quarter, 3);

                // 2. Flip Horizontal -> "Flip Horizontal"
                view.flip(true);
                compare(view.undoLabel, "Flip Horizontal");

                // 3. Add Markup -> "Add Markup"
                view.addMark("rect");
                compare(view.undoLabel, "Add Markup");
                compare(view.marks.length, 1);

                // 4. Delete Markup -> "Delete Markup"
                view.deleteMark(0);
                compare(view.undoLabel, "Delete Markup");
                compare(view.marks.length, 0);

                // LIFO Undo: Delete Markup -> Add Markup -> Flip Horizontal -> Rotate Left
                view.undo();
                compare(view.redoLabel, "Delete Markup");
                compare(view.undoLabel, "Add Markup");
                compare(view.marks.length, 1);

                view.undo();
                compare(view.redoLabel, "Add Markup");
                compare(view.undoLabel, "Flip Horizontal");
                compare(view.marks.length, 0);

                view.undo();
                compare(view.redoLabel, "Flip Horizontal");
                compare(view.undoLabel, "Rotate Left");
                compare(App.undoCalls, 1);

                // Redo Flip Horizontal
                view.redo();
                compare(view.undoLabel, "Flip Horizontal");
                compare(view.redoLabel, "Add Markup");
                compare(App.redoCalls, 1);

                // New mutation (Rotate Right) clears Redo stack!
                view.rotate(1);
                compare(view.undoLabel, "Rotate Right");
                compare(view.canRedo, false, "new mutation clears Redo stack");
                compare(view.redoLabel, "");
            }
        }
    }
}
`,
                );
                if (run.status !== 0)
                    throw new Error(`Preview Undo test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("PASS   : qmltestrunner::PreviewNamedUndoRedo::test_preview_named_undo_redo_lifo_and_clear_redo()");
            } finally {
                rmSync(mod.rootTmpDir, { recursive: true, force: true });
            }
        },
        30000,
    );

    test.skipIf(!RUNNER)(
        "Round ABX: Real two-process quit-and-reopen restores window size, sidebar, mailbox/chat/section/selection & unsaved Messages drafts on scratch HOME, and recovers cleanly from corrupt/deleted state",
        () => {
            const scratchHome = mkdtempSync(join(tmpdir(), "ambrosia-abx-home-"));
            mkdirSync(join(scratchHome, ".config/ambrosia"), { recursive: true });
            mkdirSync(join(scratchHome, "Library/Preferences/ambrosia"), { recursive: true });

            const runIsolated = (modDir: string, fileName: string, qml: string, homeDir: string = scratchHome) => {
                const tstPath = join(modDir, fileName);
                writeFileSync(tstPath, qml);
                return spawnSync(
                    RUNNER,
                    [
                        "-input", tstPath,
                        "-import", modDir,
                        "-import", join(ROOT, "tools/qmlshot/stubs"),
                        "-import", join(ROOT, "dist/qml"),
                    ],
                    {
                        encoding: "utf8",
                        timeout: 20000,
                        env: {
                            ...process.env,
                            HOME: homeDir,
                            XDG_CONFIG_HOME: join(homeDir, ".config"),
                            XDG_DATA_HOME: join(homeDir, ".local/share"),
                            QT_QPA_PLATFORM: "offscreen",
                        },
                    },
                );
            };

            // 1. Mail: quit -> reopen restores size (1180x770), sidebarShown=false, mailbox="archive", selectedId="m2"; then corrupt/deleted mailbox falls back safely!
            const mailMod = buildAppModule(ROOT, "mail", "Mail", [
                {
                    name: "App",
                    singleton: true,
                    source: `import QtQuick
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
    property bool showWindowTitleIcons: true
    property bool hour24: false
    property bool speaking: false
    property string focusMode: ""
    property var customFocusModes: []
    property var initialAttachments: []
    property string initialMailto: ""
    signal composeRequested(string to, string subject, string body)
    signal composeWithAttachments(var paths)
    signal importFileRequested(string path)
    signal importFilesChosen(var paths)
    signal attachmentsChosen(var paths)
    signal raiseRequested()
    signal composeMailto(string uri)
    function titleBarDoubleClick(w) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function speak(t) {}
    function stopSpeaking() {}
    function offerWindowMenu(x, y) {}
    function scheduleReminder() { return true; }
    function openExternalUrl() { return true; }
    function parseMailto() { return { to: "", subject: "", body: "", cc: "", bcc: "" }; }
    function copyText() {}
    function mailFilePath(u) { return ""; }
    function isMailFileArg(u) { return false; }
    function openUrl() {}
    function pickAttachments() { return []; }
    function playAlertSound() {}
    function saveAttachment() { return ""; }
    function revealFile() {}
    function printHtml() {}
    function verifyConfKey() { return true; }
    function openAttachment() {}
    function revealAttachment() {}
    function saveAllAttachments() {}
}`,
                },
                {
                    name: "MailStore",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property var accounts: [{ id: "acc1", name: "Work", email: "user@work.example" }]
    property var messages: [
        { id: "m1", mailbox: "inbox", account: "Work", accountId: "acc1", category: "primary", sender: "Alex", from: "alex@example.com", to: "u@w.ex", subject: "One", body: "1", preview: "1", dateLabel: "Today", timestamp: 1798000000000, read: true, flagged: false, attachments: [], cc: "", bcc: "", threadId: "t1" },
        { id: "m2", mailbox: "archive", account: "Work", accountId: "acc1", category: "primary", sender: "Sam", from: "sam@example.com", to: "u@w.ex", subject: "Archived", body: "2", preview: "2", dateLabel: "Today", timestamp: 1797990000000, read: true, flagged: false, attachments: [], cc: "", bcc: "", threadId: "t2" }
    ]
    property var drafts: []
    property var rules: []
    property bool syncing: false
    property string olderMailNotice: ""
    property string skippedLargeNotice: ""
    property var skippedLargeMessages: []
    property string syncError: ""
    property bool hasOnlineAccount: true
    signal changed()
    signal storeChanged()
    signal syncFinished()
    signal messageMigrated(string oldId, string newId)
    function loadOlderMessages() {}
    function isVip() { return false; }
    function countFor() { return 0; }
    function filtered(mb) { return messages.filter(m => m.mailbox === mb); }
    function messageById(id) { return messages.find(m => m.id === id) || ({}); }
    function markRead() {}
    function toggleFlag() {}
    function moveMessage() {}
    function deleteMessage() {}
    function importEmlFile() { return ""; }
    function importMboxFile() { return 0; }
    function saveDraft(id) { return id || "d1"; }
    function deleteDraft() {}
    function sendMessage() { return { ok: true, error: "" }; }
    function syncAll() {}
    function emptyTrash() {}
    function emptyJunk() {}
    function searchContacts() { return []; }
}`,
                },
                { name: "Printer", singleton: true, source: `import QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }` },
                { name: "Typing", source: `import QtQuick\nQtObject { property var textDocument: null; property bool smartQuotes: false; property bool smartDashes: false; property bool smartLinks: false; property bool textReplacement: false; function applyAll() {} }` },
                { name: "Spelling", source: `import QtQuick\nQtObject { property var textDocument: null; property bool enabled: false; property bool checkGrammar: false; property string language: "en_US"; function suggestions() { return []; } function replaceWord() {} function ignoreWord() {} function learnWord() {} function checkNow() {} }` },
            ]);

            // 2. Messages: quit -> reopen restores size (1080x720), sidebarShown=false, activeChatGuid="chat-2", and unsaved draft text per conversation!
            const msgMod = buildAppModule(ROOT, "messages", "Messages", [
                {
                    name: "App",
                    singleton: true,
                    source: `import QtQuick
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
    property bool hour24: false
    property bool speaking: false
    signal openUrlRequested(string url)
    signal newMessageRequested()
    signal attachmentChosen(string path)
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function copyText() {}
    function openUrl() {}
    function playSendSound() {}
    function chooseAttachment() {}
    function saveTextFile() {}
    function makePrintPdf() { return false; }
    function parseMessageUrl() { return ({}); }
    function takeInitialUrl() { return ""; }
    function takeNewMessage() { return false; }
    function speak() {}
    function stopSpeaking() {}
    function verifyConfKey() { return true; }
}`,
                },
                {
                    name: "MessagesClient",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property bool connected: true
    property string statusText: "Connected"
    property string activeChatGuid: "chat-1"
    property var chats: [
        { guid: "chat-1", displayName: "Alice", preview: "Hi", timeLabel: "Now", unread: false, service: "iMessage", isGroup: false, handle: "alice@example.com" },
        { guid: "chat-2", displayName: "Bob", preview: "Yo", timeLabel: "Now", unread: false, service: "iMessage", isGroup: false, handle: "bob@example.com" }
    ]
    property var activeMessages: []
    property var activeChat: ({ guid: activeChatGuid, displayName: activeChatGuid === "chat-2" ? "Bob" : "Alice", handle: "a@ex", service: "iMessage", isGroup: false })
    signal sendFinished(string chatGuid, string tempGuid, string scheduleId, bool ok, bool timedOut, string error)
    function filteredChats() { return chats; }
    function pinnedChats() { return []; }
    function isPinned() { return false; }
    function isMuted() { return false; }
    function togglePin() {}
    function toggleMute() {}
    function toggleUnread() {}
    function selectChat(g) { activeChatGuid = g; }
    function refreshChats() {}
    function sendText() {}
    function sendTextTo() {}
    function retryMessage() {}
    function sendAttachment() { return true; }
    function sendTapback() {}
    function deleteChat() {}
    function deleteMessage() {}
    function openAttachment() {}
    function revealAttachment() {}
    function saveAttachment() {}
}`,
                },
                { name: "Typing", source: `import QtQuick\nQtObject { property var editor: null; property bool smartQuotes: false; property bool smartDashes: false; property bool spelling: false; function offerSpellMenu() {} }` },
            ]);

            // 3. Music: quit -> reopen restores size (1140x730), sidebarShown=false, section="playlist", selectedPlaylist="pl-1"; deleted playlist falls back to "home"!
            const musicMod = buildAppModule(ROOT, "music", "Music", [
                {
                    name: "App",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property color accent: "#ff2d55"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property string userName: "Alex"
    property string userInitials: "AL"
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
    function openUrl() {}
    function reveal() {}
    function chooseFiles() {}
    function chooseImportPlaylist() {}
    function chooseExportPlaylist() {}
    function chooseMediaFolder() {}
    function copyText() {}
    function writeTextFile() { return true; }
    function readTextFile() { return ""; }
    function shareText() {}
    function formatTime() { return "3:00"; }
}`,
                },
                {
                    name: "Library",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property var tracks: []
    property var albums: []
    property var artists: []
    property var playlists: [{ id: "pl-1", name: "Road Trip", tracks: [] }]
    property var favorites: ({})
    property var currentTrack: ({})
    property var queue: []
    property int queueIndex: 0
    property bool playing: false
    property real volume: 0.8
    property bool muted: false
    property bool shuffle: false
    property string repeatMode: "off"
    property int position: 0
    property int duration: 0
    property string lyrics: ""
    property bool scanning: false
    signal libraryChanged()
    signal playbackChanged()
    signal saveError(string message)
    function tracksForAlbum() { return []; }
    function tracksForArtist() { return []; }
    function tracksForPlaylist() { return []; }
    function playlistTrackPaths() { return []; }
    function searchTracks() { return []; }
    function isFavorite() { return false; }
    function toggleFavorite() { return true; }
    function createPlaylist() { return "pl-new"; }
    function renamePlaylist() {}
    function deletePlaylist() { return true; }
    function restorePlaylist() { return true; }
    function addToPlaylist() { return true; }
    function insertIntoPlaylistAt() { return true; }
    function removeFromPlaylist() { return true; }
    function playFromList() {}
    function playTrackPath() {}
    function playNext() {}
    function addToQueue() {}
    function playQueueAt() {}
    function removeFromQueue() {}
    function clearQueue() {}
    function togglePlay() {}
    function next() {}
    function previous() {}
    function seek() {}
    function rescan() {}
    function setMediaLocation() {}
    function setEq() {}
    function setCrossfade() {}
    function setSoundCheck() {}
    function setPlayCount() {}
    function updateTrackMeta() { return true; }
    function exportPlaylistM3u() { return true; }
    function importPlaylistM3u() { return ""; }
    function makePrintPdf() { return false; }
}`,
                },
            ]);

            try {
                const mailConf = join(scratchHome, "mail.conf");
                const msgConf = join(scratchHome, "messages.conf");
                const musicConf = join(scratchHome, "music.conf");
                const corruptMsgConfPath = join(scratchHome, "messages-corrupt.conf");
                const deletedPlConfPath = join(scratchHome, "music-deleted.conf");

                // --- Mail Session 1 (save) -> Session 2 (restore) ---
                const m1 = runIsolated(
                    mailMod.rootTmpDir,
                    "tst_mail_s1.qml",
                    `import QtQuick\nimport QtTest\nimport Ambrosia\nimport Mail\nItem {\n  MailWindow { id: w; sessionLocation: "file://${mailConf}"; visible: true }\n  TestCase { name: "MailSave"; when: windowShown; function test_save() {\n    wait(50); w.width = 1180; w.height = 770; w.sidebarShown = false; w.mailbox = "archive"; w.selectedId = "m2"; wait(30); w.close();\n  } }\n}\n`,
                );
                if (m1.status !== 0) throw new Error(`Mail S1 failed:\n${m1.stdout}\n${m1.stderr}`);

                const m2 = runIsolated(
                    mailMod.rootTmpDir,
                    "tst_mail_s2.qml",
                    `import QtQuick\nimport QtTest\nimport Ambrosia\nimport Mail\nItem {\n  MailWindow { id: w; sessionLocation: "file://${mailConf}"; visible: true }\n  TestCase { name: "MailRestore"; when: windowShown; function test_restore() {\n    wait(50);\n    compare(w.width, 1180, "Mail restored width");\n    compare(w.height, 770, "Mail restored height");\n    compare(w.sidebarShown, false, "Mail restored sidebarShown");\n    compare(w.mailbox, "archive", "Mail restored mailbox");\n    compare(w.selectedId, "m2", "Mail restored selection");\n  } }\n}\n`,
                );
                if (m2.status !== 0) throw new Error(`Mail S2 failed:\n${m2.stdout}\n${m2.stderr}`);
                expect(m2.stdout).toContain("PASS   : qmltestrunner::MailRestore::test_restore()");

                // --- Messages Session 1 (save size, sidebar, chat-2 & unsaved draft) -> Session 2 (restore) ---
                const msg1 = runIsolated(
                    msgMod.rootTmpDir,
                    "tst_msg_s1.qml",
                    `import QtQuick\nimport QtTest\nimport Ambrosia\nimport Messages\nItem {\n  ${QML_FIND_HELPER}\n  MessagesWindow { id: w; sessionLocation: "file://${msgConf}"; visible: true }\n  TestCase { name: "MsgSave"; when: windowShown; function test_save() {\n    wait(50); w.width = 1080; w.height = 720; w.sidebarShown = false;\n    MessagesClient.selectChat("chat-2"); wait(20);\n    const inp = findByName(w.contentItem, "messagesComposeInput"); verify(inp !== null);\n    inp.text = "Half-typed unsaved reply!"; wait(20);\n  } }\n}\n`,
                );
                if (msg1.status !== 0) throw new Error(`Messages S1 failed:\n${msg1.stdout}\n${msg1.stderr}`);

                const msg2 = runIsolated(
                    msgMod.rootTmpDir,
                    "tst_msg_s2.qml",
                    `import QtQuick\nimport QtTest\nimport Ambrosia\nimport Messages\nItem {\n  ${QML_FIND_HELPER}\n  MessagesWindow { id: w; sessionLocation: "file://${msgConf}"; visible: true }\n  TestCase { name: "MsgRestore"; when: windowShown; function test_restore() {\n    wait(50);\n    compare(w.width, 1080, "Messages restored width");\n    compare(w.height, 720, "Messages restored height");\n    compare(w.sidebarShown, false, "Messages restored sidebarShown");\n    compare(MessagesClient.activeChatGuid, "chat-2", "Messages restored active conversation");\n    const inp = findByName(w.contentItem, "messagesComposeInput"); verify(inp !== null);\n    compare(inp.text, "Half-typed unsaved reply!", "Messages restored unsaved draft text");\n  } }\n}\n`,
                );
                if (msg2.status !== 0) throw new Error(`Messages S2 failed:\n${msg2.stdout}\n${msg2.stderr}`);
                expect(msg2.stdout).toContain("PASS   : qmltestrunner::MsgRestore::test_restore()");

                // --- Messages Corrupt Config Refusal / Recovery ---
                writeFileSync(corruptMsgConfPath, `[window]\nwinWidth=-99\nwinHeight=99999\nactiveChatGuid=nonexistent-chat\ndraftsJson="{BROKEN_JSON"\n`);
                const msg3 = runIsolated(
                    msgMod.rootTmpDir,
                    "tst_msg_corrupt.qml",
                    `import QtQuick\nimport QtTest\nimport Ambrosia\nimport Messages\nItem {\n  ${QML_FIND_HELPER}\n  MessagesWindow { id: w; sessionLocation: "file://${corruptMsgConfPath}"; visible: true }\n  TestCase { name: "MsgCorrupt"; when: windowShown; function test_corrupt() {\n    wait(50);\n    verify(w.width >= w.minimumWidth && w.width <= 4096, "corrupt winWidth ignored");\n    verify(w.height >= w.minimumHeight && w.height <= 2160, "corrupt winHeight ignored");\n    compare(MessagesClient.activeChatGuid, "chat-1", "deleted chat guid refused safely");\n    const inp = findByName(w.contentItem, "messagesComposeInput");\n    compare(inp.text, "", "corrupt draftsJson recovered to empty safely");\n  } }\n}\n`,
                );
                if (msg3.status !== 0) throw new Error(`Messages Corrupt failed:\n${msg3.stdout}\n${msg3.stderr}`);
                expect(msg3.stdout).toContain("PASS   : qmltestrunner::MsgCorrupt::test_corrupt()");

                // --- Music Session 1 (save) -> Session 2 (restore) -> Deleted playlist fallback ---
                const mu1 = runIsolated(
                    musicMod.rootTmpDir,
                    "tst_music_s1.qml",
                    `import QtQuick\nimport QtTest\nimport Ambrosia\nimport Music\nItem {\n  MusicWindow { id: w; sessionLocation: "file://${musicConf}"; visible: true }\n  TestCase { name: "MusicSave"; when: windowShown; function test_save() {\n    wait(50); w.width = 1140; w.height = 730; w.sidebarShown = false; w.go("playlist", "pl-1"); wait(20);\n  } }\n}\n`,
                );
                if (mu1.status !== 0) throw new Error(`Music S1 failed:\n${mu1.stdout}\n${mu1.stderr}`);

                const mu2 = runIsolated(
                    musicMod.rootTmpDir,
                    "tst_music_s2.qml",
                    `import QtQuick\nimport QtTest\nimport Ambrosia\nimport Music\nItem {\n  MusicWindow { id: w; sessionLocation: "file://${musicConf}"; visible: true }\n  TestCase { name: "MusicRestore"; when: windowShown; function test_restore() {\n    wait(50);\n    compare(w.width, 1140, "Music restored width");\n    compare(w.height, 730, "Music restored height");\n    compare(w.sidebarShown, false, "Music restored sidebarShown");\n    compare(w.section, "playlist", "Music restored section");\n    compare(w.selectedPlaylist, "pl-1", "Music restored playlist");\n  } }\n}\n`,
                );
                if (mu2.status !== 0) throw new Error(`Music S2 failed:\n${mu2.stdout}\n${mu2.stderr}`);
                expect(mu2.stdout).toContain("PASS   : qmltestrunner::MusicRestore::test_restore()");

                writeFileSync(deletedPlConfPath, `[window]\nsection=playlist\nselectedPlaylist=pl-deleted\n`);
                const mu3 = runIsolated(
                    musicMod.rootTmpDir,
                    "tst_music_deleted.qml",
                    `import QtQuick\nimport QtTest\nimport Ambrosia\nimport Music\nItem {\n  MusicWindow { id: w; sessionLocation: "file://${deletedPlConfPath}"; visible: true }\n  TestCase { name: "MusicFallback"; when: windowShown; function test_fallback() {\n    wait(50);\n    compare(w.section, "home", "deleted playlist falls back safely to home");\n    compare(w.selectedPlaylist, "");\n  } }\n}\n`,
                );
                if (mu3.status !== 0) throw new Error(`Music Fallback failed:\n${mu3.stdout}\n${mu3.stderr}`);
                expect(mu3.stdout).toContain("PASS   : qmltestrunner::MusicFallback::test_fallback()");
            } finally {
                rmSync(scratchHome, { recursive: true, force: true });
                rmSync(mailMod.rootTmpDir, { recursive: true, force: true });
                rmSync(msgMod.rootTmpDir, { recursive: true, force: true });
                rmSync(musicMod.rootTmpDir, { recursive: true, force: true });
            }
        },
        60000,
    );
});
