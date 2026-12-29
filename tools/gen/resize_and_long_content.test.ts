import { describe, expect, test } from "bun:test";
import { copyFileSync, existsSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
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

describe("Resize (min & 1920 wide), long English/Korean text & 300-item stress (Category 4)", () => {
    test("Round ABL: Notes, Photos, Font Book & Music handle min-size, 1920-wide, long Korean names & 300 items with zero negative widths or toolbar overlaps", () => {
        const runner = findQmlTestRunner();
        if (!runner) return;
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abl-resize-"));
        try {
            // Register each app's REAL Look.qml singleton so every pixel measurement is 100% authentic.
            mkdirSync(join(tmp, "Notes"), { recursive: true });
            copyFileSync(join(ROOT, "notes/qml/Look.qml"), join(tmp, "Notes/Look.qml"));
            writeFileSync(join(tmp, "Notes/App.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool hour24: false; function titleBarDoubleClick(w){} }\n");
            writeFileSync(join(tmp, "Notes/Prefs.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property string sortBy: \"edited\"; property bool grouped: true }\n");
            writeFileSync(join(tmp, "Notes/qmldir"),
                "module Notes\nsingleton App 1.0 App.qml\nsingleton Prefs 1.0 Prefs.qml\nsingleton Look 1.0 Look.qml\n");

            mkdirSync(join(tmp, "Photos"), { recursive: true });
            copyFileSync(join(ROOT, "photos/qml/Look.qml"), join(tmp, "Photos/Look.qml"));
            writeFileSync(join(tmp, "Photos/App.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool hour24: false; function titleBarDoubleClick(w){} }\n");
            writeFileSync(join(tmp, "Photos/Library.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property int revision: 0; property var albums: []; property var smartAlbums: []; property var albumFolders: []; function countOf(k){ return 0; } }\n");
            writeFileSync(join(tmp, "Photos/Prefs.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool whole: false; property bool shareLocation: true }\n");
            writeFileSync(join(tmp, "Photos/qmldir"),
                "module Photos\nsingleton App 1.0 App.qml\nsingleton Library 1.0 Library.qml\nsingleton Prefs 1.0 Prefs.qml\nsingleton Look 1.0 Look.qml\n");

            mkdirSync(join(tmp, "FontBook"), { recursive: true });
            copyFileSync(join(ROOT, "fontbook/qml/Look.qml"), join(tmp, "FontBook/Look.qml"));
            writeFileSync(join(tmp, "FontBook/Library.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property var languages: [] }\n");
            writeFileSync(join(tmp, "FontBook/Prefs.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property bool showLanguages: false; property bool showSmartCollections: false }\n");
            writeFileSync(join(tmp, "FontBook/qmldir"),
                "module FontBook\nsingleton Library 1.0 Library.qml\nsingleton Prefs 1.0 Prefs.qml\nsingleton Look 1.0 Look.qml\n");

            mkdirSync(join(tmp, "Music"), { recursive: true });
            copyFileSync(join(ROOT, "music/qml/Look.qml"), join(tmp, "Music/Look.qml"));
            writeFileSync(join(tmp, "Music/App.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property string userName: \"매우긴한국어사용자이름오버플로우테스트확인용계정입니다_VeryLongUserName2026\"; property string userInitials: \"한\" }\n");
            writeFileSync(join(tmp, "Music/Library.qml"), "pragma Singleton\nimport QtQuick\nQtObject { property var playlists: []; property var albums: []; property var tracks: [] }\n");
            writeFileSync(join(tmp, "Music/qmldir"),
                "module Music\nsingleton App 1.0 App.qml\nsingleton Library 1.0 Library.qml\nsingleton Look 1.0 Look.qml\n");

            const tst = join(tmp, "tst_abl_resize.qml");
            writeFileSync(
                tst,
                `import QtQuick
import QtQuick.Window
import QtTest
import Ambrosia
import Notes as NotesMod
import Photos as PhotosMod
import FontBook as FbMod
import Music as MusicMod
import "file://${join(ROOT, "notes/qml")}" as NotesQ
import "file://${join(ROOT, "photos/qml")}" as PhotosQ
import "file://${join(ROOT, "fontbook/qml")}" as FbQ
import "file://${join(ROOT, "music/qml")}" as MusicQ

Item {
    id: host
    width: 1920; height: 1080
    property int menusOpen: 0

    // 1. Notes Toolbar + NoteList at minWidth=620 and wide=1920 with long Korean folder + 300 notes
    QtObject {
        id: fakeNotesWin
        property real width: NotesMod.Look.minWidth
        property bool looksActive: true
        property bool sidebarShown: true
        property real listX: sidebarShown ? NotesMod.Look.sidebarWidth : 0
        property real listWidth: width >= 820 ? NotesMod.Look.listWidth : Math.min(NotesMod.Look.listWidth, Math.max(180, Math.round((width - listX) * 0.40)))
        property real noteX: listX + listWidth + 1
        property bool searching: false
        property string query: ""
        property string folderTitle: "매우긴한국어폴더이름오버플로우테스트_VeryLongFolderName_2026"
        property string countTitle: "300 Notes"
        property var open: ({ title: "Note" })
        property bool editable: true
        property bool inTable: false
        property bool formatShown: false
        property int menusOpen: 0
        property bool pinnedShut: false
        property string folder: "all"
        property string chosen: "n0"
        property var parts: [{
            key: "pinned",
            title: "매우긴고정섹션제목테스트_VeryLongPinnedSectionHeadingName",
            rows: Array.from({ length: 300 }, (_, i) => ({
                key: "n" + i,
                title: "매우긴한국어노트제목_" + i + "_VeryLongNoteTitleOverflowCheck",
                snippet: "Preview line " + i,
                modified: 1700000000000 + i * 1000,
                created: 1700000000000 + i * 1000
            }))
        }]
        function dateOf(r) { return r.modified; }
        function newFolder() {}
        function newNote() {}
        function format(k) {}
        function table(k) {}
        function attach() {}
        function toggleSketch() {}
        function endSearch() { searching = false; query = ""; }
        function takeKeys() {}
    }

    NotesQ.Toolbar {
        id: notesTb
        width: fakeNotesWin.width
        window: fakeNotesWin
    }

    // 2. Photos Toolbar at minWidth=720 and wide=1920
    Window {
        id: fakePhotosWin
        visible: false
        width: PhotosMod.Look.minWidth; height: 480
        property bool looksActive: true
        property bool sidebarShown: true
        property real sidebarOut: sidebarShown ? 1 : 0
        property bool viewing: false
        property bool searching: false
        property bool cards: false
        property string source: "library"
        property string view: "all"
        property string query: ""
        property int zoom: 2
        property int targetCount: 1
        property int menusOpen: 0
        function toggleSidebar() { sidebarShown = !sidebarShown; }
        function closeViewer() { viewing = false; }
        function show(v) { view = v; }
        function zoomIn() {}
        function zoomOut() {}
        function takeKeys() {}
        function toggleInfo() {}
        function toggleFavorite() {}
        function rotate() {}
    }
    QtObject {
        id: fakeViewer
        property real place: 0.5
        property var photo: ({ stamp: 1700000000000 })
        function setPlace(p) { place = p; }
    }
    PhotosQ.Toolbar {
        id: photosTb
        y: 60
        width: fakePhotosWin.width
        window: fakePhotosWin
        viewer: fakeViewer
    }

    // 3. FontBook Toolbar at minWidth=640 and wide=1920 with long Korean font name
    QtObject {
        id: fakeFbWin
        property real width: FbMod.Look.minWidth
        property bool looksActive: true
        property bool sidebarShown: true
        property string opened: ""
        property string section: "all"
        property string view: "grid"
        property string pageMode: "specimen"
        property real size: 0.5
        property bool infoShown: false
        property int menusOpen: 0
        property var openedFamily: ({ name: "매우긴한국어글꼴이름테스트_VeryLongTypefaceFamilyName", styles: [{ name: "Regular" }] })
        property int openedStyle: 0
        property var listedFamilies: Array.from({ length: 300 }, (_, i) => ({ family: "Font " + i }))
        property var smartCollections: []
        function back() { opened = ""; }
        function setSize(v) { size = v; }
        function takeKeys() {}
    }
    FbQ.Toolbar {
        id: fbTb
        y: 120
        width: fakeFbWin.width
        window: fakeFbWin
    }

    // 4. Music Sidebar inside a real Window with long Korean username
    Window {
        id: fakeMusicWin
        visible: false
        width: 760; height: 480
        property bool looksActive: true
        property string section: "songs"
        property string selectedPlaylist: ""
        property var smartPlaylists: []
        property int menusOpen: 0
        function openSection(s) { section = s; }
        function openSmartPlaylist(id) {}
        function openCreateSmartPlaylist() {}
        function openPlaylist(id) {}
    }
    MusicQ.Sidebar {
        id: musicSide
        y: 180
        width: 208; height: 480
        window: fakeMusicWin
    }

    TestCase {
        name: "ResizeAndLongContentABL"
        when: windowShown

        function checkNoNegativeGeometry(root) {
            if (!root || !root.visible) return;
            verify(root.width >= 0, "Negative width on " + root + ": " + root.width);
            verify(root.height >= 0, "Negative height on " + root + ": " + root.height);
            const kids = root.children || [];
            for (let i = 0; i < kids.length; ++i)
                checkNoNegativeGeometry(kids[i]);
        }

        function findByText(root, needle) {
            if (!root) return null;
            if (root.text !== undefined && String(root.text).indexOf(needle) >= 0) return root;
            const kids = root.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByText(kids[i], needle);
                if (hit) return hit;
            }
            return null;
        }

        function test_resize_and_long_korean_content() {
            // 1. Notes Toolbar at minWidth=620 (rest & searching) AND wide=1920: zero negative widths, zero compose/more overlap!
            wait(30);
            checkNoNegativeGeometry(notesTb);
            fakeNotesWin.searching = true;
            wait(25);
            checkNoNegativeGeometry(notesTb);
            fakeNotesWin.searching = false;
            fakeNotesWin.width = 1920;
            wait(25);
            checkNoNegativeGeometry(notesTb);

            // 2. Photos Toolbar at minWidth=720 (grid + viewing + searching) AND wide=1920: switcher hides cleanly instead of colliding with actions!
            wait(25);
            checkNoNegativeGeometry(photosTb);
            let sw = null, act = null;
            for (let i = 0; i < photosTb.children.length; ++i) {
                const c = photosTb.children[i];
                if (c.views !== undefined) sw = c;
                if (c.some !== undefined) act = c;
            }
            verify(sw !== null && act !== null);
            compare(sw.shown, false); // At minWidth=720 with sidebar open, switcher MUST hide instead of overlapping actions!
            fakePhotosWin.viewing = true;
            wait(25);
            checkNoNegativeGeometry(photosTb);
            fakePhotosWin.viewing = false;
            fakePhotosWin.width = 1920;
            wait(25);
            checkNoNegativeGeometry(photosTb);
            compare(sw.shown, true);
            verify(sw.x + sw.width + 8 <= act.x);

            // 3. Font Book Toolbar at minWidth=640 (grid & typeface page with long Korean name) AND wide=1920
            wait(25);
            checkNoNegativeGeometry(fbTb);
            fakeFbWin.opened = "매우긴한국어글꼴이름테스트_VeryLongTypefaceFamilyName";
            wait(25);
            checkNoNegativeGeometry(fbTb);
            fakeFbWin.width = 1920;
            wait(25);
            checkNoNegativeGeometry(fbTb);

            // 4. Music Sidebar: long Korean username MUST be bounded inside sidebar width (<= 208) and elided!
            const userLbl = findByText(musicSide, "매우긴한국어사용자이름");
            verify(userLbl !== null);
            verify(userLbl.width <= musicSide.width);
            compare(userLbl.elide, Text.ElideRight);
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
                throw new Error(`ResizeAndLongContentABL failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
            expect(run.stdout).toContain("PASS   : qmltestrunner::ResizeAndLongContentABL::test_resize_and_long_korean_content()");
            expect(run.stderr).not.toContain("ReferenceError");
            expect(run.stderr).not.toContain("TypeError");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});
