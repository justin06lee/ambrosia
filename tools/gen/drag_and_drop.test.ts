import { describe, expect, test } from "bun:test";
import { existsSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { buildAppModule, QML_FIND_HELPER, runQmlWindowTest } from "./window_harness";

const ROOT = resolve(import.meta.dir, "../..");
const RUNNER = existsSync("/opt/homebrew/bin/qmltestrunner")
    ? "/opt/homebrew/bin/qmltestrunner"
    : existsSync("/usr/bin/qmltestrunner")
        ? "/usr/bin/qmltestrunner"
        : "";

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
});
