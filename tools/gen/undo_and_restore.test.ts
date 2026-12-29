import { describe, expect, test } from "bun:test";
import { existsSync, rmSync } from "node:fs";
import { resolve } from "node:path";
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
});
