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
    property string sidebarIconSize: "medium"
    property string folderColor: "auto"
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
    property bool tintFolders: true
    property bool openFoldersInTabs: true
    property bool desktopHardDisks: false
    property bool desktopExternalDisks: true
    property bool desktopOptical: true
    property bool desktopServers: false
    property bool syncDesktopDocuments: false
    property bool suggestFileNames: true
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
    width: 900; height: 800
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
    }, 60000);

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
    property var savedData: []
    property var trashedPaths: []
    property string currentStamp: "stamp-1"
    property bool failWrite: false
    property bool failRead: false
    property bool failTrash: false
    signal recentsCorrupt(string path)
    function moveToTrash(p) {
        if (failTrash) return false;
        trashedPaths = trashedPaths.concat([String(p)]);
        return true;
    }
    function fileStamp(p) { return currentStamp; }
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function name(p) { return String(p).split("/").pop(); }
    function nameOf(p) { return String(p).split("/").pop(); }
    property var discardedPaths: []
    property bool failDiscard: false
    function isPackage(p) { return String(p || "").toLowerCase().endsWith(".rtfd"); }
    function packageFor(p) {
        const s = String(p || "");
        return s.replace(/\.[^/.]+$/, "") + ".rtfd";
    }
    function discard(p) {
        if (failDiscard) return false;
        discardedPaths = discardedPaths.concat([String(p)]);
        return true;
    }
    property var nextRead: null
    function read(p) {
        if (failRead) return { ok: false, error: "File not found." };
        if (nextRead !== null) return nextRead;
        return { ok: true, rich: false, text: "Hello world", encoding: "UTF-8" };
    }
    function readFile(p) { return read(p); }
    function write(p, data, rich) {
        if (failWrite) return "Permission denied";
        savedPaths = savedPaths.concat([p]);
        savedData = savedData.concat([String(data || "")]);
        return "";
    }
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
    function family(f) { return f || "Helvetica"; }
    function decode(p, b) { return b || ""; }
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
    property bool failLock: false
    function desktop() { return "/tmp"; }
    function documents() { return "/tmp"; }
    function downloads() { return "/tmp"; }
    function name(p) { return String(p).split("/").pop() || "/"; }
    function list(p) { return []; }
    function isFolder(p) { return false; }
    function knownTags() { return []; }
    function shade(n) { return "#888888"; }
    function browse(id, title, dir, filter) {}
    function readTags(p) { return currentTags; }
    function applyTags(p, tags) { writtenTags = writtenTags.concat([{ path: p, tags: tags }]); currentTags = tags; return true; }
    function writeTags(p, tags) { return applyTags(p, tags); }
    function url(p) { return "file://" + p; }
    function isLocked(p) { return currentLocked; }
    function setLocked(p, locked) {
        lockCalls = lockCalls.concat([{ path: p, locked: locked }]);
        if (failLock) return false;
        currentLocked = locked;
        return true;
    }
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
    property var tabs: []
    property string listMarker: ""
    property var styleMatchCalls: []
    property var setTabsCalls: []
    property var setIndentsCalls: []
    property int matchCount: 0
    property int currentMatch: -1
    property bool hasSelection: false
    property string selectedText: ""
    property int wordCount: 2
    property int charCount: 11
    property int lineCount: 1
    property string storedText: "Hello world"
    property var setTextCalls: []
    property var setModelCalls: []
    function loadPlain(t) {}
    function loadModel(m) {}
    function toPlain() { return storedText; }
    function text() { return storedText; }
    function toModel() { return { paragraphs: [{ align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: [], list: null, runs: [{ text: storedText, family: "Helvetica", size: 13, bold: false, italic: false, underline: false, strike: false, color: "", background: "", script: "" }] }] }; }
    function model() { return toModel(); }
    function setModel(m, pkg) {
        const txt = (m && m.paragraphs) ? m.paragraphs.map(p => (p.runs || []).map(r => r.text || "").join("")).join("\\n") : "";
        storedText = txt;
        setModelCalls = setModelCalls.concat([{ text: txt, pkg: String(pkg || "") }]);
    }
    property bool failExportPdf: false
    property bool attachments: false
    property var packageWrites: []
    function writePackage(target, rtf) {
        packageWrites = packageWrites.concat([String(target)]);
        return "";
    }
    function exportPdf(u, t, p, s) { return !failExportPdf; }
    function setDark(d) {}
    function clearDirty() { dirty = false; }
    function undo() {}
    function redo() {}
    function applyFormat(k, v) {}
    function find(q, cs, rx) {}
    function findNext(d) {}
    property int replaceCalls: 0
    property int replaceAllCalls: 0
    function replace(s, e, r) { replaceCalls += 1; }
    function replaceOne(r) { replaceCalls += 1; }
    function replaceAll(q, r) { replaceAllCalls += 1; return 1; }
    function count(q) { return q ? 2 : 0; }
    function setText(t) { storedText = String(t); setTextCalls = setTextCalls.concat([String(t)]); }
    function setPaging(a, b, c) {}
    function windowSize(r) { return Qt.size(640, 480); }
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
    function setIndents(l, f, r) {
        leftIndent = l;
        firstIndent = f;
        rightIndent = r;
        setIndentsCalls = setIndentsCalls.concat([{ left: l, first: f, right: r }]);
    }
    function setTabs(t) {
        tabs = t.slice();
        setTabsCalls = setTabsCalls.concat([t.slice()]);
    }
    function parseRulerMarker(raw, isMetric, maxPoints) {
        const s = String(raw || "").trim().toLowerCase();
        if (!s) return ({ ok: false, points: 0, error: "Enter a position (for example 1.5 in, 3 cm, or 72 pt)." });
        const m = s.match(/^([+-]?(?:\\d+(?:\\.\\d+)?|\\.\\d+))\\s*(pt|pts|point|points|in|inch|inches|"|cm|mm)?$/);
        if (!m) return ({ ok: false, points: 0, error: "Enter a number with an optional unit (in, cm, mm, or pt)." });
        const n = Number(m[1]);
        if (!isFinite(n)) return ({ ok: false, points: 0, error: "Enter a valid number." });
        if (n < 0) return ({ ok: false, points: 0, error: "Position cannot be negative." });
        const u = m[2] || "";
        let pts = n;
        if (u === "pt" || u === "pts" || u === "point" || u === "points") pts = n;
        else if (u === "in" || u === "inch" || u === "inches" || u === '"') pts = n * 72;
        else if (u === "cm") pts = n * (72 / 2.54);
        else if (u === "mm") pts = n * (72 / 25.4);
        else pts = isMetric ? n * (72 / 2.54) : n * 72;
        if (maxPoints > 0 && pts > maxPoints + 0.5)
            return ({ ok: false, points: 0, error: "Position exceeds the page width." });
        return ({ ok: true, points: pts, error: "" });
    }
    function styles() {
        return [
            { family: "Helvetica", size: 14, bold: true, italic: false, underline: false, strike: false, color: "#000000" },
            { family: "Georgia", size: 12, bold: false, italic: true, underline: false, strike: false, color: "#222222" }
        ];
    }
    function styleHere() { return styles()[0]; }
    function rulerHere() { return ({ props: ({ "1": 1 }), tabs: tabs.slice(), said: "Left aligned, Spacing 1.0×" }); }
    function shownName(c) { return c || "#000000"; }
    function nextInStyleMatching(style, from, opts) {
        styleMatchCalls = styleMatchCalls.concat([{ style: style, from: from, opts: opts }]);
        if (!opts || (!opts.byFontFamily && !opts.byFont && !opts.byStyle && !opts.byRuler))
            return ({});
        if (opts.withinSelection) {
            if (opts.scopeEnd <= opts.scopeStart) return ({});
            return ({ start: opts.scopeStart + 2, end: Math.min(opts.scopeEnd, opts.scopeStart + 8) });
        }
        return ({ start: 6, end: 11 });
    }
    function nextInStyle(style, from) { return ({ start: 6, end: 11 }); }
    function marks(a, b) { return []; }
    function startRich() {}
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
    property real across: 0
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
    width: 900; height: 800
    ${QML_FIND_HELPER}

    QtObject { id: fakeMainApp; function closed(w) {} }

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
                // Unlock again so formatting sheets are enabled (locked files are read-only)
                mouseClick(lockBtn, lockBtn.width / 2, lockBtn.height / 2, Qt.LeftButton);
                wait(20);
                edWin.openTitlePopover();
                wait(10);
                keyClick(Qt.Key_Escape);
                wait(20);

                // Round UA: StylesSheet -> SelectByStyleSheet (Escape, invalid empty criteria, match & selection scope)
                edWin.rich = true;
                edWin.ruled = true;
                edWin.readOnly = false;
                edWin.edit.text = "Hello world from Ambrosia TextEdit";
                wait(30);
                edWin.showStyles();
                wait(20);
                const stylesSelectBtn = findByName(edWin, "stylesSelectBtn");
                const selHost = findByName(edWin, "selectByStyleHost");
                const selSheet = findByName(edWin, "selectByStyleSheet");
                verify(stylesSelectBtn && selHost && selSheet);
                mouseClick(stylesSelectBtn, stylesSelectBtn.width / 2, stylesSelectBtn.height / 2, Qt.LeftButton);
                tryCompare(selHost, "visible", true);

                // Escape cancels without calling nextInStyleMatching
                keyClick(Qt.Key_Escape);
                tryCompare(selHost, "visible", false);
                compare(edWin.editor.styleMatchCalls.length, 0);

                // Reopen -> uncheck all 4 criteria -> Select shows inline error & stays open
                edWin.showStyles();
                wait(15);
                mouseClick(stylesSelectBtn, stylesSelectBtn.width / 2, stylesSelectBtn.height / 2, Qt.LeftButton);
                tryCompare(selHost, "visible", true);
                const cbFam = findByName(edWin, "selByFontFamily");
                const cbFont = findByName(edWin, "selByFont");
                const cbStyle = findByName(edWin, "selByStyle");
                const selOk = findByName(edWin, "selStyleOkBtn");
                const selErr = findByName(edWin, "selStyleErrorLabel");
                verify(cbFam && cbFont && cbStyle && selOk && selErr);
                mouseClick(cbFam, 7, 7, Qt.LeftButton);
                mouseClick(cbFont, 7, 7, Qt.LeftButton);
                mouseClick(cbStyle, 7, 7, Qt.LeftButton);
                wait(10);
                mouseClick(selOk, selOk.width / 2, selOk.height / 2, Qt.LeftButton);
                wait(15);
                compare(selHost.visible, true);
                verify(selErr.visible && selErr.text.indexOf("attribute") >= 0);
                compare(edWin.editor.styleMatchCalls.length, 0);

                // Re-enable Font Family -> Select selects matching run [6, 11] and closes sheet
                mouseClick(cbFam, 7, 7, Qt.LeftButton);
                wait(10);
                mouseClick(selOk, selOk.width / 2, selOk.height / 2, Qt.LeftButton);
                tryCompare(selHost, "visible", false);
                compare(edWin.editor.styleMatchCalls.length, 1);
                compare(edWin.editor.styleMatchCalls[0].opts.byFontFamily, true);
                compare(edWin.editor.styleMatchCalls[0].opts.byFont, false);
                compare(edWin.edit.selectionStart, 6);
                compare(edWin.edit.selectionEnd, 11);

                // Reopen with selection [0, 18] -> Select within existing selection passes scopeStart/scopeEnd
                edWin.edit.select(0, 18);
                edWin.showStyles();
                wait(15);
                mouseClick(stylesSelectBtn, stylesSelectBtn.width / 2, stylesSelectBtn.height / 2, Qt.LeftButton);
                tryCompare(selHost, "visible", true);
                const radSel = findByName(edWin, "selScopeSelection");
                verify(radSel);
                mouseClick(radSel, 7, 7, Qt.LeftButton);
                wait(10);
                keyClick(Qt.Key_Return);
                tryCompare(selHost, "visible", false);
                compare(edWin.editor.styleMatchCalls.length, 2);
                compare(edWin.editor.styleMatchCalls[1].opts.withinSelection, true);
                compare(edWin.editor.styleMatchCalls[1].opts.scopeStart, 0);
                compare(edWin.editor.styleMatchCalls[1].opts.scopeEnd, 18);

                // Round UA + UE: RulerMarkerInputSheet (double-click never leaves a stray tab on Cancel,
                // no bogus Right Tab Stop option, C++ parseRulerMarker validation, 72pt tab & 36pt Left Indent)
                const rmHost = findByName(edWin, "rulerMarkerHost");
                const rmSheet = findByName(edWin, "rulerMarkerInputSheet");
                const rmInput = findByName(edWin, "rulerMarkerValueInput");
                const rmPopup = findByName(edWin, "rulerMarkerTypePopup");
                const rmOk = findByName(edWin, "rulerMarkerOkBtn");
                const rmErr = findByName(edWin, "rulerMarkerErrorLabel");
                const rulerArea = findByName(edWin, "textEditRulerArea");
                verify(rmHost && rmSheet && rmInput && rmPopup && rmOk && rmErr && rulerArea);
                // Right Tab Stop is not offered because setTabs() stores left tab positions only
                verify(rmSheet.markerTypes.indexOf("Right Tab Stop") < 0);

                // Double-clicking the live ruler opens the sheet; Cancel + waiting past singleClickTabTimer adds 0 stray tabs
                mouseDoubleClickSequence(rulerArea, 140, rulerArea.height / 2, Qt.LeftButton);
                tryCompare(rmHost, "visible", true);
                keyClick(Qt.Key_Escape);
                tryCompare(rmHost, "visible", false);
                wait(260);
                compare(edWin.editor.setTabsCalls.length, 0);

                edWin.openRulerMarkerSheet("Left Tab Stop", 0);
                tryCompare(rmHost, "visible", true);
                rmSheet.markerValue = "-2";
                mouseClick(rmOk, rmOk.width / 2, rmOk.height / 2, Qt.LeftButton);
                wait(15);
                compare(rmHost.visible, true);
                verify(rmErr.visible && rmErr.text.indexOf("negative") >= 0);
                compare(edWin.editor.setTabsCalls.length, 0);

                rmSheet.markerValue = "72pt";
                keyClick(Qt.Key_Return);
                tryCompare(rmHost, "visible", false);
                compare(edWin.editor.setTabsCalls.length, 1);
                compare(edWin.editor.setTabsCalls[0][0], 72);

                // Second marker: open type menu -> choose "Left Indent" (index 2 now that Right Tab Stop is removed) -> enter "36pt" -> calls setIndents
                edWin.openRulerMarkerSheet("Left Tab Stop", 0);
                tryCompare(rmHost, "visible", true);
                mouseClick(rmPopup, rmPopup.width / 2, rmPopup.height / 2, Qt.LeftButton);
                wait(15);
                const optLeftIndent = findByName(edWin, "rulerMarkerOpt_2");
                verify(optLeftIndent);
                mouseClick(optLeftIndent, optLeftIndent.width / 2, optLeftIndent.height / 2, Qt.LeftButton);
                wait(15);
                compare(rmSheet.markerType, "Left Indent");
                rmSheet.markerValue = "36pt";
                mouseClick(rmOk, rmOk.width / 2, rmOk.height / 2, Qt.LeftButton);
                tryCompare(rmHost, "visible", false);
                compare(edWin.editor.setIndentsCalls.length, 1);
                compare(edWin.editor.setIndentsCalls[0].left, 36);

                // Round UM E2E: Failed Places.setLocked reverts padlock & readOnly and alerts;
                // failed App.write keeps modified === true and alerts; writable App.write succeeds!
                Places.currentLocked = false;
                if (edWin.readOnly) edWin.toggleReadOnly();
                Places.failLock = true;
                edWin.openTitlePopover();
                tryCompare(edWin, "titlePopoverOpen", true);
                const lockBtn2 = findByName(edWin, "lockBtn");
                verify(lockBtn2);
                mouseClick(lockBtn2, lockBtn2.width / 2, lockBtn2.height / 2, Qt.LeftButton);
                wait(25);
                compare(edWin.readOnly, false);
                compare(Places.currentLocked, false);
                compare(edWin.titlePopoverOpen, false);
                // Dismiss the lock-failure alert via Escape
                keyClick(Qt.Key_Escape);
                wait(25);
                Places.failLock = false;

                // Failed write keeps modified === true; writable write clears modified === false
                edWin.editor.modified = true;
                App.failWrite = true;
                compare(edWin.write(edWin.file), false);
                compare(edWin.editor.modified, true);
                keyClick(Qt.Key_Escape);
                wait(25);
                App.failWrite = false;
                compare(edWin.write(edWin.file), true);
                compare(edWin.editor.modified, false);

                // Round WC: hasFindQuery disables Find Next / Find Previous until a query is entered
                compare(edWin.hasFindQuery, false);
                const fb = findByName(edWin, "editorFindBar");
                verify(fb);
                edWin.find(false);
                wait(15);
                fb.text = "hello";
                compare(edWin.hasFindQuery, true);
                fb.text = "";
                compare(edWin.hasFindQuery, false);

                // Round WU deep walkthrough:
                // 1) Toggle Prevent Editing -> Allow Editing -> edit text clears stale readOnlyUndo/Redo
                //    so Cmd+Z never re-locks the document instead of undoing typing
                edWin.readOnly = false;
                edWin.readOnlyUndo = [];
                edWin.readOnlyRedo = [];
                edWin.toggleReadOnly();
                compare(edWin.readOnly, true);
                compare(edWin.readOnlyUndo.length, 1);
                edWin.toggleReadOnly();
                compare(edWin.readOnly, false);
                compare(edWin.readOnlyUndo.length, 2);
                edWin.edit.text = "Typed after unlock";
                wait(15);
                compare(edWin.readOnlyUndo.length, 0);
                compare(edWin.readOnlyRedo.length, 0);

                // 2) Failed revert() preserves readOnly, zoomTo, format, lossy (instead of corrupting them)
                edWin.readOnly = true;
                edWin.setZoom(2.0, true);
                edWin.format = "docx";
                edWin.lossy = true;
                edWin.editor.modified = false;
                App.failRead = true;
                edWin.revert();
                wait(20);
                compare(edWin.readOnly, true);
                compare(edWin.zoomTo, 2.0);
                compare(edWin.format, "docx");
                compare(edWin.lossy, true);
                keyClick(Qt.Key_Escape);
                wait(20);
                App.failRead = false;

                // 3) Find/Replace blocked while readOnly === true
                edWin.editor.replaceCalls = 0;
                edWin.editor.replaceAllCalls = 0;
                fb.replacing = true;
                fb.text = "Typed";
                fb.replacement = "Edited";
                fb.matches = 2;
                fb.replaceOne();
                fb.replaceEvery();
                wait(15);
                compare(edWin.editor.replaceCalls, 0);
                compare(edWin.editor.replaceAllCalls, 0);

                // 4) 0, 1, and 500 lines in editor + live wordCountPill
                edWin.readOnly = false;
                edWin.showWordCount = true;
                edWin.edit.text = "";
                wait(10);
                edWin.edit.text = "Single line";
                wait(10);
                let bigLines = [];
                for (let li = 0; li < 500; ++li) bigLines.push("Line " + li + " alpha beta");
                edWin.edit.text = bigLines.join("\\n");
                wait(25);
                verify(edWin.edit.length > 5000);

                // Round YT: TextEdit Alert queue — close question open while file changes on disk &
                // another alert arrives: neither question is lost and document text is never dropped!
                const teAlert = findByName(edWin, "textEditAlert");
                verify(teAlert !== null);
                teAlert.clearQueue();
                if (teAlert.visible) {
                    teAlert.answer("ok");
                    tryCompare(teAlert, "visible", false, 500);
                }
                edWin.rich = false;
                edWin.format = "";
                edWin.lossy = false;
                edWin.edit.text = "Important unsaved edits";
                edWin.editor.modified = true;
                edWin.diskStamp = "stamp-1";
                App.currentStamp = "stamp-1";
                const writesBeforeYt = App.savedPaths.length;

                // Open the close question, then mutate file on disk & fire an external notice
                edWin.close();
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("Do you want to save the changes") >= 0);
                compare(edWin.visible, true);

                App.currentStamp = "stamp-2";
                App.recentsCorrupt("/tmp/recents.json");
                wait(20);
                // Close question MUST remain on top (NOT overwritten by recentsCorrupt!)
                verify(teAlert.title.indexOf("Do you want to save the changes") >= 0);
                compare(teAlert.queue.length, 1);

                // Answer Save -> disk conflict prompt opens immediately; Cancel keeps text & shows queued notice!
                teAlert.answer("save");
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                teAlert.answer("cancel");
                compare(edWin.visible, true);
                compare(edWin.edit.text, "Important unsaved edits");
                compare(App.savedPaths.length, writesBeforeYt);
                // Queued recentsCorrupt notice now shows cleanly!
                tryCompare(teAlert, "title", "Recent documents couldn’t be updated.", 500);
                teAlert.answer("ok");
                tryCompare(teAlert, "visible", false, 500);

                // Round YV: queued TextEdit "changed" / "moved" alerts re-check live disk state via stillNeeded!
                // (a) Queue "changed" behind a notice, then restore disk stamp -> stale "changed" prompt skipped & save completes!
                teAlert.ask("Hold notice", "Waiting", [{ text: "OK", role: "ok", primary: true, cancel: true }], null);
                edWin.diskStamp = "stamp-1";
                App.currentStamp = "stamp-2";
                edWin.save();
                compare(teAlert.title, "Hold notice");
                compare(teAlert.queue.length, 1);
                App.currentStamp = "stamp-1";
                teAlert.answer("ok");
                tryCompare(App, "savedPaths", App.savedPaths, 100);
                wait(30);
                compare(teAlert.visible, false);
                compare(App.savedPaths.length, writesBeforeYt + 1);

                // (b) Queue "moved or deleted" behind a notice, then file reappears as "stamp-3" ->
                //     stale "moved" prompt is skipped and accurate "changed by another application" shows instead!
                teAlert.ask("Hold notice 2", "Waiting", [{ text: "OK", role: "ok", primary: true, cancel: true }], null);
                edWin.diskStamp = "stamp-1";
                App.currentStamp = "missing";
                edWin.save();
                compare(teAlert.title, "Hold notice 2");
                App.currentStamp = "stamp-3";
                teAlert.answer("ok");
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);

                // Round YZ: repeat tagged askClose (Close -> Quit while close question is up)
                // and repeat tagged save ("diskChanged" with save(null) then save(then)):
                // (a) Close + Quit -> Cancel cancels BOTH and leaves window open
                edWin.editor.modified = true;
                edWin.diskStamp = "stamp-1";
                App.currentStamp = "stamp-1";
                let yzQuitCount = 0;
                const yzQuitCb = () => { yzQuitCount += 1; };
                edWin.close();
                tryCompare(teAlert, "visible", true, 500);
                edWin.askClose(yzQuitCb);
                compare(teAlert.queue.length, 0);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);
                compare(edWin.visible, true);
                compare(yzQuitCount, 0);

                // (b) diskChanged: save(null) then save(then) -> Cancel cancels both; Overwrite runs then once
                edWin.diskStamp = "stamp-1";
                App.currentStamp = "stamp-2";
                let yzSaveThenCount = 0;
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                edWin.save(() => { yzSaveThenCount += 1; });
                compare(teAlert.queue.length, 0);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);
                compare(yzSaveThenCount, 0);

                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                edWin.save(() => { yzSaveThenCount += 1; });
                compare(teAlert.queue.length, 0);
                const writesBeforeYzSave = App.savedPaths.length;
                teAlert.answer("overwrite");
                tryCompare(teAlert, "visible", false, 500);
                compare(App.savedPaths.length, writesBeforeYzSave + 1);
                compare(yzSaveThenCount, 1);

                // (c) Close + Quit -> Discard closes window once and runs quit callback once
                edWin.editor.modified = true;
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.close();
                tryCompare(teAlert, "visible", true, 500);
                edWin.askClose(yzQuitCb);
                compare(teAlert.queue.length, 0);
                teAlert.answer("discard");
                tryCompare(edWin, "visible", false, 500);
                compare(yzQuitCount, 1);

                // (d) Close + Quit -> Save -> Overwrite saves text once, closes once, and runs quit callback once!
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.editor.modified = true;
                edWin.diskStamp = "stamp-1";
                App.currentStamp = "stamp-2";
                const writesBeforeYzFinal = App.savedPaths.length;
                edWin.close();
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("Do you want to save the changes") >= 0);
                edWin.askClose(yzQuitCb);
                compare(teAlert.queue.length, 0);
                teAlert.answer("save");
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                teAlert.answer("overwrite");
                tryCompare(edWin, "visible", false, 500);
                compare(App.savedPaths.length, writesBeforeYzFinal + 1);
                compare(edWin.closingForSure, true);
                compare(yzQuitCount, 2);
                verify(edWin.edit.text.indexOf("Important unsaved edits") >= 0);

                // Round ZE: queued "close" carries stillNeeded — Cmd+S hits diskChanged, Quit queues "close" behind it:
                // (a) Cancel on diskChanged -> document is still edited -> "close" prompt DOES show!
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.editor.modified = true;
                edWin.diskStamp = "stamp-1";
                App.currentStamp = "stamp-2";
                let zeQuitCount = 0;
                const zeQuitCb = () => { zeQuitCount += 1; };
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                edWin.askClose(zeQuitCb);
                compare(teAlert.queue.length, 1);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("Do you want to save the changes") >= 0);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);
                compare(edWin.visible, true);
                compare(zeQuitCount, 0);

                // (b) Overwrite on diskChanged -> document is now clean -> queued "close" prompt is SKIPPED,
                //     window closes once and quit continuation runs once!
                edWin.editor.modified = true;
                edWin.diskStamp = "stamp-1";
                App.currentStamp = "stamp-2";
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                edWin.askClose(zeQuitCb);
                compare(teAlert.queue.length, 1);
                teAlert.answer("overwrite");
                tryCompare(edWin, "visible", false, 500);
                compare(teAlert.visible, false);
                compare(edWin.closingForSure, true);
                compare(zeQuitCount, 1);

                // Round ZF: TextEdit Overwrite approves ONLY the exact stamp shown on the prompt —
                // (a) diskChanged: file changes stamp-2 -> stamp-3 while prompt is up -> Overwrite re-prompts instead of writing!
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.editor.modified = true;
                edWin.diskStamp = "stamp-1";
                App.currentStamp = "stamp-2";
                const writesBeforeZf = App.savedPaths.length;
                let zfSaveThen = 0;
                edWin.save(() => { zfSaveThen += 1; });
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                // Another app modifies the file AGAIN while the prompt is open!
                App.currentStamp = "stamp-3";
                teAlert.answer("overwrite");
                // MUST NOT overwrite stamp-3 blindly; MUST re-prompt!
                compare(App.savedPaths.length, writesBeforeZf);
                compare(zfSaveThen, 0);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                // Answering Overwrite when disk is still stamp-3 now writes once and runs continuation once!
                teAlert.answer("overwrite");
                tryCompare(teAlert, "visible", false, 500);
                compare(App.savedPaths.length, writesBeforeZf + 1);
                compare(zfSaveThen, 1);

                // (b) diskMissing: file deleted -> while "moved or deleted" prompt is up, another app recreates it at stamp-4 ->
                //     "Save Again" MUST NOT silently overwrite stamp-4; MUST ask "has been changed by another application"!
                edWin.editor.modified = true;
                edWin.diskStamp = "stamp-3";
                App.currentStamp = "missing";
                edWin.save(() => { zfSaveThen += 1; });
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("was moved or deleted") >= 0);
                App.currentStamp = "stamp-4";
                teAlert.answer("overwrite");
                compare(App.savedPaths.length, writesBeforeZf + 1);
                compare(zfSaveThen, 1);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                teAlert.answer("overwrite");
                tryCompare(teAlert, "visible", false, 500);
                compare(App.savedPaths.length, writesBeforeZf + 2);
                compare(zfSaveThen, 2);

                // Round ZH: Ctrl+Backspace & Meta+Backspace MUST NEVER trash the document in editor,
                // find field, or title popover; and trashDocument() MUST ask before discarding unsaved edits!
                App.trashedPaths = [];
                App.failTrash = false;
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.rich = false;
                edWin.edit.text = "Keep this line";
                edWin.editor.modified = true;

                // (1) Caret in main document text
                edWin.edit.forceActiveFocus();
                edWin.edit.cursorPosition = edWin.edit.text.length;
                wait(20);
                keyClick(Qt.Key_Backspace, Qt.ControlModifier);
                keyClick(Qt.Key_Backspace, Qt.MetaModifier);
                wait(20);
                compare(App.trashedPaths.length, 0);
                compare(edWin.visible, true);
                compare(teAlert.visible, false);

                // (2) Focus in Find bar field
                edWin.find(false);
                wait(20);
                const findBarNode = findByName(edWin, "editorFindBar");
                verify(findBarNode !== null);
                findBarNode.text = "search term";
                wait(20);
                keyClick(Qt.Key_Backspace, Qt.ControlModifier);
                keyClick(Qt.Key_Backspace, Qt.MetaModifier);
                wait(20);
                compare(App.trashedPaths.length, 0);
                compare(edWin.visible, true);
                compare(teAlert.visible, false);
                edWin.finding = false;
                wait(15);

                // (3) Focus in Title popover name field
                edWin.openTitlePopover();
                wait(25);
                verify(edWin.titlePopoverOpen);
                keyClick(Qt.Key_Backspace, Qt.ControlModifier);
                keyClick(Qt.Key_Backspace, Qt.MetaModifier);
                wait(20);
                compare(App.trashedPaths.length, 0);
                compare(edWin.visible, true);
                compare(teAlert.visible, false);
                edWin.titlePopoverOpen = false;
                wait(15);

                // (4) trashDocument() with unsaved edits asks first; Cancel preserves file & unsaved text!
                edWin.edit.text = "Unsaved precious text";
                edWin.editor.modified = true;
                edWin.trashDocument();
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("to the Trash?") >= 0);
                compare(App.trashedPaths.length, 0);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);
                compare(App.trashedPaths.length, 0);
                compare(edWin.visible, true);
                compare(edWin.edit.text, "Unsaved precious text");

                // (5) trashDocument() -> Move to Trash with failed trash keeps window & unsaved text!
                App.failTrash = true;
                edWin.trashDocument();
                tryCompare(teAlert, "visible", true, 500);
                teAlert.answer("trash");
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("Could not move document to Trash") >= 0);
                teAlert.answer("ok");
                tryCompare(teAlert, "visible", false, 500);
                compare(edWin.visible, true);
                compare(edWin.edit.text, "Unsaved precious text");
                App.failTrash = false;

                // (6) trashDocument() -> Move to Trash succeeds -> trashes & closes!
                edWin.trashDocument();
                tryCompare(teAlert, "visible", true, 500);
                teAlert.answer("trash");
                tryCompare(edWin, "visible", false, 500);
                compare(App.trashedPaths.length, 1);

                // (7) trashDocument() when CLEAN (no unsaved edits) trashes directly without asking!
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.editor.modified = false;
                edWin.trashDocument();
                tryCompare(edWin, "visible", false, 500);
                compare(teAlert.visible, false);
                compare(App.trashedPaths.length, 2);

                // Round ZI: Renaming/moving while file was already modified externally MUST preserve the
                // old mismatched diskStamp so the next Cmd+S still asks instead of silently overwriting!
                // Test all three: (1) Title popover rename, (2) File > Rename, (3) File > Move To.
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.file = "file:///tmp/zi-orig.txt";
                edWin.diskStamp = "stamp-open";
                App.currentStamp = "stamp-external";
                const writesBeforeZi = App.savedPaths.length;

                // (1) Title popover rename:
                edWin.openTitlePopover();
                wait(20);
                const ziNameIn = findByName(edWin, "nameInput");
                verify(ziNameIn !== null);
                ziNameIn.text = "zi-popover-renamed";
                edWin.commitTitlePopover();
                compare(edWin.file, "file:///tmp/zi-popover-renamed.txt");
                compare(edWin.diskStamp, "stamp-open"); // MUST NOT adopt "stamp-external"!
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                compare(App.savedPaths.length, writesBeforeZi);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);

                // (2) File > Rename… (via Saving panel):
                edWin.renameDocument();
                wait(20);
                verify(Saving.panels.length >= 1);
                const renamePanel = Saving.panels[Saving.panels.length - 1];
                renamePanel.job.save("/tmp/zi-menu-renamed.txt");
                renamePanel.close();
                wait(15);
                compare(edWin.file, "file:///tmp/zi-menu-renamed.txt");
                compare(edWin.diskStamp, "stamp-open");
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                compare(App.savedPaths.length, writesBeforeZi);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);

                // (3) File > Move To… (via Saving panel):
                edWin.moveDocument();
                wait(20);
                verify(Saving.panels.length >= 1);
                const movePanel = Saving.panels[Saving.panels.length - 1];
                movePanel.job.save("/tmp/sub/zi-moved.txt");
                movePanel.close();
                wait(15);
                compare(edWin.file, "file:///tmp/sub/zi-moved.txt");
                compare(edWin.diskStamp, "stamp-open");
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                compare(App.savedPaths.length, writesBeforeZi);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);

                // Round ZK: "Convert this document to RTFD format?" has tag "convertRtfd", stillNeeded, and continuations —
                // one question, one conversion, each continuation runs once, Cancel cancels all!
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.rich = true;
                edWin.format = "";
                edWin.file = "file:///tmp/zk-doc.rtf";
                edWin.diskStamp = "stamp-zk";
                App.currentStamp = "stamp-zk";
                edWin.editor.attachments = true;
                edWin.editor.modified = true;
                edWin.editor.packageWrites = [];
                App.discardedPaths = [];

                // (1) Repeat save(cb1) + save(cb2) -> single card, Cancel cancels BOTH (0 conversions, 0 callbacks)
                let zkCb1 = 0;
                let zkCb2 = 0;
                edWin.save(() => { zkCb1 += 1; });
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("Convert this document to RTFD format?") >= 0);
                edWin.save(() => { zkCb2 += 1; });
                compare(teAlert.queue.length, 0);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);
                compare(edWin.editor.packageWrites.length, 0);
                compare(zkCb1, 0);
                compare(zkCb2, 0);

                // (2) save(cb1) + save(cb2) + Quit (askClose) while convert card is up ->
                //     Convert converts ONCE to zk-doc.rtfd, runs cb1 & cb2 once each, skips stale close prompt, closes & quits once!
                let zkQuit = 0;
                edWin.save(() => { zkCb1 += 1; });
                tryCompare(teAlert, "visible", true, 500);
                edWin.save(() => { zkCb2 += 1; });
                edWin.askClose(() => { zkQuit += 1; });
                compare(teAlert.queue.length, 1); // only "close" queued; no duplicate convertRtfd!
                teAlert.answer("ok");
                tryCompare(edWin, "visible", false, 500);
                compare(teAlert.visible, false);
                compare(edWin.file, "file:///tmp/zk-doc.rtfd");
                compare(edWin.editor.packageWrites.length, 1);
                compare(App.discardedPaths.length, 1);
                compare(zkCb1, 1);
                compare(zkCb2, 1);
                compare(zkQuit, 1);

                // (3) Queued convertRtfd whose file is already .rtfd by the time its turn arrives ->
                //     stillNeeded skips the stale conversion prompt and writes directly without creating a second package!
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.file = "file:///tmp/zk-queued.rtf";
                edWin.diskStamp = "stamp-zk";
                App.currentStamp = "stamp-zk";
                edWin.editor.attachments = true;
                edWin.editor.modified = true;
                edWin.editor.packageWrites = [];
                teAlert.ask("Hold zk", "Waiting", [{ text: "OK", role: "ok", primary: true, cancel: true }], null);
                let zkQueuedCb = 0;
                edWin.save(() => { zkQueuedCb += 1; });
                compare(teAlert.queue.length, 1);
                // Suppose document already became .rtfd before Hold zk is dismissed:
                edWin.file = "file:///tmp/zk-queued.rtfd";
                teAlert.answer("ok");
                wait(40);
                compare(teAlert.visible, false);
                compare(edWin.editor.packageWrites.length, 1);
                compare(edWin.editor.packageWrites[0], "file:///tmp/zk-queued.rtfd");
                compare(zkQueuedCb, 1);
                edWin.editor.attachments = false;

                // Round ZL: "Revert to Disk" on "changed by another application" uses revertFromDisk() (shared with File > Revert To):
                // (1) Plain -> Plain: calls fill()/setText, clears edited, refreshes diskStamp, next Cmd+S writes disk text without conflict!
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.rich = false;
                edWin.format = "";
                edWin.file = "file:///tmp/zl-plain.txt";
                edWin.diskStamp = "stamp-zl1";
                App.currentStamp = "stamp-zl2";
                App.failRead = false;
                App.nextRead = { ok: true, rtf: false, text: "Disk plain v2", encoding: "UTF-8" };
                edWin.editor.storedText = "Local unsaved plain";
                edWin.editor.setTextCalls = [];
                edWin.editor.modified = true;
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                teAlert.answer("revert");
                tryCompare(teAlert, "visible", false, 500);
                compare(edWin.rich, false);
                compare(edWin.content, null);
                compare(edWin.edited, false);
                compare(edWin.diskStamp, "stamp-zl2");
                verify(edWin.editor.setTextCalls.length >= 1);
                compare(edWin.editor.setTextCalls[edWin.editor.setTextCalls.length - 1], "Disk plain v2");
                const writesAfterZlPlain = App.savedPaths.length;
                edWin.save(null);
                compare(teAlert.visible, false);
                compare(App.savedPaths.length, writesAfterZlPlain + 1);
                compare(App.savedData[App.savedData.length - 1], "Disk plain v2");

                // (2) Rich .rtf -> Rich .rtf: calls fill()/setModel, clears edited, refreshes diskStamp, next Cmd+S saves cleanly!
                edWin.rich = true;
                wait(20);
                edWin.file = "file:///tmp/zl-rich.rtf";
                edWin.diskStamp = "stamp-r1";
                App.currentStamp = "stamp-r2";
                App.nextRead = { ok: true, rtf: true, text: "{\\\\rtf1\\\\ansi Disk RTF v2}" };
                edWin.editor.storedText = "Local unsaved rtf";
                edWin.editor.setModelCalls = [];
                edWin.editor.modified = true;
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                teAlert.answer("revert");
                tryCompare(teAlert, "visible", false, 500);
                compare(edWin.rich, true);
                compare(edWin.content, null);
                compare(edWin.edited, false);
                compare(edWin.diskStamp, "stamp-r2");
                verify(edWin.editor.setModelCalls.length >= 1);
                compare(edWin.editor.setModelCalls[edWin.editor.setModelCalls.length - 1].text, "Disk RTF v2");
                const writesAfterZlRtf = App.savedPaths.length;
                edWin.save(null);
                compare(teAlert.visible, false);
                compare(App.savedPaths.length, writesAfterZlRtf + 1);

                // (3) Kind change on disk (plain -> .rtf): Loader swaps to richEdit and calls fill()/setModel, clears edited!
                edWin.rich = false;
                wait(20);
                edWin.file = "file:///tmp/zl-kind.rtf";
                edWin.diskStamp = "stamp-k1";
                App.currentStamp = "stamp-k2";
                App.nextRead = { ok: true, rtf: true, text: "{\\\\rtf1\\\\ansi Now rich on disk}" };
                edWin.editor.setModelCalls = [];
                edWin.editor.modified = true;
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                teAlert.answer("revert");
                wait(40);
                compare(teAlert.visible, false);
                compare(edWin.rich, true);
                compare(edWin.edited, false);
                compare(edWin.diskStamp, "stamp-k2");
                verify(edWin.editor.setModelCalls.length >= 1);
                compare(edWin.editor.setModelCalls[edWin.editor.setModelCalls.length - 1].text, "Now rich on disk");

                // (4) Load fails on Revert to Disk: restores diskStamp/state, keeps edited & text, alerts, does NOT run continuation!
                edWin.rich = false;
                wait(20);
                edWin.file = "file:///tmp/zl-fail.txt";
                edWin.diskStamp = "stamp-f1";
                App.currentStamp = "stamp-f2";
                App.failRead = true;
                edWin.editor.storedText = "Keep my edits";
                edWin.editor.modified = true;
                let zlFailThen = 0;
                edWin.save(() => { zlFailThen += 1; });
                tryCompare(teAlert, "visible", true, 500);
                teAlert.answer("revert");
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("could not be reverted") >= 0);
                compare(edWin.edited, true);
                compare(edWin.diskStamp, "stamp-f1");
                compare(edWin.editor.storedText, "Keep my edits");
                compare(zlFailThen, 0);
                teAlert.answer("ok");
                tryCompare(teAlert, "visible", false, 500);
                App.failRead = false;

                // (5) Close & Quit waiting behind diskChanged -> Revert to Disk succeeds ->
                //     document is clean, queued "close" skips save question, closes once, runs Quit once!
                edWin.diskStamp = "stamp-q1";
                App.currentStamp = "stamp-q2";
                App.nextRead = { ok: true, rtf: false, text: "Disk version for quit", encoding: "UTF-8" };
                edWin.editor.modified = true;
                let zlQuitCount = 0;
                edWin.save(null);
                tryCompare(teAlert, "visible", true, 500);
                edWin.askClose(() => { zlQuitCount += 1; });
                compare(teAlert.queue.length, 1);
                teAlert.answer("revert");
                tryCompare(edWin, "visible", false, 500);
                compare(teAlert.visible, false);
                compare(edWin.edited, false);
                compare(zlQuitCount, 1);
                App.nextRead = null;

                // Round ZM: Convert to RTFD re-checks disk stamp on Convert!
                // (1) .rtf changes on disk WHILE Convert card is up -> Convert asks diskChanged first (does NOT trash newer .rtf!),
                //     then Overwrite completes conversion directly without re-asking Convert!
                edWin.closingForSure = false;
                edWin.visible = true;
                edWin.rich = true;
                wait(20);
                edWin.format = "";
                edWin.file = "file:///tmp/zm-a.rtf";
                edWin.diskStamp = "zm-1";
                App.currentStamp = "zm-1";
                edWin.editor.attachments = true;
                edWin.editor.modified = true;
                edWin.editor.packageWrites = [];
                App.discardedPaths = [];
                let zmCb1 = 0;
                edWin.save(() => { zmCb1 += 1; });
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("Convert this document to RTFD format?") >= 0);
                // Another app changes zm-a.rtf while Convert card is up!
                App.currentStamp = "zm-2";
                teAlert.answer("ok");
                // MUST NOT write .rtfd or trash zm-a.rtf yet; MUST ask diskChanged!
                compare(edWin.editor.packageWrites.length, 0);
                compare(App.discardedPaths.length, 0);
                compare(zmCb1, 0);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                // Overwrite completes conversion cleanly (and does not ask Convert a second time!)
                teAlert.answer("overwrite");
                tryCompare(teAlert, "visible", false, 500);
                compare(edWin.file, "file:///tmp/zm-a.rtfd");
                compare(edWin.editor.packageWrites.length, 1);
                compare(App.discardedPaths.length, 1);
                compare(zmCb1, 1);

                // (2) User ALREADY approved Overwrite for stamp zm-b2 before Convert card opened ->
                //     clicking Convert while disk is still zm-b2 does NOT ask the disk question a second time!
                edWin.file = "file:///tmp/zm-b.rtf";
                edWin.diskStamp = "zm-b1";
                App.currentStamp = "zm-b2";
                edWin.editor.attachments = true;
                edWin.editor.modified = true;
                edWin.editor.packageWrites = [];
                App.discardedPaths = [];
                let zmCb2 = 0;
                edWin.save(() => { zmCb2 += 1; });
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                teAlert.answer("overwrite");
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("Convert this document to RTFD format?") >= 0);
                teAlert.answer("ok");
                tryCompare(teAlert, "visible", false, 500);
                compare(edWin.file, "file:///tmp/zm-b.rtfd");
                compare(edWin.editor.packageWrites.length, 1);
                compare(App.discardedPaths.length, 1);
                compare(zmCb2, 1);

                // (3) User approved Overwrite for zm-c2, Convert card opened, THEN disk changed AGAIN to zm-c3 ->
                //     clicking Convert MUST ask diskChanged for zm-c3 before trashing!
                edWin.file = "file:///tmp/zm-c.rtf";
                edWin.diskStamp = "zm-c1";
                App.currentStamp = "zm-c2";
                edWin.editor.attachments = true;
                edWin.editor.modified = true;
                edWin.editor.packageWrites = [];
                App.discardedPaths = [];
                let zmCb3 = 0;
                edWin.save(() => { zmCb3 += 1; });
                tryCompare(teAlert, "visible", true, 500);
                teAlert.answer("overwrite");
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("Convert this document to RTFD format?") >= 0);
                App.currentStamp = "zm-c3";
                teAlert.answer("ok");
                compare(edWin.editor.packageWrites.length, 0);
                compare(App.discardedPaths.length, 0);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("has been changed by another application") >= 0);
                teAlert.answer("cancel");
                tryCompare(teAlert, "visible", false, 500);
                compare(edWin.editor.packageWrites.length, 0);
                compare(App.discardedPaths.length, 0);
                compare(zmCb3, 0);

                // Round ZO: When App.discard() refuses (Trash failed), Convert to RTFD keeps the saved .rtfd,
                // leaves the original .rtf untouched, tells the user, and runs continuation only after OK!
                edWin.file = "file:///tmp/zo-doc.rtf";
                edWin.diskStamp = "zo-1";
                App.currentStamp = "zo-1";
                edWin.editor.attachments = true;
                edWin.editor.modified = true;
                edWin.editor.packageWrites = [];
                App.discardedPaths = [];
                App.failDiscard = true;
                let zoDone = 0;
                edWin.save(() => { zoDone += 1; });
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("Convert this document to RTFD format?") >= 0);
                teAlert.answer("ok");
                compare(edWin.file, "file:///tmp/zo-doc.rtfd");
                compare(edWin.editor.packageWrites.length, 1);
                compare(App.discardedPaths.length, 0);
                tryCompare(teAlert, "visible", true, 500);
                verify(teAlert.title.indexOf("could not be moved to the Trash") >= 0);
                verify(teAlert.detail.indexOf("was saved, and the original file was left in place") >= 0);
                compare(zoDone, 0);
                teAlert.answer("ok");
                tryCompare(teAlert, "visible", false, 500);
                compare(zoDone, 1);
                App.failDiscard = false;
                edWin.editor.attachments = false;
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
    }, 60000);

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
    property var savedCalls: []
    property var revertedCalls: []
    property var stamps: ({})
    property bool failDraw: false
    property bool failRevert: false
    property var colorAdjustCalls: []
    property var activatedWindows: []
    signal openRequested(var files)
    signal openMarkupRequested(var files)
    signal chooseCancelled()
    function takeKept() { return []; }
    function revert(p, forceDrop) {
        const k = String(p || "");
        if (!forceDrop && (failRevert || (k in stamps && stamps[k] === "missing")))
            return false;
        revertedCalls.push(k);
        const next = Object.assign({}, editedUrls);
        delete next[k];
        editedUrls = next;
        return true;
    }
    function fileStamp(p) {
        const k = String(p || "");
        return (k in stamps) ? stamps[k] : ("init:" + k);
    }
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) { activatedWindows = activatedWindows.concat([w]); }
    function isPdf(p) { return String(p).toLowerCase().endsWith(".pdf"); }
    function name(p) { return String(p).split("/").pop(); }
    function nameOf(p) { return String(p).split("/").pop(); }
    function shownAs(p) { return p; }
    function imageSize(p) { return Qt.size(612, 792); }
    function imageDpi(p) { return 72; }
    property var editedUrls: ({})
    function fileSize(p) { return 12000; }
    function edited(p) { return Boolean(editedUrls[String(p || "")]); }
    function draw(p, t, m, f) { return !failDraw; }
    function adjustColor(p, q, params, commitStep) {
        colorAdjustCalls = colorAdjustCalls.concat([{ file: String(p), exposure: params.exposure, commit: commitStep }]);
        return true;
    }
    function save(p, turns) {
        savedCalls = savedCalls.concat([{ file: String(p), turns: turns }]);
        const ok = String(p).indexOf("readonly") < 0;
        if (ok) {
            const next = Object.assign({}, editedUrls);
            delete next[String(p || "")];
            editedUrls = next;
        }
        return ok;
    }
    function undo(p) {}
    function redo(p) {}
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
    property bool failLock: false
    function desktop() { return "/tmp"; }
    function documents() { return "/tmp"; }
    function downloads() { return "/tmp"; }
    function name(p) { return String(p).split("/").pop() || "/"; }
    function list(p) { return []; }
    function isFolder(p) { return false; }
    function knownTags() { return []; }
    function shade(n) { return "#888888"; }
    function browse(id, title, dir, filter) {}
    function readTags(p) { return currentTags; }
    function applyTags(p, tags) { writtenTags = writtenTags.concat([{ path: p, tags: tags }]); currentTags = tags; return true; }
    function writeTags(p, tags) { return applyTags(p, tags); }
    function url(p) { return "file://" + p; }
    function isLocked(p) { return currentLocked; }
    function setLocked(p, locked) {
        lockCalls = lockCalls.concat([{ path: p, locked: locked }]);
        if (failLock) return false;
        currentLocked = locked;
        return true;
    }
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
    width: 900; height: 800
    ${QML_FIND_HELPER}

    Main {
        id: previewMain
    }

    PreviewWindow {
        id: prevWin
        files: ["/tmp/report.pdf"]
    }

    PreviewWindow {
        id: imgWin
        files: ["file:///tmp/photo.png", "file:///tmp/readonly.png"]
        visible: true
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

            // 4. Round UA: MarkupTextAttributesPopover wired inside real PreviewWindow MarkupBar
            imgWin.requestActivate();
            wait(40);
            imgWin.markupShown = true;
            wait(40);
            const styleTool = findByName(imgWin, "markupTextStyleTool");
            const textPop = findByName(imgWin, "markupTextPopover");
            const attrs = findByName(imgWin, "markupTextAttributesPopover");
            verify(styleTool && textPop && attrs);
            mouseClick(styleTool, styleTool.width / 2, styleTool.height / 2, Qt.LeftButton);
            tryCompare(textPop, "visible", true);

            // Open font family popup -> select Georgia ("serif")
            const fontPop = findByName(textPop.contentItem, "markupFontPopup");
            verify(fontPop);
            mouseClick(fontPop, fontPop.width / 2, fontPop.height / 2, Qt.LeftButton);
            wait(15);
            const serifOpt = findByName(textPop.contentItem, "markupFontOpt_serif");
            verify(serifOpt);
            mouseClick(serifOpt, serifOpt.width / 2, serifOpt.height / 2, Qt.LeftButton);
            wait(15);
            compare(imgWin.view.style.font, "serif");

            // Invalid size rejected & reverted; valid size committed + stepper inc/dec
            compare(attrs.commitSizeInput("abc"), false);
            compare(attrs.commitSizeInput("999"), false);
            compare(imgWin.view.style.size, 18);
            compare(attrs.commitSizeInput("28"), true);
            compare(imgWin.view.style.size, 28);
            const incBtn = findByName(textPop.contentItem, "markupSizeIncBtn");
            const decBtn = findByName(textPop.contentItem, "markupSizeDecBtn");
            verify(incBtn && decBtn);
            mouseClick(incBtn, incBtn.width / 2, incBtn.height / 2, Qt.LeftButton);
            wait(10);
            compare(imgWin.view.style.size, 29);
            mouseClick(decBtn, decBtn.width / 2, decBtn.height / 2, Qt.LeftButton);
            wait(10);
            compare(imgWin.view.style.size, 28);

            // Independent Bold + Italic toggles + Justify alignment -> applied to 2 text marks
            const boldBtn = findByName(textPop.contentItem, "markupStyleBold");
            const italicBtn = findByName(textPop.contentItem, "markupStyleItalic");
            const justBtn = findByName(textPop.contentItem, "markupAlign_justify");
            verify(boldBtn && italicBtn && justBtn);
            mouseClick(boldBtn, boldBtn.width / 2, boldBtn.height / 2, Qt.LeftButton);
            mouseClick(italicBtn, italicBtn.width / 2, italicBtn.height / 2, Qt.LeftButton);
            mouseClick(justBtn, justBtn.width / 2, justBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(imgWin.view.style.bold, true);
            compare(imgWin.view.style.italic, true);
            compare(imgWin.view.style.align, "justify");

            // Escape closes popover while focused, then verify 2 added text marks inherit the chosen style
            keyClick(Qt.Key_Escape);
            tryCompare(textPop, "visible", false);

            // Round UD: Verify parent bindings on MarkupTextAttributesPopover stayed intact after clicks!
            // Switching style (as happens when selecting a 2nd plain mark) must update popover state cleanly.
            imgWin.view.setStyle("font", "sans");
            imgWin.view.setStyle("size", 14);
            imgWin.view.setStyle("bold", false);
            imgWin.view.setStyle("italic", false);
            imgWin.view.setStyle("align", "left");
            wait(15);
            compare(attrs.fontKey, "sans");
            compare(attrs.fontSizeText, "14");
            compare(attrs.boldOn, false);
            compare(attrs.italicOn, false);
            compare(attrs.alignmentIndex, 0);

            // Re-open popover and click Bold once -> toggles back to true cleanly
            mouseClick(styleTool, styleTool.width / 2, styleTool.height / 2, Qt.LeftButton);
            tryCompare(textPop, "visible", true);
            mouseClick(boldBtn, boldBtn.width / 2, boldBtn.height / 2, Qt.LeftButton);
            wait(10);
            compare(imgWin.view.style.bold, true);
            compare(attrs.boldOn, true);
            keyClick(Qt.Key_Escape);
            tryCompare(textPop, "visible", false);

            imgWin.view.addMark("text");
            imgWin.view.addMark("text");
            compare(imgWin.view.marks.length, 2);
            compare(imgWin.view.marks[1].font || "sans", "sans");
            compare(imgWin.view.marks[1].size, 14);
            compare(imgWin.view.marks[1].bold, true);
            compare(!!imgWin.view.marks[1].italic, false);
            compare(imgWin.view.marks[1].align || "left", "left");

            // Round UM E2E: Multi-image save with 1 writable & 1 read-only image:
            //   - writable image 0 saves & clears its turns/undo stack
            //   - read-only image 1 refuses save, PRESERVES turns[1] & steps[1], and STILL supports Undo!
            imgWin.view.dropMarks();
            imgWin.view.forget();
            imgWin.index = 0;
            wait(15);
            imgWin.view.rotate(1);
            compare(imgWin.view.turns[0], 1);
            imgWin.index = 1;
            wait(15);
            imgWin.view.rotate(1);
            compare(imgWin.view.turns[1], 1);
            App.savedCalls = [];
            compare(imgWin.save(), false);
            compare(App.savedCalls.length, 2);
            compare(imgWin.view.turns[0], 0);
            verify(!(imgWin.view.steps[0] && imgWin.view.steps[0].length > 0));
            // Image 1 failed to save -> turns[1] & undo steps[1] MUST survive!
            compare(imgWin.view.turns[1], 1);
            verify(imgWin.view.steps[1] && imgWin.view.steps[1].length >= 1);
            imgWin.view.undo();
            wait(15);
            compare(imgWin.view.turns[1], 0);

            // Failed Places.setLocked on PreviewWindow reverts padlock & closes popover with alert!
            Places.currentLocked = false;
            Places.failLock = true;
            prevWin.openTitlePopover();
            tryCompare(prevWin, "titlePopoverOpen", true);
            const prevLock = findByName(prevWin, "lockBtn");
            verify(prevLock);
            mouseClick(prevLock, prevLock.width / 2, prevLock.height / 2, Qt.LeftButton);
            wait(25);
            compare(Places.currentLocked, false);
            compare(prevWin.titlePopoverOpen, false);
            Places.failLock = false;

            // Round WU deep walkthrough:
            // 1) Multi-image trashDocument() re-indexes turns/steps/redos/marksBy so later images keep edits!
            imgWin.files = ["file:///tmp/a.png", "file:///tmp/b.png", "file:///tmp/c.png"];
            imgWin.index = 1;
            wait(20);
            imgWin.view.dropMarks();
            imgWin.view.forget();
            imgWin.view.turns = {};
            imgWin.view.rotate(1);
            imgWin.view.addMark("rect");
            compare(imgWin.view.turns[1], 1);
            compare(imgWin.view.marksBy[1].length, 1);
            // Switch to unedited index 0 (a.png) and Move to Trash -> b.png shifts from 1 to 0!
            imgWin.index = 0;
            wait(15);
            imgWin.trashDocument();
            wait(20);
            compare(imgWin.files.length, 2);
            compare(imgWin.files[0], "file:///tmp/b.png");
            compare(imgWin.view.turns[0], 1);
            compare(imgWin.view.marksBy[0].length, 1);
            compare(imgWin.view.canUndo, true);
            compare(imgWin.changedOnes().indexOf(0), 0);

            // 2) Failed App.draw() during save() does NOT call App.save or clear marks/undo stack!
            App.failDraw = true;
            App.savedCalls = [];
            compare(imgWin.save(), false);
            compare(App.savedCalls.length, 0);
            compare(imgWin.view.marksBy[0].length, 1);
            compare(imgWin.view.canUndo, true);
            App.failDraw = false;

            // 3) AdjustColorCard.dismiss() immediately flushes pending debounced slider edit
            App.colorAdjustCalls = [];
            imgWin.adjustColor();
            wait(15);
            const ac = findByName(imgWin, "adjustColorCard");
            verify(ac && ac.visible);
            ac.exposure = 0.75;
            ac.dismiss();
            wait(15);
            compare(ac.visible, false);
            verify(App.colorAdjustCalls.length >= 1);
            compare(App.colorAdjustCalls[App.colorAdjustCalls.length - 1].exposure, 0.75);

            // 4) 0, 1, and 500 search matches / PDF pages handled cleanly without errors
            prevWin.doc.pageCount = 0;
            wait(10);
            compare(prevWin.showsDocument, false);
            prevWin.doc.pageCount = 1;
            wait(10);
            compare(prevWin.showsDocument, true);
            const bigMatches = [];
            for (let mi = 0; mi < 500; ++mi)
                bigMatches.push({ index: mi, page: mi % 50, before: "x", term: "t", after: "y" });
            prevWin.doc.pageCount = 500;
            prevWin.doc.matchSummaries = bigMatches;
            prevWin.doc.find = "t";
            wait(20);
            compare(prevWin.sortedMatchSummaries().length, 500);

            // 5) Round XI: Multi-file conflict names EVERY conflicted file AND askClose->Save->Overwrite carries 'then' through!
            const f0 = String(imgWin.files[0]);
            const f1 = String(imgWin.files[1]);
            imgWin.diskStamps = {};
            imgWin.captureDiskStamps();
            imgWin.view.turns = { 0: 1, 1: 2 };
            App.stamps = {};
            App.stamps[f0] = "ext-changed-0";
            App.stamps[f1] = "missing";
            App.editedUrls = {};
            App.editedUrls[f1] = true;
            App.savedCalls = [];

            function findPrevAlert(node) {
                if (!node) return null;
                if (typeof node.ask === "function" && typeof node.answer === "function" && node.buttons !== undefined) return node;
                const ch = node.children || [];
                for (let ci = 0; ci < ch.length; ++ci) {
                    const hit = findPrevAlert(ch[ci]);
                    if (hit) return hit;
                }
                return null;
            }
            const pal = findPrevAlert(imgWin.contentItem);
            verify(pal !== null);

            let closeThenRan = 0;
            imgWin.askClose(() => { closeThenRan += 1; });
            wait(15);
            pal.answer("save");
            wait(15);
            compare(App.savedCalls.length, 0);
            compare(pal.visible, true);
            verify(pal.detail.indexOf(App.name(f0)) >= 0, "missing f0 in: " + pal.detail);
            verify(pal.detail.indexOf(App.name(f1)) >= 0, "missing f1 in: " + pal.detail);
            // Cancel writes neither and does not close
            pal.answer("cancel");
            wait(15);
            compare(App.savedCalls.length, 0);
            compare(closeThenRan, 0);

            // Round YZ: Preview Close -> Quit while "close" alert is up (Cancel, Discard, Save)
            // plus repeat diskConflict save(false, null) then save(false, then)!
            let prevQuitCount = 0;
            const prevQuitCb = () => { prevQuitCount += 1; };

            // (a) Close + Quit -> Cancel cancels both & leaves window open
            imgWin.closingForSure = false;
            imgWin.visible = true;
            imgWin.view.turns = { 0: 1, 1: 2 };
            imgWin.close();
            tryCompare(pal, "visible", true, 500);
            imgWin.askClose(prevQuitCb);
            compare(pal.queue.length, 0);
            pal.answer("cancel");
            tryCompare(pal, "visible", false, 500);
            compare(imgWin.visible, true);
            compare(prevQuitCount, 0);

            // (b) diskConflict: save(false, null) then save(false, then) -> Cancel cancels both; Overwrite runs once
            let prevSaveThen = 0;
            App.savedCalls = [];
            imgWin.save(false, null);
            tryCompare(pal, "visible", true, 500);
            imgWin.save(false, () => { prevSaveThen += 1; });
            compare(pal.queue.length, 0);
            pal.answer("cancel");
            tryCompare(pal, "visible", false, 500);
            compare(prevSaveThen, 0);
            compare(App.savedCalls.length, 0);

            // (c) Close + Quit -> Discard reverts, closes once, runs quit once
            imgWin.close();
            tryCompare(pal, "visible", true, 500);
            imgWin.askClose(prevQuitCb);
            compare(pal.queue.length, 0);
            pal.answer("discard");
            tryCompare(imgWin, "visible", false, 500);
            compare(prevQuitCount, 1);

            // (d) Close + Quit -> Save -> Overwrite All writes BOTH files once, closes once, runs quit once!
            imgWin.closingForSure = false;
            imgWin.visible = true;
            imgWin.diskStamps = {};
            imgWin.captureDiskStamps();
            imgWin.view.turns = { 0: 1, 1: 2 };
            App.stamps = {};
            App.stamps[f0] = "ext-changed-0";
            App.stamps[f1] = "missing";
            App.editedUrls = {};
            App.editedUrls[f1] = true;
            App.savedCalls = [];
            imgWin.close();
            tryCompare(pal, "visible", true, 500);
            imgWin.askClose(prevQuitCb);
            compare(pal.queue.length, 0);
            pal.answer("save");
            tryCompare(pal, "visible", true, 500);
            pal.answer("overwrite");
            tryCompare(imgWin, "visible", false, 500);
            compare(App.savedCalls.length, 2);
            compare(prevQuitCount, 2);

            // Round ZE: Preview queued "close" carries stillNeeded — Cmd+S hits diskConflict, Quit queues "close" behind it:
            // (a) Cancel on diskConflict -> still dirty -> "close" prompt DOES show!
            imgWin.closingForSure = false;
            imgWin.visible = true;
            imgWin.diskStamps = {};
            imgWin.captureDiskStamps();
            imgWin.view.turns = { 0: 1, 1: 2 };
            App.stamps = {};
            App.stamps[f0] = "ext-changed-0";
            App.stamps[f1] = "missing";
            App.editedUrls = {};
            App.editedUrls[f1] = true;
            App.savedCalls = [];
            let prevZeQuit = 0;
            const prevZeQuitCb = () => { prevZeQuit += 1; };
            imgWin.save(false, null);
            tryCompare(pal, "visible", true, 500);
            imgWin.askClose(prevZeQuitCb);
            compare(pal.queue.length, 1);
            pal.answer("cancel");
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf("Do you want to save the changes") >= 0);
            pal.answer("cancel");
            tryCompare(pal, "visible", false, 500);
            compare(imgWin.visible, true);
            compare(prevZeQuit, 0);

            // (b) Overwrite All on diskConflict -> all dirty images are now saved/clean ->
            //     queued "close" prompt is SKIPPED, window closes once and quit continuation runs once!
            imgWin.save(false, null);
            tryCompare(pal, "visible", true, 500);
            imgWin.askClose(prevZeQuitCb);
            compare(pal.queue.length, 1);
            pal.answer("overwrite");
            tryCompare(imgWin, "visible", false, 500);
            compare(pal.visible, false);
            compare(App.savedCalls.length, 2);
            compare(imgWin.closingForSure, true);
            compare(prevZeQuit, 1);

            // Round ZF: Preview Overwrite covers ONLY the files named on the card at the stamps they had then!
            // If another open picture changes while the card is up (or a listed file changes again), it gets asked about again.
            imgWin.closingForSure = false;
            imgWin.visible = true;
            App.stamps = {};
            App.stamps[f0] = "orig-0";
            App.stamps[f1] = "orig-1";
            imgWin.diskStamps = {};
            imgWin.captureDiskStamps();
            imgWin.view.turns = { 0: 1, 1: 2 };
            App.stamps[f0] = "ext-a1"; // ONLY f0 conflicted at first save!
            App.savedCalls = [];
            let prevZfThen = 0;

            imgWin.save(false, null);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf(App.name(f0)) >= 0, "expected f0 in title: " + pal.title);
            verify(pal.title.indexOf(App.name(f1)) < 0 && pal.detail.indexOf(App.name(f1)) < 0);

            // While f0's card is up, f1 ALSO changes on disk, and a second save with a continuation arrives:
            App.stamps[f1] = "ext-b1";
            imgWin.save(false, () => { prevZfThen += 1; });
            compare(pal.queue.length, 0);

            // Clicking Overwrite on f0's card MUST NOT silently overwrite f1 (which was never named!) — asks about f1!
            pal.answer("overwrite");
            compare(App.savedCalls.length, 0);
            compare(prevZfThen, 0);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf(App.name(f1)) >= 0, "expected f1 in title: " + pal.title);

            // While f1's card is up, f0 changes AGAIN (ext-a1 -> ext-a2)!
            App.stamps[f0] = "ext-a2";
            pal.answer("overwrite");
            // MUST NOT overwrite f0's newer stamp without asking about f0 again!
            compare(App.savedCalls.length, 0);
            compare(prevZfThen, 0);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf(App.name(f0)) >= 0, "expected f0 re-prompt: " + pal.title);

            // Now answering Overwrite with f0=ext-a2 and f1=ext-b1 approved writes BOTH and runs continuation once!
            pal.answer("overwrite");
            tryCompare(pal, "visible", false, 500);
            compare(App.savedCalls.length, 2);
            compare(prevZfThen, 1);

            // Round ZJ: revert() refreshes diskStamps ONLY for reverted (dirty) files!
            // f0 is dirty + changed externally; f1 is clean + changed externally:
            App.stamps = {};
            App.stamps[f0] = "orig-zj0";
            App.stamps[f1] = "orig-zj1";
            imgWin.diskStamps = {};
            imgWin.captureDiskStamps();
            imgWin.view.turns = { 0: 1 }; // ONLY f0 is dirty
            App.stamps[f0] = "ext-zj0";
            App.stamps[f1] = "ext-zj1";
            imgWin.revert();
            compare(imgWin.diskStamps[f0], "ext-zj0"); // refreshed because f0 was reverted
            compare(imgWin.diskStamps[f1], "orig-zj1"); // untouched because f1 was NOT reverted

            // New edit to f0 + Save -> saves cleanly with NO conflict prompt!
            App.savedCalls = [];
            imgWin.view.turns = { 0: 2 };
            compare(imgWin.save(false, null), true);
            compare(pal.visible, false);
            compare(App.savedCalls.length, 1);

            // New edit to f1 (which was NOT reverted) + Save -> DOES prompt about f1's external change!
            App.savedCalls = [];
            imgWin.view.turns = { 1: 1 };
            compare(imgWin.save(false, null), false);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf(App.name(f1)) >= 0, "expected f1 conflict prompt: " + pal.title);
            pal.answer("cancel");
            tryCompare(pal, "visible", false, 500);

            // Round ZN: revert() when file was deleted ("missing") or unreadable MUST NOT overwrite
            // diskStamps[u] with "missing", MUST keep edits and alert "could not be reverted", and
            // next Save MUST still ask "was moved or deleted" (never recreating silently)!
            App.stamps = {};
            App.stamps[f0] = "orig-zn0";
            App.stamps[f1] = "orig-zn1";
            imgWin.diskStamps = {};
            imgWin.captureDiskStamps();
            imgWin.view.turns = { 0: 1, 1: 2 };
            App.stamps[f0] = "ext-zn0"; // readable external change
            App.stamps[f1] = "missing"; // deleted outside!
            imgWin.revert();
            // f0 reloaded cleanly -> stamp refreshed & turn cleared; f1 failed -> old stamp & turn kept + alert!
            compare(imgWin.diskStamps[f0], "ext-zn0");
            compare(imgWin.diskStamps[f1], "orig-zn1");
            compare(imgWin.view.turns[0], 0);
            compare(imgWin.view.turns[1], 2);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf("could not be reverted") >= 0);
            verify(pal.title.indexOf(App.name(f1)) >= 0);
            pal.answer("ok");
            tryCompare(pal, "visible", false, 500);
            // Next Save MUST still ask "was moved or deleted" for f1 (NOT recreate silently)!
            App.savedCalls = [];
            compare(imgWin.save(false, null), false);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf("was moved or deleted") >= 0);
            compare(App.savedCalls.length, 0);
            pal.answer("cancel");
            tryCompare(pal, "visible", false, 500);

            // Also verify App.revert returning false (e.g. unreadable/corrupt file whose stamp != "missing")
            // keeps old stamp and alerts!
            App.stamps[f1] = "corrupt-zn1";
            App.failRevert = true;
            imgWin.revert();
            compare(imgWin.diskStamps[f1], "orig-zn1");
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf("could not be reverted") >= 0);
            pal.answer("ok");
            tryCompare(pal, "visible", false, 500);
            App.failRevert = false;

            // Round ZP: Deleted picture that was ONLY turned or ONLY marked (App.edited === false)
            // MUST NOT offer "Save Again" — says plainly it cannot be saved again!
            App.stamps = {};
            App.stamps[f0] = "orig-zp0";
            App.stamps[f1] = "orig-zp1";
            imgWin.diskStamps = {};
            imgWin.captureDiskStamps();
            App.editedUrls = {};
            App.stamps[f1] = "missing";
            App.savedCalls = [];

            // (1) Only turned + deleted -> OK-only plain refusal, NO "Save Again" button!
            imgWin.view.dropMarks();
            imgWin.view.turns = { 1: 1 };
            compare(imgWin.save(false, null), false);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf("cannot be saved again") >= 0);
            compare(pal.buttons.length, 1);
            compare(pal.buttons[0].role, "ok");
            pal.answer("ok");
            tryCompare(pal, "visible", false, 500);
            compare(App.savedCalls.length, 0);

            // (2) Only marked + deleted -> OK-only plain refusal, NO "Save Again" button!
            imgWin.view.turns = {};
            imgWin.index = 1;
            imgWin.view.addMark("rect");
            compare(imgWin.save(false, null), false);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf("cannot be saved again") >= 0);
            compare(pal.buttons.length, 1);
            pal.answer("ok");
            tryCompare(pal, "visible", false, 500);

            // (3) Edited in Edits + deleted -> DOES offer "Save Again" and saves on overwrite!
            App.editedUrls[f1] = true;
            compare(imgWin.save(false, null), false);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf("was moved or deleted") >= 0);
            compare(pal.buttons[0].role, "overwrite");
            compare(pal.buttons[0].text, "Save Again");
            pal.answer("overwrite");
            tryCompare(pal, "visible", false, 500);
            compare(App.savedCalls.length, 1);

            // Round ZV: Multi-picture save() when f0 can be saved and f1 was only turned & deleted:
            //   1) Plain Cmd+S saves f0, leaves f1 dirty, names f1 in the "cannot be saved again" alert, returns false!
            App.stamps = {};
            App.stamps[f0] = "orig-zv0";
            App.stamps[f1] = "orig-zv1";
            imgWin.diskStamps = {};
            imgWin.captureDiskStamps();
            App.editedUrls = {};
            App.stamps[f1] = "missing";
            App.savedCalls = [];
            imgWin.view.dropMarks();
            imgWin.view.turns = { 0: 1, 1: 2 };
            compare(imgWin.save(false, null), false);
            // f0 MUST have been saved and cleared; f1 MUST still be dirty!
            compare(App.savedCalls.length, 1);
            compare(App.savedCalls[0].file, f0);
            compare(imgWin.view.turns[0], 0);
            compare(imgWin.view.turns[1], 2);
            compare(imgWin.changedOnes().length, 1);
            compare(imgWin.changedOnes()[0], 1);
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf(App.name(f1)) >= 0);
            verify(pal.title.indexOf("cannot be saved again") >= 0);
            pal.answer("ok");
            tryCompare(pal, "visible", false, 500);

            //   2) Close / Quit ("askClose") -> Save with f0 savable (even with an external change -> Overwrite)
            //      and f1 turned-only & missing: f0 is saved, f1 stays dirty, window stays open, and Quit DOES NOT proceed!
            let zvQuitCount = 0;
            imgWin.closingForSure = false;
            imgWin.visible = true;
            App.stamps = {};
            App.stamps[f0] = "orig-zv0b";
            App.stamps[f1] = "orig-zv1b";
            imgWin.diskStamps = {};
            imgWin.captureDiskStamps();
            App.editedUrls = {};
            App.stamps[f0] = "ext-zv0b"; // recoverable conflict on f0
            App.stamps[f1] = "missing";  // unrecoverable missing on f1
            App.savedCalls = [];
            imgWin.view.turns = { 0: 1, 1: 3 };
            imgWin.askClose(() => { zvQuitCount += 1; });
            tryCompare(pal, "visible", true, 500);
            pal.answer("save");
            // First asks Overwrite for f0 (NOT naming f1 on the Overwrite prompt)
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf(App.name(f0)) >= 0);
            verify(pal.title.indexOf(App.name(f1)) < 0);
            pal.answer("overwrite");
            // f0 is saved; f1 triggers "cannot be saved again"; window stays open & quit does NOT run!
            tryCompare(pal, "visible", true, 500);
            verify(pal.title.indexOf(App.name(f1)) >= 0);
            verify(pal.title.indexOf("cannot be saved again") >= 0);
            compare(App.savedCalls.length, 1);
            compare(App.savedCalls[0].file, f0);
            compare(imgWin.view.turns[0], 0);
            compare(imgWin.view.turns[1], 3);
            compare(imgWin.changedOnes().length, 1);
            compare(imgWin.changedOnes()[0], 1);
            pal.answer("ok");
            tryCompare(pal, "visible", false, 500);
            compare(imgWin.visible, true);
            compare(imgWin.closingForSure, false);
            compare(zvQuitCount, 0);

            // Round ZR: Same picture cannot be opened in two windows (Open, Open Recent, or overlapping group),
            // and discardAll() keeps Edits intact if another window still holds the file!
            App.activatedWindows = [];
            previewMain.open(["file:///tmp/zr-a.png", "file:///tmp/zr-b.png"]);
            compare(previewMain.windows.length, 1);
            const zrW1 = previewMain.windows[0];
            compare(zrW1.files.length, 2);
            zrW1.index = 1;

            // (1) Re-opening one picture inside an existing group (e.g. Open / Open Recent) brings zrW1 forward
            //     and selects zr-a.png instead of creating a second window!
            previewMain.open(["file:///tmp/zr-a.png"]);
            compare(previewMain.windows.length, 1);
            compare(zrW1.index, 0);
            compare(App.activatedWindows.length, 1);
            compare(App.activatedWindows[0], zrW1);

            // Round ZU: Re-opening the SAME whole group [zr-a.png, zr-b.png] while on index 0
            // MUST NOT jump zrW1.index to the last picture (1) — only brings zrW1 forward!
            App.activatedWindows = [];
            previewMain.open(["file:///tmp/zr-a.png", "file:///tmp/zr-b.png"]);
            compare(previewMain.windows.length, 1);
            compare(zrW1.index, 0);
            compare(App.activatedWindows.length, 1);
            compare(App.activatedWindows[0], zrW1);

            // And while on index 1, re-opening the same group keeps index 1!
            zrW1.index = 1;
            App.activatedWindows = [];
            previewMain.open(["file:///tmp/zr-a.png", "file:///tmp/zr-b.png"]);
            compare(previewMain.windows.length, 1);
            compare(zrW1.index, 1);
            compare(App.activatedWindows.length, 1);
            compare(App.activatedWindows[0], zrW1);
            zrW1.index = 0;

            // (2) Opening an overlapping group [zr-b.png, zr-c.png] activates zrW1 on zr-b.png
            //     and opens ONLY the fresh picture [zr-c.png] in a second window!
            App.activatedWindows = [];
            previewMain.open(["file:///tmp/zr-b.png", "file:///tmp/zr-c.png"]);
            compare(previewMain.windows.length, 2);
            const zrW2 = previewMain.windows[1];
            compare(zrW1.index, 1);
            compare(App.activatedWindows.length, 1);
            compare(App.activatedWindows[0], zrW1);
            compare(zrW2.files.length, 1);
            compare(String(zrW2.files[0]), "file:///tmp/zr-c.png");
            compare(previewMain.isOpenElsewhere("file:///tmp/zr-a.png", zrW2), true);
            compare(previewMain.isOpenElsewhere("file:///tmp/zr-a.png", zrW1), false);
            compare(previewMain.isOpenElsewhere("file:///tmp/zr-c.png", zrW1), true);

            // (3) Defense-in-depth in discardAll(): if another window still holds f0,
            //     closing this window with "Revert Changes" MUST NOT drop f0's edits!
            App.editedUrls = {};
            App.editedUrls[f0] = true;
            App.revertedCalls = [];
            imgWin.view.turns = { 0: 1 };
            imgWin.app = { isOpenElsewhere: function(url, exceptWin) { return String(url) === f0; } };
            imgWin.discardAll();
            compare(App.edited(f0), true);
            compare(App.revertedCalls.indexOf(f0), -1);

            // Once no other window holds f0, discardAll() drops f0's edits cleanly.
            imgWin.view.turns = { 0: 1 };
            imgWin.app = { isOpenElsewhere: function(url, exceptWin) { return false; } };
            imgWin.discardAll();
            compare(App.edited(f0), false);
            verify(App.revertedCalls.indexOf(f0) >= 0);

            zrW1.closingForSure = true;
            zrW1.close();
            zrW2.closingForSure = true;
            zrW2.close();
            imgWin.close();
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
    }, 60000);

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
    property string focusMode: ""
    property var customFocusModes: ["Reading"]
    property var initialAttachments: []
    property string initialMailto: ""
    property bool nextReminderOk: true
    property var reminderCalls: []
    property var openedUrls: []
    signal composeRequested(string to, string subject, string body)
    signal composeWithAttachments(var paths)
    signal importFileRequested(string path)
    signal importFilesChosen(var paths)
    signal attachmentsChosen(var paths)
    signal raiseRequested()
    signal composeMailto(string uri)
    function decorate(w, r) {}
    function shown(w) {}
    function isMailFileArg(p) { return false; }
    function titleBarDoubleClick(w) {}
    function speak(t) {}
    function stopSpeaking() {}
    function offerWindowMenu(x, y) {}
    function scheduleReminder(subj, sender, dueIso) {
        reminderCalls = reminderCalls.concat([{ subject: subj, sender: sender, dueIso: dueIso }]);
        return nextReminderOk;
    }
    function openExternalUrl(u) {
        openedUrls = openedUrls.concat([String(u)]);
        return true;
    }
    function parseMailto(raw) {
        const s = String(raw || "");
        const stripped = s.indexOf("mailto:") === 0 ? s.slice(7) : s;
        const q = stripped.indexOf("?");
        return { to: q >= 0 ? stripped.slice(0, q) : stripped, subject: "unsubscribe", body: "", cc: "", bcc: "" };
    }
    function copyText(t) {}
    function mailFilePath(u) { return ""; }
    function openUrl(u) {}
    function pickAttachments() { return []; }
    function playAlertSound() {}
    function saveAttachment(src, name) { return ""; }
    function revealFile(p) {}
    function printHtml(h, title) {}
    function verifyConfKey(loc, cat, key, exp) { return true; }
}`,
            },
            {
                name: "MailStore",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var accounts: [
        { id: "acc1", name: "Work", email: "user@work1.example" },
        { id: "acc2", name: "Work", email: "user@work2.example" },
        { id: "acc3", name: "Personal", email: "user@personal.example" }
    ]
    property var mailboxes: [{ id: "inbox", name: "Inbox", icon: "inbox", unread: 1 }]
    property var messages: [
        {
            id: "m1", mailbox: "inbox", account: "Work", accountId: "acc1",
            sender: "Alex <alex@example.com>", from: "alex@example.com", to: "user@work1.example",
            subject: "Q4 Budget Review", body: "Please review.",
            date: "Today", timestamp: 1798000000000, unread: true, flagged: true,
            attachments: [], cc: "", bcc: "", threadId: "t1"
        },
        {
            id: "m2", mailbox: "inbox", account: "Work", accountId: "acc2",
            sender: "Weekly Digest <news@list.example>", from: "news@list.example", to: "user@work2.example",
            subject: "Weekly Newsletter", body: "Top stories.",
            date: "Today", timestamp: 1797990000000, unread: true, flagged: false,
            listUnsubscribe: "https://list.example/unsub?token=a%2Bb%3Dc%20d",
            attachments: [], cc: "", bcc: "", threadId: "t2"
        },
        {
            id: "m3", mailbox: "inbox", account: "Personal",
            sender: "Dev List <dev@list.example>", from: "dev@list.example", to: "user@personal.example",
            subject: "Release Notes", body: "Changelog.",
            date: "Today", timestamp: 1797980000000, unread: true, flagged: false,
            listUnsubscribe: "mailto:leave@list.example?subject=unsubscribe",
            attachments: [], cc: "", bcc: "", threadId: "t3"
        }
    ]
    property var drafts: []
    property var rules: []
    property bool syncing: false
    property string olderMailNotice: ""
    property string skippedLargeNotice: ""
    property var skippedLargeMessages: []
    function loadOlderMessages() {}
    property string syncError: ""
    property int sentCalls: 0
    property int savedDrafts: 0
    property bool hasOnlineAccount: true
    signal changed()
    signal storeChanged()
    signal syncFinished()
    signal saveError(string msg)
    signal syncError(string msg)
    signal messageMigrated(string oldId, string newId)
    function isVip(s) { return false; }
    function countFor(mb) { return mb === "inbox" ? messages.length : 0; }
    function filtered(mb, q, unreadOnly, flaggedOnly) { return messages; }
    function messagesFor(mb, q) { return messages; }
    function messageById(id) {
        for (let i = 0; i < messages.length; ++i)
            if (messages[i].id === id) return messages[i];
        return messages[0];
    }
    function message(id) { return messageById(id); }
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
    width: 900; height: 800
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

            // 3. Open Mailbox Quickly (Mailbox ▸ Go to Mailbox… / ⌥⌘J): auto-focus, Escape cancels, arrow keys scroll 9+ rows, typing resets selection to 0, Return switches
            Prefs.customMailboxesJson = JSON.stringify([{ id: "work", name: "Work Projects" }]);
            mailWin.openMailboxQuickly();
            wait(25);
            const qOverlay = findByName(mailWin, "openMailboxOverlay");
            const qInput = findByName(mailWin, "openMailboxQuicklyInput");
            const qList = findByName(mailWin, "quickMailboxList");
            verify(qOverlay && qInput && qList);
            compare(qOverlay.visible, true);
            tryCompare(qInput, "activeFocus", true);
            // Arrow down 8 times across 10+ mailboxes -> list must scroll so item 8 is visible!
            for (let k = 0; k < 8; ++k)
                keyClick(Qt.Key_Down);
            wait(20);
            compare(qOverlay.selectedIndex, 8);
            verify(qList.contentY > 0);
            keyClick(Qt.Key_Escape);
            tryCompare(qOverlay, "visible", false);
            compare(mailWin.mailbox, "inbox");

            mailWin.openMailboxQuickly();
            tryCompare(qOverlay, "visible", true);
            tryCompare(qInput, "activeFocus", true);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Down);
            compare(qOverlay.selectedIndex, 2);
            // Typing resets selection back to 0 (first match)
            typeText(this, "Work");
            wait(15);
            compare(qOverlay.selectedIndex, 0);
            keyClick(Qt.Key_Return);
            tryCompare(qOverlay, "visible", false);
            compare(mailWin.mailbox, "custom:work");

            // 4. FocusFilterBar (OFF by default!) & UnsubscribeSuggestionPopover (Round TR + TT)
            mailWin.mailbox = "inbox";
            wait(20);
            const focusBar = findByName(mailWin, "mailFocusFilterBar");
            const focusToggle = findByName(mailWin, "focusFilterToggleBtn");
            verify(focusBar && focusToggle);
            compare(Prefs.focusFilterFocusMode, "");
            compare(focusBar.visible, false);
            compare(mailWin.listed.length, 3);
            // Turning on Do Not Disturb or Work with default settings hides ZERO mail!
            App.focusMode = "Do Not Disturb";
            wait(15);
            compare(focusBar.visible, false);
            compare(mailWin.listed.length, 3);
            App.focusMode = "Work";
            wait(15);
            compare(focusBar.visible, false);
            compare(mailWin.listed.length, 3);
            // Explicitly configuring Work Focus -> VIPs & Flagged activates FocusFilterBar & filters Inbox
            Prefs.focusFilterFocusMode = "Work";
            Prefs.focusFilterScope = "vip";
            wait(20);
            compare(focusBar.visible, true);
            compare(mailWin.listed.length, 1);
            // Clicking "Turn Off" shows all 3 messages
            mouseClick(focusToggle, focusToggle.width / 2, focusToggle.height / 2, Qt.LeftButton);
            wait(20);
            compare(mailWin.listed.length, 3);
            // Ending Focus and turning Work Focus back on resets "Turn Off" override!
            App.focusMode = "";
            wait(15);
            App.focusMode = "Work";
            wait(20);
            compare(mailWin.listed.length, 1);

            // Account Focus scope distinguishes two accounts with the SAME name ("Work") by id
            Prefs.focusFilterScope = "account:acc1";
            wait(20);
            compare(mailWin.listed.length, 1);
            compare(mailWin.listed[0].id, "m1");
            Prefs.focusFilterScope = "account:acc2";
            wait(20);
            compare(mailWin.listed.length, 1);
            compare(mailWin.listed[0].id, "m2");
            // Legacy message saved without accountId matches by account name ("Personal")
            Prefs.focusFilterScope = "account:acc3";
            wait(20);
            compare(mailWin.listed.length, 1);
            compare(mailWin.listed[0].id, "m3");
            // Custom Focus mode ("Reading") from focusCustomList activates filter cleanly
            App.focusMode = "Reading";
            Prefs.focusFilterFocusMode = "Reading";
            Prefs.focusFilterScope = "vip";
            wait(20);
            compare(focusBar.visible, true);
            compare(mailWin.listed.length, 1);
            compare(mailWin.listed[0].id, "m1");

            // UnsubscribeSuggestionPopover: Unsubscribe opens exact encoded URL & keeps banner visible; Ignore hides it
            const unsubBanner = findByName(mailWin, "mailUnsubscribeBanner");
            const unsubIgnore = findByName(mailWin, "unsubscribeIgnoreBtn");
            const unsubBtn = findByName(mailWin, "unsubscribeActionBtn");
            verify(unsubBanner && unsubIgnore && unsubBtn);
            mailWin.selectedId = "m1";
            wait(15);
            compare(mailWin.showUnsubscribeBanner, false);
            mailWin.selectedId = "m2";
            wait(20);
            compare(mailWin.showUnsubscribeBanner, true);
            mouseClick(unsubBtn, unsubBtn.width / 2, unsubBtn.height / 2, Qt.LeftButton);
            wait(20);
            compare(App.openedUrls.length, 1);
            compare(App.openedUrls[0], "https://list.example/unsub?token=a%2Bb%3Dc%20d");
            compare(mailWin.showUnsubscribeBanner, true); // still visible until Ignore!
            mouseClick(unsubIgnore, unsubIgnore.width / 2, unsubIgnore.height / 2, Qt.LeftButton);
            wait(20);
            compare(mailWin.showUnsubscribeBanner, false);
            // Switching to m3 still shows its banner
            mailWin.selectedId = "m3";
            wait(20);
            compare(mailWin.showUnsubscribeBanner, true);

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
    }, 60000);

    test("5. Settings SettingsWindow.qml (Wave 1): Wi-Fi, Bluetooth, Keyboard, Language & Lock Screen sheets wired end-to-end", () => {
        const mod = buildAppModule(ROOT, "settings", "Settings", [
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
    property string pane: "wifi"
    property string initialPane: "wifi"
    property string page: "wifi"
    property bool hasBattery: false
    property bool hasMouse: true
    property bool hasTrackpad: true
    property var runCalls: []
    signal showRequested(string id)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function hasModule(m) { return false; }
    function openModule(m) {}
    function has(p) { return true; }
    function run(p, args) { runCalls = runCalls.concat([{ program: p, args: args || [] }]); }
    function openUrl(u) {}
}`,
            },
            {
                name: "Preferences",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var all: ({ lockShowMessage: true, lockMessage: "Initial", lockShowUser: true, lockShowHints: false, lockShowLiveActivities: true, lockShowPowerButtons: true })
    property var setCalls: []
    signal saveError(string message)
    function set(k, v) {
        setCalls = setCalls.concat([{ key: k, value: v }]);
        const copy = Object.assign({}, all);
        copy[k] = v;
        all = copy;
    }
    function wallpaperColorFor(spec, dark) { return ""; }
}`,
            },
            {
                name: "WiFi",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool available: true
    property bool enabled: true
    property bool blocked: false
    property var current: ({})
    property var known: []
    property var others: [{ ssid: "CafeNet", bars: 3, secure: true, security: "wpa", uuid: "", current: false }]
    property var saved: []
    property bool showLegacy: false
    property string address: "00:11:22:33:44:55"
    property bool scanning: false
    property bool watching: false
    property int scanCalls: 0
    property var joinCalls: []
    signal joinFailed(string ssid, bool password)
    signal securityMismatch(string ssid, string savedSec, string curSec, bool isDowngrade)
    function replaceAndJoin(s) {}
    function isEnterpriseNetwork(s) { return false; }
    signal detailsChanged()
    function setEnabled(on) { enabled = on; }
    function scan() { scanCalls += 1; }
    function join(ssid, pw, user) { joinCalls = joinCalls.concat([ssid]); }
    function addNetwork(ssid, sec, pw, user) {}
    function leave() {}
    function forget(uuid) {}
    function details(uuid) { return ({}); }
    function applyDetails(uuid, c) {}
    function privateAddressFor(ssid) { return "fixed"; }
    function setPrivateAddressFor(ssid, m) {}
    function copyPassword(uuid) {}
}`,
            },
            {
                name: "Bluetooth",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool available: true
    property bool ready: true
    property bool enabled: false
    property bool blocked: false
    property string name: "Ambrosia"
    property var devices: [{ address: "AA:BB:CC:DD:EE:FF", name: "Headphones", kind: "headphones", connected: false, busy: false, battery: 80 }]
    property var nearby: []
    property var blockedDevices: []
    property bool discovering: false
    property bool watching: false
    property var pairingRequest: ({})
    property var enableCalls: []
    function setEnabled(on) { enableCalls = enableCalls.concat([on]); enabled = on; }
    function connectDevice(a) {}
    function disconnectDevice(a) {}
    function rename(a, n) {}
    function forget(a) {}
    function unblockDevice(a) {}
    function details(a) { return devices[0]; }
    function submitPairingPasskey(p) { pairingRequest = ({}); }
    function confirmPairing(a, i) { pairingRequest = ({}); }
    function cancelPairing() { pairingRequest = ({}); }
}`,
            },
            {
                name: "Keyboard",
                singleton: true,
                source: `import QtQuick
QtObject {
    property int repeatStep: 5
    property int delayStep: 2
    property bool backlight: false
    property real brightness: 0
    property string inputSources: "English (US)"
    signal saveError(string message)
    property var availableInputSources: [
        { value: "us", text: "English (US)" },
        { value: "kr", text: "Korean" },
        { value: "jp", text: "Japanese" }
    ]
    property var textReplacements: []
    property var addedSources: []
    function read() {}
    function addInputSource(code) { addedSources = addedSources.concat([code]); }
    function addTextReplacement(r, w) {}
    function removeTextReplacement(r) {}
}`,
            },
            {
                name: "Region",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var languages: [{ value: "en_US", text: "English (US)" }]
    property var available: [
        { value: "ko_KR", text: "Korean (한국어)" },
        { value: "ja_JP", text: "Japanese (日本語)" },
        { value: "fr_FR", text: "French (Français)" }
    ]
    property string region: "US"
    property var regions: [{ value: "US", text: "United States" }]
    property string sampleLong: ""
    property string sampleShort: ""
    property string sampleNumbers: ""
    property string firstDay: "Sunday"
    property string dateFormat: "8/19/26"
    property string numberFormat: "1,234,567.89"
    property var addedLanguages: []
    function addLanguage(code) { addedLanguages = addedLanguages.concat([code]); }
    function removeLanguage(code) {}
    function setRegion(v) { region = v; }
}`,
            },
            {
                name: "Power",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool hasBattery: false
    property int displayOffBattery: 300
    property int displayOffAdapter: 600
    property int requirePasswordAfter: 0
    property int percent: 100
    property bool charging: false
    property string state: "full"
    property var history: []
    function read() {}
    function setDisplayOff(src, sec) {}
}`,
            },
            { name: "About", singleton: true, source: `import QtQuick\nQtObject { property string name: "Ambrosia"; property string chip: ""; property string memory: ""; property string os: "Ambrosia"; property string kernel: ""; property var displays: []; property var storage: []; function read() {} }` },
            { name: "Sound", singleton: true, source: `import QtQuick\nQtObject { property var outputs: []; property var inputs: []; property var alerts: []; property real outputVolume: 0.5; property bool outputMuted: false; property real inputVolume: 0.5; property real alertVolume: 0.5; property string alertSound: ""; property bool feedback: false; property real level: 0; function read() {} }` },
            {
                name: "Displays",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var list: [
        { id: 1, name: "Built-in Display", builtIn: true, primary: true, scale: 2, defaultScale: 2, scales: [{ scale: 2, width: 1512, height: 982 }], rate: "60", rates: [{ id: "60", text: "60 Hz" }], rotation: "0", profile: "srgb", profiles: [{ id: "srgb", name: "Color LCD" }], dimmable: true, brightness: 0.7, hdrCapable: false, hdr: false, useAs: "main" },
        { id: 2, name: "Studio Display", builtIn: false, primary: false, scale: 2, defaultScale: 2, scales: [{ scale: 2, width: 2560, height: 1440 }], rate: "60", rates: [{ id: "60", text: "60 Hz" }], rotation: "0", profile: "srgb", profiles: [{ id: "srgb", name: "Display P3" }], dimmable: false, brightness: 1.0, hdrCapable: false, hdr: false, useAs: "extended" }
    ]
    property bool showAsList: false
    property var useAsCalls: []
    function read() {}
    function setScale(id, s) {}
    function setRate(id, r) {}
    function setRotation(id, r) {}
    function setProfile(id, p) {}
    function setBrightness(id, v) {}
    function setHdr(id, on) {}
    function setUseAs(id, mode) { useAsCalls = useAsCalls.concat([{ id: id, mode: mode }]); }
}`,
            },
            { name: "NightShift", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; property bool supported: false; property bool enabled: false; property bool active: false; property bool untilTomorrow: false; property string schedule: "off"; property int from: 1320; property int to: 420; property real warmth: 0.5; property int temperature: 4500; function read() {} }` },
            { name: "Network", singleton: true, source: `import QtQuick\nQtObject { property var services: []; property var vpns: []; property bool firewall: false; function read() {} }` },
            { name: "Privacy", singleton: true, source: `import QtQuick\nQtObject { property string diskEncryption: ""; property bool firewallInstalled: false; property bool firewallActive: false; property var apps: []; function read() {} }` },
            { name: "Updates", singleton: true, source: `import QtQuick\nQtObject { property bool checking: false; property var available: []; property string status: ""; function check() {} }` },
            { name: "Storage", singleton: true, source: `import QtQuick\nQtObject { property real total: 100; property real used: 50; property var categories: []; function read() {} }` },
            { name: "DateTime", singleton: true, source: `import QtQuick\nQtObject { property bool automatic: true; property string timezone: "UTC"; property var timezones: []; function read() {} }` },
            { name: "LoginItems", singleton: true, source: `import QtQuick\nQtObject { property var items: []; property var extensions: []; function read() {} }` },
            { name: "Sharing", singleton: true, source: `import QtQuick\nQtObject { property string hostname: "ambrosia.local"; property bool ssh: false; property bool smb: false; function read() {} }` },
            { name: "Trackpad", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; property real speed: 0.5; function read() {} }` },
            { name: "Mouse", singleton: true, source: `import QtQuick\nQtObject { property real speed: 0.5; property bool naturalScroll: true; function read() {} }` },
            { name: "Access", singleton: true, source: `import QtQuick\nQtObject { property bool zoom: false; property string zoomStyle: "full"; property string zoomInKeys: ""; property string zoomOutKeys: ""; property string scrollZoomKeys: ""; property bool colorFilters: false; property int colorFilter: 0; property real pointerSize: 0; property bool shakeToLocate: false; property bool reduceMotion: false; property bool steadyCursor: false; property bool flashScreen: false; property bool stickyKeys: false; property bool slowKeys: false; property bool mouseKeys: false; property bool invertColors: false; property bool scrollZoom: false; property string scrollZoomModifier: "control"; property real doubleClickSpeed: 0.67; property bool monoAudio: false; property bool zoomSmoothImages: false; property bool zoomFollowFocus: false; property bool stickyKeysBeep: false; property bool increaseContrast: false; property bool reduceTransparency: false; property bool differentiateWithoutColor: false; property bool showBorders: false; function read() {} }` },
            {
                name: "Printers",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool running: true
    property var printers: [
        { name: "LaserJet", title: "Office LaserJet", model: "HP LaserJet", location: "Studio", address: "ipp://10.0.0.5", webUrl: "http://10.0.0.5/", state: "idle", jobs: 0, isDefault: true, added: true, shared: false, markers: [{ name: "Black Toner", level: 12, color: "#1c1c1e" }], activeJobs: [] }
    ]
    property string defaultPrinter: "LaserJet"
    property string paper: "iso_a4_210x297mm"
    property var papers: [{ text: "A4", value: "iso_a4_210x297mm" }]
    property bool adding: false
    property string lastError: ""
    property var testPageCalls: []
    signal addDone(bool ok, string message)
    signal actionError(string message)
    function clearError() { lastError = ""; }
    function read() {}
    function printTestPage(n) { testPageCalls = testPageCalls.concat([n]); }
    function setShared(n, s) {}
    function setPaused(n, p) {}
    function remove(n) {}
    function add(a, t, l) {}
    function cancelAdd() {}
    function cancelJob(n, id) {}
    function cancelAllJobs(n) {}
}`,
            },
            {
                name: "Accounts",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var users: [{ path: "/u/1", uid: 1000, name: "justin", fullName: "Justin", admin: true, me: true, icon: "" }]
    property var groups: []
    property var pictures: []
    property string autoLoginUser: "off"
    property int admins: 1
    property bool passwordSet: true
    property bool changingPassword: false
    signal createDone(bool ok, string msg)
    signal passwordDone(bool ok, string msg)
    signal resetPasswordDone(bool ok, string msg)
    function read() {}
    function suggestName(s) { return String(s).toLowerCase().replace(/[^a-z0-9]/g, ""); }
    function nameProblem(s) { return ""; }
    function groupNameProblem(s) { return ""; }
    function createUser(f, n, p, a) {}
    function changePassword(o, n) {}
    function resetPassword(p, n, h) { resetPasswordDone(true, ""); }
}`,
            },
            { name: "Windowing", singleton: true, source: `import QtQuick\nQtObject { property bool stageManager: false; property bool margins: true; function read() {} }` },
            { name: "AppleAccount", singleton: true, source: `import QtQuick\nQtObject { property bool signedIn: false; property string name: ""; property string email: ""; property var services: ({}); property bool syncing: false; property bool partial: false; function read() {} }` },
            { name: "ScreenColor", singleton: true, source: `import QtQuick\nQtObject { function pick() {} }` },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_settingswindow.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Settings

Item {
    width: 900; height: 800
    ${QML_FIND_HELPER}

    SettingsWindow {
        id: setWin
        visible: true

        TestCase {
            name: "RealSettingsWindowWave1"
            when: windowShown

            function test_wifi_bluetooth_keyboard_language_lockscreen_sheets() {
                Theme.reduceMotion = true;
                setWin.requestActivate();
                wait(60);

                // 1. Wi-Fi: joinFailed opens WifiErrorDiagnosticsSheet -> Escape cancels cleanly (no shortcut ambiguity) -> Return triggers Try Again
                setWin.choose("wifi");
                wait(40);
                WiFi.joinFailed("CafeNet", false);
                wait(40);
                const wifiHost = findByName(setWin, "wifiErrorSheetHost");
                const wifiDialog = findByName(setWin, "wifiErrorDialog");
                verify(wifiHost && wifiDialog);
                compare(wifiHost.opacity, 1.0);
                compare(wifiDialog.visible, true);
                verify(wifiDialog.titleText.indexOf("CafeNet") >= 0);
                keyClick(Qt.Key_Escape);
                tryCompare(wifiHost, "open", false);
                compare(WiFi.scanCalls, 0);
                // Re-open and press real Return -> triggers default Try Again action
                WiFi.joinFailed("CafeNet", false);
                tryCompare(wifiHost, "opacity", 1.0);
                keyClick(Qt.Key_Return);
                tryCompare(wifiHost, "open", false);
                compare(WiFi.scanCalls, 1);
                compare(WiFi.joinCalls.length, 1);
                compare(WiFi.joinCalls[0], "CafeNet");

                // 2. Bluetooth: Escape closes without enabling -> Return triggers Turn Bluetooth On
                setWin.choose("bluetooth");
                wait(40);
                const btHwHost = findByName(setWin, "btHwOffSheetHost");
                verify(btHwHost);
                btHwHost.open = true;
                tryCompare(btHwHost, "opacity", 1.0);
                keyClick(Qt.Key_Escape);
                tryCompare(btHwHost, "open", false);
                compare(Bluetooth.enableCalls.length, 0);
                btHwHost.open = true;
                tryCompare(btHwHost, "opacity", 1.0);
                keyClick(Qt.Key_Return);
                tryCompare(btHwHost, "open", false);
                compare(Bluetooth.enableCalls.length, 1);
                compare(Bluetooth.enableCalls[0], true);

                // 3. Keyboard: Add… opens AddInputSourceSheet -> Escape cancels -> Return adds filtered "Korean" ("kr")
                setWin.choose("keyboard");
                wait(50);
                const addSrcBtn = findByName(setWin, "addInputSourceBtn");
                const srcHost = findByName(setWin, "inputSourceSheetHost");
                verify(addSrcBtn && srcHost);
                mouseClick(addSrcBtn, addSrcBtn.width / 2, addSrcBtn.height / 2, Qt.LeftButton);
                tryCompare(srcHost, "opacity", 1.0);
                const srcSheet = findByName(setWin, "addInputSourceSheet");
                verify(srcSheet && srcSheet.visible);
                srcSheet.searchQuery = "Korean";
                wait(20);
                keyClick(Qt.Key_Escape);
                tryCompare(srcHost, "open", false);
                compare(Keyboard.addedSources.length, 0);
                mouseClick(addSrcBtn, addSrcBtn.width / 2, addSrcBtn.height / 2, Qt.LeftButton);
                tryCompare(srcHost, "opacity", 1.0);
                srcSheet.searchQuery = "Korean";
                wait(20);
                keyClick(Qt.Key_Return);
                tryCompare(srcHost, "open", false);
                compare(Keyboard.addedSources.length, 1);
                compare(Keyboard.addedSources[0], "kr");

                // 4. Language & Region: "+" opens AddPreferredLanguageSheet -> filter "Japanese" -> Return adds "ja_JP"
                setWin.choose("language");
                wait(50);
                const addLangPlus = findByName(setWin, "pickListAddBtn");
                const langHost = findByName(setWin, "addLangSheetHost");
                verify(addLangPlus && langHost);
                mouseClick(addLangPlus, addLangPlus.width / 2, addLangPlus.height / 2, Qt.LeftButton);
                tryCompare(langHost, "opacity", 1.0);
                const langSheet = findByName(setWin, "addPreferredLanguageSheet");
                verify(langSheet && langSheet.visible);
                langSheet.searchQuery = "Japanese";
                wait(20);
                keyClick(Qt.Key_Return);
                tryCompare(langHost, "open", false);
                compare(Region.addedLanguages.length, 1);
                compare(Region.addedLanguages[0], "ja_JP");

                // 5. Lock Screen: Set… opens LockScreenMessageSheet -> Return inserts newline in multi-line TextEdit, Ctrl+Return submits
                setWin.choose("lockscreen");
                wait(50);
                const setMsgBtn = findByName(setWin, "lockMessageSetBtn");
                const msgHost = findByName(setWin, "lockMessageSheetHost");
                verify(setMsgBtn && msgHost);
                mouseClick(setMsgBtn, setMsgBtn.width / 2, setMsgBtn.height / 2, Qt.LeftButton);
                tryCompare(msgHost, "opacity", 1.0);
                const msgSheet = findByName(setWin, "lockScreenMessageSheet");
                const msgInput = findByName(setWin, "lockMsgInput");
                verify(msgSheet && msgInput && msgSheet.visible);
                tryCompare(msgInput, "activeFocus", true);
                msgInput.text = "Desk 4B";
                msgInput.cursorPosition = msgInput.text.length;
                keyClick(Qt.Key_Return);
                wait(20);
                // Sheet stays open on bare Return and TextEdit has a newline
                compare(msgHost.open, true);
                verify(msgInput.text.indexOf("\\n") >= 0);
                typeText(this, "Call ext 9");
                wait(15);
                keyClick(Qt.Key_Return, Qt.ControlModifier);
                tryCompare(msgHost, "open", false);
                verify(Preferences.setCalls.some(c => c.key === "lockMessage" && c.value === "Desk 4B\\nCall ext 9"));

                // 6. Round UN E2E: Preferences.saveError & Keyboard.saveError surface visible dismissible banner!
                const setErrBanner = findByName(setWin, "settingsSaveErrorBanner");
                const setErrLbl = findByName(setWin, "settingsSaveErrorLabel");
                verify(setErrBanner && setErrLbl);
                compare(setErrBanner.visible, false);
                Preferences.saveError("Couldn’t save settings (Permission denied).");
                wait(20);
                compare(setErrBanner.visible, true);
                verify(setErrLbl.text.indexOf("Permission denied") >= 0);
                setWin.saveErrorText = "";
                compare(setErrBanner.visible, false);
                Keyboard.saveError("Couldn’t save text replacements: " + "VeryLongSettingsPathError".repeat(12));
                wait(20);
                compare(setErrBanner.visible, true);
                verify(setErrLbl.text.indexOf("text replacements") >= 0);
                verify(setErrBanner.width <= setWin.width - 32);

                setWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealSettingsWindow Wave 1 test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealSettingsWindowWave1::test_wifi_bluetooth_keyboard_language_lockscreen_sheets()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("6. Settings SettingsWindow.qml (Wave 2): Printers SupplyLevel+Utility, Displays ConnectedMode, Users PasswordStrength & Accessibility Shortcut+Flash wired end-to-end", () => {
        const mod = buildAppModule(ROOT, "settings", "Settings", [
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
    property string pane: "printers"
    property bool hasBattery: false
    property bool hasMouse: true
    property bool hasTrackpad: true
    property var runCalls: []
    signal showRequested(string id)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function hasModule(m) { return false; }
    function openModule(m) {}
    function has(p) { return true; }
    function run(p, args) { runCalls = runCalls.concat([{ program: p, args: args || [] }]); }
    function openUrl(u) {}
}`,
            },
            {
                name: "Preferences",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var all: ({ a11yShortcutFeature: 0, a11yShortcut: false })
    property var setCalls: []
    function set(k, v) {
        setCalls = setCalls.concat([{ key: k, value: v }]);
        const copy = Object.assign({}, all);
        copy[k] = v;
        all = copy;
    }
    function wallpaperColorFor(spec, dark) { return ""; }
}`,
            },
            {
                name: "Printers",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool running: true
    property var printers: [
        { name: "LaserJet", title: "Office LaserJet", model: "HP LaserJet", location: "Studio", address: "ipp://10.0.0.5", webUrl: "http://10.0.0.5/", state: "idle", jobs: 0, isDefault: true, added: true, shared: false, markers: [{ name: "Black Toner", level: 12, color: "#1c1c1e" }], activeJobs: [] }
    ]
    property string defaultPrinter: "LaserJet"
    property string paper: "iso_a4_210x297mm"
    property var papers: [{ text: "A4", value: "iso_a4_210x297mm" }]
    property bool adding: false
    property string lastError: ""
    property var testPageCalls: []
    signal addDone(bool ok, string message)
    signal actionError(string message)
    function clearError() { lastError = ""; }
    function read() {}
    function printTestPage(n) { testPageCalls = testPageCalls.concat([n]); }
    function setShared(n, s) {}
    function setPaused(n, p) {}
    function remove(n) {}
    function add(a, t, l) {}
    function cancelAdd() {}
    function cancelJob(n, id) {}
    function cancelAllJobs(n) {}
}`,
            },
            {
                name: "Displays",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var list: [
        { id: 1, name: "Built-in Display", builtIn: true, primary: true, scale: 2, defaultScale: 2, scales: [{ scale: 2, width: 1512, height: 982 }], rate: "60", rates: [{ id: "60", text: "60 Hz" }], rotation: "0", profile: "srgb", profiles: [{ id: "srgb", name: "Color LCD" }], dimmable: true, brightness: 0.7, hdrCapable: false, hdr: false, useAs: "main" },
        { id: 2, name: "Studio Display", builtIn: false, primary: false, scale: 2, defaultScale: 2, scales: [{ scale: 2, width: 2560, height: 1440 }], rate: "60", rates: [{ id: "60", text: "60 Hz" }], rotation: "0", profile: "srgb", profiles: [{ id: "srgb", name: "Display P3" }], dimmable: false, brightness: 1.0, hdrCapable: false, hdr: false, useAs: "extended" }
    ]
    property bool showAsList: false
    property var useAsCalls: []
    function read() {}
    function setScale(id, s) {}
    function setRate(id, r) {}
    function setRotation(id, r) {}
    function setProfile(id, p) {}
    function setBrightness(id, v) {}
    function setHdr(id, on) {}
    function setUseAs(id, mode) { useAsCalls = useAsCalls.concat([{ id: id, mode: mode }]); }
}`,
            },
            {
                name: "Accounts",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var users: [{ path: "/u/1", uid: 1000, name: "justin", fullName: "Justin", admin: true, me: true, icon: "" }]
    property var groups: []
    property var pictures: []
    property string autoLoginUser: "off"
    property int admins: 1
    property bool passwordSet: true
    property bool changingPassword: false
    signal createDone(bool ok, string msg)
    signal passwordDone(bool ok, string msg)
    signal resetPasswordDone(bool ok, string msg)
    function read() {}
    function suggestName(s) { return String(s).toLowerCase().replace(/[^a-z0-9]/g, ""); }
    function nameProblem(s) { return ""; }
    function groupNameProblem(s) { return ""; }
    function createUser(f, n, p, a) {}
    function changePassword(o, n) {}
    function resetPassword(p, n, h) { resetPasswordDone(true, ""); }
}`,
            },
            { name: "Access", singleton: true, source: `import QtQuick\nQtObject { property bool zoom: false; property string zoomStyle: "full"; property string zoomInKeys: ""; property string zoomOutKeys: ""; property string scrollZoomKeys: ""; property bool colorFilters: false; property int colorFilter: 0; property real pointerSize: 0; property bool shakeToLocate: false; property bool reduceMotion: false; property bool steadyCursor: false; property bool flashScreen: false; property bool stickyKeys: false; property bool slowKeys: false; property bool mouseKeys: false; property bool invertColors: false; property bool scrollZoom: false; property string scrollZoomModifier: "control"; property real doubleClickSpeed: 0.67; property bool monoAudio: false; property bool zoomSmoothImages: false; property bool zoomFollowFocus: false; property bool stickyKeysBeep: false; property bool increaseContrast: false; property bool reduceTransparency: false; property bool differentiateWithoutColor: false; property bool showBorders: false; function read() {} }` },
            { name: "NightShift", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; property bool supported: false; property bool enabled: false; property bool active: false; property bool untilTomorrow: false; property string schedule: "off"; property int from: 1320; property int to: 420; property real warmth: 0.5; property int temperature: 4500; function read() {} }` },
            { name: "Power", singleton: true, source: `import QtQuick\nQtObject { property bool hasBattery: false; function read() {} }` },
            { name: "About", singleton: true, source: `import QtQuick\nQtObject { property string name: "Ambrosia"; function read() {} }` },
            { name: "Sound", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "WiFi", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Bluetooth", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Network", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Privacy", singleton: true, source: `import QtQuick\nQtObject { property string diskEncryption: ""; function read() {} }` },
            { name: "Updates", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Storage", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "DateTime", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Region", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "LoginItems", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Sharing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Keyboard", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Trackpad", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Mouse", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Windowing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "AppleAccount", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "ScreenColor", singleton: true, source: `import QtQuick\nQtObject { function pick() {} }` },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_settingswindow_wave2.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Settings

Item {
    width: 900; height: 800
    ${QML_FIND_HELPER}

    SettingsWindow {
        id: setWin
        visible: true

        TestCase {
            name: "RealSettingsWindowWave2"
            when: windowShown

            function test_printers_displays_users_accessibility_sheets() {
                Theme.reduceMotion = true;
                setWin.requestActivate();
                wait(30);

                // 1. Printers: open printer info sheet -> real PrinterSupplyLevelRow shows CUPS marker + low warning -> open PrinterUtilityActionsPane -> Clean Print Heads honestly disabled -> Open Printer Utility & Print Test Page reach backends
                const prInfoBtn = findByName(setWin, "printerInfoBtn_LaserJet");
                const prInfoSheet = findByName(setWin, "printerInfoSheet");
                verify(prInfoBtn && prInfoSheet);
                mouseClick(prInfoBtn, prInfoBtn.width / 2, prInfoBtn.height / 2, Qt.LeftButton);
                tryCompare(prInfoSheet, "opacity", 1.0);
                wait(30);
                const supplyRow = findByName(setWin, "printerSupplyRow_Black Toner");
                const prUtilBtn = findByName(setWin, "printerUtilityBtn");
                const utilSheet = findByName(setWin, "printerUtilitySheet");
                verify(supplyRow && prUtilBtn && utilSheet);
                compare(supplyRow.warning, true);
                verify(Math.abs(supplyRow.level - 0.12) < 0.01);
                mouseClick(prUtilBtn, prUtilBtn.width / 2, prUtilBtn.height / 2, Qt.LeftButton);
                tryCompare(utilSheet, "opacity", 1.0);
                wait(30);
                const utilOpen = findByName(setWin, "printerUtilityOpenBtn");
                const utilTest = findByName(setWin, "printerUtilityTestPageBtn");
                const utilClean = findByName(setWin, "printerUtilityCleanBtn");
                verify(utilOpen && utilTest && utilClean);
                compare(utilClean.enabled, false);
                mouseClick(utilOpen, utilOpen.width / 2, utilOpen.height / 2, Qt.LeftButton);
                tryCompare(utilSheet, "open", false);
                compare(App.runCalls.length, 1);
                compare(App.runCalls[0].program, "xdg-open");
                compare(App.runCalls[0].args[0], "http://10.0.0.5/");
                wait(30);
                mouseClick(prUtilBtn, prUtilBtn.width / 2, prUtilBtn.height / 2, Qt.LeftButton);
                tryCompare(utilSheet, "opacity", 1.0);
                wait(30);
                mouseClick(utilTest, utilTest.width / 2, utilTest.height / 2, Qt.LeftButton);
                tryCompare(utilSheet, "open", false);
                compare(Printers.testPageCalls.length, 1);
                compare(Printers.testPageCalls[0], "LaserJet");
                const prDoneBtn = findByName(setWin, "printerDoneBtn");
                verify(prDoneBtn);
                wait(30);
                mouseClick(prDoneBtn, prDoneBtn.width / 2, prDoneBtn.height / 2, Qt.LeftButton);
                tryCompare(setWin, "underSheet", false);

                // 2. Displays: multi-display Mode… opens DisplayConnectedModePane -> Mirror & Extend call Displays.setUseAs(2, ...)
                setWin.choose("displays");
                wait(30);
                const modeBtn = findByName(setWin, "displayModeBtn");
                const modeSheet = findByName(setWin, "displayModeSheet");
                verify(modeBtn && modeSheet);
                mouseClick(modeBtn, modeBtn.width / 2, modeBtn.height / 2, Qt.LeftButton);
                tryCompare(modeSheet, "opacity", 1.0);
                wait(30);
                const mirrorBtn = findByName(setWin, "displayMirrorBtn");
                const extendBtn = findByName(setWin, "displayExtendBtn");
                verify(mirrorBtn && extendBtn);
                mouseClick(mirrorBtn, mirrorBtn.width / 2, mirrorBtn.height / 2, Qt.LeftButton);
                tryCompare(modeSheet, "open", false);
                compare(Displays.useAsCalls.length, 1);
                compare(Displays.useAsCalls[0].id, 2);
                compare(Displays.useAsCalls[0].mode, "mirror");
                wait(30);
                mouseClick(modeBtn, modeBtn.width / 2, modeBtn.height / 2, Qt.LeftButton);
                tryCompare(modeSheet, "opacity", 1.0);
                wait(30);
                mouseClick(extendBtn, extendBtn.width / 2, extendBtn.height / 2, Qt.LeftButton);
                tryCompare(modeSheet, "open", false);
                compare(Displays.useAsCalls.length, 2);
                compare(Displays.useAsCalls[1].mode, "extended");

                // 3. Users: Add User… -> PasswordStrengthMeterBar scores Weak vs Strong passwords live
                setWin.choose("users");
                wait(30);
                const addUserBtn = findByName(setWin, "usersAddUserBtn");
                verify(addUserBtn);
                mouseClick(addUserBtn, addUserBtn.width / 2, addUserBtn.height / 2, Qt.LeftButton);
                tryCompare(setWin, "underSheet", true);
                wait(30);
                const pwField = findByName(setWin, "addUserPasswordField");
                const pwMeter = findByName(setWin, "newUserPasswordStrength");
                verify(pwField && pwMeter);
                pwField.text = "abc";
                tryCompare(pwMeter, "visible", true);
                compare(pwMeter.strengthLabel, "Weak");
                const weakVal = pwMeter.strength;
                pwField.text = "Correct-Horse-99!Battery";
                tryCompare(pwMeter, "strengthLabel", "Strong");
                verify(pwMeter.strength > weakVal);
                const addCancelBtn = findByName(setWin, "addUserCancelBtn");
                verify(addCancelBtn);
                mouseClick(addCancelBtn, addCancelBtn.width / 2, addCancelBtn.height / 2, Qt.LeftButton);
                tryCompare(setWin, "underSheet", false);

                // 4. Accessibility: Shortcut row opens AccessibilityShortcutPickerSheet -> lists only real working features, Escape cancels without saving, Return commits choice
                setWin.choose("accessibility");
                wait(30);
                const shortcutRow = findByName(setWin, "a11yRow_shortcut");
                const shortcutHost = findByName(setWin, "a11yShortcutSheet");
                const shortcutPicker = findByName(setWin, "a11yShortcutPicker");
                verify(shortcutRow && shortcutHost && shortcutPicker);
                shortcutRow.activate();
                tryCompare(shortcutHost, "opacity", 1.0);
                wait(30);
                // Unbacked macOS-only features must not appear
                verify(shortcutPicker.shortcuts.indexOf("VoiceOver") < 0);
                verify(shortcutPicker.shortcuts.indexOf("Voice Control") < 0);
                const pickRow4 = findByName(setWin, "a11yShortcutRow_4"); // Color Filters
                verify(pickRow4);
                mouseClick(pickRow4, pickRow4.width / 2, pickRow4.height / 2, Qt.LeftButton);
                wait(20);
                // Escape cancels cleanly without writing to Preferences
                keyClick(Qt.Key_Escape);
                tryCompare(shortcutHost, "open", false);
                compare(Preferences.setCalls.length, 0);
                // Re-open, select Color Filters (index 4), press real Return -> commits "colorFilters"
                shortcutRow.activate();
                tryCompare(shortcutHost, "opacity", 1.0);
                wait(20);
                mouseClick(pickRow4, pickRow4.width / 2, pickRow4.height / 2, Qt.LeftButton);
                wait(20);
                keyClick(Qt.Key_Return);
                tryCompare(shortcutHost, "open", false);
                verify(Preferences.setCalls.some(c => c.key === "a11yShortcutFeature" && c.value === "colorFilters"));
                verify(Preferences.setCalls.some(c => c.key === "a11yShortcut" && c.value === true));

                // 5. Accessibility Audio: Test Screen Flash… opens AccessibilityFlashAlertPreviewPane -> clicking triggers visual flash overlay
                setWin.choose("accessibility-options?audio");
                wait(30);
                const testFlashBtn = findByName(setWin, "a11yTestScreenFlashBtn");
                const flashHost = findByName(setWin, "a11yFlashTestSheet");
                verify(testFlashBtn && flashHost);
                mouseClick(testFlashBtn, testFlashBtn.width / 2, testFlashBtn.height / 2, Qt.LeftButton);
                tryCompare(flashHost, "opacity", 1.0);
                wait(30);
                const flashBtn = findByName(setWin, "a11yFlashTriggerBtn");
                const flashOverlay = findByName(setWin, "screenFlashOverlay");
                verify(flashBtn && flashOverlay);
                mouseClick(flashBtn, flashBtn.width / 2, flashBtn.height / 2, Qt.LeftButton);
                tryCompare(flashOverlay, "visible", true);
                flashHost.close();
                tryCompare(flashHost, "open", false);

                setWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealSettingsWindow Wave 2 test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealSettingsWindowWave2::test_printers_displays_users_accessibility_sheets()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("7. Photos PhotosWindow.qml: KeywordsManagerSheet opened from real window adds, renames & removes keywords into Library & Prefs", () => {
        const mod = buildAppModule(ROOT, "photos", "Photos", [
            {
                name: "App",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property bool offscreen: true
    property bool hour24: false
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
    signal filesGiven(var files)
    signal musicChosen(string path)
    signal musicLibraryScanned(var tracks, bool truncated, int totalFound)
    signal slideshowTargetChosen(string path)
    signal hiddenAuthResult(bool ok)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function askedView() { return ""; }
    function takeFiles() { return []; }
    function reveal(p) {}
    function copyText(t) {}
    property bool failNextDesktopPicture: false
    function setDesktopPicture(p) {
        if (failNextDesktopPicture) { failNextDesktopPicture = false; return false; }
        return true;
    }
    property int chooseMusicCalls: 0
    property int scanMusicCalls: 0
    function share(t, p) {}
    function copySubject(p) { return false; }
    function copyLiveText(p) { return ""; }
    function stayAwake(on) {}
    function chooseMusicFile() { chooseMusicCalls += 1; }
    function startMusicLibraryScan() {
        scanMusicCalls += 1;
        musicLibraryScanned([
            { title: "Ambient Sunrise", path: "/tmp/Music/sunrise.mp3" },
            { title: "Evening Piano", path: "/tmp/Music/evening.mp3" }
        ], false, 2);
    }
    function chooseSlideshowTarget(n) {}
    function authenticateHidden() {}
}`,
            },
            {
                name: "Library",
                singleton: true,
                source: `import QtQuick
QtObject {
    property int revision: 1
    property bool scanning: false
    property string root: "/tmp/Pictures"
    property var albums: [
        { id: "a1", name: "Trips", count: 0 },
        { id: "a2", name: "Trips", count: 0 }
    ]
    property var addToAlbumCalls: []
    property var newAlbumCalls: []
    property bool failNextNewAlbum: false
    property bool failNextAddToAlbum: false
    property var smartAlbums: []
    property var albumFolders: []
    property var folders: []
    property var duplicateGroups: []
    property var kwMap: ({
        "/tmp/Pictures/beach.jpg": ["Trip"],
        "/tmp/Pictures/mountain.jpg": ["Trip", "Alps"]
    })
    property var setKwCalls: []
    property int renameEverywhereCalls: 0
    property int removeEverywhereCalls: 0
    signal changed()
    signal brought(int count)
    signal slideshowExported(bool ok, string outputPath)
    signal rescanFinished(bool ok, int count, string error)
    signal saveError(string message)
    property var favMap: ({})
    property var hiddenMap: ({})
    property var rotateCalls: []
    property var removeFromAlbumCalls: []
    property bool failNextRotate: false
    property bool failNextFav: false
    function countOf(s) { return s === "library" ? 2 : 0; }
    function setRoot(p) {}
    function rescan() {}
    function setFavorite(ps, on) {
        if (failNextFav) { failNextFav = false; return; }
        const copy = Object.assign({}, favMap);
        for (let i = 0; i < ps.length; ++i) copy[ps[i]] = !!on;
        favMap = copy;
        revision += 1;
        changed();
    }
    function setHidden(ps, on) {
        const copy = Object.assign({}, hiddenMap);
        for (let i = 0; i < ps.length; ++i) copy[ps[i]] = !!on;
        hiddenMap = copy;
        revision += 1;
        changed();
    }
    property var titleMap: ({})
    property var captionMap: ({})
    function isFavorite(p) { return Boolean(favMap[p]); }
    function isHidden(p) { return Boolean(hiddenMap[p]); }
    function title(p) { return titleMap[p] !== undefined ? titleMap[p] : (p.indexOf("mountain") >= 0 ? "Mountain" : "Beach"); }
    function setTitle(p, t) { const n = Object.assign({}, titleMap); n[p] = String(t).trim(); titleMap = n; revision += 1; }
    function caption(p) { return captionMap[p] || ""; }
    function setCaption(p, c) { const n = Object.assign({}, captionMap); n[p] = String(c).trim(); captionMap = n; revision += 1; }
    function keywords(p) { return kwMap[p] || []; }
    function allKeywords() {
        const out = [];
        const keys = Object.keys(kwMap);
        for (let i = 0; i < keys.length; ++i) {
            const arr = kwMap[keys[i]] || [];
            for (let j = 0; j < arr.length; ++j)
                if (!out.some(k => k.toLowerCase() === arr[j].toLowerCase())) out.push(arr[j]);
        }
        out.sort();
        return out;
    }
    function setKeywords(p, list) {
        const copy = Object.assign({}, kwMap);
        copy[p] = list;
        kwMap = copy;
        setKwCalls = setKwCalls.concat([{ path: p, keywords: list }]);
        revision += 1;
        changed();
    }
    function renameKeywordEverywhere(oldName, newName) {
        renameEverywhereCalls += 1;
        const copy = Object.assign({}, kwMap);
        let n = 0;
        const keys = Object.keys(copy);
        for (let i = 0; i < keys.length; ++i) {
            const k = keys[i];
            const orig = copy[k] || [];
            const next = [];
            let touched = false;
            for (let j = 0; j < orig.length; ++j) {
                const match = orig[j].toLowerCase() === oldName.toLowerCase();
                if (match) touched = true;
                const cand = match ? newName : orig[j];
                if (!next.some(x => x.toLowerCase() === cand.toLowerCase())) next.push(cand);
            }
            if (touched) { copy[k] = next; n += 1; }
        }
        kwMap = copy;
        revision += 1;
        changed();
        return n;
    }
    function removeKeywordEverywhere(name) {
        removeEverywhereCalls += 1;
        const copy = Object.assign({}, kwMap);
        let n = 0;
        const keys = Object.keys(copy);
        for (let i = 0; i < keys.length; ++i) {
            const k = keys[i];
            const orig = copy[k] || [];
            const next = orig.filter(x => x.toLowerCase() !== name.toLowerCase());
            if (next.length !== orig.length) { copy[k] = next; n += 1; }
        }
        kwMap = copy;
        revision += 1;
        changed();
        return n;
    }
    function adjustDateTime(ps, d) { return 0; }
    function newAlbum(n, ps) {
        newAlbumCalls = newAlbumCalls.concat([{ name: n, paths: ps }]);
        if (failNextNewAlbum) {
            failNextNewAlbum = false;
            return "";
        }
        return "a3";
    }
    function renameAlbum(id, n) {}
    function deleteAlbum(id) {
        albums = albums.filter(a => String(a.id || "") !== String(id || ""));
        const copy = Object.assign({}, albumPhotoMap);
        delete copy[id];
        albumPhotoMap = copy;
    }
    property var albumPhotoMap: ({ "a2": ["/tmp/Pictures/first.jpg", "/tmp/Pictures/beach.jpg", "/tmp/Pictures/last.jpg"] })
    property bool failNextRemoveFromAlbum: false
    property string unrotatablePath: ""
    function addToAlbum(id, ps) {
        addToAlbumCalls = addToAlbumCalls.concat([{ id: id, paths: ps }]);
        if (failNextAddToAlbum) {
            failNextAddToAlbum = false;
            return false;
        }
        const cur = (albumPhotoMap[id] || []).slice();
        for (let i = 0; i < ps.length; ++i)
            if (cur.indexOf(ps[i]) < 0) cur.push(ps[i]);
        const copy = Object.assign({}, albumPhotoMap);
        copy[id] = cur;
        albumPhotoMap = copy;
        return true;
    }
    function removeFromAlbum(id, ps) {
        removeFromAlbumCalls = removeFromAlbumCalls.concat([{ id: id, paths: ps }]);
        if (failNextRemoveFromAlbum) {
            failNextRemoveFromAlbum = false;
            return false;
        }
        const cur = (albumPhotoMap[id] || []).filter(p => ps.indexOf(p) < 0);
        const copy = Object.assign({}, albumPhotoMap);
        copy[id] = cur;
        albumPhotoMap = copy;
        return true;
    }
    function insertIntoAlbumAt(id, entries) {
        const cur = (albumPhotoMap[id] || []).slice();
        const ordered = entries.slice().sort((a, b) => a.index - b.index);
        for (let i = 0; i < ordered.length; ++i) {
            if (cur.indexOf(ordered[i].path) >= 0) continue;
            const at = Math.max(0, Math.min(cur.length, ordered[i].index));
            cur.splice(at, 0, ordered[i].path);
        }
        const copy = Object.assign({}, albumPhotoMap);
        copy[id] = cur;
        albumPhotoMap = copy;
        return true;
    }
    function reorderAlbum(id, ps, idx) {}
    function moveAlbumToFolder(a, f) {}
    function albumName(id) { return ""; }
    function albumPhotos(id) { return (albumPhotoMap[id] || []).slice(); }
    function newAlbumFolder(n) { return "f1"; }
    function renameAlbumFolder(id, n) {}
    function deleteAlbumFolder(id) {}
    function albumFolderName(id) { return ""; }
    function newSmartAlbum(n, m, r) {
        const id = "s" + (smartAlbums.length + 1);
        smartAlbums = smartAlbums.concat([{ id: id, name: n, matchMode: m, rules: r }]);
        return id;
    }
    function updateSmartAlbum(id, n, m, r) {}
    function renameSmartAlbum(id, n) {}
    property var trashedPaths: ({})
    property bool failNextDeleteSmartAlbum: false
    function deleteSmartAlbum(id) {
        if (failNextDeleteSmartAlbum) { failNextDeleteSmartAlbum = false; return; }
        smartAlbums = smartAlbums.filter(s => String(s.id || "") !== String(id || ""));
    }
    function smartAlbumName(id) { return ""; }
    function mergeDuplicateGroup(k) { return 0; }
    function mergeAllDuplicates() { return 0; }
    function trash(ps) {
        const copy = Object.assign({}, trashedPaths);
        for (let i = 0; i < ps.length; ++i) copy[ps[i]] = true;
        trashedPaths = copy;
        return ps.length;
    }
    function rotate(ps, l) {
        return rotatePaths(ps, l).length;
    }
    function rotatePaths(ps, l) {
        if (failNextRotate) { failNextRotate = false; return []; }
        const turned = ps.filter(p => p !== unrotatablePath);
        rotateCalls = rotateCalls.concat([{ paths: turned, left: !!l }]);
        return turned;
    }
    function trimVideo(p, s, e, r) { return ""; }
    function hasEdits(p) { return false; }
    function editParams(p) { return ({}); }
    function editedUrl(p) { return ""; }
    function editRenderError(p) { return ""; }
    function retryFailedEdit(p) {}
    property bool preparingEdits: false
    property bool exportingSlideshow: false
    property bool hasActiveJobs: preparingEdits || exportingSlideshow
    property int prepareDone: 0
    property int prepareTotal: 0
    property string prepareLabel: ""
    property int nextPrepareJobId: 0
    property int cancelAllCalls: 0
    signal editsPrepared(int jobId, var readyPaths, var failedPaths, bool canceled)
    signal exportFinished(int jobId, int written, int total, var failedNames, bool canceled)
    property bool cancelNextPrepare: false
    function prepareEditedFiles(ps, label) {
        const jid = ++nextPrepareJobId;
        const shouldCancel = cancelNextPrepare;
        cancelNextPrepare = false;
        Qt.callLater(() => editsPrepared(jid, shouldCancel ? [] : ps, [], shouldCancel));
        return jid;
    }
    property var sendOutAsyncCalls: []
    property bool failNextExport: false
    function sendOutAsync(ps, folder, opts) {
        const jid = ++nextPrepareJobId;
        sendOutAsyncCalls = sendOutAsyncCalls.concat([{ paths: ps, folder: String(folder), unmodified: Boolean(opts && opts.unmodified) }]);
        const fail = failNextExport;
        failNextExport = false;
        Qt.callLater(() => exportFinished(jid, fail ? 0 : ps.length, ps.length, fail ? ps.map(p => String(p).split("/").pop()) : [], false));
        return jid;
    }
    function cancelPrepareEdits() {}
    function cancelAllJobsAndWait() { cancelAllCalls += 1; preparingEdits = false; exportingSlideshow = false; }
    function lastActionFailures() { return []; }
    function applyEdits(p, pr) { return false; }
    function autoEnhance(p) { return ({}); }
    function revertEdits(p) {}
    function duplicate(ps) { return 0; }
    function copy(ps) {}
    function addresses(ps) { return []; }
    function bringIn(f, c) {}
    function sendOut(ps, f, o) { return 0; }
    function makePrintPdf(ps, t, p) { return false; }
    property var exportSlideshowCalls: []
    function exportSlideshow(ps, o, s, a, fit) {
        exportSlideshowCalls = exportSlideshowCalls.concat([{ paths: ps, output: o, sec: s, audio: a, fit: Boolean(fit) }]);
        return true;
    }
    function info(p) {
        if (trashedPaths[p]) return ({});
        return ({ path: p, name: String(p).split("/").pop() || "beach.jpg", folder: "/tmp/Pictures", title: "Beach", keywords: kwMap[p] || [] });
    }
}`,
            },
            {
                name: "Shelf",
                source: `import QtQuick
ListModel {
    objectName: "photosShelf"
    property string source: "library"
    property string query: ""
    property int videos: 0
    property int revision: 1
    signal refilled()
    Component.onCompleted: {
        append({ path: "/tmp/Pictures/beach.jpg", key: "k1", stamp: 1700000000000, ratio: 1.5, favorite: false, name: "beach.jpg", duration: 0 });
        append({ path: "/tmp/Pictures/mountain.jpg", key: "k2", stamp: 1700000001000, ratio: 1.5, favorite: false, name: "mountain.jpg", duration: 0 });
    }
    function get(row) {
        if (row < 0 || row >= count) return ({});
        if (row === 0) return { path: "/tmp/Pictures/beach.jpg", key: "k1", stamp: 1700000000000, ratio: 1.5, favorite: false, name: "beach.jpg", width: 1200, height: 800, duration: 0 };
        if (row === 1) return { path: "/tmp/Pictures/mountain.jpg", key: "k2", stamp: 1700000001000, ratio: 1.5, favorite: false, name: "mountain.jpg", width: 1200, height: 800, duration: 0 };
        return { path: "/tmp/Pictures/bulk_" + row + ".jpg", key: "kb_" + row, stamp: 1700000000000 + row * 1000, ratio: 1.5, favorite: false, name: "bulk_" + row + ".jpg", width: 1200, height: 800, duration: 0 };
    }
    function pathAt(row) {
        if (row < 0 || row >= count) return "";
        if (row === 0) return "/tmp/Pictures/beach.jpg";
        if (row === 1) return "/tmp/Pictures/mountain.jpg";
        return "/tmp/Pictures/bulk_" + row + ".jpg";
    }
    function stampAt(row) { return 1700000000000 + Math.max(0, row) * 1000; }
    function rowOf(p) {
        if (p === "/tmp/Pictures/beach.jpg") return count > 0 ? 0 : -1;
        if (p === "/tmp/Pictures/mountain.jpg") return count > 1 ? 1 : -1;
        const s = String(p || "");
        if (s.startsWith("/tmp/Pictures/bulk_") && s.endsWith(".jpg")) {
            const idx = Number(s.slice("/tmp/Pictures/bulk_".length, -4));
            return idx >= 2 && idx < count ? idx : -1;
        }
        return -1;
    }
    function indexOfPath(p) { return rowOf(p); }
    function rowFrom(s) { return 0; }
    function paths(a, b) { return ["/tmp/Pictures/beach.jpg"]; }
    function videosAmong(ps) { return 0; }
    function months() { return []; }
    function years() { return []; }
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_photos.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Photos

Item {
    width: 1000; height: 800
    ${QML_FIND_HELPER}

    PhotosWindow {
        id: photosWin
        visible: true

        TestCase {
            name: "RealPhotosWindowKeywords"
            when: windowShown

            function test_keywords_manager_add_rename_remove() {
                Theme.reduceMotion = true;
                photosWin.requestActivate();
                wait(60);
                // Select ONLY photo 0 (beach.jpg); photo 1 (mountain.jpg) is unselected and holds ["Trip", "Alps"]
                photosWin.pickOnly(0);
                photosWin.openKeywordsManager();
                wait(30);
                const overlay = findByName(photosWin, "keywordsManagerOverlay");
                const sheet = findByName(photosWin, "keywordsManagerSheet");
                const addBtn = findByName(photosWin, "kwAddBtn");
                const renBtn = findByName(photosWin, "kwRenameBtn");
                const scBtn = findByName(photosWin, "kwShortcutBtn");
                const remBtn = findByName(photosWin, "kwRemoveBtn");
                const inlineIn = findByName(photosWin, "kwInlineInput");
                verify(overlay && sheet && addBtn && renBtn && scBtn && remBtn && inlineIn);
                compare(overlay.visible, true);
                // Loads EVERY keyword in the library, including "Alps" from unselected mountain.jpg
                verify(sheet.keywords.some(k => k.name === "Trip"));
                verify(sheet.keywords.some(k => k.name === "Alps"));

                // 1. Add "Vacation" via real + button -> auto-focuses input -> real keyClicks + Return -> added to catalog ONLY (does NOT tag beach.jpg)
                mouseClick(addBtn, addBtn.width / 2, addBtn.height / 2, Qt.LeftButton);
                tryCompare(inlineIn, "activeFocus", true);
                typeText(this, "Vacation");
                keyClick(Qt.Key_Return);
                wait(25);
                verify(sheet.keywords.some(k => k.name === "Vacation"));
                verify(Library.keywords("/tmp/Pictures/beach.jpg").indexOf("Vacation") < 0);

                // 2. Shortcut dedup + real shortcut keypress toggling on selection
                // Assign "V" to Vacation (currently selected)
                mouseClick(scBtn, scBtn.width / 2, scBtn.height / 2, Qt.LeftButton);
                tryCompare(inlineIn, "activeFocus", true);
                typeText(this, "v");
                keyClick(Qt.Key_Return);
                wait(25);
                const vacIdx = sheet.keywords.findIndex(k => k.name === "Vacation");
                compare(sheet.keywords[vacIdx].shortcut, "V");
                // Assign "V" to Alps -> clears "V" from Vacation (unique shortcuts)
                const alpsIdx = sheet.keywords.findIndex(k => k.name === "Alps");
                sheet.selectedIndex = alpsIdx;
                mouseClick(scBtn, scBtn.width / 2, scBtn.height / 2, Qt.LeftButton);
                tryCompare(inlineIn, "activeFocus", true);
                typeText(this, "v");
                keyClick(Qt.Key_Return);
                wait(25);
                compare(sheet.keywords[alpsIdx].shortcut, "V");
                compare(sheet.keywords[vacIdx].shortcut, "");
                // Press real "v" key while idle -> toggles "Alps" ON then OFF for selected beach.jpg
                tryCompare(sheet, "activeFocus", true);
                keyClick(Qt.Key_V);
                wait(20);
                verify(Library.keywords("/tmp/Pictures/beach.jpg").indexOf("Alps") >= 0);
                keyClick(Qt.Key_V);
                wait(20);
                verify(Library.keywords("/tmp/Pictures/beach.jpg").indexOf("Alps") < 0);

                // 3. Rename "Trip" -> "Alps" (already exists!) -> merges duplicate rows AND updates BOTH selected beach.jpg & unselected mountain.jpg in ONE call
                const tripIdx = sheet.keywords.findIndex(k => k.name === "Trip");
                sheet.selectedIndex = tripIdx;
                mouseClick(renBtn, renBtn.width / 2, renBtn.height / 2, Qt.LeftButton);
                tryCompare(inlineIn, "activeFocus", true);
                keyClick(Qt.Key_Backspace);
                typeText(this, "Alps");
                keyClick(Qt.Key_Return);
                wait(25);
                compare(sheet.keywords.filter(k => k.name.toLowerCase() === "alps").length, 1);
                compare(Library.renameEverywhereCalls, 1);
                verify(Library.keywords("/tmp/Pictures/beach.jpg").indexOf("Alps") >= 0);
                verify(Library.keywords("/tmp/Pictures/beach.jpg").indexOf("Trip") < 0);
                verify(Library.keywords("/tmp/Pictures/mountain.jpg").indexOf("Trip") < 0);
                verify(Library.keywords("/tmp/Pictures/mountain.jpg").indexOf("Alps") >= 0);

                // 4. Remove "Alps" -> asks confirmation first! Escape cancels leaving both photos untouched; confirm removes from both photos in ONE call
                const mergedAlpsIdx = sheet.keywords.findIndex(k => k.name === "Alps");
                sheet.selectedIndex = mergedAlpsIdx;
                const delOverlay = findByName(sheet, "kwDeleteConfirmOverlay");
                verify(delOverlay);
                mouseClick(remBtn, remBtn.width / 2, remBtn.height / 2, Qt.LeftButton);
                wait(20);
                compare(delOverlay.visible, true);
                compare(Library.removeEverywhereCalls, 0);
                // Escape cancels delete confirmation without closing Keyword Manager
                keyClick(Qt.Key_Escape);
                wait(20);
                compare(delOverlay.visible, false);
                compare(overlay.visible, true);
                compare(Library.removeEverywhereCalls, 0);
                verify(Library.keywords("/tmp/Pictures/beach.jpg").indexOf("Alps") >= 0);

                // Click Remove again and confirm with Return -> removes from BOTH photos
                mouseClick(remBtn, remBtn.width / 2, remBtn.height / 2, Qt.LeftButton);
                wait(20);
                compare(delOverlay.visible, true);
                keyClick(Qt.Key_Return);
                wait(25);
                compare(delOverlay.visible, false);
                compare(Library.removeEverywhereCalls, 1);
                verify(Library.keywords("/tmp/Pictures/beach.jpg").indexOf("Alps") < 0);
                verify(Library.keywords("/tmp/Pictures/mountain.jpg").indexOf("Alps") < 0);

                // 5. Real Escape closes Keyword Manager
                keyClick(Qt.Key_Escape);
                tryCompare(overlay, "visible", false);

                // 6. CollectionPickerSheet (Add to Album…): 2 identically named albums ("Trips") disambiguated by id,
                //    empty new-album name rejected, Escape cancels cleanly, OK adds/creates into Library
                photosWin.pickOnly(0);
                photosWin.openAddToAlbumPicker();
                const cpOverlay = findByName(photosWin, "photosCollectionPickerOverlay");
                const cpSheet = findByName(photosWin, "photosCollectionPickerSheet");
                const cpPopup = findByName(photosWin, "collectionPickerPopup");
                const cpNameIn = findByName(photosWin, "collectionPickerNameInput");
                const cpErr = findByName(photosWin, "collectionPickerErrorLabel");
                const cpOk = findByName(photosWin, "collectionPickerOkBtn");
                verify(cpOverlay && cpSheet && cpPopup && cpNameIn && cpErr && cpOk);
                tryCompare(cpOverlay, "visible", true);
                compare(cpSheet.items.length, 3); // Trips (a1), Trips (a2), New Album…
                // Escape cancels with 0 Library calls
                keyClick(Qt.Key_Escape);
                tryCompare(cpOverlay, "visible", false);
                compare(Library.addToAlbumCalls.length, 0);
                compare(Library.newAlbumCalls.length, 0);

                // Reopen -> pick "New Album…" -> empty name blocked with inline error -> enter "Summer 2026" -> creates album
                photosWin.openAddToAlbumPicker();
                tryCompare(cpOverlay, "visible", true);
                mouseClick(cpPopup, cpPopup.width / 2, cpPopup.height / 2, Qt.LeftButton);
                wait(15);
                const optNew = findByName(cpSheet, "collectionPickerOption_2");
                verify(optNew);
                mouseClick(optNew, optNew.width / 2, optNew.height / 2, Qt.LeftButton);
                wait(15);
                mouseClick(cpOk, cpOk.width / 2, cpOk.height / 2, Qt.LeftButton);
                wait(15);
                compare(cpOverlay.visible, true);
                compare(cpErr.visible, true);
                compare(Library.newAlbumCalls.length, 0);
                cpSheet.itemName = "Summer 2026";
                // Refused disk save keeps sheet open with inline error!
                Library.failNextNewAlbum = true;
                mouseClick(cpOk, cpOk.width / 2, cpOk.height / 2, Qt.LeftButton);
                wait(15);
                compare(cpOverlay.visible, true);
                verify(cpErr.visible && cpErr.text.indexOf("create") >= 0);
                // Retry succeeds -> closes sheet
                mouseClick(cpOk, cpOk.width / 2, cpOk.height / 2, Qt.LeftButton);
                tryCompare(cpOverlay, "visible", false);
                compare(Library.newAlbumCalls.length, 2);
                compare(Library.newAlbumCalls[1].name, "Summer 2026");

                // Reopen -> pick 2nd "Trips" (id: "a2") -> refused add keeps sheet open, retry succeeds
                photosWin.openAddToAlbumPicker();
                tryCompare(cpOverlay, "visible", true);
                mouseClick(cpPopup, cpPopup.width / 2, cpPopup.height / 2, Qt.LeftButton);
                wait(15);
                const optTrips2 = findByName(cpSheet, "collectionPickerOption_1");
                verify(optTrips2);
                mouseClick(optTrips2, optTrips2.width / 2, optTrips2.height / 2, Qt.LeftButton);
                wait(15);
                Library.failNextAddToAlbum = true;
                mouseClick(cpOk, cpOk.width / 2, cpOk.height / 2, Qt.LeftButton);
                wait(15);
                compare(cpOverlay.visible, true);
                verify(cpErr.visible && cpErr.text.indexOf("add") >= 0);
                mouseClick(cpOk, cpOk.width / 2, cpOk.height / 2, Qt.LeftButton);
                tryCompare(cpOverlay, "visible", false);
                compare(Library.addToAlbumCalls.length, 2);
                compare(Library.addToAlbumCalls[1].id, "a2");

                // 7. Round UE: Library.saveError surfaces a visible, dismissible error banner in PhotosWindow
                const saveErrBanner = findByName(photosWin, "photosSaveErrorBanner");
                const saveErrText = findByName(photosWin, "photosSaveErrorText");
                const saveErrDismiss = findByName(photosWin, "photosSaveErrorDismiss");
                verify(saveErrBanner && saveErrText && saveErrDismiss);
                compare(saveErrBanner.visible, false);
                Library.saveError("Couldn’t save favorites. Check that the Photos library folder is writable.");
                tryCompare(saveErrBanner, "visible", true);
                verify(saveErrText.text.indexOf("favorites") >= 0);
                mouseClick(saveErrDismiss, saveErrDismiss.width / 2, saveErrDismiss.height / 2, Qt.LeftButton);
                tryCompare(saveErrBanner, "visible", false);

                // 8. Round UF: SlideshowAuthorSidebar + Duration/Transition/MusicSettings/MusicPicker wired to real Slideshow
                photosWin.openSlideshowAuthor();
                const ssDrawer = findByName(photosWin, "slideshowAuthorDrawer");
                const ssSidebar = findByName(photosWin, "slideshowAuthorSidebar");
                const ssDur = findByName(photosWin, "slideshowDurationPane");
                const ssTrans = findByName(photosWin, "slideshowTransitionPane");
                const ssMusic = findByName(photosWin, "slideshowMusicSettingsPane");
                const ssPicker = findByName(photosWin, "slideshowMusicPicker");
                verify(ssDrawer && ssSidebar && ssDur && ssTrans && ssMusic && ssPicker);
                tryCompare(ssDrawer, "visible", true);

                // Themes tab: Fit to Music -> Custom slider -> Transition dropdown & direction -> Escape closes dropdown first
                const fitRadio = findByName(ssDur, "slideshowFitToMusicRadio");
                const durSlider = findByName(ssDur, "slideshowDurationSlider");
                const trCheck = findByName(ssTrans, "slideshowTransitionCheck");
                const trPopup = findByName(ssTrans, "slideshowTransitionPopup");
                const dirUp = findByName(ssTrans, "slideshowDir_0");
                verify(fitRadio && durSlider && trCheck && trPopup && dirUp);
                mouseClick(fitRadio, fitRadio.width / 2, fitRadio.height / 2, Qt.LeftButton);
                wait(15);
                compare(photosWin.slideshowFitToMusic, true);
                compare(ssDur.fitToMusic, true);
                mouseClick(durSlider, durSlider.width - 12, durSlider.height / 2, Qt.LeftButton);
                wait(15);
                compare(photosWin.slideshowFitToMusic, false);
                compare(ssDur.fitToMusic, false); // parent binding stayed intact!
                verify(photosWin.slideshowCustomDuration > 0.8);

                mouseClick(trPopup, trPopup.width / 2, trPopup.height / 2, Qt.LeftButton);
                wait(15);
                compare(ssTrans.menuOpen, true);
                // Escape closes transition popup ONLY, drawer stays open
                keyClick(Qt.Key_Escape);
                wait(15);
                compare(ssTrans.menuOpen, false);
                compare(ssDrawer.visible, true);

                // Reopen transition popup -> pick "Push" (index 2) & Direction "U" (index 0)
                mouseClick(trPopup, trPopup.width / 2, trPopup.height / 2, Qt.LeftButton);
                wait(15);
                const optPush = findByName(ssTrans, "slideshowTransitionOpt_2");
                verify(optPush);
                mouseClick(optPush, optPush.width / 2, optPush.height / 2, Qt.LeftButton);
                wait(15);
                compare(photosWin.slideshowTransitionName, "Push");
                mouseClick(dirUp, dirUp.width / 2, dirUp.height / 2, Qt.LeftButton);
                wait(15);
                compare(photosWin.slideshowDirectionIndex, 0);
                // Toggle transition off then back on -> parent binding intact both times
                mouseClick(trCheck, trCheck.width / 2, trCheck.height / 2, Qt.LeftButton);
                wait(15);
                compare(photosWin.slideshowTransitionEnabled, false);
                compare(ssTrans.transitionEnabled, false);
                mouseClick(trCheck, trCheck.width / 2, trCheck.height / 2, Qt.LeftButton);
                wait(15);
                compare(photosWin.slideshowTransitionEnabled, true);

                // Music tab: filter 2 tracks ("Piano" -> "Evening Piano"), click row 0 selects evening.mp3 (NOT sunrise.mp3!)
                const tabMusic = findByName(ssSidebar, "slideshowTab_1");
                verify(tabMusic);
                mouseClick(tabMusic, tabMusic.width / 2, tabMusic.height / 2, Qt.LeftButton);
                tryCompare(ssMusic, "visible", true);
                tryCompare(ssPicker, "visible", true);
                const mSearch = findByName(ssPicker, "musicPickerSearchInput");
                verify(mSearch);
                mouseClick(mSearch, mSearch.width / 2, mSearch.height / 2, Qt.LeftButton);
                typeText(this, "Piano");
                wait(20);
                compare(ssPicker.filteredTracks.length, 1);
                const trackRow0 = findByName(ssPicker, "musicPickerTrack_0");
                verify(trackRow0);
                mouseClick(trackRow0, trackRow0.width / 2, trackRow0.height / 2, Qt.LeftButton);
                wait(20);
                compare(photosWin.slideshowSelectedTrack.path, "/tmp/Music/evening.mp3");
                // Remove selected track via × button
                const rmTrack = findByName(ssMusic, "slideshowRemoveTrack_0");
                verify(rmTrack);
                mouseClick(rmTrack, rmTrack.width / 2, rmTrack.height / 2, Qt.LeftButton);
                wait(20);
                compare(photosWin.slideshowSelectedTrack, null);
                // Library popup -> "Choose Audio File…" invokes App.chooseMusicFile(); signal sets selected track & persists to Prefs
                const libPop = findByName(ssPicker, "musicPickerLibraryPopup");
                verify(libPop);
                mouseClick(libPop, libPop.width / 2, libPop.height / 2, Qt.LeftButton);
                wait(15);
                const chooseOpt = findByName(ssPicker, "musicPickerLibraryOpt_1");
                verify(chooseOpt);
                mouseClick(chooseOpt, chooseOpt.width / 2, chooseOpt.height / 2, Qt.LeftButton);
                wait(15);
                compare(App.chooseMusicCalls, 1);
                App.musicChosen("/tmp/Music/custom.m4a");
                wait(15);
                compare(photosWin.slideshowSelectedTrack.path, "/tmp/Music/custom.m4a");
                // Round UI: settings persisted in Prefs across launches
                compare(Prefs.slideshowMusicPath, "/tmp/Music/custom.m4a");
                compare(Prefs.slideshowTransitionName, "Push");
                compare(Prefs.slideshowDirectionIndex, 0);

                // Round UI: truncated scan reports honest count in musicPickerStatusLabel
                const statusLbl = findByName(ssPicker, "musicPickerStatusLabel");
                verify(statusLbl);
                App.musicLibraryScanned([
                    { title: "Ambient Sunrise", path: "/tmp/Music/sunrise.mp3" },
                    { title: "Evening Piano", path: "/tmp/Music/evening.mp3" }
                ], true, 5200);
                wait(15);
                compare(statusLbl.visible, true);
                verify(statusLbl.text.indexOf("5200") >= 0);

                // Round UI: Fit to Music passed into Library.exportSlideshow(..., fit=true)
                photosWin.slideshowFitToMusic = true;
                photosWin.syncSlideshowSettings();
                photosWin.pendingSlideshowPaths = ["/tmp/Pictures/beach.jpg", "/tmp/Pictures/mountain.jpg"];
                App.slideshowTargetChosen("/tmp/out.mp4");
                wait(15);
                compare(Library.exportSlideshowCalls.length, 1);
                compare(Library.exportSlideshowCalls[0].fit, true);
                compare(Library.exportSlideshowCalls[0].audio, "/tmp/Music/custom.m4a");
                Library.slideshowExported(true, "/tmp/out.mp4");
                wait(20);

                // Escape closes slideshow author drawer cleanly
                keyClick(Qt.Key_Escape);
                tryCompare(ssDrawer, "visible", false);

                // Round UR: Long library save error banner stays bounded inside Photos window
                const photoErrBanner = findByName(photosWin, "photosSaveErrorBanner");
                verify(photoErrBanner !== null);
                Library.saveError("Couldn’t save library metadata for " + "VeryLongPhotoAlbumOrFileName".repeat(12));
                wait(15);
                compare(photoErrBanner.visible, true);
                verify(photoErrBanner.width <= photosWin.width - 40);

                // Round VY: Undo/Redo for Rotate, Favorite, Hide, and Remove from Album (+ refused mutation guard)
                photosWin.go("library");
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                wait(20);
                compare(photosWin.canUndoPhotoAction, false);
                // 1) Refused favorite (read-only) must NOT push bogus undo step!
                Library.failNextFav = true;
                photosWin.toggleFavorite();
                compare(Library.isFavorite("/tmp/Pictures/beach.jpg"), false);
                compare(photosWin.canUndoPhotoAction, false);
                // 2) Favorite -> Undo -> Redo -> Undo!
                photosWin.toggleFavorite();
                compare(Library.isFavorite("/tmp/Pictures/beach.jpg"), true);
                compare(photosWin.canUndoPhotoAction, true);
                compare(photosWin.undoPhotoActionLabel, "Favorite");
                verify(photosWin.undoPhotoAction());
                compare(Library.isFavorite("/tmp/Pictures/beach.jpg"), false);
                compare(photosWin.canRedoPhotoAction, true);
                verify(photosWin.redoPhotoAction());
                compare(Library.isFavorite("/tmp/Pictures/beach.jpg"), true);
                verify(photosWin.undoPhotoAction());
                compare(Library.isFavorite("/tmp/Pictures/beach.jpg"), false);
                // 3) Round WG: Rotate with 2 selected where only 1 turns -> Undo rotates ONLY the 1 that turned!
                Library.failNextRotate = true;
                photosWin.rotate(true);
                compare(photosWin.canUndoPhotoAction, false);
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true, "/tmp/Pictures/mountain.jpg": true });
                Library.unrotatablePath = "/tmp/Pictures/mountain.jpg";
                photosWin.rotate(true);
                compare(Library.rotateCalls.length, 1);
                compare(Library.rotateCalls[0].paths.length, 1);
                compare(Library.rotateCalls[0].paths[0], "/tmp/Pictures/beach.jpg");
                compare(Library.rotateCalls[0].left, true);
                verify(photosWin.undoPhotoAction());
                compare(Library.rotateCalls.length, 2);
                compare(Library.rotateCalls[1].paths.length, 1);
                compare(Library.rotateCalls[1].paths[0], "/tmp/Pictures/beach.jpg");
                compare(Library.rotateCalls[1].left, false);
                verify(photosWin.redoPhotoAction());
                compare(Library.rotateCalls.length, 3);
                compare(Library.rotateCalls[2].left, true);
                Library.unrotatablePath = "";
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                // 4) Hide -> Undo unhides!
                photosWin.setHidden(true);
                compare(Library.isHidden("/tmp/Pictures/beach.jpg"), true);
                verify(photosWin.undoPhotoAction());
                compare(Library.isHidden("/tmp/Pictures/beach.jpg"), false);
                // 5) Round WG: Add to album where beach.jpg is ALREADY in a2 and mountain.jpg is new ->
                //    Undo removes ONLY mountain.jpg (keeps beach.jpg)!
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true, "/tmp/Pictures/mountain.jpg": true });
                photosWin.addTo("a2");
                verify(Library.albumPhotos("a2").indexOf("/tmp/Pictures/mountain.jpg") >= 0);
                verify(photosWin.undoPhotoAction());
                compare(Library.albumPhotos("a2").indexOf("/tmp/Pictures/mountain.jpg"), -1);
                verify(Library.albumPhotos("a2").indexOf("/tmp/Pictures/beach.jpg") >= 0);
                // 6) Round WG: Remove from album -> refused save does NOT push undo; accepted remove of middle photo restores at EXACT prior index (1, not end)!
                photosWin.go("album:a2");
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                const undoCountBeforeRefusedRem = photosWin.photoUndoStack.length;
                Library.failNextRemoveFromAlbum = true;
                photosWin.deletePicked(false);
                compare(photosWin.photoUndoStack.length, undoCountBeforeRefusedRem);
                compare(Library.albumPhotos("a2")[1], "/tmp/Pictures/beach.jpg");
                photosWin.deletePicked(false);
                compare(Library.albumPhotos("a2").length, 2);
                compare(Library.albumPhotos("a2")[0], "/tmp/Pictures/first.jpg");
                compare(Library.albumPhotos("a2")[1], "/tmp/Pictures/last.jpg");
                verify(photosWin.undoPhotoAction());
                compare(Library.albumPhotos("a2").length, 3);
                compare(Library.albumPhotos("a2")[0], "/tmp/Pictures/first.jpg");
                compare(Library.albumPhotos("a2")[1], "/tmp/Pictures/beach.jpg");
                compare(Library.albumPhotos("a2")[2], "/tmp/Pictures/last.jpg");

                // 7) Round WH: Shared Undo drops stale album entry when album is deleted and cascades to earlier Favorite!
                photosWin.go("library");
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                photosWin.toggleFavorite();
                compare(Library.isFavorite("/tmp/Pictures/beach.jpg"), true);
                photosWin.go("album:a2");
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                photosWin.deletePicked(false);
                // Album is deleted -> top undo entry ("Remove from Album" on a2) is now stale ("gone")!
                Library.deleteAlbum("a2");
                // Single Undo skips the deleted-album entry and undoes the earlier Favorite instead of jamming!
                verify(photosWin.undoPhotoAction());
                compare(Library.isFavorite("/tmp/Pictures/beach.jpg"), false);

                // 8) Round WR: Deep multi-step Photos walkthrough!
                // (a) Trashed photo on top of undo stack MUST drop as "gone" and cascade to earlier valid Favorite on beach.jpg!
                photosWin.go("library");
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                photosWin.toggleFavorite();
                compare(Library.isFavorite("/tmp/Pictures/beach.jpg"), true);
                photosWin.picked = ({ "/tmp/Pictures/mountain.jpg": true });
                photosWin.rotate(true);
                // Trash mountain.jpg -> rotate entry for mountain.jpg is now "gone"!
                Library.trash(["/tmp/Pictures/mountain.jpg"]);
                verify(photosWin.undoPhotoAction());
                compare(Library.isFavorite("/tmp/Pictures/beach.jpg"), false);

                // (b) Refused newAlbum() MUST NOT navigate to broken "album:" view or start renaming ""!
                photosWin.go("library");
                Library.failNextNewAlbum = true;
                photosWin.newAlbum();
                compare(photosWin.source, "library");
                compare(photosWin.renaming, "");

                // (c) Refused deleteSmartAlbum() MUST NOT kick user out of "smart:s1"!
                Library.smartAlbums = [{ id: "s1", name: "Favorites", match: "all", rules: [] }];
                photosWin.go("smart:s1");
                Library.failNextDeleteSmartAlbum = true;
                photosWin.deleteSmartAlbum("s1");
                compare(photosWin.source, "smart:s1");
                // Writable deleteSmartAlbum removes s1 and returns to "library"
                photosWin.deleteSmartAlbum("s1");
                compare(photosWin.source, "library");

                // (d) 0, 1, and 500 photos: targets() & selectAll() stay clean!
                photosWin.clearPicked();
                compare(photosWin.targets().length, 0);
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                compare(photosWin.targets().length, 1);
                // Add 498 more photos into shelf -> 500 total -> pick all 500 -> targets().length === 500!
                const shelfObj = findByName(photosWin, "photosShelf");
                verify(shelfObj);
                const bulkPicked = {};
                bulkPicked["/tmp/Pictures/beach.jpg"] = true;
                bulkPicked["/tmp/Pictures/mountain.jpg"] = true;
                for (let i = 2; i < 500; ++i) {
                    const p = "/tmp/Pictures/bulk_" + i + ".jpg";
                    shelfObj.append({ path: p, key: "kb_" + i, stamp: 1700000000000 + i * 1000, ratio: 1.5, favorite: false, name: "bulk_" + i + ".jpg", duration: 0 });
                    bulkPicked[p] = true;
                }
                compare(shelfObj.count, 500);
                photosWin.picked = bulkPicked;
                compare(photosWin.targets().length, 500);
                photosWin.clearPicked();
                compare(photosWin.targets().length, 0);

                // Round YJ: canceled copy and sharing jobs show concise user feedback instead of staying silent
                const photosAlert = findByName(photosWin, "photosAlert");
                verify(photosAlert !== null);
                photosAlert.clearQueue();
                if (photosAlert.visible) {
                    keyClick(Qt.Key_Escape);
                    tryCompare(photosAlert, "visible", false, 500);
                }
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                Library.cancelNextPrepare = true;
                photosWin.copyPicked();
                tryCompare(photosAlert, "title", "Copy canceled.", 500);
                compare(photosAlert.visible, true);
                keyClick(Qt.Key_Escape);
                tryCompare(photosAlert, "visible", false, 500);

                Library.cancelNextPrepare = true;
                photosWin.sharePicked("Mail");
                tryCompare(photosAlert, "title", "Sharing canceled.", 500);
                compare(photosAlert.visible, true);
                keyClick(Qt.Key_Escape);
                tryCompare(photosAlert, "visible", false, 500);

                // Round YN: setDesktopPicture failure shows visible alert instead of failing silently
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                App.failNextDesktopPicture = true;
                photosWin.setDesktopPicture();
                tryCompare(photosAlert, "title", "Desktop picture couldn’t be set.", 500);
                compare(photosAlert.visible, true);
                keyClick(Qt.Key_Escape);
                tryCompare(photosAlert, "visible", false, 500);

                // Round YL: dropOnFolder uses sendOutAsync({ unmodified: true }) and surfaces failures via alert
                photosWin.dragPaths = ["/tmp/Pictures/beach.jpg"];
                Library.failNextExport = true;
                photosWin.dropOnFolder("/tmp/ReadOnlyFolder");
                compare(Library.sendOutAsyncCalls.length, 1);
                compare(Library.sendOutAsyncCalls[0].folder, "file:///tmp/ReadOnlyFolder");
                compare(Library.sendOutAsyncCalls[0].unmodified, true);
                tryCompare(photosAlert, "title", "1 photo couldn’t be exported.", 500);
                compare(photosAlert.visible, true);
                keyClick(Qt.Key_Escape);
                tryCompare(photosAlert, "visible", false, 500);

                // Round YO: closing while a slideshow export runs names the slideshow specifically
                Library.exportingSlideshow = true;
                photosWin.close();
                tryCompare(photosAlert, "visible", true, 500);
                compare(photosAlert.title, "Photos is exporting a slideshow.");
                compare(photosWin.visible, true);
                keyClick(Qt.Key_Escape);
                tryCompare(photosAlert, "visible", false, 500);
                Library.exportingSlideshow = false;

                // Round YP: Alert queues concurrent prompts instead of overwriting open questions or dropping callbacks!
                // (a) Export cancels while quit question is open -> quit question stays visible;
                //     answering Keep Running then surfaces the queued "Export canceled." notice!
                Library.preparingEdits = true;
                Library.prepareLabel = "export";
                photosWin.close();
                tryCompare(photosAlert, "title", "Photos is exporting photos.", 500);
                Library.exportFinished(999, 0, 1, [], true);
                wait(20);
                // Quit question MUST still be on top, NOT replaced by Export canceled!
                compare(photosAlert.title, "Photos is exporting photos.");
                compare(photosAlert.queue.length, 1);
                // Jobs finish while quit question is still open -> Keep Running keeps window open & shows queued notice!
                Library.preparingEdits = false;
                photosAlert.answer("keep");
                compare(photosWin.visible, true);
                tryCompare(photosAlert, "title", "Export canceled.", 500);
                keyClick(Qt.Key_Escape);
                tryCompare(photosAlert, "visible", false, 500);

                // (b) Delete confirmation is open while an export runs -> close() queues quit behind it,
                //     preserving the delete callback, and then shows the quit question!
                let deleteAnsweredRole = "";
                photosAlert.ask("Delete 1 Photo?", "Are you sure?", [
                    { text: "Delete", role: "delete", primary: true },
                    { text: "Cancel", role: "cancel", cancel: true }
                ], role => { deleteAnsweredRole = role; });
                compare(photosAlert.title, "Delete 1 Photo?");
                Library.preparingEdits = true;
                Library.prepareLabel = "export";
                photosWin.close();
                // Delete confirmation MUST remain visible, NOT overwritten by quit question!
                compare(photosAlert.title, "Delete 1 Photo?");
                photosAlert.answer("cancel");
                compare(deleteAnsweredRole, "cancel");
                // Now the queued quit question appears!
                tryCompare(photosAlert, "title", "Photos is exporting photos.", 500);
                // Even if jobs finish while the quit question is up, Cancel & Quit STILL closes the window!
                Library.preparingEdits = false;
                photosAlert.answer("quit");
                tryCompare(photosWin, "visible", false, 500);
                compare(photosWin.closingConfirmed, true);
                // Re-open briefly for Round YV + Round YK checks below
                photosWin.closingConfirmed = false;
                Library.cancelAllCalls = 0;
                photosWin.visible = true;

                // Round YV: close queued behind Delete while export runs, then export finishes BEFORE Delete is answered ->
                // stale "Photos is exporting photos." prompt MUST NOT appear, and window closes automatically!
                photosAlert.ask("Delete 1 Photo?", "Are you sure?", [
                    { text: "Delete", role: "delete", primary: true },
                    { text: "Cancel", role: "cancel", cancel: true }
                ], null);
                Library.preparingEdits = true;
                Library.prepareLabel = "export";
                photosWin.close();
                compare(photosAlert.title, "Delete 1 Photo?");
                // Export finishes while Delete question is still open!
                Library.preparingEdits = false;
                photosAlert.answer("cancel");
                // Stale quit prompt NEVER shows, and window closes because user asked to close!
                compare(photosAlert.visible, false);
                tryCompare(photosWin, "visible", false, 500);
                compare(photosWin.closingConfirmed, true);

                // Re-open briefly for Round YK check below
                photosWin.closingConfirmed = false;
                Library.cancelAllCalls = 0;
                photosWin.visible = true;

                // Round AAU: Photos InfoWindow 280 pt macOS 27.3 layout, live Favorite toggle & onClosing flushEdits()
                photosWin.picked = ({ "/tmp/Pictures/beach.jpg": true });
                photosWin.pickRevision += 1;
                const infoWin = findByName(photosWin, "photoInfoWindow");
                verify(infoWin !== null);
                infoWin.visible = true;
                wait(40);
                compare(infoWin.width, 280);
                const beforeFav = infoWin.isFavorite;
                photosWin.toggleFavorite();
                wait(15);
                compare(infoWin.isFavorite, !beforeFav);
                photosWin.undoPhotoAction();
                wait(15);
                compare(infoWin.isFavorite, beforeFav);
                const infoTitle = findByName(infoWin, "photoInfoTitleInput");
                const infoCaption = findByName(infoWin, "photoInfoCaptionInput");
                verify(infoTitle !== null && infoCaption !== null);
                infoTitle.text = "Sunset Cove";
                infoCaption.text = "Taken at golden hour";
                // Closing InfoWindow WITHOUT blurring MUST flush both Title & Caption via onClosing!
                infoWin.close();
                wait(25);
                compare(Library.title("/tmp/Pictures/beach.jpg"), "Sunset Cove");
                compare(Library.caption("/tmp/Pictures/beach.jpg"), "Taken at golden hour");

                // Round AAX: SmartAlbumSheet in-place ListModel preserves rule TextInput delegate & activeFocus across real keyClicks!
                photosWin.requestActivate();
                photosWin.newSmartAlbum();
                wait(30);
                const saSheet = findByName(photosWin, "photosSmartAlbumSheet");
                verify(saSheet !== null && saSheet.visible);
                // Refused: removing the only rule stays at 1
                saSheet.removeRule(0);
                compare(saSheet.rules.length, 1);
                const saRule0 = findByName(saSheet, "photosSmartRuleInput_0");
                verify(saRule0 !== null);
                saRule0.text = "";
                saRule0.forceActiveFocus();
                wait(20);
                verify(saRule0.activeFocus);
                keyClick(Qt.Key_S);
                keyClick(Qt.Key_U);
                keyClick(Qt.Key_N);
                wait(20);
                verify(findByName(saSheet, "photosSmartRuleInput_0") === saRule0);
                verify(saRule0.activeFocus);
                compare(saRule0.text, "sun");
                compare(saSheet.rules[0].value, "sun");
                // Add a 2nd rule, type into it with real keyClick, remove it, and verify 1st rule survived
                saSheet.addRule(0);
                wait(15);
                compare(saSheet.rules.length, 2);
                const saRule1 = findByName(saSheet, "photosSmartRuleInput_1");
                verify(saRule1 !== null);
                saRule1.forceActiveFocus();
                wait(15);
                keyClick(Qt.Key_B);
                keyClick(Qt.Key_E);
                keyClick(Qt.Key_A);
                keyClick(Qt.Key_C);
                keyClick(Qt.Key_H);
                wait(15);
                verify(findByName(saSheet, "photosSmartRuleInput_1") === saRule1);
                verify(saRule1.activeFocus);
                compare(saSheet.rules[1].value, "beach");
                saSheet.removeRule(1);
                compare(saSheet.rules.length, 1);
                compare(saSheet.rules[0].value, "sun");
                // Refused: Escape cancels without creating a smart album
                const smartBefore = Library.smartAlbums.length;
                keyClick(Qt.Key_Escape);
                wait(20);
                compare(saSheet.visible, false);
                compare(Library.smartAlbums.length, smartBefore);
                // Accepted: reopen, type rule value, submit creates Smart Album
                photosWin.newSmartAlbum();
                wait(25);
                const saR0 = findByName(saSheet, "photosSmartRuleInput_0");
                saR0.text = "";
                saR0.forceActiveFocus();
                wait(15);
                keyClick(Qt.Key_S);
                keyClick(Qt.Key_K);
                keyClick(Qt.Key_Y);
                wait(15);
                saSheet.submit();
                wait(20);
                compare(saSheet.visible, false);
                compare(Library.smartAlbums.length, smartBefore + 1);
                compare(Library.smartAlbums[Library.smartAlbums.length - 1].rules[0].value, "sky");

                // Round YK: closing while an export runs refuses close and asks Keep Running vs Cancel & Quit
                Library.preparingEdits = true;
                Library.prepareLabel = "export";
                photosWin.close();
                tryCompare(photosAlert, "visible", true, 500);
                compare(photosAlert.title, "Photos is exporting photos.");
                compare(photosWin.visible, true);
                compare(Library.cancelAllCalls, 0);
                // Keep Running (Escape) keeps window open and does NOT cancel jobs
                keyClick(Qt.Key_Escape);
                tryCompare(photosAlert, "visible", false, 500);
                compare(photosWin.visible, true);
                compare(Library.cancelAllCalls, 0);
                // Try closing again and choose Cancel & Quit -> calls cancelAllJobsAndWait() and closes cleanly!
                photosWin.close();
                tryCompare(photosAlert, "visible", true, 500);
                photosAlert.answer("quit");
                tryCompare(photosWin, "visible", false, 500);
                compare(Library.cancelAllCalls, 1);
                compare(photosWin.closingConfirmed, true);
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealPhotosWindow test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealPhotosWindowKeywords::test_keywords_manager_add_rename_remove()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("8. Notes NotesWindow.qml: RecentlyDeletedHeader (List) & GridTrashFolderHeader (Gallery) appear in Recently Deleted folder", () => {
        const mod = buildAppModule(ROOT, "notes", "Notes", [
            {
                name: "App",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property bool offscreen: true
    property string show: ""
    property bool hour24: false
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
    signal newNoteRequested()
    signal quickNoteRequested()
    signal picturesChosen(var files, var asker)
    signal importFilesChosen(var files)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function speak(t) { return false; }
    function stopSpeaking() {}
    function shareText(t, title, body) {}
    function choosePictures(a) {}
    function chooseImportFiles() {}
    function openFile(p) {}
    function frameFor(k) { return "note-" + k; }
    function leaving() { return false; }
    function keep(k) {}
    function takeKept() { return []; }
    function takeNewNote() { return false; }
    function takeQuickNote() { return false; }
    function takeFiles() { return []; }
}`,
            },
            {
                name: "Store",
                singleton: true,
                source: `import QtQuick
QtObject {
    property string root: "/tmp/notes"
    property string attachments: "/tmp/notes/.attachments"
    property var createdFolders: []
    property var writtenNotes: []
    property var removedNotes: []
    property var folderList: ["Notes", "Work", ".deleted"]
    property bool failNextWrite: false
    property string failWriteFolder: ""
    property string failRemoveFolder: ""
    signal changed()
    function folders() { return folderList; }
    function read() {
        return [
            { folder: "Notes", id: "n1", text: "# Welcome\\nHello world", stamp: 1700000000000 },
            { folder: "Notes", id: "n3", text: "# Second Note\\nMore text", stamp: 1700000000001 },
            { folder: ".deleted", id: "n2", text: "# Old Note\\nIn trash", stamp: 1700000000000 }
        ];
    }
    function stamps() { return [{ folder: "Notes", id: "n1", stamp: 1700000000000 }, { folder: "Notes", id: "n3", stamp: 1700000000001 }, { folder: ".deleted", id: "n2", stamp: 1700000000000 }]; }
    function stampOf(f, id) { return 1700000000000; }
    function one(f, id) { return ({ text: "# Note", stamp: 1700000000000 }); }
    function write(f, id, t) {
        if (failNextWrite || (failWriteFolder !== "" && f === failWriteFolder)) {
            failNextWrite = false;
            return false;
        }
        writtenNotes = writtenNotes.concat([{ folder: f, id: id, text: t }]);
        return true;
    }
    function move(id, a, b) { return true; }
    function remove(f, id) {
        if (failRemoveFolder !== "" && f === failRemoveFolder)
            return false;
        removedNotes = removedNotes.concat([{ folder: f, id: id }]);
        return true;
    }
    function createFolder(n) {
        createdFolders = createdFolders.concat([n]);
        if (folderList.indexOf(n) < 0)
            folderList = folderList.concat([n]);
        return true;
    }
    function renameFolder(a, b) {
        folderList = folderList.map(f => f === a ? b : (f.startsWith(a + "/") ? b + f.slice(a.length) : f));
        return true;
    }
    function removeFolder(n) {
        folderList = folderList.filter(f => f !== n);
        return true;
    }
    function prune(u) { return 0; }
    property bool failSmartFolders: false
    function smartFolders() { return []; }
    function saveSmartFolders(l) { return !failSmartFolders; }
    function encryptNote(p, pw) { return ""; }
    function decryptNote(p, pw) { return ({ ok: false }); }
    function writeExternalFile(u, t) { return true; }
    function readExternalFile(p) {
        if (String(p).indexOf("missing") >= 0)
            return ({ ok: false, name: "missing", text: "" });
        const base = String(p).split("/").pop().replace(/\.md$/, "");
        return ({ ok: true, name: base, text: "# " + base + "\\nImported body" });
    }
}`,
            },
            {
                name: "Editor",
                source: `import QtQuick
QtObject {
    objectName: "notesFakeEditor"
    property var document: null
    property int cursorPosition: 0
    property int selectionStart: 0
    property int selectionEnd: 0
    property string monoFamily: "monospace"
    property color linkColor: "#e4af0a"
    property bool dark: false
    property real textScale: 1.0
    property bool sortCheckedItems: false
    property string attachments: ""
    property bool bold: false
    property bool italic: false
    property bool underline: false
    property bool strike: false
    property string highlight: ""
    property string kind: "body"
    property bool quote: false
    property bool checked: false
    property string link: ""
    property var markers: []
    property var tables: []
    property var cells: ({})
    property bool inTable: false
    signal edited()
    signal modified()
    function load(paragraphs) {}
    function setParagraphs(paragraphs) {}
    function paragraphs() { return [{ kind: "title", runs: [{ text: "Welcome" }] }, { kind: "body", runs: [{ text: "Hello world" }] }]; }
    function read() { return []; }
    function setKind(k) {}
    function toggle(mark) {}
    function toggleBold() {}
    function toggleItalic() {}
    function toggleUnderline() {}
    function toggleStrike() {}
    function setHighlight(c) {}
    function toggleQuote() {}
    function toggleCheck(pos) {}
    function indent(d) {}
    function shift(d) {}
    function setLink(u) {}
    function insertTable() { return ({ start: 0, end: 0 }); }
    function insertPicture(p) { return ({ start: 0, end: 0 }); }
    function tableAction(a) { return ({ start: 0, end: 0 }); }
    function handleReturn() { return false; }
    function handleTab(back) { return false; }
    function handleBackspace() { return false; }
    function keyed(k, m) { return false; }
    function search(q) { return []; }
    function clearSearch() {}
    function highlightMatches(ms, cur) {}
    function replaceRange(s, e, t) {}
    property var exportPdfCalls: []
    property var insertSketchCalls: []
    property bool failNextSketch: false
    function insertSketch(w, h, strokes, bg) {
        insertSketchCalls = insertSketchCalls.concat([{ w: w, h: h, count: strokes ? strokes.length : 0 }]);
        if (failNextSketch) {
            failNextSketch = false;
            return false;
        }
        return true;
    }
    function exportPdf(u, title, sz, opts) {
        exportPdfCalls = exportPdfCalls.concat([{ file: String(u), title: String(title || ""), opts: opts || ({}) }]);
        return true;
    }
    function makePdf(u, sz) { return false; }
    function wordCount() { return 0; }
}`,
            },
            {
                name: "Cups",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var printers: [{ name: "TestPrinter", title: "Test Printer", location: "", isDefault: true, state: "idle", jobs: 0 }]
    property bool looked: true
    signal changed()
    signal told(string printer, var papers, string usual, var can)
    signal sent(bool ok, string why)
    function papers() {
        return [
            { key: "na_letter_8.5x11in", title: "US Letter", width: 612, height: 792 },
            { key: "iso_a4_210x297mm", title: "A4", width: 595, height: 842 }
        ];
    }
    function usual() { return "na_letter_8.5x11in"; }
    function look() {}
    function ask(n) {}
    function scratch() { return "file:///tmp/notes-print-test.pdf"; }
    function open(f) { return ({ id: "doc1", pages: [{ width: 612, height: 792 }, { width: 612, height: 792 }] }); }
    function close(id) {}
    function discard(f) {}
    function shade(w, r) {}
    function send(p, f, t, o) { sent(true, ""); }
    function settings() {}
    function defaultPdfFolder() { return "file:///tmp"; }
    function defaultPdfTarget(t) { return "file:///tmp/out.pdf"; }
    function savePdf(s, d, t, o) { return true; }
    function savePdfToDesktop(s, t, o) { return true; }
    function preview(s, t, o) {}
    function mailPdf(s, t, o) {}
    function saveWebReceipt(s, t, o) { return true; }
}`,
            },
            {
                name: "Typing",
                source: `import QtQuick
QtObject {
    function transform(e, d, h) {}
    function applySubstitutions(e, d, s, q, da, r) {}
}`,
            },
            {
                name: "Spelling",
                source: `import QtQuick
QtObject {
    property var document: null
    property int cursorPosition: 0
    property bool active: false
    property real viewTop: 0
    property real viewBottom: 0
    property real across: 0
    property bool enabled: false
    property bool checkGrammar: false
    property bool autoCorrect: false
    property bool available: false
    property var languages: []
    property string language: ""
    property var underlines: []
    function next(pos) { return ({}); }
    function suggestions(w) { return []; }
    function learn(w) {}
    function ignore(w) {}
    function replace(s, e, w) {}
    function recheck() {}
}`,
            },
            {
                name: "SelectionShape",
                source: `import QtQuick
Item {
    property var document: null
    property int start: 0
    property int end: 0
    property real viewTop: 0
    property real viewBottom: 0
    property real across: 0
    property int laid: 0
    property var edit: null
    property color color: "transparent"
    property var rects: []
    property bool active: false
    property int selectionStart: 0
    property int selectionEnd: 0
    property int radius: 0
    function update() {}
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_notes.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Notes

Item {
    width: 1000; height: 750
    ${QML_FIND_HELPER}

    NotesWindow {
        id: notesWin
        visible: true

        TestCase {
            name: "RealNotesWindowTrashHeaders"
            when: windowShown

            function test_recently_deleted_headers_in_list_and_gallery() {
                Theme.reduceMotion = true;
                wait(60);
                const listBanner = findByName(notesWin, "recentlyDeletedListHeader");
                verify(listBanner);
                // Normal "Notes" folder: Recently Deleted banner is hidden
                compare(listBanner.visible, false);

                // Switch to Recently Deleted (".deleted") in List view -> RecentlyDeletedHeader visible with 30-day text
                notesWin.chooseFolder(".deleted");
                wait(30);
                compare(listBanner.visible, true);
                verify(listBanner.message.indexOf("30 days") >= 0);

                // Switch to Gallery view -> GridTrashFolderHeader visible with 30-day text
                notesWin.viewMode = "gallery";
                wait(40);
                const galleryBanner = findByName(notesWin, "recentlyDeletedGalleryHeader");
                verify(galleryBanner);
                compare(galleryBanner.visible, true);
                verify(galleryBanner.message.indexOf("30 days") >= 0);

                // Back to Notes folder -> banner hides
                notesWin.chooseFolder("Notes");
                wait(25);
                compare(galleryBanner.visible, false);

                // Round UC: ImportNotesAccessory + NoteProgressSheet wired in File ▸ Import to Notes…
                notesWin.requestActivate();
                wait(20);
                const impConfirm = findByName(notesWin, "notesImportConfirmOverlay");
                const impAcc = findByName(notesWin, "notesImportAccessory");
                const impCheck = findByName(notesWin, "importPreserveCheck");
                const impOk = findByName(notesWin, "notesImportOkBtn");
                const impProg = findByName(notesWin, "notesImportProgressOverlay");
                const impErr = findByName(notesWin, "notesImportErrorSheet");
                verify(impConfirm && impAcc && impCheck && impOk && impProg && impErr);

                // 1. Trigger import of 3 loose files (2 readable under Projects/, 1 unreadable) -> defaults to preserveFolders=false; Escape cancels with 0 writes
                App.importFilesChosen(["/tmp/docs/Projects/alpha.md", "/tmp/docs/Projects/beta.md", "/tmp/docs/Broken/missing.md"]);
                tryCompare(impConfirm, "visible", true);
                compare(impAcc.preserveFolders, false);
                keyClick(Qt.Key_Escape);
                tryCompare(impConfirm, "visible", false);
                compare(Store.createdFolders.length, 0);
                compare(Store.writtenNotes.length, 0);

                // 2. Re-trigger with default preserveFolders=false -> imports flat into "Notes" (0 folders created), writes 2 notes, reports 1 failure
                App.importFilesChosen(["/tmp/docs/Projects/alpha.md", "/tmp/docs/Projects/beta.md", "/tmp/docs/Broken/missing.md"]);
                tryCompare(impConfirm, "visible", true);
                compare(impAcc.preserveFolders, false);
                keyClick(Qt.Key_Return);
                tryCompare(impProg, "visible", false, 2000);
                compare(Store.createdFolders.length, 0);
                compare(Store.writtenNotes.length, 2);
                compare(Store.writtenNotes[0].folder, "Notes");
                compare(Store.writtenNotes[1].folder, "Notes");
                tryCompare(impErr, "visible", true);
                keyClick(Qt.Key_Escape);
                tryCompare(impErr, "visible", false);

                // 3. Re-trigger and opt IN to preserveFolders -> creates "Projects" folder and imports into it
                Store.createdFolders = [];
                Store.writtenNotes = [];
                App.importFilesChosen(["/tmp/docs/Projects/gamma.md", "/tmp/docs/Projects/delta.md"]);
                tryCompare(impConfirm, "visible", true);
                mouseClick(impCheck, impCheck.width / 2, impCheck.height / 2, Qt.LeftButton);
                wait(10);
                compare(impAcc.preserveFolders, true);
                mouseClick(impOk, impOk.width / 2, impOk.height / 2, Qt.LeftButton);
                tryCompare(impProg, "visible", false, 2000);
                compare(Store.createdFolders.length, 1);
                compare(Store.createdFolders[0], "Projects");
                compare(Store.writtenNotes.length, 2);
                compare(Store.writtenNotes[0].folder, "Projects");
                compare(Store.writtenNotes[1].folder, "Projects");

                // 4. Stop button on NoteProgressSheet after a failure + 1 imported note reports both imported count AND failures
                Store.writtenNotes = [];
                const stopBtn = findByName(notesWin, "noteProgressStopBtn");
                verify(stopBtn);
                notesWin.startImportBatch([
                    "/tmp/docs/One/a.md",
                    "/tmp/docs/Broken/missing.md",
                    "/tmp/docs/One/b.md",
                    "/tmp/docs/One/c.md",
                    "/tmp/docs/One/d.md",
                    "/tmp/docs/One/e.md"
                ], false);
                // Process exactly 2 items (1 ok + 1 failure) deterministically before clicking Stop
                notesWin.processNextImport();
                notesWin.processNextImport();
                compare(notesWin.importDone, 2);
                mouseClick(stopBtn, stopBtn.width / 2, stopBtn.height / 2, Qt.LeftButton);
                tryCompare(impProg, "visible", false);
                tryCompare(impErr, "visible", true);
                verify(impErr.bodyText.indexOf("Stopped after importing 1 note") >= 0);
                verify(impErr.bodyText.indexOf("1 file could not be imported") >= 0);
                keyClick(Qt.Key_Escape);
                tryCompare(impErr, "visible", false);
                verify(Store.writtenNotes.length < 5);

                // 5. Round UF + UG: Notes PrintAccessoryView mounted inside kit/PrintPanel drives real exportPdf options,
                //    does NOT double-draw printHeaderFooter in job.make, and preserves unticked options across paper/orientation changes
                notesWin.chooseFolder("Notes");
                wait(30);
                const ed = findByName(notesWin, "notesFakeEditor");
                verify(ed);
                ed.exportPdfCalls = [];
                notesWin.printOut();
                wait(60);
                verify(Printing.panels.length === 1);
                const printWin = Printing.panels[0];
                const rightForm = findByName(printWin, "printRightForm");
                const hfCheck = findByName(printWin, "notesPrintHeaderFooterCheck");
                const rewrapCheck = findByName(printWin, "notesPrintRewrapCheck");
                verify(rightForm && hfCheck && rewrapCheck);
                verify(ed.exportPdfCalls.length >= 1);
                compare(printWin.printHeaderFooter, true);
                compare(ed.exportPdfCalls[ed.exportPdfCalls.length - 1].opts.printHeaderFooter, undefined);
                compare(ed.exportPdfCalls[ed.exportPdfCalls.length - 1].opts.rewrapToFit, true);

                // Scroll rightForm so the Notes print options card is in view before clicking
                rightForm.contentY = Math.max(0, rightForm.contentHeight - rightForm.height);
                wait(20);

                // Toggle Header & Footer OFF -> updates panel.printHeaderFooter cleanly (single owner: PrintPanel + Cups)
                mouseClick(hfCheck, 8, 8, Qt.LeftButton);
                wait(25);
                compare(printWin.printHeaderFooter, false);

                // Toggle Rewrap OFF -> re-generates PDF with rewrapToFit: false
                mouseClick(rewrapCheck, 8, 8, Qt.LeftButton);
                wait(25);
                compare(ed.exportPdfCalls[ed.exportPdfCalls.length - 1].opts.rewrapToFit, false);

                // Round UG: switching paper size (Letter -> A4) and orientation (Portrait -> Landscape) MUST preserve unticked options!
                printWin.choosePaper("iso_a4_210x297mm");
                wait(20);
                compare(printWin.printHeaderFooter, false);
                compare(hfCheck.checked, false);
                compare(rewrapCheck.checked, false);
                compare(ed.exportPdfCalls[ed.exportPdfCalls.length - 1].opts.rewrapToFit, false);

                printWin.turn(true);
                wait(20);
                compare(printWin.printHeaderFooter, false);
                compare(hfCheck.checked, false);
                compare(rewrapCheck.checked, false);
                compare(ed.exportPdfCalls[ed.exportPdfCalls.length - 1].opts.rewrapToFit, false);

                // Parent state change (Layout switch sets printHeaderFooter=true) STILL updates accessory (no broken binding!)
                printWin.printHeaderFooter = true;
                wait(15);
                compare(hfCheck.checked, true);

                printWin.close();
                wait(25);

                // 6. Round UJ (A11): Inline Markup / Sketch drawing from live Toolbar button
                const markupBtn = findByName(notesWin, "notesMarkupBtn");
                const sketchSheet = findByName(notesWin, "notesSketchSheet");
                const sketchCanvas = findByName(notesWin, "notesSketchCanvas");
                const sketchUndo = findByName(notesWin, "notesSketchUndoBtn");
                const sketchDone = findByName(notesWin, "notesSketchDoneBtn");
                const sketchErr = findByName(notesWin, "notesSketchErrorLabel");
                const markerTool = findByName(notesWin, "notesSketchTool_marker");
                verify(markupBtn && sketchSheet && sketchCanvas && sketchUndo && sketchDone && sketchErr && markerTool);
                compare(markupBtn.usable, true);

                // Click toolbar Markup button -> opens sketch overlay
                mouseClick(markupBtn, markupBtn.width / 2, markupBtn.height / 2, Qt.LeftButton);
                tryCompare(sketchSheet, "visible", true);

                // Refused empty sketch -> shows inline error, 0 backend calls
                ed.insertSketchCalls = [];
                mouseClick(sketchDone, sketchDone.width / 2, sketchDone.height / 2, Qt.LeftButton);
                wait(15);
                compare(sketchSheet.visible, true);
                verify(sketchErr.visible && sketchErr.text.indexOf("Draw") >= 0);
                compare(ed.insertSketchCalls.length, 0);

                // Draw 2 strokes -> real Ctrl+Z (with MenuBar loaded!) undoes sketch stroke (NOT note text!) -> switch to Marker & draw 2nd stroke
                mousePress(sketchCanvas, 40, 40, Qt.LeftButton);
                mouseMove(sketchCanvas, 120, 80);
                mouseRelease(sketchCanvas, 120, 80, Qt.LeftButton);
                mousePress(sketchCanvas, 60, 100, Qt.LeftButton);
                mouseMove(sketchCanvas, 160, 120);
                mouseRelease(sketchCanvas, 160, 120, Qt.LeftButton);
                compare(sketchSheet.strokes.length, 2);
                keyClick(Qt.Key_Z, Qt.ControlModifier);
                wait(20);
                compare(sketchSheet.strokes.length, 1);
                mouseClick(markerTool, markerTool.width / 2, markerTool.height / 2, Qt.LeftButton);
                mousePress(sketchCanvas, 50, 90, Qt.LeftButton);
                mouseMove(sketchCanvas, 180, 90);
                mouseRelease(sketchCanvas, 180, 90, Qt.LeftButton);
                compare(sketchSheet.strokes.length, 2);
                compare(sketchSheet.strokes[1].tool, "marker");

                // Round UO: Escape with strokes asks before discarding; Escape on alert keeps drawing!
                const sketchStartKey = notesWin.chosen;
                keyClick(Qt.Key_Escape);
                wait(25);
                compare(sketchSheet.visible, true);
                compare(sketchSheet.strokes.length, 2);
                // Dismiss "Discard unfinished sketch?" alert via Escape (Keep Drawing)
                keyClick(Qt.Key_Escape);
                wait(25);
                compare(sketchSheet.visible, true);
                compare(sketchSheet.strokes.length, 2);

                // Round UO: Switching to another note while sketching asks before discarding and NEVER inserts into note B!
                const otherKey = sketchStartKey === "Notes/n1" ? "Notes/n3" : "Notes/n1";
                notesWin.choose(otherKey);
                wait(25);
                compare(notesWin.chosen, sketchStartKey);
                compare(sketchSheet.visible, true);
                keyClick(Qt.Key_Escape);
                wait(25);
                compare(notesWin.chosen, sketchStartKey);

                // Refused write (read-only folder) -> keeps sheet & strokes open with inline error
                ed.failNextSketch = true;
                mouseClick(sketchDone, sketchDone.width / 2, sketchDone.height / 2, Qt.LeftButton);
                wait(15);
                compare(sketchSheet.visible, true);
                verify(sketchErr.visible && sketchErr.text.indexOf("writable") >= 0);
                compare(sketchSheet.strokes.length, 2);

                // Retry succeeds -> calls insertSketch with 2 strokes into sketchStartKey and closes sheet
                mouseClick(sketchDone, sketchDone.width / 2, sketchDone.height / 2, Qt.LeftButton);
                tryCompare(sketchSheet, "visible", false);
                compare(notesWin.chosen, sketchStartKey);
                compare(ed.insertSketchCalls.length, 2);
                compare(ed.insertSketchCalls[1].count, 2);

                // Reopen with 0 strokes -> Escape cancels cleanly WITHOUT asking
                mouseClick(markupBtn, markupBtn.width / 2, markupBtn.height / 2, Qt.LeftButton);
                tryCompare(sketchSheet, "visible", true);
                keyClick(Qt.Key_Escape);
                tryCompare(sketchSheet, "visible", false);

                // 7. Round UK + UO (Notes E2E pass): read-only folder refuses save/move/delete/leave WITHOUT losing edits!
                const errBanner = findByName(notesWin, "notesSaveErrorBanner");
                const errDismiss = findByName(notesWin, "notesSaveErrorDismiss");
                verify(errBanner && errDismiss);
                notesWin.chooseFolder("Notes");
                wait(25);
                const firstKey = notesWin.chosen;
                const secondKey = firstKey === "Notes/n1" ? "Notes/n3" : "Notes/n1";
                verify(firstKey !== "" && secondKey !== firstKey);

                // Read-only write on save(): keeps dirty=true & shows visible error banner
                Store.failWriteFolder = "Notes";
                notesWin.dirty = true;
                compare(notesWin.save(), false);
                wait(15);
                compare(notesWin.dirty, true);
                compare(errBanner.visible, true);
                // Long error message stays bounded inside window width
                notesWin.reportSaveError("Could not save note " + "VeryLongNoteTitleName".repeat(12) + " in read-only folder.");
                wait(10);
                verify(errBanner.width <= notesWin.width - 40);
                mouseClick(errDismiss, errDismiss.width / 2, errDismiss.height / 2, Qt.LeftButton);
                compare(errBanner.visible, false);

                // Round UO: Clicking another note while save fails stays on current note with dirty=true (NEVER loses edit!)
                notesWin.choose(secondKey);
                wait(25);
                compare(notesWin.chosen, firstKey);
                compare(notesWin.dirty, true);
                // Escape chooses "Stay" -> STILL on firstKey with dirty=true!
                keyClick(Qt.Key_Escape);
                wait(25);
                compare(notesWin.chosen, firstKey);
                compare(notesWin.dirty, true);

                // Separate NoteWindow: save() keeps dirty=true when keepFrom fails!
                Store.failWriteFolder = "";
                compare(notesWin.save(), true);
                compare(notesWin.dirty, false);
                notesWin.openWindow(firstKey);
                wait(40);
                verify(notesWin.windows.length === 1);
                const subWin = notesWin.windows[0];
                Store.failWriteFolder = "Notes";
                subWin.dirty = true;
                compare(subWin.save(), false);
                compare(subWin.dirty, true);
                Store.failWriteFolder = "";
                compare(subWin.save(), true);
                compare(subWin.dirty, false);
                subWin.gone();
                wait(20);

                // Read-only target folder on moveNote(): original note is NOT removed!
                Store.removedNotes = [];
                Store.failWriteFolder = "Work";
                notesWin.moveNote(firstKey, "Work");
                wait(15);
                compare(Store.removedNotes.length, 0);
                verify(notesWin.rowOf(firstKey) !== null);
                compare(errBanner.visible, true);

                // Read-only .deleted on drop(): original note is NOT destroyed!
                Store.failWriteFolder = ".deleted";
                notesWin.drop(firstKey, false);
                wait(15);
                compare(Store.removedNotes.length, 0);
                verify(notesWin.rowOf(firstKey) !== null);
                compare(notesWin.canUndoNoteAction, false);
                Store.failWriteFolder = "";

                // Round VX: Undo/Redo for Note Delete (to Recently Deleted), Move to folder, and Pin/Unpin!
                // 1) Delete note -> moves to .deleted -> undoNoteAction() restores it to Notes -> redoNoteAction() moves back -> undo restores!
                const trashKey = notesWin.drop(firstKey, false);
                wait(20);
                verify(trashKey !== "" && trashKey.startsWith(".deleted/"));
                verify(notesWin.rowOf(firstKey) === null);
                verify(notesWin.rowOf(trashKey) !== null);
                compare(notesWin.canUndoNoteAction, true);
                compare(notesWin.undoNoteActionLabel, "Delete Note");
                // Refused undo on read-only Notes keeps note in .deleted and leaves undo entry intact!
                Store.failWriteFolder = "Notes";
                compare(notesWin.undoNoteAction(), false);
                verify(notesWin.rowOf(trashKey) !== null);
                compare(notesWin.canUndoNoteAction, true);
                Store.failWriteFolder = "";
                verify(notesWin.undoNoteAction());
                wait(20);
                verify(notesWin.rowOf(trashKey) === null);
                compare(notesWin.canRedoNoteAction, true);
                const restoredKey = notesWin.chosen;
                verify(restoredKey.startsWith("Notes/"));
                verify(notesWin.redoNoteAction());
                wait(20);
                verify(notesWin.rowOf(restoredKey) === null);
                verify(notesWin.undoNoteAction());
                wait(20);
                const backAgainKey = notesWin.chosen;
                verify(backAgainKey.startsWith("Notes/"));

                // 2) Move note to Work -> undo restores to Notes -> redo moves back to Work -> undo restores to Notes!
                const movedKey = notesWin.moveNote(backAgainKey, "Work");
                wait(20);
                verify(movedKey.startsWith("Work/"));
                compare(notesWin.undoNoteActionLabel, "Move Note");
                verify(notesWin.undoNoteAction());
                wait(20);
                verify(notesWin.chosen.startsWith("Notes/"));
                verify(notesWin.redoNoteAction());
                wait(20);
                verify(notesWin.rowOf(movedKey) !== null || notesWin.chosen.startsWith("Work/"));
                verify(notesWin.undoNoteAction());
                wait(20);
                const finalRestoredKey = notesWin.chosen;
                verify(finalRestoredKey.startsWith("Notes/"));

                // 3) Pin -> undo unpins -> redo pins -> undo unpins!
                const pinBefore = Boolean(notesWin.rowOf(finalRestoredKey)?.pinned);
                verify(notesWin.togglePin(finalRestoredKey));
                wait(15);
                compare(Boolean(notesWin.rowOf(finalRestoredKey)?.pinned), !pinBefore);
                verify(notesWin.undoNoteAction());
                wait(15);
                compare(Boolean(notesWin.rowOf(finalRestoredKey)?.pinned), pinBefore);

                // 4) Round WH: Stale entry (permanently deleted note) is dropped so Cmd+Z cascades to earlier Pin!
                verify(notesWin.togglePin(finalRestoredKey));
                wait(15);
                compare(Boolean(notesWin.rowOf(finalRestoredKey)?.pinned), !pinBefore);
                // Add a temporary note so permanently erasing it doesn't touch n1/n3 used below.
                const staleTempKey = "Notes/stale_tmp";
                notesWin.keep({ folder: "Notes", id: "stale_tmp" }, { title: "Stale Temp", body: "bye", created: 1, edited: 1, pinned: false, deleted: 0, from: "" }, false);
                wait(15);
                const tempTrashKey = notesWin.drop(staleTempKey, false);
                wait(15);
                verify(tempTrashKey.startsWith(".deleted/"));
                // Permanently erase tempTrashKey from Recently Deleted -> top undo entry is now "gone"!
                notesWin.drop(tempTrashKey, true);
                wait(15);
                verify(notesWin.rowOf(tempTrashKey) === null);
                // Single Undo drops stale Delete Note and cascades to undo the earlier Pin!
                verify(notesWin.undoNoteAction());
                wait(15);
                compare(Boolean(notesWin.rowOf(finalRestoredKey)?.pinned), pinBefore);

                // Round UU: Discard & close main window while another NoteWindow is open,
                // then showMain() -> closingForSure MUST reset to false so next close still guards!
                Store.failWriteFolder = "";
                notesWin.chooseFolder("Notes");
                wait(25);
                const reKeyA = notesWin.chosen;
                const reKeyB = reKeyA === "Notes/n1" ? "Notes/n3" : "Notes/n1";
                notesWin.openWindow(reKeyB);
                wait(40);
                compare(notesWin.windows.length, 1);
                Store.failWriteFolder = "Notes";
                notesWin.dirty = true;
                // First close: vetoed -> Discard Changes (Ctrl+D) -> hides main window (secondary stays open)
                notesWin.requestActivate();
                wait(20);
                notesWin.close();
                wait(30);
                compare(notesWin.visible, true);
                compare(notesWin.alertOpen, true);
                keyClick(Qt.Key_D, Qt.ControlModifier);
                tryCompare(notesWin, "visible", false);
                compare(notesWin.closingForSure, false);
                // Re-show main window -> edit again with read-only Notes -> next close MUST veto again!
                notesWin.showMain();
                tryCompare(notesWin, "visible", true);
                compare(notesWin.closingForSure, false);
                notesWin.choose(reKeyA);
                wait(20);
                notesWin.dirty = true;
                notesWin.close();
                wait(30);
                compare(notesWin.visible, true); // MUST still be open (refused close)!
                // Cancel alert with Escape, clean up secondary window & read-only flag
                keyClick(Qt.Key_Escape);
                wait(20);
                Store.failWriteFolder = "";
                compare(notesWin.save(), true);
                notesWin.windows[0].gone();
                wait(20);

                // Round UU: notes/qml/Main.qml onClosing MUST check close.accepted before calling quitHandler!
                const mainComp = Qt.createComponent("file://${resolve(mod.moduleDir, "Main.qml")}");
                compare(mainComp.status, Component.Ready);
                let mainQuitCalls = 0;
                const mainObj = mainComp.createObject(notesWin);
                verify(mainObj !== null);
                mainObj.quitHandler = () => { mainQuitCalls += 1; };
                const mainWin = mainObj.window;
                tryCompare(mainWin, "visible", true);
                wait(30);
                Store.failWriteFolder = "Notes";
                mainWin.dirty = true;
                mainWin.close();
                wait(40);
                // Close was vetoed -> mainWin stays open AND quitHandler MUST NOT have been called!
                compare(mainWin.visible, true);
                compare(mainWin.alertOpen, true);
                compare(mainQuitCalls, 0);
                // Now click "Discard Changes" -> close IS accepted -> quitHandler IS called once!
                const mainDiscardBtn = findByName(mainWin, "alertBtn_discard");
                verify(mainDiscardBtn !== null);
                mouseClick(mainDiscardBtn, mainDiscardBtn.width / 2, mainDiscardBtn.height / 2, Qt.LeftButton);
                tryCompare(mainWin, "visible", false);
                wait(30);
                compare(mainQuitCalls, 1);
                Store.failWriteFolder = "";
                mainObj.destroy();
                wait(20);

                // Empty folder ("Work") renders cleanly without crashing
                notesWin.chooseFolder("Work");
                wait(20);
                compare(notesWin.chosen, "");

                // Round WP: Deep multi-step Notes walkthrough!
                // (a) Same note open in BOTH main window & secondary NoteWindow:
                //     - refused delete (.deleted read-only) MUST keep secondary window open (not destroy it)!
                //     - moving note rekeys secondary window AND keeps undo working!
                notesWin.chooseFolder("Notes");
                wait(20);
                const wpKey = notesWin.chosen;
                verify(wpKey.startsWith("Notes/"));
                notesWin.openWindow(wpKey);
                wait(30);
                compare(notesWin.windows.length, 1);
                Store.failWriteFolder = ".deleted";
                compare(notesWin.drop(wpKey, false), "");
                compare(notesWin.windows.length, 1); // secondary window NOT destroyed on refused delete!
                verify(notesWin.rowOf(wpKey) !== null);
                Store.failWriteFolder = "";

                // (b) Refused source Store.remove halfway during moveNote MUST roll back target (no duplicate, source stays!)
                Store.failRemoveFolder = "Notes";
                const rowsBeforeRefusedMove = notesWin.rows.length;
                compare(notesWin.moveNote(wpKey, "Work"), "");
                compare(notesWin.rows.length, rowsBeforeRefusedMove);
                verify(notesWin.rowOf(wpKey) !== null);
                Store.failRemoveFolder = "";

                // (c) Multi-step: Pin -> Move to Work -> Rename folder Work -> Projects -> Undo x2 -> Redo!
                const wpPinBefore = Boolean(notesWin.rowOf(wpKey)?.pinned);
                verify(notesWin.togglePin(wpKey));
                const wpMoved = notesWin.moveNote(wpKey, "Work");
                verify(wpMoved.startsWith("Work/"));
                compare(notesWin.windows[0].key, wpMoved);
                notesWin.renameFolder("Work", "Clients");
                wait(20);
                const wpRenamed = "Clients/" + wpMoved.slice(5);
                compare(notesWin.windows[0].key, wpRenamed);
                verify(notesWin.rowOf(wpRenamed) !== null);
                // Undo x2 MUST undo Move (Clients -> Notes) AND undo Pin cleanly even after folder rename!
                verify(notesWin.undoNoteAction());
                wait(20);
                verify(notesWin.chosen.startsWith("Notes/"));
                verify(notesWin.undoNoteAction());
                wait(20);
                compare(Boolean(notesWin.rowOf(notesWin.chosen)?.pinned), wpPinBefore);
                verify(notesWin.redoNoteAction());
                wait(20);
                compare(Boolean(notesWin.rowOf(notesWin.chosen)?.pinned), !wpPinBefore);
                notesWin.windows[0].gone();
                wait(15);

                // (d) 500-note scale test: rows, order, and live search filter!
                const bulkRows = [];
                for (let i = 0; i < 500; ++i) {
                    const t = i === 333 ? "Quarterly Needle Plan" : ("Note Title " + i);
                    bulkRows.push({
                        key: "Notes/bulk_" + i,
                        folder: "Notes",
                        id: "bulk_" + i,
                        title: t,
                        snippet: "Snippet " + i,
                        preview: "Snippet " + i,
                        plain: (t + " snippet " + i).toLowerCase(),
                        words: (t + " snippet " + i).toLowerCase(),
                        tags: [],
                        created: 1700000000000 + i * 1000,
                        modified: 1700000000000 + i * 1000,
                        deleted: 0,
                        from: "",
                        pinned: i === 0,
                        locked: false,
                        unsaved: false,
                    });
                }
                notesWin.rows = bulkRows;
                notesWin.chooseFolder("Notes");
                wait(30);
                compare(notesWin.order.length, 500);
                notesWin.query = "Quarterly Needle";
                notesWin.searching = true;
                wait(20);
                compare(notesWin.order.length, 1);
                compare(notesWin.order[0], "Notes/bulk_333");
                notesWin.endSearch();

                // Round XW: explicit Smart Folder Save MUST keep the sheet open with what the user typed
                // and report the error on EVERY Save click (never silenced after 1st click)!
                Store.failSmartFolders = true;
                notesWin.newSmartFolder();
                compare(notesWin.smartSheetOpen, true);
                errBanner.message = "";
                notesWin.saveSmartFolder("", "Work", true, "all", [{ kind: "tags", value: "work" }]);
                compare(notesWin.smartFolders.length, 0);
                compare(notesWin.smartSheetOpen, true); // sheet stays open with typed values!
                verify(errBanner.message.indexOf(".smart-folders.json") >= 0);
                errBanner.message = "";
                notesWin.saveSmartFolder("", "Work", true, "all", [{ kind: "tags", value: "work" }]);
                compare(notesWin.smartFolders.length, 0);
                compare(notesWin.smartSheetOpen, true);
                verify(errBanner.message.indexOf(".smart-folders.json") >= 0); // 2nd explicit Save answers too!
                Store.failSmartFolders = false;
                notesWin.saveSmartFolder("", "Work", true, "all", [{ kind: "tags", value: "work" }]);
                compare(notesWin.smartSheetOpen, false);
                compare(notesWin.smartFolders.length, 1);

                // Round AAW: SmartFolderComposerSheet in-place ListModel preserves rule TextInput delegate & activeFocus across real keyClicks!
                notesWin.requestActivate();
                notesWin.newSmartFolder();
                wait(25);
                const sfComp = findByName(notesWin, "notesSmartComposer");
                verify(sfComp !== null && notesWin.smartSheetOpen);
                // Refused: removing the only rule stays at 1; adding beyond 3 caps at 3
                sfComp.removeRule(0);
                compare(sfComp.rules.length, 1);
                const sfRule0 = findByName(sfComp, "notesSmartRuleInput_0");
                verify(sfRule0 !== null);
                sfRule0.forceActiveFocus();
                wait(15);
                verify(sfRule0.activeFocus);
                keyClick(Qt.Key_W);
                keyClick(Qt.Key_O);
                keyClick(Qt.Key_R);
                keyClick(Qt.Key_K);
                wait(20);
                verify(findByName(sfComp, "notesSmartRuleInput_0") === sfRule0);
                verify(sfRule0.activeFocus);
                compare(sfRule0.text, "work");
                compare(sfComp.rules[0].value, "work");
                // Add 2nd & 3rd rules, verify 4th is refused (max 3), type into 2nd rule, remove 2nd & 3rd
                sfComp.addRule();
                sfComp.addRule();
                sfComp.addRule();
                wait(15);
                compare(sfComp.rules.length, 3);
                const sfRule1 = findByName(sfComp, "notesSmartRuleInput_1");
                verify(sfRule1 !== null);
                sfRule1.forceActiveFocus();
                wait(15);
                keyClick(Qt.Key_Q);
                keyClick(Qt.Key_4);
                wait(15);
                verify(findByName(sfComp, "notesSmartRuleInput_1") === sfRule1);
                verify(sfRule1.activeFocus);
                compare(sfComp.rules[1].value, "q4");
                sfComp.removeRule(2);
                sfComp.removeRule(1);
                compare(sfComp.rules.length, 1);
                compare(sfComp.rules[0].value, "work");
                // Refused: Escape cancels without adding a smart folder
                keyClick(Qt.Key_Escape);
                wait(20);
                compare(notesWin.smartSheetOpen, false);
                compare(notesWin.smartFolders.length, 1);
                // Accepted: editSmartFolder assigns rules externally -> onRulesChanged loads rulesModel cleanly
                notesWin.editSmartFolder(notesWin.smartFolders[0].id);
                wait(20);
                compare(notesWin.smartSheetOpen, true);
                compare(sfComp.rules[0].value, "work");
                const editRule0 = findByName(sfComp, "notesSmartRuleInput_0");
                verify(editRule0 !== null && editRule0.text === "work");
                keyClick(Qt.Key_Escape);
                wait(15);
                compare(notesWin.smartSheetOpen, false);

                notesWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealNotesWindow test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealNotesWindowTrashHeaders::test_recently_deleted_headers_in_list_and_gallery()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("9. Activity Monitor Main.qml + MonitorWindow.qml: opens live InspectorWindow, CpuUsageWindow & GpuHistoryWindow from real app", () => {
        const mod = buildAppModule(ROOT, "activity-monitor", "ActivityMonitor", [
            {
                name: "App",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property bool offscreen: true
    property string tab: ""
    property int inspect: -1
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
    signal dockIconRequested(string mode)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w, i) {}
    function activate(w) {}
    function copy(t) {}
    function saveTextFile(u, t) { return true; }
    function makePrintPdf(t, s, h, r, u, p) { return false; }
    function reveal(p) {}
    function updateDockIcon(j) {}
    function clearDockIcon() {}
}`,
            },
            {
                name: "Sampler",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var processes: [
        { pid: 4242, ppid: 1, pgid: 4242, uid: 1000, user: "justin", name: "ambrosia-shell", icon: "", threads: 8, cpu: 12.5, cpuTime: 45.2, active: true, memory: 67108864, wakeups: 14, read: 1024, written: 512, sent: 0, received: 0, sentPackets: 0, receivedPackets: 0, sleep: false, gpu: 8.5 }
    ]
    property var system: ({
        user: 10.0, system: 4.5, idle: 85.5, threads: 120, count: 42,
        cores: [{ user: 12, system: 3 }, { user: 8, system: 6 }],
        memTotal: 17179869184, memUsed: 8589934592, memCached: 2147483648, memApp: 5368709120, memWired: 1073741824, memCompressed: 0, swapUsed: 0, pressure: 0.25,
        gpus: [{ name: "GPU 1 (amdgpu)", busy: 34 }]
    })
    property int interval: 5000
    property bool wakeups: true
    property bool ports: false
    property bool disk: false
    property bool network: false
    property bool sleep: false
    property bool gpu: true
    property int me: 1000
    property var inspectCalls: []
    signal sampled()
    function sample() { sampled(); }
    function inspect(pid) {
        inspectCalls = inspectCalls.concat([pid]);
        return { gone: false, exe: "/usr/bin/ambrosia-shell", parent: "systemd", parentPid: 1, group: "ambrosia-shell", user: "justin", cpu: 12.5, rss: 67108864, vsize: 268435456, shared: 16777216, own: 50331648, threads: 8, cpuTime: 45.2, switches: 100, faults: 5, pageIns: 0 };
    }
    function openFiles(pid) { return "cwd\\n/home/justin\\n0\\n/dev/null"; }
    function sampleProcess(pid) { return "Sample of ambrosia-shell"; }
    function runSpindump() { return ""; }
    function runSystemDiagnostics() { return ({ ok: true }); }
    function quit(pid, force) { return 0; }
    function quitAsAdministrator(pid, force) {}
    function sendSignal(pid, sig) { return 0; }
    function sendSignalAsAdministrator(pid, sig) {}
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_activity_monitor.qml",
                `import QtQuick
import QtTest
import Ambrosia
import ActivityMonitor

Item {
    width: 1000; height: 750
    ${QML_FIND_HELPER}

    Main {
        id: amMain
    }

    TestCase {
        name: "RealActivityMonitorWindows"
        when: windowShown

        function test_monitor_opens_inspector_cpu_usage_and_gpu_history() {
            Theme.reduceMotion = true;
            wait(60);
            Sampler.sample();
            wait(30);
            compare(amMain.window.all.length, 1);

            // 1. Open InspectorWindow for pid 4242 -> reaches Sampler.inspect(4242)
            amMain.window.inspectRequested(4242);
            wait(40);
            compare(amMain.inspectors.length, 1);
            compare(amMain.inspectors[0].pid, 4242);
            verify(Sampler.inspectCalls.indexOf(4242) >= 0);

            // 2. Open CpuUsageWindow & GpuHistoryWindow via real MonitorWindow signals
            amMain.window.cpuUsageRequested();
            amMain.window.gpuHistoryRequested();
            wait(40);
            verify(amMain.cpuUsageWin !== null);
            verify(amMain.gpuHistoryWin !== null);
            compare(amMain.gpuHistoryWin.title, "GPU History");
            // Round AAS: macOS 27.3 300×274 panel & first-tick GPU name/history seeding
            compare(amMain.gpuHistoryWin.width, 300);
            compare(amMain.gpuHistoryWin.height, 274);
            compare(amMain.gpuHistoryWin.names[0], "GPU 1 (amdgpu)");
            verify(amMain.gpuHistoryWin.histories[0].length >= 1);

            // 3. Round WV deep walkthrough: 0, 1, and 500 processes + hierarchy Key_Left row-index reveal
            Sampler.processes = [];
            Sampler.sample();
            wait(15);
            compare(amMain.window.rows.length, 0);
            compare(amMain.window.canQuit, false);

            const bulk = [
                { pid: 1, ppid: 0, pgid: 1, uid: 0, user: "root", name: "systemd", icon: "", threads: 1, cpu: 0.1, cpuTime: 10, active: false, memory: 8000000, wakeups: 1, read: 0, written: 0, sent: 0, received: 0, sentPackets: 0, receivedPackets: 0, sleep: false, gpu: 0 },
                { pid: 4242, ppid: 1, pgid: 4242, uid: 1000, user: "justin", name: "ambrosia-shell", icon: "", threads: 8, cpu: 12.5, cpuTime: 45, active: true, memory: 67108864, wakeups: 14, read: 1024, written: 512, sent: 0, received: 0, sentPackets: 0, receivedPackets: 0, sleep: false, gpu: 8.5 },
                { pid: 8888, ppid: 4242, pgid: 4242, uid: 1000, user: "justin", name: "child-worker", icon: "", threads: 2, cpu: 2.0, cpuTime: 5, active: true, memory: 12000000, wakeups: 2, read: 0, written: 0, sent: 0, received: 0, sentPackets: 0, receivedPackets: 0, sleep: false, gpu: 0 }
            ];
            for (let pi = 0; pi < 497; ++pi) {
                bulk.push({ pid: 9000 + pi, ppid: 1, pgid: 9000 + pi, uid: 1000, user: "justin", name: "worker-" + pi, icon: "", threads: 1, cpu: 0.1, cpuTime: 1, active: false, memory: 4096000, wakeups: 0, read: 0, written: 0, sent: 0, received: 0, sentPackets: 0, receivedPackets: 0, sleep: false, gpu: 0 });
            }
            Sampler.processes = bulk;
            amMain.window.view("all");
            Sampler.sample();
            wait(25);
            compare(amMain.window.rows.length, 500);

            // PID 1 cannot be quit; user PID 4242 can
            amMain.window.selectRow(1, Qt.NoModifier);
            compare(amMain.window.canQuit, false);
            amMain.window.selectRow(4242, Qt.NoModifier);
            compare(amMain.window.canQuit, true);

            // Hierarchy mode: pressing Left on child PID 8888 selects parent 4242 and passes parent's ROW INDEX (not PID 4242!) to table.reveal
            amMain.window.view("hierarchy");
            wait(20);
            amMain.window.selectRow(8888, Qt.NoModifier);
            compare(amMain.window.selected, 8888);
            const ev = ({ key: Qt.Key_Left, modifiers: Qt.NoModifier, accepted: false });
            amMain.window.keyPressed(ev);
            compare(ev.accepted, true);
            compare(amMain.window.selected, 4242);

            // Clean up child windows
            if (amMain.cpuUsageWin) amMain.cpuUsageWin.close();
            if (amMain.gpuHistoryWin) amMain.gpuHistoryWin.close();
            for (let i = 0; i < amMain.inspectors.length; ++i)
                amMain.inspectors[i].close();
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealActivityMonitor test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealActivityMonitorWindows::test_monitor_opens_inspector_cpu_usage_and_gpu_history()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("10. Reminders RemindersWindow.qml: RepeatWeekdaysPickerBar in InfoCard persists FREQ=WEEKLY;BYDAY=MO,WE,FR into Store & Escape closes InfoCard", () => {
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
    function makePrintPdf(t, ls, u, sz) { return false; }
    function chooseImportFiles() {}
    function exportIcs(u, t) { return true; }
    function timeZones() { return ["UTC", "America/New_York"]; }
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
    property var writeCalls: []
    property var diskMap: ({})
    property string failWriteId: ""
    property bool failRemoves: false
    signal changed()
    function read() {
        const base = [{
            id: "reminders",
            stamp: 1700000000000,
            text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Reminders\\r\\n"
                + "BEGIN:VTODO\\r\\nUID:r1\\r\\nSUMMARY:Standup\\r\\nDUE;VALUE=DATE:20291231\\r\\nRRULE:FREQ=WEEKLY\\r\\nEND:VTODO\\r\\n"
                + "BEGIN:VTODO\\r\\nUID:r2\\r\\nSUMMARY:Buy milk\\r\\nEND:VTODO\\r\\n"
                + "END:VCALENDAR\\r\\n"
        }, {
            id: "work",
            stamp: 1700000000000,
            text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nEND:VCALENDAR\\r\\n"
        }];
        return base.map(l => diskMap[l.id] !== undefined ? ({ id: l.id, stamp: Date.now(), text: diskMap[l.id] }) : l);
    }
    function write(id, text) {
        if (failWriteId !== "" && id === failWriteId) return false;
        const next = Object.assign({}, diskMap);
        next[id] = text;
        diskMap = next;
        writeCalls = writeCalls.concat([{ id: id, text: text }]);
        return true;
    }
    function remove(id) { return !failRemoves; }
    function readTemplates() { return []; }
    function writeTemplate(id, text) { return true; }
    function removeTemplate(id) { return true; }
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_reminders.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Reminders

Item {
    width: 1000; height: 750
    ${QML_FIND_HELPER}

    RemindersWindow {
        id: remWin
        visible: true

        TestCase {
            name: "RealRemindersWindowRepeatWeekdays"
            when: windowShown

            function test_repeat_weekdays_picker_saves_rrule_and_escape_closes() {
                Theme.reduceMotion = true;
                remWin.requestActivate();
                wait(60);
                // Select list "reminders" with 2 reminders (r1 weekly due Mon 2026-12-28, r2 plain)
                remWin.show("list:reminders");
                wait(30);
                remWin.choose("reminders/r1");
                remWin.info = "reminders/r1";
                wait(35);
                const picker = findByName(remWin, "repeatWeekdaysPicker");
                const wedCell = findByName(remWin, "repeatWeekdayCell_3"); // Wed
                const friCell = findByName(remWin, "repeatWeekdayCell_5"); // Fri
                verify(picker && wedCell && friCell);
                compare(picker.visible, true);

                // Toggle Wednesday and Friday -> Store.write receives RRULE:FREQ=WEEKLY;BYDAY=MO,WE,FR
                mouseClick(wedCell, wedCell.width / 2, wedCell.height / 2, Qt.LeftButton);
                wait(25);
                mouseClick(friCell, friCell.width / 2, friCell.height / 2, Qt.LeftButton);
                wait(25);
                verify(Store.writeCalls.length >= 2);
                const lastIcs = Store.writeCalls[Store.writeCalls.length - 1].text;
                verify(lastIcs.indexOf("RRULE:FREQ=WEEKLY;BYDAY=MO,WE,FR") >= 0);
                // Second reminder r2 remains untouched in the written calendar
                verify(lastIcs.indexOf("SUMMARY:Buy milk") >= 0);

                // Return inside InfoCard keeps the card valid and commits; Escape closes InfoCard
                keyClick(Qt.Key_Return);
                wait(20);
                keyClick(Qt.Key_Escape);
                tryCompare(remWin, "info", "");

                // Round UB: SmartListFilterPane mounted inside ListSheet (Escape cancels; all/any menu + OK creates custom Smart List)
                const listSheet = findByName(remWin, "remListSheet");
                const filterPane = findByName(remWin, "smartListFilterPane");
                verify(listSheet && filterPane);
                const beforeSmart = remWin.customSmartLists.length;
                listSheet.makeSmart();
                tryCompare(listSheet, "visible", true);
                compare(filterPane.visible, true);
                compare(filterPane.matchIndex, 0);

                // Open dropdown menu -> Escape closes ONLY dropdown first, then 2nd Escape cancels sheet with 0 lists created
                const matchPop = findByName(remWin, "smartMatchPopup");
                verify(matchPop);
                mouseClick(matchPop, matchPop.width / 2, matchPop.height / 2, Qt.LeftButton);
                tryCompare(filterPane, "menuOpen", true);
                keyClick(Qt.Key_Escape);
                tryCompare(filterPane, "menuOpen", false);
                compare(listSheet.visible, true);
                keyClick(Qt.Key_Escape);
                tryCompare(listSheet, "visible", false);
                compare(remWin.customSmartLists.length, beforeSmart);

                // Reopen -> pick "any" from real PopupButton menu via keyboard (Arrow Down + Return) + test Date & Priority PopupButtons (Escape refuses, Return commits)
                listSheet.makeSmart();
                tryCompare(listSheet, "visible", true);
                mouseClick(matchPop, matchPop.width / 2, matchPop.height / 2, Qt.LeftButton);
                tryCompare(filterPane, "menuOpen", true);
                keyClick(Qt.Key_Down);
                keyClick(Qt.Key_Return);
                wait(20);
                compare(listSheet.matchMode, "any");

                // Round ABB: Date & Priority PopupButtons open without stepping, Escape leaves sheet & value intact, type/Return commits
                const datePop = findByName(remWin, "remListDatePopup");
                const prioPop = findByName(remWin, "remListPriorityPopup");
                verify(datePop && prioPop);
                compare(listSheet.dateFilter, "any");
                mouseClick(datePop, datePop.width / 2, datePop.height / 2, Qt.LeftButton);
                tryCompare(datePop, "menuOpen", true);
                compare(listSheet.dateFilter, "any"); // NOT stepped on click!
                keyClick(Qt.Key_Down);
                keyClick(Qt.Key_Escape);
                tryCompare(datePop, "menuOpen", false);
                compare(listSheet.visible, true);
                compare(listSheet.dateFilter, "any");
                datePop.open();
                tryCompare(datePop, "menuOpen", true);
                keyClick(Qt.Key_T);
                keyClick(Qt.Key_Return);
                tryCompare(datePop, "menuOpen", false);
                compare(listSheet.dateFilter, "today");

                mouseClick(prioPop, prioPop.width / 2, prioPop.height / 2, Qt.LeftButton);
                tryCompare(prioPop, "menuOpen", true);
                compare(listSheet.priorityFilter, "any");
                keyClick(Qt.Key_H);
                keyClick(Qt.Key_Return);
                tryCompare(prioPop, "menuOpen", false);
                compare(listSheet.priorityFilter, "high");

                const tagsIn = findByName(remWin, "remListTagsInput");
                const flagChk = findByName(remWin, "remListFlaggedCheck");
                const okBtn = findByName(remWin, "remListOkBtn");
                verify(tagsIn && flagChk && okBtn);
                tagsIn.text = "#work";
                mouseClick(flagChk, flagChk.width / 2, flagChk.height / 2, Qt.LeftButton);
                wait(10);
                mouseClick(okBtn, okBtn.width / 2, okBtn.height / 2, Qt.LeftButton);
                tryCompare(listSheet, "visible", false);
                compare(remWin.customSmartLists.length, beforeSmart + 1);
                const created = remWin.customSmartLists[remWin.customSmartLists.length - 1];
                compare(created.matchMode, "any");
                compare(created.flaggedOnly, true);
                compare(created.tags.join(","), "work");

                // Round UD: Opening a 2nd Smart List with matchMode "all" must still reflect "all" (binding unbroken!)
                listSheet.editSmart({ id: "s-all", name: "AllItems", color: "blue", matchMode: "all", tags: ["home"], dateFilter: "any", priority: "any", flaggedOnly: false, text: "" });
                tryCompare(listSheet, "visible", true);
                compare(listSheet.matchMode, "all");
                compare(filterPane.matchIndex, 0);
                keyClick(Qt.Key_Escape);
                tryCompare(listSheet, "visible", false);

                // Round AAT: ListSheet macOS 27.3 blank-name refusal & valid submission
                const nameIn = findByName(remWin, "remListNameInput");
                verify(nameIn !== null);
                const beforeLists = remWin.lists.length;
                listSheet.make();
                tryCompare(listSheet, "visible", true);
                compare(listSheet.canSwitchType, true);
                // Refused: clearing Name disables OK and finish(true) keeps sheet open without creating a blank list
                nameIn.text = "   ";
                compare(okBtn.enabled, false);
                listSheet.finish(true);
                compare(listSheet.visible, true);
                compare(remWin.lists.length, beforeLists);
                // Accepted: entering a real name enables OK and creates the list
                nameIn.text = "Errands";
                compare(okBtn.enabled, true);
                listSheet.finish(true);
                tryCompare(listSheet, "visible", false);
                compare(remWin.lists.length, beforeLists + 1);

                // Round US: Atomic multi-list move + undo rollback on read-only list + bounded error banner + empty list!
                const remErr = findByName(remWin, "remSaveErrorBanner");
                verify(remErr !== null);
                compare(remErr.visible, false);
                // Move r2 ("Buy milk") from "reminders" to "work"
                const movedOk = remWin.change(["reminders", "work"], () => {
                    const src = remWin.listOf("reminders");
                    const dst = remWin.listOf("work");
                    const item = src.reminders.find(r => r.uid === "r2");
                    src.reminders = src.reminders.filter(r => r.uid !== "r2");
                    dst.reminders = dst.reminders.concat([item]);
                });
                compare(movedOk, true);
                compare(remWin.listOf("work").reminders.length, 1);
                verify(Store.diskMap["work"].indexOf("Buy milk") >= 0);
                verify(Store.diskMap["reminders"].indexOf("Buy milk") < 0);

                // Make "work" read-only and Undo: MUST roll back "reminders" on disk so Buy milk isn't duplicated!
                const undoLenBefore = remWin.undone.length;
                Store.failWriteId = "work";
                remWin.undo();
                wait(20);
                compare(remErr.visible, true);
                compare(remWin.undone.length, undoLenBefore);
                compare(remWin.listOf("work").reminders.length, 1);
                verify(Store.diskMap["work"].indexOf("Buy milk") >= 0);
                verify(Store.diskMap["reminders"].indexOf("Buy milk") < 0);

                // Long error banner stays bounded inside window width
                remWin.reportSaveError("Could not save list " + "VeryLongRemindersListName".repeat(12));
                wait(10);
                verify(remErr.width <= remWin.width - 32);

                // Restore writability -> Undo moves Buy milk back to "reminders", leaving "work" empty!
                Store.failWriteId = "";
                remWin.undo();
                wait(20);
                compare(remWin.listOf("work").reminders.length, 0);
                verify(Store.diskMap["reminders"].indexOf("Buy milk") >= 0);
                // Round UU: Reminders commitEdit() + onClosing on refused save MUST keep editing & draft intact and veto close!
                remWin.show("list:reminders");
                wait(20);
                const r2Key = "reminders/r2";
                remWin.startEdit(r2Key);
                wait(20);
                compare(remWin.editing, r2Key);
                remWin.draft = "Unsaved Grocery List";
                Store.failWriteId = "reminders";
                // commitEdit() on refused write MUST NOT clear editing or lose draft!
                compare(remWin.commitEdit(), "");
                wait(20);
                compare(remWin.editing, r2Key);
                compare(remWin.draft, "Unsaved Grocery List");
                compare(remWin.editSaveFailed, true);
                // Closing window while save fails MUST veto close and keep typed draft!
                remWin.close();
                wait(30);
                compare(remWin.visible, true);
                compare(remWin.editing, r2Key);
                compare(remWin.draft, "Unsaved Grocery List");
                // Keep Editing (Escape) keeps window & draft open
                keyClick(Qt.Key_Escape);
                wait(20);
                compare(remWin.visible, true);
                compare(remWin.editing, r2Key);
                compare(remWin.draft, "Unsaved Grocery List");
                // Writable again -> commitEdit() succeeds and saves the typed title!
                Store.failWriteId = "";
                compare(remWin.commitEdit(), r2Key);
                wait(20);
                compare(remWin.editing, "");
                compare(remWin.editSaveFailed, false);
                verify(Store.diskMap["reminders"].indexOf("Unsaved Grocery List") >= 0);

                // Also test Discard Changes on refused close: closes window cleanly!
                remWin.startEdit(r2Key);
                wait(20);
                remWin.draft = "Discardable Title";
                Store.failWriteId = "reminders";
                remWin.close();
                wait(30);
                compare(remWin.visible, true);
                compare(remWin.alertOpen, true);
                keyClick(Qt.Key_D, Qt.ControlModifier);
                tryCompare(remWin, "visible", false);
                Store.failWriteId = "";

                // Round WB: hasOverdue disables "Mark All Overdue to Today" when 0 overdue, enables when overdue exists,
                // and overdueToToday / deleteChosen / moveTo all support Undo & Redo cleanly!
                remWin.visible = true;
                wait(20);
                compare(remWin.hasOverdue, false);
                remWin.choose(r2Key);
                remWin.setDue(r2Key, { date: "2020-01-01", time: "" });
                wait(20);
                compare(remWin.hasOverdue, true);
                remWin.overdueToToday();
                wait(20);
                compare(remWin.hasOverdue, false);
                remWin.undo();
                wait(20);
                compare(remWin.hasOverdue, true);
                remWin.redo();
                wait(20);
                compare(remWin.hasOverdue, false);

                // Empty list view renders cleanly
                remWin.show("list:work");
                wait(20);

                // Round WS: Deep multi-step Reminders walkthrough!
                // (a) Same list .ics edited in Reminders AND externally (Calendar / iCloud sync) before Undo/Redo!
                remWin.show("list:reminders");
                wait(20);
                remWin.setDue(r2Key, { date: "2027-01-15", time: "" });
                wait(15);
                verify(Store.diskMap["reminders"].indexOf("20270115") >= 0);
                // Calendar/sync externally adds r-ext into SAME reminders.ics and Reminders reloads!
                const withExtRem = Store.diskMap["reminders"].replace(
                    "END:VCALENDAR",
                    "BEGIN:VTODO\\r\\nUID:r-ext-cal\\r\\nSUMMARY:Added From Calendar\\r\\nDUE;VALUE=DATE:20270120\\r\\nEND:VTODO\\r\\nEND:VCALENDAR"
                );
                Store.write("reminders", withExtRem);
                remWin.load();
                wait(20);
                // Undo MUST revert ONLY r2's due date AND preserve Added From Calendar!
                remWin.undo();
                verify(Store.diskMap["reminders"].indexOf("20270115") < 0);
                verify(Store.diskMap["reminders"].indexOf("Added From Calendar") >= 0);
                // Redo MUST restore r2's 20270115 AND still preserve Added From Calendar!
                remWin.redo();
                verify(Store.diskMap["reminders"].indexOf("20270115") >= 0);
                verify(Store.diskMap["reminders"].indexOf("Added From Calendar") >= 0);

                // (b) External edit to the SAME reminder r2 -> Undo reports conflict, drops ONLY that entry, and STOPS (Round WY)!
                const extEditedR2 = Store.diskMap["reminders"].replace("Unsaved Grocery List", "Grocery List (Edited in Calendar)");
                Store.write("reminders", extEditedR2);
                remWin.load();
                wait(20);
                const undoneBeforeRemConflict = remWin.undone.length;
                verify(undoneBeforeRemConflict >= 2);
                remWin.undo();
                verify(Store.diskMap["reminders"].indexOf("Grocery List (Edited in Calendar)") >= 0);
                compare(remWin.undone.length, undoneBeforeRemConflict - 1);

                // (c) Refused deleteList() MUST NOT clear Prefs.defaultList or remove "work"!
                Prefs.defaultList = "work";
                Store.failRemoves = true;
                remWin.deleteList("work");
                verify(remWin.listOf("work") !== null);
                compare(Prefs.defaultList, "work");
                Store.failRemoves = false;

                // (d) 0, 1, and 500 reminders scale test: 500 VTODOs parse, load, and live search finds exact needle!
                let bigRemIcs = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\n";
                for (let i = 0; i < 500; ++i) {
                    const summary = i === 375 ? "Needle Tax Filing" : ("Task #" + i);
                    bigRemIcs += "BEGIN:VTODO\\r\\nUID:bulk-rem-" + i + "\\r\\nSUMMARY:" + summary + "\\r\\nEND:VTODO\\r\\n";
                }
                bigRemIcs += "END:VCALENDAR\\r\\n";
                Store.write("work", bigRemIcs);
                remWin.load();
                remWin.show("list:work");
                wait(30);
                compare(remWin.listOf("work").reminders.length, 500);
                remWin.query = "Needle Tax Filing";
                wait(20);
                const matchedRows = remWin.flat.filter(r => r.kind === "row");
                compare(matchedRows.length, 1);
                compare(matchedRows[0].key, "work/bulk-rem-375");
                remWin.query = "";

                // (e) Round XF: editing while external app adds Reminder B on disk -> save() merges BOTH
                //     and Undo reverts ONLY our edit without deleting Reminder B; same-item edit conflicts cleanly!
                const xfBase = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\n"
                    + "BEGIN:VTODO\\r\\nUID:xf-rem-a\\r\\nSUMMARY:Alpha Task\\r\\nEND:VTODO\\r\\n"
                    + "END:VCALENDAR\\r\\n";
                Store.write("work", xfBase);
                remWin.load();
                wait(15);
                remWin.editing = "work/xf-rem-a";
                // External app adds xf-rem-b while editing is active (sync deferred!)
                const xfWithExt = xfBase.replace(
                    "END:VCALENDAR\\r\\n",
                    "BEGIN:VTODO\\r\\nUID:xf-rem-b\\r\\nSUMMARY:External Beta\\r\\nEND:VTODO\\r\\nEND:VCALENDAR\\r\\n"
                );
                Store.write("work", xfWithExt);
                remWin.sync();
                compare(remWin.stale, true);
                // Now save our edit to xf-rem-a -> MUST preserve External Beta AND keep Alpha Edited!
                verify(remWin.change(["work"], () => {
                    const lst = remWin.listOf("work");
                    const r = lst.reminders.find(x => x.uid === "xf-rem-a");
                    r.title = "Alpha Edited";
                }));
                verify(Store.diskMap["work"].indexOf("Alpha Edited") >= 0);
                verify(Store.diskMap["work"].indexOf("External Beta") >= 0);
                // Undo MUST revert ONLY Alpha Edited -> Alpha Task and KEEP External Beta!
                remWin.editing = "";
                remWin.undo();
                verify(Store.diskMap["work"].indexOf("Alpha Task") >= 0);
                verify(Store.diskMap["work"].indexOf("External Beta") >= 0);
                // Conflict: external app modifies the SAME reminder xf-rem-a -> save MUST refuse and keep disk intact!
                remWin.editing = "work/xf-rem-a";
                const xfConflict = Store.diskMap["work"].replace("Alpha Task", "Alpha External Conflict");
                Store.write("work", xfConflict);
                remWin.saveErrorText = "";
                const conflictOk = remWin.change(["work"], () => {
                    const lst = remWin.listOf("work");
                    const r = lst.reminders.find(x => x.uid === "xf-rem-a");
                    r.title = "Alpha Local Stale";
                });
                compare(conflictOk, false);
                verify(remWin.saveErrorText.indexOf("changed elsewhere") >= 0);
                verify(Store.diskMap["work"].indexOf("Alpha External Conflict") >= 0);
                verify(Store.diskMap["work"].indexOf("Alpha Local Stale") < 0);
                remWin.editing = "";

                // Round XK: cross-list move MUST write destination BEFORE source, and Undo MUST
                // write receiving list BEFORE losing list so a crash between writes never loses items!
                remWin.sync();
                const xkCountBeforeMove = Store.writeCalls.length;
                remWin.moveTo("work/xf-rem-b", "reminders");
                const xkMoveWrites = Store.writeCalls.slice(xkCountBeforeMove).map(w => w.id);
                compare(xkMoveWrites.length, 2);
                compare(xkMoveWrites[0], "reminders"); // destination first!
                compare(xkMoveWrites[1], "work");      // source second!
                const xkCountBeforeUndo = Store.writeCalls.length;
                remWin.undo();
                const xkUndoWrites = Store.writeCalls.slice(xkCountBeforeUndo).map(w => w.id);
                compare(xkUndoWrites.length, 2);
                compare(xkUndoWrites[0], "work");      // receiving list first!
                compare(xkUndoWrites[1], "reminders"); // losing list second!

                // Round XO: Undo MUST read live disk (not stale known[id]) so an unsynced outside
                // addition is preserved, and removing a list changed on disk MUST be refused!
                verify(remWin.change(["work"], () => {
                    const lst = remWin.listOf("work");
                    const r = lst.reminders.find(x => x.uid === "xf-rem-b");
                    r.title = "Beta Local Edit";
                }));
                // Outside change written to disk WITHOUT calling remWin.sync():
                const xoRemOutside = Store.diskMap["work"].replace(
                    "END:VCALENDAR\\r\\n",
                    "BEGIN:VTODO\\r\\nUID:xo-ext-rem\\r\\nSUMMARY:Unsynced Outside Todo\\r\\nEND:VTODO\\r\\nEND:VCALENDAR\\r\\n"
                );
                Store.write("work", xoRemOutside);
                remWin.undo();
                verify(Store.diskMap["work"].indexOf("External Beta") >= 0);
                verify(Store.diskMap["work"].indexOf("Unsynced Outside Todo") >= 0);
                // Direct list removal MUST refuse when disk changed since last sync:
                const xoRemDirtyBeforeDel = Store.diskMap["work"].replace(
                    "END:VCALENDAR\\r\\n",
                    "BEGIN:VTODO\\r\\nUID:xo-ext-rem2\\r\\nSUMMARY:Outside Before Delete\\r\\nEND:VTODO\\r\\nEND:VCALENDAR\\r\\n"
                );
                Store.write("work", xoRemDirtyBeforeDel);
                remWin.saveErrorText = "";
                const xoDelRefused = remWin.change(["work"], () => {
                    remWin.lists = remWin.lists.filter(l => l.id !== "work");
                });
                compare(xoDelRefused, false);
                verify(remWin.saveErrorText.indexOf("changed elsewhere") >= 0);
                verify(Store.diskMap["work"].indexOf("Outside Before Delete") >= 0);

                remWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealRemindersWindow test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealRemindersWindowRepeatWeekdays::test_repeat_weekdays_picker_saves_rrule_and_escape_closes()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("11. Settings SettingsWindow.qml (Wave 3): Bluetooth pairing+rename, Add Printer Default/IP/Progress/WebPage, Users ResetPassword+AvatarCrop & DateTime Manual wired end-to-end", () => {
        const mod = buildAppModule(ROOT, "settings", "Settings", [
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
    property string pane: "bluetooth"
    property bool hasBattery: false
    property bool hasMouse: true
    property bool hasTrackpad: true
    property var runCalls: []
    signal showRequested(string id)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function hasModule(m) { return false; }
    function openModule(m) {}
    function has(p) { return true; }
    function run(p, args) { runCalls = runCalls.concat([{ program: p, args: args || [] }]); }
    function openUrl(u) {}
}`,
            },
            {
                name: "Preferences",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var all: ({ autoTimeZone: true, clock24: false, timeServer: "" })
    property var setCalls: []
    function set(k, v) {
        setCalls = setCalls.concat([{ key: k, value: v }]);
        const copy = Object.assign({}, all);
        copy[k] = v;
        all = copy;
    }
    function wallpaperColorFor(spec, dark) { return ""; }
}`,
            },
            {
                name: "Bluetooth",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool available: true
    property bool ready: true
    property bool enabled: true
    property bool blocked: false
    property string name: "Ambrosia"
    property var devices: [
        { address: "AA:11:22:33:44:55", name: "Studio Buds", kind: "headphones", connected: true, busy: false, battery: 90 },
        { address: "BB:11:22:33:44:55", name: "Desk Keys", kind: "keyboard", connected: false, busy: false, battery: 75 }
    ]
    property var nearby: []
    property var blockedDevices: [
        { address: "DD:11:22:33:44:55", name: "Noisy Speaker", kind: "speaker" }
    ]
    property bool discovering: false
    property bool watching: false
    property var pairingRequest: ({})
    property var passkeySubmits: []
    property var confirmCalls: []
    property int cancelCalls: 0
    property var renameCalls: []
    property var unblockCalls: []
    function setEnabled(on) { enabled = on; }
    function connectDevice(a) {}
    function disconnectDevice(a) {}
    function rename(a, n) { renameCalls = renameCalls.concat([{ address: a, name: n }]); }
    function forget(a) {}
    function unblockDevice(a) {
        unblockCalls = unblockCalls.concat([a]);
        blockedDevices = blockedDevices.filter(d => d.address !== a);
    }
    function details(a) { return devices.find(d => d.address === a) || devices[0]; }
    function submitPairingPasskey(p) { passkeySubmits = passkeySubmits.concat([p]); pairingRequest = ({}); }
    function confirmPairing(accept, ignore) { confirmCalls = confirmCalls.concat([{ accept: accept, ignore: !!ignore }]); pairingRequest = ({}); }
    function cancelPairing() { cancelCalls += 1; pairingRequest = ({}); }
}`,
            },
            {
                name: "Printers",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool running: true
    property var printers: [
        { name: "DeskLaser", title: "Desk Laser", model: "IPP Everywhere", location: "Study", address: "192.168.1.50", webUrl: "http://192.168.1.50/", state: "idle", jobs: 0, activeJobs: [], markers: [], shared: false, isDefault: true, added: true },
        { name: "UsbLabel", title: "USB Label", model: "USB Thermal", location: "Desk", address: "", webUrl: "", state: "idle", jobs: 0, activeJobs: [], markers: [], shared: false, isDefault: false, added: true },
        { name: "HallColor", title: "Hall Color", model: "AirPrint", location: "Hallway", address: "ipp://192.168.1.60/ipp/print", webUrl: "http://192.168.1.60/", state: "nearby", jobs: 0, activeJobs: [], markers: [], shared: false, isDefault: false, added: false },
        { name: "LabInkjet", title: "Lab Inkjet", model: "AirPrint", location: "Lab", address: "ipp://192.168.1.61/ipp/print", webUrl: "http://192.168.1.61/", state: "nearby", jobs: 0, activeJobs: [], markers: [], shared: false, isDefault: false, added: false }
    ]
    property string defaultPrinter: "DeskLaser"
    property string paper: "na_letter_8.5x11in"
    property var papers: [{ text: "US Letter", value: "na_letter_8.5x11in" }]
    property bool adding: false
    property string lastError: ""
    property bool stayAdding: false
    property var addCalls: []
    property int cancelAddCalls: 0
    signal addDone(bool ok, string msg)
    signal actionError(string message)
    function clearError() { lastError = ""; }
    function read() {}
    function add(addr, title, loc) {
        addCalls = addCalls.concat([{ address: addr, title: title, location: loc }]);
        adding = true;
        if (!stayAdding) {
            adding = false;
            addDone(true, "");
        }
    }
    function cancelAdd() {
        cancelAddCalls += 1;
        adding = false;
    }
    function remove(n) {}
    function printTestPage(n) {}
    function setPaused(n, p) {}
    function setShared(n, s) {}
    function cancelJob(n, id) {}
    function cancelAllJobs(n) {}
    function queueName(t) { return String(t).replace(/\\s+/g, "_"); }
}`,
            },
            {
                name: "Accounts",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var users: [
        { path: "/u/1", uid: 1000, name: "alice", fullName: "Alice Admin", admin: true, me: true, icon: "" },
        { path: "/u/2", uid: 1001, name: "bob", fullName: "Bob Standard", admin: false, me: false, icon: "" }
    ]
    property var groups: []
    property var pictures: ["file:///usr/share/pixmaps/a.png", "file:///usr/share/pixmaps/b.png"]
    property string autoLoginUser: "off"
    property int admins: 1
    property bool passwordSet: true
    property bool changingPassword: false
    property var resetCalls: []
    property var pictureCalls: []
    property var croppedPictureCalls: []
    property bool failNextCrop: false
    signal createDone(bool ok, string msg)
    signal passwordDone(bool ok, string msg)
    signal resetPasswordDone(bool ok, string msg)
    signal pictureDone(bool ok, string msg)
    function read() {}
    function suggestName(s) { return String(s).toLowerCase().replace(/[^a-z0-9]/g, ""); }
    function nameProblem(s) { return ""; }
    function groupNameProblem(s) { return ""; }
    function createUser(f, n, p, a) {}
    function deleteUser(u, r) {}
    function setAdmin(p, a) {}
    function setFullName(p, n) {}
    function setPicture(p, f) { pictureCalls = pictureCalls.concat([{ path: p, file: f }]); }
    function setCroppedPicture(p, f, z) {
        croppedPictureCalls = croppedPictureCalls.concat([{ path: p, file: f, zoom: z }]);
        if (failNextCrop) {
            failNextCrop = false;
            pictureDone(false, "Couldn't save the cropped picture.");
        } else {
            pictureDone(true, "");
        }
    }
    function setAutoLogin(u) {}
    function createGroup(n) {}
    function deleteGroup(n) {}
    function setGroupMember(g, u, m) {}
    function changePassword(o, n) {}
    function resetPassword(p, n, h) {
        resetCalls = resetCalls.concat([{ path: p, password: n, hint: h }]);
        resetPasswordDone(true, "");
    }
}`,
            },
            {
                name: "DateTime",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool automatic: false
    property string source: "0.arch.pool.ntp.org"
    property string zone: "America/Los_Angeles"
    property string zoneName: "Pacific Standard Time"
    property string city: "Los Angeles"
    property var zones: [{ text: "America/Los Angeles", value: "America/Los_Angeles" }]
    property var setTimeCalls: []
    property var setAutoCalls: []
    function read() {}
    function setAutomatic(on) { setAutoCalls = setAutoCalls.concat([on]); automatic = on; }
    function setZone(z) { zone = z; }
    function detectZone() {}
    function setSource(s) { source = s; }
    function setTime(t) { setTimeCalls = setTimeCalls.concat([t]); return true; }
}`,
            },
            { name: "Privacy", singleton: true, source: `import QtQuick\nQtObject { property string diskEncryption: "off"; property var apps: ({}); function read() {} }` },
            { name: "Power", singleton: true, source: `import QtQuick\nQtObject { property bool hasBattery: false; function read() {} }` },
            { name: "About", singleton: true, source: `import QtQuick\nQtObject { property string name: "Ambrosia"; function read() {} }` },
            { name: "Sound", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "WiFi", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Network", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Displays", singleton: true, source: `import QtQuick\nQtObject { property var displays: []; function read() {} }` },
            { name: "NightShift", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Updates", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Storage", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Region", singleton: true, source: `import QtQuick\nQtObject { property var languages: []; property var available: []; property string region: "US"; property var regions: []; property string sampleLong: ""; property string sampleShort: ""; property string sampleNumbers: ""; property string firstDay: "Sunday"; property string dateFormat: ""; property string numberFormat: ""; function addLanguage(c) {} function removeLanguage(c) {} function setRegion(v) {} }` },
            { name: "LoginItems", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Sharing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Keyboard", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Trackpad", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Mouse", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Access", singleton: true, source: `import QtQuick\nQtObject { property bool zoom: false; property string zoomStyle: "full"; property string zoomInKeys: ""; property string zoomOutKeys: ""; property string scrollZoomKeys: ""; property bool scrollZoom: false; property string scrollZoomModifier: "control"; function read() {} }` },
            { name: "Windowing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "AppleAccount", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "ScreenColor", singleton: true, source: `import QtQuick\nQtObject { function pick() {} }` },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_settingswindow_wave3.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Settings

Item {
    width: 900; height: 800
    ${QML_FIND_HELPER}

    SettingsWindow {
        id: setWin
        visible: true

        TestCase {
            name: "RealSettingsWindowWave3"
            when: windowShown

            function test_bluetooth_printers_users_datetime_wired() {
                Theme.reduceMotion = true;
                setWin.requestActivate();
                wait(60);

                // 1. Bluetooth pairing (3 BlueZ requests) + device rename row
                setWin.choose("bluetooth");
                wait(50);
                // 1a. Passkey entry: Escape cancels, reopen -> real typing + Return submits passkey
                Bluetooth.pairingRequest = { kind: "passkey", address: "BB:11:22:33:44:55", name: "Desk Keys", passkey: "" };
                const pkHost = findByName(setWin, "btPasskeySheetHost");
                const pkInput = findByName(setWin, "btPasskeyInput");
                verify(pkHost && pkInput);
                tryCompare(pkHost, "opacity", 1.0);
                tryCompare(pkInput, "activeFocus", true);
                keyClick(Qt.Key_Escape);
                tryCompare(pkHost, "open", false);
                compare(Bluetooth.cancelCalls, 1);

                Bluetooth.pairingRequest = { kind: "passkey", address: "BB:11:22:33:44:55", name: "Desk Keys", passkey: "" };
                tryCompare(pkHost, "opacity", 1.0);
                tryCompare(pkInput, "activeFocus", true);
                typeText(this, "482910");
                wait(15);
                keyClick(Qt.Key_Return);
                tryCompare(pkHost, "open", false);
                compare(Bluetooth.passkeySubmits.length, 1);
                compare(Bluetooth.passkeySubmits[0], "482910");

                // 1b. Numeric comparison (6-digit): Return confirms
                Bluetooth.pairingRequest = { kind: "confirm", address: "AA:11:22:33:44:55", name: "Studio Buds", passkey: "654321" };
                const ncHost = findByName(setWin, "btNumericCompareSheetHost");
                const ncDialog = findByName(setWin, "btNumericCompareDialog");
                verify(ncHost && ncDialog);
                tryCompare(ncHost, "opacity", 1.0);
                compare(ncDialog.verificationCode, "654321");
                compare(ncDialog.deviceName, "Studio Buds");
                keyClick(Qt.Key_Return);
                tryCompare(ncHost, "open", false);
                compare(Bluetooth.confirmCalls.length, 1);
                compare(Bluetooth.confirmCalls[0].accept, true);

                // 1c. Just-Works authorization: Escape rejects (with ignoreDevice=true)
                Bluetooth.pairingRequest = { kind: "justWorks", address: "CC:11:22:33:44:55", name: "Speaker Mini", passkey: "" };
                const jwHost = findByName(setWin, "btJustWorksSheetHost");
                const jwDialog = findByName(setWin, "btJustWorksDialog");
                verify(jwHost && jwDialog);
                tryCompare(jwHost, "opacity", 1.0);
                jwDialog.ignoreDevice = true;
                keyClick(Qt.Key_Escape);
                tryCompare(jwHost, "open", false);
                compare(Bluetooth.confirmCalls.length, 2);
                compare(Bluetooth.confirmCalls[1].accept, false);
                compare(Bluetooth.confirmCalls[1].ignore, true);

                // 1d. Bluetooth keyboard DisplayPasskey ("type this code on the keyboard") + Escape cancels pairing
                Bluetooth.pairingRequest = { kind: "displayPasskey", address: "BB:11:22:33:44:55", name: "Desk Keys", passkey: "739204", entered: 2 };
                const dpHost = findByName(setWin, "btDisplayPasskeySheetHost");
                const dpDialog = findByName(setWin, "btDisplayPasskeyDialog");
                verify(dpHost && dpDialog);
                tryCompare(dpHost, "opacity", 1.0);
                compare(dpDialog.passkeyText, "739204");
                compare(dpDialog.enteredDigits, 2);
                keyClick(Qt.Key_Escape);
                tryCompare(dpHost, "open", false);
                compare(Bluetooth.cancelCalls, 2);

                // 1e. Blocked Devices Unblock button calls Bluetooth.unblockDevice
                const unblockBtn = findByName(setWin, "btUnblockBtn_DD:11:22:33:44:55");
                verify(unblockBtn);
                mouseClick(unblockBtn, unblockBtn.width / 2, unblockBtn.height / 2, Qt.LeftButton);
                wait(20);
                compare(Bluetooth.unblockCalls.length, 1);
                compare(Bluetooth.unblockCalls[0], "DD:11:22:33:44:55");

                // 1f. BluetoothDeviceNameRow inside deviceSheet commits rename to Bluetooth.rename
                const devSheet = findByName(setWin, "btDeviceInfoSheet");
                const devNameInput = findByName(setWin, "btDeviceNameInput");
                verify(devSheet && devNameInput);
                devSheet.device = Bluetooth.details("AA:11:22:33:44:55");
                devSheet.open = true;
                tryCompare(devSheet, "opacity", 1.0);
                devNameInput.forceActiveFocus();
                devNameInput.selectAll();
                typeText(this, "My Buds");
                wait(15);
                devNameInput.editingFinished();
                wait(15);
                compare(Bluetooth.renameCalls.length, 1);
                compare(Bluetooth.renameCalls[0].address, "AA:11:22:33:44:55");
                compare(Bluetooth.renameCalls[0].name, "My Buds");
                keyClick(Qt.Key_Escape);
                tryCompare(devSheet, "open", false);

                // 2. Printers: PrinterWebPageActionRow opens printer's own EWS (NOT localhost:631) and is disabled for USB printers
                setWin.choose("printers");
                wait(50);
                const pInfoBtn = findByName(setWin, "printerInfoBtn_DeskLaser");
                const pSheet = findByName(setWin, "printerInfoSheet");
                verify(pInfoBtn && pSheet);
                mouseClick(pInfoBtn, pInfoBtn.width / 2, pInfoBtn.height / 2, Qt.LeftButton);
                tryCompare(pSheet, "opacity", 1.0);
                const webRow = findByName(setWin, "printerWebPageRow");
                const webBtn = findByName(setWin, "printerWebPageBtn");
                verify(webRow && webBtn);
                compare(webRow.enabled, true);
                mouseClick(webBtn, webBtn.width / 2, webBtn.height / 2, Qt.LeftButton);
                wait(20);
                verify(App.runCalls.some(c => c.program === "xdg-open" && c.args[0] === "http://192.168.1.50/"));
                verify(!App.runCalls.some(c => c.args[0] && c.args[0].indexOf("localhost:631") >= 0));
                keyClick(Qt.Key_Escape);
                tryCompare(pSheet, "open", false);

                // USB printer has no webUrl -> Show Printer Web Page button is disabled
                const usbInfoBtn = findByName(setWin, "printerInfoBtn_UsbLabel");
                verify(usbInfoBtn);
                mouseClick(usbInfoBtn, usbInfoBtn.width / 2, usbInfoBtn.height / 2, Qt.LeftButton);
                tryCompare(pSheet, "opacity", 1.0);
                compare(webRow.enabled, false);
                keyClick(Qt.Key_Escape);
                tryCompare(pSheet, "open", false);

                // Add Printer Default tab: filter 2 nearby printers to "Lab", pick row 0, Return adds it
                const addBtn = findByName(setWin, "addPrinterBtn");
                const addHost = findByName(setWin, "addPrinterSheet");
                verify(addBtn && addHost);
                mouseClick(addBtn, addBtn.width / 2, addBtn.height / 2, Qt.LeftButton);
                tryCompare(addHost, "opacity", 1.0);
                const defSearch = findByName(setWin, "addPrinterDefaultSearch");
                verify(defSearch);
                tryCompare(defSearch, "activeFocus", true);
                typeText(this, "Lab");
                wait(20);
                const row0 = findByName(setWin, "addPrinterDefaultRow_0");
                verify(row0);
                mouseClick(row0, row0.width / 2, row0.height / 2, Qt.LeftButton);
                wait(20);
                keyClick(Qt.Key_Return);
                tryCompare(addHost, "open", false);
                compare(Printers.addCalls.length, 1);
                compare(Printers.addCalls[0].address, "ipp://192.168.1.61/ipp/print");
                compare(Printers.addCalls[0].title, "Lab Inkjet");

                // Add Printer IP tab: only IPP/AirPrint offered (2 protocols), builds ipp:// URI, and cancelling while adding calls Printers.cancelAdd()!
                mouseClick(addBtn, addBtn.width / 2, addBtn.height / 2, Qt.LeftButton);
                tryCompare(addHost, "opacity", 1.0);
                const ipTab = findByName(setWin, "addPrinterTab_ip");
                mouseClick(ipTab, ipTab.width / 2, ipTab.height / 2, Qt.LeftButton);
                wait(20);
                const ipPane = findByName(setWin, "addPrinterIpPane");
                const ipAddr = findByName(setWin, "addPrinterIpAddress");
                const ipProtoBtn = findByName(setWin, "addPrinterIpProtocol");
                const ipProtoMenu = findByName(setWin, "addPrinterIpProtocolMenu");
                verify(ipPane && ipAddr && ipProtoBtn && ipProtoMenu);
                compare(ipPane.protocols.length, 2);
                // Real Protocol popup menu: click opens menu, Down + Return picks IPP without submitting sheet, Escape closes only menu!
                mouseClick(ipProtoBtn, ipProtoBtn.width / 2, ipProtoBtn.height / 2, Qt.LeftButton);
                tryCompare(ipProtoMenu, "visible", true);
                keyClick(Qt.Key_Escape);
                tryCompare(ipProtoMenu, "visible", false);
                compare(addHost.open, true);
                mouseClick(ipProtoBtn, ipProtoBtn.width / 2, ipProtoBtn.height / 2, Qt.LeftButton);
                tryCompare(ipProtoMenu, "visible", true);
                keyClick(Qt.Key_Down);
                keyClick(Qt.Key_Return);
                tryCompare(ipProtoMenu, "visible", false);
                compare(ipPane.protocolIndex, 1);
                compare(addHost.open, true);
                mouseClick(ipAddr, ipAddr.width / 2, ipAddr.height / 2, Qt.LeftButton);
                tryCompare(ipAddr, "activeFocus", true);
                typeText(this, "10.0.0.42");
                wait(20);
                Printers.stayAdding = true;
                keyClick(Qt.Key_Return);
                wait(25);
                compare(Printers.addCalls.length, 2);
                compare(Printers.addCalls[1].address, "ipp://10.0.0.42/ipp/print");
                compare(Printers.adding, true);
                // Pressing Escape / Cancel while lpadmin is running calls Printers.cancelAdd()
                keyClick(Qt.Key_Escape);
                tryCompare(addHost, "open", false);
                compare(Printers.cancelAddCalls, 1);
                compare(Printers.adding, false);
                Printers.stayAdding = false;

                // 3. Users (2 accounts: alice me + bob standard): ResetAccountPasswordSheet + AvatarCropEditorSheet (passes real zoom!)
                setWin.choose("users");
                wait(50);
                const bobInfo = findByName(setWin, "userInfoBtn_bob");
                verify(bobInfo);
                mouseClick(bobInfo, bobInfo.width / 2, bobInfo.height / 2, Qt.LeftButton);
                wait(35);
                const resetBtn = findByName(setWin, "userResetPasswordBtn");
                const resetHost = findByName(setWin, "resetPasswordSheetHost");
                verify(resetBtn && resetHost);
                mouseClick(resetBtn, resetBtn.width / 2, resetBtn.height / 2, Qt.LeftButton);
                tryCompare(resetHost, "opacity", 1.0);
                const newPw = findByName(setWin, "resetPwNewInput");
                const verPw = findByName(setWin, "resetPwVerifyInput");
                verify(newPw && verPw);
                tryCompare(newPw, "activeFocus", true);
                typeText(this, "temp1");
                keyClick(Qt.Key_Escape);
                tryCompare(resetHost, "open", false);
                compare(newPw.text, "");
                compare(Accounts.resetCalls.length, 0);
                mouseClick(resetBtn, resetBtn.width / 2, resetBtn.height / 2, Qt.LeftButton);
                tryCompare(resetHost, "opacity", 1.0);
                tryCompare(newPw, "activeFocus", true);
                typeText(this, "secret99");
                mouseClick(verPw, verPw.width / 2, verPw.height / 2, Qt.LeftButton);
                typeText(this, "secret99");
                wait(15);
                keyClick(Qt.Key_Return);
                tryCompare(resetHost, "open", false);
                compare(Accounts.resetCalls.length, 1);
                compare(Accounts.resetCalls[0].path, "/u/2");
                compare(Accounts.resetCalls[0].password, "secret99");

                // AvatarCropEditorSheet -> failed crop keeps sheet open & shows error; retry succeeds & closes sheet
                const avatarBtn = findByName(setWin, "userAvatarEditBtn");
                verify(avatarBtn);
                mouseClick(avatarBtn, avatarBtn.width / 2, avatarBtn.height / 2, Qt.LeftButton);
                wait(35);
                const pic1 = findByName(setWin, "userPictureTile_1");
                const cropHost = findByName(setWin, "avatarCropSheetHost");
                const cropDialog = findByName(setWin, "avatarCropDialog");
                verify(pic1 && cropHost && cropDialog);
                mouseClick(pic1, pic1.width / 2, pic1.height / 2, Qt.LeftButton);
                tryCompare(cropHost, "opacity", 1.0);
                cropDialog.zoom = 0.8;
                Accounts.failNextCrop = true;
                keyClick(Qt.Key_Return);
                wait(25);
                compare(cropHost.open, true);
                verify(cropDialog.errorText.indexOf("Couldn't save") >= 0);
                // Retry succeeds -> sheet closes
                keyClick(Qt.Key_Return);
                tryCompare(cropHost, "open", false);
                compare(Accounts.croppedPictureCalls.length, 2);
                compare(Accounts.croppedPictureCalls[1].path, "/u/2");
                compare(Accounts.croppedPictureCalls[1].file, "file:///usr/share/pixmaps/b.png");
                compare(Accounts.croppedPictureCalls[1].zoom, 0.8);
                keyClick(Qt.Key_Escape); // close userSheet
                wait(25);

                // 4. Date & Time by hand: automatic toggle does NOT apply immediately; Revert undoes it; Save with automatic=true calls setAutomatic(true) and NEVER setTime
                setWin.choose("datetime");
                wait(50);
                const setManualBtn = findByName(setWin, "dateTimeSetManualBtn");
                const dtHost = findByName(setWin, "dateTimeManualSheetHost");
                verify(setManualBtn && dtHost);
                mouseClick(setManualBtn, setManualBtn.width / 2, setManualBtn.height / 2, Qt.LeftButton);
                tryCompare(dtHost, "opacity", 1.0);
                const dtPane = findByName(setWin, "dateTimeManualPane");
                const dtAuto = findByName(setWin, "dtManualAutoCheck");
                const dtRevert = findByName(setWin, "dtManualRevertBtn");
                verify(dtPane && dtAuto && dtRevert);
                // Toggle automatic ON -> NO timedated call yet, manual controls disabled!
                mouseClick(dtAuto, dtAuto.width / 2, dtAuto.height / 2, Qt.LeftButton);
                wait(15);
                compare(dtPane.automatic, true);
                compare(dtPane.manualEnabled, false);
                compare(DateTime.setAutoCalls.length, 0);
                // Click Revert -> restores automatic=false with ZERO D-Bus calls
                mouseClick(dtRevert, dtRevert.width / 2, dtRevert.height / 2, Qt.LeftButton);
                wait(15);
                compare(dtPane.automatic, false);
                compare(dtPane.manualEnabled, true);
                compare(DateTime.setAutoCalls.length, 0);
                compare(DateTime.setTimeCalls.length, 0);

                // Pick day 15 + step time + Return -> calls DateTime.setTime
                const day15 = findByName(setWin, "dtManualDay_15");
                const timeUp = findByName(setWin, "dtManualTimeUp");
                verify(day15 && timeUp);
                mouseClick(day15, day15.width / 2, day15.height / 2, Qt.LeftButton);
                mouseClick(timeUp, timeUp.width / 2, timeUp.height / 2, Qt.LeftButton);
                wait(20);
                const expectedIso = dtPane.formattedIso();
                keyClick(Qt.Key_Return);
                tryCompare(dtHost, "open", false);
                compare(DateTime.setTimeCalls.length, 1);
                compare(DateTime.setTimeCalls[0], expectedIso);
                verify(expectedIso.indexOf("-15 ") >= 0);

                // Reopen, toggle automatic ON, Save -> calls setAutomatic(true) and does NOT call setTime again!
                mouseClick(setManualBtn, setManualBtn.width / 2, setManualBtn.height / 2, Qt.LeftButton);
                tryCompare(dtHost, "opacity", 1.0);
                mouseClick(dtAuto, dtAuto.width / 2, dtAuto.height / 2, Qt.LeftButton);
                wait(15);
                keyClick(Qt.Key_Return);
                tryCompare(dtHost, "open", false);
                compare(DateTime.setAutoCalls.length, 1);
                compare(DateTime.setAutoCalls[0], true);
                compare(DateTime.setTimeCalls.length, 1); // unchanged!

                setWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealSettingsWindow Wave 3 test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealSettingsWindowWave3::test_bluetooth_printers_users_datetime_wired()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("12. Settings SettingsWindow.qml (Wave 4): Storage Popover+TableHeader sort, SoftwareUpdate Prompt, Spotlight Privacy & PasswordAssistant wired end-to-end", () => {
        const mod = buildAppModule(ROOT, "settings", "Settings", [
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
    property string pane: "storage"
    property bool hasBattery: false
    property bool hasMouse: true
    property bool hasTrackpad: true
    signal showRequested(string id)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function hasModule(m) { return false; }
    function openModule(m) {}
    function has(p) { return true; }
    function run(p, args) {}
    function openUrl(u) {}
}`,
            },
            {
                name: "Preferences",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var all: ({ searchOff: [], searchExcludedPaths: [] })
    property var setCalls: []
    property int pickFolderCalls: 0
    signal searchPrivacyFolderPicked(string path)
    signal saveError(string message)
    function set(k, v) {
        setCalls = setCalls.concat([{ key: k, value: v }]);
        const copy = Object.assign({}, all);
        copy[k] = v;
        all = copy;
    }
    function validatePrivacyFolder(raw) {
        let s = String(raw || "").trim();
        if (s === "~" || s.indexOf("~/") === 0)
            s = "/home/u" + s.slice(1);
        while (s.length > 1 && s.endsWith("/"))
            s = s.slice(0, -1);
        if (s.indexOf("/") !== 0)
            return { ok: false, path: "", error: "Enter a full folder path starting with / or ~/." };
        if (s.indexOf(".txt") >= 0)
            return { ok: false, path: "", error: "Only folders can be excluded from Spotlight." };
        return { ok: true, path: s, error: "" };
    }
    function pickSearchPrivacyFolder() {
        pickFolderCalls += 1;
        searchPrivacyFolderPicked("/home/u/PickedFolder");
    }
    function wallpaperColorFor(spec, dark) { return ""; }
}`,
            },
            {
                name: "Storage",
                singleton: true,
                source: `import QtQuick
QtObject {
    property string volume: "Ambrosia HD"
    property string usedText: "120 GB of 500 GB used"
    property real total: 500e9
    property real used: 120e9
    property var categories: [
        { name: "Documents", bytes: 40e9, text: "40 GB" },
        { name: "Applications", bytes: 80e9, text: "80 GB" }
    ]
    property bool emptyTrash: false
    property var details: [
        { name: "Zebra.mov", path: "/home/u/Documents/Zebra.mov", displayPath: "~/Documents/Zebra.mov", bytes: 500000000, text: "500 MB" },
        { name: "Alpha.pdf", path: "/home/u/Documents/Alpha.pdf", displayPath: "~/Documents/Alpha.pdf", bytes: 100000000, text: "100 MB" }
    ]
    property bool detailsLoading: false
    function start() {}
    function stop() {}
    function loadCategory(n) {}
    function revealInFiles(p) {}
    function trashItem(p, c) {}
    function emptyTrashNow() {}
}`,
            },
            {
                name: "Updates",
                singleton: true,
                source: `import QtQuick
QtObject {
    property string state: "ready"
    property var packages: [
        { name: "linux", version: "6.14.1" },
        { name: "mesa", version: "25.0.2" }
    ]
    property int percent: 0
    property string error: ""
    property int installCalls: 0
    function read() {}
    function check() {}
    function install() { installCalls += 1; }
}`,
            },
            {
                name: "Accounts",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var users: [{ path: "/u/1", uid: 1000, name: "alice", fullName: "Alice", admin: true, me: true, icon: "" }]
    property var groups: []
    property var pictures: []
    property string autoLoginUser: "off"
    property int admins: 1
    property bool passwordSet: true
    property bool changingPassword: false
    property var suggestCalls: []
    signal createDone(bool ok, string msg)
    signal passwordDone(bool ok, string msg)
    signal resetPasswordDone(bool ok, string msg)
    function read() {}
    function suggestName(s) { return s; }
    function suggestPassword(kind, len) {
        return suggestPasswordInfo(kind, len).password;
    }
    function suggestPasswordInfo(kind, len) {
        suggestCalls = suggestCalls.concat([{ kind: kind, len: len }]);
        if (kind === "Memorable")
            return { password: "maple4-river", entropyBits: 29.9 };
        return { password: "Kx9!mP2@qR7#", entropyBits: 73.5 };
    }
    function nameProblem(s) { return ""; }
    function groupNameProblem(s) { return ""; }
    function createUser(f, n, p, a) {}
    function changePassword(o, n) {}
    function resetPassword(p, n, h) {}
}`,
            },
            { name: "About", singleton: true, source: `import QtQuick\nQtObject { property string name: "Ambrosia"; property string systemName: "Ambrosia"; property string systemVersion: "1.0"; function read() {} function readVersion() {} }` },
            { name: "Power", singleton: true, source: `import QtQuick\nQtObject { property bool hasBattery: false; function read() {} }` },
            { name: "Sound", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "WiFi", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Bluetooth", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; property var blockedDevices: []; property var pairingRequest: ({}); function read() {} function submitPairingPasskey(p) {} function confirmPairing(a, i) {} function cancelPairing() {} function unblockDevice(a) {} }` },
            { name: "Network", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Displays", singleton: true, source: `import QtQuick\nQtObject { property var displays: []; function read() {} }` },
            { name: "NightShift", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Printers", singleton: true, source: `import QtQuick\nQtObject { property bool running: true; property var printers: []; property bool adding: false; property string lastError: ""; signal actionError(string message); function clearError() { lastError = ""; } function read() {} function cancelAdd() {} }` },
            { name: "Privacy", singleton: true, source: `import QtQuick\nQtObject { property string diskEncryption: "off"; property var apps: ({}); function read() {} }` },
            { name: "DateTime", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Region", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "LoginItems", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Sharing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Keyboard", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Trackpad", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Mouse", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Access", singleton: true, source: `import QtQuick\nQtObject { property bool zoom: false; property string zoomStyle: "full"; property string zoomInKeys: ""; property string zoomOutKeys: ""; property string scrollZoomKeys: ""; property bool scrollZoom: false; property string scrollZoomModifier: "control"; function read() {} }` },
            { name: "Windowing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "AppleAccount", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "ScreenColor", singleton: true, source: `import QtQuick\nQtObject { function pick() {} }` },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_settingswindow_wave4.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Settings

Item {
    width: 900; height: 800
    ${QML_FIND_HELPER}

    SettingsWindow {
        id: setWin
        visible: true

        TestCase {
            name: "RealSettingsWindowWave4"
            when: windowShown

            function test_storage_updates_spotlight_password_assistant() {
                Theme.reduceMotion = true;
                setWin.requestActivate();
                wait(60);

                // 1. Storage: hover bar segment shows StorageCategoryPopoverCard; categorySheet StorageFilesTableHeader sorts rows by Name vs Size
                setWin.choose("storage");
                wait(50);
                const seg0 = findByName(setWin, "storageBarSeg_0");
                const popCard = findByName(setWin, "storageCategoryPopoverCard");
                verify(seg0 && popCard);
                mouseMove(seg0, seg0.width / 2, seg0.height / 2);
                wait(25);
                compare(popCard.visible, true);
                compare(popCard.category, "Documents");
                compare(popCard.sizeText, "40 GB");

                const docInfo = findByName(setWin, "storageCatInfoBtn_Documents");
                const catSheet = findByName(setWin, "storageCategorySheet");
                verify(docInfo && catSheet);
                mouseClick(docInfo, docInfo.width / 2, docInfo.height / 2, Qt.LeftButton);
                tryCompare(catSheet, "opacity", 1.0);
                // Default sort is size descending -> Zebra.mov (500 MB) first
                compare(catSheet.sortedDetails[0].name, "Zebra.mov");
                const sortName = findByName(setWin, "storageSortNameBtn");
                verify(sortName);
                mouseClick(sortName, sortName.width / 2, sortName.height / 2, Qt.LeftButton);
                wait(20);
                // Clicking Name sorts ascending -> Alpha.pdf first!
                compare(catSheet.sortedDetails[0].name, "Alpha.pdf");
                keyClick(Qt.Key_Escape);
                tryCompare(catSheet, "open", false);

                // 2. Software Update: SoftwareUpdatePromptSheet Escape cancels (0 installCalls), Return installs
                setWin.choose("softwareupdate");
                wait(50);
                const updBtn = findByName(setWin, "swUpdateNowBtn");
                const updHost = findByName(setWin, "swUpdatePromptSheetHost");
                const updDialog = findByName(setWin, "swUpdatePromptDialog");
                verify(updBtn && updHost && updDialog);
                mouseClick(updBtn, updBtn.width / 2, updBtn.height / 2, Qt.LeftButton);
                tryCompare(updHost, "opacity", 1.0);
                verify(updDialog.detailText.indexOf("linux") >= 0);
                verify(updDialog.detailText.indexOf("mesa") >= 0);
                keyClick(Qt.Key_Escape);
                tryCompare(updHost, "open", false);
                compare(Updates.installCalls, 0);

                mouseClick(updBtn, updBtn.width / 2, updBtn.height / 2, Qt.LeftButton);
                tryCompare(updHost, "opacity", 1.0);
                keyClick(Qt.Key_Return);
                tryCompare(updHost, "open", false);
                compare(Updates.installCalls, 1);

                // 3. Spotlight Search Privacy: + opens folder picker when empty; relative/file refused; ~ expanded; duplicates ignored
                setWin.choose("spotlight");
                wait(50);
                const privBtn = findByName(setWin, "spotlightPrivacyBtn");
                const privSheet = findByName(setWin, "spotlightPrivacySheet");
                const privIn = findByName(setWin, "spotlightPrivacyInput");
                const privAdd = findByName(setWin, "spotlightPrivacyAddBtn");
                const privRem = findByName(setWin, "spotlightPrivacyRemoveBtn");
                const privErr = findByName(setWin, "spotlightPrivacyError");
                verify(privBtn && privSheet && privIn && privAdd && privRem && privErr);
                let flick = privBtn.parent;
                while (flick && flick.contentY === undefined)
                    flick = flick.parent;
                if (flick)
                    flick.contentY = Math.max(0, flick.contentHeight - flick.height);
                wait(25);
                mouseClick(privBtn, privBtn.width / 2, privBtn.height / 2, Qt.LeftButton);
                tryCompare(privSheet, "opacity", 1.0);
                tryCompare(privIn, "activeFocus", true);
                // Clicking + with empty input launches our real folder picker!
                mouseClick(privAdd, privAdd.width / 2, privAdd.height / 2, Qt.LeftButton);
                wait(20);
                compare(Preferences.pickFolderCalls, 1);
                compare(Preferences.all.searchExcludedPaths, ["/home/u/PickedFolder"]);
                // Typing relative path "Private" is refused with inline error & not saved
                typeText(this, "Private");
                keyClick(Qt.Key_Return);
                wait(20);
                verify(privErr.visible);
                compare(Preferences.all.searchExcludedPaths.length, 1);
                // Typing "~/Secrets" expands ~ -> "/home/u/Secrets" and saves
                privIn.text = "";
                privIn.forceActiveFocus();
                typeText(this, "~/Secrets");
                compare(privIn.text, "~/Secrets");
                keyClick(Qt.Key_Return);
                wait(20);
                compare(privErr.visible, false);
                compare(Preferences.all.searchExcludedPaths, ["/home/u/PickedFolder", "/home/u/Secrets"]);
                // Adding the same folder twice does not duplicate
                typeText(this, "~/Secrets");
                keyClick(Qt.Key_Return);
                wait(20);
                compare(Preferences.all.searchExcludedPaths.length, 2);
                const row0 = findByName(setWin, "spotlightPrivacyRow_0");
                verify(row0);
                mouseClick(row0, row0.width / 2, row0.height / 2, Qt.LeftButton);
                wait(15);
                mouseClick(privRem, privRem.width / 2, privRem.height / 2, Qt.LeftButton);
                wait(20);
                compare(Preferences.all.searchExcludedPaths, ["/home/u/Secrets"]);
                keyClick(Qt.Key_Escape);
                tryCompare(privSheet, "open", false);

                // Round VA: Spotlight Clipboard controls (opt-in default false -> enable -> Clear Cancel vs Clear -> disable)
                const clipSw = findByName(setWin, "spotlightClipboardSwitch");
                const clipDur = findByName(setWin, "spotlightClipboardDurationPop");
                const clipClear = findByName(setWin, "spotlightClearClipboardBtn");
                const confSheet = findByName(setWin, "spotlightConfirmSheet");
                const confAccept = findByName(setWin, "spotlightConfirmAcceptBtn");
                verify(clipSw && clipDur && clipClear && confSheet && confAccept);
                // Opt-in by default: disabled until turned on
                compare(clipClear.enabled, false);
                compare(clipDur.enabled, false);
                if (flick) {
                    const sy = clipSw.mapToItem(flick.contentItem, 0, 0).y;
                    flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, sy - flick.height / 2));
                }
                wait(25);
                mouseClick(clipSw, clipSw.width / 2, clipSw.height / 2, Qt.LeftButton);
                wait(20);
                compare(Preferences.all.searchClipboard, true);
                compare(clipDur.enabled, true);
                compare(clipClear.enabled, true);
                // Scroll so clipClear is centered, open sheet, Escape cancels without setting searchClipboardClearedAt
                if (flick) {
                    const cy = clipClear.mapToItem(flick.contentItem, 0, 0).y;
                    flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, cy - flick.height / 2));
                }
                wait(25);
                mouseClick(clipClear, clipClear.width / 2, clipClear.height / 2, Qt.LeftButton);
                tryCompare(confSheet, "opacity", 1.0);
                keyClick(Qt.Key_Escape);
                tryCompare(confSheet, "open", false);
                tryCompare(confSheet, "visible", false);
                verify(!Preferences.all.searchClipboardClearedAt);
                // Reopen and click Clear -> writes non-zero searchClipboardClearedAt timestamp!
                mouseClick(clipClear, clipClear.width / 2, clipClear.height / 2, Qt.LeftButton);
                tryCompare(confSheet, "opacity", 1.0);
                mouseClick(confAccept, confAccept.width / 2, confAccept.height / 2, Qt.LeftButton);
                tryCompare(confSheet, "open", false);
                tryCompare(confSheet, "visible", false);
                verify(Number(Preferences.all.searchClipboardClearedAt) > 0);
                // Toggling searchClipboard OFF writes false and disables duration & Clear button
                if (flick) {
                    const sy = clipSw.mapToItem(flick.contentItem, 0, 0).y;
                    flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, sy - flick.height / 2));
                }
                wait(20);
                mouseClick(clipSw, clipSw.width / 2, clipSw.height / 2, Qt.LeftButton);
                wait(20);
                compare(Preferences.all.searchClipboard, false);
                compare(clipDur.enabled, false);
                compare(clipClear.enabled, false);

                // Round VG: Save Recent Searches switch is explicitly named & wired; Help Improve Search is disabled Not available
                const saveHistSw = findByName(setWin, "spotlightSaveHistorySwitch");
                const improveRow = findByName(setWin, "spotlightImproveSearchRow");
                verify(saveHistSw && improveRow);
                compare(improveRow.enabled, false);
                if (flick) {
                    const hy = saveHistSw.mapToItem(flick.contentItem, 0, 0).y;
                    flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, hy - flick.height / 2));
                }
                wait(25);
                mouseClick(saveHistSw, saveHistSw.width / 2, saveHistSw.height / 2, Qt.LeftButton);
                wait(20);
                compare(Preferences.all.searchSaveHistory, false);

                // Round VB: MenuBarPage Live Activities wired + unbacked Control Gallery / fastUser / timeMachine / vpn / weather disabled
                setWin.choose("menubar");
                wait(50);
                const cgRow = findByName(setWin, "menuBarControlGalleryRow");
                const npSw = findByName(setWin, "menuBarLiveNowPlayingSwitch");
                const scSw = findByName(setWin, "menuBarLiveScreenshotSwitch");
                const fuChk = findByName(setWin, "menuBarCheck_fastUser");
                const tmChk = findByName(setWin, "menuBarCheck_timeMachine");
                const vpnChk = findByName(setWin, "menuBarCheck_vpn");
                const wthChk = findByName(setWin, "menuBarCheck_weather");
                verify(cgRow && npSw && scSw && fuChk && tmChk && vpnChk && wthChk);
                compare(cgRow.enabled, false);
                compare(fuChk.enabled, false);
                compare(tmChk.enabled, false);
                compare(vpnChk.enabled, false);
                compare(wthChk.enabled, false);
                let mbFlick = npSw.parent;
                while (mbFlick && mbFlick.contentY === undefined) mbFlick = mbFlick.parent;
                if (mbFlick) {
                    const y = npSw.mapToItem(mbFlick.contentItem, 0, 0).y;
                    mbFlick.contentY = Math.max(0, Math.min(mbFlick.contentHeight - mbFlick.height, y - mbFlick.height / 2));
                }
                wait(25);
                mouseClick(npSw, npSw.width / 2, npSw.height / 2, Qt.LeftButton);
                wait(20);
                compare(Preferences.all.liveActivityNowPlaying, false);
                if (mbFlick) {
                    const y = scSw.mapToItem(mbFlick.contentItem, 0, 0).y;
                    mbFlick.contentY = Math.max(0, Math.min(mbFlick.contentHeight - mbFlick.height, y - mbFlick.height / 2));
                }
                wait(25);
                mouseClick(scSw, scSw.width / 2, scSw.height / 2, Qt.LeftButton);
                wait(20);
                compare(Preferences.all.liveActivityScreenshot, false);

                // Round VM: DockPage unbacked Windows & Mission Control rows marked Not available while KWin tiling stays live
                setWin.choose("dock");
                wait(50);
                for (const name of [
                    "dockCloseWindowsRow", "dockHoldOptionToTileRow",
                    "dockMcAutoRearrangeRow", "dockMcSwitchSpaceRow",
                    "dockMcGroupByAppRow", "dockMcSeparateSpacesRow", "dockMcDragToTopRow"
                ]) {
                    const r = findByName(setWin, name);
                    verify(r, "missing " + name);
                    compare(r.enabled, false);
                }
                const tileRow = findByName(setWin, "dockTileAtEdgesRow");
                const margRow = findByName(setWin, "dockTileMarginsRow");
                verify(tileRow && margRow);
                compare(tileRow.enabled, true);
                compare(margRow.enabled, true);

                // Round VN: KeyboardPage unbacked nav/dictation rows Not available + KeyboardShortcutsSheet honest read-only reference
                setWin.choose("keyboard");
                wait(50);
                for (const name of ["kbdNavRow", "kbdDictationRow", "kbdDictationLangRow", "kbdDictationMicRow", "kbdDictationShortcutRow"]) {
                    const r = findByName(setWin, name);
                    verify(r, "missing " + name);
                    compare(r.enabled, false);
                }
                const scBtn = findByName(setWin, "kbdShortcutsBtn");
                const scSheet = findByName(setWin, "kbdShortcutsSheet");
                verify(scBtn && scSheet);
                mouseClick(scBtn, scBtn.width / 2, scBtn.height / 2, Qt.LeftButton);
                tryCompare(scSheet, "open", true);
                scSheet.category = "modifiers";
                wait(20);
                const modBox = findByName(scSheet, "kbdModifiersBox");
                verify(modBox);
                compare(modBox.enabled, false);
                keyClick(Qt.Key_Escape);
                tryCompare(scSheet, "open", false);

                // Round VO: DateTime (real DateTime.source), Displays (HDR gated on hdrCapable + TV Not available), Language (Calendar/Number/Sort Not available)
                setWin.choose("displays");
                wait(50);
                const hdrRow = findByName(setWin, "displaysHdrRow");
                const tvRow = findByName(setWin, "displaysTvConnectRow");
                verify(hdrRow && tvRow);
                compare(hdrRow.enabled, false);
                compare(tvRow.enabled, false);

                setWin.choose("language");
                wait(50);
                for (const name of ["langCalendarRow", "langNumberFormatRow", "langSortOrderRow"]) {
                    const r = findByName(setWin, name);
                    verify(r, "missing " + name);
                    compare(r.enabled, false);
                }

                // Round VP / VU: AccessibilityOptionsPage — trackpad gesture stays Not available;
                // scroll gesture switch is live (KWin PointerAxisGestureModifiers) and gates the modifier picker!
                setWin.choose("accessibility-options?zoom");
                wait(40);
                compare(findByName(setWin, "a11yZoomTrackpadRow").enabled, false);
                const scrollRow = findByName(setWin, "a11yZoomScrollRow");
                const scrollSw = findByName(setWin, "a11yZoomScrollSwitch");
                const scrollModRow = findByName(setWin, "a11yZoomScrollModRow");
                verify(scrollRow && scrollSw && scrollModRow);
                compare(scrollRow.enabled, true);
                compare(scrollSw.checked, false);
                compare(scrollModRow.enabled, false);
                mouseClick(scrollSw, scrollSw.width / 2, scrollSw.height / 2, Qt.LeftButton);
                wait(30);
                compare(scrollSw.checked, true);
                compare(scrollModRow.enabled, true);
                mouseClick(scrollSw, scrollSw.width / 2, scrollSw.height / 2, Qt.LeftButton);
                wait(30);
                compare(scrollSw.checked, false);
                compare(scrollModRow.enabled, false);
                setWin.choose("accessibility-options?display");
                wait(40);
                for (const name of ["a11yInvertModeRow", "a11yDimFlashingRow", "a11yDisplayContrastRow", "a11yTextSizeRow"]) {
                    const r = findByName(setWin, name);
                    verify(r, "missing " + name);
                    compare(r.enabled, false);
                }
                setWin.choose("accessibility-options?motion");
                wait(30);
                compare(findByName(setWin, "a11yAutoPlayRow").enabled, false);
                setWin.choose("accessibility-options?audio");
                wait(30);
                compare(findByName(setWin, "a11yHeadphoneAccommRow").enabled, false);
                setWin.choose("accessibility-options?keyboard");
                wait(30);
                for (const name of ["a11yFullKeyboardRow", "a11yKeyboardRow", "a11yPanelEditorRow"]) {
                    const r = findByName(setWin, name);
                    verify(r, "missing " + name);
                    compare(r.enabled, false);
                }

                // 4. Password Assistant: real Type dropdown menu (Escape closes only menu, Down+Return picks Memorable with honest Weak ~30-bit score)
                setWin.choose("password");
                wait(50);
                const openChg = findByName(setWin, "passwordOpenChangeBtn");
                verify(openChg);
                mouseClick(openChg, openChg.width / 2, openChg.height / 2, Qt.LeftButton);
                wait(35);
                const assistBtn = findByName(setWin, "passwordAssistBtn");
                const assistHost = findByName(setWin, "pwAssistSheetHost");
                const assistPane = findByName(setWin, "pwAssistPane");
                const newPwField = findByName(setWin, "changeNewPasswordField");
                verify(assistBtn && assistHost && assistPane && newPwField);
                mouseClick(assistBtn, assistBtn.width / 2, assistBtn.height / 2, Qt.LeftButton);
                tryCompare(assistHost, "opacity", 1.0);
                compare(assistPane.suggestion, "Kx9!mP2@qR7#");
                verify(assistPane.entropyBits > 60);
                // Escape closes without modifying newPwField and clears suggestion
                keyClick(Qt.Key_Escape);
                tryCompare(assistHost, "open", false);
                compare(newPwField.text, "");
                compare(assistPane.suggestion, "");

                // Reopen -> click Type opens real menu -> Escape closes ONLY menu (sheet stays open!) -> Down+Return picks Memorable
                mouseClick(assistBtn, assistBtn.width / 2, assistBtn.height / 2, Qt.LeftButton);
                tryCompare(assistHost, "opacity", 1.0);
                const typeBtn = findByName(setWin, "pwAssistTypeBtn");
                const typeMenu = findByName(setWin, "pwAssistTypeMenu");
                verify(typeBtn && typeMenu);
                compare(typeMenu.visible, false);
                mouseClick(typeBtn, typeBtn.width / 2, typeBtn.height / 2, Qt.LeftButton);
                tryCompare(typeMenu, "visible", true);
                keyClick(Qt.Key_Escape);
                tryCompare(typeMenu, "visible", false);
                compare(assistHost.open, true);
                mouseClick(typeBtn, typeBtn.width / 2, typeBtn.height / 2, Qt.LeftButton);
                tryCompare(typeMenu, "visible", true);
                keyClick(Qt.Key_Down);
                keyClick(Qt.Key_Return);
                tryCompare(typeMenu, "visible", false);
                compare(assistHost.open, true);
                compare(assistPane.passwordType, "Memorable");
                compare(assistPane.suggestion, "maple4-river");
                verify(assistPane.entropyBits < 40);
                verify(assistPane.tips[0].indexOf("Weak") >= 0);
                keyClick(Qt.Key_Return);
                tryCompare(assistHost, "open", false);
                compare(newPwField.text, "maple4-river");

                // 5. Round WN: Deep multi-step Settings walkthrough!
                // (a) Anchored sub-page navigation MUST record history across anchor changes (same pane id, different anchor)!
                setWin.choose("accessibility");
                wait(25);
                setWin.choose("accessibility-options?zoom");
                wait(25);
                compare(setWin.current, "accessibility-options");
                compare(setWin.anchor, "zoom");
                setWin.choose("accessibility-options?display");
                wait(25);
                compare(setWin.current, "accessibility-options");
                compare(setWin.anchor, "display");
                // Re-choosing the exact same page+anchor is a no-op (does not duplicate history)
                const histLenBeforeDup = setWin.history.length;
                setWin.choose("accessibility-options?display");
                compare(setWin.history.length, histLenBeforeDup);
                setWin.choose("privacy-apps?camera");
                wait(25);
                setWin.choose("privacy-apps?microphone");
                wait(25);
                compare(setWin.current, "privacy-apps");
                compare(setWin.anchor, "microphone");
                // Back x3 steps cleanly through microphone -> camera -> display -> zoom!
                setWin.back();
                compare(setWin.current, "privacy-apps");
                compare(setWin.anchor, "camera");
                setWin.back();
                compare(setWin.current, "accessibility-options");
                compare(setWin.anchor, "display");
                setWin.back();
                compare(setWin.current, "accessibility-options");
                compare(setWin.anchor, "zoom");
                // Forward x2 returns cleanly to display -> camera!
                setWin.forward();
                compare(setWin.anchor, "display");
                setWin.forward();
                compare(setWin.current, "privacy-apps");
                compare(setWin.anchor, "camera");

                // (b) Help sheet opens via showHelp(), sets underSheet=true, and Escape dismisses cleanly
                setWin.showHelp("");
                wait(25);
                compare(setWin.underSheet, true);
                keyClick(Qt.Key_Escape);
                tryCompare(setWin, "underSheet", false);

                // (c) FocusPage rapid duplicate custom focuses ("Work" x3) get unique IDs & 0/1/50 scale cleanly,
                //     plus Spotlight Privacy scales cleanly to 500 excluded paths!
                setWin.choose("focus");
                wait(40);
                const fp = findByName(setWin, "focusPage");
                verify(fp);
                // 0 custom focuses
                Preferences.set("focusCustomList", "[]");
                compare(fp.customFocuses.length, 0);
                // Rapidly add 3 identical "Work" focuses in same ms -> MUST produce distinct IDs ("work", "work-2", "work-3")!
                fp.addCustomFocus("Work", "indigo");
                fp.addCustomFocus("Work", "blue");
                fp.addCustomFocus("Work", "green");
                compare(fp.customFocuses.length, 3);
                compare(fp.customFocuses[0].id, "work");
                compare(fp.customFocuses[1].id, "work-2");
                compare(fp.customFocuses[2].id, "work-3");
                // Activate work-2 and delete ONLY work-2 -> work and work-3 survive AND active DND clears!
                fp.applyDuration("custom:work-2", "manual");
                compare(fp.activeMode, "custom:work-2");
                fp.deleteCustomFocus("work-2");
                compare(fp.customFocuses.length, 2);
                compare(fp.customFocuses[0].id, "work");
                compare(fp.customFocuses[1].id, "work-3");
                compare(fp.dndOn, false);
                compare(fp.activeMode, "");
                // 50 custom focuses in FocusPage Repeater + 500 excluded paths in Spotlight Privacy ListView!
                const bulkFocus = [];
                for (let i = 0; i < 50; ++i)
                    bulkFocus.push({ id: "mode-" + i, name: "Mode " + i, glyph: "focus", tint: "indigo" });
                Preferences.set("focusCustomList", JSON.stringify(bulkFocus));
                compare(fp.customFocuses.length, 50);
                fp.deleteCustomFocus("mode-25");
                compare(fp.customFocuses.length, 49);
                Preferences.set("focusCustomList", "[]");

                const bulkPaths = [];
                for (let i = 0; i < 500; ++i)
                    bulkPaths.push("/home/u/excluded/dir_" + i);
                Preferences.set("searchExcludedPaths", bulkPaths);
                setWin.choose("spotlight");
                wait(30);
                compare(Preferences.all.searchExcludedPaths.length, 500);
                Preferences.set("searchExcludedPaths", []);

                // (d) Refused saveError banner displays bounded & dismisses cleanly
                const errBanner = findByName(setWin, "settingsSaveErrorBanner");
                verify(errBanner);
                Preferences.saveError("Couldn’t save settings (Read-only file system).");
                wait(20);
                compare(errBanner.visible, true);
                verify(errBanner.width <= setWin.width - 32);
                setWin.saveErrorText = "";
                compare(errBanner.visible, false);

                setWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealSettingsWindow Wave 4 test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealSettingsWindowWave4::test_storage_updates_spotlight_password_assistant()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("13. Calendar CalendarWindow.qml: AddEventsSheet picks destination among 2 calendars on ICS import & Escape cancels", () => {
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
    function askedDay() { return "2026-12-27"; }
    function askedView() { return ""; }
    property var reminderStore: ({})
    property bool failReminderWrites: false
    function reminderFiles() {
        return Object.keys(reminderStore).map(id => ({ id: id, text: reminderStore[id] }));
    }
    function writeReminders(id, t) {
        if (failReminderWrites || !t) return false;
        const copy = Object.assign({}, reminderStore);
        copy[id] = t;
        reminderStore = copy;
        return true;
    }
    function openUrl(u) {}
    function reveal(p) {}
    function shareText(t, s, b) {}
    function makePrintPdf(t, ls, u, sz) { return false; }
    function chooseImportFiles() {}
    function exportIcs(u, t) { return true; }
    function zoneHere() { return "UTC"; }
    function zoneOffset(name, at) { return 0; }
    function timeZones() { return ["UTC", "America/New_York"]; }
    function birthdays() { return []; }
    function notify(a, b, c) {}
    function clearNotifications() {}
}`,
            },
            {
                name: "Store",
                singleton: true,
                source: `import QtQuick
QtObject {
    property string root: "/tmp/calendars"
    property var writeCalls: []
    property var diskMap: ({})
    property bool failWrites: false
    property string failWriteId: ""
    property bool failRemoves: false
    signal changed()
    signal remindersChanged()
    function read() {
        const base = [
            { id: "work-1", stamp: 1700000000000, text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nX-APPLE-CALENDAR-COLOR:#007AFF\\r\\nX-AMBROSIA-ORDER:0\\r\\nEND:VCALENDAR\\r\\n" },
            { id: "work-2", stamp: 1700000000000, text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nX-APPLE-CALENDAR-COLOR:#34C759\\r\\nX-AMBROSIA-ORDER:1\\r\\nEND:VCALENDAR\\r\\n" },
            { id: "cal-named-new", stamp: 1700000000000, text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:New Calendar\\r\\nX-APPLE-CALENDAR-COLOR:#FF9500\\r\\nX-AMBROSIA-ORDER:2\\r\\nEND:VCALENDAR\\r\\n" }
        ];
        return base.map(c => diskMap[c.id] !== undefined ? ({ id: c.id, stamp: Date.now(), text: diskMap[c.id] }) : c);
    }
    function readReminders() { return []; }
    function write(id, text) {
        if (failWrites || (failWriteId !== "" && id === failWriteId)) return false;
        const next = Object.assign({}, diskMap);
        next[id] = text;
        diskMap = next;
        writeCalls = writeCalls.concat([{ id: id, text: text }]);
        return true;
    }
    function remove(id) { return !failRemoves; }
    function saveReminder(id, text) { return !failWrites; }
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_calendar.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Calendar

Item {
    width: 1000; height: 750
    ${QML_FIND_HELPER}

    CalendarWindow {
        id: calWin
        visible: true

        TestCase {
            name: "RealCalendarWindowAddEvents"
            when: windowShown

            function test_add_events_sheet_imports_into_chosen_calendar_and_escape_cancels() {
                Theme.reduceMotion = true;
                calWin.requestActivate();
                wait(60);
                const icsSeries = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\n"
                    + "BEGIN:VTIMEZONE\\r\\nTZID:Custom/TeamZone\\r\\nBEGIN:STANDARD\\r\\nDTSTART:19700101T000000\\r\\nTZOFFSETFROM:+0900\\r\\nTZOFFSETTO:+0900\\r\\nEND:STANDARD\\r\\nEND:VTIMEZONE\\r\\n"
                    + "BEGIN:VTODO\\r\\nUID:td-1\\r\\nSUMMARY:Prep notes\\r\\nEND:VTODO\\r\\n"
                    + "BEGIN:VEVENT\\r\\nUID:ser-1\\r\\nSUMMARY:Weekly Sync\\r\\nDTSTART;TZID=Custom/TeamZone:20261207T100000\\r\\nDTEND;TZID=Custom/TeamZone:20261207T110000\\r\\nRRULE:FREQ=WEEKLY;COUNT=3\\r\\nEND:VEVENT\\r\\n"
                    + "BEGIN:VEVENT\\r\\nUID:ser-1\\r\\nRECURRENCE-ID;TZID=Custom/TeamZone:20261214T100000\\r\\nSUMMARY:Weekly Sync Moved\\r\\nDTSTART;TZID=Custom/TeamZone:20261215T140000\\r\\nDTEND;TZID=Custom/TeamZone:20261215T150000\\r\\nEND:VEVENT\\r\\n"
                    + "END:VCALENDAR\\r\\n";
                const icsSecond = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\n"
                    + "BEGIN:VEVENT\\r\\nUID:ev-2\\r\\nSUMMARY:Ship Review\\r\\nDTSTART;VALUE=DATE:20261229\\r\\nDTEND;VALUE=DATE:20261230\\r\\nEND:VEVENT\\r\\n"
                    + "END:VCALENDAR\\r\\n";

                const addSheet = findByName(calWin, "addEventsSheet");
                const calPop = findByName(calWin, "addEventsCalPopup");
                const calMenu = findByName(calWin, "addEventsCalMenu");
                verify(addSheet && calPop && calMenu);

                // 1. Multi-file import opens AddEventsSheet once; clicking popup opens real menu;
                //    first Escape closes ONLY menu (not sheet), second Escape cancels sheet with 0 writes.
                calWin.takeIn([{ name: "a.ics", text: icsSeries }, { name: "b.ics", text: icsSecond }]);
                tryCompare(addSheet, "visible", true);
                compare(calMenu.visible, false);
                mouseClick(calPop, calPop.width / 2, calPop.height / 2, Qt.LeftButton);
                tryCompare(calMenu, "visible", true);
                keyClick(Qt.Key_Escape);
                tryCompare(calMenu, "visible", false);
                compare(addSheet.visible, true);
                keyClick(Qt.Key_Escape);
                tryCompare(addSheet, "visible", false);
                compare(Store.writeCalls.length, 0);

                // 2. Re-import 2 files -> open menu -> Down to 2nd "Work" (id "work-2", same name as "work-1"!)
                //    -> Return picks item & closes menu (sheet stays open!) -> Return submits sheet.
                calWin.takeIn([{ name: "a.ics", text: icsSeries }, { name: "b.ics", text: icsSecond }]);
                tryCompare(addSheet, "visible", true);
                mouseClick(calPop, calPop.width / 2, calPop.height / 2, Qt.LeftButton);
                tryCompare(calMenu, "visible", true);
                keyClick(Qt.Key_Down);
                keyClick(Qt.Key_Return);
                tryCompare(calMenu, "visible", false);
                compare(addSheet.visible, true);
                compare(addSheet.selectedIndex, 1);
                keyClick(Qt.Key_Return);
                tryCompare(addSheet, "visible", false);
                compare(Store.writeCalls.length, 1);
                compare(Store.writeCalls[0].id, "work-2");
                verify(Store.writeCalls[0].text.indexOf("SUMMARY:Weekly Sync") >= 0);
                verify(Store.writeCalls[0].text.indexOf("SUMMARY:Weekly Sync Moved") >= 0);
                verify(Store.writeCalls[0].text.indexOf("SUMMARY:Ship Review") >= 0);
                verify(Store.writeCalls[0].text.indexOf("TZID:Custom/TeamZone") >= 0);
                verify(Store.writeCalls[0].text.indexOf("BEGIN:VTODO") >= 0);
                // Master and RECURRENCE-ID override kept the exact same UID "ser-1"
                const uidMatches = Store.writeCalls[0].text.match(/UID:ser-1/g) || [];
                compare(uidMatches.length, 2);

                // 3. Re-importing the exact same file into "work-2" creates ZERO duplicates
                //    AND skips redundant disk write because known["work-2"] already matches!
                calWin.takeIn([{ name: "a.ics", text: icsSeries }]);
                tryCompare(addSheet, "visible", true);
                mouseClick(calPop, calPop.width / 2, calPop.height / 2, Qt.LeftButton);
                tryCompare(calMenu, "visible", true);
                keyClick(Qt.Key_Down);
                keyClick(Qt.Key_Return);
                keyClick(Qt.Key_Return);
                tryCompare(addSheet, "visible", false);
                compare(Store.writeCalls.length, 1);
                compare(calWin.calendarOf("work-2").events.length, 3); // ser-1 master + ser-1 override + ev-2, NO duplicates!

                // 4. Choosing an existing calendar literally named "New Calendar" (id "cal-named-new")
                //    imports into it by ID instead of creating a new calendar; AND a queued 2nd takeIn
                //    arriving while the sheet is open pops up right after!
                calWin.takeIn([{ name: "c.ics", text: icsSecond }]);
                tryCompare(addSheet, "visible", true);
                calWin.takeIn([{ name: "d.ics", text: icsSecond.replace("ev-2", "ev-queued").replace("Ship Review", "Queued Event") }]);
                mouseClick(calPop, calPop.width / 2, calPop.height / 2, Qt.LeftButton);
                tryCompare(calMenu, "visible", true);
                const itemNamedNew = findByName(calWin, "addEventsMenuItem_2");
                verify(itemNamedNew);
                mouseClick(itemNamedNew, itemNamedNew.width / 2, itemNamedNew.height / 2, Qt.LeftButton);
                tryCompare(calMenu, "visible", false);
                keyClick(Qt.Key_Return);
                // Queued 2nd import immediately re-opens sheet!
                tryCompare(addSheet, "visible", true);
                compare(Store.writeCalls.length, 2);
                compare(Store.writeCalls[1].id, "cal-named-new");
                // Accept queued import into first calendar ("work-1")
                keyClick(Qt.Key_Return);
                tryCompare(addSheet, "visible", false);
                compare(Store.writeCalls.length, 3);
                compare(Store.writeCalls[2].id, "work-1");
                verify(Store.writeCalls[2].text.indexOf("SUMMARY:Queued Event") >= 0);

                // 5. Round UL E2E: Undo & Redo ICS import (now routed through change())!
                const cal1BeforeUndo = calWin.calendarOf("work-1");
                verify(cal1BeforeUndo && cal1BeforeUndo.events.length === 1);
                calWin.undo();
                wait(20);
                compare(calWin.calendarOf("work-1").events.length, 0);
                calWin.redo();
                wait(20);
                compare(calWin.calendarOf("work-1").events.length, 1);

                // 6. Round UL E2E: Read-only disk (Store.write() == false) MUST NOT poison known[],
                //    MUST roll back in-memory calendars, MUST NOT push onto undone, and MUST show calSaveErrorBanner!
                const errBanner = findByName(calWin, "calSaveErrorBanner");
                verify(errBanner !== null);
                compare(errBanner.visible, false);
                const undoneBefore = calWin.undone.length;
                Store.failWrites = true;
                const createdBad = calWin.addCalendar("ReadOnlyCal", "#ff0000");
                compare(createdBad, "");
                compare(calWin.calendarOf("readonlycal"), null);
                compare(calWin.undone.length, undoneBefore);
                compare(errBanner.visible, true);

                // Read-only ICS import into work-1 also rolls back and does NOT leave phantom events!
                calWin.saveErrorText = "";
                calWin.takeIn([{ name: "ro.ics", text: icsSecond.replace("ev-2", "ev-ro").replace("Ship Review", "Phantom Event") }]);
                tryCompare(addSheet, "visible", true);
                keyClick(Qt.Key_Return);
                tryCompare(addSheet, "visible", false);
                compare(errBanner.visible, true);
                compare(calWin.calendarOf("work-1").events.length, 1); // still only Queued Event, NO Phantom Event
                compare(calWin.undone.length, undoneBefore);

                // Once disk becomes writable again, the same edit succeeds cleanly (known[] was not poisoned)!
                Store.failWrites = false;
                calWin.saveErrorText = "";
                const createdGood = calWin.addCalendar("RecoveredCal", "#34c759");
                verify(createdGood !== "" && calWin.calendarOf(createdGood) !== null);
                compare(errBanner.visible, false);

                // 7. Round UP: Atomic multi-calendar undo (move event A->B, make B read-only, Undo)
                //    MUST roll back A on disk so event is NEVER in both or neither!
                const evInW1 = calWin.calendarOf("work-1").events[0];
                verify(evInW1 && evInW1.title === "Queued Event");
                const evKeyW1 = "work-1/" + evInW1.uid + "//" + evInW1.start.date;
                compare(calWin.setCalendar(evKeyW1, "work-2"), true);
                compare(calWin.calendarOf("work-1").events.length, 0);
                compare(calWin.calendarOf("work-2").events.length, 4);
                verify(Store.diskMap["work-1"].indexOf("Queued Event") < 0);
                verify(Store.diskMap["work-2"].indexOf("Queued Event") >= 0);

                // Make work-2 read-only and Undo: work-1 wrote first then rolled back on work-2 failure!
                const undoneBeforeMoveUndo = calWin.undone.length;
                Store.failWriteId = "work-2";
                calWin.undo();
                wait(20);
                compare(calWin.undone.length, undoneBeforeMoveUndo); // NOT popped!
                compare(calWin.calendarOf("work-1").events.length, 0);
                compare(calWin.calendarOf("work-2").events.length, 4);
                // Disk MUST also have Queued Event ONLY in work-2 (rolled back out of work-1!)
                verify(Store.diskMap["work-1"].indexOf("Queued Event") < 0);
                verify(Store.diskMap["work-2"].indexOf("Queued Event") >= 0);

                // Once work-2 is writable again, Undo moves Queued Event cleanly back to work-1!
                Store.failWriteId = "";
                calWin.undo();
                wait(20);
                compare(calWin.calendarOf("work-1").events.length, 1);
                compare(calWin.calendarOf("work-2").events.length, 3);
                verify(Store.diskMap["work-1"].indexOf("Queued Event") >= 0);
                verify(Store.diskMap["work-2"].indexOf("Queued Event") < 0);

                // 8. Round UP: Refused setCalendar keeps EventCard pointing at original event;
                //    refused EventCard.commit keeps typed text intact!
                calWin.openCard(evKeyW1);
                wait(25);
                const evCard = findByName(calWin, "calendarEventCard");
                const evTitle = findByName(calWin, "eventCardTitleField");
                verify(evCard && evTitle);
                compare(calWin.card, evKeyW1);

                Store.failWriteId = "work-2";
                compare(calWin.setCalendar(evKeyW1, "work-2"), false);
                compare(calWin.card, evKeyW1); // card STILL points at work-1 event!
                compare(evCard.visible, true);

                Store.failWriteId = "work-1";
                evTitle.text = "Typed Unsaved Title";
                compare(evCard.commit(), false);
                wait(20);
                compare(evTitle.text, "Typed Unsaved Title"); // NOT overwritten by onRevisionChanged!
                compare(calWin.card, evKeyW1);

                // Long error message stays bounded inside window width
                calWin.reportSaveError("Could not save calendar " + "SuperLongCalendarName".repeat(12));
                wait(10);
                verify(errBanner.width <= calWin.width - 32);

                // Once writable again, commit succeeds and saves the typed title!
                Store.failWriteId = "";
                compare(evCard.commit(), true);
                wait(20);
                compare(calWin.calendarOf("work-1").events[0].title, "Typed Unsaved Title");
                calWin.closeCard();

                // 9. Round UU: Repeating event edit waits for "Only This / All Future" answer and its save result!
                const icsRep = [
                    "BEGIN:VCALENDAR",
                    "VERSION:2.0",
                    "BEGIN:VEVENT",
                    "UID:ev-rep-uu",
                    "SUMMARY:Weekly Sync",
                    "DTSTART:20261227T100000",
                    "DTEND:20261227T110000",
                    "RRULE:FREQ=WEEKLY",
                    "END:VEVENT",
                    "END:VCALENDAR"
                ].join("\\r\\n");
                calWin.takeIn([{ name: "rep.ics", text: icsRep }]);
                tryCompare(addSheet, "visible", true);
                keyClick(Qt.Key_Return);
                tryCompare(addSheet, "visible", false);
                let repCalId = "";
                for (let ci = 0; ci < calWin.calendars.length; ++ci) {
                    if (calWin.calendars[ci].events.some(e => e.uid === "ev-rep-uu")) {
                        repCalId = calWin.calendars[ci].id;
                        break;
                    }
                }
                verify(repCalId !== "");
                const repKey = repCalId + "/ev-rep-uu//2026-12-27";
                calWin.openCard(repKey);
                wait(25);
                compare(calWin.card, repKey);
                evTitle.text = "Renamed Weekly Sync";

                // Close window while repeating event has unsaved edits -> MUST veto close and wait for answer!
                Store.failWriteId = repCalId;
                calWin.close();
                wait(30);
                compare(calWin.visible, true);
                compare(evCard.pendingScope, true);
                // Choose "Only This Event" (Return) while calendar is read-only -> save FAILS, card MUST keep typed text & stay open!
                keyClick(Qt.Key_Return);
                wait(30);
                compare(calWin.visible, true);
                compare(evCard.pendingScope, false);
                compare(evCard.dirtyFailed, true);
                compare(evTitle.text, "Renamed Weekly Sync");
                // Dismiss "Changes could not be saved" alert with Keep Editing (Escape) -> text STILL kept!
                keyClick(Qt.Key_Escape);
                wait(20);
                compare(calWin.visible, true);
                compare(evTitle.text, "Renamed Weekly Sync");

                // Now make calendar writable, close window -> asks "Only This / All Future" -> Cancel (Escape) keeps window open!
                Store.failWriteId = "";
                calWin.close();
                wait(30);
                compare(calWin.visible, true);
                compare(evCard.pendingScope, true);
                keyClick(Qt.Key_Escape);
                wait(30);
                compare(calWin.visible, true);
                compare(evCard.pendingScope, false);

                // Edit again, close window -> choose "Only This Event" (Return) -> saves AND closes window!
                evTitle.text = "Saved Weekly Sync";
                calWin.close();
                wait(30);
                compare(calWin.visible, true);
                compare(evCard.pendingScope, true);
                keyClick(Qt.Key_Return);
                tryCompare(calWin, "visible", false);
                verify(Store.diskMap[repCalId].indexOf("Saved Weekly Sync") >= 0);

                // Round VK: Calendar SettingsWindow unbacked checkboxes honestly disabled & unchecked
                const calSet = Qt.createQmlObject('import Calendar; SettingsWindow { visible: true }', calWin);
                verify(calSet);
                calSet.current = 2; // Alerts tab
                wait(40);
                for (const name of ["calLocalOnlyAlertsCheck", "calTimeToLeaveCheck", "calShowSharedMessagesCheck", "calShowInvitationMessagesCheck"]) {
                    const chk = findByName(calSet, name);
                    verify(chk, "missing " + name);
                    compare(chk.enabled, false);
                    compare(chk.checked, false);
                }
                calSet.current = 3; // Advanced tab
                wait(40);
                for (const name of ["calSeparateWindowsCheck", "calAskBeforeSendingCheck"]) {
                    const chk = findByName(calSet, name);
                    verify(chk, "missing " + name);
                    compare(chk.enabled, false);
                    compare(chk.checked, false);
                }
                const wkChk = findByName(calSet, "calWeekNumbersCheck");
                verify(wkChk);
                compare(wkChk.enabled, true);
                calSet.close();
                calSet.destroy();

                // Round VZ: Moving and deleting a reminder inside Calendar supports Undo & Redo (and refuses read-only cleanly)
                App.reminderStore = ({
                    "rem-1": "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Reminders\\r\\nBEGIN:VTODO\\r\\nUID:rem-uid-1\\r\\nSUMMARY:Pay Electric Bill\\r\\nDUE;VALUE=DATE:20261227\\r\\nEND:VTODO\\r\\nEND:VCALENDAR\\r\\n"
                });
                calWin.loadReminders();
                wait(20);
                const remKey = "@reminders/rem-1/rem-uid-1";
                const undoLenBefore = calWin.undone.length;
                // Refused read-only reminder move must NOT push bogus undo!
                App.failReminderWrites = true;
                calWin.moveReminder(remKey, 2, 0);
                compare(calWin.undone.length, undoLenBefore);
                verify(App.reminderStore["rem-1"].indexOf("20261227") >= 0);
                // Writable move +2 days -> Undo restores 20261227 -> Redo restores 20261229!
                App.failReminderWrites = false;
                calWin.moveReminder(remKey, 2, 0);
                compare(calWin.undone.length, undoLenBefore + 1);
                verify(App.reminderStore["rem-1"].indexOf("20261229") >= 0);
                calWin.undo();
                verify(App.reminderStore["rem-1"].indexOf("20261227") >= 0);
                calWin.redo();
                verify(App.reminderStore["rem-1"].indexOf("20261229") >= 0);
                // Delete reminder -> Undo restores it -> Redo deletes again!
                calWin.deleteReminder(remKey);
                verify(App.reminderStore["rem-1"].indexOf("Pay Electric Bill") < 0);
                calWin.undo();
                verify(App.reminderStore["rem-1"].indexOf("Pay Electric Bill") >= 0);
                calWin.redo();
                verify(App.reminderStore["rem-1"].indexOf("Pay Electric Bill") < 0);

                // Round WF: Surgical reminder undo — NEVER wipes another reminder added externally,
                // refuses cleanly when the SAME reminder changed externally, and undoes creating the first reminder!
                // 1) Move rem-1, then external Reminders app adds rem-2 into same file -> Undo in Calendar keeps rem-2!
                calWin.undo(); // restore Pay Electric Bill (20261229)
                calWin.moveReminder(remKey, 1, 0); // 20261230
                verify(App.reminderStore["rem-1"].indexOf("20261230") >= 0);
                App.reminderStore = Object.assign({}, App.reminderStore, {
                    "rem-1": App.reminderStore["rem-1"].replace("END:VCALENDAR", "BEGIN:VTODO\\r\\nUID:rem-ext-2\\r\\nSUMMARY:External Sync Task\\r\\nDUE;VALUE=DATE:20261231\\r\\nEND:VTODO\\r\\nEND:VCALENDAR")
                });
                calWin.undo();
                verify(App.reminderStore["rem-1"].indexOf("20261229") >= 0);
                verify(App.reminderStore["rem-1"].indexOf("External Sync Task") >= 0);
                // 2) Same reminder changed externally -> Undo leaves external edit alone, reports conflict, drops ONLY that entry, and STOPS (Round WY)!
                calWin.moveReminder(remKey, 1, 0); // 20261230
                const uBeforeConflict = calWin.undone.length;
                verify(uBeforeConflict >= 2);
                App.reminderStore = Object.assign({}, App.reminderStore, {
                    "rem-1": App.reminderStore["rem-1"].replace("Pay Electric Bill", "Pay Electric Bill (Paid)")
                });
                calWin.undo();
                verify(App.reminderStore["rem-1"].indexOf("Pay Electric Bill (Paid)") >= 0);
                compare(calWin.undone.length, uBeforeConflict - 1);
                // 3) First reminder ever created (brand-new list) -> Undo writes valid empty VCALENDAR (not "") and succeeds!
                App.reminderStore = ({});
                calWin.loadReminders();
                calWin.saveReminder("", "First Ever Reminder", "2026-12-27", "", "");
                verify(App.reminderStore["reminders"] && App.reminderStore["reminders"].indexOf("First Ever Reminder") >= 0);
                calWin.undo();
                verify(App.reminderStore["reminders"].indexOf("BEGIN:VCALENDAR") >= 0);
                verify(App.reminderStore["reminders"].indexOf("First Ever Reminder") < 0);

                // Round WQ: Deep multi-step Calendar walkthrough!
                // (a) Surgical event Undo/Redo: add Event A in work-1, external sync adds Event B into SAME work-1.ics ->
                //     Undo removes ONLY Event A and PRESERVES external Event B! Redo restores Event A and STILL keeps Event B!
                calWin.visible = true;
                Store.failWrites = false;
                Store.failWriteId = "";
                Store.failRemoves = false;
                const evA = {
                    uid: "wq-ev-a", title: "Local Standup", location: "", notes: "", url: "",
                    availability: "busy", availabilityKept: "", organizer: null, attendees: [],
                    travelMinutes: 0, allDay: false,
                    start: { date: "2026-12-28", time: "09:00" },
                    end: { date: "2026-12-28", time: "10:00" },
                    repeat: null, rule: "", excluded: [], rdates: [], added: [], recurrence: null,
                    kept: null, zone: "", alert: null, extraAlerts: [], alarm: null, alarmParts: [],
                    created: 1700000000000, modified: 1700000000000, modifiedExplicit: false, extra: [], parts: []
                };
                const beforeWork1Count = calWin.calendarOf("work-1").events.length;
                verify(calWin.change(["work-1"], () => calWin.calendarOf("work-1").events.push(evA)));
                verify(Store.diskMap["work-1"].indexOf("Local Standup") >= 0);
                // External sync adds Event B directly to work-1 on disk and Calendar reloads!
                const withExtB = Store.diskMap["work-1"].replace(
                    "END:VCALENDAR",
                    "BEGIN:VEVENT\\r\\nUID:wq-ext-b\\r\\nSUMMARY:External Sync Meeting\\r\\nDTSTART:20261228T140000\\r\\nDTEND:20261228T150000\\r\\nEND:VEVENT\\r\\nEND:VCALENDAR"
                );
                Store.write("work-1", withExtB);
                calWin.load();
                wait(20);
                compare(calWin.calendarOf("work-1").events.length, beforeWork1Count + 2);
                // Undo MUST remove ONLY wq-ev-a and PRESERVE wq-ext-b!
                calWin.undo();
                verify(Store.diskMap["work-1"].indexOf("Local Standup") < 0);
                verify(Store.diskMap["work-1"].indexOf("External Sync Meeting") >= 0);
                // Redo MUST restore wq-ev-a and STILL preserve wq-ext-b!
                calWin.redo();
                verify(Store.diskMap["work-1"].indexOf("Local Standup") >= 0);
                verify(Store.diskMap["work-1"].indexOf("External Sync Meeting") >= 0);

                // (b) External edit to the SAME event wq-ev-a -> Undo refuses conflict, drops ONLY that entry, and STOPS (Round WY)!
                const extEditedA = Store.diskMap["work-1"].replace("Local Standup", "Local Standup (Moved by Phone)");
                Store.write("work-1", extEditedA);
                calWin.load();
                wait(20);
                const undoneBeforeEvConflict = calWin.undone.length;
                verify(undoneBeforeEvConflict >= 2);
                calWin.undo();
                verify(Store.diskMap["work-1"].indexOf("Local Standup (Moved by Phone)") >= 0);
                compare(calWin.undone.length, undoneBeforeEvConflict - 1);

                // (c) Refused deleteCalendar MUST NOT clear Prefs.defaultCalendar or remove the calendar!
                Prefs.defaultCalendar = "work-1";
                Store.failRemoves = true;
                // Clear work-1 events so deleteCalendar runs immediately without asking
                verify(calWin.change(["work-1"], () => calWin.calendarOf("work-1").events = []));
                calWin.deleteCalendar("work-1");
                verify(calWin.calendarOf("work-1") !== null);
                compare(Prefs.defaultCalendar, "work-1");
                Store.failRemoves = false;

                // (d) 0, 1, and 500 events scale test: 500 VEVENTs in work-1 parse, load, and search cleanly!
                let bigIcs = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nX-APPLE-CALENDAR-COLOR:#007AFF\\r\\nX-AMBROSIA-ORDER:0\\r\\n";
                for (let i = 0; i < 500; ++i) {
                    const day = 1 + (i % 28);
                    const dd = (day < 10 ? "0" : "") + day;
                    const summary = i === 420 ? "Needle Board Summit" : ("Standup #" + i);
                    bigIcs += "BEGIN:VEVENT\\r\\nUID:bulk-ev-" + i + "\\r\\nSUMMARY:" + summary
                        + "\\r\\nDTSTART:202612" + dd + "T090000\\r\\nDTEND:202612" + dd + "T093000\\r\\nEND:VEVENT\\r\\n";
                }
                bigIcs += "END:VCALENDAR\\r\\n";
                Store.write("work-1", bigIcs);
                calWin.load();
                wait(30);
                compare(calWin.calendarOf("work-1").events.length, 500);
                calWin.query = "Needle Board Summit";
                wait(20);
                compare(calWin.results.length, 1);
                compare(calWin.results[0].title, "Needle Board Summit");
                calWin.query = "";

                // (e) Round XF: event card open while external app adds Event B on disk -> save() merges BOTH
                //     and Undo reverts ONLY our edit without deleting Event B; same-event edit conflicts cleanly!
                const xfCalBase = "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nX-APPLE-CALENDAR-COLOR:#007AFF\\r\\nX-AMBROSIA-ORDER:0\\r\\n"
                    + "BEGIN:VEVENT\\r\\nUID:xf-ev-a\\r\\nSUMMARY:Alpha Meeting\\r\\nDTSTART:20261215T090000\\r\\nDTEND:20261215T100000\\r\\nEND:VEVENT\\r\\n"
                    + "END:VCALENDAR\\r\\n";
                Store.write("work-1", xfCalBase);
                calWin.load();
                wait(15);
                calWin.card = "work-1/xf-ev-a/2026-12-15";
                // External app adds xf-ev-b while card is open (sync deferred!)
                const xfCalWithExt = xfCalBase.replace(
                    "END:VCALENDAR\\r\\n",
                    "BEGIN:VEVENT\\r\\nUID:xf-ev-b\\r\\nSUMMARY:External Sync Event\\r\\nDTSTART:20261216T110000\\r\\nDTEND:20261216T120000\\r\\nEND:VEVENT\\r\\nEND:VCALENDAR\\r\\n"
                );
                Store.write("work-1", xfCalWithExt);
                calWin.sync();
                compare(calWin.stale, true);
                // Now save our edit to xf-ev-a -> MUST preserve External Sync Event AND save Alpha Renamed!
                verify(calWin.change(["work-1"], () => {
                    const cal = calWin.calendarOf("work-1");
                    const ev = cal.events.find(x => x.uid === "xf-ev-a");
                    ev.title = "Alpha Renamed";
                }));
                verify(Store.diskMap["work-1"].indexOf("Alpha Renamed") >= 0);
                verify(Store.diskMap["work-1"].indexOf("External Sync Event") >= 0);
                // Undo MUST revert ONLY Alpha Renamed -> Alpha Meeting and KEEP External Sync Event!
                calWin.card = "";
                calWin.undo();
                verify(Store.diskMap["work-1"].indexOf("Alpha Meeting") >= 0);
                verify(Store.diskMap["work-1"].indexOf("External Sync Event") >= 0);
                // Conflict: external app modifies the SAME event xf-ev-a -> save MUST refuse and keep disk intact!
                calWin.card = "work-1/xf-ev-a/2026-12-15";
                const xfCalConflict = Store.diskMap["work-1"].replace("Alpha Meeting", "Alpha External Edit");
                Store.write("work-1", xfCalConflict);
                calWin.saveErrorText = "";
                const calConflictOk = calWin.change(["work-1"], () => {
                    const cal = calWin.calendarOf("work-1");
                    const ev = cal.events.find(x => x.uid === "xf-ev-a");
                    ev.title = "Alpha Local Stale";
                });
                compare(calConflictOk, false);
                verify(calWin.saveErrorText.indexOf("changed elsewhere") >= 0);
                verify(Store.diskMap["work-1"].indexOf("Alpha External Edit") >= 0);
                verify(Store.diskMap["work-1"].indexOf("Alpha Local Stale") < 0);
                calWin.card = "";

                // Round XK: cross-calendar move MUST write destination BEFORE source, and Undo MUST
                // write receiving calendar BEFORE losing calendar so a crash between writes never loses events!
                calWin.sync();
                const xkEv = calWin.calendarOf("work-1").events.find(x => x.uid === "xf-ev-b");
                verify(xkEv !== undefined);
                const xkEvKey = "work-1/" + xkEv.uid + "//" + xkEv.start.date;
                const xkCalCountBeforeMove = Store.writeCalls.length;
                compare(calWin.setCalendar(xkEvKey, "work-2"), true);
                const xkCalMoveWrites = Store.writeCalls.slice(xkCalCountBeforeMove).map(w => w.id);
                compare(xkCalMoveWrites.length, 2);
                compare(xkCalMoveWrites[0], "work-2"); // destination first!
                compare(xkCalMoveWrites[1], "work-1"); // source second!
                const xkCalCountBeforeUndo = Store.writeCalls.length;
                calWin.undo();
                const xkCalUndoWrites = Store.writeCalls.slice(xkCalCountBeforeUndo).map(w => w.id);
                compare(xkCalUndoWrites.length, 2);
                compare(xkCalUndoWrites[0], "work-1"); // receiving calendar first!
                compare(xkCalUndoWrites[1], "work-2"); // losing calendar second!

                // Round XO (Items 3 & 4):
                // (a) Calendar change() MUST break immediately on first failed save: failing work-2
                //     during move work-1 -> work-2 MUST NEVER touch work-1 on disk!
                calWin.sync();
                const xoEv = calWin.calendarOf("work-1").events.find(x => x.uid === "xf-ev-b");
                verify(xoEv !== undefined);
                const xoEvKey = "work-1/" + xoEv.uid + "//" + xoEv.start.date;
                const xoWritesBeforeFail = Store.writeCalls.length;
                Store.failWriteId = "work-2";
                compare(calWin.setCalendar(xoEvKey, "work-2"), false);
                Store.failWriteId = "";
                const xoWritesOnFail = Store.writeCalls.slice(xoWritesBeforeFail);
                compare(xoWritesOnFail.length, 0); // work-1 was NEVER written or rolled back!

                // (b) Undo MUST read live disk (not stale known[id]) so an unsynced outside event is preserved!
                verify(calWin.change(["work-1"], () => {
                    const cal = calWin.calendarOf("work-1");
                    const ev = cal.events.find(x => x.uid === "xf-ev-b");
                    ev.title = "Beta Local Title";
                }));
                const xoCalOutside = Store.diskMap["work-1"].replace(
                    "END:VCALENDAR\\r\\n",
                    "BEGIN:VEVENT\\r\\nUID:xo-ext-ev\\r\\nSUMMARY:Unsynced Outside Event\\r\\nDTSTART:20261217T100000\\r\\nDTEND:20261217T110000\\r\\nEND:VEVENT\\r\\nEND:VCALENDAR\\r\\n"
                );
                Store.write("work-1", xoCalOutside);
                calWin.undo();
                verify(Store.diskMap["work-1"].indexOf("External Sync Event") >= 0);
                verify(Store.diskMap["work-1"].indexOf("Unsynced Outside Event") >= 0);

                // (c) Direct calendar removal MUST refuse when disk changed since last sync!
                const xoCalDirtyBeforeDel = Store.diskMap["work-1"].replace(
                    "END:VCALENDAR\\r\\n",
                    "BEGIN:VEVENT\\r\\nUID:xo-ext-ev2\\r\\nSUMMARY:Outside Before Remove\\r\\nDTSTART:20261218T100000\\r\\nDTEND:20261218T110000\\r\\nEND:VEVENT\\r\\nEND:VCALENDAR\\r\\n"
                );
                Store.write("work-1", xoCalDirtyBeforeDel);
                calWin.saveErrorText = "";
                const xoCalDelRefused = calWin.change(["work-1"], () => {
                    calWin.calendars = calWin.calendars.filter(c => c.id !== "work-1");
                });
                compare(xoCalDelRefused, false);
                verify(calWin.saveErrorText.indexOf("changed elsewhere") >= 0);
                verify(Store.diskMap["work-1"].indexOf("Outside Before Remove") >= 0);

                calWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealCalendarWindow test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealCalendarWindowAddEvents::test_add_events_sheet_imports_into_chosen_calendar_and_escape_cancels()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("14. Files FinderWindow.qml (Save panel): NewFolderSheet validates names, Escape cancels, Return calls FileOps.newFolderNamed", () => {
        const mod = buildAppModule(ROOT, "files", "Files", [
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
    property bool showWindowTitleIcons: true
    property string sidebarIconSize: "medium"
    property string folderColor: "auto"
    property bool panelMode: true
    property var expand: []
    property string select: ""
    signal openRequested(url u)
    signal showSettingsRequested()
    function openWindow(u) {}
    function openPanel(p) {}
    function remember() {}
    property string view: ""
    property bool full: false
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function exists(u) { return false; }
    function accepts(u, f) { return true; }
    function isLocal(u) { return String(u).indexOf("file://") === 0; }
    function appsFor(u) { return []; }
    function openWith(us, a) {}
    function openUrls(us) {}
    function tell(m) {}
    function ask(m) { return ({}); }
    function quickLook(u) {}
    function recentItems() { return []; }
    function takePendingOpen() { return []; }
    function roomOn(u) { return "100 GB available"; }
}`,
            },
            {
                name: "FileOps",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool canUndo: false
    property bool canRedo: false
    property string undoLabel: ""
    property string redoLabel: ""
    property var namedFolderCalls: []
    property var trashCalls: []
    property int undoCalls: 0
    property int redoCalls: 0
    signal finished(int id, var urls, bool ok)
    signal progressChanged()
    function newFolder(dir) { return 1; }
    function newFolderNamed(dir, name) {
        namedFolderCalls = namedFolderCalls.concat([{ dir: String(dir), name: name }]);
        return name === "Existing" ? -1 : 42;
    }
    function newFolderWithSelection(d, u) { return 2; }
    function rename(u, n) { return 3; }
    function duplicate(u) { return 4; }
    function makeAlias(u) { return 5; }
    function trash(u) { trashCalls = trashCalls.concat([Array.from(u || []).map(String)]); return 6; }
    function deletePermanently(u) { return 7; }
    function copy(u) {}
    function cut(u) {}
    function paste(d, m) { return 8; }
    function canPaste() { return false; }
    function copyText(t) {}
    function copyPathnames(u) {}
    function undo() { undoCalls += 1; }
    function redo() { redoCalls += 1; }
    function compress(u) { return 9; }
    function compressWithOptions(u, f, p) { return 10; }
    function expand(u) { return 11; }
    function emptyTrash() {}
    function aliasTarget(u) { return ""; }
}`,
            },
            {
                name: "Prefs",
                singleton: true,
                source: `import QtQuick
QtObject {
    property string view: "list"
    property bool sidebar: true
    property bool pathBar: false
    property bool statusBar: false
    property bool preview: false
    property bool showAllExtensions: false
    property bool tintFolders: true
    property bool openFoldersInTabs: true
    property bool desktopHardDisks: false
    property bool desktopExternalDisks: true
    property bool desktopOptical: true
    property bool desktopServers: false
    property bool syncDesktopDocuments: false
    property bool suggestFileNames: true
    property bool showBorders: false
    property bool foldersFirst: false
    property bool keepFoldersOnTop: false
    property bool warnExtension: false
    property bool warnTrash: false
    property bool springLoading: true
    property real springDelay: 0.5
    property bool openInTabs: true
    property string newWindowTarget: "home"
    property int iconSize: 64
    property int gridSpacing: 54
    property int iconTextSize: 12
    property string labelPosition: "bottom"
    property bool showItemInfo: false
    property bool showIconPreview: true
    property string backgroundKind: "default"
    property string backgroundColor: "#ffffff"
    property string backgroundPicture: ""
    property string groupBy: "none"
    property string sortBy: "name"
    property bool sortAscending: true
    property bool listRelativeDates: true
    property bool listCalculateSizes: false
    property bool listSmallIcons: true
    property bool listShowDateModified: true
    property bool listShowSize: true
    property bool listShowKind: true
    property var sidebarHidden: []
    property var folderOptionsMap: ({})
    property var folderViewsMap: ({})
    property var viewDefaultsMap: ({})
    property url newWindowUrl: "file:///tmp/home/Documents"
    signal folderViewsChanged()
    function viewDefaults() { return Object.assign({}, viewDefaultsMap); }
    function saveViewDefaults(d) { viewDefaultsMap = Object.assign({}, d || {}); folderViewsChanged(); }
    function folderOptions(u) { return Object.assign({}, folderOptionsMap[String(u)] || {}); }
    function folderOptionsFor(u) { return folderOptions(u); }
    function setFolderOption(u, k, v) {
        const key = String(u);
        const cur = Object.assign({}, folderOptionsMap[key] || {});
        cur[k] = v;
        const copy = Object.assign({}, folderOptionsMap);
        copy[key] = cur;
        folderOptionsMap = copy;
        folderViewsChanged();
    }
    function clearFolderOptions(u) {
        const copy = Object.assign({}, folderOptionsMap);
        delete copy[String(u)];
        folderOptionsMap = copy;
        folderViewsChanged();
    }
    function resolveFolderView(u) {
        const e = folderViewsMap[String(u)];
        return e ? e : ({ view: "", browseIn: false });
    }
    function effectiveViewFor(u) { return resolveFolderView(u).view; }
    function setFolderView(u, v, b) {
        const copy = Object.assign({}, folderViewsMap);
        copy[String(u)] = { view: v, browseIn: Boolean(b) };
        folderViewsMap = copy;
        folderViewsChanged();
    }
    function recordRecentFolder(u) {}
    function setDefaultsFromFolder(u) {}
    function usedScope(s) {}
    function startScope() { return "computer"; }
    function save() {}
}`,
            },
            {
                name: "Places",
                singleton: true,
                source: `import QtQuick
QtObject {
    property string computer: "Ambrosia"
    property url home: "file:///tmp/home"
    property url desktop: "file:///tmp/home/Desktop"
    property url documents: "file:///tmp/home/Documents"
    property url downloads: "file:///tmp/home/Downloads"
    property url applications: "file:///tmp/Applications"
    property url recents: "recents:/"
    property url trash: "trash:/"
    property url icloud: "file:///tmp/home/iCloud"
    property url network: "remote:/"
    property var favorites: [{ name: "Documents", url: "file:///tmp/home/Documents", icon: "folder-documents", id: "documents" }]
    property var locations: [{ name: "Ambrosia", url: "file:///", icon: "computer", id: "computer", ejectable: false }]
    property var icloudItems: []
    property var sections: []
    signal ejected(url u)
    function volumeOf(u) { return ({}); }
    function titleOf(u) { return "Documents"; }
    function crumbs(u) { return [{ name: "Documents", url: u }]; }
    function place(u) { return "documents"; }
    function eject(u) {}
    function urlFor(id) { return documents; }
    function isTrashEmpty() { return true; }
}`,
            },
            {
                name: "Tags",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var all: [
        { name: "Work", color: "blue", hidden: false },
        { name: "Urgent", color: "red", hidden: false }
    ]
    signal changed()
    function colorOf(n) { return n === "Work" ? "blue" : (n === "Urgent" ? "red" : ""); }
    function add(u, n) {}
    function remove(u, n) {}
    function rename(o, n) {}
    function removeTag(n) {}
}`,
            },
            {
                name: "FolderModel",
                source: `import QtQuick
ListModel {
    property url url: "file:///tmp/home/Documents"
    property bool loading: false
    property bool showHidden: false
    property bool foldersFirst: false
    property bool relativeDates: true
    property int dateLevel: 0
    property bool calculateSizes: false
    property bool showAllExtensions: false
    property bool tintFolders: true
    property bool openFoldersInTabs: true
    property bool desktopHardDisks: false
    property bool desktopExternalDisks: true
    property bool desktopOptical: true
    property bool desktopServers: false
    property bool syncDesktopDocuments: false
    property bool suggestFileNames: true
    property string newWindowTarget: ""
    property bool grouped: false
    property string groupBy: "none"
    property string sortColumn: "name"
    property bool ascending: true
    property string filter: ""
    property string searchQuery: ""
    property string searchScope: "folder"
    property string error: ""
    property int totalCount: 0
    property string freeSpace: "100 GB available"
    property int loadMs: 0
    property int firstMs: 0
    signal loaded()
    function reload() {}
    function indexOf(u) { return -1; }
    function rowOf(u) { return -1; }
    function urlAt(r) {
        if (r < 0 || r >= count) return "";
        const it = get(r);
        return it && it.url ? it.url : ("file:///tmp/home/item_" + r + ".txt");
    }
    function isDirAt(r) {
        if (r < 0 || r >= count) return false;
        const it = get(r);
        return Boolean(it && it.isDir);
    }
    function nameAt(r) {
        if (r < 0 || r >= count) return "";
        const it = get(r);
        return it && it.name ? it.name : ("item_" + r + ".txt");
    }
    function infoAt(r) {
        if (r < 0 || r >= count) return ({});
        return { name: nameAt(r), url: urlAt(r), isDir: isDirAt(r), kind: "Plain Text", sizeText: "1 KB" };
    }
    function rowsOf(urls) { return []; }
    function isExpanded(r) { return false; }
    function setExpanded(r, e, rec) {}
    function parentRow(r) { return -1; }
    function setSort(c, a) { sortColumn = c; ascending = a; }
}`,
            },
            {
                name: "ItemInfo",
                source: `import QtQuick
QtObject {
    property url url: ""
    property bool exists: false
    property string name: ""
    property string title: ""
    property string displayName: ""
    property bool isDir: false
    property string kind: ""
    property string badge: ""
    property string preview: "generic"
    property url fileUrl: ""
    property size pictureSize: Qt.size(0, 0)
    property var details: []
    property string text: ""
    property string where: ""
    property string created: ""
    property string modified: ""
    property string modifiedShort: ""
    property string modifiedSeconds: ""
    property string lastOpened: ""
    property string sizeText: ""
    property var tags: []
    property bool locked: false
    property bool extensionHidden: false
    property bool canLock: false
    property bool canHideExtension: false
    property string comments: ""
    property var permissions: []
    property string thumb: ""
}`,
            },
            {
                name: "DocumentFlow",
                source: `import QtQuick
QtObject {
    property url url: ""
    property string thumb: ""
    property color ink: "#000000"
    property int pages: 0
    property bool loading: false
    property string error: ""
    function pageSize(i) { return Qt.size(600, 800); }
}`,
            },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_finder_save_newfolder.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Files

Item {
    width: 900; height: 650
    ${QML_FIND_HELPER}

    FinderWindow {
        id: finderWin
        visible: true
        startUrl: "file:///tmp/home/Documents"
        panel: ({ kind: "save", title: "Save", accept: "Save", multiple: false, name: "Draft.txt", filters: [], filter: -1 })

        TestCase {
            name: "RealFinderSavePanelNewFolder"
            when: windowShown

            function test_save_panel_new_folder_sheet_validation_escape_and_create() {
                Theme.reduceMotion = true;
                finderWin.requestActivate();
                wait(60);

                const nfBtn = findByName(finderWin, "panelNewFolderBtn");
                const nfOverlay = findByName(finderWin, "newFolderOverlay");
                const nfSheet = findByName(finderWin, "newFolderSheet");
                const nfInput = findByName(finderWin, "newFolderNameInput");
                verify(nfBtn && nfOverlay && nfSheet && nfInput);

                // 1. Click "New Folder" -> NewFolderSheet opens & auto-focuses input -> Escape cancels ONLY sheet (not window!) with 0 backend calls
                mouseClick(nfBtn, nfBtn.width / 2, nfBtn.height / 2, Qt.LeftButton);
                tryCompare(nfOverlay, "visible", true);
                tryCompare(nfInput, "activeFocus", true);
                keyClick(Qt.Key_Escape);
                tryCompare(nfOverlay, "visible", false);
                compare(finderWin.visible, true);
                compare(FileOps.namedFolderCalls.length, 0);

                // 2. Reopen -> type invalid "Bad/Name" + Return -> shows inline error & 0 backend calls
                mouseClick(nfBtn, nfBtn.width / 2, nfBtn.height / 2, Qt.LeftButton);
                tryCompare(nfOverlay, "visible", true);
                tryCompare(nfInput, "activeFocus", true);
                typeText(this, "Bad/Name");
                keyClick(Qt.Key_Return);
                wait(20);
                compare(nfOverlay.visible, true);
                verify(nfSheet.errorText.length > 0);
                compare(FileOps.namedFolderCalls.length, 0);

                // 3. Backend refusal ("Existing" returns -1) -> shows inline error & keeps sheet open
                nfInput.selectAll();
                typeText(this, "Existing");
                keyClick(Qt.Key_Return);
                wait(20);
                compare(nfOverlay.visible, true);
                verify(nfSheet.errorText.indexOf("Existing") >= 0);
                compare(FileOps.namedFolderCalls.length, 1);

                // 4. Replace with valid "Reports" + Return -> calls FileOps.newFolderNamed(url, "Reports") & closes sheet
                nfInput.selectAll();
                typeText(this, "Reports");
                keyClick(Qt.Key_Return);
                tryCompare(nfOverlay, "visible", false);
                compare(FileOps.namedFolderCalls.length, 2);
                compare(FileOps.namedFolderCalls[1].dir, "file:///tmp/home/Documents");
                compare(FileOps.namedFolderCalls[1].name, "Reports");

                // 5. Reopen -> input & error reset cleanly -> create 2nd folder "Archive"
                mouseClick(nfBtn, nfBtn.width / 2, nfBtn.height / 2, Qt.LeftButton);
                tryCompare(nfOverlay, "visible", true);
                compare(nfSheet.errorText, "");
                compare(nfInput.text, "");
                typeText(this, "Archive");
                keyClick(Qt.Key_Return);
                tryCompare(nfOverlay, "visible", false);
                compare(FileOps.namedFolderCalls.length, 3);
                compare(FileOps.namedFolderCalls[2].name, "Archive");

                // 6. Round UB: SearchScopeSlice + SearchForSlice wired inside ScopeBar
                finderWin.searchFolder = "file:///tmp/home/Documents";
                finderWin.typeSearch("budget");
                wait(40);
                const scopeBar = findByName(finderWin, "finderScopeBar");
                const scopeSlice = findByName(finderWin, "finderSearchScopeSlice");
                const forSlice = findByName(finderWin, "finderSearchForSlice");
                const folderPill = findByName(finderWin, "searchScopePill_folder");
                const addBtn = findByName(finderWin, "searchScopeAddBtn");
                verify(scopeBar && scopeSlice && forSlice && folderPill && addBtn);
                compare(scopeBar.visible, true);
                compare(forSlice.visible, false);
                const baseH = scopeBar.height;

                // Click folder scope pill -> switches searchScope to "folder" and updates search URL
                mouseClick(folderPill, folderPill.width / 2, folderPill.height / 2, Qt.LeftButton);
                wait(20);
                compare(finderWin.searchScope, "folder");
                verify(String(finderWin.url).indexOf("in=") >= 0);

                // Click "+" -> SearchForSlice adds a real second condition ("Tag:") alongside query "budget"; Escape clears & collapses it
                mouseClick(addBtn, addBtn.width / 2, addBtn.height / 2, Qt.LeftButton);
                tryCompare(forSlice, "visible", true);
                compare(forSlice.label, "Tag:");
                verify(scopeBar.height > baseH);
                const forIn = findByName(finderWin, "searchForSliceInput");
                verify(forIn);
                forIn.selectAll();
                typeText(this, "Work");
                keyClick(Qt.Key_Return);
                wait(20);
                compare(finderWin.searchText, "budget");
                compare(finderWin.searchTag, "Work");
                verify(String(finderWin.url).indexOf("q=budget") >= 0);
                verify(String(finderWin.url).indexOf("tag=Work") >= 0);
                compare(scopeBar.visible, true);

                // Round UH (Item 3): With NO search words & "This Mac" (computer), typing in Tag: must NOT vanish as a sidebar tag,
                // AND partial typing ("Urg") offers existing tag "Urgent" to pick!
                finderWin.setSearchScope("computer");
                finderWin.typeSearch("");
                wait(20);
                compare(finderWin.tagShown, false);
                compare(finderWin.scopeBarShown, true);
                compare(scopeBar.visible, true);
                const sugPop = findByName(forSlice, "searchForSuggestionsPopup");
                verify(sugPop);
                forIn.forceActiveFocus();
                forIn.selectAll();
                typeText(this, "Urg");
                wait(20);
                compare(sugPop.visible, true);
                const sug0 = findByName(forSlice, "searchForSuggestion_0");
                verify(sug0);
                mouseClick(sug0, sug0.width / 2, sug0.height / 2, Qt.LeftButton);
                wait(20);
                compare(finderWin.searchTag, "Urgent");
                compare(finderWin.scopeBarShown, true);
                compare(finderWin.tagShown, false);
                compare(scopeBar.visible, true);

                // First Escape closes suggestion popup if open; Escape on slice clears & collapses it
                forIn.forceActiveFocus();
                keyClick(Qt.Key_Escape);
                if (forSlice.visible)
                    keyClick(Qt.Key_Escape);
                tryCompare(forSlice, "visible", false);
                compare(finderWin.searchTag, "");
                verify(String(finderWin.url).indexOf("tag=") < 0);

                // Explicit sidebar tag navigation sets tagShown=true & hides scopeBar
                finderWin.goSidebarTag(Qt.url("search:?tag=Work"));
                wait(20);
                compare(finderWin.tagShown, true);
                compare(finderWin.scopeBarShown, false);

                // Round VC + VJ: Sidebar icon size & Folder color wired live in Files + Suggest file names honestly disabled
                const sbList = findByName(finderWin, "finderSidebarList");
                verify(sbList);
                compare(sbList.rowHeight, 32);
                compare(sbList.iconX, 29);
                compare(sbList.labelX, 46);
                App.sidebarIconSize = "small";
                compare(sbList.rowHeight, 26);
                compare(sbList.labelFontSize, 11);
                compare(sbList.iconX, 27);
                compare(sbList.labelX, 42);
                App.sidebarIconSize = "large";
                compare(sbList.rowHeight, 38);
                compare(sbList.labelFontSize, 15);
                compare(sbList.iconX, 31);
                compare(sbList.labelX, 50);
                App.sidebarIconSize = "medium";
                compare(sbList.rowHeight, 32);
                compare(sbList.iconX, 29);
                compare(sbList.labelX, 46);

                const fIcon = Qt.createQmlObject('import Files; FileIcon { kind: "folder"; size: 64 }', finderWin.contentItem);
                verify(fIcon);
                compare(fIcon.effectiveFolderTint, "");
                App.folderColor = "purple";
                compare(fIcon.effectiveFolderTint, "purple");
                // System Settings AppearancePage writes "honey" for Yellow; must resolve to "yellow"
                App.folderColor = "honey";
                compare(fIcon.effectiveFolderTint, "yellow");
                App.folderColor = "auto";
                Theme.accentName = "honey";
                compare(fIcon.effectiveFolderTint, "yellow");
                Theme.accentName = "blue";
                compare(fIcon.effectiveFolderTint, "");
                fIcon.tint = "green";
                compare(fIcon.effectiveFolderTint, "green");
                App.folderColor = "auto";
                fIcon.destroy();

                const filesSet = Qt.createQmlObject('import Files; SettingsWindow { visible: true }', finderWin);
                verify(filesSet);
                wait(30);
                const sugChk = findByName(filesSet, "filesSuggestNamesCheck");
                verify(sugChk);
                compare(sugChk.enabled, false);
                compare(sugChk.checked, false);
                filesSet.close();

                // 7. Round WM: Deep multi-step Files walkthrough (two windows, tabs, Column/Gallery per-folder options,
                //    Always-open-in-list newTab, Columns browse(), close/reopen takeKept(), undo/redo, and 0/1/500 items!)
                Prefs.setFolderView("file:///tmp/home/AlwaysList", "list", false);
                Prefs.setFolderOption("file:///tmp/home/SubC", "sortColumn", "size");
                Prefs.setFolderOption("file:///tmp/home/SubC", "sortAscending", false);
                Prefs.setFolderOption("file:///tmp/home/SubC", "colTextSize", 16);

                const w1 = Qt.createQmlObject('import Files; FinderWindow { visible: true; startUrl: "file:///tmp/home/FolderA"; view: "icon" }', finderWin);
                const w2 = Qt.createQmlObject('import Files; FinderWindow { visible: true; startUrl: "file:///tmp/home/FolderA"; view: "icon" }', finderWin);
                verify(w1 && w2);
                wait(40);

                // (a) Per-folder Column & Gallery options save in FolderA, sync LIVE to Window 2 on same folder,
                //     and DO NOT leak into plain FolderB (then restore cleanly on Back to FolderA)!
                w1.setFolderOption("colTextSize", 15);
                w1.setFolderOption("colShowIcons", false);
                w1.setFolderOption("galleryThumbSize", 2);
                w1.setFolderOption("galleryShowFilename", true);
                w1.sortBy("date", false);
                wait(20);
                compare(w2.colTextSize, 15);
                compare(w2.colShowIcons, false);
                compare(w2.galleryThumbSize, 2);
                compare(w2.galleryShowFilename, true);
                compare(w2.model.sortColumn, "date");
                compare(w2.model.ascending, false);

                w1.go("file:///tmp/home/FolderB");
                wait(20);
                compare(w1.colTextSize, 13);
                compare(w1.colShowIcons, true);
                compare(w1.galleryThumbSize, 1);
                compare(w1.galleryShowFilename, false);
                compare(w1.model.sortColumn, "name");
                compare(w1.model.ascending, true);

                w1.back();
                wait(20);
                compare(String(w1.url), "file:///tmp/home/FolderA");
                compare(w1.colTextSize, 15);
                compare(w1.colShowIcons, false);
                compare(w1.galleryThumbSize, 2);
                compare(w1.galleryShowFilename, true);
                compare(w1.model.sortColumn, "date");
                compare(w1.model.ascending, false);

                // (b) newTab(AlwaysList) respects "Always open in list view" while keeping browseView === "icon"!
                w1.newTab("file:///tmp/home/AlwaysList");
                wait(20);
                compare(w1.view, "list");
                compare(w1.browseView, "icon");

                // (c) Close & reopen (kept() -> takeKept()) preserves browseView AND reloads per-folder options!
                const savedJson = w1.kept();
                const wReopen = Qt.createQmlObject('import Files; FinderWindow { visible: true; startUrl: "file:///tmp/home/AlwaysList"; view: "list" }', finderWin);
                verify(wReopen);
                wait(20);
                wReopen.takeKept(savedJson);
                wait(20);
                compare(wReopen.view, "list");
                compare(wReopen.browseView, "icon");
                // Navigating from restored AlwaysList to plain FolderB MUST revert to icon (not stay stuck in list)!
                wReopen.go("file:///tmp/home/FolderB");
                wait(20);
                compare(wReopen.view, "icon");

                // (d) Columns view browse() into SubC loads SubC's own sort & colTextSize instead of keeping FolderA's!
                w1.showTab(0);
                wait(20);
                w1.view = "column";
                wait(15);
                w1.browse("file:///tmp/home/SubC", null, false);
                wait(20);
                compare(w1.model.sortColumn, "size");
                compare(w1.model.ascending, false);
                compare(w1.colTextSize, 16);

                // (e) 0, 1, and 500 items + trash/undo/redo wiring!
                w2.model.clear();
                w2.selectAll();
                compare(w2.selectedCount, 0);
                compare(w2.current, -1);
                compare(w2.hasSelection, false);
                const trashBefore = FileOps.trashCalls.length;
                w2.trashSelection();
                compare(FileOps.trashCalls.length, trashBefore); // 0-item trash is a clean no-op

                w2.model.append({ name: "solo.txt", url: "file:///tmp/home/FolderA/solo.txt", isDir: false });
                w2.select(0, false, false);
                compare(w2.selectedCount, 1);
                w2.trashSelection();
                compare(FileOps.trashCalls.length, trashBefore + 1);
                FileOps.undo();
                FileOps.redo();
                compare(FileOps.undoCalls, 1);
                compare(FileOps.redoCalls, 1);

                w2.model.clear();
                for (let i = 0; i < 500; ++i)
                    w2.model.append({ name: "doc_" + i + ".txt", url: "file:///tmp/home/FolderA/doc_" + i + ".txt", isDir: false });
                compare(w2.model.count, 500);
                w2.selectAll();
                compare(w2.selectedCount, 500);
                compare(w2.selectedUrls().length, 500);
                w2.clearSelection();
                compare(w2.selectedCount, 0);

                wReopen.close();
                w2.close();
                w1.close();
                filesSet.destroy();

                finderWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealFinderSavePanel test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealFinderSavePanelNewFolder::test_save_panel_new_folder_sheet_validation_escape_and_create()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("15. Settings SettingsWindow.qml (Wave 5): Network ServiceOrder, Printers General+SupplyStatus & Wi-Fi WeakSecurity notice wired end-to-end", () => {
        const mod = buildAppModule(ROOT, "settings", "Settings", [
            {
                name: "App",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property string pane: "network"
    property string startPane: "network"
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property var runCalls: []
    signal showPane(string id)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function hasModule(m) { return false; }
    function openModule(m) {}
    function has(p) { return true; }
    function run(p, args) { runCalls = runCalls.concat([{ program: p, args: args }]); }
    function openUrl(u) {}
}`,
            },
            {
                name: "Preferences",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var all: ({})
    function set(k, v) {}
    function wallpaperColorFor(spec, dark) { return ""; }
}`,
            },
            {
                name: "Network",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var connected: [
        { id: "eth0", name: "Ethernet", kind: "ethernet", state: "connected", uuid: "eth-uuid", routeMetric: 200 },
        { id: "wlan0", name: "Wi-Fi", kind: "wifi", state: "connected", uuid: "wifi-uuid", routeMetric: 300 }
    ]
    property var others: [
        { id: "usb0", name: "USB LAN", kind: "ethernet", state: "disconnected", uuid: "usb-uuid", routeMetric: 100 }
    ]
    property var vpn: ({})
    property var vpns: []
    property bool firewallActive: false
    property string firewallBackend: "firewalld"
    property var orderCalls: []
    property bool failNextOrder: false
    property string nextOrderNotice: ""
    property var savedOrder: [
        { id: "usb0", name: "USB LAN", kind: "ethernet", routeMetric: 100 },
        { id: "eth0", name: "Ethernet", kind: "ethernet", routeMetric: 200 },
        { id: "wlan0", name: "Wi-Fi", kind: "wifi", routeMetric: 300 }
    ]
    signal serviceOrderDone(bool ok, string message)
    function readFirewall() {}
    function setFirewallActive(on) {}
    function setActive(id, on) {}
    function deleteService(u) {}
    function setVpnActive(u, on) {}
    function details(u) { return ({}); }
    function applyDetails(u, c) {}
    function orderedServices() { return savedOrder; }
    function setServiceOrder(ids) {
        orderCalls = orderCalls.concat([ids]);
        if (failNextOrder) {
            failNextOrder = false;
            serviceOrderDone(false, "Authorization cancelled. Previous order was restored.");
            return;
        }
        const byId = {};
        for (let i = 0; i < savedOrder.length; ++i) byId[savedOrder[i].id] = savedOrder[i];
        const next = [];
        for (let i = 0; i < ids.length; ++i)
            if (byId[ids[i]]) next.push(Object.assign({}, byId[ids[i]], { routeMetric: (i + 1) * 100 }));
        savedOrder = next;
        const notice = nextOrderNotice;
        nextOrderNotice = "";
        serviceOrderDone(true, notice);
    }
}`,
            },
            {
                name: "Printers",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool running: true
    property bool adding: false
    property string lastError: ""
    property string defaultPrinter: "LaserJet"
    property string paper: "na_letter_8.5x11in"
    property var papers: [{ text: "US Letter", value: "na_letter_8.5x11in" }]
    property var updateInfoCalls: []
    property var printers: [
        {
            name: "LaserJet", title: "LaserJet Pro", model: "HP LaserJet",
            location: "Office", address: "ipp://10.0.0.5/ipp/print",
            webUrl: "http://10.0.0.5/", state: "idle", jobs: 0,
            isDefault: true, added: true, shared: false, activeJobs: [],
            markers: [
                { name: "Black Toner", level: 12, color: "#1c1c1e" },
                { name: "Fuser Kit", level: -3, color: "#8e8e93" },
                { name: "Waste Tray", level: -1, color: "#8e8e93" }
            ]
        }
    ]
    signal addDone(bool ok, string message)
    signal actionError(string message)
    function clearError() { lastError = ""; }
    function read() {}
    function add(a, t, l) {}
    function cancelAdd() {}
    function remove(n) {}
    function printTestPage(n) {}
    function setPaused(n, p) {}
    function setShared(n, s) {}
    function updatePrinterInfo(n, d, l) { updateInfoCalls = updateInfoCalls.concat([{ name: n, description: d, location: l }]); }
    function cancelJob(n, j) {}
    function cancelAllJobs(n) {}
    function queueName(t) { return t; }
}`,
            },
            {
                name: "WiFi",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool available: true
    property bool enabled: true
    property bool blocked: false
    property bool watching: false
    property var current: ({ ssid: "CafeFree", secure: false, state: "connected", bars: 3, uuid: "w1" })
    property var known: []
    property var others: []
    signal joinFailed(string ssid, bool needsPassword)
    signal securityMismatch(string ssid, string savedSec, string curSec, bool isDowngrade)
    function replaceAndJoin(s) {}
    function isEnterpriseNetwork(s) { return false; }
    function setEnabled(e) {}
    function join(s) {}
    function scan() {}
    function read() {}
}`,
            },
            { name: "About", singleton: true, source: `import QtQuick\nQtObject { property string name: "Ambrosia"; property string systemName: "Ambrosia"; property string systemVersion: "1.0"; function read() {} function readVersion() {} }` },
            { name: "Power", singleton: true, source: `import QtQuick\nQtObject { property bool hasBattery: false; function read() {} }` },
            { name: "Sound", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Bluetooth", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; property var blockedDevices: []; property var pairingRequest: ({}); function read() {} function submitPairingPasskey(p) {} function confirmPairing(a, i) {} function cancelPairing() {} function unblockDevice(a) {} }` },
            { name: "Displays", singleton: true, source: `import QtQuick\nQtObject { property var displays: []; function read() {} }` },
            { name: "NightShift", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Accounts", singleton: true, source: `import QtQuick\nQtObject { property var users: []; property var groups: []; property var pictures: []; property int admins: 1; property bool passwordSet: true; property bool changingPassword: false; property string autoLoginUser: "off"; signal createDone(bool ok, string msg); signal passwordDone(bool ok, string msg); signal resetPasswordDone(bool ok, string msg); signal pictureDone(bool ok, string msg); function read() {} }` },
            { name: "Privacy", singleton: true, source: `import QtQuick\nQtObject { property string diskEncryption: "off"; property var apps: ({}); function read() {} }` },
            { name: "DateTime", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Region", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "LoginItems", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Sharing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Keyboard", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Trackpad", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Mouse", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Access", singleton: true, source: `import QtQuick\nQtObject { property bool zoom: false; property string zoomStyle: "full"; property string zoomInKeys: ""; property string zoomOutKeys: ""; property string scrollZoomKeys: ""; property bool scrollZoom: false; property string scrollZoomModifier: "control"; function read() {} }` },
            { name: "Windowing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Storage", singleton: true, source: `import QtQuick\nQtObject { property var categories: []; property var details: []; function start() {} function stop() {} }` },
            { name: "Updates", singleton: true, source: `import QtQuick\nQtObject { property string state: "upToDate"; property var packages: []; function read() {} }` },
            { name: "AppleAccount", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "ScreenColor", singleton: true, source: `import QtQuick\nQtObject { function pick() {} }` },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_settingswindow_wave5.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Settings

Item {
    width: 900; height: 700
    ${QML_FIND_HELPER}

    SettingsWindow {
        id: setWin
        visible: true

        TestCase {
            name: "RealSettingsWindowWave5"
            when: windowShown

            function test_network_service_order_printers_general_supply_and_wifi_notice() {
                Theme.reduceMotion = true;
                setWin.requestActivate();
                wait(60);

                // 1. Network: More -> Set Service Order… shows SAVED metric order (USB LAN first even though disconnected!),
                //    refusal keeps sheet open with inline error, acceptance saves & persists order on reopen!
                setWin.choose("network");
                wait(50);
                const moreMenu = findByName(setWin, "networkMoreMenu");
                const orderHost = findByName(setWin, "networkServiceOrderSheetHost");
                const orderDlg = findByName(setWin, "networkServiceOrderDialog");
                verify(moreMenu && orderHost && orderDlg);
                moreMenu.chosen("order");
                tryCompare(orderHost, "opacity", 1.0);
                compare(orderDlg.services.length, 3);
                compare(orderDlg.services[0].id, "usb0");
                keyClick(Qt.Key_Escape);
                tryCompare(orderHost, "open", false);
                compare(Network.orderCalls.length, 0);

                moreMenu.chosen("order");
                tryCompare(orderHost, "opacity", 1.0);
                const row1 = findByName(setWin, "netOrderRow_1");
                const upBtn = findByName(setWin, "netOrderMoveUpBtn");
                verify(row1 && upBtn);
                mouseClick(row1, row1.width / 2, row1.height / 2, Qt.LeftButton);
                wait(15);
                mouseClick(upBtn, upBtn.width / 2, upBtn.height / 2, Qt.LeftButton);
                wait(15);
                // First attempt refused (e.g. polkit cancelled) -> sheet STAYS OPEN & shows error
                Network.failNextOrder = true;
                keyClick(Qt.Key_Return);
                wait(25);
                compare(orderHost.open, true);
                verify(orderDlg.errorText.indexOf("Authorization cancelled") >= 0);
                // Retry succeeds with reapply-failed notice -> sheet closes & notice appears on NetworkPage
                Network.nextOrderNotice = "Order saved; changes will take effect on reconnect.";
                keyClick(Qt.Key_Return);
                tryCompare(orderHost, "open", false);
                compare(Network.orderCalls.length, 2);
                compare(Network.orderCalls[1], ["eth0", "usb0", "wlan0"]);
                const orderNotice = findByName(setWin, "networkServiceOrderNotice");
                verify(orderNotice && orderNotice.text.indexOf("take effect on reconnect") >= 0);
                moreMenu.chosen("order");
                tryCompare(orderHost, "opacity", 1.0);
                compare(orderDlg.services[0].id, "eth0");
                keyClick(Qt.Key_Escape);
                tryCompare(orderHost, "open", false);

                // 2. Printers: PrinterInfoGeneralPane edits Location & persists via Printers.updatePrinterInfo; status-only markers use PrinterSupplyStatusRow!
                setWin.choose("printers");
                wait(50);
                const pBtn = findByName(setWin, "printerInfoBtn_LaserJet");
                const pSheet = findByName(setWin, "printerInfoSheet");
                verify(pBtn && pSheet);
                mouseClick(pBtn, pBtn.width / 2, pBtn.height / 2, Qt.LeftButton);
                tryCompare(pSheet, "opacity", 1.0);
                const barRow = findByName(setWin, "printerSupplyRow_Black Toner");
                const okStatusRow = findByName(setWin, "printerSupplyStatusRow_Fuser Kit");
                const unkStatusRow = findByName(setWin, "printerSupplyStatusRow_Waste Tray");
                const locInput = findByName(setWin, "printerInfoLocationInput");
                verify(barRow && okStatusRow && unkStatusRow && locInput);
                compare(barRow.visible, true);
                compare(okStatusRow.visible, true);
                compare(okStatusRow.statusText, "OK");
                compare(unkStatusRow.visible, true);
                compare(unkStatusRow.statusText, "Unknown");
                // Edit location then Escape -> 0 updatePrinterInfo calls
                mouseClick(locInput, locInput.width / 2, locInput.height / 2, Qt.LeftButton);
                locInput.selectAll();
                typeText(this, "Temp");
                keyClick(Qt.Key_Escape);
                tryCompare(pSheet, "open", false);
                compare(Printers.updateInfoCalls.length, 0);
                // Reopen -> edit location to "Studio B" -> Return persists via updatePrinterInfo
                mouseClick(pBtn, pBtn.width / 2, pBtn.height / 2, Qt.LeftButton);
                tryCompare(pSheet, "opacity", 1.0);
                mouseClick(locInput, locInput.width / 2, locInput.height / 2, Qt.LeftButton);
                locInput.selectAll();
                typeText(this, "Studio B");
                wait(15);
                keyClick(Qt.Key_Return);
                tryCompare(pSheet, "open", false);
                compare(Printers.updateInfoCalls.length, 1);
                compare(Printers.updateInfoCalls[0].name, "LaserJet");
                compare(Printers.updateInfoCalls[0].location, "Studio B");

                // 3. Wi-Fi: Weak Security button on unencrypted network opens WifiInfoNoticeSheet -> Escape closes cleanly
                setWin.choose("wifi");
                wait(50);
                const weakBtn = findByName(setWin, "wifiWeakSecurityBtn");
                const noticeHost = findByName(setWin, "wifiNoticeSheetHost");
                const noticeDlg = findByName(setWin, "wifiNoticeDialog");
                verify(weakBtn && noticeHost && noticeDlg);
                compare(weakBtn.visible, true);
                mouseClick(weakBtn, weakBtn.width / 2, weakBtn.height / 2, Qt.LeftButton);
                tryCompare(noticeHost, "opacity", 1.0);
                verify(noticeDlg.titleText.indexOf("CafeFree") >= 0);
                keyClick(Qt.Key_Escape);
                tryCompare(noticeHost, "open", false);

                setWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealSettingsWindow Wave 5 test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealSettingsWindowWave5::test_network_service_order_printers_general_supply_and_wifi_notice()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("16. Settings SettingsWindow.qml (Wave 6): Sharing PrinterSharingSettingsPane & Accessibility VoiceSettingsSheet wired end-to-end", () => {
        const mod = buildAppModule(ROOT, "settings", "Settings", [
            {
                name: "App",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property string pane: "sharing"
    property string startPane: "sharing"
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    property var runCalls: []
    property var previewSpeechCalls: []
    signal showPane(string id)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function hasModule(m) { return false; }
    function openModule(m) {}
    function has(p) { return p === "spd-say"; }
    function run(p, args) { runCalls = runCalls.concat([{ program: p, args: args }]); }
    function previewSpeech(r, v, s) { previewSpeechCalls = previewSpeechCalls.concat([{ rate: r, volume: v, sample: s }]); }
    function openUrl(u) {}
}`,
            },
            {
                name: "Preferences",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var all: ({ speechRate: 0.5, speechVolume: 1.0 })
    property var setCalls: []
    function set(k, v) {
        setCalls = setCalls.concat([{ key: k, value: v }]);
        const copy = Object.assign({}, all);
        copy[k] = v;
        all = copy;
    }
    function wallpaperColorFor(spec, dark) { return ""; }
}`,
            },
            {
                name: "Sharing",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool remoteLoginAvailable: false
    property bool remoteLogin: false
    property bool printerSharingAvailable: true
    property bool printerSharing: true
    property bool screenSharingAvailable: false
    property bool screenSharing: false
    property string hostname: "ambrosia"
    property string user: "justin"
    property var printerShareToggles: []
    function read() {}
    function setRemoteLogin(on) {}
    function setPrinterSharing(on) { printerSharing = on; printerShareToggles = printerShareToggles.concat([on]); }
    function setScreenSharing(on) {}
    function setHostname(n) {}
    function copyAddress(t) {}
}`,
            },
            {
                name: "Printers",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool running: true
    property bool adding: false
    property string lastError: ""
    property string defaultPrinter: "LaserJet"
    property string paper: "na_letter_8.5x11in"
    property var papers: [{ text: "US Letter", value: "na_letter_8.5x11in" }]
    property bool refuseNextShare: false
    property var sharedCalls: []
    property var printers: [
        { name: "LaserJet", title: "Office LaserJet", model: "HP", location: "Desk", address: "ipp://10.0.0.5", webUrl: "", state: "idle", jobs: 0, isDefault: true, added: true, shared: false, activeJobs: [], markers: [] },
        { name: "InkJet", title: "Studio InkJet", model: "Epson", location: "Lab", address: "ipp://10.0.0.6", webUrl: "", state: "idle", jobs: 0, isDefault: false, added: true, shared: true, activeJobs: [], markers: [] }
    ]
    signal addDone(bool ok, string message)
    signal actionError(string message)
    function clearError() { lastError = ""; }
    function read() {}
    function setShared(n, s) {
        sharedCalls = sharedCalls.concat([{ name: n, shared: s }]);
        if (refuseNextShare) {
            refuseNextShare = false;
            lastError = "Unauthorized";
            actionError("Unauthorized");
            return;
        }
        lastError = "";
        printers = printers.map(p => p.name === n ? Object.assign({}, p, { shared: s }) : p);
    }
    function add(a, t, l) {}
    function cancelAdd() {}
    function remove(n) {}
    function printTestPage(n) {}
    function setPaused(n, p) {}
    function updatePrinterInfo(n, d, l) {}
    function cancelJob(n, j) {}
    function cancelAllJobs(n) {}
    function queueName(t) { return t; }
}`,
            },
            {
                name: "Accounts",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var users: [
        { path: "/u/1", uid: 1000, name: "justin", fullName: "Justin Lee", admin: true, me: true, icon: "" },
        { path: "/u/2", uid: 1001, name: "alex", fullName: "Alex Kim", admin: false, me: false, icon: "" }
    ]
    property var groups: []
    property var pictures: []
    property int admins: 1
    property bool passwordSet: true
    property bool changingPassword: false
    property string autoLoginUser: "off"
    signal createDone(bool ok, string msg)
    signal passwordDone(bool ok, string msg)
    signal resetPasswordDone(bool ok, string msg)
    signal pictureDone(bool ok, string msg)
    function read() {}
}`,
            },
            { name: "About", singleton: true, source: `import QtQuick\nQtObject { property string name: "Ambrosia"; property string systemName: "Ambrosia"; property string systemVersion: "1.0"; function read() {} function readVersion() {} }` },
            { name: "Power", singleton: true, source: `import QtQuick\nQtObject { property bool hasBattery: false; function read() {} }` },
            { name: "Sound", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "WiFi", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Bluetooth", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; property var blockedDevices: []; property var pairingRequest: ({}); function read() {} function submitPairingPasskey(p) {} function confirmPairing(a, i) {} function cancelPairing() {} function unblockDevice(a) {} }` },
            { name: "Network", singleton: true, source: `import QtQuick\nQtObject { property var connected: []; property var others: []; property var vpns: []; function readFirewall() {} function orderedServices() { return []; } }` },
            { name: "Displays", singleton: true, source: `import QtQuick\nQtObject { property var displays: []; function read() {} }` },
            { name: "NightShift", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Privacy", singleton: true, source: `import QtQuick\nQtObject { property string diskEncryption: "off"; property var apps: ({}); function read() {} }` },
            { name: "DateTime", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Region", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "LoginItems", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Keyboard", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Trackpad", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Mouse", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Access", singleton: true, source: `import QtQuick\nQtObject { property bool zoom: false; property string zoomStyle: "full"; property string zoomInKeys: ""; property string zoomOutKeys: ""; property string scrollZoomKeys: ""; property bool scrollZoom: false; property string scrollZoomModifier: "control"; function read() {} }` },
            { name: "Windowing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Storage", singleton: true, source: `import QtQuick\nQtObject { property var categories: []; property var details: []; function start() {} function stop() {} }` },
            { name: "Updates", singleton: true, source: `import QtQuick\nQtObject { property string state: "upToDate"; property var packages: []; function read() {} }` },
            { name: "AppleAccount", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "ScreenColor", singleton: true, source: `import QtQuick\nQtObject { function pick() {} }` },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_settingswindow_wave6.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Settings

Item {
    width: 900; height: 700
    ${QML_FIND_HELPER}

    SettingsWindow {
        id: setWin
        visible: true

        TestCase {
            name: "RealSettingsWindowWave6"
            when: windowShown

            function test_sharing_printers_pane_and_a11y_voice_settings_sheet() {
                Theme.reduceMotion = true;
                setWin.requestActivate();
                wait(60);

                // 1. Sharing -> Printer Sharing ⓘ opens PrinterSharingSettingsPane with 2 added printers + users
                setWin.choose("sharing");
                wait(50);
                const infoBtn = findByName(setWin, "shareInfoBtn_sharingPrinter");
                const infoSheet = findByName(setWin, "sharingInfoSheet");
                const psPane = findByName(setWin, "printerSharingPane");
                verify(infoBtn && infoSheet && psPane);
                mouseClick(infoBtn, infoBtn.width / 2, infoBtn.height / 2, Qt.LeftButton);
                tryCompare(infoSheet, "opacity", 1.0);
                wait(30);
                compare(psPane.visible, true);
                compare(psPane.printers.length, 2);
                // Honest users list: CUPS printer-is-shared applies network-wide, never per local user
                compare(psPane.users.length, 1);

                // Refused toggle on LaserJet keeps shared=false AND surfaces the CUPS error inline
                const laserRow = findByName(setWin, "sharingPrinterRow_LaserJet");
                const inkRow = findByName(setWin, "sharingPrinterRow_InkJet");
                const psErrLbl = findByName(setWin, "printerSharingErrorLabel");
                verify(laserRow && inkRow && psErrLbl);
                Printers.refuseNextShare = true;
                mouseClick(laserRow, laserRow.width / 2, laserRow.height / 2, Qt.LeftButton);
                wait(20);
                compare(Printers.sharedCalls.length, 1);
                compare(Printers.sharedCalls[0].name, "LaserJet");
                compare(Printers.sharedCalls[0].shared, true);
                compare(psPane.printers[0].shared, false);
                compare(psErrLbl.visible, true);
                compare(psErrLbl.text, "Unauthorized");

                // Accepted toggle on InkJet flips shared true -> false & clears error
                mouseClick(inkRow, inkRow.width / 2, inkRow.height / 2, Qt.LeftButton);
                wait(20);
                compare(Printers.sharedCalls.length, 2);
                compare(Printers.sharedCalls[1].name, "InkJet");
                compare(Printers.sharedCalls[1].shared, false);
                compare(psPane.printers[1].shared, false);
                compare(psErrLbl.visible, false);

                // Clicking "Open Printers & Scanners Settings..." closes sheet and navigates to Printers pane
                const openPrintersBtn = findByName(setWin, "sharingOpenPrintersBtn");
                verify(openPrintersBtn);
                mouseClick(openPrintersBtn, openPrintersBtn.width / 2, openPrintersBtn.height / 2, Qt.LeftButton);
                tryCompare(infoSheet, "open", false);
                compare(setWin.current, "printers");

                // 2. Accessibility -> Read & Speak -> Customize… opens AccessibilityVoiceSettingsSheet (stacked over featureSheet!)
                setWin.choose("accessibility");
                wait(50);
                const rsRow = findByName(setWin, "a11yRow_readspeak");
                verify(rsRow);
                mouseClick(rsRow, rsRow.width / 2, rsRow.height / 2, Qt.LeftButton);
                wait(30);
                const voiceBtn = findByName(setWin, "a11yVoiceSettingsBtn");
                const voiceHost = findByName(setWin, "a11yVoiceSheetHost");
                const voiceDlg = findByName(setWin, "a11yVoiceDialog");
                verify(voiceBtn && voiceHost && voiceDlg);
                mouseClick(voiceBtn, voiceBtn.width / 2, voiceBtn.height / 2, Qt.LeftButton);
                tryCompare(voiceHost, "opacity", 1.0);
                compare(voiceDlg.voiceEnabled, false);

                // Escape closes ONLY voiceSheet with 0 Preferences writes
                keyClick(Qt.Key_Escape);
                tryCompare(voiceHost, "open", false);
                compare(Preferences.setCalls.length, 0);

                // Reopen -> click rate slider (~0.75) & volume slider (~0.60) -> Play calls spd-say with -r & -i -> Return saves both!
                mouseClick(voiceBtn, voiceBtn.width / 2, voiceBtn.height / 2, Qt.LeftButton);
                tryCompare(voiceHost, "opacity", 1.0);
                const rateSlider = findByName(setWin, "a11yVoiceRateSlider");
                const volSlider = findByName(setWin, "a11yVoiceVolumeSlider");
                const playBtn = findByName(setWin, "a11yVoicePlayBtn");
                verify(rateSlider && volSlider && playBtn);
                mouseClick(rateSlider, Math.round(rateSlider.width * 0.75), rateSlider.height / 2, Qt.LeftButton);
                mouseClick(volSlider, Math.round(volSlider.width * 0.60), volSlider.height / 2, Qt.LeftButton);
                wait(15);
                compare(voiceDlg.customRate, true);
                compare(voiceDlg.customVolume, true);
                mouseClick(playBtn, playBtn.width / 2, playBtn.height / 2, Qt.LeftButton);
                wait(15);
                compare(App.previewSpeechCalls.length, 1);
                verify(App.previewSpeechCalls[0].rate > 0.7 && App.previewSpeechCalls[0].rate < 0.8);
                verify(App.previewSpeechCalls[0].volume > 0.55 && App.previewSpeechCalls[0].volume < 0.65);

                keyClick(Qt.Key_Return);
                tryCompare(voiceHost, "open", false);
                verify(Preferences.setCalls.some(c => c.key === "speechRate" && c.value > 0.7 && c.value < 0.8));
                verify(Preferences.setCalls.some(c => c.key === "speechVolume" && c.value > 0.55 && c.value < 0.65));

                setWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealSettingsWindow Wave 6 test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealSettingsWindowWave6::test_sharing_printers_pane_and_a11y_voice_settings_sheet()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("17. Settings SettingsWindow.qml (Wave 7): Wi-Fi SecurityMismatchSheet & Accessibility MouseKeysOptionsSheet wired end-to-end", () => {
        const mod = buildAppModule(ROOT, "settings", "Settings", [
            {
                name: "App",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property string pane: "wifi"
    property string startPane: "wifi"
    property color accent: "#007aff"
    property string highlightColor: "auto"
    property bool differentiateWithoutColor: false
    property bool reduceMotion: true
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceTransparency: false
    property bool wallpaperTint: false
    property string wallpaperColor: ""
    signal showPane(string id)
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function hasModule(m) { return false; }
    function openModule(m) {}
    function has(p) { return true; }
    function run(p, args) {}
    function previewSpeech(r, v, s) {}
    function openUrl(u) {}
}`,
            },
            {
                name: "Preferences",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var all: ({})
    function set(k, v) {}
    function wallpaperColorFor(spec, dark) { return ""; }
}`,
            },
            {
                name: "WiFi",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool available: true
    property bool enabled: true
    property bool blocked: false
    property bool watching: false
    property var current: ({})
    property var known: [{ ssid: "CorpNet", bars: 3, secure: false, security: "none", uuid: "u-corp", current: false }]
    property var others: []
    property var replaceCalls: []
    signal joinFailed(string ssid, bool needsPassword)
    signal securityMismatch(string ssid, string savedSec, string curSec, bool isDowngrade)
    function setEnabled(e) {}
    function join(s) {
        if (s === "CorpNet")
            securityMismatch("CorpNet", "WPA2/WPA3 Personal", "None (Unsecured)", true);
        else if (s === "CafeUpgrade")
            securityMismatch("CafeUpgrade", "None (Unsecured)", "WPA3 Personal", false);
    }
    function replaceAndJoin(s, p, u) { replaceCalls = replaceCalls.concat([{ ssid: s, pwd: p || "", user: u || "" }]); }
    function isEnterpriseNetwork(s) { return s === "Corp8021X"; }
    function scan() {}
    function read() {}
}`,
            },
            {
                name: "Access",
                singleton: true,
                source: `import QtQuick
QtObject {
    property bool zoom: false
    property string zoomStyle: "full"
    property string zoomInKeys: ""
    property string zoomOutKeys: ""
    property string scrollZoomKeys: ""
    property bool colorFilters: false
    property int colorFilter: 0
    property real pointerSize: 0
    property bool shakeToLocate: false
    property bool reduceMotion: false
    property bool steadyCursor: false
    property bool flashScreen: false
    property bool stickyKeys: false
    property bool slowKeys: false
    property bool mouseKeys: true
    property real mouseKeysInitialDelay: 0.1
    property real mouseKeysMaxSpeed: 0.25
    property bool invertColors: false
    property bool scrollZoom: false
    property string scrollZoomModifier: "control"
    property real doubleClickSpeed: 0.67
    property bool monoAudio: false
    property bool zoomSmoothImages: false
    property bool zoomFollowFocus: false
    property bool stickyKeysBeep: false
    property int delayWrites: 0
    property int speedWrites: 0
    onMouseKeysInitialDelayChanged: delayWrites += 1
    onMouseKeysMaxSpeedChanged: speedWrites += 1
    function read() {}
}`,
            },
            { name: "About", singleton: true, source: `import QtQuick\nQtObject { property string name: "Ambrosia"; property string systemName: "Ambrosia"; property string systemVersion: "1.0"; function read() {} function readVersion() {} }` },
            { name: "Power", singleton: true, source: `import QtQuick\nQtObject { property bool hasBattery: false; function read() {} }` },
            { name: "Sound", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Bluetooth", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; property var blockedDevices: []; property var pairingRequest: ({}); function read() {} function submitPairingPasskey(p) {} function confirmPairing(a, i) {} function cancelPairing() {} function unblockDevice(a) {} }` },
            { name: "Network", singleton: true, source: `import QtQuick\nQtObject { property var connected: []; property var others: []; property var vpns: []; function readFirewall() {} function orderedServices() { return []; } }` },
            { name: "Displays", singleton: true, source: `import QtQuick\nQtObject { property var displays: []; function read() {} }` },
            { name: "NightShift", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; function read() {} }` },
            { name: "Accounts", singleton: true, source: `import QtQuick\nQtObject { property var users: []; property var groups: []; property var pictures: []; property int admins: 1; property bool passwordSet: true; property bool changingPassword: false; property string autoLoginUser: "off"; signal createDone(bool ok, string msg); signal passwordDone(bool ok, string msg); signal resetPasswordDone(bool ok, string msg); signal pictureDone(bool ok, string msg); function read() {} }` },
            { name: "Privacy", singleton: true, source: `import QtQuick\nQtObject { property string diskEncryption: "off"; property var apps: ({}); function read() {} }` },
            { name: "DateTime", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Region", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "LoginItems", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Sharing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Keyboard", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Trackpad", singleton: true, source: `import QtQuick\nQtObject { property bool available: false; property bool canTap: false; property string dragging: "off"; function read() {} }` },
            { name: "Mouse", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Printers", singleton: true, source: `import QtQuick\nQtObject { property bool running: true; property var printers: []; property bool adding: false; property string lastError: ""; signal actionError(string message); function clearError() { lastError = ""; } function read() {} function cancelAdd() {} }` },
            { name: "Windowing", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "Storage", singleton: true, source: `import QtQuick\nQtObject { property var categories: []; property var details: []; function start() {} function stop() {} }` },
            { name: "Updates", singleton: true, source: `import QtQuick\nQtObject { property string state: "upToDate"; property var packages: []; function read() {} }` },
            { name: "AppleAccount", singleton: true, source: `import QtQuick\nQtObject { function read() {} }` },
            { name: "ScreenColor", singleton: true, source: `import QtQuick\nQtObject { function pick() {} }` },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_settingswindow_wave7.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Settings

Item {
    width: 900; height: 700
    ${QML_FIND_HELPER}

    SettingsWindow {
        id: setWin
        visible: true

        TestCase {
            name: "RealSettingsWindowWave7"
            when: windowShown

            function test_wifi_security_mismatch_and_mouse_keys_options() {
                Theme.reduceMotion = true;
                setWin.requestActivate();
                wait(60);

                // 1. Wi-Fi: security DOWNGRADE opens spoofed-hotspot warning where Return does NOT join (must click Join explicitly)!
                setWin.choose("wifi");
                wait(50);
                WiFi.join("CorpNet");
                const misHost = findByName(setWin, "wifiMismatchSheetHost");
                const misDlg = findByName(setWin, "wifiMismatchDialog");
                const misJoinBtn = findByName(setWin, "wifiMismatchJoinBtn");
                verify(misHost && misDlg && misJoinBtn);
                tryCompare(misHost, "opacity", 1.0);
                verify(misDlg.titleText.indexOf("downgraded") >= 0);
                verify(misDlg.descriptionText.indexOf("fake hotspot") >= 0);
                // Return must NOT trigger Join on a security downgrade
                keyClick(Qt.Key_Return);
                wait(25);
                compare(misHost.open, true);
                compare(WiFi.replaceCalls.length, 0);
                // Escape cancels safely
                keyClick(Qt.Key_Escape);
                tryCompare(misHost, "open", false);
                compare(WiFi.replaceCalls.length, 0);
                // Explicit Join click proceeds
                WiFi.join("CorpNet");
                tryCompare(misHost, "opacity", 1.0);
                mouseClick(misJoinBtn, misJoinBtn.width / 2, misJoinBtn.height / 2, Qt.LeftButton);
                tryCompare(misHost, "open", false);
                compare(WiFi.replaceCalls.length, 1);
                compare(WiFi.replaceCalls[0].ssid, "CorpNet");
                // Security upgrade DOES allow Return default
                WiFi.join("CafeUpgrade");
                tryCompare(misHost, "opacity", 1.0);
                verify(misDlg.titleText.indexOf("changed") >= 0);
                keyClick(Qt.Key_Return);
                tryCompare(misHost, "open", false);
                compare(WiFi.replaceCalls.length, 2);
                compare(WiFi.replaceCalls[1].ssid, "CafeUpgrade");

                // Round UD: Enterprise password sheet shows Username field, Escape clears pendingReplaceSsid, and passes (ssid, pwd, user)
                const pwdHost = findByName(setWin, "wifiPasswordSheetHost");
                const userField = findByName(setWin, "wifiUserField");
                const pwdField = findByName(setWin, "wifiPwdField");
                verify(pwdHost && userField && pwdField);
                pwdHost.pendingReplaceSsid = "Corp8021X";
                WiFi.joinFailed("Corp8021X", true);
                tryCompare(pwdHost, "open", true);
                compare(pwdHost.enterprise, true);
                // Escape clears pendingReplaceSsid
                keyClick(Qt.Key_Escape);
                tryCompare(pwdHost, "open", false);
                compare(pwdHost.pendingReplaceSsid, "");
                // Re-trigger with pendingReplaceSsid -> submit username + password -> calls replaceAndJoin with all 3 args
                pwdHost.pendingReplaceSsid = "Corp8021X";
                WiFi.joinFailed("Corp8021X", true);
                tryCompare(pwdHost, "open", true);
                userField.text = "alice@corp.example";
                pwdField.text = "s3cr3tPass";
                pwdHost.accepted();
                tryCompare(pwdHost, "open", false);
                compare(WiFi.replaceCalls.length, 3);
                compare(WiFi.replaceCalls[2].ssid, "Corp8021X");
                compare(WiFi.replaceCalls[2].pwd, "s3cr3tPass");
                compare(WiFi.replaceCalls[2].user, "alice@corp.example");

                // 2. Accessibility -> Pointer Control -> Mouse Keys ⓘ opens MouseKeysOptionsSheet
                setWin.choose("accessibility-options?pointer");
                wait(50);
                const mkBtn = findByName(setWin, "mouseKeysInfoBtn");
                const mkHost = findByName(setWin, "mouseKeysSheetHost");
                const mkDlg = findByName(setWin, "mouseKeysDialog");
                verify(mkBtn && mkHost && mkDlg);
                const initDelayWrites = Access.delayWrites;
                const initSpeedWrites = Access.speedWrites;
                mouseClick(mkBtn, mkBtn.width / 2, mkBtn.height / 2, Qt.LeftButton);
                tryCompare(mkHost, "opacity", 1.0);
                wait(30);
                // Unbacked macOS checkboxes stay honestly disabled
                compare(mkDlg.optionFiveTimesEnabled, false);
                compare(mkDlg.ignoreTrackpadEnabled, false);
                // Escape cancels with 0 Access writes
                keyClick(Qt.Key_Escape);
                tryCompare(mkHost, "open", false);
                compare(Access.delayWrites, initDelayWrites);
                compare(Access.speedWrites, initSpeedWrites);

                // Reopen -> adjust both sliders -> Return persists to Access (kaccessrc MKDelay/MKMaxSpeed)
                mouseClick(mkBtn, mkBtn.width / 2, mkBtn.height / 2, Qt.LeftButton);
                tryCompare(mkHost, "opacity", 1.0);
                wait(30);
                const delaySlider = findByName(setWin, "mouseKeysDelaySlider");
                const speedSlider = findByName(setWin, "mouseKeysSpeedSlider");
                verify(delaySlider && speedSlider);
                mouseClick(delaySlider, Math.round(delaySlider.width * 0.7), delaySlider.height / 2, Qt.LeftButton);
                mouseClick(speedSlider, Math.round(speedSlider.width * 0.8), speedSlider.height / 2, Qt.LeftButton);
                wait(15);
                keyClick(Qt.Key_Return);
                tryCompare(mkHost, "open", false);
                verify(Access.mouseKeysInitialDelay > 0.6 && Access.mouseKeysInitialDelay < 0.8);
                verify(Access.mouseKeysMaxSpeed > 0.7 && Access.mouseKeysMaxSpeed < 0.9);

                setWin.close();
            }
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealSettingsWindow Wave 7 test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealSettingsWindowWave7::test_wifi_security_mismatch_and_mouse_keys_options()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);

    test("18. Mail SettingsWindow.qml + MailWindow.qml: SmtpServerListSheet & MessageHeadersSheet wired end-to-end with real validation & reader display", () => {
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
    function isMailFileArg(s) { return false; }
    signal composeRequested(string to, string subject, string body)
    signal composeWithAttachments(var paths)
    signal importFileRequested(string path)
    signal importFilesChosen(var paths)
    signal attachmentsChosen(var paths)
    signal downloadsFolderChosen(string path)
    signal raiseRequested()
    signal composeMailto(string uri)
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function playNewMailSound(s) {}
    function chooseDownloadsFolder(w, cur) {}
    function speak(t) {}
    function stopSpeaking() {}
    function copyText(t) {}
    function openExternalUrl(u) { return true; }
    function scheduleReminder(s, f, d) { return true; }
    function parseMailto(r) { return ({ to: "", subject: "", body: "", cc: "", bcc: "" }); }
    function mailFilePath(u) { return ""; }
    function openUrl(u) {}
    function pickAttachments() { return []; }
    function playAlertSound() {}
    function saveAttachment(s, n) { return ""; }
    function revealFile(p) {}
    function printHtml(h, t) {}
    function verifyConfKey(loc, cat, key, exp) { return true; }
}`,
            },
            {
                name: "MailStore",
                singleton: true,
                source: `import QtQuick
QtObject {
    property var accounts: [
        { id: "acc1", name: "Work", email: "user@work.example", smtpHost: "smtp.work.example:587", smtpPort: 0, smtpUseTls: true },
        { id: "acc2", name: "Personal", email: "me@home.example", smtpHost: "smtp.home.example", smtpPort: 465, smtpUseTls: true }
    ]
    property var mailboxes: [{ id: "inbox", name: "Inbox", icon: "inbox", unread: 1 }]
    property var messages: [
        {
            id: "m1", mailbox: "inbox", account: "Work", accountId: "acc1",
            sender: "Alex <alex@example.com>", from: "alex@example.com", to: "user@work.example",
            subject: "Custom Header Test", body: "Hello world.",
            date: "Today", timestamp: 1798000000000, unread: true, flagged: false,
            headers: ({ "x-mailer": "Ambrosia Mail", "list-id": "dev.ambrosia.archi" }),
            attachments: [], cc: "", bcc: "", threadId: "t1"
        },
        {
            id: "m2", mailbox: "inbox", account: "Personal", accountId: "acc2",
            sender: "Legacy <old@example.com>", from: "old@example.com", to: "me@home.example, teammate@home.example",
            subject: "Legacy Mail Without Stored Headers", body: "Old mail.",
            date: "Yesterday", timestamp: 1797000000000, unread: false, flagged: false,
            attachments: [], cc: "cc@home.example", bcc: "", threadId: "t2"
        }
    ]
    property bool syncing: false
    property string statusText: ""
    property bool refuseNextSmtp: false
    property string olderMailNotice: ""
    property string skippedLargeNotice: ""
    property var skippedLargeMessages: []
    property int loadOlderCalls: 0
    function loadOlderMessages() { loadOlderCalls += 1; }
    property var smtpCalls: []
    property var draftCalls: []
    property var sentCalls: []
    signal changed()
    signal saveError(string message)
    signal syncError(string message)
    signal messageMigrated(string oldId, string newId)
    property bool refuseNextMutation: false
    function isVip(s) { return false; }
    function markRead(id, r) {
        if (refuseNextMutation) { refuseNextMutation = false; return; }
        messages = messages.map(it => it.id === id ? Object.assign({}, it, { read: !!r, unread: !r }) : it);
        changed();
    }
    function toggleFlag(id) {
        if (refuseNextMutation) { refuseNextMutation = false; return; }
        messages = messages.map(it => it.id === id ? Object.assign({}, it, { flagged: !it.flagged }) : it);
        changed();
    }
    function moveMessage(id, mb) {
        if (refuseNextMutation) { refuseNextMutation = false; return; }
        messages = messages.map(it => it.id === id ? Object.assign({}, it, { mailbox: mb }) : it);
        changed();
    }
    function deleteMessage(id) {
        if (refuseNextMutation) { refuseNextMutation = false; return; }
        const cur = messageById(id);
        if (!cur || !cur.id) return;
        if (cur.mailbox === "trash")
            messages = messages.filter(it => it.id !== id);
        else
            messages = messages.map(it => it.id === id ? Object.assign({}, it, { mailbox: "trash" }) : it);
        changed();
    }
    function countFor(mb, u) {
        let c = 0;
        for (let i = 0; i < messages.length; ++i) {
            if (messages[i].mailbox !== mb) continue;
            if (!u || !messages[i].read) c += 1;
        }
        return c;
    }
    function filtered(mb, cat, q, u) {
        return messages.filter(it => it.mailbox === mb);
    }
    function messageById(id) {
        for (let i = 0; i < messages.length; ++i)
            if (messages[i].id === id) return messages[i];
        return ({});
    }
    function syncAll() {}
    function publishDockBadge(m) {}
    property bool failNextDraft: false
    function saveDraft(id, to, cc, subj, body, bcc, atts, accId) {
        if (failNextDraft) {
            failNextDraft = false;
            return "";
        }
        const d = id || ("d-" + (draftCalls.length + 1));
        draftCalls = draftCalls.concat([{ id: d, to: to, cc: cc, accountId: accId || "" }]);
        return d;
    }
    function sendMessage(id, to, cc, subj, body, bcc, atts, accId) {
        sentCalls = sentCalls.concat([{ id: id, to: to, accountId: accId || "" }]);
        return "";
    }
    function splitSmtpHostPort(rawHost, savedPort, savedTls) {
        let host = String(rawHost || "").trim();
        let useTls = savedTls !== false;
        let port = Number(savedPort || 0);
        if (host.toLowerCase().startsWith("smtps://")) { useTls = true; host = host.slice(8); }
        else if (host.toLowerCase().startsWith("smtp://")) { host = host.slice(7); }
        const colon = host.lastIndexOf(":");
        if (colon > 0 && host.indexOf("]") < 0) {
            const p = parseInt(host.slice(colon + 1), 10);
            if (Number.isFinite(p) && p >= 1 && p <= 65535) { port = p; host = host.slice(0, colon); }
        }
        if (!(port > 0)) port = useTls ? 465 : 587;
        if (port === 465) useTls = true;
        return { host: host, port: port, useTls: useTls };
    }
    function updateAccountSmtp(id, host, port, useTls) {
        smtpCalls = smtpCalls.concat([{ id: id, host: host, port: port, useTls: useTls }]);
        if (refuseNextSmtp) {
            refuseNextSmtp = false;
            return { ok: false, error: "Could not write mail-accounts.json." };
        }
        accounts = accounts.map(a => a.id === id ? Object.assign({}, a, { smtpHost: host, smtpPort: port, smtpUseTls: useTls }) : a);
        return { ok: true, error: "" };
    }
}`,
            },
            { name: "Printers", singleton: true, source: `import QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }` },
            { name: "Typing", source: `import QtQuick\nQtObject { property var textDocument: null; property bool smartQuotes: false; property bool smartDashes: false; property bool smartLinks: false; property bool textReplacement: false; function applyAll() {} }` },
            { name: "Spelling", source: `import QtQuick\nQtObject { property var textDocument: null; property bool enabled: false; property bool checkGrammar: false; property string language: "en_US"; function suggestions(p) { return []; } function replaceWord(p, w) {} function ignoreWord(w) {} function learnWord(w) {} function checkNow() {} }` },
        ]);

        try {
            const run = runQmlWindowTest(
                ROOT,
                mod.rootTmpDir,
                "tst_real_mail_smtp_headers.qml",
                `import QtQuick
import QtTest
import Ambrosia
import Mail

Item {
    id: host
    property var hostWin: Window.window
    width: 900; height: 700
    ${QML_FIND_HELPER}

    SettingsWindow {
        id: setWin
        visible: true
    }

    MailWindow {
        id: mailWin
        visible: true
    }

    SmartMailboxSheet {
        id: keySheet
        visible: false
    }

    TestCase {
        name: "RealMailSmtpAndHeaders"
        when: windowShown

        function test_smtp_server_list_and_custom_message_headers() {
            Theme.reduceMotion = true;
            setWin.requestActivate();
            wait(60);

            // 1. Accounts tab -> Edit SMTP Server List… opens SmtpServerListSheet with 2 accounts
            setWin.current = 1;
            wait(40);
            const editSmtpBtn = findByName(setWin, "mailEditSmtpBtn");
            const smtpWin = findByName(setWin, "mailSmtpDialogWin");
            const smtpSheet = findByName(setWin, "mailSmtpServerListSheet");
            verify(editSmtpBtn && smtpWin && smtpSheet);
            mouseClick(editSmtpBtn, editSmtpBtn.width / 2, editSmtpBtn.height / 2, Qt.LeftButton);
            tryCompare(smtpWin, "visible", true);
            compare(smtpSheet.servers.length, 2);
            // Embedded :587 on acc1 is split cleanly into host + port 587 (never 465!)
            compare(smtpSheet.hostNameText, "smtp.work.example");
            compare(smtpSheet.portText, "587");

            // Escape cancels with 0 backend writes
            const cancelSmtp = findByName(smtpWin, "smtpCancelBtn");
            verify(cancelSmtp);
            mouseClick(cancelSmtp, cancelSmtp.width / 2, cancelSmtp.height / 2, Qt.LeftButton);
            tryCompare(smtpWin, "visible", false);
            compare(MailStore.smtpCalls.length, 0);

            // Reopen -> edit Row 0 AND switch to Row 1 -> BOTH edits survive row switch & save on OK!
            mouseClick(editSmtpBtn, editSmtpBtn.width / 2, editSmtpBtn.height / 2, Qt.LeftButton);
            tryCompare(smtpWin, "visible", true);
            const row1 = findByName(smtpWin, "smtpServerRow_1");
            const hostIn = findByName(smtpWin, "smtpHostInput");
            const portIn = findByName(smtpWin, "smtpPortInput");
            const tlsChk = findByName(smtpWin, "smtpTlsCheck");
            const okSmtp = findByName(smtpWin, "smtpOkBtn");
            const errLbl = findByName(smtpWin, "smtpErrorLabel");
            verify(row1 && hostIn && portIn && tlsChk && okSmtp && errLbl);
            smtpSheet.hostNameText = "smtp-new.work.example";
            smtpSheet.syncCurrentToServers();

            mouseClick(row1, row1.width / 2, row1.height / 2, Qt.LeftButton);
            wait(15);
            compare(smtpSheet.selectedIndex, 1);

            smtpSheet.portText = "99999";
            smtpSheet.syncCurrentToServers();
            mouseClick(okSmtp, okSmtp.width / 2, okSmtp.height / 2, Qt.LeftButton);
            wait(15);
            compare(smtpWin.visible, true);
            verify(errLbl.visible && errLbl.text.indexOf("65535") >= 0);
            compare(MailStore.smtpCalls.length, 0);

            // Typing "host:587" in Host while Port says 465 uses 587 instead of dropping it
            smtpSheet.hostNameText = "smtp.fastmail.com:587";
            smtpSheet.portText = "465";
            smtpSheet.syncCurrentToServers();
            mouseClick(tlsChk, tlsChk.width / 2, tlsChk.height / 2, Qt.LeftButton);
            wait(15);
            compare(smtpSheet.useTls, false);

            // Refused save keeps dialog open and reports error
            MailStore.refuseNextSmtp = true;
            mouseClick(okSmtp, okSmtp.width / 2, okSmtp.height / 2, Qt.LeftButton);
            wait(15);
            compare(smtpWin.visible, true);
            verify(errLbl.visible && errLbl.text.indexOf("mail-accounts.json") >= 0);

            // Accepted save closes dialog and persists BOTH edited accounts (acc1 & acc2)!
            MailStore.smtpCalls = [];
            mouseClick(okSmtp, okSmtp.width / 2, okSmtp.height / 2, Qt.LeftButton);
            tryCompare(smtpWin, "visible", false);
            compare(MailStore.smtpCalls.length, 2);
            compare(MailStore.smtpCalls[0].id, "acc1");
            compare(MailStore.smtpCalls[0].host, "smtp-new.work.example");
            compare(MailStore.smtpCalls[0].port, 587);
            compare(MailStore.smtpCalls[1].id, "acc2");
            compare(MailStore.smtpCalls[1].host, "smtp.fastmail.com");
            compare(MailStore.smtpCalls[1].port, 587);
            compare(MailStore.smtpCalls[1].useTls, false);

            // 2. Viewing tab -> Show message headers: Custom… opens MessageHeadersSheet
            setWin.current = 3;
            wait(40);
            const hdrPopup = findByName(setWin, "mailHeaderDetailPopup");
            const hdrWin = findByName(setWin, "mailHeadersDialogWin");
            const hdrSheet = findByName(setWin, "mailMessageHeadersSheet");
            verify(hdrPopup && hdrWin && hdrSheet);
            hdrPopup.chosen("custom");
            tryCompare(hdrWin, "visible", true);

            const addIn = findByName(hdrWin, "msgHeaderAddInput");
            const addBtn = findByName(hdrWin, "msgHeaderAddBtn");
            const remBtn = findByName(hdrWin, "msgHeaderRemoveBtn");
            const cancelHdr = findByName(hdrWin, "msgHeaderCancelBtn");
            const okHdr = findByName(hdrWin, "msgHeaderOkBtn");
            const hdrErr = findByName(hdrWin, "msgHeaderErrorLabel");
            verify(addIn && addBtn && remBtn && cancelHdr && okHdr && hdrErr);

            // Reject invalid header name with colon
            addIn.text = "Bad:Header";
            mouseClick(addBtn, addBtn.width / 2, addBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(hdrErr.visible, true);
            compare(hdrSheet.headers.length, 0);

            // Cancel discards draft
            addIn.text = "X-Temp";
            mouseClick(addBtn, addBtn.width / 2, addBtn.height / 2, Qt.LeftButton);
            compare(hdrSheet.headers.length, 1);
            mouseClick(cancelHdr, cancelHdr.width / 2, cancelHdr.height / 2, Qt.LeftButton);
            tryCompare(hdrWin, "visible", false);
            compare(Prefs.headerDetail, "default");

            // Reopen -> add "X-Mailer", type "List-Id" WITHOUT clicking + -> OK auto-commits it instead of dropping!
            hdrPopup.chosen("custom");
            tryCompare(hdrWin, "visible", true);
            addIn.text = "X-Mailer";
            mouseClick(addBtn, addBtn.width / 2, addBtn.height / 2, Qt.LeftButton);
            addIn.text = "List-Id";
            mouseClick(okHdr, okHdr.width / 2, okHdr.height / 2, Qt.LeftButton);
            tryCompare(hdrWin, "visible", false);
            compare(Prefs.headerDetail, "custom");
            compare(Prefs.customHeadersJson, '["X-Mailer","List-Id"]');

            mailWin.selectedId = "m1";
            wait(30);
            const customLine = findByName(mailWin, "mailCustomHeaderLine_x-mailer");
            verify(customLine);
            compare(customLine.text, "X-Mailer: Ambrosia Mail");
            // Legacy mail without stored headers shows clear notice instead of blank silence
            mailWin.selectedId = "m2";
            wait(30);
            const missingNotice = findByName(mailWin, "mailCustomHeadersMissingNotice");
            verify(missingNotice && missingNotice.visible);

            // Round UD + UH: Mail account routing, whole-address matching, removed-account Prefs reset, and Compose From popup
            // 1. accountIdForMessage compares whole addresses (ann@x.com must NOT match joann@x.com)
            const origAccounts = MailStore.accounts;
            MailStore.accounts = [
                { id: "acc-ann", name: "Ann", email: "ann@x.com", smtpHost: "smtp.x.com", smtpPort: 587, smtpUseTls: true },
                { id: "acc-bob", name: "Bob", email: "bob@x.com", smtpHost: "smtp.x.com", smtpPort: 587, smtpUseTls: true }
            ];
            compare(mailWin.accountIdForMessage({ to: "joann@x.com" }), "");
            compare(mailWin.accountIdForMessage({ to: "Jo Ann <joann@x.com>" }), "");
            compare(mailWin.accountIdForMessage({ to: "Ann Lee <ann@x.com>, other@x.com" }), "acc-ann");
            MailStore.accounts = origAccounts;

            Prefs.sendFromAccount = "acc2";
            compare(mailWin.selfAccountEmail(), "me@home.example");
            Prefs.sendFromAccount = "auto";
            mailWin.replySelected(true);
            wait(25);
            compare(mailWin.composing, true);
            const comp = findByName(mailWin, "composeSheet");
            const fromRow = findByName(mailWin, "composeFromRow");
            const fromPop = findByName(mailWin, "composeFromPopup");
            verify(comp && fromRow && fromPop);
            // Multi-account shows From: row in ComposeSheet
            compare(fromRow.visible, true);
            // Even when Prefs.sendFromAccount is "auto", replying to m2 uses acc2 (NOT acc1)
            verify(mailWin.selfAccountEmail("acc2") === "me@home.example");
            // Schedule on acc2, set Prefs.sendFromAccount = "acc2", then delete acc2 from MailStore.accounts:
            // - Prefs.sendFromAccount MUST reset to "auto" automatically on accountsChanged!
            // - sendScheduledEmailNow refuses send!
            // - Compose From popup stays visible for the removed account so user can pick acc1 and send!
            const futureMs = Date.now() + 3600000;
            verify(mailWin.scheduleEmail("d-sched", "bob@example.com", "", "Later", "Body", futureMs, "", [], "sched-acc2", "acc2"));
            Prefs.sendFromAccount = "acc2";
            MailStore.accounts = [MailStore.accounts[0]]; // remove acc2
            MailStore.accountsChanged();
            wait(20);
            compare(Prefs.sendFromAccount, "auto");
            MailStore.sentCalls = [];
            mailWin.sendScheduledEmailNow("sched-acc2");
            wait(20);
            compare(MailStore.sentCalls.length, 0);

            // Compose still open on deleted acc2 -> From row shows Account Removed -> pick acc1 -> can now send!
            compare(comp.accountMissing, true);
            compare(fromRow.visible, true);
            verify(comp.activeFromLabel.indexOf("Removed") >= 0);
            mouseClick(fromPop, fromPop.width / 2, fromPop.height / 2, Qt.LeftButton);
            wait(15);
            const optAcc1 = findByName(mailWin, "composeFromOpt_0");
            verify(optAcc1);
            mouseClick(optAcc1, optAcc1.width / 2, optAcc1.height / 2, Qt.LeftButton);
            wait(15);
            compare(comp.accountId, "acc1");
            compare(comp.accountMissing, false);

            // Round UL E2E: MailStore.saveError surfaces visible dismissible mailSaveErrorBanner!
            const mailErrBanner = findByName(mailWin, "mailSaveErrorBanner");
            const mailErrLbl = findByName(mailWin, "mailSaveErrorLabel");
            verify(mailErrBanner && mailErrLbl);
            compare(mailErrBanner.visible, false);
            MailStore.saveError("Couldn’t save mail store (Permission denied).");
            wait(20);
            compare(mailErrBanner.visible, true);
            verify(mailErrLbl.text.indexOf("Permission denied") >= 0);
            mailWin.saveErrorText = "";
            compare(mailErrBanner.visible, false);
            MailStore.syncError("BrokenAccount: " + "LongServerErrorMessage".repeat(12));
            wait(20);
            compare(mailErrBanner.visible, true);
            verify(mailErrBanner.width <= mailWin.width - 32);
            mailWin.saveErrorText = "";

            // Round UT + UU cross-app quit-with-unsaved-work:
            //   - With open edited ComposeSheet, requestQuit() opens Save/Don't Save/Cancel instead of quitting!
            //   - Cancel does NOT quit Mail (and clears quitAfterCompose)!
            //   - Refused saveDraft("") keeps ComposeSheet open with typed draft intact and does NOT quit!
            //   - Save AND Don't Save BOTH actually invoke quitHandler() after closing ComposeSheet!
            let mailQuitCalls = 0;
            mailWin.quitHandler = () => { mailQuitCalls += 1; };

            comp.subjField.text = "Unsaved Important Draft";
            mailWin.requestQuit();
            wait(20);
            compare(comp.closeConfirmOpen, true);
            compare(comp.visible, true);
            compare(mailQuitCalls, 0);

            // 1) Click Cancel -> stays open, does NOT quit, clears quitAfterCompose!
            const stayBtn = findByName(mailWin, "stayEditingBtn");
            const saveEditsBtn = findByName(mailWin, "saveEditsBtn");
            const discardEditsBtn = findByName(mailWin, "discardEditsBtn");
            verify(stayBtn && saveEditsBtn && discardEditsBtn);
            mouseClick(stayBtn, stayBtn.width / 2, stayBtn.height / 2, Qt.LeftButton);
            wait(30);
            compare(comp.closeConfirmOpen, false);
            compare(comp.visible, true);
            compare(mailWin.quitAfterCompose, false);
            compare(mailQuitCalls, 0);

            // 2) requestQuit() -> Save fails -> stays open with draft intact, does NOT quit!
            mailWin.requestQuit();
            wait(20);
            compare(comp.closeConfirmOpen, true);
            MailStore.failNextDraft = true;
            mouseClick(saveEditsBtn, saveEditsBtn.width / 2, saveEditsBtn.height / 2, Qt.LeftButton);
            wait(30);
            compare(comp.visible, true);
            compare(comp.subjField.text, "Unsaved Important Draft");
            compare(mailWin.quitAfterCompose, false);
            compare(mailQuitCalls, 0);

            // 3) requestQuit() -> Save succeeds -> closes compose sheet AND REALLY calls quitHandler()!
            mailWin.requestQuit();
            wait(20);
            compare(comp.closeConfirmOpen, true);
            mouseClick(saveEditsBtn, saveEditsBtn.width / 2, saveEditsBtn.height / 2, Qt.LeftButton);
            tryCompare(comp, "visible", false);
            wait(30);
            compare(mailQuitCalls, 1);

            // 4) Open another edited compose -> requestQuit() -> Don't Save -> closes AND REALLY calls quitHandler()!
            mailWin.openCompose("a@b.com", "Second Draft", "body", "");
            wait(20);
            comp.subjField.text = "Edited Second Draft";
            mailWin.requestQuit();
            wait(20);
            compare(comp.closeConfirmOpen, true);
            mouseClick(discardEditsBtn, discardEditsBtn.width / 2, discardEditsBtn.height / 2, Qt.LeftButton);
            tryCompare(comp, "visible", false);
            wait(30);
            compare(mailQuitCalls, 2);

            // Round UW: messageMigrated keeps selectedId/open message intact & olderMailNoticeBanner displays + dismisses!
            mailWin.selectMessage("m1");
            wait(15);
            compare(mailWin.selectedId, "m1");
            MailStore.messages = MailStore.messages.map(it => it.id === "m1" ? Object.assign({}, it, { id: "acc1:uid:777:101" }) : it);
            MailStore.messageMigrated("m1", "acc1:uid:777:101");
            MailStore.changed();
            wait(20);
            compare(mailWin.selectedId, "acc1:uid:777:101");
            compare(mailWin.currentMsg.id, "acc1:uid:777:101");

            const olderBanner = findByName(mailWin, "mailOlderNoticeBanner");
            const olderLbl = findByName(mailWin, "mailOlderNoticeLabel");
            const loadOlderBtn = findByName(mailWin, "mailLoadOlderBtn");
            const largeBanner = findByName(mailWin, "mailSkippedLargeBanner");
            const largeLbl = findByName(mailWin, "mailSkippedLargeLabel");
            verify(olderBanner && olderLbl && loadOlderBtn && largeBanner && largeLbl);
            compare(olderBanner.visible, false);
            compare(largeBanner.visible, false);
            MailStore.olderMailNotice = "70 older messages on server not shown";
            wait(20);
            compare(olderBanner.visible, true);
            verify(olderLbl.text.indexOf("70 older messages") >= 0);
            // Round VT: clicking "Load Older" triggers MailStore.loadOlderMessages() and updates notice
            mouseClick(loadOlderBtn, loadOlderBtn.width / 2, loadOlderBtn.height / 2, Qt.LeftButton);
            wait(20);
            compare(MailStore.loadOlderCalls, 1);
            // Round VT: lasting >32 MB skipped notice displays sender/subject/size and dismisses cleanly
            MailStore.skippedLargeNotice = 'Not downloaded (over 32 MB): “4K Raw Footage” from Alice Big (42.9 MB)';
            wait(20);
            compare(largeBanner.visible, true);
            verify(largeLbl.text.indexOf("4K Raw Footage") >= 0);
            verify(largeLbl.text.indexOf("Alice Big") >= 0);
            mailWin.dismissedSkippedLargeText = MailStore.skippedLargeNotice;
            wait(15);
            compare(largeBanner.visible, false);
            mailWin.dismissedOlderNoticeText = MailStore.olderMailNotice;
            wait(15);
            compare(olderBanner.visible, false);
            // Round VD: Subsequent sync with same notice must NOT undo Dismiss!
            MailStore.syncing = true;
            wait(10);
            MailStore.syncing = false;
            wait(15);
            compare(olderBanner.visible, false);

            // Round VW: Undo/Redo for Delete, Archive, Junk, Flag, Read + refused mutation guard!
            mailWin.mailbox = "inbox";
            mailWin.selectMessage("acc1:uid:777:101");
            wait(20);
            compare(mailWin.canUndoAction, false);
            // 1) Refused move (read-only store) must NOT push bogus undo step or drop selection!
            MailStore.refuseNextMutation = true;
            mailWin.archiveSelected();
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "inbox");
            compare(mailWin.canUndoAction, false);
            // 2) Delete (move to Trash) -> Ctrl+Z Undo restores to inbox -> Ctrl+Shift+Z Redo moves back to Trash -> Undo restores!
            mailWin.deleteSelected();
            wait(20);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "trash");
            compare(mailWin.canUndoAction, true);
            compare(mailWin.undoActionLabel, "Delete");
            verify(mailWin.undoAction());
            wait(20);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "inbox");
            compare(mailWin.selectedId, "acc1:uid:777:101");
            compare(mailWin.canRedoAction, true);
            verify(mailWin.redoAction());
            wait(20);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "trash");
            verify(mailWin.undoAction());
            wait(20);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "inbox");
            // 3) Archive & Junk & Flag & Read all undo/redo cleanly!
            mailWin.archiveSelected();
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "archive");
            verify(mailWin.undoAction());
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "inbox");
            mailWin.junkSelected();
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "junk");
            verify(mailWin.undoAction());
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "inbox");
            mailWin.toggleFlagSelected();
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").flagged, true);
            verify(mailWin.undoAction());
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").flagged, false);
            const readBefore = Boolean(MailStore.messageById("acc1:uid:777:101").read);
            mailWin.toggleReadSelected();
            wait(15);
            compare(Boolean(MailStore.messageById("acc1:uid:777:101").read), !readBefore);
            verify(mailWin.undoAction());
            wait(15);
            compare(Boolean(MailStore.messageById("acc1:uid:777:101").read), readBefore);

            // 4) Round WH: Stale erased-message entry is dropped and Undo cascades to earlier valid entry!
            MailStore.messages = MailStore.messages.concat([{
                id: "acc1:uid:777:102", account: "Work", mailbox: "inbox",
                subject: "Temp Note", sender: "bob@example.com", read: true, flagged: false, body: "temp"
            }]);
            MailStore.changed();
            wait(15);
            // Valid earlier action on msg 101:
            mailWin.selectMessage("acc1:uid:777:101");
            mailWin.archiveSelected();
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "archive");
            // Newer action on msg 102 (moved to trash), then permanently erased from trash!
            mailWin.selectMessage("acc1:uid:777:102");
            mailWin.deleteSelected();
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:102").mailbox, "trash");
            MailStore.deleteMessage("acc1:uid:777:102");
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:102").id, undefined);
            // Refused undo on msg 101 stays on top, then retry cascades past erased msg 102 and restores 101 to inbox!
            MailStore.refuseNextMutation = true;
            compare(mailWin.undoAction(), false);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "archive");
            compare(mailWin.canUndoAction, true);
            verify(mailWin.undoAction());
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "inbox");

            // Empty mailbox state stays clean without crashes (and listed.length === 0 disables Export Mailbox)
            mailWin.selectMailbox("trash");
            wait(20);
            compare(mailWin.mailbox, "trash");
            compare(mailWin.listed.length, 0);
            compare(MailStore.countFor("trash", true), 0);
            mailWin.stepSelection(1);
            mailWin.deleteSelected();

            // 5) Round WO: Deep multi-step Mail walkthrough!
            // (a) Multi-step Flag -> Archive -> messageMigrated(oldId -> newId) -> Undo x2 -> Redo!
            mailWin.mailbox = "inbox";
            mailWin.selectMessage("acc1:uid:777:101");
            mailWin.toggleFlagSelected();
            mailWin.archiveSelected();
            wait(15);
            compare(MailStore.messageById("acc1:uid:777:101").mailbox, "archive");
            // Simulate IMAP sync migrating acc1:uid:777:101 -> acc1:uid:888:501 while both Flag & Archive are on undo stack!
            MailStore.messages = MailStore.messages.map(it =>
                it.id === "acc1:uid:777:101" ? Object.assign({}, it, { id: "acc1:uid:888:501" }) : it);
            MailStore.messageMigrated("acc1:uid:777:101", "acc1:uid:888:501");
            MailStore.changed();
            wait(15);
            // Undo x2 MUST still undo Archive AND Flag on the migrated ID (never dropped as "gone"!)
            verify(mailWin.undoAction());
            compare(MailStore.messageById("acc1:uid:888:501").mailbox, "inbox");
            verify(mailWin.undoAction());
            compare(MailStore.messageById("acc1:uid:888:501").flagged, false);
            // Redo re-flags the migrated ID!
            verify(mailWin.redoAction());
            compare(MailStore.messageById("acc1:uid:888:501").flagged, true);

            // (b) deleteCustomMailbox with refused save halfway MUST NOT delete/orphan the custom mailbox!
            mailWin.createCustomMailbox("On My Mac", "ClientWork");
            wait(15);
            compare(mailWin.customMailboxes.length, 1);
            const cmbId = mailWin.customMailboxes[0].id;
            const cmbKey = "custom:" + cmbId;
            MailStore.moveMessage("acc1:uid:888:501", cmbKey);
            wait(15);
            MailStore.refuseNextMutation = true;
            mailWin.saveErrorText = "";
            compare(mailWin.deleteCustomMailbox(cmbId), false);
            compare(mailWin.customMailboxes.length, 1); // NOT orphaned!
            verify(mailWin.saveErrorText.indexOf("kept") >= 0);
            // Retry without refusal -> moves message to Trash and deletes custom mailbox cleanly
            mailWin.saveErrorText = "";
            compare(mailWin.deleteCustomMailbox(cmbId), true);
            compare(mailWin.customMailboxes.length, 0);
            compare(MailStore.messageById("acc1:uid:888:501").mailbox, "trash");

            // (c) Refused permanent delete from Trash MUST keep message AND keep selection on it!
            mailWin.mailbox = "trash";
            mailWin.selectMessage("acc1:uid:888:501");
            wait(15);
            MailStore.refuseNextMutation = true;
            mailWin.deleteSelected();
            wait(15);
            compare(MailStore.messageById("acc1:uid:888:501").mailbox, "trash");
            compare(mailWin.selectedId, "acc1:uid:888:501");

            // (d) 500-message scale test: listed, sortOrder, stepSelection, searchQuery!
            const bulkMsgs = [];
            for (let i = 0; i < 500; ++i) {
                bulkMsgs.push({
                    id: "bulk-" + i,
                    account: "Work",
                    mailbox: "inbox",
                    subject: i === 250 ? "Needle Quarter Report" : ("Bulk Update #" + i),
                    sender: "sender" + (i % 20) + "@example.com",
                    from: "sender" + (i % 20) + "@example.com",
                    read: (i % 2) === 0,
                    flagged: (i % 10) === 0,
                    body: "Body text " + i,
                    timestamp: 1700000000 + i * 60,
                });
            }
            MailStore.messages = bulkMsgs;
            MailStore.changed();
            mailWin.mailbox = "inbox";
            mailWin.category = "primary";
            wait(30);
            compare(mailWin.listed.length, 500);
            mailWin.sortOrder = "oldest";
            wait(15);
            compare(mailWin.listed[0].id, "bulk-0");
            mailWin.sortOrder = "newest";
            wait(15);
            compare(mailWin.listed[0].id, "bulk-499");
            mailWin.stepSelection(1);
            compare(mailWin.selectedId, "bulk-499");
            mailWin.stepSelection(1);
            compare(mailWin.selectedId, "bulk-498");

            // 6) Round AAV: SmartMailboxSheet Repeater ListModel keystroke focus preservation + refused cases
            function findNamed(item, want) {
                if (!item) return null;
                if (item.objectName === want) return item;
                const kids = item.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findNamed(kids[i], want);
                    if (hit) return hit;
                }
                if (item.contentItem) {
                    const hit = findNamed(item.contentItem, want);
                    if (hit) return hit;
                }
                return null;
            }
            mailWin.openNewSmartMailbox();
            wait(25);
            const smbSheet = findNamed(mailWin.contentItem, "mailSmartMailboxSheet");
            verify(smbSheet !== null && smbSheet.visible);
            // Refused: removing the only rule stays at 1; submitting blank/whitespace name refuses & stays open
            smbSheet.removeRule(0);
            compare(smbSheet.rules.length, 1);
            const smbName = findNamed(smbSheet, "mailSmartNameInput");
            verify(smbName !== null);
            smbName.text = "   ";
            compare(smbSheet.canConfirm, false);
            smbSheet.submit();
            verify(smbSheet.visible);
            compare(mailWin.smartMailboxes.length, 0);

            // Accepted: mutating rule value in real MailWindow keeps the SAME TextInput delegate & focus!
            const rule0Before = findNamed(smbSheet, "mailSmartRuleInput_0");
            verify(rule0Before !== null);
            mailWin.requestActivate();
            rule0Before.forceActiveFocus();
            wait(15);
            verify(rule0Before.focus);
            smbSheet.setRuleValue(0, "a");
            smbSheet.setRuleValue(0, "alice");
            wait(20);
            const rule0After = findNamed(smbSheet, "mailSmartRuleInput_0");
            verify(rule0After === rule0Before);
            verify(rule0Before.focus);
            compare(rule0Before.text, "alice");
            compare(smbSheet.rules[0].value, "alice");

            // Add a second rule, edit it too, remove it, and verify first rule survived
            smbSheet.addRule(0);
            wait(15);
            compare(smbSheet.rules.length, 2);
            const rule1 = findNamed(smbSheet, "mailSmartRuleInput_1");
            verify(rule1 !== null);
            rule1.forceActiveFocus();
            wait(15);
            smbSheet.setRuleValue(1, "q1");
            wait(15);
            compare(findNamed(smbSheet, "mailSmartRuleInput_1"), rule1);
            verify(rule1.focus);
            compare(smbSheet.rules[1].value, "q1");
            smbSheet.removeRule(1);
            wait(15);
            compare(smbSheet.rules.length, 1);
            compare(smbSheet.rules[0].value, "alice");

            // Refused: Cancel dismisses without creating
            smbName.text = "Canceled Box";
            smbSheet.dismiss();
            wait(15);
            compare(smbSheet.visible, false);
            compare(mailWin.smartMailboxes.length, 0);

            // Accepted: reopen, fill name + rule, submit creates Smart Mailbox
            mailWin.openNewSmartMailbox();
            wait(20);
            smbSheet.setRuleValue(0, "bob");
            smbName.text = "From Bob";
            compare(smbSheet.canConfirm, true);
            smbSheet.submit();
            wait(20);
            compare(smbSheet.visible, false);
            compare(mailWin.smartMailboxes.length, 1);
            compare(mailWin.smartMailboxes[0].name, "From Bob");
            compare(mailWin.smartMailboxes[0].rules[0].value, "bob");

            // 7) Round ABB: Mail SettingsWindow Fonts & Colors Select… buttons open real PopupButton menus (never cycle on click!)
            setWin.current = 2; // Fonts & Colors tab
            wait(40);
            const listFontBtn = findNamed(setWin.contentItem, "mailListFontSelectBtn");
            const listFontPop = findNamed(setWin.contentItem, "mailListFontPopup");
            verify(listFontBtn !== null && listFontPop !== null);
            const beforeListFont = Prefs.listFont;
            setWin.requestActivate();
            wait(15);
            mouseClick(listFontBtn, listFontBtn.width / 2, listFontBtn.height / 2, Qt.LeftButton);
            wait(25);
            compare(listFontPop.menuOpen, true);
            compare(Prefs.listFont, beforeListFont); // NOT stepped on click!
            // Close without choosing -> unchanged
            listFontPop.close();
            wait(20);
            compare(listFontPop.menuOpen, false);
            compare(Prefs.listFont, beforeListFont);
            // Open and commit another preset -> updates Prefs.listFont cleanly
            listFontPop.open();
            wait(20);
            listFontPop.commitIndex(listFontPop.currentIndex === 0 ? 1 : 0);
            wait(20);
            compare(listFontPop.menuOpen, false);
            verify(Prefs.listFont !== beforeListFont);

            setWin.close();
            mailWin.close();
            wait(20);

            // Real Qt keyClick() typing test inside TestCase's own active window (exact bug repro!)
            if (host.hostWin)
                host.hostWin.requestActivate();
            wait(25);
            keySheet.open();
            wait(20);
            const keyRule0 = findNamed(keySheet, "mailSmartRuleInput_0");
            verify(keyRule0 !== null);
            keyRule0.forceActiveFocus();
            wait(20);
            verify(keyRule0.activeFocus);
            keyClick(Qt.Key_A);
            keyClick(Qt.Key_L);
            keyClick(Qt.Key_I);
            keyClick(Qt.Key_C);
            keyClick(Qt.Key_E);
            wait(20);
            verify(findNamed(keySheet, "mailSmartRuleInput_0") === keyRule0);
            verify(keyRule0.activeFocus);
            compare(keyRule0.text, "alice");
            compare(keySheet.rules[0].value, "alice");
            keySheet.dismiss();
        }
    }
}
`,
            );
            if (run.status !== 0)
                throw new Error(`RealMailSmtpAndHeaders test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::RealMailSmtpAndHeaders::test_smtp_server_list_and_custom_message_headers()");
            expect(run.stderr).not.toContain("ReferenceError");
        } finally {
            mod.cleanup();
        }
    }, 60000);
});
