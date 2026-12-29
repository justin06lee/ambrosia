import { describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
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

function qtPkgFlags(pkgs: string[]): string[] | null {
    const env = {
        ...process.env,
        PKG_CONFIG_PATH: ["/opt/homebrew/opt/qt/lib/pkgconfig", "/opt/homebrew/lib/pkgconfig", process.env.PKG_CONFIG_PATH || ""]
            .filter(Boolean)
            .join(":"),
    };
    const r = spawnSync("pkg-config", ["--cflags", "--libs", ...pkgs], { encoding: "utf8", env });
    if (r.status !== 0) return null;
    return r.stdout.trim().split(/\s+/).filter(Boolean);
}

describe("Drag and drop — within & between apps, drop marks, Option-copy, Escape cancel & refused targets (Real-Usage Queue #3)", () => {
    test.skipIf(!RUNNER)(
        "Round ABU: Real Mail MailWindow.qml drags messages onto sidebar mailboxes with drop mark, Flagged drop, Undo, Escape cancel & refused targets",
        () => {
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
    function scheduleReminder(subj, sender, dueIso) { return true; }
    function openExternalUrl(u) { return true; }
    function parseMailto(raw) { return { to: "", subject: "", body: "", cc: "", bcc: "" }; }
    function copyText(t) {}
    function mailFilePath(u) { return String(u || "").replace(/^file:\\/\\//, ""); }
    function openUrl(u) {}
    function pickAttachments() { return []; }
    function playAlertSound() {}
    function saveAttachment(src, name) { return ""; }
    function revealFile(p) {}
    function printHtml(h, title) {}
    function verifyConfKey(loc, cat, key, exp) { return true; }
    function openAttachment(p) {}
    function revealAttachment(p) {}
    function saveAllAttachments(w, atts, dir) {}
}`,
                },
                {
                    name: "MailStore",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property var accounts: [{ id: "acc1", name: "Work", email: "user@work.example" }]
    property var messages: [
        {
            id: "m1", mailbox: "inbox", account: "Work", accountId: "acc1", category: "primary",
            sender: "Alex", from: "alex@example.com", to: "user@work.example",
            subject: "Quarterly Report", body: "Attached.", preview: "Attached.",
            dateLabel: "Today", timestamp: 1798000000000, read: false, flagged: false,
            attachments: [], cc: "", bcc: "", threadId: "t1"
        },
        {
            id: "m2", mailbox: "inbox", account: "Work", accountId: "acc1", category: "primary",
            sender: "Sam", from: "sam@example.com", to: "user@work.example",
            subject: "Already Flagged", body: "Hi.", preview: "Hi.",
            dateLabel: "Today", timestamp: 1797990000000, read: true, flagged: true,
            attachments: [], cc: "", bcc: "", threadId: "t2"
        },
        {
            id: "m3", mailbox: "inbox", account: "Work", accountId: "acc1", category: "primary",
            sender: "Casey", from: "casey@example.com", to: "user@work.example",
            subject: "Escape Cancel Note", body: "Stay in inbox.", preview: "Stay in inbox.",
            dateLabel: "Today", timestamp: 1797980000000, read: true, flagged: false,
            attachments: [], cc: "", bcc: "", threadId: "t3"
        }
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
    function isVip(s) { return false; }
    function countFor(mb, unreadOnly) {
        return messages.filter(m => {
            if (mb === "flagged") return m.flagged;
            if (mb === "unread") return !m.read;
            if (m.mailbox !== mb) return false;
            return unreadOnly ? !m.read : true;
        }).length;
    }
    function filtered(mb, cat, q) {
        return messages.filter(m => {
            if (mb === "flagged") return m.flagged;
            if (mb === "unread") return !m.read;
            return m.mailbox === mb;
        });
    }
    function messageById(id) {
        for (let i = 0; i < messages.length; ++i)
            if (messages[i].id === id) return messages[i];
        return ({});
    }
    function markRead(id, r) {
        messages = messages.map(m => m.id === id ? Object.assign({}, m, { read: !!r }) : m);
        changed();
    }
    function toggleFlag(id) {
        messages = messages.map(m => m.id === id ? Object.assign({}, m, { flagged: !m.flagged }) : m);
        changed();
    }
    function moveMessage(id, mb) {
        messages = messages.map(m => m.id === id ? Object.assign({}, m, { mailbox: mb }) : m);
        changed();
    }
    function deleteMessage(id) {
        const cur = messageById(id);
        if (cur && cur.mailbox === "trash")
            messages = messages.filter(m => m.id !== id);
        else
            messages = messages.map(m => m.id === id ? Object.assign({}, m, { mailbox: "trash" }) : m);
        changed();
    }
    function importEmlFile(p, mb) { return ""; }
    function importMboxFile(p, mb) { return 0; }
    function saveDraft(id, to, cc, subj, body, bcc, atts) { return id || "d1"; }
    function deleteDraft(id) {}
    function sendMessage() { return { ok: true, error: "" }; }
    function syncAll() {}
    function emptyTrash() {}
    function emptyJunk() {}
    function searchContacts() { return []; }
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
QtObject { property var textDocument: null; property bool smartQuotes: false; property bool smartDashes: false; property bool smartLinks: false; property bool textReplacement: false; function applyAll() {} }`,
                },
                {
                    name: "Spelling",
                    source: `import QtQuick
QtObject { property var textDocument: null; property bool enabled: false; property bool checkGrammar: false; property string language: "en_US"; function suggestions() { return []; } function replaceWord() {} function ignoreWord() {} function learnWord() {} function checkNow() {} }`,
                },
            ]);

            try {
                const run = runQmlWindowTest(
                    ROOT,
                    mod.rootTmpDir,
                    "tst_mail_dnd.qml",
                    `import QtQuick
import QtTest
import Ambrosia
import Mail

Item {
    width: 1120; height: 740
    ${QML_FIND_HELPER}

    MailWindow {
        id: mailWin
        visible: true
        width: 1120; height: 740

        TestCase {
            name: "MailMessageDragDrop"
            when: windowShown

            function findBoxRow(root, key) {
                if (!root) return null;
                if (typeof root.key === "string" && root.key === key && root.width > 50 && root.height > 20)
                    return root;
                const kids = root.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findBoxRow(kids[i], key);
                    if (hit) return hit;
                }
                return null;
            }
            function findMsgRow(root, id) {
                if (!root) return null;
                if (root.modelData && root.modelData.id === id && root.width > 100 && root.height >= 40)
                    return root;
                const kids = root.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findMsgRow(kids[i], id);
                    if (hit) return hit;
                }
                return null;
            }

            function test_drag_message_to_mailbox_escape_and_refused_targets() {
                mailWin.sidebarShown = true;
                mailWin.mailbox = "inbox";
                mailWin.saveSmartMailboxes([{ id: "sm1", name: "Big Mail", matchAll: true, rules: [] }]);
                mailWin.saveCustomMailboxes([{ id: "proj", name: "Projects" }]);
                wait(80);

                const row1 = findMsgRow(mailWin.contentItem, "m1");
                verify(row1 !== null, "message m1 row must exist");
                const ghost = findByName(mailWin.contentItem, "mailDragGhost");
                verify(ghost !== null && !ghost.visible, "drag ghost initially hidden");

                // Helper: map center of target BoxRow into row's local coords
                function centerIn(item, target) {
                    return target.mapToItem(item, target.width / 2, target.height / 2);
                }

                // 1. Accepted: drag m1 onto Archive -> drop mark highlights, ghost visible, drop moves & pushes Undo
                const archiveRow = findBoxRow(mailWin.contentItem, "archive");
                const inboxRow = findBoxRow(mailWin.contentItem, "inbox");
                const sentRow = findBoxRow(mailWin.contentItem, "sent");
                const smartRow = findBoxRow(mailWin.contentItem, "smart:sm1");
                const customRow = findBoxRow(mailWin.contentItem, "custom:proj");
                const flaggedRow = findBoxRow(mailWin.contentItem, "flagged");
                const trashRow = findBoxRow(mailWin.contentItem, "trash");
                verify(archiveRow && inboxRow && sentRow && smartRow && customRow && flaggedRow && trashRow, "all sidebar rows found");

                mousePress(row1, 80, 20, Qt.LeftButton);
                // Move over refused targets first: own mailbox (inbox), Sent, Smart Mailbox
                const pInbox = centerIn(row1, inboxRow);
                mouseMove(row1, pInbox.x, pInbox.y, 10, Qt.LeftButton);
                wait(20);
                compare(mailWin.dragMsgId, "m1");
                verify(ghost.visible, "drag ghost visible during drag");
                compare(mailWin.dragTargetKey, "", "dropping onto own mailbox refused");

                const pSent = centerIn(row1, sentRow);
                mouseMove(row1, pSent.x, pSent.y, 10, Qt.LeftButton);
                wait(20);
                compare(mailWin.dragTargetKey, "", "dropping onto Sent refused");

                const pSmart = centerIn(row1, smartRow);
                mouseMove(row1, pSmart.x, pSmart.y, 10, Qt.LeftButton);
                wait(20);
                compare(mailWin.dragTargetKey, "", "dropping onto Smart Mailbox refused");

                // Move over valid Archive row -> drop highlight active!
                const pArchive = centerIn(row1, archiveRow);
                mouseMove(row1, pArchive.x, pArchive.y, 10, Qt.LeftButton);
                wait(20);
                compare(mailWin.dragTargetKey, "archive", "Archive highlights as valid drop target");
                verify(archiveRow.dropHot, "Archive BoxRow shows drop mark");

                mouseRelease(row1, pArchive.x, pArchive.y, Qt.LeftButton);
                wait(40);
                compare(MailStore.messageById("m1").mailbox, "archive", "m1 moved to archive");
                compare(mailWin.dragMsgId, "");
                verify(!ghost.visible, "drag ghost hidden after drop");

                // Undo moves m1 back to inbox
                verify(mailWin.undoAction(), "drag-to-mailbox is undoable");
                compare(MailStore.messageById("m1").mailbox, "inbox", "Undo restored m1 to inbox");

                // 2. Drag m3 onto Flagged -> flags it; drag already-flagged m2 onto Flagged -> refused
                const row3 = findMsgRow(mailWin.contentItem, "m3");
                verify(row3 !== null);
                mousePress(row3, 80, 20, Qt.LeftButton);
                const pFlag3 = centerIn(row3, flaggedRow);
                mouseMove(row3, pFlag3.x, pFlag3.y, 10, Qt.LeftButton);
                wait(20);
                compare(mailWin.dragTargetKey, "flagged");
                mouseRelease(row3, pFlag3.x, pFlag3.y, Qt.LeftButton);
                wait(30);
                verify(MailStore.messageById("m3").flagged, "dropping unflagged message onto Flagged flags it");

                const row2 = findMsgRow(mailWin.contentItem, "m2");
                verify(row2 !== null);
                mousePress(row2, 80, 20, Qt.LeftButton);
                const pFlag2 = centerIn(row2, flaggedRow);
                mouseMove(row2, pFlag2.x, pFlag2.y, 10, Qt.LeftButton);
                wait(20);
                compare(mailWin.dragTargetKey, "", "already-flagged message refuses Flagged drop");
                mouseRelease(row2, pFlag2.x, pFlag2.y, Qt.LeftButton);
                wait(30);
                compare(MailStore.messageById("m2").mailbox, "inbox");

                // 3. Escape cancels drag over Trash mid-flight — releasing mouse does NOT move m3!
                const row3Again = findMsgRow(mailWin.contentItem, "m3");
                verify(row3Again !== null);
                mousePress(row3Again, 80, 20, Qt.LeftButton);
                const pTrash = centerIn(row3Again, trashRow);
                mouseMove(row3Again, pTrash.x, pTrash.y, 10, Qt.LeftButton);
                wait(20);
                compare(mailWin.dragTargetKey, "trash", "Trash highlights before Escape");
                keyClick(Qt.Key_Escape);
                wait(20);
                compare(mailWin.dragMsgId, "", "Escape cancels active mail drag");
                compare(mailWin.dragTargetKey, "", "Escape clears drop highlight");
                verify(!ghost.visible, "Escape hides drag ghost");
                mouseRelease(row3Again, pTrash.x, pTrash.y, Qt.LeftButton);
                wait(30);
                compare(MailStore.messageById("m3").mailbox, "inbox", "releasing after Escape must not move message");

                // 4. Drag onto custom mailbox works too
                const row2Again = findMsgRow(mailWin.contentItem, "m2");
                mousePress(row2Again, 80, 20, Qt.LeftButton);
                const pCustom = centerIn(row2Again, customRow);
                mouseMove(row2Again, pCustom.x, pCustom.y, 10, Qt.LeftButton);
                wait(20);
                compare(mailWin.dragTargetKey, "custom:proj");
                mouseRelease(row2Again, pCustom.x, pCustom.y, Qt.LeftButton);
                wait(30);
                compare(MailStore.messageById("m2").mailbox, "custom:proj", "m2 moved to custom mailbox");
            }
        }
    }
}
`,
                );
                if (run.status !== 0)
                    throw new Error(`Mail DnD test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("PASS   : qmltestrunner::MailMessageDragDrop::test_drag_message_to_mailbox_escape_and_refused_targets()");
            } finally {
                rmSync(mod.rootTmpDir, { recursive: true, force: true });
            }
        },
        30000,
    );

    test.skipIf(!RUNNER)(
        "Round ABU: Real Music MusicWindow.qml drags tracks onto user playlists with drop mark, Undo, Escape cancel & refused targets (Smart Playlist, Library, duplicate)",
        () => {
            const mod = buildAppModule(ROOT, "music", "Music", [
                {
                    name: "App",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property bool dark: false
    property bool active: true
    property color accent: "#ff2d55"
    property string highlightColor: "auto"
    property string accentName: "red"
    property string highlightName: "auto"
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
    function openUrl(u) {}
    function reveal(p) {}
    function chooseFiles() {}
    function chooseImportPlaylist() {}
    function chooseExportPlaylist(n) {}
    function chooseMediaFolder(win, loc) {}
    function copyText(t) {}
    function writeTextFile(p, c) { return true; }
    function readTextFile(p) { return ""; }
    function shareText(t, s, b) {}
    function formatTime(ms) { return "3:00"; }
}`,
                },
                {
                    name: "Library",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property var tracks: [
        { path: "/tmp/m/song1.mp3", title: "Midnight Drive", artist: "Artist A", album: "Album A", albumKey: "alb1", duration: 180000, track: 1, year: 2026, genre: "Pop", dateAdded: 1700000000 },
        { path: "/tmp/m/song2.mp3", title: "Sunlit Roads", artist: "Artist B", album: "Album B", albumKey: "alb2", duration: 200000, track: 2, year: 2026, genre: "Rock", dateAdded: 1700000001 }
    ]
    property var albums: []
    property var artists: []
    property var playlists: [
        { id: "pl-1", name: "Road Trip", tracks: [] },
        { id: "pl-2", name: "Chill", tracks: ["/tmp/m/song2.mp3"] }
    ]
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
    function tracksForAlbum(k) { return tracks.filter(t => t.albumKey === k); }
    function tracksForArtist(a) { return tracks.filter(t => t.artist === a); }
    function tracksForPlaylist(id) {
        const pl = playlists.find(p => p.id === id);
        if (!pl) return [];
        return pl.tracks.map(p => tracks.find(t => t.path === p)).filter(Boolean);
    }
    function playlistTrackPaths(id) {
        const pl = playlists.find(p => p.id === id);
        return pl ? pl.tracks.slice() : [];
    }
    function searchTracks(q) { return tracks; }
    function isFavorite(p) { return Boolean(favorites[p]); }
    function toggleFavorite(p) { return true; }
    function createPlaylist(name) { return "pl-new"; }
    function renamePlaylist(id, name) {}
    function deletePlaylist(id) { return true; }
    function restorePlaylist(id, name, trackPaths, index) { return true; }
    function addToPlaylist(id, path) {
        let ok = false;
        playlists = playlists.map(p => {
            if (p.id === id && p.tracks.indexOf(path) < 0) {
                ok = true;
                return Object.assign({}, p, { tracks: p.tracks.concat([path]) });
            }
            return p;
        });
        if (ok) playlistsChanged();
        return ok;
    }
    function insertIntoPlaylistAt(id, path, idx) { return addToPlaylist(id, path); }
    function removeFromPlaylist(id, path) {
        let ok = false;
        playlists = playlists.map(p => {
            if (p.id === id && p.tracks.indexOf(path) >= 0) {
                ok = true;
                return Object.assign({}, p, { tracks: p.tracks.filter(x => x !== path) });
            }
            return p;
        });
        if (ok) playlistsChanged();
        return ok;
    }
    function playFromList(l, i) {}
    function playTrackPath(p) {}
    function playNext(p) {}
    function addToQueue(p) {}
    function playQueueAt(i) {}
    function removeFromQueue(i) {}
    function clearQueue() {}
    function togglePlay() {}
    function next() {}
    function previous() {}
    function seek(ms) {}
    function rescan() {}
    function setMediaLocation(p) {}
    function setEq(on, gains) {}
    function setCrossfade(on, s) {}
    function setSoundCheck(on) {}
    function setPlayCount(p, n) {}
    function updateTrackMeta(p, m) { return true; }
    function exportPlaylistM3u(id, t) { return true; }
    function importPlaylistM3u(f) { return ""; }
    function makePrintPdf(t, trs, m, th, u) { return false; }
}`,
                },
            ]);

            try {
                const run = runQmlWindowTest(
                    ROOT,
                    mod.rootTmpDir,
                    "tst_music_dnd.qml",
                    `import QtQuick
import QtTest
import Ambrosia
import Music

Item {
    width: 1060; height: 700
    ${QML_FIND_HELPER}

    MusicWindow {
        id: musicWin
        visible: true
        width: 1060; height: 700

        TestCase {
            name: "MusicTrackDragDrop"
            when: windowShown

            function findNavRow(root, key, plId) {
                if (!root) return null;
                if (typeof root.key === "string" && root.key === key && (plId === "" || root.playlistId === plId) && root.width > 50 && root.height > 20)
                    return root;
                const kids = root.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findNavRow(kids[i], key, plId);
                    if (hit) return hit;
                }
                return null;
            }
            function findTrackRow(root, path) {
                if (!root) return null;
                if (root.modelData && root.modelData.path === path && root.width > 100 && root.height >= 36)
                    return root;
                const kids = root.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findTrackRow(kids[i], path);
                    if (hit) return hit;
                }
                return null;
            }

            function test_drag_track_to_playlist_escape_and_refused_targets() {
                musicWin.sidebarShown = true;
                musicWin.saveSmartPlaylists([{ id: "sp-1", name: "Top Rated", spec: {} }]);
                musicWin.go("songs", "");
                wait(80);

                const row1 = findTrackRow(musicWin.contentItem, "/tmp/m/song1.mp3");
                const row2 = findTrackRow(musicWin.contentItem, "/tmp/m/song2.mp3");
                verify(row1 !== null && row2 !== null, "both track rows must exist");

                const pl1Row = findNavRow(musicWin.contentItem, "playlist", "pl-1");
                const pl2Row = findNavRow(musicWin.contentItem, "playlist", "pl-2");
                const smartRow = findNavRow(musicWin.contentItem, "smart", "sp-1");
                const songsNav = findNavRow(musicWin.contentItem, "songs", "");
                const ghost = findByName(musicWin.contentItem, "musicDragGhost");
                verify(pl1Row && pl2Row && smartRow && songsNav && ghost, "sidebar targets and drag ghost found");

                function centerIn(item, target) {
                    return target.mapToItem(item, target.width / 2, target.height / 2);
                }

                // 1. Drag song1 over refused targets (Smart Playlist, Library Songs), then accepted user playlist pl-1
                mousePress(row1, 80, 20, Qt.LeftButton);
                const pSmart = centerIn(row1, smartRow);
                mouseMove(row1, pSmart.x, pSmart.y, 10, Qt.LeftButton);
                wait(20);
                compare(musicWin.dragTrackPath, "/tmp/m/song1.mp3");
                verify(ghost.visible, "music drag ghost visible");
                compare(musicWin.dragTargetPlaylistId, "", "Smart Playlist refuses track drop");

                const pSongs = centerIn(row1, songsNav);
                mouseMove(row1, pSongs.x, pSongs.y, 10, Qt.LeftButton);
                wait(20);
                compare(musicWin.dragTargetPlaylistId, "", "Library Songs refuses track drop");

                const pPl1 = centerIn(row1, pl1Row);
                mouseMove(row1, pPl1.x, pPl1.y, 10, Qt.LeftButton);
                wait(20);
                compare(musicWin.dragTargetPlaylistId, "pl-1", "User playlist highlights as valid target");
                verify(pl1Row.dropHot, "playlist NavRow shows drop mark");

                mouseRelease(row1, pPl1.x, pPl1.y, Qt.LeftButton);
                wait(40);
                compare(Library.playlistTrackPaths("pl-1").length, 1, "song1 added to pl-1");
                compare(Library.playlistTrackPaths("pl-1")[0], "/tmp/m/song1.mp3");
                verify(!ghost.visible, "drag ghost hidden after drop");

                // Undo removes song1 from pl-1
                verify(musicWin.undoMusicAction(), "drag-to-playlist is undoable");
                compare(Library.playlistTrackPaths("pl-1").length, 0, "Undo removed song1 from pl-1");
                wait(40);

                // 2. Refused duplicate: song2 is ALREADY in pl-2 -> dragging song2 onto pl-2 must not highlight or duplicate
                const pl2RowFresh = findNavRow(musicWin.contentItem, "playlist", "pl-2");
                const pl1RowFresh = findNavRow(musicWin.contentItem, "playlist", "pl-1");
                verify(pl1RowFresh && pl2RowFresh, "fresh playlist rows after playlistsChanged");
                mousePress(row2, 80, 20, Qt.LeftButton);
                const pPl2Dup = centerIn(row2, pl2RowFresh);
                mouseMove(row2, pPl2Dup.x, pPl2Dup.y, 10, Qt.LeftButton);
                wait(20);
                compare(musicWin.dragTargetPlaylistId, "", "duplicate track drop on pl-2 refused");
                mouseRelease(row2, pPl2Dup.x, pPl2Dup.y, Qt.LeftButton);
                wait(30);
                compare(Library.playlistTrackPaths("pl-2").length, 1, "pl-2 unchanged");

                // 3. Escape cancels active drag over pl-1 mid-flight -> releasing mouse does NOT add track!
                const pPl1Fresh = centerIn(row1, pl1RowFresh);
                mousePress(row1, 80, 20, Qt.LeftButton);
                mouseMove(row1, pPl1Fresh.x, pPl1Fresh.y, 10, Qt.LeftButton);
                wait(20);
                compare(musicWin.dragTargetPlaylistId, "pl-1", "pl-1 highlighted before Escape");
                keyClick(Qt.Key_Escape);
                wait(20);
                compare(musicWin.dragTrackPath, "", "Escape cancels active track drag");
                compare(musicWin.dragTargetPlaylistId, "", "Escape clears drop highlight");
                verify(!ghost.visible, "Escape hides drag ghost");
                mouseRelease(row1, pPl1Fresh.x, pPl1Fresh.y, Qt.LeftButton);
                wait(30);
                compare(Library.playlistTrackPaths("pl-1").length, 0, "releasing after Escape must not add track");
            }
        }
    }
}
`,
                );
                if (run.status !== 0)
                    throw new Error(`Music DnD test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("PASS   : qmltestrunner::MusicTrackDragDrop::test_drag_track_to_playlist_escape_and_refused_targets()");
            } finally {
                rmSync(mod.rootTmpDir, { recursive: true, force: true });
            }
        },
        30000,
    );

    test.skipIf(!RUNNER)(
        "Round ABU: Real Calendar CalendarWindow.qml drags events between days (move + Option-copy), to sidebar calendars, Escape cancels & refuses read-only/subscribed/same calendars",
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
    function makePrintPdf(t, ls, u, sz) { return false; }
    function chooseImportFiles() {}
    function exportIcs(u, t) { return true; }
    function zoneHere() { return "UTC"; }
    function zoneOffset(name, at) { return 0; }
    function timeZones() { return ["UTC"]; }
    function birthdays() { return []; }
    function contactVcards() { return []; }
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
    property var diskMap: ({})
    signal changed()
    signal remindersChanged()
    function read() {
        const base = [
            {
                id: "work-1", stamp: 1700000000000,
                text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Work\\r\\nX-APPLE-CALENDAR-COLOR:#007AFF\\r\\nX-AMBROSIA-ORDER:0\\r\\nBEGIN:VEVENT\\r\\nUID:ev-drag-1\\r\\nSUMMARY:Team Sync\\r\\nDTSTART;VALUE=DATE:20261215\\r\\nDTEND;VALUE=DATE:20261216\\r\\nEND:VEVENT\\r\\nEND:VCALENDAR\\r\\n"
            },
            {
                id: "personal-1", stamp: 1700000000000,
                text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Personal\\r\\nX-APPLE-CALENDAR-COLOR:#34C759\\r\\nX-AMBROSIA-ORDER:1\\r\\nEND:VCALENDAR\\r\\n"
            },
            {
                id: "sub-1", stamp: 1700000000000,
                text: "BEGIN:VCALENDAR\\r\\nVERSION:2.0\\r\\nX-WR-CALNAME:Subscribed Feed\\r\\nX-APPLE-CALENDAR-COLOR:#FF9500\\r\\nX-AMBROSIA-SUBSCRIPTION-URL:https://example.com/feed.ics\\r\\nX-AMBROSIA-ORDER:2\\r\\nEND:VCALENDAR\\r\\n"
            }
        ];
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
    function saveReminder(id, text) { return true; }
}`,
                },
            ]);

            try {
                const run = runQmlWindowTest(
                    ROOT,
                    mod.rootTmpDir,
                    "tst_calendar_dnd.qml",
                    `import QtQuick
import QtTest
import Ambrosia
import Calendar

Item {
    width: 1040; height: 740
    ${QML_FIND_HELPER}

    CalendarWindow {
        id: calWin
        visible: true
        width: 1040; height: 740

        TestCase {
            name: "CalendarEventDragDrop"
            when: windowShown

            function findEventPiece(root, title) {
                if (!root) return null;
                if (root.shown && root.shown.title === title && root.width > 20 && root.height > 10)
                    return root;
                const kids = root.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findEventPiece(kids[i], title);
                    if (hit) return hit;
                }
                return null;
            }
            function findSidebarRow(root, calId) {
                if (!root) return null;
                if (root.modelData && root.modelData.id === calId && root.width > 100 && root.height >= 20)
                    return root;
                const kids = root.children || [];
                for (let i = 0; i < kids.length; ++i) {
                    const hit = findSidebarRow(kids[i], calId);
                    if (hit) return hit;
                }
                return null;
            }

            function test_calendar_drag_move_option_copy_escape_and_refused_targets() {
                calWin.sidebarShown = true;
                calWin.goTo("2026-12-15", "month");
                wait(100);

                // Ensure sub-1 has a read-only event to test refusing dragging read-only events
                const subCal = calWin.calendarOf("sub-1");
                verify(subCal !== null && Boolean(subCal.subscriptionUrl), "subscribed calendar loaded");
                verify(!calWin.isCalendarWritable(subCal), "subscribed calendar is not writable");

                const piece1 = findEventPiece(calWin.contentItem, "Team Sync");
                verify(piece1 !== null, "Team Sync event piece found in MonthView");
                const dropHL = findByName(calWin.contentItem, "monthDropHighlight");
                const copyBadge = findByName(calWin.contentItem, "monthDragCopyBadge");
                verify(dropHL !== null && copyBadge !== null, "drop highlight and Option-copy badge exist");

                // 1. Drag Team Sync +1 day to the right -> moves from 2026-12-15 to 2026-12-16
                const cellW = piece1.width;
                mousePress(piece1, 15, 8, Qt.LeftButton);
                mouseMove(piece1, 15 + cellW, 8, 10, Qt.LeftButton);
                wait(25);
                verify(dropHL.visible, "monthDropHighlight visible while dragging to next day");
                verify(!copyBadge.visible, "copy badge hidden without Option");
                mouseRelease(piece1, 15 + cellW, 8, Qt.LeftButton);
                wait(60);
                compare(calWin.calendarOf("work-1").events.length, 1, "move keeps 1 event");
                compare(calWin.calendarOf("work-1").events[0].start.date, "2026-12-16", "event moved to 2026-12-16");

                // 2. Escape cancels drag mid-flight -> releasing mouse leaves event on 2026-12-16!
                const piece2 = findEventPiece(calWin.contentItem, "Team Sync");
                verify(piece2 !== null);
                mousePress(piece2, 15, 8, Qt.LeftButton);
                mouseMove(piece2, 15 + cellW, 8, 10, Qt.LeftButton);
                wait(25);
                verify(calWin.dragActive, "dragActive true before Escape");
                verify(dropHL.visible, "drop highlight visible before Escape");
                keyClick(Qt.Key_Escape);
                wait(25);
                verify(!calWin.dragActive, "Escape cancels calendar drag");
                verify(!dropHL.visible, "Escape hides drop highlight");
                mouseRelease(piece2, 15 + cellW, 8, Qt.LeftButton);
                wait(50);
                compare(calWin.calendarOf("work-1").events[0].start.date, "2026-12-16", "releasing after Escape must not move event");

                // 3. Option (Alt) drag +1 day -> shows copy badge & duplicates event onto 2026-12-17!
                const piece3 = findEventPiece(calWin.contentItem, "Team Sync");
                verify(piece3 !== null);
                mousePress(piece3, 15, 8, Qt.LeftButton, Qt.AltModifier);
                mouseMove(piece3, 15 + cellW, 8, 10, Qt.LeftButton, Qt.AltModifier);
                wait(25);
                verify(calWin.dragCopyMode, "AltModifier enables dragCopyMode");
                verify(copyBadge.visible, "green + badge visible on Option-drag");
                mouseRelease(piece3, 15 + cellW, 8, Qt.LeftButton, Qt.AltModifier);
                wait(60);
                compare(calWin.calendarOf("work-1").events.length, 2, "Option-drag duplicated event");
                const dates = calWin.calendarOf("work-1").events.map(e => e.start.date).sort();
                compare(dates[0], "2026-12-16");
                compare(dates[1], "2026-12-17");

                // 4. Sidebar drop: refused on own calendar (work-1) and subscribed calendar (sub-1), accepted on Personal (personal-1)!
                const workRow = findSidebarRow(calWin.contentItem, "work-1");
                const persRow = findSidebarRow(calWin.contentItem, "personal-1");
                const subRow = findSidebarRow(calWin.contentItem, "sub-1");
                verify(workRow && persRow && subRow, "all 3 sidebar calendar rows found");

                const piece4 = findEventPiece(calWin.contentItem, "Team Sync");
                verify(piece4 !== null);
                mousePress(piece4, 15, 8, Qt.LeftButton);
                const pWork = workRow.mapToItem(piece4, workRow.width / 2, workRow.height / 2);
                mouseMove(piece4, pWork.x, pWork.y, 10, Qt.LeftButton);
                wait(20);
                compare(calWin.dragHoverCalId, "", "own calendar refused as sidebar drop target");

                const pSub = subRow.mapToItem(piece4, subRow.width / 2, subRow.height / 2);
                mouseMove(piece4, pSub.x, pSub.y, 10, Qt.LeftButton);
                wait(20);
                compare(calWin.dragHoverCalId, "", "subscribed/read-only calendar refused as sidebar drop target");

                const pPers = persRow.mapToItem(piece4, persRow.width / 2, persRow.height / 2);
                mouseMove(piece4, pPers.x, pPers.y, 10, Qt.LeftButton);
                wait(20);
                compare(calWin.dragHoverCalId, "personal-1", "writable Personal calendar highlighted");

                mouseRelease(piece4, pPers.x, pPers.y, Qt.LeftButton);
                wait(60);
                compare(calWin.calendarOf("personal-1").events.length, 1, "event moved to Personal calendar");
                compare(calWin.calendarOf("work-1").events.length, 1, "work-1 now has 1 remaining event");

                // 5. Direct setCalendar into subscribed calendar is also refused
                const key = calWin.events.find(e => e.calendar === "work-1").key;
                verify(!calWin.setCalendar(key, "sub-1"), "setCalendar refuses subscribed calendar");
                compare(calWin.calendarOf("sub-1").events.length, 0, "subscribed calendar untouched");
            }
        }
    }
}
`,
                );
                if (run.status !== 0)
                    throw new Error(`Calendar DnD test failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("PASS   : qmltestrunner::CalendarEventDragDrop::test_calendar_drag_move_option_copy_escape_and_refused_targets()");
            } finally {
                rmSync(mod.rootTmpDir, { recursive: true, force: true });
            }
        },
        30000,
    );

    test.skipIf(!RUNNER)(
        "Round ABV: Real OS QDragEnterEvent/QDropEvent (QMimeData::setUrls) into Mail, Notes, Messages & TextEdit — visual drop rings, accepted file:// drops & refused non-file / locked / read-only / no-chat targets",
        () => {
            const flags = qtPkgFlags(["Qt6Quick", "Qt6Qml", "Qt6Widgets", "Qt6Gui", "Qt6Core"]);
            expect(flags).not.toBeNull();
            const tmp = mkdtempSync(join(tmpdir(), "ambrosia-abv-drops-"));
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
    function mailFilePath(u) { return String(u || "").replace(/^file:\\/\\//, ""); }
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
    property var messages: []
    property var drafts: []
    property var rules: []
    property var importedEmls: []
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
    function filtered() { return []; }
    function messageById() { return ({}); }
    function markRead() {}
    function toggleFlag() {}
    function moveMessage() {}
    function deleteMessage() {}
    function importEmlFile(p, mb) {
        importedEmls = importedEmls.concat([{ path: p, mailbox: mb }]);
        return "eml-1";
    }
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
                {
                    name: "Printer",
                    singleton: true,
                    source: `import QtQuick\nQtObject { property var printers: []; property string defaultPrinter: "" }`,
                },
                {
                    name: "Typing",
                    source: `import QtQuick\nQtObject { property var textDocument: null; property bool smartQuotes: false; property bool smartDashes: false; property bool smartLinks: false; property bool textReplacement: false; function applyAll() {} }`,
                },
                {
                    name: "Spelling",
                    source: `import QtQuick\nQtObject { property var textDocument: null; property bool enabled: false; property bool checkGrammar: false; property string language: "en_US"; function suggestions() { return []; } function replaceWord() {} function ignoreWord() {} function learnWord() {} function checkNow() {} }`,
                },
            ]);
            const notesMod = buildAppModule(ROOT, "notes", "Notes", [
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
    property bool speaking: false
    property bool hour24: false
    property bool dayFirst: false
    signal showRequested()
    signal newNoteRequested()
    signal filesGiven(var files)
    signal picturesChosen(var urls)
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function copy(t) {}
    function openUrl(u) {}
    function reveal(p) {}
    function speak(t) { return false; }
    function stopSpeaking() {}
    function shareText(t, s, b) {}
    function takeFiles() { return []; }
    function takeNewNote() { return false; }
    function choosePictures() {}
    function makePrintPdf() { return false; }
    function exportPdf() { return true; }
    function exportMarkdown() { return true; }
    function hashPassword(p) { return "h:" + p; }
    function verifyPassword(p, h) { return h === "h:" + p; }
    function lockNote(t, p) { return "LOCKED:" + t; }
    function unlockNote(t, p) { return t.replace(/^LOCKED:/, ""); }
}`,
                },
                {
                    name: "Store",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    property string root: "/tmp/notes"
    property string attachments: "/tmp/notes/.attachments"
    signal changed()
    function folders() { return ["Notes"]; }
    function read() {
        return [
            { folder: "Notes", id: "n1", stamp: 1700000000000, text: "# Editable Note\\n\\nHello world." },
            { folder: "Notes", id: "n2", stamp: 1700000000001, text: "---\\nlocked: true\\n---\\n# Locked Note\\n\\nSecret." }
        ];
    }
    function one(f, id) {
        const list = read();
        for (let i = 0; i < list.length; ++i)
            if (list[i].folder === f && list[i].id === id) return list[i];
        return ({ folder: f, id: id, stamp: 0, text: "" });
    }
    function stampOf(f, id) { return one(f, id).stamp; }
    function write(f, id, text) { return true; }
    function remove(f, id) { return true; }
    function move(from, id, to) { return true; }
    function addFolder(n) { return true; }
    function renameFolder(o, n) { return true; }
    function removeFolder(n) { return true; }
    function attach(u) { return "att-1.png"; }
    function attachmentPath(n) { return "/tmp/" + n; }
    function smartFolders() { return []; }
    function readSmartFolders() { return "[]"; }
    function writeSmartFolders(s) { return true; }
    function cleanAttachments() {}
}`,
                },
                {
                    name: "Editor",
                    source: `import QtQuick
QtObject {
    objectName: "fakeDropEditor"
    property var document: null
    property string monoFamily: "Menlo"
    property color linkColor: "#e5b832"
    property real textScale: 1.0
    property bool sortCheckedItems: false
    property string attachments: ""
    property int cursorPosition: 0
    property int selectionStart: 0
    property int selectionEnd: 0
    property bool dark: false
    property bool readOnly: false
    property string kind: "body"
    property bool quote: false
    property bool checked: false
    property bool bold: false
    property bool italic: false
    property bool underline: false
    property bool strike: false
    property string highlight: ""
    property string link: ""
    property bool inTable: false
    property var tableCells: []
    property var ticks: []
    property var marks: []
    property var insertPicturesCalls: []
    property var _paras: [{ kind: "title", level: 0, checked: false, quote: false, runs: [{ text: "Editable Note", bold: false, italic: false, underline: false, strike: false }] }]
    signal changed()
    signal edited()
    signal tablesChanged()
    function setParagraphs(p) { _paras = p ? p.slice() : []; }
    function paragraphs() { return _paras; }
    function count() { return 0; }
    function find() { return ({}); }
    function insertPictures(urls) { insertPicturesCalls = insertPicturesCalls.concat([Array.from(urls || []).map(String)]); return true; }
    function picturesIn() { return []; }
    function hasChecklist() { return false; }
    function isEmpty() { return false; }
    function table() { return ({}); }
    function linkHere() { return ({ link: "" }); }
    function linkAt() { return ({}); }
}`,
                },
                {
                    name: "Typing",
                    source: `import QtQuick\nQtObject { property var document: null; property bool smartQuotes: false; property bool smartDashes: false; property bool smartLinks: false; property bool textReplacement: false }`,
                },
                {
                    name: "Spelling",
                    source: `import QtQuick\nQtObject { property var document: null; property int cursorPosition: 0; property bool active: false; property real viewTop: 0; property real viewBottom: 0; property real across: 0; property bool enabled: false; property bool checkGrammar: false; property bool autoCorrect: false; property bool available: false; property var languages: []; property string language: ""; property var underlines: []; property var marks: []; function next() { return ({}); } function suggestions() { return []; } function replaceWord() {} function ignoreWord() {} function learnWord() {} function learn() {} function ignore() {} function replace() {} function recheck() {} }`,
                },
                {
                    name: "SelectionShape",
                    source: `import QtQuick\nItem { property var document: null; property int start: 0; property int end: 0; property real viewTop: 0; property real viewBottom: 0; property real across: 0; property int laid: 0; property var edit: null; property color color: "transparent"; property var rects: []; property bool active: false; property int selectionStart: 0; property int selectionEnd: 0; property int radius: 0; function update() {} }`,
                },
            ]);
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
    function copyText(t) {}
    function openUrl(u) {}
    function playSendSound() {}
    function chooseAttachment() {}
    function saveTextFile(n, t) {}
    function makePrintPdf() { return false; }
    function parseMessageUrl(u) { return ({}); }
    function takeInitialUrl() { return ""; }
    function takeNewMessage() { return false; }
    function speak(t) {}
    function stopSpeaking() {}
    function verifyConfKey() { return true; }
}`,
                },
                {
                    name: "MessagesClient",
                    singleton: true,
                    source: `import QtQuick
QtObject {
    objectName: "fakeMessagesClient"
    property bool connected: true
    property string statusText: "Connected"
    property string activeChatGuid: "chat-1"
    property var chats: [{ guid: "chat-1", displayName: "Alice", preview: "Hi", timeLabel: "Now", unread: false, service: "iMessage", isGroup: false, handle: "alice@example.com" }]
    property var activeMessages: []
    property var activeChat: ({ guid: "chat-1", displayName: "Alice", handle: "alice@example.com", service: "iMessage", isGroup: false })
    property var attachmentsSent: []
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
    function sendAttachment(url) {
        attachmentsSent = attachmentsSent.concat([String(url)]);
        return true;
    }
    function sendTapback() {}
    function deleteChat() {}
    function deleteMessage() {}
    function openAttachment() {}
    function revealAttachment() {}
    function saveAttachment() {}
}`,
                },
                {
                    name: "Typing",
                    source: `import QtQuick\nQtObject { property var editor: null; property bool smartQuotes: false; property bool smartDashes: false; property bool spelling: false; function offerSpellMenu(x, y) {} }`,
                },
            ]);
            const teMod = buildAppModule(ROOT, "textedit", "TextEditor", [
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
    property bool speaking: false
    property var fontFamilies: ["Helvetica", "Menlo"]
    property var families: ["Helvetica", "Menlo"]
    property string lastError: ""
    function decorate(w, r) {}
    function shown(w) {}
    function activate(w) {}
    function titleBarDoubleClick(w) {}
    function offerWindowMenu(x, y) {}
    function canonicalUrl(u) { return String(u || ""); }
    function read(u) { return ""; }
    function write(u, t, e) { return true; }
    function exists(u) { return false; }
    function isLocked(u) { return false; }
    function setLocked(u, on) { return true; }
    function modifiedTime(u) { return 0; }
    function fileStamp(u) { return ""; }
    function discard(u) { return true; }
    function relocate(o, n) { return true; }
    function copyText(t) {}
    function openUrl(u) {}
    function speak(t) { return false; }
    function stopSpeaking() {}
    function chooseOpen() {}
    function chooseSave() {}
    function chooseAttachments() {}
    function chooseExportPdf() {}
    function makePrintPdf() { return false; }
    function stylesOf() { return ["Regular", "Bold"]; }
    function styles() { return ["Regular", "Bold"]; }
    function shareText() {}
}`,
                },
                {
                    name: "Places",
                    singleton: true,
                    source: `import QtQuick\nQtObject { property var recent: []; property var tags: []; function tagsOf() { return []; } function applyTags() { return true; } function record() {} function clear() {} }`,
                },
                {
                    name: "Editor",
                    source: `import QtQuick
QtObject {
    objectName: "fakeTextEditor"
    property var document: null
    property string monoFamily: "Menlo"
    property color linkColor: "#007aff"
    property real textScale: 1.0
    property bool sortCheckedItems: false
    property bool dark: false
    property color accent: "#007aff"
    property bool readOnly: false
    property int cursorPosition: 0
    property int selectionStart: 0
    property int selectionEnd: 0
    property bool modified: false
    property bool canUndo: false
    property bool canRedo: false
    property string family: "Helvetica"
    property string style: "Regular"
    property real size: 12
    property bool bold: false
    property bool italic: false
    property bool underline: false
    property bool strike: false
    property color color: "#000000"
    property color highlight: "transparent"
    property int alignment: 0
    property real lineHeight: 1.0
    property string listKind: ""
    property real leftIndent: 0
    property real firstIndent: 0
    property real rightIndent: 0
    property var tabStops: []
    property var tableCells: []
    property var attachments: []
    property var attachedFiles: []
    signal formatChanged()
    signal tablesChanged()
    function fill() {}
    function startRich() {}
    function startPlain() {}
    function marks() { return []; }
    function storedName() { return "Helvetica"; }
    function extract() { return ""; }
    function attach(urls) { attachedFiles = attachedFiles.concat(Array.from(urls || []).map(String)); return true; }
    function attachFile(u) { attachedFiles = attachedFiles.concat([String(u)]); return true; }
    function insertFiles(urls) { return attach(urls); }
    function count() { return 0; }
    function find() { return ({}); }
    function stats() { return ({ chars: 0, words: 0, lines: 1 }); }
    function undo() {}
    function redo() {}
}`,
                },
                {
                    name: "Typing",
                    source: `import QtQuick\nQtObject { property var document: null; property var textDocument: null; property bool smartQuotes: false; property bool smartDashes: false; property bool smartLinks: false; property bool textReplacement: false; property string doubleQuoteStyle: "curly"; property string singleQuoteStyle: "curly"; function applyAll() {} function typed() { return false; } }`,
                },
                {
                    name: "Spelling",
                    source: `import QtQuick\nQtObject { property var document: null; property int cursorPosition: 0; property bool active: false; property bool enabled: false; property bool checkGrammar: false; property string language: "en_US"; property real viewTop: 0; property real viewBottom: 0; property real across: 0; property var marks: []; function suggestions() { return []; } function replaceWord() {} function ignoreWord() {} function learnWord() {} function checkNow() {} }`,
                },
                {
                    name: "SelectionShape",
                    source: `import QtQuick\nItem { property var document: null; property var target: null; property var editor: null; property int start: 0; property int end: 0; property real viewTop: 0; property real viewBottom: 0; property real across: 0; property int laid: 0; property bool cells: false; property color color: "transparent"; property var rects: []; property bool active: false }`,
                },
            ]);

            try {
                const cppPath = join(tmp, "abv_real_drops.cpp");
                const binPath = join(tmp, "abv_real_drops");
                writeFileSync(
                    cppPath,
                    `#include <QApplication>
#include <QCoreApplication>
#include <QDragEnterEvent>
#include <QDragLeaveEvent>
#include <QDragMoveEvent>
#include <QDropEvent>
#include <QMimeData>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <QUrl>
#include <cassert>
#include <iostream>

static QObject *findByName(QObject *node, const QString &name) {
    if (!node) return nullptr;
    if (node->objectName() == name) return node;
    if (auto *w = qobject_cast<QQuickWindow *>(node)) {
        if (QObject *hit = findByName(w->contentItem(), name)) return hit;
    }
    for (QObject *c : node->children()) {
        if (QObject *hit = findByName(c, name)) return hit;
    }
    if (auto *item = qobject_cast<QQuickItem *>(node)) {
        for (QQuickItem *c : item->childItems()) {
            if (QObject *hit = findByName(c, name)) return hit;
        }
    }
    return nullptr;
}

static bool sendRealDrop(QQuickWindow *win, QQuickItem *target, QQuickItem *ring, const QMimeData *mime, bool &enterAccepted, bool &ringShown) {
    QPointF pt = target->mapToScene(QPointF(target->width() * 0.5, target->height() * 0.5));
    QPoint pos = pt.toPoint();
    QDragEnterEvent enterEv(pos, Qt::CopyAction, mime, Qt::LeftButton, Qt::NoModifier);
    QCoreApplication::sendEvent(win, &enterEv);
    QDragMoveEvent moveEv(pos, Qt::CopyAction, mime, Qt::LeftButton, Qt::NoModifier);
    QCoreApplication::sendEvent(win, &moveEv);
    QCoreApplication::processEvents();
    enterAccepted = enterEv.isAccepted() || moveEv.isAccepted();
    ringShown = ring ? ring->isVisible() : false;
    if (!enterAccepted) {
        QDragLeaveEvent leaveEv;
        QCoreApplication::sendEvent(win, &leaveEv);
        QCoreApplication::processEvents();
        return false;
    }
    QDropEvent dropEv(pt, Qt::CopyAction, mime, Qt::LeftButton, Qt::NoModifier);
    QCoreApplication::sendEvent(win, &dropEv);
    QCoreApplication::processEvents();
    return dropEv.isAccepted();
}

int main(int argc, char **argv) {
    qputenv("QT_QPA_PLATFORM", "offscreen");
    QApplication app(argc, argv);
    const QString distQml = QString::fromLocal8Bit(argv[1]);
    const QString stubsQml = QString::fromLocal8Bit(argv[2]);
    const QString mailImport = QString::fromLocal8Bit(argv[3]);
    const QString notesImport = QString::fromLocal8Bit(argv[4]);
    const QString msgImport = QString::fromLocal8Bit(argv[5]);
    const QString teImport = QString::fromLocal8Bit(argv[6]);

    // 1. MailWindow + ComposeSheet
    {
        QQmlEngine eng;
        eng.addImportPath(mailImport); eng.addImportPath(stubsQml); eng.addImportPath(distQml);
        QQmlComponent comp(&eng);
        comp.setData("import QtQuick\\nimport Ambrosia\\nimport Mail\\nMailWindow { visible: true; width: 1000; height: 700 }\\n", QUrl("qrc:/m.qml"));
        if (!comp.isReady()) { std::cerr << "MAIL_ERR: " << comp.errorString().toStdString() << "\\n"; return 2; }
        QObject *obj = comp.create();
        auto *win = qobject_cast<QQuickWindow *>(obj);
        assert(win != nullptr);
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();

        auto *winDrop = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("mailWindowDropArea")));
        auto *winRing = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("mailFileDropRing")));
        auto *compDrop = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("composeDropArea")));
        auto *compRing = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("composeFileDropRing")));
        assert(winDrop && winRing && compDrop && compRing);
        assert(!winRing->isVisible() && !compRing->isVisible());

        // Refused: https URL
        {
            QMimeData bad; bad.setUrls({QUrl(QStringLiteral("https://example.com/x.pdf"))});
            bool ent = true, rng = true;
            sendRealDrop(win, winDrop, winRing, &bad, ent, rng);
            assert(!ent && !rng);
        }
        // Accepted: .eml while viewing virtual 'sent' -> imports into 'inbox' fallback + lights drop ring
        win->setProperty("mailbox", QStringLiteral("sent"));
        {
            QMimeData eml; eml.setUrls({QUrl(QStringLiteral("file:///tmp/hello.eml"))});
            bool ent = false, rng = false;
            bool ok = sendRealDrop(win, winDrop, winRing, &eml, ent, rng);
            assert(ent && rng && ok);
            assert(!winRing->isVisible());
        }
        // Accepted: PDF opens ComposeSheet, then PNG drops onto ComposeSheet lighting composeFileDropRing
        {
            QMimeData pdf; pdf.setUrls({QUrl(QStringLiteral("file:///tmp/report.pdf"))});
            bool ent = false, rng = false;
            assert(sendRealDrop(win, winDrop, winRing, &pdf, ent, rng) && ent && rng);
            assert(win->property("composing").toBool());
            QMimeData bad; bad.setUrls({QUrl(QStringLiteral("https://example.com/nope"))});
            bool bent = true, brng = true;
            sendRealDrop(win, compDrop, compRing, &bad, bent, brng);
            assert(!bent && !brng);
            QMimeData png; png.setUrls({QUrl(QStringLiteral("file:///tmp/pic.png"))});
            bool cent = false, crng = false;
            assert(sendRealDrop(win, compDrop, compRing, &png, cent, crng) && cent && crng);
        }
        delete obj;
    }

    // 2. NotesWindow (NotePane)
    {
        QQmlEngine eng;
        eng.addImportPath(notesImport); eng.addImportPath(stubsQml); eng.addImportPath(distQml);
        QQmlComponent comp(&eng);
        comp.setData("import QtQuick\\nimport Ambrosia\\nimport Notes\\nNotesWindow { visible: true; width: 1000; height: 660 }\\n", QUrl("qrc:/n.qml"));
        if (!comp.isReady()) { std::cerr << "NOTES_ERR: " << comp.errorString().toStdString() << "\\n"; return 3; }
        QObject *obj = comp.create();
        auto *win = qobject_cast<QQuickWindow *>(obj);
        assert(win != nullptr);
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();
        QMetaObject::invokeMethod(win, "chooseFolder", Q_ARG(QVariant, QStringLiteral("Notes")));
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();
        QMetaObject::invokeMethod(win, "choose", Q_ARG(QVariant, QStringLiteral("Notes/n1")));
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();

        auto *drop = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("notesDropArea")));
        auto *ring = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("notesDropRing")));
        assert(drop && ring && drop->isEnabled());
        {
            QMimeData bad; bad.setUrls({QUrl(QStringLiteral("https://example.com/p.png"))});
            bool ent = true, rng = true;
            sendRealDrop(win, drop, ring, &bad, ent, rng);
            assert(!ent && !rng);
        }
        {
            QMimeData good; good.setUrls({QUrl(QStringLiteral("file:///tmp/note-pic.png"))});
            bool ent = false, rng = false;
            assert(sendRealDrop(win, drop, ring, &good, ent, rng) && ent && rng);
        }
        // Locked note disables DropArea!
        QMetaObject::invokeMethod(win, "choose", Q_ARG(QVariant, QStringLiteral("Notes/n2")));
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();
        assert(!drop->isEnabled());
        delete obj;
    }

    // 3. MessagesWindow
    {
        QQmlEngine eng;
        eng.addImportPath(msgImport); eng.addImportPath(stubsQml); eng.addImportPath(distQml);
        QQmlComponent comp(&eng);
        comp.setData("import QtQuick\\nimport Ambrosia\\nimport Messages\\nMessagesWindow { visible: true; width: 1000; height: 700 }\\n", QUrl("qrc:/msg.qml"));
        if (!comp.isReady()) { std::cerr << "MSG_ERR: " << comp.errorString().toStdString() << "\\n"; return 4; }
        QObject *obj = comp.create();
        auto *win = qobject_cast<QQuickWindow *>(obj);
        assert(win != nullptr);
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();

        auto *drop = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("messagesDropArea")));
        auto *ring = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("messagesDropRing")));
        assert(drop && ring && drop->isEnabled());
        {
            QMimeData bad; bad.setUrls({QUrl(QStringLiteral("https://example.com/a.jpg"))});
            bool ent = true, rng = true;
            sendRealDrop(win, drop, ring, &bad, ent, rng);
            assert(!ent && !rng);
        }
        {
            QMimeData good; good.setUrls({QUrl(QStringLiteral("file:///tmp/clip.jpg"))});
            bool ent = false, rng = false;
            assert(sendRealDrop(win, drop, ring, &good, ent, rng) && ent && rng);
        }
        // No active conversation disables DropArea!
        QObject *client = eng.singletonInstance<QObject *>(QStringLiteral("Messages"), QStringLiteral("MessagesClient"));
        assert(client != nullptr);
        assert(client->property("attachmentsSent").toList().size() == 1);
        client->setProperty("activeChatGuid", QStringLiteral(""));
        for (int i = 0; i < 5; ++i) QCoreApplication::processEvents();
        assert(!drop->isEnabled());
        delete obj;
    }

    // 4. TextEdit EditorWindow
    {
        QQmlEngine eng;
        eng.addImportPath(teImport); eng.addImportPath(stubsQml); eng.addImportPath(distQml);
        QQmlComponent comp(&eng);
        comp.setData("import QtQuick\\nimport Ambrosia\\nimport TextEditor\\nEditorWindow { property QtObject _m: QtObject { function closed(w) {} }; app: _m; visible: true; rich: true; width: 720; height: 600 }\\n", QUrl("qrc:/te.qml"));
        if (!comp.isReady()) { std::cerr << "TE_ERR: " << comp.errorString().toStdString() << "\\n"; return 5; }
        QObject *obj = comp.create();
        auto *win = qobject_cast<QQuickWindow *>(obj);
        assert(win != nullptr);
        for (int i = 0; i < 10; ++i) QCoreApplication::processEvents();

        auto *drop = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("textEditDropArea")));
        auto *ring = qobject_cast<QQuickItem *>(findByName(win, QStringLiteral("textEditDropRing")));
        assert(drop && ring && drop->isEnabled());
        {
            QMimeData bad; bad.setUrls({QUrl(QStringLiteral("https://example.com/img.png"))});
            bool ent = true, rng = true;
            sendRealDrop(win, drop, ring, &bad, ent, rng);
            assert(!ent && !rng);
        }
        {
            QMimeData good; good.setUrls({QUrl(QStringLiteral("file:///tmp/photo.png"))});
            bool ent = false, rng = false;
            assert(sendRealDrop(win, drop, ring, &good, ent, rng) && ent && rng);
        }
        // Read-only rich document disables DropArea!
        win->setProperty("readOnly", true);
        for (int i = 0; i < 5; ++i) QCoreApplication::processEvents();
        assert(!drop->isEnabled());
        // Plain-text document disables DropArea!
        win->setProperty("readOnly", false);
        win->setProperty("rich", false);
        for (int i = 0; i < 5; ++i) QCoreApplication::processEvents();
        assert(!drop->isEnabled());
        delete obj;
    }

    std::cout << "ALL_FOUR_REAL_DROPS_OK\\n";
    return 0;
}
`,
                );
                const cxx = spawnSync("c++", ["-std=c++20", "-O1", cppPath, "-o", binPath, ...flags!], { encoding: "utf8" });
                if (cxx.status !== 0)
                    throw new Error(`abv_real_drops compile failed:\n${cxx.stderr}`);
                const run = spawnSync(
                    binPath,
                    [
                        join(ROOT, "dist/qml"),
                        join(ROOT, "tools/qmlshot/stubs"),
                        mailMod.rootTmpDir,
                        notesMod.rootTmpDir,
                        msgMod.rootTmpDir,
                        teMod.rootTmpDir,
                    ],
                    { encoding: "utf8", timeout: 25000 },
                );
                if (run.status !== 0)
                    throw new Error(`abv_real_drops failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
                expect(run.stdout).toContain("ALL_FOUR_REAL_DROPS_OK");
            } finally {
                rmSync(tmp, { recursive: true, force: true });
                rmSync(mailMod.rootTmpDir, { recursive: true, force: true });
                rmSync(notesMod.rootTmpDir, { recursive: true, force: true });
                rmSync(msgMod.rootTmpDir, { recursive: true, force: true });
                rmSync(teMod.rootTmpDir, { recursive: true, force: true });
            }
        },
        45000,
    );

    test.skipIf(!RUNNER)(
        "Round ABV: Photos -> Files (Carried.qml text/uri-list CopyAction, Escape cancel, album/smart-album guards) & Files dropOn (Option-copy, CopyAction refuses Trash, same-folder & virtual-scheme refused, spring-loaded Escape snap-back)",
        () => {
            // A. PhotosWindow
            const photosMod = buildAppModule(ROOT, "photos", "Photos", [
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
    function setDesktopPicture(p) { return true; }
    function share(t, p) {}
    function copySubject(p) { return false; }
    function copyLiveText(p) { return ""; }
    function stayAwake(on) {}
    function chooseMusicFile() {}
    function startMusicLibraryScan() {}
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
        { id: "a1", name: "Trips", count: 1 },
        { id: "a2", name: "Favorites Trip", count: 0 }
    ]
    property var smartAlbums: [{ id: "sa1", name: "Smart Shots", rules: [] }]
    property var albumFolders: []
    property var folders: []
    property var duplicateGroups: []
    property var addToAlbumCalls: []
    signal changed()
    signal brought(int count)
    signal slideshowExported(bool ok, string outputPath)
    signal rescanFinished(bool ok, int count, string error)
    signal saveError(string message)
    function countOf(s) { return s === "library" ? 1 : 0; }
    function setRoot(p) {}
    function rescan() {}
    function addresses(paths) { return Array.from(paths || []).map(p => "file://" + p); }
    function addToAlbum(id, paths) { addToAlbumCalls = addToAlbumCalls.concat([{ id: id, paths: Array.from(paths || []) }]); }
    function albumName(id) { const a = albums.find(x => x.id === id); return a ? a.name : ""; }
    function smartAlbumName(id) { return "Smart Shots"; }
    function albumFolderName(id) { return ""; }
    function albumPhotos(id) { return id === "a1" ? ["/tmp/Pictures/beach.jpg"] : []; }
    function isFavorite() { return false; }
    function isHidden() { return false; }
    function title() { return "Beach"; }
    function caption() { return ""; }
    function keywords() { return []; }
    function allKeywords() { return []; }
    function recentLibraries() { return []; }
    function activeJobCount() { return 0; }
    function cancelAllJobsAndWait() {}
    function makePrintPdf() { return false; }
}`,
                },
                {
                    name: "Shelf",
                    source: `import QtQuick
ListModel {
    property string source: "library"
    property string query: ""
    property string sort: "date"
    property bool ascending: true
    property var days: []
    property var months: []
    property var years: []
    signal refilled()
    Component.onCompleted: {
        append({ path: "/tmp/Pictures/beach.jpg", key: "beach", name: "beach.jpg", video: false, duration: 0, day: "2026-12-01", width: 800, height: 600, favorite: false, hidden: false });
    }
    function pathAt(r) { return (r >= 0 && r < count) ? get(r).path : ""; }
    function rowOf(p) { return p === "/tmp/Pictures/beach.jpg" ? 0 : -1; }
    function rowAt() { return 0; }
    function rowsIn() { return []; }
    function dayOf(r) { return "2026-12-01"; }
}`,
                },
            ]);
            try {
                const runPhotos = runQmlWindowTest(
                    ROOT,
                    photosMod.rootTmpDir,
                    "tst_photos_dnd.qml",
                    `import QtQuick
import QtTest
import Ambrosia
import Photos

Item {
    width: 1100; height: 720
    ${QML_FIND_HELPER}

    PhotosWindow {
        id: photosWin
        visible: true
        width: 1100; height: 720

        TestCase {
            name: "PhotosDragOutAndAlbumDrop"
            when: windowShown

            function test_photos_drag_out_escape_and_album_guards() {
                wait(80);
                photosWin.sidebarShown = true;
                photosWin.go("library");
                wait(40);

                // 1. startDrag populates dragPaths and dragWanted, Escape cancels cleanly!
                photosWin.startDrag(0);
                compare(photosWin.dragPaths.length, 1);
                compare(photosWin.dragPaths[0], "/tmp/Pictures/beach.jpg");
                verify(photosWin.dragWanted, "dragWanted set while Carried.qml grabs image");

                keyClick(Qt.Key_Escape);
                wait(20);
                verify(!photosWin.dragWanted && !photosWin.dragging, "Escape cancels pending/active Photos drag");
                compare(photosWin.dragPaths.length, 0);

                // 2. Dropping onto a user album adds photo; dropping onto current album is refused
                photosWin.dragPaths = ["/tmp/Pictures/beach.jpg"];
                photosWin.dropOnAlbum("a2");
                compare(Library.addToAlbumCalls.length, 1, "drop on user album a2 accepted");
                compare(Library.addToAlbumCalls[0].id, "a2");

                photosWin.go("album:a2");
                wait(20);
                photosWin.dropOnAlbum("a2");
                compare(Library.addToAlbumCalls.length, 1, "dropping onto current album a2 refused");
            }
        }
    }
}
`,
                );
                if (runPhotos.status !== 0)
                    throw new Error(`Photos DnD failed (${runPhotos.status}):\nstdout=${runPhotos.stdout}\nstderr=${runPhotos.stderr}`);
                expect(runPhotos.stdout).toContain("PASS   : qmltestrunner::PhotosDragOutAndAlbumDrop::test_photos_drag_out_escape_and_album_guards()");
            } finally {
                rmSync(photosMod.rootTmpDir, { recursive: true, force: true });
            }

            // B. Files FinderWindow (Photos->Files CopyAction, Option-copy, Trash refusal, virtual refusal, spring-loaded Escape)
            const filesMod = buildAppModule(ROOT, "files", "Files", [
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
    property bool panelMode: false
    property bool springLoading: true
    property int testModifiers: 0
    property var expand: []
    property string select: ""
    property string view: ""
    property bool full: false
    signal openRequested(url u)
    signal showSettingsRequested()
    function modifiers() { return testModifiers; }
    function openWindow(u) {}
    function openPanel(p) {}
    function remember() {}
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
    property var moveCalls: []
    property var copyCalls: []
    property var trashCalls: []
    signal finished(int id, var urls, bool ok)
    signal progressChanged()
    function dropMoves(urls, dir) { return true; }
    function move(urls, dir) { moveCalls = moveCalls.concat([{ urls: Array.from(urls).map(String), dir: String(dir) }]); return 1; }
    function copy(urls, dir) { copyCalls = copyCalls.concat([{ urls: Array.from(urls).map(String), dir: String(dir) }]); return 2; }
    function trash(urls) { trashCalls = trashCalls.concat([Array.from(urls).map(String)]); return 3; }
    function newFolder(dir) { return 4; }
    function newFolderNamed(dir, n) { return 5; }
    function newFolderWithSelection() { return 6; }
    function rename() { return 7; }
    function duplicate() { return 8; }
    function makeAlias() { return 9; }
    function deletePermanently() { return 10; }
    function cut() {}
    function paste() { return 11; }
    function canPaste() { return false; }
    function copyText() {}
    function copyPathnames() {}
    function undo() {}
    function redo() {}
    function compress() { return 12; }
    function compressWithOptions() { return 13; }
    function expand() { return 14; }
    function emptyTrash() {}
    function aliasTarget() { return ""; }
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
    property url newWindowUrl: "file:///tmp/home/Documents"
    signal folderViewsChanged()
    function viewDefaults() { return ({}); }
    function saveViewDefaults() {}
    function folderOptions() { return ({}); }
    function folderOptionsFor() { return ({}); }
    function setFolderOption() {}
    function clearFolderOptions() {}
    function resolveFolderView() { return ({ view: "", browseIn: false }); }
    function effectiveViewFor() { return ""; }
    function setFolderView() {}
    function recordRecentFolder() {}
    function setDefaultsFromFolder() {}
    function usedScope() {}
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
    property var favorites: []
    property var locations: []
    property var icloudItems: []
    property var sections: []
    signal ejected(url u)
    function volumeOf() { return ({}); }
    function titleOf() { return "Documents"; }
    function crumbs(u) { return [{ name: "Documents", url: u }]; }
    function place() { return "documents"; }
    function eject() {}
    function urlFor() { return documents; }
    function isTrashEmpty() { return true; }
}`,
                },
                {
                    name: "Tags",
                    singleton: true,
                    source: `import QtQuick
QtObject { property var all: []; signal changed(); function colorOf() { return ""; } function add() {} function remove() {} function rename() {} function removeTag() {} }`,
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
    function indexOf() { return -1; }
    function rowOf() { return -1; }
    function urlAt() { return ""; }
    function isDirAt() { return false; }
    function nameAt() { return ""; }
    function infoAt() { return ({}); }
    function rowsOf() { return []; }
    function isExpanded() { return false; }
    function setExpanded() {}
    function parentRow() { return -1; }
    function setSort() {}
}`,
                },
                {
                    name: "ItemInfo",
                    source: `import QtQuick
QtObject { property url url: ""; property bool exists: false; property string name: ""; property string title: ""; property string displayName: ""; property bool isDir: false; property string kind: ""; property string badge: ""; property string preview: "generic"; property url fileUrl: ""; property size pictureSize: Qt.size(0, 0); property var details: []; property string text: ""; property string where: ""; property string created: ""; property string modified: ""; property string modifiedShort: ""; property string modifiedSeconds: ""; property string lastOpened: ""; property string sizeText: ""; property var tags: []; property bool locked: false; property bool extensionHidden: false; property bool canLock: false; property bool canHideExtension: false; property string comments: ""; property var permissions: []; property string thumb: "" }`,
                },
                {
                    name: "DocumentFlow",
                    source: `import QtQuick
QtObject { property url url: ""; property string thumb: ""; property color ink: "#000000"; property int pages: 0; property bool loading: false; property string error: ""; function pageSize() { return Qt.size(600, 800); } }`,
                },
            ]);
            try {
                const runFiles = runQmlWindowTest(
                    ROOT,
                    filesMod.rootTmpDir,
                    "tst_files_dnd.qml",
                    `import QtQuick
import QtTest
import Ambrosia
import Files

Item {
    width: 960; height: 640
    ${QML_FIND_HELPER}

    FinderWindow {
        id: finderWin
        visible: true
        startUrl: "file:///tmp/home/Documents"
        width: 960; height: 640

        TestCase {
            name: "FilesDropAndSpringLoad"
            when: windowShown

            function test_files_drop_option_copy_refused_and_spring_escape() {
                wait(80);
                // 1. Photos -> Files copy-only drag (Qt.CopyAction) copies into folder & refuses Trash
                const a1 = finderWin.dropOn(["file:///tmp/Pictures/beach.jpg"], "file:///tmp/home/Documents", Qt.CopyAction);
                compare(a1, Qt.CopyAction, "Photos CopyAction drop copies into Files folder");
                compare(FileOps.copyCalls.length, 1);
                compare(FileOps.moveCalls.length, 0);

                const aTrashRefused = finderWin.dropOn(["file:///tmp/Pictures/beach.jpg"], "trash:/", Qt.CopyAction);
                compare(aTrashRefused, Qt.IgnoreAction, "Copy-only Photos drag refused by Trash");
                compare(FileOps.trashCalls.length, 0);

                // 2. Same-disk Files move vs Option (Alt) copy
                App.testModifiers = 0;
                const aMove = finderWin.dropOn(["file:///tmp/home/Downloads/a.txt"], "file:///tmp/home/Documents", Qt.CopyAction | Qt.MoveAction);
                compare(aMove, Qt.MoveAction, "normal Files drop moves");
                compare(FileOps.moveCalls.length, 1);

                App.testModifiers = Qt.AltModifier;
                const aCopy = finderWin.dropOn(["file:///tmp/home/Downloads/a.txt"], "file:///tmp/home/Documents", Qt.CopyAction | Qt.MoveAction);
                compare(aCopy, Qt.CopyAction, "Option-held Files drop copies");
                compare(FileOps.copyCalls.length, 2);
                App.testModifiers = 0;

                // 3. Refused targets: same-folder move without Option, and virtual schemes (search:, recents:, tags:)
                const aSame = finderWin.dropOn(["file:///tmp/home/Documents/stay.txt"], "file:///tmp/home/Documents", Qt.CopyAction | Qt.MoveAction);
                compare(aSame, Qt.IgnoreAction, "same-folder move without Option refused");
                compare(finderWin.dropOn(["file:///tmp/home/Downloads/a.txt"], "search:/?q=test", Qt.CopyAction | Qt.MoveAction), Qt.IgnoreAction, "search: refused");
                compare(finderWin.dropOn(["file:///tmp/home/Downloads/a.txt"], "recents:/", Qt.CopyAction | Qt.MoveAction), Qt.IgnoreAction, "recents: refused");
                compare(finderWin.dropOn(["file:///tmp/home/Downloads/a.txt"], "tags:/Work", Qt.CopyAction | Qt.MoveAction), Qt.IgnoreAction, "tags: refused");

                // 4. Spring-loaded folders + Escape snaps back to springOrigin!
                wait(20);
                compare(String(finderWin.url), "file:///tmp/home/Documents");
                finderWin.springOver("file:///tmp/home/Documents/SubFolder");
                compare(finderWin.springTarget, "file:///tmp/home/Documents/SubFolder");
                finderWin.springOpen();
                wait(30);
                compare(String(finderWin.url), "file:///tmp/home/Documents/SubFolder", "springOpen navigated into SubFolder");
                verify(finderWin.springOrigin !== null, "springOrigin saved");

                keyClick(Qt.Key_Escape);
                wait(30);
                compare(String(finderWin.url), "file:///tmp/home/Documents", "Escape ended spring-load and restored original folder");
                compare(finderWin.springOrigin, null, "springOrigin cleared");
            }
        }
    }
}
`,
                );
                if (runFiles.status !== 0)
                    throw new Error(`Files DnD failed (${runFiles.status}):\nstdout=${runFiles.stdout}\nstderr=${runFiles.stderr}`);
                expect(runFiles.stdout).toContain("PASS   : qmltestrunner::FilesDropAndSpringLoad::test_files_drop_option_copy_refused_and_spring_escape()");
            } finally {
                rmSync(filesMod.rootTmpDir, { recursive: true, force: true });
            }
        },
        45000,
    );
});
