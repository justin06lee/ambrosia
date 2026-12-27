import { describe, expect, test } from "bun:test";
import { resolve } from "node:path";
import { buildAppModule, QML_FIND_HELPER, runQmlWindowTest } from "./window_harness";

const ROOT = resolve(import.meta.dir, "../..");

describe("Real-window offscreen wiring tests (actual app windows + fake backends)", () => {
    test("1. Files InfoWindow.qml: Sharing & Permissions Apply to enclosed items -> confirm -> progress sheet -> failure alert", () => {
        const mod = buildAppModule(ROOT, "files", "Files", [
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
    property bool reduceMotion: false
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property bool showWindowTitleIcons: true
    function openWindow(url) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
}`,
            },
            {
                name: "FileOps",
                singleton: true,
                source: `import QtQuick
QtObject {
    signal finished(int id, var urls, bool ok)
    function aliasTarget(u) { return ""; }
    function rename(u, name) { return 1; }
    function copyText(t) {}
    function copyPathnames(urls) {}
}`,
            },
            {
                name: "Prefs",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool showAllExtensions: false
    property bool showBorders: false
}`,
            },
            {
                name: "Tags",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var all: []
    function colorOf(name) { return ""; }
    function add(urls, name) {}
    function remove(urls, name) {}
}`,
            },
            {
                name: "Places",
                singleton: true,
                source: `import QtQuick
QtObject {
    property string computer: "Ambrosia"
}`,
            },
            {
                name: "ItemInfo",
                source: `import QtQuick
QtObject {
    id: fakeInfo
    objectName: "fakeItemInfo"
    property url url: "file:///tmp/Projects"
    property bool exists: true
    property string name: "Projects"
    property string title: "Projects"
    property string displayName: "Projects"
    property bool isDir: true
    property string kind: "Folder"
    property string badge: ""
    property string preview: "generic"
    property url fileUrl: "file:///tmp/Projects"
    property size pictureSize: Qt.size(0, 0)
    property var details: []
    property string text: ""
    property string where: "Ambrosia ▸ tmp"
    property string created: "Today"
    property string modified: "Today"
    property string modifiedShort: "Today"
    property string modifiedSeconds: "Today"
    property string opened: "Today"
    property string size: "4 KB"
    property string sizeDetail: "4,096 bytes for 3 items"
    property string sizeSummary: "4 KB, 3 items"
    property string appName: ""
    property string appIcon: ""
    property string appId: ""
    property string mimeType: "inode/directory"
    property var openWithApps: []
    property bool canChangePermissions: true
    property string comment: ""
    property bool locked: false
    property bool stationery: false
    property bool hideExtension: false
    property var tags: []
    property string tint: ""
    property string thumb: ""
    property string access: "You can read and write"
    property var permissions: [
        { who: 0, name: "user (Me)", privilege: "Read & Write" },
        { who: 1, name: "staff", privilege: "Read only" },
        { who: 2, name: "everyone", privilege: "No Access" }
    ]
    property bool applyingPrivileges: false
    property real applyProgress: 0.0
    property int applyCalls: 0
    property int cancelCalls: 0

    signal changed()
    signal applyPrivilegesChanged()
    signal applyPrivilegesFinished(int updated, int failed)

    function refresh() {}
    function setDefaultApp(id) { return true; }
    function setPrivilege(who, priv) { return true; }
    function applyToEnclosed() {
        applyCalls += 1;
        applyingPrivileges = true;
        applyProgress = 0.25;
        applyPrivilegesChanged();
    }
    function cancelApplyToEnclosed() {
        cancelCalls += 1;
        applyingPrivileges = false;
        applyProgress = 0.0;
        applyPrivilegesChanged();
    }
    function finishApply(updated, failed) {
        applyProgress = 1.0;
        applyingPrivileges = false;
        applyPrivilegesChanged();
        applyPrivilegesFinished(updated, failed);
    }
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_infowindow.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Files

Item {
    width: 300; height: 300
    ${QML_FIND_HELPER}

    InfoWindow {
        id: infoWin
        startUrl: "file:///tmp/Projects"
    }

    TestCase {
        name: "RealInfoWindowApplyPrivileges"
        when: windowShown

        function test_real_infowindow_apply_to_enclosed_and_error_alert() {
            wait(40);
            const infoObj = findByName(infoWin, "fakeItemInfo");
            const actionBtn = findByName(infoWin, "applyActionBtn");
            const menuItem = findByName(infoWin, "applyToEnclosedMenuItem");
            const confirmOverlay = findByName(infoWin, "applyConfirmOverlay");
            const cancelBtn = findByName(infoWin, "applyCancelBtn");
            const okBtn = findByName(infoWin, "applyOkBtn");
            const errorOverlay = findByName(infoWin, "applyErrorOverlay");
            const errorDetail = findByName(infoWin, "applyErrorDetail");
            verify(infoObj && actionBtn && menuItem && confirmOverlay && cancelBtn && okBtn && errorOverlay && errorDetail);

            // Trigger real menu item "Apply to enclosed items…" -> opens confirmation sheet
            menuItem.triggered();
            wait(20);
            compare(infoWin.applyConfirmOpen, true);
            compare(confirmOverlay.visible, true);

            // Click real Cancel button inside InfoWindow -> closes confirmation, does not call backend
            mouseClick(cancelBtn, cancelBtn.width / 2, cancelBtn.height / 2, Qt.LeftButton);
            wait(20);
            compare(infoWin.applyConfirmOpen, false);
            compare(infoObj.applyCalls, 0);

            // Trigger again and click real OK button -> calls info.applyToEnclosed()
            menuItem.triggered();
            wait(20);
            mouseClick(okBtn, okBtn.width / 2, okBtn.height / 2, Qt.LeftButton);
            wait(20);
            compare(infoObj.applyCalls, 1);
            compare(infoObj.applyingPrivileges, true);

            // Simulate completion with 2 failed items -> InfoWindow displays real error alert
            infoObj.finishApply(5, 2);
            wait(20);
            compare(infoWin.applyErrorOpen, true);
            compare(errorOverlay.visible, true);
            verify(errorDetail.text.indexOf("2 enclosed items") >= 0);
            verify(errorDetail.text.indexOf("Projects") >= 0);

            const errOk = findByName(infoWin, "applyErrorOkBtn");
            verify(errOk);
            mouseClick(errOk, errOk.width / 2, errOk.height / 2, Qt.LeftButton);
            wait(20);
            compare(infoWin.applyErrorOpen, false);

            infoWin.close();
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealInfoWindow test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealInfoWindowApplyPrivileges::test_real_infowindow_apply_to_enclosed_and_error_alert()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    });

    test("2. TextEdit EditorWindow.qml: TitlebarRenamePopover opened from real window drives rename, tags, move & lock into Places/App", () => {
        const mod = buildAppModule(ROOT, "textedit", "TextEditor", [
            {
                name: "App",
                singleton: true,
                source: `import QtQuick
QtObject {
    objectName: "fakeTextEditApp"
    property bool dark: false
    property bool active: true
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: false
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property bool showWindowTitleIcons: true
    property var fontFamilies: ["Helvetica", "SF Pro"]
    property var recents: []
    property bool speaking: false
    property bool clipboardHasText: false
    property var renamedTo: []
    property var savedPaths: []
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function name(p) { return String(p).split("/").pop(); }
    function nameOf(p) { return String(p).split("/").pop(); }
    function read(p) { return { ok: true, rich: false, text: "Hello world", encoding: "UTF-8" }; }
    function readFile(p) { return { ok: true, rich: false, text: "Hello world", encoding: "UTF-8" }; }
    function write(p, data, rich) { savedPaths = savedPaths.concat([p]); return true; }
    function writeFile(p, data, rich) { savedPaths = savedPaths.concat([p]); return true; }
    function relocate(fromPath, toPath) { renamedTo = renamedTo.concat([{ from: fromPath, to: toPath }]); return ""; }
    function renameFile(fromPath, toPath) { renamedTo = renamedTo.concat([{ from: fromPath, to: toPath }]); return true; }
    function makeWindow(p) {}
    function openDialog(w) { return ""; }
    function saveDialog(w, name, rich) { return ""; }
    function copy(t) {}
    function copyPlain(t) {}
    function reveal(p) {}
    function revealInFiles(p) {}
    function openFilesSettings() {}
    function fontStyles(f) { return ["Regular", "Bold"]; }
    function share(t, p) {}
    function shareFile(t, p) {}
    function shareText(t, s) {}
    function exportPdf(w, p) { return true; }
    function duplicatePath(p) { return p; }
    function duplicateFile(p) { return ""; }
    function listEncodingNames() { return ["UTF-8"]; }
    function alert(title, detail) {}
    function openPath(p) {}
    function noteRecent(p) {}
    function clearRecents() {}
    function frameFor(p) { return ""; }
    function leaving() { return false; }
    function keep(list) {}
    function speak(t) { return false; }
    function stopSpeaking() {}
}`,
            },
            {
                name: "Places",
                singleton: true,
                source: `import QtQuick
QtObject {
    objectName: "fakePlaces"
    property var writtenTags: []
    property var lockCalls: []
    property var currentTags: ["Initial"]
    property bool currentLocked: false
    function readTags(p) { return currentTags; }
    function applyTags(p, tags) { writtenTags = writtenTags.concat([{ path: p, tags: tags }]); currentTags = tags; return true; }
    function writeTags(p, tags) { return applyTags(p, tags); }
    function url(p) { return "file://" + p; }
    function isLocked(p) { return currentLocked; }
    function setLocked(p, locked) { lockCalls = lockCalls.concat([{ path: p, locked: locked }]); currentLocked = locked; return true; }
    function directoryOf(p) { return "/tmp"; }
    function labelOf(p) { return "tmp"; }
    function home() { return "/tmp"; }
    function exists(p) { return true; }
    function listDir(p) { return []; }
    function join(a, b) { return a + "/" + b; }
    function makeDir(a, b) { return true; }
    function moveFile(from, to) { return true; }
}`,
            },
            {
                name: "Printer",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var printers: []
    property string defaultPrinter: ""
}`,
            },
            {
                name: "ScreenColor",
                singleton: true,
                source: `import QtQuick
QtObject { function pick() {} }`,
            },
            {
                name: "Editor",
                source: `import QtQuick
QtObject {
    property var document: null
    property var textDocument: null
    property bool dark: false
    property color accent: "#007aff"
    property bool readOnly: false
    property int cursorPosition: 0
    property int selectionStart: 0
    property int selectionEnd: 0
    property bool modified: false
    property bool rich: false
    property bool dirty: false
    signal formatChanged()
    signal tablesChanged()
    property bool canUndo: false
    property bool canRedo: false
    property string family: "Helvetica"
    property string style: "Regular"
    property real fontSize: 13
    property bool bold: false
    property bool italic: false
    property bool underline: false
    property bool strike: false
    property color textColor: "#000000"
    property color highlightColor: "transparent"
    property int alignment: 0
    property real lineSpacing: 1.0
    property int listStyle: 0
    property real firstIndent: 0
    property real leftIndent: 0
    property real rightIndent: 0
    property var tabStops: []
    property int matchCount: 0
    property int currentMatch: -1
    property bool hasSelection: false
    property string selectedText: ""
    property int wordCount: 2
    property int charCount: 11
    property int lineCount: 1
    function loadPlain(t) {}
    function loadModel(m) {}
    function toPlain() { return "Hello world"; }
    function toModel() { return {}; }
    function setDark(d) {}
    function clearDirty() { dirty = false; }
    function undo() {}
    function redo() {}
    function applyFormat(k, v) {}
    function find(q, cs, rx) {}
    function findNext(d) {}
    function replaceOne(r) {}
    function replaceAll(r) {}
    function selectAll() {}
    function copy() {}
    function cut() {}
    function paste() {}
    function pastePlain() {}
    function toggleBold() {}
    function toggleItalic() {}
    function toggleUnderline() {}
    function setAlignment(a) {}
    function setLineSpacing(s) {}
    function setListStyle(s) {}
    function setIndents(f, l, r) {}
    function setTabStops(t) {}
    function printDocument(p, s) {}
    function setWrapToPage(v) {}
    function setMargins(m) {}
    function insertDate() {}
    function insertImage(p) {}
    function zoomBy(d) {}
    function adopt(a, b, c) {}
    function setPlain(t) {}
}`,
            },
            {
                name: "Spelling",
                source: `import QtQuick
QtObject {
    property var document: null
    property var textDocument: null
    property int cursorPosition: 0
    property bool active: false
    property bool enabled: false
    property bool checkGrammar: false
    property string language: "en_US"
    property real viewTop: 0
    property real viewBottom: 0
    property real across: 0
    property var marks: []
    function suggestions(pos) { return []; }
    function replaceWord(pos, word) {}
    function ignoreWord(w) {}
    function learnWord(w) {}
    function checkNow() {}
}`,
            },
            {
                name: "Typing",
                source: `import QtQuick
QtObject {
    property var textDocument: null
    property bool smartQuotes: false
    property bool smartDashes: false
    property bool smartLinks: false
    property bool textReplacement: false
    function applyAll() {}
    function typed(e, t, a, b, c) { return false; }
}`,
            },
            {
                name: "SelectionShape",
                source: `import QtQuick
Item {
    property var document: null
    property var target: null
    property var editor: null
    property int start: 0
    property int end: 0
    property real viewTop: 0
    property real viewBottom: 0
    property int laid: 0
    property bool cells: false
    property color color: "transparent"
    property var rects: []
    property bool active: false
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_editorwindow.qml",
                `import QtQuick
import QtTest
import Ambrosia
import TextEditor

Item {
    width: 300; height: 300
    ${QML_FIND_HELPER}

    QtObject { id: fakeMainApp }

    EditorWindow {
        id: edWin
        visible: true
        app: fakeMainApp
        file: "file:///tmp/notes.txt"

        TestCase {
            name: "RealEditorWindowTitlePopover"
            when: windowShown

            function test_real_editorwindow_title_popover_wires_tags_and_lock() {
                wait(50);
                edWin.requestActivate();
                wait(20);
                edWin.openTitlePopover();
                wait(30);
                const nameIn = findByName(edWin, "nameInput");
                const tagsIn = findByName(edWin, "tagsInput");
                const lockBtn = findByName(edWin, "lockBtn");
                verify(nameIn && tagsIn && lockBtn);
                // Existing xattr tags read from Places.readTags() on open
                compare(tagsIn.text, "Initial");

                // Edit Name & Tags -> real keyClick(Return) inside EditorWindow -> reaches App.relocate() and Places.applyTags()
                nameIn.text = "meeting-notes";
                tagsIn.text = "Work, Red";
                mouseClick(tagsIn, tagsIn.width / 2, tagsIn.height / 2, Qt.LeftButton);
                wait(15);
                keyClick(Qt.Key_Return);
                wait(25);
                compare(App.renamedTo.length, 1);
                compare(String(App.renamedTo[0].to), "file:///tmp/meeting-notes.txt");
                verify(Places.writtenTags.length >= 1);
                const lastTagWrite = Places.writtenTags[Places.writtenTags.length - 1];
                compare(String(lastTagWrite.path), "/tmp/meeting-notes.txt");
                compare(lastTagWrite.tags.join(","), "Work,Red");

                // Re-open and toggle Lock -> reaches Places.setLocked()
                edWin.openTitlePopover();
                wait(20);
                mouseClick(lockBtn, lockBtn.width / 2, lockBtn.height / 2, Qt.LeftButton);
                wait(20);
                compare(Places.lockCalls.length, 1);
                compare(String(Places.lockCalls[0].path), "/tmp/meeting-notes.txt");
                compare(Places.lockCalls[0].locked, true);

                edWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealEditorWindow test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealEditorWindowTitlePopover::test_real_editorwindow_title_popover_wires_tags_and_lock()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    });

    test("3. Preview PreviewWindow.qml + InspectorWindow.qml: SearchBanner really sorts Search Rank vs Page Order, TitlebarPopover locks/tags, Inspector Security tab shows real permissions", () => {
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
    property bool reduceMotion: false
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
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function isPdf(p) { return String(p).toLowerCase().endsWith(".pdf"); }
    function name(p) { return String(p).split("/").pop(); }
    function nameOf(p) { return String(p).split("/").pop(); }
    function shownAs(p) { return p; }
    function imageSize(p) { return Qt.size(612, 792); }
    function imageDpi(p) { return 72; }
    function fileSize(p) { return 12000; }
    function edited(p) { return false; }
    function info(p) { return []; }
    function moreInfo(p) { return []; }
    function colorProfile(p) { return "sRGB"; }
    function colorHistogram(p) { return ({}); }
    function relocate(a, b) { return ""; }
    function renameFile(a, b) { return true; }
    function copy(t) {}
    function copyText(t) {}
    function chooseFiles() {}
    function noteRecent(list) {}
    function clearRecents() {}
    function frameFor(p) { return ""; }
    function leaving() { return false; }
    function keep(list) {}
    function exportFormats() { return ["PDF", "PNG"]; }
    function hasAlpha(p) { return false; }
    function openDialog(w) { return []; }
    function saveDialog(w, name) { return ""; }
    function reveal(p) {}
    function revealInFiles(p) {}
    function share(t, p) {}
    function shareFile(t, p) {}
    function exportPdf(w, p, opt) { return true; }
    function exportImage(w, p, opt) { return true; }
    function alert(t, d) {}
    function openPath(p) {}
    function moveToTrash(p) { return true; }
    function deleteToTrash(p) { return true; }
    function duplicateFile(p) { return ""; }
    function speak(t) { return false; }
    function stopSpeaking() {}
}`,
            },
            {
                name: "Places",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var writtenTags: []
    property var lockCalls: []
    property var currentTags: ["PDFTag"]
    property bool currentLocked: false
    function readTags(p) { return currentTags; }
    function applyTags(p, tags) { writtenTags = writtenTags.concat([{ path: p, tags: tags }]); currentTags = tags; return true; }
    function writeTags(p, tags) { return applyTags(p, tags); }
    function url(p) { return "file://" + p; }
    function isLocked(p) { return currentLocked; }
    function setLocked(p, locked) { lockCalls = lockCalls.concat([{ path: p, locked: locked }]); currentLocked = locked; return true; }
    function directoryOf(p) { return "/tmp"; }
    function labelOf(p) { return "tmp"; }
    function home() { return "/tmp"; }
    function exists(p) { return true; }
    function listDir(p) { return []; }
    function join(a, b) { return a + "/" + b; }
    function makeDir(a, b) { return true; }
    function moveFile(from, to) { return true; }
}`,
            },
            {
                name: "Printer",
                singleton: true,
                source: `import QtQuick
QtObject { property var printers: []; property string defaultPrinter: "" }`,
            },
            {
                name: "ScreenColor",
                singleton: true,
                source: `import QtQuick
QtObject { function pick() {} }`,
            },
            {
                name: "Document",
                source: `import QtQuick
QtObject {
    id: fakeDoc
    property string source: ""
    property bool pdf: true
    property bool loaded: true
    property bool locked: false
    property bool edited: false
    property string error: ""
    property int pageCount: 3
    property var outline: []
    property string find: ""
    property bool searching: false
    property int matchRevision: 1
    // Page 0 has 1 hit (index 0); Page 1 has 2 hits (indices 1, 2); Page 2 has 1 hit (index 3)
    property var matchSummaries: find !== "" ? [
        { index: 0, page: 0, before: "first", term: find, after: "hit" },
        { index: 1, page: 1, before: "second", term: find, after: "a" },
        { index: 2, page: 1, before: "second", term: find, after: "b" },
        { index: 3, page: 2, before: "third", term: find, after: "hit" }
    ] : []
    property int matchCount: matchSummaries.length
    property var permissions: ({
        encrypted: true,
        known: true,
        allowPrinting: true,
        allowCopying: false,
        allowChangeAttributes: false,
        allowModifyPages: false,
        allowAnnotating: true,
        allowAccessibility: true,
        allowForms: true
    })
    property var generalInfo: ({ name: "report.pdf", kind: "PDF Document", pages: 3, size: "12 KB" })
    property var moreInfo: ({})
    property var annotations: []
    property var _keywords: []
    property string colorProfile: "sRGB"
    property size imageSize: Qt.size(612, 792)
    property int dpi: 72
    property int rotation: 0
    function keywords() { return _keywords; }
    function pageSize(i) { return Qt.size(612, 792); }
    function pageLabel(i) { return String(i + 1); }
    function matchesOn(p) { return []; }
    function matchPage(i) { return (matchSummaries[i] && matchSummaries[i].page) || 0; }
    function matchRect(i) { return Qt.rect(10, 10, 40, 12); }
    function unlock(pw) { return true; }
    function linksOn(p) { return []; }
    function textIn(p, r) { return ""; }
    function selectRange(p, a, b) { return []; }
    function wordAt(p, pt) { return []; }
    function lineAt(p, pt) { return []; }
    function rotatePage(p, deg) {}
    function deletePage(p) {}
    function addHighlight(p, rects, color) {}
    function addNote(p, pt, text) {}
    function setKeywords(k) { _keywords = k; }
    function savePdf(path, opt) { return true; }
    function saveImage(path) { return true; }
    function resetEdits() {}
    function undo() {}
    function redo() {}
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_preview.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Preview

Item {
    width: 300; height: 300
    ${QML_FIND_HELPER}

    PreviewWindow {
        id: prevWin
        files: ["/tmp/report.pdf"]
    }

    InspectorWindow {
        id: inspWin
        width: 270
        height: 600
        window: prevWin
    }

    TestCase {
        name: "RealPreviewWindowWired"
        when: windowShown

        function test_search_banner_sorts_results_title_popover_and_inspector_security() {
            wait(60);
            // 1. Trigger Search -> SearchBanner appears & Search Rank puts page 1 (2 hits) first
            prevWin.doc.find = "ambrosia";
            wait(30);
            const banner = findByName(prevWin, "searchBanner");
            const rankBtn = findByName(prevWin, "rankBtn");
            const orderBtn = findByName(prevWin, "orderBtn");
            verify(banner && rankBtn && orderBtn);
            compare(banner.visible, true);

            const ranked = prevWin.sortedMatchSummaries();
            compare(ranked.length, 4);
            compare(ranked[0].page, 1);
            compare(ranked[1].page, 1);
            compare(ranked[2].page, 0);
            compare(ranked[3].page, 2);

            // Click real "Page Order" button in SearchBanner -> re-sorts to page 0, 1, 1, 2
            mouseClick(orderBtn, orderBtn.width / 2, orderBtn.height / 2, Qt.LeftButton);
            wait(25);
            compare(prevWin.searchSortMode, 1);
            const ordered = prevWin.sortedMatchSummaries();
            compare(ordered[0].page, 0);
            compare(ordered[1].page, 1);
            compare(ordered[2].page, 1);
            compare(ordered[3].page, 2);

            // Click real "Search Rank" button -> back to page 1 first
            mouseClick(rankBtn, rankBtn.width / 2, rankBtn.height / 2, Qt.LeftButton);
            wait(25);
            compare(prevWin.searchSortMode, 0);
            compare(prevWin.sortedMatchSummaries()[0].page, 1);

            // 2. Open TitlebarRenamePopover from PreviewWindow -> verify real lock & tag wiring
            prevWin.openTitlePopover();
            wait(25);
            const tagsIn = findByName(prevWin, "tagsInput");
            const lockBtn = findByName(prevWin, "lockBtn");
            verify(tagsIn && lockBtn);
            compare(tagsIn.text, "PDFTag");
            mouseClick(lockBtn, lockBtn.width / 2, lockBtn.height / 2, Qt.LeftButton);
            wait(20);
            compare(Places.lockCalls.length, 1);
            compare(Places.lockCalls[0].path, "/tmp/report.pdf");
            compare(Places.lockCalls[0].locked, true);

            // 3. Click real Security tab in InspectorWindow -> PdfEncryptionViewerPane reflects real doc.permissions
            const secTab = findByName(inspWin, "inspectorTab_security");
            const encPane = findByName(inspWin, "pdfEncryptionViewer");
            verify(secTab && encPane);
            mouseClick(secTab, secTab.width / 2, secTab.height / 2, Qt.LeftButton);
            wait(25);
            compare(inspWin.tab, "security");
            compare(encPane.allowPrinting, true);
            compare(encPane.allowCopying, false);
            compare(encPane.allowModifyPages, false);
            compare(encPane.permissionsKnown, true);

            prevWin.close();
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealPreviewWindow test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealPreviewWindowWired::test_search_banner_sorts_results_title_popover_and_inspector_security()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    });

    test("4. Mail MailWindow.qml: Send Later & Remind Me Later block past times, schedule future times into backend, and report reminder failure", () => {
        const mod = buildAppModule(ROOT, "mail", "Mail", [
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
    property bool reduceMotion: false
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property bool showWindowTitleIcons: true
    property bool hour24: false
    property bool speaking: false
    property bool nextReminderOk: true
    property var reminderCalls: []
    signal composeRequested(string to, string subject, string body)
    signal composeWithAttachments(var paths)
    signal importFileRequested(string path)
    signal importFilesChosen(var paths)
    signal attachmentsChosen(var paths)
    signal raiseRequested()
    signal composeMailto(string uri)
    function titleBarDoubleClick(w) {}
    function speak(t) {}
    function stopSpeaking() {}
    function offerWindowMenu(x, y) {}
    function scheduleReminder(subj, sender, dueIso) {
        reminderCalls = reminderCalls.concat([{ subject: subj, sender: sender, dueIso: dueIso }]);
        return nextReminderOk;
    }
    function copyText(t) {}
    function mailFilePath(u) { return ""; }
    function openUrl(u) {}
    function pickAttachments() { return []; }
    function playAlertSound() {}
    function saveAttachment(src, name) { return ""; }
    function revealFile(p) {}
    function printHtml(h, title) {}
}`,
            },
            {
                name: "MailStore",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var accounts: [{ id: "acc1", name: "Work", email: "user@example.com" }]
    property var mailboxes: [{ id: "inbox", name: "Inbox", icon: "inbox", unread: 1 }]
    property var messages: [{
        id: "m1", mailbox: "inbox", accountId: "acc1",
        sender: "Alex <alex@example.com>", to: "user@example.com",
        subject: "Q4 Budget Review", body: "Please review.",
        date: "Today", timestamp: 1798000000000, unread: true, flagged: false,
        attachments: [], cc: "", bcc: "", threadId: "t1"
    }]
    property var drafts: []
    property var rules: []
    property bool syncing: false
    property string syncError: ""
    property int sentCalls: 0
    property int savedDrafts: 0
    property bool hasOnlineAccount: true
    signal changed()
    signal storeChanged()
    signal syncFinished()
    function isVip(s) { return false; }
    function countFor(mb) { return mb === "inbox" ? messages.length : 0; }
    function filtered(mb, q, unreadOnly, flaggedOnly) { return messages; }
    function messagesFor(mb, q) { return messages; }
    function messageById(id) { return messages[0]; }
    function message(id) { return messages[0]; }
    function markRead(id, r) {}
    function markFlagged(id, f, c) {}
    function deleteMessage(id) {}
    function archiveMessage(id) {}
    function moveMessage(id, mb) {}
    function saveDraft(id, to, cc, subj, body, bcc, atts) { savedDrafts += 1; return id || ("draft-" + savedDrafts); }
    function deleteDraft(id) {}
    function sendMessage(draftId, to, cc, subj, body, bcc, atts) { sentCalls += 1; return { ok: true, error: "" }; }
    function syncAll() {}
    function createMailbox(name) {}
    function emptyTrash() {}
    function emptyJunk() {}
}`,
            },
            {
                name: "Printer",
                singleton: true,
                source: `import QtQuick
QtObject { property var printers: []; property string defaultPrinter: "" }`,
            },
            {
                name: "Typing",
                source: `import QtQuick
QtObject {
    property var textDocument: null
    property bool smartQuotes: false
    property bool smartDashes: false
    property bool smartLinks: false
    property bool textReplacement: false
    function applyAll() {}
}`,
            },
            {
                name: "Spelling",
                source: `import QtQuick
QtObject {
    property var textDocument: null
    property bool enabled: false
    property bool checkGrammar: false
    property string language: "en_US"
    function suggestions(pos) { return []; }
    function replaceWord(pos, word) {}
    function ignoreWord(w) {}
    function learnWord(w) {}
    function checkNow() {}
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_mailwindow.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Mail

Item {
    width: 300; height: 300
    ${QML_FIND_HELPER}

    MailWindow {
        id: mailWin
        visible: true
    }

    TestCase {
        name: "RealMailWindowSendLaterAndRemindMe"
        when: windowShown

        function test_past_blocked_future_scheduled_and_reminder_failure_reported() {
            wait(60);
            Prefs.scheduledEmailsJson = "[]";
            mailWin.selectedId = "m1";

            // 1. Direct past-time call to MailWindow.scheduleEmail is blocked and NEVER enqueued
            const pastMs = Date.now() - 3600000;
            const pastOk = mailWin.scheduleEmail("", "a@example.com", "", "Past", "Body", pastMs, "", [], "");
            compare(pastOk, false);
            compare(mailWin.scheduledEmails.length, 0);
            verify(mailWin.remindToastText.indexOf("future") >= 0);

            // 2. Open Compose -> Send Later… picker -> verify past time blocked -> pick future year -> scheduled into Prefs
            mailWin.openCompose("dest@example.com", "Launch Note", "Hello", "", "", "", []);
            wait(25);
            const splitBtn = findByName(mailWin, "sendLaterChevron");
            const customOpt = findByName(mailWin, "sendLaterOption_custom");
            const picker = findByName(mailWin, "sendLaterPicker");
            verify(splitBtn && customOpt && picker);

            mailWin.requestActivate();
            wait(20);
            mouseClick(splitBtn, splitBtn.width / 2, splitBtn.height / 2, Qt.LeftButton);
            wait(20);
            mouseClick(customOpt, customOpt.width / 2, customOpt.height / 2, Qt.LeftButton);
            wait(20);
            verify(picker.visible);

            // Set picker to a past year (2020) and click Schedule -> blocked with validation error
            picker.year = 2020;
            wait(15);
            const schedBtn = findByName(picker, "scheduleBtn");
            verify(schedBtn);
            mouseClick(schedBtn, schedBtn.width / 2, schedBtn.height / 2, Qt.LeftButton);
            wait(20);
            compare(mailWin.scheduledEmails.length, 0);
            verify(picker.validationError.indexOf("future") >= 0);
            verify(picker.visible);

            // Set picker to a future year (2099) and click Schedule -> reaches MailWindow.scheduleEmail & Prefs
            picker.year = 2099;
            picker.month = 5;
            picker.selectedDay = 10;
            picker.hour12 = 9;
            picker.minute = 30;
            picker.isPM = false;
            wait(15);
            mouseClick(schedBtn, schedBtn.width / 2, schedBtn.height / 2, Qt.LeftButton);
            wait(25);
            compare(mailWin.scheduledEmails.length, 1);
            compare(mailWin.scheduledEmails[0].to, "dest@example.com");
            compare(mailWin.scheduledEmails[0].subject, "Launch Note");
            verify(mailWin.scheduledEmails[0].sendAt > Date.now());

            // 3. Remind Me Later… from MailWindow: past rejected, future succeeds, failure shows error toast
            mailWin.openRemindMeLater();
            wait(20);
            const remPicker = findByName(mailWin, "remindMeLaterSheet");
            verify(remPicker && remPicker.visible);
            remPicker.year = 2020;
            wait(15);
            const remBtn = findByName(remPicker, "scheduleBtn");
            mouseClick(remBtn, remBtn.width / 2, remBtn.height / 2, Qt.LeftButton);
            wait(20);
            compare(App.reminderCalls.length, 0);
            verify(remPicker.validationError.indexOf("future") >= 0);

            // Future date with backend success
            App.nextReminderOk = true;
            remPicker.year = 2099;
            remPicker.month = 6;
            remPicker.selectedDay = 15;
            wait(15);
            mouseClick(remBtn, remBtn.width / 2, remBtn.height / 2, Qt.LeftButton);
            wait(25);
            compare(App.reminderCalls.length, 1);
            compare(App.reminderCalls[0].subject, "Q4 Budget Review");
            verify(mailWin.remindToastText.indexOf("Reminder set:") >= 0);

            // Future date when backend save fails -> visible error toast!
            mailWin.openRemindMeLater();
            wait(20);
            App.nextReminderOk = false;
            remPicker.year = 2099;
            remPicker.month = 6;
            remPicker.selectedDay = 16;
            wait(15);
            mouseClick(remBtn, remBtn.width / 2, remBtn.height / 2, Qt.LeftButton);
            wait(25);
            compare(App.reminderCalls.length, 2);
            verify(mailWin.remindToastText.indexOf("Couldn’t save reminder") >= 0);

            mailWin.close();
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealMailWindow test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealMailWindowSendLaterAndRemindMe::test_past_blocked_future_scheduled_and_reminder_failure_reported()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    });
});
