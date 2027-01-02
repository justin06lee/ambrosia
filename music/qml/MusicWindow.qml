import QtCore
import QtQuick
import QtQuick.Window
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Music
import "undo.mjs" as Undo

// Native Ambrosia Music window pixel-matched to macOS 26.6.2 Music (/tmp/air-music.png).
Window {
    id: win

    property string section: "home"
    property string selectedPlaylist: ""
    property string selectedAlbum: ""
    property string selectedArtist: ""
    property string searchQuery: ""
    property bool queueOpen: false
    property bool lyricsOpen: false
    property bool infoOpen: false
    property var infoTrack: ({})
    property bool sidebarShown: true
    property bool miniPlayer: false
    property int savedFullWidth: Look.windowWidth
    property int savedFullHeight: Look.windowHeight

    function toggleMiniPlayer() {
        if (!miniPlayer) {
            savedFullWidth = Math.max(760, width);
            savedFullHeight = Math.max(480, height);
            queueOpen = false;
            lyricsOpen = false;
            miniPlayer = true;
            minimumWidth = 340;
            minimumHeight = 104;
            width = 340;
            height = 104;
        } else {
            miniPlayer = false;
            minimumWidth = 760;
            minimumHeight = 480;
            width = savedFullWidth;
            height = savedFullHeight;
        }
    }

    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    onActiveChanged: if (active) menusOpen = 0
    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int corner: maximized ? 0 : Look.windowRadius

    Binding {
        target: Theme
        property: "dark"
        value: App.dark
        restoreMode: Binding.RestoreNone
    }
    Binding {
        target: Theme
        property: "accentName"
        when: App.accent.valid
        restoreMode: Binding.RestoreNone
        value: {
            const want = App.accent;
            let best = "blue", distance = 1e9;
            for (const name of ["blue", "purple", "pink", "red", "orange", "honey", "green", "graphite"]) {
                const c = Theme.lightColors.accents[name].bg;
                const d = (c.r - want.r) ** 2 + (c.g - want.g) ** 2 + (c.b - want.b) ** 2;
                if (d < distance) { distance = d; best = name; }
            }
            return best;
        }
    }
    Binding {
        target: Theme
        property: "highlightName"
        restoreMode: Binding.RestoreNone
        value: App.highlightColor
    }
    Binding {
        target: Theme
        property: "differentiateWithoutColor"
        restoreMode: Binding.RestoreNone
        value: App.differentiateWithoutColor
    }
    Binding {
        target: Theme
        property: "reduceMotion"
        restoreMode: Binding.RestoreNone
        value: App.reduceMotion
    }
    Binding {
        target: Theme
        property: "increaseContrast"
        restoreMode: Binding.RestoreNone
        value: App.increaseContrast
    }
    Binding {
        target: Theme
        property: "showBorders"
        restoreMode: Binding.RestoreNone
        value: App.showBorders
    }
    Binding {
        target: Theme
        property: "reduceTransparency"
        restoreMode: Binding.RestoreNone
        value: App.reduceTransparency
    }

    property var navBackStack: []
    property var navForwardStack: []

    function activeTextField() {
        const f = win.activeFocusItem;
        return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
    }
    function snapshotNav() {
        return { section: section, selectedPlaylist: selectedPlaylist, selectedAlbum: selectedAlbum, selectedArtist: selectedArtist };
    }
    function applyNav(st) {
        section = st.section;
        selectedPlaylist = st.selectedPlaylist || "";
        selectedAlbum = st.selectedAlbum || "";
        selectedArtist = st.selectedArtist || "";
    }
    function go(sec, plId) {
        const prev = snapshotNav();
        const nextPl = plId || "";
        if (prev.section !== sec || prev.selectedPlaylist !== nextPl || prev.selectedAlbum !== "" || prev.selectedArtist !== "") {
            navBackStack = navBackStack.concat([prev]).slice(-30);
            navForwardStack = [];
        }
        section = sec;
        selectedPlaylist = nextPl;
        selectedAlbum = "";
        selectedArtist = "";
        if (sec === "search")
            Qt.callLater(() => searchInput.forceActiveFocus());
    }
    function isNavValid(nav) {
        if (!nav) return false;
        if (nav.section === "playlist" && nav.selectedPlaylist && !playlistExists(nav.selectedPlaylist))
            return false;
        if (nav.section === "smart" && nav.selectedPlaylist && !smartPlaylists.some(s => s.id === nav.selectedPlaylist))
            return false;
        return true;
    }
    function goBack() {
        if (selectedAlbum !== "") {
            navForwardStack = navForwardStack.concat([snapshotNav()]).slice(-30);
            selectedAlbum = "";
            return;
        }
        if (selectedArtist !== "") {
            navForwardStack = navForwardStack.concat([snapshotNav()]).slice(-30);
            selectedArtist = "";
            return;
        }
        let stack = navBackStack.slice();
        while (stack.length > 0) {
            const prev = stack.pop();
            if (!isNavValid(prev))
                continue;
            navBackStack = stack;
            navForwardStack = navForwardStack.concat([snapshotNav()]).slice(-30);
            applyNav(prev);
            return;
        }
        navBackStack = [];
    }
    function goForward() {
        let stack = navForwardStack.slice();
        while (stack.length > 0) {
            const next = stack.pop();
            if (!isNavValid(next))
                continue;
            navForwardStack = stack;
            navBackStack = navBackStack.concat([snapshotNav()]).slice(-30);
            applyNav(next);
            return;
        }
        navForwardStack = [];
    }
    function createNewPlaylist() {
        const id = Library.createPlaylist("Playlist " + (Library.playlists.length + 1));
        if (!id)
            return;
        go("playlist", id);
    }
    function exportSelectedPlaylist() {
        if (section !== "playlist" || selectedPlaylist === "")
            return;
        const pl = Library.playlists.find(p => p.id === selectedPlaylist);
        App.chooseExportPlaylist(pl ? pl.name : "Playlist");
    }
    function openEQPresets() { eqPresetsSheet.open(); }
    property bool visualizerOpen: false
    property string visualizerStyle: "nebula"
    function toggleVisualizer() {
        if (miniPlayer && !visualizerOpen)
            toggleMiniPlayer();
        if (!visualizerOpen && fullScreenPlayerOpen)
            exitFullScreenPlayer();
        visualizerOpen = !visualizerOpen;
        if (visualizerOpen)
            visualizerOverlay.forceActiveFocus();
    }
    function cycleVisualizerStyle() {
        const order = ["nebula", "spectrum", "waveform"];
        visualizerStyle = order[(order.indexOf(visualizerStyle) + 1) % order.length];
    }
    property bool fullScreenPlayerOpen: false
    property string fullScreenTab: "lyrics"
    property bool fullScreenWasFull: false
    function toggleFullScreenPlayer() {
        if (fullScreenPlayerOpen) {
            exitFullScreenPlayer();
            return;
        }
        if (miniPlayer)
            toggleMiniPlayer();
        visualizerOpen = false;
        fullScreenWasFull = (visibility === Window.FullScreen);
        fullScreenPlayerOpen = true;
        if (!fullScreenWasFull)
            showFullScreen();
        fullScreenPlayerOverlay.forceActiveFocus();
    }
    function exitFullScreenPlayer() {
        if (!fullScreenPlayerOpen)
            return;
        fullScreenPlayerOpen = false;
        if (!fullScreenWasFull && visibility === Window.FullScreen)
            showNormal();
    }
    function fmtDurationMs(ms) {
        return App.formatTime(ms || 0);
    }
    function openSmartPlaylist() { smartPlaylistSheet.open(); }
    readonly property var smartPlaylists: {
        try {
            const parsed = JSON.parse(Prefs.smartPlaylistsJson || "[]");
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    }
    function saveSmartPlaylists(list) {
        Prefs.smartPlaylistsJson = JSON.stringify(list);
    }
    function createSmartPlaylist(name, spec) {
        const id = "spl-" + Date.now() + "-" + Math.floor(Math.random() * 10000);
        const next = smartPlaylists.concat([{ id: id, name: String(name || "Smart Playlist").trim(), spec: spec || {} }]);
        saveSmartPlaylists(next);
        go("smart", id);
    }
    function updateSmartPlaylist(id, name, spec) {
        saveSmartPlaylists(smartPlaylists.map(s => s.id === id ? ({ id: id, name: String(name || s.name || "Smart Playlist").trim(), spec: spec || s.spec }) : s));
    }
    function editSmartPlaylist(id) {
        const spl = smartPlaylists.find(s => s.id === id);
        if (spl) smartPlaylistSheet.openEdit(spl);
    }
    function renameSmartPlaylistPrompt(id, currentName) {
        if (!id) return;
        promptShortStringSheet.open(qsTr("Smart Playlist Name:"), currentName || "", val => {
            const trimmed = String(val || "").trim();
            if (trimmed !== "")
                saveSmartPlaylists(smartPlaylists.map(s => s.id === id ? Object.assign({}, s, { name: trimmed }) : s));
        });
    }
    function deleteSmartPlaylist(id) {
        saveSmartPlaylists(smartPlaylists.filter(s => s.id !== id));
        if (section === "smart" && selectedPlaylist === id)
            go("playlists", "");
    }
    function matchesSmartRule(tr, r) {
        const val = String(r.value || "").trim().toLowerCase();
        if (val === "") return true;
        const field = String(r.field || "Artist");
        let hay = "";
        if (field === "Artist") hay = String(tr.artist || "");
        else if (field === "Album") hay = String(tr.album || "");
        else if (field === "Genre") hay = String(tr.genre || "");
        else if (field === "Name") hay = String(tr.title || "");
        else if (field === "Year") hay = String(tr.year || "");
        else if (field === "Rating") hay = String(trackList.ratingsMap[tr.path] ?? (tr.favorite ? 5 : 0));
        else hay = String(tr.plays || 0);
        const h = hay.toLowerCase();
        const op = String(r.op || "contains");
        if (op === "does not contain") return h.indexOf(val) < 0;
        if (op === "is") return h.trim() === val;
        if (op === "is not") return h.trim() !== val;
        if (op === "begins with") return h.startsWith(val);
        if (op === "ends with") return h.endsWith(val);
        return h.indexOf(val) >= 0;
    }
    function tracksForSmartPlaylist(spl) {
        if (!spl) return [];
        const spec = spl.spec || {};
        let arr = (Library.tracks || []).slice();
        if (spec.checkedOnly)
            arr = arr.filter(tr => !trackList.uncheckedMap[tr.path]);
        if (spec.matchEnabled !== false) {
            const rules = Array.isArray(spec.rules) ? spec.rules : [];
            if (rules.length > 0) {
                arr = arr.filter(tr => spec.matchMode === "any"
                    ? rules.some(r => matchesSmartRule(tr, r))
                    : rules.every(r => matchesSmartRule(tr, r)));
            }
        }
        const sortBy = String(spec.sortBy || "random").toLowerCase();
        if (sortBy === "album") arr.sort((a, b) => String(a.album || "").localeCompare(String(b.album || "")));
        else if (sortBy === "artist") arr.sort((a, b) => String(a.artist || "").localeCompare(String(b.artist || "")));
        else if (sortBy === "genre") arr.sort((a, b) => String(a.genre || "").localeCompare(String(b.genre || "")));
        else if (sortBy === "name") arr.sort((a, b) => String(a.title || "").localeCompare(String(b.title || "")));
        else if (sortBy === "most recently added") arr.reverse();
        if (spec.limitEnabled && (spec.limitCount || 0) > 0) {
            const limit = Number(spec.limitCount);
            const unit = String(spec.limitUnit || "items").toLowerCase();
            if (unit === "minutes" || unit === "hours") {
                const maxMs = limit * (unit === "hours" ? 3600000 : 60000);
                const out = [];
                let acc = 0;
                for (let i = 0; i < arr.length; ++i) {
                    const d = Number(arr[i].duration || 0);
                    if (out.length > 0 && acc + d > maxMs) break;
                    out.push(arr[i]);
                    acc += d;
                }
                arr = out;
            } else {
                arr = arr.slice(0, Math.max(1, Math.floor(limit)));
            }
        }
        return arr;
    }
    function loadJsonMap(raw) {
        const out = Object.create(null);
        try {
            const parsed = JSON.parse(raw || "{}");
            if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
                for (const k of Object.keys(parsed)) {
                    if (k === "__proto__" || k === "constructor" || k === "prototype") continue;
                    out[k] = parsed[k];
                }
            }
        } catch (e) {}
        return out;
    }
    function playlistDescription(plId) {
        if (!plId) return "";
        const map = loadJsonMap(Prefs.playlistDescriptionsJson);
        return typeof map[plId] === "string" ? map[plId] : "";
    }
    function savePlaylistDescription(plId, desc) {
        if (!plId) return;
        const map = loadJsonMap(Prefs.playlistDescriptionsJson);
        const clean = String(desc ?? "").trim();
        if (clean === "")
            delete map[plId];
        else
            map[plId] = clean;
        const plain = {};
        for (const k of Object.keys(map))
            plain[k] = map[k];
        Prefs.playlistDescriptionsJson = JSON.stringify(plain);
    }
    function openOrganizeLibrary() { organizeLibrarySheet.open(); }
    function openPlaylistDescription() {
        const pl = Library.playlists.find(p => p.id === selectedPlaylist);
        playlistDescSheet.open(pl ? pl.name : qsTr("Playlist Description"), playlistDescription(selectedPlaylist));
    }
    function renamePlaylistPrompt(plId, currentName) {
        if (!plId) return;
        promptShortStringSheet.open(qsTr("Playlist Name:"), currentName || "", val => {
            const trimmed = String(val || "").trim();
            if (trimmed !== "")
                Library.renamePlaylist(plId, trimmed);
        });
    }
    function openConvertID3() {
        const saved = loadJsonMap(Prefs.id3SettingsJson);
        if (typeof saved.convertVersion === "boolean") convertID3Sheet.convertVersion = saved.convertVersion;
        if (typeof saved.version === "string" && saved.version !== "") convertID3Sheet.selectedVersion = saved.version;
        if (typeof saved.translateChars === "boolean") convertID3Sheet.translateChars = saved.translateChars;
        if (typeof saved.translateMode === "number") convertID3Sheet.translateMode = saved.translateMode;
        convertID3Sheet.open();
    }
    function openBurnSettings() {
        const saved = loadJsonMap(Prefs.burnSettingsJson);
        if (typeof saved.speed === "string" && saved.speed !== "") burnSettingsSheet.selectedSpeed = saved.speed;
        if (typeof saved.format === "number") burnSettingsSheet.discFormat = saved.format;
        if (typeof saved.gap === "string" && saved.gap !== "") burnSettingsSheet.gapBetweenSongs = saved.gap;
        if (typeof saved.soundCheck === "boolean") burnSettingsSheet.useSoundCheck = saved.soundCheck;
        if (typeof saved.cdText === "boolean") burnSettingsSheet.includeCDText = saved.cdText;
        burnSettingsSheet.open();
    }
    function openHomeSharing() {
        const saved = loadJsonMap(Prefs.homeSharingJson);
        if (typeof saved.copyMusic === "boolean") homeSharingSheet.copyMusic = saved.copyMusic;
        if (typeof saved.copyMovies === "boolean") homeSharingSheet.copyMovies = saved.copyMovies;
        if (typeof saved.copyTvShows === "boolean") homeSharingSheet.copyTvShows = saved.copyTvShows;
        if (typeof saved.copyAudiobooks === "boolean") homeSharingSheet.copyAudiobooks = saved.copyAudiobooks;
        if (typeof saved.copyApps === "boolean") homeSharingSheet.copyApps = saved.copyApps;
        homeSharingSheet.open(qsTr("My Library"));
    }
    function openStoreAuth() { storeAuthSheet.open(); }
    function printableTracks() {
        if (win.selectedAlbum !== "")
            return Library.tracksForAlbum(win.selectedAlbum);
        if (win.section === "playlist" && win.selectedPlaylist !== "")
            return Library.tracksForPlaylist(win.selectedPlaylist);
        if (win.section === "smart" && win.selectedPlaylist !== "") {
            const spl = win.smartPlaylists.find(s => s.id === win.selectedPlaylist);
            if (spl) return win.tracksForSmartPlaylist(spl);
        }
        if (win.section === "artists" && win.selectedArtist !== "")
            return Library.tracksForArtist(win.selectedArtist);
        return (Library.tracks || []).slice();
    }
    function openPrint() {
        const title = pageTitle.text || "Music Library";
        const snapshot = win.printableTracks();
        printSheet.onPageSetup = () => {
            const mode = printSheet.printMode;
            const theme = printSheet.selectedTheme;
            printSheet.dismiss();
            Printing.show({
                title: title,
                make: (file, size) => App.makePrintPdf(title, mode, theme, snapshot, file, size)
            }, win);
        };
        printSheet.open((mode, theme) => {
            Printing.show({
                title: title,
                make: (file, size) => App.makePrintPdf(title, mode, theme, snapshot, file, size)
            }, win);
        });
    }
    function openSongInfo(track) {
        const t = (track && track.path) ? track : Library.currentTrack;
        if (!t || !t.path) return;
        infoTrack = t;
        infoOpen = true;
    }
    function goToTrackAlbum(track) {
        const key = String(track?.albumKey || "");
        if (key === "")
            return;
        if (miniPlayer) toggleMiniPlayer();
        navBackStack = navBackStack.concat([snapshotNav()]).slice(-30);
        navForwardStack = [];
        section = "albums";
        selectedPlaylist = "";
        selectedArtist = "";
        selectedAlbum = key;
    }
    function goToTrackArtist(track) {
        const name = String(track?.artist || "");
        if (name === "")
            return;
        if (miniPlayer) toggleMiniPlayer();
        navBackStack = navBackStack.concat([snapshotNav()]).slice(-30);
        navForwardStack = [];
        section = "artists";
        selectedPlaylist = "";
        selectedAlbum = "";
        selectedArtist = name;
    }
    function goToCurrentSong() {
        const t = Library.currentTrack;
        if (!t || !t.path) return;
        if (miniPlayer) toggleMiniPlayer();
        if (t.albumKey) {
            goToTrackAlbum(t);
        } else {
            go("songs", "");
        }
    }
    function revealCurrentTrack() {
        const t = (infoOpen && infoTrack && infoTrack.path) ? infoTrack : Library.currentTrack;
        if (t && t.path)
            App.revealInFiles(t.path);
    }
    function formatFileSize(bytes) {
        const n = Number(bytes || 0);
        if (n <= 0) return "—";
        if (n >= 1048576) return (n / 1048576).toFixed(1) + " MB";
        if (n >= 1024) return Math.round(n / 1024) + " KB";
        return n + " B";
    }
    function showErrorReport(main, other, list) { errorReportSheet.open(main, other, list); }
    function openEncoderConfig(kind, cb) {
        if (kind === "mp3") mp3EncoderSheet.open(cb);
        else if (kind === "pcm") pcmEncoderSheet.open(cb);
        else aacEncoderSheet.open(cb);
    }

    title: qsTr("Music")
    width: Look.windowWidth
    height: Look.windowHeight
    minimumWidth: 760
    minimumHeight: 480
    flags: Qt.Window | Qt.FramelessWindowHint | (((win.miniPlayer && Prefs.keepMiniPlayerOnTop) || ((win.fullScreenPlayerOpen || win.visualizerOpen) && Prefs.keepVideoOnTop)) ? Qt.WindowStaysOnTopHint : 0)
    color: "transparent"

    property bool decorated: false
    function ensureShown() {
        if (visible && !decorated) {
            decorated = true;
            App.decorate(win, Look.windowRadius);
            App.shown(win);
        }
    }
    property url sessionLocation: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/music.conf"
    Settings {
        id: kept
        location: win.sessionLocation
        category: "window"
        property int winWidth: 0
        property int winHeight: 0
        property bool sidebar: true
        property string section: "home"
        property string selectedPlaylist: ""
    }
    property bool sessionReady: false
    function restoreSession() {
        const w = Number(kept.winWidth);
        const h = Number(kept.winHeight);
        if (Number.isFinite(w) && w >= Math.max(minimumWidth, 640) && w <= 4096)
            width = Math.round(w);
        if (Number.isFinite(h) && h >= Math.max(minimumHeight, 420) && h <= 2160)
            height = Math.round(h);
        sidebarShown = Boolean(kept.sidebar);
        const validSections = ["search", "home", "applemusic", "radio", "recent", "artists", "albums", "songs", "playlists", "playlist", "smart"];
        if (validSections.includes(kept.section)) {
            if (kept.section === "playlist") {
                if (kept.selectedPlaylist && playlistExists(kept.selectedPlaylist)) {
                    section = "playlist";
                    selectedPlaylist = kept.selectedPlaylist;
                } else {
                    section = "home";
                    selectedPlaylist = "";
                }
            } else if (kept.section === "smart") {
                if (kept.selectedPlaylist && smartPlaylists.some(s => s.id === kept.selectedPlaylist)) {
                    section = "smart";
                    selectedPlaylist = kept.selectedPlaylist;
                } else {
                    section = "home";
                    selectedPlaylist = "";
                }
            } else {
                section = kept.section;
                selectedPlaylist = "";
            }
        }
        sessionReady = true;
    }
    onWidthChanged: if (sessionReady && !maximized && !miniPlayer && width >= minimumWidth) kept.winWidth = Math.round(width)
    onHeightChanged: if (sessionReady && !maximized && !miniPlayer && height >= minimumHeight) kept.winHeight = Math.round(height)
    onSidebarShownChanged: if (sessionReady) kept.sidebar = sidebarShown
    onSectionChanged: if (sessionReady) kept.section = section
    onSelectedPlaylistChanged: if (sessionReady) kept.selectedPlaylist = selectedPlaylist
    Component.onDestruction: if (sessionReady) kept.sync()
    onVisibleChanged: ensureShown()
    Component.onCompleted: {
        Library.setMediaLocation(Prefs.mediaLocation);
        restoreSession();
        ensureShown();
    }

    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const now = Date.now();
        if (lastAct.name === name && now - lastAct.at < 150)
            return;
        lastAct = { name: name, at: now };
        run();
    }
    function toggleQueue() {
        queueOpen = !queueOpen;
        if (queueOpen) lyricsOpen = false;
    }
    function toggleLyrics() {
        lyricsOpen = !lyricsOpen;
        if (lyricsOpen) queueOpen = false;
    }

    MenuBar { win: win }

    Shortcut { sequences: ["Ctrl+,", "Meta+,"]; onActivated: win.act("settings", () => Preferences.show("Music", "SettingsWindow")); onActivatedAmbiguously: win.act("settings", () => Preferences.show("Music", "SettingsWindow")) }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: win.act("quit", () => Qt.quit()); onActivatedAmbiguously: win.act("quit", () => Qt.quit()) }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.act("close", () => win.close()); onActivatedAmbiguously: win.act("close", () => win.close()) }
    Shortcut { sequences: ["Ctrl+N", "Meta+N"]; onActivated: win.act("newPlaylist", () => win.createNewPlaylist()); onActivatedAmbiguously: win.act("newPlaylist", () => win.createNewPlaylist()) }
    Shortcut { sequences: ["Ctrl+Alt+N", "Meta+Alt+N"]; onActivated: win.act("smartPlaylist", () => win.openSmartPlaylist()); onActivatedAmbiguously: win.act("smartPlaylist", () => win.openSmartPlaylist()) }
    Shortcut { sequences: ["Ctrl+O", "Meta+O"]; onActivated: win.act("openFiles", () => App.chooseFiles()); onActivatedAmbiguously: win.act("openFiles", () => App.chooseFiles()) }
    Shortcut { sequences: ["Ctrl+Shift+O", "Meta+Shift+O"]; onActivated: win.act("importPlaylist", () => App.chooseImportPlaylist()); onActivatedAmbiguously: win.act("importPlaylist", () => App.chooseImportPlaylist()) }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; onActivated: win.act("rescan", () => Library.rescan()); onActivatedAmbiguously: win.act("rescan", () => Library.rescan()) }
    Shortcut { sequences: ["Ctrl+P", "Meta+P"]; onActivated: win.act("print", () => win.openPrint()); onActivatedAmbiguously: win.act("print", () => win.openPrint()) }
    Shortcut { sequences: ["Ctrl+T", "Meta+T"]; onActivated: win.act("visualizer", () => win.toggleVisualizer()); onActivatedAmbiguously: win.act("visualizer", () => win.toggleVisualizer()) }
    // Global macOS Music shortcuts (work even when Search or another control holds focus).
    Shortcut { sequences: ["Ctrl+F", "Meta+F"]; onActivated: win.act("search", () => win.go("search", "")); onActivatedAmbiguously: win.act("search", () => win.go("search", "")) }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", () => win.showMinimized()); onActivatedAmbiguously: win.act("minimize", () => win.showMinimized()) }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: win.act("home", () => win.go("home", "")); onActivatedAmbiguously: win.act("home", () => win.go("home", "")) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.act("recent", () => win.go("recent", "")); onActivatedAmbiguously: win.act("recent", () => win.go("recent", "")) }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; onActivated: win.act("albums", () => win.go("albums", "")); onActivatedAmbiguously: win.act("albums", () => win.go("albums", "")) }
    Shortcut { sequences: ["Ctrl+4", "Meta+4"]; onActivated: win.act("songs", () => win.go("songs", "")); onActivatedAmbiguously: win.act("songs", () => win.go("songs", "")) }
    Shortcut { sequences: ["Ctrl+5", "Meta+5"]; onActivated: win.act("search", () => win.go("search", "")); onActivatedAmbiguously: win.act("search", () => win.go("search", "")) }
    Shortcut { sequences: ["Ctrl+[", "Meta+["]; onActivated: win.act("back", () => win.goBack()); onActivatedAmbiguously: win.act("back", () => win.goBack()) }
    Shortcut { sequences: ["Ctrl+]", "Meta+]"]; onActivated: win.act("forward", () => win.goForward()); onActivatedAmbiguously: win.act("forward", () => win.goForward()) }
    Shortcut { sequences: ["Ctrl+Alt+S", "Meta+Alt+S"]; onActivated: win.act("sidebar", () => { win.sidebarShown = !win.sidebarShown; }); onActivatedAmbiguously: win.act("sidebar", () => { win.sidebarShown = !win.sidebarShown; }) }
    Shortcut {
        sequences: ["Ctrl+Alt+U", "Meta+Alt+U"]
        onActivated: win.act("queue", () => win.toggleQueue())
        onActivatedAmbiguously: win.act("queue", () => win.toggleQueue())
    }
    Shortcut {
        sequences: ["Ctrl+Alt+L", "Meta+Alt+L"]
        onActivated: win.act("lyrics", () => win.toggleLyrics())
        onActivatedAmbiguously: win.act("lyrics", () => win.toggleLyrics())
    }
    Shortcut { sequences: ["Ctrl+Alt+E", "Meta+Alt+E"]; onActivated: win.act("eq", () => win.openEQPresets()); onActivatedAmbiguously: win.act("eq", () => win.openEQPresets()) }
    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; onActivated: win.act("info", () => win.openSongInfo(null)); onActivatedAmbiguously: win.act("info", () => win.openSongInfo(null)) }
    // Undo/Redo stack for playlist track removal, playlist deletion, add-to-playlist & favorite.
    property var musicUndoState: Undo.createState(50)
    readonly property bool canUndoMusicAction: Undo.canUndo(musicUndoState)
    readonly property bool canRedoMusicAction: Undo.canRedo(musicUndoState)
    readonly property string undoMusicActionLabel: Undo.undoLabel(musicUndoState)
    readonly property string redoMusicActionLabel: Undo.redoLabel(musicUndoState)

    function pushMusicUndo(entry) {
        musicUndoState = Undo.push(musicUndoState, entry);
    }
    function playlistExists(plId) {
        return (Library.playlists || []).some(p => String(p?.id || "") === String(plId || ""));
    }
    function playlistHasTrack(plId, path) {
        const list = Array.from(Library.playlistTrackPaths(plId) || []);
        return list.includes(path);
    }
    function toggleFavoriteWithUndo(path) {
        if (!path) return false;
        const prev = Boolean(Library.isFavorite(path));
        if (!Library.toggleFavorite(path)) return false;
        const now = Boolean(Library.isFavorite(path));
        if (now === prev) return false;
        pushMusicUndo({ kind: "favorite", label: now ? qsTr("Favorite") : qsTr("Undo Favorite"), path: path, from: prev, to: now });
        return true;
    }
    // Drag a track row onto a user playlist in the sidebar (with drop mark, Escape cancel, and refused targets).
    property string dragTrackPath: ""
    property string dragTrackTitle: ""
    property string dragTargetPlaylistId: ""
    property real dragGhostX: 0
    property real dragGhostY: 0
    property bool dragAborted: false

    function canDropTrackOnPlaylist(plId, trackPath) {
        if (!plId || !trackPath) return false;
        const pl = (Library.playlists || []).find(p => p.id === plId);
        if (!pl) return false;
        const existing = (typeof Library.playlistTrackPaths === "function")
            ? Array.from(Library.playlistTrackPaths(plId) || [])
            : Array.from(Library.tracksForPlaylist(plId) || []).map(t => t && t.path ? t.path : "");
        return existing.indexOf(trackPath) < 0;
    }
    function updateTrackDrag(fromItem, x, y) {
        if (!fromItem || dragTrackPath === "") return;
        const gp = fromItem.mapToItem(frame, x, y);
        dragGhostX = gp.x + 14;
        dragGhostY = gp.y - 16;
        if (!sidebar.visible) {
            dragTargetPlaylistId = "";
            return;
        }
        const sp = fromItem.mapToItem(sidebar, x, y);
        const hit = sidebar.playlistTargetAt(sp.x, sp.y);
        dragTargetPlaylistId = canDropTrackOnPlaylist(hit, dragTrackPath) ? hit : "";
    }
    function finishTrackDrag() {
        const path = dragTrackPath;
        const target = dragTargetPlaylistId;
        const aborted = dragAborted;
        dragTrackPath = "";
        dragTrackTitle = "";
        dragTargetPlaylistId = "";
        dragAborted = false;
        if (aborted || path === "" || target === "") return false;
        if (!canDropTrackOnPlaylist(target, path)) return false;
        return addToPlaylistWithUndo(target, path);
    }
    function cancelTrackDrag() {
        dragTrackPath = "";
        dragTrackTitle = "";
        dragTargetPlaylistId = "";
        dragAborted = true;
    }

    function addToPlaylistWithUndo(plId, path) {
        if (!plId || !path) return false;
        if (!Library.addToPlaylist(plId, path)) return false;
        pushMusicUndo({ kind: "addToPlaylist", label: qsTr("Add to Playlist"), playlistId: plId, path: path });
        return true;
    }
    function removeFromPlaylistWithUndo(plId, path) {
        if (!plId || !path) return false;
        const raw = Array.from(Library.playlistTrackPaths(plId) || []);
        const idx = raw.indexOf(path);
        if (idx < 0) return false;
        if (!Library.removeFromPlaylist(plId, path)) return false;
        pushMusicUndo({ kind: "removeFromPlaylist", label: qsTr("Remove from Playlist"), playlistId: plId, path: path, index: idx });
        return true;
    }
    function deletePlaylistWithUndo(plId) {
        if (!plId) return false;
        const pls = Library.playlists || [];
        let found = null;
        let plIdx = -1;
        for (let i = 0; i < pls.length; ++i) {
            if (String(pls[i]?.id || "") === plId) { found = pls[i]; plIdx = i; break; }
        }
        if (!found) return false;
        const plName = String(found.name || "Playlist");
        // Snapshot the RAW saved track paths (preserving tracks on unplugged/offline drives!).
        const plPaths = Array.from(Library.playlistTrackPaths(plId) || []);
        if (!Library.deletePlaylist(plId)) return false;
        if (section === "playlist" && selectedPlaylist === plId)
            go("playlists", "");
        pushMusicUndo({ kind: "deletePlaylist", label: qsTr("Delete Playlist"), id: plId, name: plName, paths: plPaths, index: plIdx });
        return true;
    }
    function applyMusicUndoEntry(entry, direction) {
        const reverse = direction === "undo";
        if (!entry) return "gone";
        if (entry.kind === "favorite") {
            const want = reverse ? Boolean(entry.from) : Boolean(entry.to);
            if (Boolean(Library.isFavorite(entry.path)) !== want)
                return Library.toggleFavorite(entry.path) ? "ok" : "refused";
            return "ok";
        }
        if (entry.kind === "removeFromPlaylist") {
            if (!playlistExists(entry.playlistId)) return "gone";
            const ok = reverse
                ? Library.insertIntoPlaylistAt(entry.playlistId, entry.path, entry.index)
                : Library.removeFromPlaylist(entry.playlistId, entry.path);
            return ok ? "ok" : "refused";
        }
        if (entry.kind === "addToPlaylist") {
            if (!playlistExists(entry.playlistId)) return "gone";
            const ok = reverse
                ? Library.removeFromPlaylist(entry.playlistId, entry.path)
                : Library.addToPlaylist(entry.playlistId, entry.path);
            return ok ? "ok" : "refused";
        }
        if (entry.kind === "deletePlaylist") {
            if (reverse) {
                if (playlistExists(entry.id)) return "conflict";
                return Library.restorePlaylist(entry.id, entry.name, entry.paths, entry.index) ? "ok" : "refused";
            }
            if (!playlistExists(entry.id)) return "gone";
            if (!Library.deletePlaylist(entry.id))
                return "refused";
            if (section === "playlist" && selectedPlaylist === entry.id)
                go("playlists", "");
            return "ok";
        }
        return "gone";
    }
    function undoMusicAction() {
        const res = Undo.undo(musicUndoState, applyMusicUndoEntry);
        musicUndoState = res.state;
        return res.applied;
    }
    function redoMusicAction() {
        const res = Undo.redo(musicUndoState, applyMusicUndoEntry);
        musicUndoState = res.state;
        return res.applied;
    }

    Shortcut { sequences: ["Ctrl+Z", "Meta+Z"]; enabled: (win.activeFocusItem, !win.activeTextField()) && win.canUndoMusicAction; onActivated: win.act("undo", () => win.undoMusicAction()); onActivatedAmbiguously: win.act("undo", () => win.undoMusicAction()) }
    Shortcut { sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]; enabled: (win.activeFocusItem, !win.activeTextField()) && win.canRedoMusicAction; onActivated: win.act("redo", () => win.redoMusicAction()); onActivatedAmbiguously: win.act("redo", () => win.redoMusicAction()) }
    Shortcut { sequences: ["Ctrl+L", "Meta+L"]; enabled: Boolean(Library.currentTrack.path); onActivated: win.act("goCurrent", () => win.goToCurrentSong()); onActivatedAmbiguously: win.act("goCurrent", () => win.goToCurrentSong()) }
    Shortcut { sequences: ["Ctrl+Shift+L", "Meta+Shift+L"]; enabled: Boolean(Library.currentTrack.path); onActivated: win.act("favorite", () => win.toggleFavoriteWithUndo(Library.currentTrack.path)); onActivatedAmbiguously: win.act("favorite", () => win.toggleFavoriteWithUndo(Library.currentTrack.path)) }
    Shortcut { sequences: ["Ctrl+Shift+M", "Meta+Shift+M"]; onActivated: win.act("miniPlayer", () => win.toggleMiniPlayer()); onActivatedAmbiguously: win.act("miniPlayer", () => win.toggleMiniPlayer()) }
    Shortcut { sequences: ["Ctrl+Shift+F", "Meta+Shift+F"]; onActivated: win.act("fullScreen", () => win.toggleFullScreenPlayer()); onActivatedAmbiguously: win.act("fullScreen", () => win.toggleFullScreenPlayer()) }
    Shortcut { sequences: ["Ctrl+Shift+R", "Meta+Shift+R"]; onActivated: win.act("reveal", () => win.revealCurrentTrack()); onActivatedAmbiguously: win.act("reveal", () => win.revealCurrentTrack()) }
    Shortcut { sequences: ["Ctrl+Alt+Down", "Meta+Alt+Down"]; onActivated: win.act("mute", () => { Library.muted = !Library.muted; }); onActivatedAmbiguously: win.act("mute", () => { Library.muted = !Library.muted; }) }
    Shortcut { sequences: ["Ctrl+Right", "Meta+Right"]; enabled: (win.activeFocusItem, !win.activeTextField()) && ((Library.queue && Library.queue.length > 0) || (Library.tracks && Library.tracks.length > 0)); onActivated: Library.next(); onActivatedAmbiguously: Library.next() }
    Shortcut { sequences: ["Ctrl+Left", "Meta+Left"]; enabled: (win.activeFocusItem, !win.activeTextField()) && ((Library.queue && Library.queue.length > 0) || (Library.tracks && Library.tracks.length > 0)); onActivated: Library.previous(); onActivatedAmbiguously: Library.previous() }
    Shortcut { sequences: ["Ctrl+Up", "Meta+Up"]; enabled: (win.activeFocusItem, !win.activeTextField()); onActivated: Library.volume = Math.min(1, Library.volume + 0.1); onActivatedAmbiguously: Library.volume = Math.min(1, Library.volume + 0.1) }
    Shortcut { sequences: ["Ctrl+Down", "Meta+Down"]; enabled: (win.activeFocusItem, !win.activeTextField()); onActivated: Library.volume = Math.max(0, Library.volume - 0.1); onActivatedAmbiguously: Library.volume = Math.max(0, Library.volume - 0.1) }

    property string saveErrorText: ""
    function reportSaveError(msg) {
        saveErrorText = String(msg || qsTr("Couldn’t save library changes."));
        musicSaveErrorTimer.restart();
    }
    Timer {
        id: musicSaveErrorTimer
        interval: 8000
        onTriggered: win.saveErrorText = ""
    }
    Connections {
        target: Library
        function onSaveError(message) { win.reportSaveError(message); }
    }

    Connections {
        target: App
        function onRaiseRequested() { App.activate(win); }
        function onImportPlaylistChosen(path) {
            const id = Library.importPlaylistM3u(path);
            if (id !== "")
                win.go("playlist", id);
        }
        function onExportPlaylistChosen(path) {
            if (win.section === "playlist" && win.selectedPlaylist !== "")
                Library.exportPlaylistM3u(win.selectedPlaylist, path);
        }
    }

    property string lastNotifiedPath: ""
    property real crossfadeBaseVol: Library.volume
    property bool crossfadeRamping: false
    // Controls ▸ Sleep Timer ("", "15m", "30m", "45m", "60m", "track").
    property string sleepTimerMode: ""
    property int sleepTimerRemaining: 0
    property string sleepTimerTrackPath: ""
    function setSleepTimer(mode) {
        sleepTimerMode = mode || "";
        if (sleepTimerMode === "15m") sleepTimerRemaining = 15 * 60;
        else if (sleepTimerMode === "30m") sleepTimerRemaining = 30 * 60;
        else if (sleepTimerMode === "45m") sleepTimerRemaining = 45 * 60;
        else if (sleepTimerMode === "60m") sleepTimerRemaining = 60 * 60;
        else sleepTimerRemaining = 0;
        sleepTimerTrackPath = (sleepTimerMode === "track" && Library.currentTrack && Library.currentTrack.path)
            ? String(Library.currentTrack.path) : "";
    }
    function sleepTimerLabel() {
        if (sleepTimerMode === "track") return "End of Song";
        const s = Math.max(0, sleepTimerRemaining);
        const m = Math.floor(s / 60), r = s % 60;
        return m + ":" + (r < 10 ? "0" : "") + r;
    }
    Timer {
        interval: 1000
        repeat: true
        running: win.sleepTimerMode !== "" && win.sleepTimerMode !== "track" && win.sleepTimerRemaining > 0
        onTriggered: {
            if (win.sleepTimerRemaining > 1) {
                win.sleepTimerRemaining -= 1;
                if (win.sleepTimerRemaining <= 3 && Library.playing) {
                    win.crossfadeRamping = true;
                    Library.volume = Math.max(0.05, win.crossfadeBaseVol * (win.sleepTimerRemaining / 4));
                }
            } else {
                win.sleepTimerMode = "";
                win.sleepTimerRemaining = 0;
                if (Library.playing)
                    Library.togglePlay();
                if (win.crossfadeRamping) {
                    win.crossfadeRamping = false;
                    Library.volume = win.crossfadeBaseVol;
                }
            }
        }
    }

    Connections {
        target: Library
        function onVolumeChanged() {
            if (!win.crossfadeRamping)
                win.crossfadeBaseVol = Library.volume;
        }
        function onPlaybackChanged() {
            const t = Library.currentTrack;
            const p = t && t.path ? String(t.path) : "";
            // Sound Check: gently clamp peak volume ceiling when enabled.
            if (Prefs.soundCheck && !win.crossfadeRamping && Library.playing && Library.volume > 0.85)
                Library.volume = 0.85;
            if (win.sleepTimerMode === "track" && win.sleepTimerTrackPath !== "" && p !== "" && p !== win.sleepTimerTrackPath) {
                win.sleepTimerMode = "";
                win.sleepTimerTrackPath = "";
                if (Library.playing)
                    Library.togglePlay();
            }
            if (p !== "" && Library.playing && p !== win.lastNotifiedPath) {
                win.lastNotifiedPath = p;
                if (Prefs.notifyOnSongChange && !win.active)
                    App.notifySong(t.title || "", t.artist || "", t.album || "");
            }
            if (!Library.playing && win.crossfadeRamping) {
                win.crossfadeRamping = false;
                Library.volume = win.crossfadeBaseVol;
            }
        }
        function onPositionChanged() {
            if (!Prefs.crossfadeSongs || !Library.playing) {
                if (win.crossfadeRamping) {
                    win.crossfadeRamping = false;
                    Library.volume = win.crossfadeBaseVol;
                }
                return;
            }
            const dur = Library.duration;
            const pos = Library.position;
            const fadeMs = Math.max(1000, Math.min(12000, Prefs.crossfadeSeconds * 1000));
            if (dur <= fadeMs * 2)
                return;
            let mult = 1.0;
            const rem = dur - pos;
            if (rem < fadeMs)
                mult = Math.max(0.15, rem / fadeMs);
            else if (pos < fadeMs && win.lastNotifiedPath !== "")
                mult = Math.max(0.25, pos / fadeMs);
            if (mult < 0.995) {
                win.crossfadeRamping = true;
                Library.volume = Math.max(0.0, Math.min(1.0, win.crossfadeBaseVol * mult));
            } else if (win.crossfadeRamping) {
                win.crossfadeRamping = false;
                Library.volume = win.crossfadeBaseVol;
            }
        }
    }

    // Main rounded window frame
    Rectangle {
        id: windowMask
        anchors.fill: parent
        radius: win.corner
        visible: false
        layer.enabled: true
    }

    Rectangle {
        id: frame
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: win.corner
        color: Look.canvas
        clip: true
        layer.enabled: win.corner > 0 && !App.offscreen
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: windowMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        // Floating pill while dragging a track to a sidebar playlist.
        Rectangle {
            id: musicDragGhost
            objectName: "musicDragGhost"
            visible: win.dragTrackPath !== ""
            x: Math.max(8, Math.min(frame.width - width - 8, win.dragGhostX))
            y: Math.max(8, Math.min(frame.height - height - 8, win.dragGhostY))
            width: Math.min(240, musicGhostRow.implicitWidth + 20)
            height: 28
            radius: 14
            color: Look.dark ? Qt.rgba(0.18, 0.18, 0.20, 0.94) : Qt.rgba(1, 1, 1, 0.95)
            border.width: 1
            border.color: win.dragTargetPlaylistId !== "" ? Look.accent : Look.hairline
            z: 950
            Row {
                id: musicGhostRow
                anchors.centerIn: parent
                spacing: 6
                Rectangle {
                    visible: win.dragTargetPlaylistId !== ""
                    width: 15; height: 15; radius: 7.5
                    color: "#34c759"
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        anchors.centerIn: parent
                        text: qsTr("+")
                        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
                        color: "#ffffff"
                        renderType: Text.NativeRendering
                    }
                }
                Glyph {
                    visible: win.dragTargetPlaylistId === ""
                    name: "note"
                    width: 13; height: 13
                    color: Look.secondary
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: win.dragTrackTitle || qsTr("Track")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    color: Look.ink
                    elide: Text.ElideRight
                    width: Math.min(188, implicitWidth)
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
            }
        }

        // Drag-and-drop audio files right onto Music to import & play!
        DropArea {
            anchors.fill: parent
            keys: ["text/uri-list"]
            onDropped: drop => {
                if (!drop.hasUrls)
                    return;
                const paths = [];
                for (const u of (drop.urls ?? [])) {
                    const s = u.toString();
                    if (s.startsWith("file://")) {
                        const stripped = s.replace(/^file:\/\/(?:localhost)?/, "");
                        try { paths.push(decodeURIComponent(stripped)); } catch (e) { paths.push(stripped); }
                    }
                }
                if (paths.length > 0) {
                    Library.importFiles(paths);
                    drop.accept();
                }
            }
        }

        // Keyboard shortcuts on main window
        Item {
            anchors.fill: parent
            focus: !searchInput.activeFocus
            Keys.onPressed: event => {
                const cmd = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
                const shift = event.modifiers & Qt.ShiftModifier;
                const alt = event.modifiers & Qt.AltModifier;
                if (event.key === Qt.Key_Space && !win.activeTextField()) { Library.togglePlay(); event.accepted = true; }
                else if (!cmd && !shift && alt && event.key === Qt.Key_Left) { win.goBack(); event.accepted = true; }
                else if (!cmd && !shift && alt && event.key === Qt.Key_Right) { win.goForward(); event.accepted = true; }
                else if (cmd && !shift && !alt && event.key === Qt.Key_Home) { Library.volume = Math.min(1, Library.volume + 0.1); event.accepted = true; }
                else if (cmd && !shift && !alt && event.key === Qt.Key_End) { Library.volume = Math.max(0, Library.volume - 0.1); event.accepted = true; }
                else if (event.key === Qt.Key_Escape || (cmd && event.key === Qt.Key_Period)) {
                    if (win.dragTrackPath !== "") { win.cancelTrackDrag(); event.accepted = true; }
                    else if (win.infoOpen) { win.infoOpen = false; event.accepted = true; }
                    else if (win.fullScreenPlayerOpen) { win.exitFullScreenPlayer(); event.accepted = true; }
                    else if (win.visualizerOpen) { win.visualizerOpen = false; event.accepted = true; }
                    else if (win.queueOpen) { win.queueOpen = false; event.accepted = true; }
                    else if (win.lyricsOpen) { win.lyricsOpen = false; event.accepted = true; }
                }
            }
        }

        // 5-button mouse Back/Forward navigation across library views & albums (non-stealing TapHandlers)
        TapHandler { acceptedButtons: Qt.BackButton; onTapped: win.goBack() }
        TapHandler { acceptedButtons: Qt.ForwardButton; onTapped: win.goForward() }

        Shortcut {
            sequences: ["Escape", "Ctrl+.", "Meta+."]
            enabled: (win.dragTrackPath !== "") && !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing)
            onActivated: win.cancelTrackDrag()
        }

        // Left flush edge-to-edge macOS 27.3 sidebar
        Sidebar {
            id: sidebar
            visible: !win.miniPlayer && win.sidebarShown
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            window: win
            current: win.section
            selectedPlaylist: win.selectedPlaylist
            smartPlaylists: win.smartPlaylists
            smartTracksFn: win.tracksForSmartPlaylist
            dragTargetPlaylistId: win.dragTargetPlaylistId
            onNavigate: (sec, pl) => win.go(sec, pl)
            onNewPlaylistRequested: win.createNewPlaylist()
            onRenamePlaylistRequested: (plId, name) => win.renamePlaylistPrompt(plId, name)
            onEditSmartPlaylistRequested: id => win.editSmartPlaylist(id)
            onRenameSmartPlaylistRequested: (id, name) => win.renameSmartPlaylistPrompt(id, name)
            onDeleteSmartPlaylistRequested: id => win.deleteSmartPlaylist(id)
            onExportPlaylistRequested: plId => {
                win.go("playlist", plId);
                win.exportSelectedPlaylist();
            }
        }

        // Right pure-white / dark content pane
        Item {
            id: content
            visible: !win.miniPlayer
            anchors { left: sidebar.visible ? sidebar.right : parent.left; right: parent.right; top: parent.top; bottom: parent.bottom }

            // macOS 27.3 52 pt unified toolbar (Filter 36x36 circle + 220x36 Search pill)
            Rectangle {
                id: topToolbar
                visible: !appleMusicLoader.active
                anchors { left: parent.left; right: parent.right; top: parent.top }
                height: Look.toolbarHeight
                topRightRadius: win.corner
                color: Look.toolbarFill
                z: 12

                DragHandler { onActiveChanged: if (active) win.startSystemMove() }
                TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 0.5
                    color: Look.hairline
                }

                // Filter 36x36 circular Liquid Glass button (line.3.horizontal.decrease)
                Rectangle {
                    id: topFilterBtn
                    anchors { right: topSearchPill.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    width: 36; height: 36; radius: 18
                    color: topFilterMouse.pressed ? (Look.dark ? "#545352" : "#e2e2e2") : Look.pillFill
                    border.width: topFilterBtn.activeFocus ? 2 : 0.5
                    border.color: topFilterBtn.activeFocus ? Theme.accent.bg : Look.pillRim
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Filter")
                    Keys.onSpacePressed: (event) => { topFilterMenu.open(); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } topFilterMenu.open(); event.accepted = true; }
                    Glyph {
                        anchors.centerIn: parent
                        name: "filter"
                        width: 19; height: 19
                        strokeWidth: 1.55
                        color: win.looksActive ? Look.ink : (Look.dark ? "#7a7978" : "#aeaeae")
                    }
                    MouseArea { id: topFilterMouse; anchors.fill: parent; hoverEnabled: true; onClicked: topFilterMenu.open() }
                    Platform.Menu {
                        id: topFilterMenu
                        onAboutToShow: win.menusOpen++
                        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Import Music…"); onTriggered: App.chooseFiles() }
                        Platform.MenuItem { text: qsTr("New Playlist"); onTriggered: win.createNewPlaylist() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Songs"); onTriggered: win.go("songs", "") }
                        Platform.MenuItem { text: qsTr("Albums"); onTriggered: win.go("albums", "") }
                        Platform.MenuItem { text: qsTr("Artists"); onTriggered: win.go("artists", "") }
                    }
                }

                // macOS 27.3 220x36 Liquid Glass Search pill at top-right (8 pt margin)
                Rectangle {
                    id: topSearchPill
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    width: Math.min(220, Math.max(140, parent.width * 0.34))
                    height: 36; radius: 18
                    color: Look.pillFill
                    border.width: topSearchInput.activeFocus ? 2 : 0.5
                    border.color: topSearchInput.activeFocus ? Theme.accent.bg : Look.pillRim

                    Glyph {
                        anchors.left: parent.left; anchors.leftMargin: 11.5; anchors.verticalCenter: parent.verticalCenter
                        name: "search"; width: 16; height: 16; strokeWidth: 1.85
                        color: Look.dark ? "#b0b0af" : "#838383"
                    }
                    TextInput {
                        id: topSearchInput
                        anchors { left: parent.left; leftMargin: 33.5; right: parent.right; rightMargin: 12; top: parent.top; bottom: parent.bottom }
                        horizontalAlignment: TextInput.AlignLeft
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Look.dark ? Font.DemiBold : Font.Medium
                        font.variableAxes: ({ "opsz": 13 })
                        color: Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink
                        selectByMouse: true; clip: true
                        text: win.searchQuery
                        Accessible.role: Accessible.EditableText
                        Accessible.name: qsTr("Find in %1").arg(pageTitle.text)
                        onTextEdited: {
                            win.searchQuery = text;
                            if (text.trim() !== "" && win.section !== "search")
                                win.section = "search";
                        }
                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = ""; win.searchQuery = ""; focus = false; }
                        Text {
                            visible: topSearchInput.text === ""
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignLeft
                            text: qsTr("Find in %1").arg(pageTitle.text)
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Look.dark ? Font.DemiBold : Font.Medium
                            font.variableAxes: ({ "opsz": 13 })
                            color: Look.dark ? "#a7a7a6" : "#848484"
                            elide: Text.ElideRight
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }

            // Embedded Apple Music streaming view (lazy-loaded only when selected)
            Loader {
                id: appleMusicLoader
                anchors.fill: parent
                active: win.section === "applemusic" || win.section === "radio"
                visible: active
                source: "AppleMusicView.qml"
                onLoaded: item.targetUrl = Qt.binding(() => win.section === "radio" ? "https://music.apple.com/radio" : "https://music.apple.com/home")
            }

            // Header title + optional Search field / Import button
            Item {
                id: header
                visible: !appleMusicLoader.active
                readonly property string activePlaylistDesc: (win.section === "playlist" && win.selectedPlaylist !== "")
                    ? (Prefs.playlistDescriptionsJson, win.playlistDescription(win.selectedPlaylist)) : ""
                anchors { left: parent.left; right: parent.right; top: topToolbar.bottom; leftMargin: 32; rightMargin: 28; topMargin: 12 }
                height: win.section === "search" ? 86 : (activePlaylistDesc !== "" ? 68 : 48)

                Text {
                    id: pageTitle
                    anchors.left: parent.left
                    anchors.right: importBtn.left
                    anchors.rightMargin: 12
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: {
                        if (win.selectedAlbum !== "") return win.selectedAlbum.split(" — ")[1] || win.selectedAlbum;
                        if (win.section === "home") return qsTr("Home");
                        if (win.section === "recent") return qsTr("Recently Added");
                        if (win.section === "artists") return qsTr("Artists");
                        if (win.section === "albums") return qsTr("Albums");
                        if (win.section === "songs") return qsTr("Songs");
                        if (win.section === "playlists") return qsTr("All Playlists");
                        if (win.section === "search") return qsTr("Search");
                        if (win.section === "playlist") {
                            const pl = Library.playlists.find(p => p.id === win.selectedPlaylist);
                            return pl ? pl.name : qsTr("Playlist");
                        }
                        if (win.section === "smart") {
                            const spl = win.smartPlaylists.find(s => s.id === win.selectedPlaylist);
                            return spl ? spl.name : qsTr("Smart Playlist");
                        }
                        return "Music";
                    }
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 28
                    font.weight: Font.Bold
                    color: Look.ink
                    renderType: Text.NativeRendering
                }

                Text {
                    visible: header.activePlaylistDesc !== ""
                    anchors { left: parent.left; right: importBtn.left; rightMargin: 16; top: pageTitle.bottom; topMargin: 4 }
                    text: header.activePlaylistDesc
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: Look.secondary
                    renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.openPlaylistDescription()
                    }
                }

                // Back button when drilled into an album
                Rectangle {
                    visible: win.selectedAlbum !== ""
                    anchors { right: importBtn.left; rightMargin: 8; verticalCenter: pageTitle.verticalCenter }
                    width: 64; height: 28; radius: 14
                    color: Look.cardFill
                    Text {
                        anchors.centerIn: parent
                        text: (frame.LayoutMirroring.enabled ? "› " : "‹ ") + qsTr("Back")
                        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                        color: Look.accent
                        renderType: Text.NativeRendering
                    }
                    MouseArea { anchors.fill: parent; onClicked: win.selectedAlbum = "" }
                }

                // Import Music Liquid Glass pill button
                Rectangle {
                    id: importBtn
                    anchors { right: parent.right; verticalCenter: pageTitle.verticalCenter }
                    width: 98; height: 30; radius: 15
                    color: impMouse.containsMouse ? Look.selectedRow : (Look.dark ? "#444342" : "#fafafa")
                    border.width: 0.5
                    border.color: Look.dark ? "#626160" : "#18000000"
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.5
                        radius: parent.radius - 0.5
                        color: "transparent"
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Look.dark ? "#1effffff" : "#44ffffff" }
                            GradientStop { position: 0.35; color: "transparent" }
                            GradientStop { position: 0.75; color: "transparent" }
                            GradientStop { position: 1.0; color: Look.dark ? "#14ffffff" : "#22ffffff" }
                        }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: qsTr("+ Import…")
                        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                        color: Look.ink
                        renderType: Text.NativeRendering
                    }
                    MouseArea { id: impMouse; anchors.fill: parent; hoverEnabled: true; onClicked: App.chooseFiles() }
                }

                // Search input pill when in Search section
                Rectangle {
                    visible: win.section === "search"
                    y: 44
                    width: parent.width
                    height: 36
                    radius: 18
                    color: Look.cardFill
                    border.width: 1
                    border.color: searchInput.activeFocus ? "transparent" : Look.hairline

                    Rectangle {
                        visible: searchInput.activeFocus
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: parent.radius + 3
                        color: "transparent"
                        border.width: 3
                        border.color: Look.dark ? "#9c2a3a" : "#f58a99"
                    }

                    Glyph { anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter; name: "search"; width: 15; height: 15; color: Look.secondary }
                    TextInput {
                        id: searchInput
                        anchors { left: parent.left; leftMargin: 34; right: parent.right; rightMargin: 14; top: parent.top; bottom: parent.bottom }
                        horizontalAlignment: TextInput.AlignLeft
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Theme.uiFont; font.pixelSize: 14
                        color: Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink; selectByMouse: true; clip: true
                        Accessible.role: Accessible.EditableText
                        Accessible.name: qsTr("Search Music")
                        onTextChanged: win.searchQuery = text
                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = ""; focus = false; }
                        Keys.onPressed: (event) => {
                            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                                text = "";
                                focus = false;
                                event.accepted = true;
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => { mouse.accepted = true; musicSearchMenu.open(); }
                        }
                        Platform.Menu {
                            id: musicSearchMenu
                            onAboutToShow: win.menusOpen++
                            onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                            Platform.MenuItem { text: qsTr("Cut"); enabled: searchInput.selectedText.length > 0; onTriggered: searchInput.cut() }
                            Platform.MenuItem { text: qsTr("Copy"); enabled: searchInput.selectedText.length > 0; onTriggered: searchInput.copy() }
                            Platform.MenuItem { text: qsTr("Paste"); enabled: searchInput.canPaste; onTriggered: searchInput.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Select All"); enabled: searchInput.text.length > 0; onTriggered: searchInput.selectAll() }
                            Platform.MenuItem { text: qsTr("Clear"); enabled: searchInput.text.length > 0; onTriggered: searchInput.text = "" }
                        }
                        Text {
                            visible: searchInput.text === ""
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignLeft
                            text: qsTr("Artists, Songs, Albums, and Genres")
                            font.family: Theme.uiFont; font.pixelSize: 14
                            color: Look.tertiary
                        }
                    }
                }
            }

            // Main scrollable body (leaves 90 pt bottom margin so content scrolls cleanly behind floating player pill!)
            Item {
                id: bodyArea
                visible: !appleMusicLoader.active
                anchors { left: parent.left; right: parent.right; top: header.bottom; bottom: parent.bottom; leftMargin: 32; rightMargin: 28; topMargin: 8 }

                // Reusable Album Artwork Grid (Home / Recently Added / Albums)
                GridView {
                    id: albumGrid
                    visible: win.selectedAlbum === "" && (win.section === "home" || win.section === "recent" || win.section === "albums")
                    anchors.fill: parent
                    bottomMargin: 92
                    clip: true
                    cellWidth: 184
                    cellHeight: 222
                    model: Library.albums
                    ScrollKeeper { scopeKey: win.section + "|" + win.searchQuery; keyRole: "key" }

                    // Empty library state
                    Column {
                        visible: Library.albums.length === 0
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -36
                        spacing: 10

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 72; height: 72; radius: 18
                            gradient: Gradient {
                                GradientStop { position: 0; color: "#fc5b73" }
                                GradientStop { position: 1; color: "#f21a32" }
                            }
                            Glyph { anchors.centerIn: parent; name: "note"; width: 34; height: 34; color: "#ffffff"; strokeWidth: 2.0 }
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Your Music Library Is Empty")
                            font.family: Theme.uiFont; font.pixelSize: 18; font.weight: Font.Bold
                            color: Look.ink
                            renderType: Text.NativeRendering
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Drop audio files here or click Import… to add MP3, FLAC, M4A, or WAV tracks.")
                            font.family: Theme.uiFont; font.pixelSize: 13
                            color: Look.secondary
                            renderType: Text.NativeRendering
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 136; height: 32; radius: 16
                            color: Look.accent
                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Import Music…")
                                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold
                                color: "#ffffff"
                                renderType: Text.NativeRendering
                            }
                            MouseArea { anchors.fill: parent; onClicked: App.chooseFiles() }
                        }
                    }

                    delegate: Item {
                        id: albumCard
                        required property var modelData
                        width: 168
                        height: 212

                        Rectangle {
                            id: artBox
                            width: 164
                            height: 164
                            radius: 10
                            color: Look.cardFill
                            border.width: 0.5
                            border.color: Look.hairline
                            clip: true

                            Glyph {
                                visible: coverImg.status !== Image.Ready
                                anchors.centerIn: parent
                                name: "note"
                                width: 42
                                height: 42
                                color: Look.tertiary
                            }
                            Image {
                                id: coverImg
                                anchors.fill: parent
                                source: albumCard.modelData.art || ""
                                sourceSize: Qt.size(360, 360)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                            // Hover Play disc button
                            Rectangle {
                                visible: cardMouse.containsMouse
                                anchors { left: parent.left; bottom: parent.bottom; margins: 10 }
                                width: 32; height: 32; radius: 16
                                color: Look.accent
                                Glyph { anchors.centerIn: parent; name: "play"; filled: true; width: 14; height: 14; color: "#ffffff" }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: Library.playFromList(Library.tracksForAlbum(albumCard.modelData.key), 0)
                                }
                            }
                        }
                        Text {
                            y: 170; width: 164
                            elide: Text.ElideRight
                            text: albumCard.modelData.album || qsTr("Unknown Album")
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                            color: Look.ink
                            renderType: Text.NativeRendering
                        }
                        Text {
                            y: 187; width: 164
                            elide: Text.ElideRight
                            text: albumCard.modelData.artist || qsTr("Unknown Artist")
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: Look.secondary
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: cardMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    albumContextMenu.album = albumCard.modelData;
                                    albumContextMenu.open();
                                    return;
                                }
                                win.selectedAlbum = albumCard.modelData.key;
                            }
                        }
                    }
                }

                // Songs / Album Detail / Playlist / Search track table
                ListView {
                    id: trackList
                    visible: win.selectedAlbum !== "" || win.section === "songs" || win.section === "search" || win.section === "playlist" || win.section === "smart"
                    anchors.fill: parent
                    bottomMargin: 92
                    clip: true
                    interactive: win.dragTrackPath === ""
                    model: {
                        if (win.selectedAlbum !== "") return Library.tracksForAlbum(win.selectedAlbum);
                        if (win.section === "search") return Library.searchTracks(win.searchQuery);
                        if (win.section === "playlist") return Library.tracksForPlaylist(win.selectedPlaylist);
                        if (win.section === "smart") {
                            const spl = win.smartPlaylists.find(s => s.id === win.selectedPlaylist);
                            return win.tracksForSmartPlaylist(spl);
                        }
                        return Library.tracks;
                    }
                    ScrollKeeper { scopeKey: win.section + "|" + win.selectedAlbum + "|" + win.selectedPlaylist + "|" + win.searchQuery; keyRole: "path" }

                    readonly property int rowHeight: Prefs.listSize === "large" ? 56 : Prefs.listSize === "medium" ? 50 : 44
                    readonly property int titleFontSize: Prefs.listSize === "large" ? 15 : Prefs.listSize === "medium" ? 14 : 13
                    readonly property int metaFontSize: Prefs.listSize === "large" ? 13 : 12
                    property var ratingsMap: ({})
                    property var uncheckedMap: ({})

                    delegate: Rectangle {
                        id: tRow
                        required property int index
                        required property var modelData
                        readonly property bool isPlayingRow: Library.currentTrack.path === modelData.path
                        readonly property int stars: trackList.ratingsMap[modelData.path] ?? (modelData.favorite ? 5 : 0)
                        readonly property bool checkedTrack: !trackList.uncheckedMap[modelData.path]

                        width: trackList.width
                        height: trackList.rowHeight
                        radius: 8
                        opacity: win.dragTrackPath === tRow.modelData.path ? 0.45 : ((Prefs.songsListCheckboxes && win.section === "songs" && !tRow.checkedTrack) ? 0.45 : 1.0)
                        color: isPlayingRow ? Look.accentSoft
                             : rowHover.containsMouse ? Look.hoverRow
                             : (index % 2 === 1 ? (Look.dark ? "#10ffffff" : "#05000000") : "transparent")

                        Row {
                            id: tRowCols
                            anchors { fill: parent; leftMargin: 10; rightMargin: 12 }
                            spacing: 10
                            readonly property bool showCheck: Prefs.songsListCheckboxes && win.section === "songs"
                            readonly property real starsW: Prefs.showStarRatings ? 68 : 0
                            readonly property real fixedW: (showCheck ? 24 : 0) + 22 + 48 + (Prefs.showStarRatings ? (starsW + 10) : 0) + 40
                            readonly property real flexW: Math.max(60, width - fixedW)
                            readonly property real titleW: Math.floor(flexW * 0.46)
                            readonly property real artistW: Math.floor(flexW * 0.28)
                            readonly property real albumW: Math.max(0, flexW - titleW - artistW)

                            Rectangle {
                                visible: tRowCols.showCheck
                                anchors.verticalCenter: parent.verticalCenter
                                width: 14; height: 14; radius: 3.5
                                color: tRow.checkedTrack ? Look.accent : "transparent"
                                border.width: tRow.checkedTrack ? 0 : 1
                                border.color: Look.tertiary
                                Text {
                                    visible: tRow.checkedTrack
                                    anchors.centerIn: parent
                                    text: "✓"
                                    font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Bold
                                    color: "#ffffff"
                                    renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const next = Object.assign({}, trackList.uncheckedMap);
                                        if (next[tRow.modelData.path]) delete next[tRow.modelData.path];
                                        else next[tRow.modelData.path] = true;
                                        trackList.uncheckedMap = next;
                                    }
                                }
                            }
                            Text {
                                width: 22
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignRight
                                text: tRow.isPlayingRow ? "▶" : String(tRow.modelData.track > 0 ? tRow.modelData.track : (tRow.index + 1))
                                font.family: Theme.uiFont; font.pixelSize: trackList.metaFontSize
                                color: tRow.isPlayingRow ? Look.accent : Look.tertiary
                                renderType: Text.NativeRendering
                            }
                            Text {
                                width: tRowCols.titleW
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: tRow.modelData.title || qsTr("Untitled")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: trackList.titleFontSize; font.weight: tRow.isPlayingRow ? Font.DemiBold : Font.Normal
                                color: tRow.isPlayingRow ? Look.accent : Look.ink
                                renderType: Text.NativeRendering
                            }
                            Text {
                                width: tRowCols.artistW
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: tRow.modelData.artist || ""
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: trackList.metaFontSize
                                color: Look.secondary
                                renderType: Text.NativeRendering
                            }
                            Text {
                                width: tRowCols.albumW
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: tRow.modelData.album || ""
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: trackList.metaFontSize
                                color: Look.secondary
                                renderType: Text.NativeRendering
                            }
                            Row {
                                visible: Prefs.showStarRatings
                                width: visible ? tRowCols.starsW : 0
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Repeater {
                                    model: 5
                                    Text {
                                        required property int index
                                        text: (index + 1) <= tRow.stars ? "★" : "☆"
                                        font.family: Theme.uiFont; font.pixelSize: 12
                                        color: (index + 1) <= tRow.stars ? Look.accent : Look.tertiary
                                        renderType: Text.NativeRendering
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                const next = Object.assign({}, trackList.ratingsMap);
                                                const val = (index + 1) === tRow.stars ? 0 : (index + 1);
                                                next[tRow.modelData.path] = val;
                                                trackList.ratingsMap = next;
                                            }
                                        }
                                    }
                                }
                            }
                            Text {
                                width: 48
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignRight
                                text: App.formatTime(tRow.modelData.duration)
                                font.family: Theme.uiFont; font.pixelSize: trackList.metaFontSize
                                font.features: ({ "tnum": 1 })
                                color: Look.tertiary
                                renderType: Text.NativeRendering
                            }
                        }
                        MouseArea {
                            id: rowHover
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            preventStealing: win.dragTrackPath === tRow.modelData.path
                            property real pressX: 0
                            property real pressY: 0
                            onPressed: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    trackMenu.track = tRow.modelData;
                                    trackMenu.listModel = trackList.model;
                                    trackMenu.trackIndex = tRow.index;
                                    trackMenu.open();
                                    return;
                                }
                                pressX = mouse.x;
                                pressY = mouse.y;
                                win.dragAborted = false;
                            }
                            onPositionChanged: mouse => {
                                if (!pressed || !(mouse.buttons & Qt.LeftButton) || win.dragAborted)
                                    return;
                                const p = String(tRow.modelData.path || "");
                                if (p === "") return;
                                if (win.dragTrackPath === "" && Math.abs(mouse.x - pressX) + Math.abs(mouse.y - pressY) > 6) {
                                    win.dragTrackPath = p;
                                    win.dragTrackTitle = String(tRow.modelData.title || qsTr("Track"));
                                }
                                if (win.dragTrackPath === p)
                                    win.updateTrackDrag(rowHover, mouse.x, mouse.y);
                            }
                            onReleased: mouse => {
                                if (win.dragTrackPath === String(tRow.modelData.path || ""))
                                    win.finishTrackDrag();
                                win.dragAborted = false;
                            }
                            onCanceled: {
                                if (win.dragTrackPath === String(tRow.modelData.path || ""))
                                    win.cancelTrackDrag();
                            }
                            onDoubleClicked: mouse => {
                                if (mouse.button === Qt.LeftButton)
                                    Library.playFromList(trackList.model, tRow.index);
                            }
                            onClicked: mouse => {
                                if (mouse.button === Qt.LeftButton && !win.dragAborted && tRow.isPlayingRow)
                                    Library.togglePlay();
                            }
                        }
                    }
                }

                Platform.Menu {
                    id: trackMenu
                    property var track: ({})
                    property var listModel: []
                    property int trackIndex: -1
                    readonly property string trackPath: String(track.path || "")
                    readonly property bool isFav: trackPath !== "" && Library.isFavorite(trackPath)
                    onAboutToShow: win.menusOpen += 1
                    onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)

                    Platform.MenuItem {
                        text: qsTr("Play")
                        enabled: trackMenu.trackPath !== ""
                        onTriggered: {
                            if (trackMenu.listModel && trackMenu.trackIndex >= 0)
                                Library.playFromList(trackMenu.listModel, trackMenu.trackIndex);
                            else if (trackMenu.trackPath !== "")
                                Library.playTrackPath(trackMenu.trackPath);
                        }
                    }
                    Platform.MenuItem {
                        text: qsTr("Play Next")
                        enabled: trackMenu.trackPath !== ""
                        onTriggered: Library.playNext(trackMenu.trackPath)
                    }
                    Platform.MenuItem {
                        text: qsTr("Play Later")
                        enabled: trackMenu.trackPath !== ""
                        onTriggered: Library.addToQueue(trackMenu.trackPath)
                    }
                    Platform.MenuSeparator {}
                    Platform.MenuItem {
                        text: trackMenu.isFav ? qsTr("Undo Favorite") : qsTr("Favorite")
                        enabled: trackMenu.trackPath !== ""
                        onTriggered: win.toggleFavoriteWithUndo(trackMenu.trackPath)
                    }
                    Platform.Menu {
                        id: addToPlaylistMenu
                        title: qsTr("Add to Playlist")
                        enabled: trackMenu.trackPath !== ""
                        Instantiator {
                            model: Library.playlists
                            delegate: Platform.MenuItem {
                                required property var modelData
                                text: String(modelData.name ?? "").replace(/&/g, "&&")
                                onTriggered: win.addToPlaylistWithUndo(modelData.id, trackMenu.trackPath)
                            }
                            onObjectAdded: (idx, item) => addToPlaylistMenu.insertItem(idx, item)
                            onObjectRemoved: (idx, item) => addToPlaylistMenu.removeItem(item)
                        }
                        Platform.MenuSeparator { visible: Library.playlists.length > 0 }
                        Platform.MenuItem {
                            text: qsTr("New Playlist…")
                            onTriggered: {
                                const plId = Library.createPlaylist(trackMenu.track.title || "New Playlist");
                                if (plId && trackMenu.trackPath !== "")
                                    Library.addToPlaylist(plId, trackMenu.trackPath);
                            }
                        }
                    }
                    Platform.MenuItem {
                        visible: win.section === "playlist" && win.selectedPlaylist !== ""
                        text: qsTr("Remove from Playlist")
                        enabled: trackMenu.trackPath !== ""
                        onTriggered: win.removeFromPlaylistWithUndo(win.selectedPlaylist, trackMenu.trackPath)
                    }
                    Platform.MenuSeparator {}
                    Platform.MenuItem {
                        text: qsTr("Go to Album")
                        visible: !!(trackMenu.track?.albumKey) && win.selectedAlbum !== String(trackMenu.track?.albumKey || "")
                        onTriggered: win.goToTrackAlbum(trackMenu.track)
                    }
                    Platform.MenuItem {
                        text: qsTr("Go to Artist")
                        visible: !!(trackMenu.track?.artist) && !(win.section === "artists" && win.selectedArtist === String(trackMenu.track?.artist || ""))
                        onTriggered: win.goToTrackArtist(trackMenu.track)
                    }
                    Platform.MenuItem {
                        text: qsTr("Get Info")
                        enabled: trackMenu.trackPath !== ""
                        onTriggered: win.openSongInfo(trackMenu.track)
                    }
                    Platform.MenuItem {
                        text: qsTr("Show in Files")
                        enabled: trackMenu.trackPath !== ""
                        onTriggered: App.revealInFiles(trackMenu.trackPath)
                    }
                    Platform.MenuItem {
                        text: qsTr("Copy Song Info")
                        enabled: trackMenu.trackPath !== ""
                        onTriggered: {
                            const parts = [trackMenu.track.title || ""];
                            if (trackMenu.track.artist) parts.push(trackMenu.track.artist);
                            if (trackMenu.track.album) parts.push(trackMenu.track.album);
                            App.copyText(parts.filter(Boolean).join(" — "));
                        }
                    }
                }

                // Artists view
                Row {
                    visible: win.selectedAlbum === "" && win.section === "artists"
                    anchors.fill: parent
                    spacing: 16

                    ListView {
                        width: 220
                        height: parent.height - 84
                        clip: true
                        model: Library.artists
                        ScrollKeeper { scopeKey: "artists"; keyRole: "artist" }
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool sel: win.selectedArtist === modelData.artist
                            width: 210; height: 42; radius: 8
                            color: sel ? Look.selectedRow : "transparent"
                            Row {
                                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                                spacing: 10
                                Rectangle {
                                    width: 28; height: 28; radius: 14; color: Look.cardFill; clip: true
                                    Glyph { visible: arImg.status !== Image.Ready; anchors.centerIn: parent; name: "artist"; width: 15; height: 15; color: Look.secondary }
                                    Image { id: arImg; anchors.fill: parent; source: modelData.art || ""; sourceSize: Qt.size(56, 56); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                                }
                                Text {
                                    text: modelData.artist || qsTr("Unknown Artist"); textFormat: Text.PlainText; width: 155; elide: Text.ElideRight
                                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sel ? Font.DemiBold : Font.Normal
                                    color: sel ? Look.accent : Look.ink
                                    anchors.verticalCenter: parent.verticalCenter
                                    renderType: Text.NativeRendering
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onPressed: mouse => {
                                    if (mouse.button === Qt.RightButton) {
                                        win.selectedArtist = modelData.artist;
                                        artistContextMenu.artistName = modelData.artist;
                                        artistContextMenu.open();
                                    }
                                }
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton)
                                        win.selectedArtist = modelData.artist;
                                }
                            }
                        }
                    }

                    ListView {
                        id: artistTracksList
                        width: parent.width - 236
                        height: parent.height - 84
                        clip: true
                        model: win.selectedArtist ? Library.tracksForArtist(win.selectedArtist) : (Library.artists.length > 0 ? Library.tracksForArtist(Library.artists[0].artist) : [])
                        ScrollKeeper { scopeKey: win.selectedArtist; keyRole: "path" }
                        delegate: Rectangle {
                            required property int index
                            required property var modelData
                            width: parent ? parent.width : 400; height: 42; radius: 8
                            color: index % 2 === 1 ? (Look.dark ? "#10ffffff" : "#05000000") : "transparent"
                            Row {
                                id: aRowCols
                                anchors { fill: parent; leftMargin: 10; rightMargin: 12 }
                                spacing: 10
                                readonly property real albumW: Math.min(110, Math.max(60, Math.floor(width * 0.24)))
                                Text { text: modelData.title || qsTr("Untitled"); textFormat: Text.PlainText; width: Math.max(40, aRowCols.width - aRowCols.albumW - 48 - 20); elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; renderType: Text.NativeRendering }
                                Text { text: modelData.album || ""; textFormat: Text.PlainText; width: aRowCols.albumW; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; font.family: Theme.uiFont; font.pixelSize: 12; color: Look.secondary; renderType: Text.NativeRendering }
                                Text { text: App.formatTime(modelData.duration); width: 48; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; font.family: Theme.uiFont; font.pixelSize: 12; color: Look.tertiary; renderType: Text.NativeRendering }
                            }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onPressed: mouse => {
                                    if (mouse.button === Qt.RightButton) {
                                        trackMenu.track = modelData;
                                        trackMenu.listModel = artistTracksList.model;
                                        trackMenu.trackIndex = index;
                                        trackMenu.open();
                                    }
                                }
                                onDoubleClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton)
                                        Library.playFromList(artistTracksList.model, index);
                                }
                            }
                        }
                    }
                }

                // All Playlists grid
                GridView {
                    visible: win.selectedAlbum === "" && win.section === "playlists"
                    anchors.fill: parent
                    bottomMargin: 92
                    clip: true
                    cellWidth: 184; cellHeight: 204
                    model: Library.playlists
                    ScrollKeeper { scopeKey: "playlists"; keyRole: "id" }
                    delegate: Item {
                        required property var modelData
                        width: 168; height: 192
                        Rectangle {
                            width: 164; height: 164; radius: 10; color: Look.cardFill
                            Glyph { anchors.centerIn: parent; name: "playlists"; width: 38; height: 38; color: Look.accent }
                        }
                        Text { y: 170; width: 164; elide: Text.ElideRight; text: modelData.name || qsTr("Untitled Playlist"); textFormat: Text.PlainText; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onPressed: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    playlistGridMenu.targetId = modelData.id;
                                    playlistGridMenu.targetName = modelData.name;
                                    playlistGridMenu.open();
                                }
                            }
                            onClicked: mouse => {
                                if (mouse.button === Qt.LeftButton)
                                    win.go("playlist", modelData.id);
                            }
                        }
                    }
                }
            }

            // Time-Synced Lyrics popover (View ▸ Show Lyrics, ⌥⌘L)
            Rectangle {
                id: lyricsPopover
                visible: win.lyricsOpen
                anchors { right: parent.right; rightMargin: 16; bottom: floatingPlayer.top; bottomMargin: 10 }
                width: 300
                height: 360
                radius: 16
                color: Look.sidebarFill
                border.width: 0.5
                border.color: Look.sidebarRim
                z: 15
                clip: true

                readonly property var lines: win.lyricsOpen ? Library.lyricsForTrack(Library.currentTrack.path || "") : []
                readonly property int activeLine: {
                    if (lines.length === 0 || lines[0].timeMs < 0)
                        return -1;
                    const pos = Library.position;
                    let idx = -1;
                    for (let i = 0; i < lines.length; i++) {
                        if (lines[i].timeMs <= pos) idx = i;
                        else break;
                    }
                    return idx;
                }
                onActiveLineChanged: {
                    if (activeLine >= 0 && activeLine < lyricsList.count)
                        lyricsList.positionViewAtIndex(activeLine, ListView.Center);
                }

                Column {
                    anchors { left: parent.left; leftMargin: 16; right: parent.right; rightMargin: 16 }
                    y: 12; spacing: 2
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        text: (Library.currentTrack && Library.currentTrack.title) ? Library.currentTrack.title : qsTr("Lyrics")
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Bold
                        color: Look.ink; elide: Text.ElideRight; renderType: Text.NativeRendering
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        visible: text.length > 0
                        text: (Library.currentTrack && Library.currentTrack.artist) ? Library.currentTrack.artist : ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 11
                        color: Look.secondary; elide: Text.ElideRight; renderType: Text.NativeRendering
                    }
                }
                ListView {
                    id: lyricsList
                    anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 50; bottom: parent.bottom; bottomMargin: 10 }
                    clip: true
                    spacing: 6
                    model: lyricsPopover.lines
                    delegate: Item {
                        required property int index
                        required property var modelData
                        readonly property bool synced: modelData.timeMs >= 0
                        readonly property bool current: index === lyricsPopover.activeLine
                        width: lyricsList.width
                        height: Math.max(22, lyricText.implicitHeight + 6)

                        Text {
                            id: lyricText
                            anchors { left: parent.left; right: parent.right; leftMargin: 16; rightMargin: 16; verticalCenter: parent.verticalCenter }
                            horizontalAlignment: Text.AlignLeft
                            text: modelData.text
                            textFormat: Text.PlainText
                            wrapMode: Text.WordWrap
                            font.family: Theme.uiFont
                            font.pixelSize: current ? 15 : 13
                            font.weight: current ? Font.Bold : Font.Medium
                            color: current ? Look.ink : (synced ? Look.secondary : Look.ink)
                            opacity: (!synced || current) ? 1.0 : 0.72
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: synced
                            cursorShape: synced ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: Library.seek(modelData.timeMs)
                        }
                    }
                }
                Column {
                    visible: lyricsPopover.lines.length === 0
                    anchors.centerIn: parent
                    width: parent.width - 48
                    spacing: 6
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: qsTr("No Lyrics Available")
                        font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.DemiBold
                        color: Look.ink; renderType: Text.NativeRendering
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        text: qsTr("Place a matching .lrc or .txt lyrics file beside this song.")
                        font.family: Theme.uiFont; font.pixelSize: 11
                        color: Look.secondary; renderType: Text.NativeRendering
                    }
                }
            }

            // Up Next Queue popover (above right end of floating player pill)
            Rectangle {
                visible: win.queueOpen
                anchors { right: parent.right; rightMargin: 16; bottom: floatingPlayer.top; bottomMargin: 10 }
                width: 300
                height: 340
                radius: 16
                color: Look.sidebarFill
                border.width: 0.5
                border.color: Look.sidebarRim
                z: 15
                clip: true

                Text {
                    anchors { left: parent.left; leftMargin: 16; top: parent.top; topMargin: 14 }
                    text: qsTr("Playing Next")
                    font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold
                    color: Look.ink
                    renderType: Text.NativeRendering
                }
                Text {
                    visible: Library.queue.length > 0
                    anchors { right: parent.right; rightMargin: 16; top: parent.top; topMargin: 16 }
                    text: qsTr("Clear")
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    color: Look.accent
                    renderType: Text.NativeRendering
                    MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: Library.clearQueue() }
                }
                ListView {
                    anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 42; bottom: parent.bottom; bottomMargin: 8 }
                    clip: true
                    model: Library.queue
                    ScrollKeeper { scopeKey: "queue"; keyRole: "path" }
                    delegate: Rectangle {
                        required property int index
                        required property var modelData
                        readonly property bool cur: index === Library.queueIndex
                        width: parent ? parent.width : 300; height: 42
                        color: cur ? Look.accentSoft : "transparent"
                        Row {
                            anchors { fill: parent; leftMargin: 14; rightMargin: 12 }
                            spacing: 8
                            Column {
                                width: parent.width - 68
                                anchors.verticalCenter: parent.verticalCenter
                                Text { text: modelData.title || qsTr("Untitled"); textFormat: Text.PlainText; width: parent.width; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: cur ? Font.DemiBold : Font.Normal; color: cur ? Look.accent : Look.ink; renderType: Text.NativeRendering }
                                Text { text: modelData.artist || ""; textFormat: Text.PlainText; width: parent.width; elide: Text.ElideRight; font.family: Theme.uiFont; font.pixelSize: 11; color: Look.secondary; renderType: Text.NativeRendering }
                            }
                            Text { text: App.formatTime(modelData.duration); width: 44; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; font.family: Theme.uiFont; font.pixelSize: 11; color: Look.tertiary; renderType: Text.NativeRendering }
                            Text {
                                text: qsTr("×")
                                width: 16
                                horizontalAlignment: Text.AlignHCenter
                                anchors.verticalCenter: parent.verticalCenter
                                font.family: Theme.uiFont; font.pixelSize: 14
                                color: Look.tertiary
                                MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: Library.removeFromQueue(index) }
                            }
                        }
                        MouseArea {
                            anchors { left: parent.left; top: parent.top; bottom: parent.bottom; right: parent.right; rightMargin: 28 }
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onPressed: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    queueContextMenu.queueIdx = index;
                                    queueContextMenu.track = modelData;
                                    queueContextMenu.open();
                                }
                            }
                            onClicked: mouse => {
                                if (mouse.button === Qt.LeftButton)
                                    Library.playQueueAt(index);
                            }
                        }
                    }
                }
            }

            // Signature macOS 27.3 floating bottom Liquid Glass player pill!
            PlayerBar {
                id: floatingPlayer
                visible: !appleMusicLoader.active
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 36; rightMargin: 36; bottomMargin: 16 }
                z: 20
                queueOpen: win.queueOpen
                lyricsOpen: win.lyricsOpen
                onToggleQueue: win.toggleQueue()
                onToggleLyrics: win.toggleLyrics()
                onGoToCurrent: win.goToCurrentSong()
            }
        }

        // Compact macOS Music MiniPlayer (Window ▸ Switch to MiniPlayer, ⇧⌘M).
        Item {
            id: miniView
            visible: win.miniPlayer
            anchors.fill: parent

            readonly property var track: Library.currentTrack
            readonly property bool hasTrack: !!(track && track.path)
            readonly property bool isFav: hasTrack && (Library.favorites, Library.isFavorite(track.path))
            readonly property real progress: Library.duration > 0 ? Math.max(0, Math.min(1, Library.position / Library.duration)) : 0

            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }

            // Album artwork tile (click to expand back to Full Player)
            Rectangle {
                id: miniArt
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 76
                height: 76
                radius: 10
                color: Look.dark ? "#2c2b2b" : "#ebebee"
                clip: true

                Image {
                    anchors.fill: parent
                    source: (miniView.track && miniView.track.art) ? miniView.track.art : ""
                    sourceSize: Qt.size(520, 520)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
                Text {
                    anchors.centerIn: parent
                    visible: !miniView.track || !miniView.track.art
                    text: "♫"
                    font.pixelSize: 28
                    color: Look.tertiary
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.toggleMiniPlayer()
                }
            }

            // Title, artist, transport & progress scrubber
            Column {
                anchors {
                    left: miniArt.right; leftMargin: 12
                    right: parent.right; rightMargin: 14
                    verticalCenter: parent.verticalCenter
                }
                spacing: 4

                Row {
                    width: parent.width
                    spacing: 6
                    Text {
                        width: parent.width - 42
                        text: miniView.hasTrack ? (miniView.track.title || qsTr("Untitled")) : qsTr("Not Playing")
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: 600
                        elide: Text.ElideRight
                        color: Look.ink
                    }
                    Text {
                        text: "⤢"
                        font.pixelSize: 13
                        color: Look.secondary
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.toggleMiniPlayer()
                        }
                    }
                    Text {
                        text: qsTr("×")
                        font.pixelSize: 15
                        color: Look.secondary
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.close()
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: miniView.hasTrack ? ((miniView.track.artist || qsTr("Unknown Artist")) + (miniView.track.album ? qsTr(" — ") + miniView.track.album : "")) : "Ambrosia Music"
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    color: Look.secondary
                }

                // Scrubber
                Item {
                    width: parent.width
                    height: 10
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 3
                        radius: 1.5
                        color: Look.dark ? "#3d3c3b" : "#d8d8dc"
                        Rectangle {
                            width: parent.width * miniView.progress
                            height: parent.height
                            radius: 1.5
                            color: Look.accent
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: miniView.hasTrack && Library.duration > 0
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => Library.seek(Math.round(Math.max(0, Math.min(1, mouse.x / Math.max(1, width))) * Library.duration))
                    }
                }

                // Compact transport row
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 16
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "⏮"
                        font.pixelSize: 15
                        color: Look.ink
                        MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: Library.previous() }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Library.playing ? "⏸" : "▶"
                        font.pixelSize: 18
                        color: Look.ink
                        MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: Library.togglePlay() }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "⏭"
                        font.pixelSize: 15
                        color: Look.ink
                        MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: Library.next() }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: miniView.isFav ? "★" : "☆"
                        font.pixelSize: 14
                        color: miniView.isFav ? Look.accent : Look.secondary
                        opacity: miniView.hasTrack ? 1.0 : 0.4
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            enabled: miniView.hasTrack
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.toggleFavoriteWithUndo(miniView.track.path)
                        }
                    }
                }
            }
        }

        // Song Info modal sheet (⌘I)
        Rectangle {
            id: songInfoOverlay
            visible: win.infoOpen && !!(win.infoTrack && win.infoTrack.path)
            anchors.fill: parent
            color: Look.dark ? "#78000000" : "#44000000"
            z: 40
            MouseArea { anchors.fill: parent; onClicked: win.infoOpen = false }

            Rectangle {
                anchors.centerIn: parent
                width: 420
                height: infoCol.implicitHeight + 36
                radius: 16
                color: Look.dark ? "#282726" : "#ffffff"
                border.width: 0.5
                border.color: Look.hairline
                MouseArea { anchors.fill: parent }

                Column {
                    id: infoCol
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 18 }
                    spacing: 12

                    Row {
                        width: parent.width
                        spacing: 14
                        Rectangle {
                            width: 68; height: 68; radius: 8
                            color: Look.cardFill; clip: true
                            Image {
                                anchors.fill: parent
                                source: win.infoTrack.art || ""
                                sourceSize: Qt.size(136, 136)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                visible: source.toString() !== ""
                            }
                            Glyph {
                                anchors.centerIn: parent
                                name: "note"; width: 28; height: 28; color: Look.tertiary
                                visible: !(win.infoTrack.art)
                            }
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 82
                            spacing: 3
                            Text {
                                width: parent.width; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight
                                text: win.infoTrack.title || qsTr("Untitled")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 16; font.weight: Font.Bold
                                color: Look.ink; renderType: Text.NativeRendering
                            }
                            Text {
                                width: parent.width; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight
                                text: win.infoTrack.artist || qsTr("Unknown Artist")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 13
                                color: Look.accent; renderType: Text.NativeRendering
                            }
                            Text {
                                width: parent.width; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight
                                text: win.infoTrack.album || qsTr("Unknown Album")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: Look.secondary; renderType: Text.NativeRendering
                            }
                        }
                    }

                    Rectangle { width: parent.width; height: 0.5; color: Look.hairline }

                    Repeater {
                        model: [
                            { k: qsTr("Duration"), v: App.formatTime(win.infoTrack.duration || 0) },
                            { k: qsTr("Track"), v: win.infoTrack.track > 0 ? String(win.infoTrack.track) : "—" },
                            { k: qsTr("Year"), v: win.infoTrack.year > 0 ? String(win.infoTrack.year) : "—" },
                            { k: qsTr("Genre"), v: win.infoTrack.genre || "—" },
                            { k: qsTr("Kind"), v: qsTr("%1 Audio File").arg(win.infoTrack.format || "AUDIO") },
                            { k: qsTr("Bit Rate"), v: win.infoTrack.bitrate > 0 ? (win.infoTrack.bitrate + " kbps") : "—" },
                            { k: qsTr("Sample Rate"), v: win.infoTrack.sampleRate > 0 ? ((win.infoTrack.sampleRate / 1000).toFixed(1) + " kHz") : "—" },
                            { k: qsTr("Channels"), v: win.infoTrack.channels === 2 ? qsTr("Stereo") : win.infoTrack.channels === 1 ? qsTr("Mono") : (win.infoTrack.channels > 0 ? String(win.infoTrack.channels) : "—") },
                            { k: qsTr("Size"), v: win.formatFileSize(win.infoTrack.fileSize) },
                            { k: qsTr("Location"), v: win.infoTrack.path || "" },
                        ]
                        Row {
                            required property var modelData
                            width: infoCol.width
                            spacing: 10
                            Text {
                                width: 88
                                horizontalAlignment: Text.AlignRight
                                text: modelData.k + ":"
                                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                                color: Look.secondary; renderType: Text.NativeRendering
                            }
                            Text {
                                width: parent.width - 98
                                horizontalAlignment: Text.AlignLeft
                                text: modelData.v
                                textFormat: Text.PlainText
                                elide: Text.ElideMiddle
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: Look.ink; renderType: Text.NativeRendering
                            }
                        }
                    }

                    Rectangle { width: parent.width; height: 0.5; color: Look.hairline }

                    Item {
                        width: parent.width
                        height: 28
                        Rectangle {
                            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                            width: revealLbl.implicitWidth + 20; height: 28; radius: 14
                            color: revMa.containsMouse ? Look.selectedRow : Look.cardFill
                            Text {
                                id: revealLbl
                                anchors.centerIn: parent
                                text: qsTr("Show in Files")
                                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                                color: Look.ink; renderType: Text.NativeRendering
                            }
                            MouseArea {
                                id: revMa
                                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: App.revealInFiles(win.infoTrack.path || "")
                            }
                        }
                        Rectangle {
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            width: 72; height: 28; radius: 14
                            color: Look.accent
                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Done")
                                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.DemiBold
                                color: "#ffffff"; renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: win.infoOpen = false
                            }
                        }
                    }
                }
            }
        }

        // macOS Music Visualizer overlay (Window ▸ Visualizer, ⌘T; 0 px when closed)
        Rectangle {
            id: visualizerOverlay
            visible: win.visualizerOpen
            anchors.fill: parent
            z: 85
            color: "#090a0f"
            focus: visible
            property real phase: 0

            Keys.onPressed: event => {
                if (!visible) return;
                const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                if (event.key === Qt.Key_Escape || (cmd && event.key === Qt.Key_Period)) { win.visualizerOpen = false; event.accepted = true; }
                else if (event.key === Qt.Key_Space) { Library.togglePlay(); event.accepted = true; }
                else if (event.key === Qt.Key_M) { win.cycleVisualizerStyle(); event.accepted = true; }
                else if (event.key === Qt.Key_Right) { Library.next(); event.accepted = true; }
                else if (event.key === Qt.Key_Left) { Library.previous(); event.accepted = true; }
            }

            Timer {
                interval: 33
                repeat: true
                running: visualizerOverlay.visible && win.visibility !== Window.Minimized && !Theme.reduceMotion
                onTriggered: {
                    visualizerOverlay.phase += Library.playing ? 0.055 : 0.014;
                    vizCanvas.requestPaint();
                }
            }

            Canvas {
                id: vizCanvas
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    const w = width, h = height;
                    if (w <= 0 || h <= 0) return;
                    const t = visualizerOverlay.phase;
                    const energy = Library.playing ? (0.65 + 0.35 * Math.sin(t * 2.3) * Math.cos(t * 1.1)) : 0.22;

                    const bg = ctx.createRadialGradient(w * 0.5, h * 0.48, 20, w * 0.5, h * 0.5, Math.max(w, h) * 0.72);
                    bg.addColorStop(0, "#181428");
                    bg.addColorStop(0.55, "#0d0e18");
                    bg.addColorStop(1, "#06070c");
                    ctx.fillStyle = bg;
                    ctx.fillRect(0, 0, w, h);

                    if (win.visualizerStyle === "nebula") {
                        const cx = w * 0.5, cy = h * 0.48;
                        const maxR = Math.min(w, h) * 0.36;
                        const palettes = [
                            "rgba(250, 45, 72, 0.48)",
                            "rgba(90, 200, 250, 0.42)",
                            "rgba(175, 82, 222, 0.44)",
                            "rgba(255, 159, 10, 0.36)"
                        ];
                        for (let k = 0; k < 4; ++k) {
                            ctx.beginPath();
                            const steps = 96;
                            for (let i = 0; i <= steps; ++i) {
                                const a = (i / steps) * Math.PI * 2;
                                const wobble = Math.sin(a * (3 + k) + t * (1.1 + k * 0.35)) * (22 + 28 * energy)
                                    + Math.cos(a * (5 - k) - t * 1.4) * (10 + 14 * energy);
                                const r = maxR * (0.48 + k * 0.14) + wobble;
                                const px = cx + Math.cos(a + t * 0.18 * (k % 2 === 0 ? 1 : -1)) * r;
                                const py = cy + Math.sin(a + t * 0.18 * (k % 2 === 0 ? 1 : -1)) * r * 0.78;
                                if (i === 0) ctx.moveTo(px, py);
                                else ctx.lineTo(px, py);
                            }
                            ctx.closePath();
                            ctx.strokeStyle = palettes[k];
                            ctx.lineWidth = 2.5 + k * 0.6;
                            ctx.stroke();
                        }
                        // Floating harmonic stardust particles
                        for (let p = 0; p < 36; ++p) {
                            const ang = p * 2.39996 + t * (0.25 + (p % 5) * 0.06);
                            const dist = (0.15 + ((p * 0.073 + t * 0.04) % 0.85)) * Math.min(w, h) * 0.46;
                            const px = cx + Math.cos(ang) * dist;
                            const py = cy + Math.sin(ang) * dist * 0.72;
                            const rad = 1.5 + (p % 3) * 1.1 * (0.6 + energy * 0.6);
                            ctx.fillStyle = p % 3 === 0 ? "rgba(255, 80, 120, 0.72)"
                                : (p % 3 === 1 ? "rgba(110, 215, 255, 0.68)" : "rgba(210, 140, 255, 0.66)");
                            ctx.beginPath();
                            ctx.arc(px, py, rad, 0, Math.PI * 2);
                            ctx.fill();
                        }
                    } else if (win.visualizerStyle === "spectrum") {
                        const bars = 36;
                        const padX = Math.max(48, w * 0.10);
                        const spanW = w - 2 * padX;
                        const gap = 6;
                        const bw = Math.max(4, (spanW - gap * (bars - 1)) / bars);
                        const midY = h * 0.50;
                        const maxH = h * 0.34;
                        for (let i = 0; i < bars; ++i) {
                            const norm = i / (bars - 1);
                            const bell = Math.sin(norm * Math.PI);
                            const wave = 0.5 + 0.5 * Math.sin(t * 2.6 + i * 0.48) * Math.cos(t * 1.4 - i * 0.22);
                            const amp = Math.max(0.06, bell * (0.18 + 0.82 * wave) * energy);
                            const bh = amp * maxH;
                            const bx = padX + i * (bw + gap);
                            const g = ctx.createLinearGradient(0, midY - bh, 0, midY + bh);
                            g.addColorStop(0, "#5ac8fa");
                            g.addColorStop(0.5, "#fa2d48");
                            g.addColorStop(1, "#af52de");
                            ctx.fillStyle = g;
                            ctx.fillRect(bx, midY - bh, bw, bh * 2);
                        }
                    } else {
                        const midY = h * 0.50;
                        const ribbons = [
                            { color: "rgba(250, 45, 72, 0.85)", freq: 0.011, speed: 1.8, amp: 0.20, width: 3.0 },
                            { color: "rgba(90, 200, 250, 0.78)", freq: 0.016, speed: -1.3, amp: 0.16, width: 2.4 },
                            { color: "rgba(175, 82, 222, 0.72)", freq: 0.008, speed: 1.1, amp: 0.24, width: 2.0 },
                        ];
                        for (let r = 0; r < ribbons.length; ++r) {
                            const rb = ribbons[r];
                            ctx.beginPath();
                            for (let x = 0; x <= w; x += 6) {
                                const env = Math.sin((x / w) * Math.PI);
                                const y = midY + Math.sin(x * rb.freq + t * rb.speed) * Math.cos(x * rb.freq * 0.5 - t * 0.7) * h * rb.amp * energy * env;
                                if (x === 0) ctx.moveTo(x, y);
                                else ctx.lineTo(x, y);
                            }
                            ctx.strokeStyle = rb.color;
                            ctx.lineWidth = rb.width;
                            ctx.stroke();
                        }
                    }
                }
            }

            // Drag handle along top bar so the window stays movable while visualizing
            MouseArea {
                anchors { top: parent.top; left: parent.left; right: parent.right }
                height: 44
                onPressed: win.startSystemMove()
                onDoubleClicked: win.visibility === Window.Maximized ? win.showNormal() : win.showMaximized()
            }

            // Translucent floating Now Playing card (bottom-left)
            Rectangle {
                anchors { left: parent.left; bottom: parent.bottom; margins: 24 }
                width: Math.min(340, parent.width - 280)
                height: 64
                radius: 14
                color: Qt.rgba(0.11, 0.11, 0.15, 0.72)
                border.width: 0.5
                border.color: Qt.rgba(1, 1, 1, 0.18)

                Row {
                    anchors { fill: parent; margins: 10 }
                    spacing: 12
                    Rectangle {
                        width: 44; height: 44; radius: 8
                        color: Qt.rgba(1, 1, 1, 0.10)
                        clip: true
                        Glyph {
                            visible: vizArtImg.status !== Image.Ready
                            anchors.centerIn: parent
                            name: "music"; width: 20; height: 20; color: Qt.rgba(1, 1, 1, 0.55)
                        }
                        Image {
                            id: vizArtImg
                            anchors.fill: parent
                            source: (Library.currentTrack && Library.currentTrack.art) ? Library.currentTrack.art : ""
                            sourceSize: Qt.size(96, 96)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                    }
                    Column {
                        width: parent.width - 56
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text {
                            width: parent.width
                            text: (Library.currentTrack && Library.currentTrack.title) ? Library.currentTrack.title : qsTr("Not Playing")
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold
                            color: "#ffffff"; renderType: Text.NativeRendering
                        }
                        Text {
                            width: parent.width
                            text: (Library.currentTrack && Library.currentTrack.artist) ? Library.currentTrack.artist : qsTr("Choose a song to begin")
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            font.family: Theme.uiFont; font.pixelSize: 11
                            color: Qt.rgba(1, 1, 1, 0.68); renderType: Text.NativeRendering
                        }
                    }
                }
            }

            // Translucent floating Visualizer Controls pill (bottom-right)
            Rectangle {
                anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
                height: 36
                width: vizCtrlRow.implicitWidth + 20
                radius: 18
                color: Qt.rgba(0.11, 0.11, 0.15, 0.72)
                border.width: 0.5
                border.color: Qt.rgba(1, 1, 1, 0.18)

                Row {
                    id: vizCtrlRow
                    anchors.centerIn: parent
                    spacing: 10

                    Repeater {
                        model: [
                            { key: "nebula", label: qsTr("Nebula") },
                            { key: "spectrum", label: qsTr("Spectrum") },
                            { key: "waveform", label: qsTr("Waveform") }
                        ]
                        Rectangle {
                            required property var modelData
                            readonly property bool sel: win.visualizerStyle === modelData.key
                            width: stTxt.implicitWidth + 14; height: 24; radius: 12
                            color: sel ? Look.accent : Qt.rgba(1, 1, 1, 0.08)
                            Text {
                                id: stTxt
                                anchors.centerIn: parent
                                text: parent.modelData.label
                                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                                color: "#ffffff"; renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: win.visualizerStyle = parent.modelData.key
                            }
                        }
                    }

                    Rectangle { width: 1; height: 16; anchors.verticalCenter: parent.verticalCenter; color: Qt.rgba(1, 1, 1, 0.18) }

                    Rectangle {
                        width: ppTxt.implicitWidth + 14; height: 24; radius: 12
                        color: Qt.rgba(1, 1, 1, 0.12)
                        Text {
                            id: ppTxt
                            anchors.centerIn: parent
                            text: Library.playing ? qsTr("Pause") : qsTr("Play")
                            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                            color: "#ffffff"; renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: Library.togglePlay()
                        }
                    }

                    Rectangle {
                        width: doneTxt.implicitWidth + 14; height: 24; radius: 12
                        color: Qt.rgba(1, 1, 1, 0.18)
                        Text {
                            id: doneTxt
                            anchors.centerIn: parent
                            text: qsTr("Done")
                            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                            color: "#ffffff"; renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: win.visualizerOpen = false
                        }
                    }
                }
            }
        }

        // macOS Music Full-Screen Player (Window ▸ Full-Screen Player, ⇧⌘F):
        // blurred album-art ambient backdrop, large artwork & transport controls,
        // and live time-synced Apple Music Lyrics / Playing Next queue.
        Rectangle {
            id: fullScreenPlayerOverlay
            visible: win.fullScreenPlayerOpen
            anchors.fill: parent
            z: 44
            color: "#111015"
            clip: true
            focus: visible

            readonly property var fsLines: visible ? Library.lyricsForTrack((Library.currentTrack && Library.currentTrack.path) ? Library.currentTrack.path : "") : []
            readonly property int fsActiveLine: {
                if (fsLines.length === 0 || fsLines[0].timeMs < 0)
                    return -1;
                const pos = Library.position;
                let idx = -1;
                for (let i = 0; i < fsLines.length; i++) {
                    if (fsLines[i].timeMs <= pos) idx = i;
                    else break;
                }
                return idx;
            }
            onFsActiveLineChanged: {
                if (fsActiveLine >= 0 && fsActiveLine < fsLyricsList.count)
                    fsLyricsList.positionViewAtIndex(fsActiveLine, ListView.Center);
            }

            Keys.onPressed: (event) => {
                const cmd = Boolean(event.modifiers & (Qt.ControlModifier | Qt.MetaModifier));
                const shift = Boolean(event.modifiers & Qt.ShiftModifier);
                if (event.key === Qt.Key_Escape || (cmd && shift && event.key === Qt.Key_F)) {
                    win.exitFullScreenPlayer();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Space) {
                    Library.togglePlay();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Right) {
                    Library.next();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Left) {
                    Library.previous();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Up) {
                    Library.volume = Math.min(1, Library.volume + 0.08);
                    event.accepted = true;
                } else if (event.key === Qt.Key_Down) {
                    Library.volume = Math.max(0, Library.volume - 0.08);
                    event.accepted = true;
                } else if (event.key === Qt.Key_L) {
                    win.fullScreenTab = "lyrics";
                    event.accepted = true;
                } else if (event.key === Qt.Key_Q) {
                    win.fullScreenTab = "queue";
                    event.accepted = true;
                }
            }

            // Ambient gradient fallback + GPU-blurred artwork backdrop
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#2d1522" }
                    GradientStop { position: 0.5; color: "#191529" }
                    GradientStop { position: 1.0; color: "#0c0d14" }
                }
            }
            Image {
                id: fsBackdropImg
                anchors.fill: parent
                visible: false
                source: (win.fullScreenPlayerOpen && Library.currentTrack && Library.currentTrack.art) ? Library.currentTrack.art : ""
                sourceSize: Qt.size(640, 640)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                layer.enabled: status === Image.Ready
            }
            MultiEffect {
                anchors.fill: parent
                visible: fsBackdropImg.status === Image.Ready
                source: fsBackdropImg
                autoPaddingEnabled: false
                blurEnabled: true
                blur: 1.0
                blurMax: 64
                saturation: 0.35
            }
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0.05, 0.05, 0.08, 0.58)
            }

            // Top bar: Lyrics / Playing Next segmented pill + Close button
            Row {
                anchors { top: parent.top; right: parent.right; margins: 24 }
                spacing: 10
                z: 2

                Rectangle {
                    width: fsTabRow.implicitWidth + 8
                    height: 32
                    radius: 16
                    color: Qt.rgba(1, 1, 1, 0.12)
                    border.width: 0.5
                    border.color: Qt.rgba(1, 1, 1, 0.20)
                    Row {
                        id: fsTabRow
                        anchors.centerIn: parent
                        spacing: 4
                        Repeater {
                            model: [
                                { key: "lyrics", label: qsTr("Lyrics") },
                                { key: "queue", label: qsTr("Playing Next") }
                            ]
                            Rectangle {
                                required property var modelData
                                readonly property bool active: win.fullScreenTab === modelData.key
                                width: tabLbl.implicitWidth + 18
                                height: 24
                                radius: 12
                                color: active ? Qt.rgba(1, 1, 1, 0.24) : "transparent"
                                Text {
                                    id: tabLbl
                                    anchors.centerIn: parent
                                    text: parent.modelData.label
                                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.DemiBold
                                    color: active ? "#ffffff" : Qt.rgba(1, 1, 1, 0.72)
                                    renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: win.fullScreenTab = parent.modelData.key
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    width: 32; height: 32; radius: 16
                    color: fsCloseMa.containsMouse ? Qt.rgba(1, 1, 1, 0.26) : Qt.rgba(1, 1, 1, 0.14)
                    border.width: 0.5
                    border.color: Qt.rgba(1, 1, 1, 0.22)
                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold
                        color: "#ffffff"; renderType: Text.NativeRendering
                    }
                    MouseArea {
                        id: fsCloseMa
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: win.exitFullScreenPlayer()
                    }
                }
            }

            // Main two-column Full-Screen stage
            Item {
                anchors { fill: parent; topMargin: 72; bottomMargin: 44; leftMargin: 56; rightMargin: 56 }

                // Left column: Album artwork + track info + transport + scrubber + volume
                Column {
                    id: fsLeftCol
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    width: Math.min(340, Math.max(240, parent.width * 0.36))
                    spacing: 14

                    Rectangle {
                        width: Math.min(parent.width, 300)
                        height: width
                        anchors.horizontalCenter: parent.horizontalCenter
                        radius: 16
                        color: Qt.rgba(1, 1, 1, 0.08)
                        border.width: 0.5
                        border.color: Qt.rgba(1, 1, 1, 0.16)
                        clip: true

                        Image {
                            anchors.fill: parent
                            visible: status === Image.Ready
                            source: (win.fullScreenPlayerOpen && Library.currentTrack && Library.currentTrack.art) ? Library.currentTrack.art : ""
                            sourceSize: Qt.size(840, 840)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                        Text {
                            visible: !(Library.currentTrack && Library.currentTrack.art)
                            anchors.centerIn: parent
                            text: "♫"
                            font.family: Theme.uiFont; font.pixelSize: 64
                            color: Qt.rgba(1, 1, 1, 0.42)
                        }
                    }

                    Item {
                        width: parent.width; height: 44
                        Column {
                            anchors { left: parent.left; right: fsFavBtn.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            spacing: 2
                            Text {
                                width: parent.width
                                text: (Library.currentTrack && Library.currentTrack.title) ? Library.currentTrack.title : qsTr("Not Playing")
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                font.family: Theme.uiFont; font.pixelSize: 18; font.weight: Font.Bold
                                color: "#ffffff"; renderType: Text.NativeRendering
                            }
                            Text {
                                width: parent.width
                                text: {
                                    const t = Library.currentTrack;
                                    if (!t || !t.artist) return qsTr("Choose a song to play");
                                    return t.album ? (t.artist + " — " + t.album) : t.artist;
                                }
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                font.family: Theme.uiFont; font.pixelSize: 13
                                color: Qt.rgba(1, 1, 1, 0.72); renderType: Text.NativeRendering
                            }
                            Rectangle {
                                readonly property string badgeText: {
                                    if (!Prefs.losslessAudio) return "";
                                    const p = String((Library.currentTrack && Library.currentTrack.path) || "");
                                    if (/\.(dsf|dff)$/i.test(p)) return "Hi-Res Lossless";
                                    if (/\.(flac|alac|wav|aiff|aif|ape|wv)$/i.test(p))
                                        return (Number((Library.currentTrack && Library.currentTrack.sampleRate) || 0) > 48000 || Prefs.losslessStreaming === "hires") ? "Hi-Res Lossless" : "Lossless";
                                    return "";
                                }
                                visible: badgeText !== ""
                                width: fsLosslessLbl.implicitWidth + 10
                                height: 16
                                radius: 4
                                color: Qt.rgba(1, 1, 1, 0.16)
                                Text {
                                    id: fsLosslessLbl
                                    anchors.centerIn: parent
                                    text: parent.badgeText
                                    font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.DemiBold
                                    color: Qt.rgba(1, 1, 1, 0.88)
                                    renderType: Text.NativeRendering
                                }
                            }
                        }
                        Rectangle {
                            id: fsFavBtn
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            width: 30; height: 30; radius: 15
                            color: Qt.rgba(1, 1, 1, 0.12)
                            readonly property bool fav: (Library.favorites, Library.currentTrack && Library.currentTrack.path ? Library.isFavorite(Library.currentTrack.path) : false)
                            Text {
                                anchors.centerIn: parent
                                text: fsFavBtn.fav ? "★" : "☆"
                                font.family: Theme.uiFont; font.pixelSize: 15
                                color: fsFavBtn.fav ? "#ff375f" : Qt.rgba(1, 1, 1, 0.82)
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: if (Library.currentTrack && Library.currentTrack.path) win.toggleFavoriteWithUndo(Library.currentTrack.path)
                            }
                        }
                    }

                    // Interactive scrub bar + tabular timestamps
                    Column {
                        width: parent.width; spacing: 6
                        Item {
                            id: fsScrubTrack
                            width: parent.width; height: 14
                            readonly property real frac: Library.duration > 0 ? Math.max(0, Math.min(1, Library.position / Library.duration)) : 0
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width; height: 5; radius: 3
                                color: Qt.rgba(1, 1, 1, 0.22)
                                Rectangle {
                                    width: parent.width * fsScrubTrack.frac
                                    height: parent.height; radius: 3
                                    color: Qt.rgba(1, 1, 1, 0.88)
                                }
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                function seekAt(mx) {
                                    if (Library.duration <= 0) return;
                                    const f = Math.max(0, Math.min(1, mx / Math.max(1, width)));
                                    Library.seek(Math.round(f * Library.duration));
                                }
                                onPressed: (e) => seekAt(e.x)
                                onPositionChanged: (e) => { if (pressed) seekAt(e.x); }
                            }
                        }
                        Item {
                            width: parent.width; height: 14
                            Text {
                                anchors.left: parent.left
                                text: win.fmtDurationMs(Library.position)
                                font.family: Theme.uiFont; font.pixelSize: 11
                                font.features: ({ "tnum": 1 })
                                color: Qt.rgba(1, 1, 1, 0.65); renderType: Text.NativeRendering
                            }
                            Text {
                                anchors.right: parent.right
                                text: qsTr("-") + win.fmtDurationMs(Math.max(0, Library.duration - Library.position))
                                font.family: Theme.uiFont; font.pixelSize: 11
                                font.features: ({ "tnum": 1 })
                                color: Qt.rgba(1, 1, 1, 0.65); renderType: Text.NativeRendering
                            }
                        }
                    }

                    // Transport controls (Shuffle, Prev, Play/Pause, Next, Repeat)
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 18
                        Rectangle {
                            width: 32; height: 32; radius: 16; anchors.verticalCenter: parent.verticalCenter
                            color: Library.shuffle ? Qt.rgba(1, 1, 1, 0.22) : "transparent"
                            Text { anchors.centerIn: parent; text: "⇄"; font.pixelSize: 14; color: Library.shuffle ? "#ffffff" : Qt.rgba(1, 1, 1, 0.62) }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Library.shuffle = !Library.shuffle }
                        }
                        Rectangle {
                            width: 40; height: 40; radius: 20; anchors.verticalCenter: parent.verticalCenter
                            color: fsPrevMa.containsMouse ? Qt.rgba(1, 1, 1, 0.16) : "transparent"
                            Text { anchors.centerIn: parent; text: "⏮"; font.pixelSize: 18; color: "#ffffff" }
                            MouseArea { id: fsPrevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Library.previous() }
                        }
                        Rectangle {
                            width: 54; height: 54; radius: 27; anchors.verticalCenter: parent.verticalCenter
                            color: fsPlayMa.containsMouse ? "#ffffff" : Qt.rgba(1, 1, 1, 0.90)
                            Text {
                                anchors.centerIn: parent
                                anchors.horizontalCenterOffset: Library.playing ? 0 : 2
                                text: Library.playing ? "❚❚" : "▶"
                                font.pixelSize: 20
                                color: "#111015"
                            }
                            MouseArea { id: fsPlayMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Library.togglePlay() }
                        }
                        Rectangle {
                            width: 40; height: 40; radius: 20; anchors.verticalCenter: parent.verticalCenter
                            color: fsNextMa.containsMouse ? Qt.rgba(1, 1, 1, 0.16) : "transparent"
                            Text { anchors.centerIn: parent; text: "⏭"; font.pixelSize: 18; color: "#ffffff" }
                            MouseArea { id: fsNextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Library.next() }
                        }
                        Rectangle {
                            width: 32; height: 32; radius: 16; anchors.verticalCenter: parent.verticalCenter
                            color: Library.repeatMode !== "off" ? Qt.rgba(1, 1, 1, 0.22) : "transparent"
                            Text { anchors.centerIn: parent; text: Library.repeatMode === "one" ? "↻1" : "↻"; font.pixelSize: 13; color: Library.repeatMode !== "off" ? "#ffffff" : Qt.rgba(1, 1, 1, 0.62) }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Library.cycleRepeat() }
                        }
                    }

                    // Volume slider
                    Item {
                        width: parent.width; height: 18
                        Text {
                            id: volLo
                            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                            text: Library.muted ? "✕" : "🔈"
                            font.pixelSize: 12
                            color: Qt.rgba(1, 1, 1, 0.65)
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Library.muted = !Library.muted }
                        }
                        Item {
                            anchors { left: volLo.right; right: volHi.left; leftMargin: 10; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            height: 14
                            Accessible.role: Accessible.Slider
                            Accessible.name: qsTr("Volume")
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width; height: 4; radius: 2
                                color: Qt.rgba(1, 1, 1, 0.22)
                                Rectangle {
                                    width: parent.width * (Library.muted ? 0 : Math.max(0, Math.min(1, Library.volume)))
                                    height: parent.height; radius: 2
                                    color: Qt.rgba(1, 1, 1, 0.85)
                                }
                            }
                            WheelHandler {
                                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                onWheel: (wheel) => {
                                    if (wheel.angleDelta.y !== 0) {
                                        Library.muted = false;
                                        Library.volume = Math.max(0, Math.min(1, Library.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05)));
                                        wheel.accepted = true;
                                    }
                                }
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                function setVol(mx) {
                                    Library.muted = false;
                                    Library.volume = Math.max(0, Math.min(1, mx / Math.max(1, width)));
                                }
                                onPressed: (e) => setVol(e.x)
                                onPositionChanged: (e) => { if (pressed) setVol(e.x); }
                            }
                        }
                        Text {
                            id: volHi
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            text: "🔊"
                            font.pixelSize: 12
                            color: Qt.rgba(1, 1, 1, 0.65)
                        }
                    }
                }

                // Right column: Time-Synced Lyrics or Playing Next Queue
                Item {
                    anchors { left: fsLeftCol.right; leftMargin: 52; right: parent.right; top: parent.top; bottom: parent.bottom }

                    // Time-Synced Lyrics view
                    Item {
                        visible: win.fullScreenTab === "lyrics"
                        anchors.fill: parent

                        ListView {
                            id: fsLyricsList
                            anchors.fill: parent
                            clip: true
                            spacing: 18
                            model: fullScreenPlayerOverlay.fsLines
                            visible: fullScreenPlayerOverlay.fsLines.length > 0
                            delegate: Text {
                                required property var modelData
                                required property int index
                                readonly property bool isNow: index === fullScreenPlayerOverlay.fsActiveLine
                                width: fsLyricsList.width
                                text: modelData.text || ""
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                font.family: Theme.uiFont
                                font.pixelSize: isNow ? 28 : 22
                                font.weight: isNow ? Font.Bold : Font.DemiBold
                                color: isNow ? "#ffffff" : Qt.rgba(1, 1, 1, 0.36)
                                renderType: Text.NativeRendering
                                Behavior on color { ColorAnimation { duration: Theme.reduceMotion ? 0 : 180 } }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: parent.modelData.timeMs >= 0
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: Library.seek(parent.modelData.timeMs)
                                }
                            }
                        }
                        Column {
                            visible: fullScreenPlayerOverlay.fsLines.length === 0
                            anchors.centerIn: parent
                            spacing: 8
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: qsTr("No Lyrics Available")
                                font.family: Theme.uiFont; font.pixelSize: 22; font.weight: Font.Bold
                                color: Qt.rgba(1, 1, 1, 0.72); renderType: Text.NativeRendering
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: qsTr("Add a matching .lrc file alongside the audio file for time-synced lyrics.")
                                font.family: Theme.uiFont; font.pixelSize: 13
                                color: Qt.rgba(1, 1, 1, 0.48); renderType: Text.NativeRendering
                            }
                        }
                    }

                    // Playing Next Queue view
                    Item {
                        visible: win.fullScreenTab === "queue"
                        anchors.fill: parent

                        Text {
                            id: fsQueueHdr
                            text: qsTr("Playing Next")
                            font.family: Theme.uiFont; font.pixelSize: 20; font.weight: Font.Bold
                            color: "#ffffff"; renderType: Text.NativeRendering
                        }
                        ListView {
                            anchors { top: fsQueueHdr.bottom; topMargin: 14; left: parent.left; right: parent.right; bottom: parent.bottom }
                            clip: true
                            spacing: 6
                            model: Library.queue
                            delegate: Rectangle {
                                required property var modelData
                                required property int index
                                readonly property bool isCur: index === Library.queueIndex
                                width: ListView.view.width
                                height: 52
                                radius: 10
                                color: isCur ? Qt.rgba(1, 1, 1, 0.16) : (qRowMa.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")

                                Row {
                                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                    spacing: 12
                                    Rectangle {
                                        width: 36; height: 36; radius: 6; anchors.verticalCenter: parent.verticalCenter
                                        color: Qt.rgba(1, 1, 1, 0.10); clip: true
                                        Image {
                                            anchors.fill: parent
                                            visible: status === Image.Ready
                                            source: modelData.art || ""
                                            sourceSize: Qt.size(72, 72)
                                            fillMode: Image.PreserveAspectCrop
                                            asynchronous: true
                                        }
                                        Text {
                                            visible: !modelData.art
                                            anchors.centerIn: parent; text: "♪"; font.pixelSize: 16; color: Qt.rgba(1, 1, 1, 0.55)
                                        }
                                    }
                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 60
                                        spacing: 2
                                        Text {
                                            width: parent.width
                                            text: modelData.title || ""
                                            textFormat: Text.PlainText
                                            elide: Text.ElideRight
                                            font.family: Theme.uiFont; font.pixelSize: 14; font.weight: isCur ? Font.Bold : Font.Medium
                                            color: isCur ? "#ff375f" : "#ffffff"; renderType: Text.NativeRendering
                                        }
                                        Text {
                                            width: parent.width
                                            text: modelData.artist || ""
                                            textFormat: Text.PlainText
                                            elide: Text.ElideRight
                                            font.family: Theme.uiFont; font.pixelSize: 12
                                            color: Qt.rgba(1, 1, 1, 0.62); renderType: Text.NativeRendering
                                        }
                                    }
                                }
                                MouseArea {
                                    id: qRowMa
                                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onPressed: mouse => {
                                        if (mouse.button === Qt.RightButton) {
                                            queueContextMenu.queueIdx = parent.index;
                                            queueContextMenu.track = parent.modelData;
                                            queueContextMenu.open();
                                        }
                                    }
                                    onClicked: mouse => {
                                        if (mouse.button === Qt.LeftButton)
                                            Library.playQueueAt(parent.index);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        EQPresetsSheet { id: eqPresetsSheet; visible: false }
        SmartPlaylistSheet {
            id: smartPlaylistSheet
            visible: false
            onCreated: (name, spec) => win.createSmartPlaylist(name, spec)
            onUpdated: (id, name, spec) => win.updateSmartPlaylist(id, name, spec)
        }
        OrganizeLibrarySheet {
            id: organizeLibrarySheet
            visible: false
            onConfirmed: (consolidateFiles, reorganizeFiles) => {
                if (consolidateFiles) Prefs.copyToMediaFolder = true;
                if (reorganizeFiles) Prefs.keepMediaOrganized = true;
                Library.rescan();
            }
        }
        PlaylistDescriptionSheet {
            id: playlistDescSheet
            visible: false
            onSaved: (description) => win.savePlaylistDescription(win.selectedPlaylist, description)
        }
        ConvertID3Sheet {
            id: convertID3Sheet
            visible: false
            onConfirmed: (convertVersion, version, translateChars, translateMode) => {
                Prefs.id3SettingsJson = JSON.stringify({
                    convertVersion: Boolean(convertVersion),
                    version: String(version || ""),
                    translateChars: Boolean(translateChars),
                    translateMode: Number(translateMode || 0),
                });
            }
        }
        BurnSettingsSheet {
            id: burnSettingsSheet
            visible: false
            onConfirmed: (speed, format, gap, soundCheck, cdText) => {
                Prefs.burnSettingsJson = JSON.stringify({
                    speed: String(speed || ""),
                    format: Number(format || 0),
                    gap: String(gap || ""),
                    soundCheck: Boolean(soundCheck),
                    cdText: Boolean(cdText),
                });
            }
        }
        HomeSharingSheet {
            id: homeSharingSheet
            visible: false
            onConfirmed: (prefs) => {
                if (prefs && typeof prefs === "object")
                    Prefs.homeSharingJson = JSON.stringify(prefs);
            }
        }
        StoreAuthSheet {
            id: storeAuthSheet
            visible: false
            onCreateAccount: () => { storeAuthSheet.dismiss(); Qt.openUrlExternally("https://account.apple.com/"); }
            onHelpRequested: { Qt.openUrlExternally("https://support.apple.com/music"); }
            onOtherRequested: { storeAuthSheet.dismiss(); Qt.openUrlExternally("https://music.apple.com/"); }
        }
        PrintSheet {
            id: printSheet
            visible: false
        }
        ErrorReportSheet {
            id: errorReportSheet
            visible: false
        }
        AacEncoderSheet {
            id: aacEncoderSheet
            visible: false
        }
        Mp3EncoderSheet {
            id: mp3EncoderSheet
            visible: false
        }
        PcmEncoderSheet {
            id: pcmEncoderSheet
            visible: false
        }
        ProgressSheet {
            id: progressSheet
            anchors.fill: parent
            window: win
        }
        PromptShortStringSheet {
            id: promptShortStringSheet
            anchors.fill: parent
            window: win
        }
        SelectStringSheet {
            id: selectStringSheet
            anchors.fill: parent
            window: win
        }

        // Floating Sleep Timer badge pill (Controls ▸ Sleep Timer; 0 px when off).
        Rectangle {
            visible: win.sleepTimerMode !== ""
            anchors { right: parent.right; bottom: parent.bottom; rightMargin: 16; bottomMargin: 16 }
            z: 45
            width: sleepRow.implicitWidth + 20
            height: 26
            radius: 13
            color: Look.dark ? "#e02c2b2e" : "#ebffffff"
            border.width: 0.5
            border.color: Look.dark ? "#44ffffff" : "#22000000"
            Row {
                id: sleepRow
                anchors.centerIn: parent
                spacing: 6
                Text {
                    text: "☾  " + win.sleepTimerLabel()
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    color: Look.accent
                    renderType: Text.NativeRendering
                }
                Text {
                    text: qsTr("×")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    color: Look.secondary
                    renderType: Text.NativeRendering
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: win.setSleepTimer("")
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: win.corner
        color: "transparent"
        border.width: win.maximized ? 0 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5)
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : (Look.dark ? "#28ffffff" : "#18000000")
        z: 999
    }

    Platform.Menu {
        id: albumContextMenu
        property var album: null
        readonly property string albumKey: album?.key ?? ""
        readonly property var albumTracks: albumKey !== "" ? Library.tracksForAlbum(albumKey) : []
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)

        Platform.MenuItem {
            text: qsTr("Open Album")
            enabled: albumContextMenu.albumKey !== ""
            onTriggered: win.selectedAlbum = albumContextMenu.albumKey
        }
        Platform.MenuItem {
            text: qsTr("Play")
            enabled: albumContextMenu.albumTracks.length > 0
            onTriggered: Library.playFromList(albumContextMenu.albumTracks, 0)
        }
        Platform.MenuItem {
            text: qsTr("Shuffle")
            enabled: albumContextMenu.albumTracks.length > 0
            onTriggered: {
                Library.shuffle = true;
                Library.playFromList(albumContextMenu.albumTracks, 0);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Play Next")
            enabled: albumContextMenu.albumTracks.length > 0
            onTriggered: {
                const list = albumContextMenu.albumTracks;
                for (let i = list.length - 1; i >= 0; --i)
                    if (list[i]?.path) Library.playNext(list[i].path);
            }
        }
        Platform.MenuItem {
            text: qsTr("Play Later")
            enabled: albumContextMenu.albumTracks.length > 0
            onTriggered: {
                const list = albumContextMenu.albumTracks;
                for (let i = 0; i < list.length; ++i)
                    if (list[i]?.path) Library.addToQueue(list[i].path);
            }
        }
        Platform.Menu {
            id: albumAddPlMenu
            title: qsTr("Add to Playlist")
            enabled: albumContextMenu.albumTracks.length > 0
            Instantiator {
                model: Library.playlists
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    onTriggered: {
                        for (const tr of albumContextMenu.albumTracks)
                            if (tr.path) Library.addToPlaylist(modelData.id, tr.path);
                    }
                }
                onObjectAdded: (idx, obj) => albumAddPlMenu.insertItem(idx, obj)
                onObjectRemoved: (idx, obj) => albumAddPlMenu.removeItem(obj)
            }
            Platform.MenuSeparator { visible: Library.playlists.length > 0 }
            Platform.MenuItem {
                text: qsTr("New Playlist")
                onTriggered: {
                    const plName = (albumContextMenu.album?.album || "New Playlist");
                    const plId = Library.createPlaylist(plName);
                    if (plId) {
                        for (const tr of albumContextMenu.albumTracks)
                            if (tr.path) Library.addToPlaylist(plId, tr.path);
                    }
                }
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Show in Files")
            enabled: albumContextMenu.albumTracks.length > 0 && !!(albumContextMenu.albumTracks[0].path)
            onTriggered: App.revealInFiles(albumContextMenu.albumTracks[0].path)
        }
        Platform.MenuItem {
            text: qsTr("Copy Album Info")
            enabled: albumContextMenu.album !== null
            onTriggered: App.copyText((albumContextMenu.album.album || "") + (albumContextMenu.album.artist ? (" — " + albumContextMenu.album.artist) : ""))
        }
    }

    Platform.Menu {
        id: artistContextMenu
        property string artistName: ""
        readonly property var artistTracks: artistName !== "" ? Library.tracksForArtist(artistName) : []
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)

        Platform.MenuItem {
            text: qsTr("Play")
            enabled: artistContextMenu.artistTracks.length > 0
            onTriggered: Library.playFromList(artistContextMenu.artistTracks, 0)
        }
        Platform.MenuItem {
            text: qsTr("Shuffle")
            enabled: artistContextMenu.artistTracks.length > 0
            onTriggered: {
                Library.shuffle = true;
                Library.playFromList(artistContextMenu.artistTracks, 0);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Play Next")
            enabled: artistContextMenu.artistTracks.length > 0
            onTriggered: {
                const list = artistContextMenu.artistTracks;
                for (let i = list.length - 1; i >= 0; --i)
                    if (list[i]?.path) Library.playNext(list[i].path);
            }
        }
        Platform.MenuItem {
            text: qsTr("Play Later")
            enabled: artistContextMenu.artistTracks.length > 0
            onTriggered: {
                const list = artistContextMenu.artistTracks;
                for (let i = 0; i < list.length; ++i)
                    if (list[i]?.path) Library.addToQueue(list[i].path);
            }
        }
        Platform.Menu {
            id: artistAddPlMenu
            title: qsTr("Add to Playlist")
            enabled: artistContextMenu.artistTracks.length > 0
            Instantiator {
                model: Library.playlists
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    onTriggered: {
                        for (const tr of artistContextMenu.artistTracks)
                            if (tr.path) Library.addToPlaylist(modelData.id, tr.path);
                    }
                }
                onObjectAdded: (idx, obj) => artistAddPlMenu.insertItem(idx, obj)
                onObjectRemoved: (idx, obj) => artistAddPlMenu.removeItem(obj)
            }
            Platform.MenuSeparator { visible: Library.playlists.length > 0 }
            Platform.MenuItem {
                text: qsTr("New Playlist")
                onTriggered: {
                    const plId = Library.createPlaylist(artistContextMenu.artistName || "New Playlist");
                    if (plId) {
                        for (const tr of artistContextMenu.artistTracks)
                            if (tr.path) Library.addToPlaylist(plId, tr.path);
                    }
                }
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Copy Artist Name")
            enabled: artistContextMenu.artistName !== ""
            onTriggered: App.copyText(artistContextMenu.artistName)
        }
    }

    Platform.Menu {
        id: playlistGridMenu
        property string targetId: ""
        property string targetName: ""
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)

        Platform.MenuItem {
            text: qsTr("Open Playlist")
            enabled: playlistGridMenu.targetId !== ""
            onTriggered: win.go("playlist", playlistGridMenu.targetId)
        }
        Platform.MenuItem {
            text: qsTr("Play")
            enabled: playlistGridMenu.targetId !== ""
            onTriggered: {
                const list = Library.tracksForPlaylist(playlistGridMenu.targetId);
                if (list.length > 0) Library.playFromList(list, 0);
            }
        }
        Platform.MenuItem {
            text: qsTr("Shuffle")
            enabled: playlistGridMenu.targetId !== ""
            onTriggered: {
                const list = Library.tracksForPlaylist(playlistGridMenu.targetId);
                if (list.length > 0) {
                    Library.shuffle = true;
                    Library.playFromList(list, 0);
                }
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Play Next")
            enabled: playlistGridMenu.targetId !== ""
            onTriggered: {
                const list = Library.tracksForPlaylist(playlistGridMenu.targetId);
                for (let i = list.length - 1; i >= 0; --i)
                    if (list[i]?.path) Library.playNext(list[i].path);
            }
        }
        Platform.MenuItem {
            text: qsTr("Play Later")
            enabled: playlistGridMenu.targetId !== ""
            onTriggered: {
                const list = Library.tracksForPlaylist(playlistGridMenu.targetId);
                for (let i = 0; i < list.length; ++i)
                    if (list[i]?.path) Library.addToQueue(list[i].path);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Rename Playlist…")
            enabled: playlistGridMenu.targetId !== ""
            onTriggered: win.renamePlaylistPrompt(playlistGridMenu.targetId, playlistGridMenu.targetName)
        }
        Platform.MenuItem {
            text: qsTr("Export Playlist…")
            enabled: playlistGridMenu.targetId !== ""
            onTriggered: {
                win.go("playlist", playlistGridMenu.targetId);
                win.exportSelectedPlaylist();
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Delete Playlist")
            enabled: playlistGridMenu.targetId !== ""
            onTriggered: win.deletePlaylistWithUndo(playlistGridMenu.targetId)
        }
    }

    Platform.Menu {
        id: queueContextMenu
        property int queueIdx: -1
        property var track: ({})
        readonly property string trackPath: String(track?.path || "")
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)

        Platform.MenuItem {
            text: qsTr("Play Now")
            enabled: queueContextMenu.queueIdx >= 0
            onTriggered: Library.playQueueAt(queueContextMenu.queueIdx)
        }
        Platform.MenuItem {
            text: qsTr("Remove from Playing Next")
            enabled: queueContextMenu.queueIdx >= 0
            onTriggered: Library.removeFromQueue(queueContextMenu.queueIdx)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Go to Album")
            visible: !!(queueContextMenu.track?.albumKey)
            onTriggered: win.goToTrackAlbum(queueContextMenu.track)
        }
        Platform.MenuItem {
            text: qsTr("Go to Artist")
            visible: !!(queueContextMenu.track?.artist)
            onTriggered: win.goToTrackArtist(queueContextMenu.track)
        }
        Platform.MenuItem {
            text: qsTr("Get Info")
            enabled: queueContextMenu.trackPath !== ""
            onTriggered: win.openSongInfo(queueContextMenu.track)
        }
        Platform.MenuItem {
            text: qsTr("Show in Files")
            enabled: queueContextMenu.trackPath !== ""
            onTriggered: App.revealInFiles(queueContextMenu.trackPath)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Clear Playing Next")
            enabled: Library.queue.length > 0
            onTriggered: Library.clearQueue()
        }
    }

    Rectangle {
        id: musicSaveErrorBanner
        objectName: "musicSaveErrorBanner"
        visible: win.saveErrorText !== ""
        z: 95
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        width: Math.min(parent.width - 32, musicSaveErrorRow.implicitWidth + 24)
        height: 32
        radius: 10
        clip: true
        color: Look.dark ? "#542222" : "#fdecec"
        border.width: 0.75
        border.color: Look.dark ? "#a84444" : "#d98282"
        Row {
            id: musicSaveErrorRow
            anchors.centerIn: parent
            spacing: 10
            Text {
                objectName: "musicSaveErrorLabel"
                width: Math.min(implicitWidth, Math.max(80, musicSaveErrorBanner.parent.width - 120))
                elide: Text.ElideMiddle
                text: win.saveErrorText
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Look.dark ? "#ffdede" : "#8a1c1c"
                anchors.verticalCenter: parent.verticalCenter
                renderType: Text.NativeRendering
            }
            Text {
                text: qsTr("Dismiss")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: Look.dark ? "#ffb4b4" : "#a82424"
                anchors.verticalCenter: parent.verticalCenter
                renderType: Text.NativeRendering
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.saveErrorText = ""
                }
            }
        }
    }
}
